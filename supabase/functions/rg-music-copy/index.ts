// 13 Des 2026: menyalin musik Ritmik dari Google Drive (tautan pendaftar) ke bucket privat "musik".
// Dipanggil berulang oleh owner/Claude dengan header x-job-key; tiap panggilan memproses beberapa berkas saja,
// satu per satu, agar beban database dan Storage tetap kecil. Database hanya disentuh lewat 2 fungsi kecil.
import { createClient } from "jsr:@supabase/supabase-js@2";

const sb = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});
const MAX = 25 * 1024 * 1024;
const UA = "Mozilla/5.0 (JabarOpen music copy)";
const APPKW: Record<string, RegExp> = {
  FH: /(floor|free ?hand|tanpa ?alat|\bfh\b|freehand)/i,
  HOOP: /(hoop|simpai)/i,
  BALL: /(ball|bola)/i,
  CLUBS: /(club|gada)/i,
  RIBBON: /(ribbon|pita)/i,
};
const AUDIO = /\.(mp3|m4a|wav|aac|ogg|mp4|mpeg)$/i;

function sniff(b: Uint8Array): { ext: string; mime: string } | null {
  const s4 = String.fromCharCode(...b.slice(0, 4));
  if (s4.startsWith("ID3") || (b[0] === 0xff && (b[1] & 0xe0) === 0xe0)) return { ext: "mp3", mime: "audio/mpeg" };
  if (String.fromCharCode(...b.slice(4, 8)) === "ftyp") return { ext: "m4a", mime: "audio/mp4" };
  if (s4 === "RIFF") return { ext: "wav", mime: "audio/wav" };
  if (s4 === "OggS") return { ext: "ogg", mime: "audio/ogg" };
  if (b[0] === 0x1a && b[1] === 0x45 && b[2] === 0xdf && b[3] === 0xa3) return { ext: "webm", mime: "audio/webm" };
  return null;
}

async function download(id: string) {
  const r = await fetch(`https://drive.usercontent.google.com/download?id=${encodeURIComponent(id)}&export=download&confirm=t`, {
    headers: { "user-agent": UA },
    redirect: "follow",
  });
  if (!r.ok) return { err: `Drive menjawab ${r.status}. Kemungkinan berkas belum dibagikan "Siapa saja yang memiliki link".` };
  const len = Number(r.headers.get("content-length") || 0);
  if (len > MAX) return { err: `Berkas terlalu besar (${Math.round(len / 1048576)} MB, maks 25 MB).` };
  const buf = new Uint8Array(await r.arrayBuffer());
  if (buf.byteLength > MAX) return { err: "Berkas terlalu besar (maks 25 MB)." };
  const kind = sniff(buf);
  if (!kind) {
    const head = new TextDecoder().decode(buf.slice(0, 400)).toLowerCase();
    if (head.includes("<html")) return { err: 'Tidak bisa diunduh: berkas belum dibagikan publik ("Siapa saja yang memiliki link") atau bukan berkas audio.' };
    return { err: "Berkas bukan audio yang dikenal (MP3/M4A/WAV)." };
  }
  const cd = r.headers.get("content-disposition") || "";
  const m = cd.match(/filename\*?=(?:UTF-8'')?"?([^";]+)"?/i);
  return { buf, ...kind, name: m ? decodeURIComponent(m[1]) : null };
}

async function listFolder(fid: string) {
  const r = await fetch(`https://drive.google.com/embeddedfolderview?id=${encodeURIComponent(fid)}`, { headers: { "user-agent": UA } });
  if (!r.ok) return { err: `Folder tidak bisa dibuka (${r.status}). Kemungkinan belum dibagikan publik.` };
  const html = await r.text();
  const out: { id: string; title: string }[] = [];
  const re = /id="entry-([A-Za-z0-9_-]+)"[\s\S]*?class="flip-entry-title">([^<]*)</g;
  let m;
  while ((m = re.exec(html))) out.push({ id: m[1], title: m[2].replace(/&amp;/g, "&").replace(/&#39;/g, "'").trim() });
  if (!out.length && /accounts\.google\.com|ServiceLogin/i.test(html)) return { err: "Folder belum dibagikan publik." };
  return { files: out };
}

Deno.serve(async (req) => {
  const key = req.headers.get("x-job-key") || "";
  const n = Math.min(5, Math.max(1, Number(new URL(req.url).searchParams.get("n") || 3)));
  const { data: jobs, error } = await sb.rpc("music_job_claim", { p_key: key, p_n: n });
  if (error) return new Response(JSON.stringify({ error: error.message }), { status: 403 });
  const done: unknown[] = [];
  for (const j of (jobs || []) as { entry_id: string; apparatus: string; kind: string; drive_id: string }[]) {
    const save = (o: Record<string, unknown>) =>
      sb.rpc("music_job_save", {
        p_key: key, p_entry: j.entry_id, p_app: j.apparatus, p_status: o.status, p_path: o.path ?? null, p_name: o.name ?? null,
        p_bytes: o.bytes ?? null, p_mime: o.mime ?? null, p_note: o.note ?? null, p_candidates: o.candidates ?? null,
      });
    try {
      let fileId = j.drive_id;
      let note: string | null = null;
      if (j.kind === "folder") {
        const f = await listFolder(j.drive_id);
        if ("err" in f) { await save({ status: "fail", note: f.err }); done.push([j.entry_id, j.apparatus, "fail"]); continue; }
        const aud = f.files!.filter((x) => AUDIO.test(x.title));
        const pool = aud.length ? aud : f.files!;
        let pick = pool.length === 1 ? pool[0] : null;
        if (!pick && pool.length > 1) {
          const kw = pool.filter((x) => APPKW[j.apparatus]?.test(x.title));
          if (kw.length === 1) { pick = kw[0]; note = `Dipilih otomatis dari folder (${pool.length} berkas) karena namanya cocok dengan alat. Mohon dicek.`; }
        }
        if (!pick) {
          await save({ status: pool.length ? "pick" : "fail", note: pool.length ? `Folder berisi ${pool.length} berkas; pilih satu.` : "Folder kosong.", candidates: pool });
          done.push([j.entry_id, j.apparatus, pool.length ? "pick" : "fail"]);
          continue;
        }
        fileId = pick.id;
      }
      const d = await download(fileId);
      if ("err" in d) { await save({ status: "fail", note: d.err }); done.push([j.entry_id, j.apparatus, "fail"]); continue; }
      const path = `drive/${j.entry_id}/${j.apparatus}.${d.ext}`;
      const up = await sb.storage.from("musik").upload(path, d.buf!, { contentType: d.mime, upsert: true });
      if (up.error) { await save({ status: "retry", note: "Gagal simpan: " + up.error.message }); done.push([j.entry_id, j.apparatus, "retry"]); continue; }
      await save({ status: "ok", path, name: d.name, bytes: d.buf!.byteLength, mime: d.mime, note });
      done.push([j.entry_id, j.apparatus, "ok", d.buf!.byteLength]);
    } catch (e) {
      await save({ status: "retry", note: "Galat: " + String((e as Error).message || e).slice(0, 200) });
      done.push([j.entry_id, j.apparatus, "retry"]);
    }
  }
  return new Response(JSON.stringify({ processed: done.length, done }), { headers: { "content-type": "application/json" } });
});
