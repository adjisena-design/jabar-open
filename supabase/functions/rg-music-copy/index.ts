// 13 Des 2026: menyalin musik Ritmik dari Google Drive (tautan pendaftar) ke bucket privat "musik".
// Dipanggil berulang oleh owner/Claude dengan header x-job-key; tiap panggilan memproses beberapa berkas saja,
// satu per satu, agar beban database dan Storage tetap kecil. Database hanya disentuh lewat 2 fungsi kecil.
import { createClient } from "jsr:@supabase/supabase-js@2";

// Kunci admin: secret key baru (SUPABASE_SECRET_KEYS, otomatis dari Supabase) bila ada; service_role lama hanya cadangan.
function adminKey(): string {
  try {
    const k = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}")?.default;
    if (typeof k === "string" && k) return k;
  } catch { /* pakai cadangan */ }
  return Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
}

const sb = createClient(Deno.env.get("SUPABASE_URL")!, adminKey(), {
  auth: { persistSession: false },
});
const MAX = 25 * 1024 * 1024;
const UA = "Mozilla/5.0 (JabarOpen music copy)";
const APPKW: Record<string, RegExp> = {
  FH: /(floor|free ?hand|tanpa ?alat|(^|[^a-z])fh([^a-z]|$)|freehand)/i,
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
  const out: { id: string; title: string; dir: boolean }[] = [];
  // jenis dibaca dari tautan entri (folder: /folders/, berkas: /file/d/), bukan dari nama: banyak MP3 klub tanpa ".mp3"
  const re = /id="entry-([A-Za-z0-9_-]+)"([\s\S]*?)class="flip-entry-title">([^<]*)</g;
  let m;
  while ((m = re.exec(html))) out.push({ id: m[1], dir: /\/folders\//.test(m[2]), title: m[3].replace(/&amp;/g, "&").replace(/&#39;/g, "'").replace(/\s+/g, " ").trim() });
  if (!out.length && /accounts\.google\.com|ServiceLogin/i.test(html)) return { err: "Folder belum dibagikan publik." };
  return { files: out };
}


const norm = (x: string) => x.toLowerCase().replace(/[\u2013\u2014]/g, "-").replace(/\s*-\s*/g, "-").replace(/\s+/g, " ").trim();
const tokens = (name: string) => norm(name).split(" ").filter((t) => t.length >= 3);
type Job = { entry_id: string; apparatus: string; kind: string; drive_id: string; level?: string; name?: string };
// Telusuri folder (maks 3 tingkat): berkas audio -> cocokkan nama atlet & alat; subfolder -> cocokkan nama atlet atau kelompok umur.
async function resolveFolder(fid: string, j: Job, depth: number, path: string): Promise<{ id: string; path: string; auto: boolean } | { err: string; cands?: unknown }> {
  const f = await listFolder(fid);
  if ("err" in f) return { err: f.err! };
  const files = f.files!;
  const nonDir = files.filter((x) => !x.dir);
  const aud = nonDir.filter((x) => AUDIO.test(x.title) || !/\.[a-z0-9]{2,4}$/i.test(x.title));
  const dirs = files.filter((x) => x.dir);
  const tk = tokens(j.name || "");
  const score = (t: string) => tk.filter((w) => norm(t).includes(w)).length;
  const best = <T extends { title: string }>(xs: T[]) => { const m = Math.max(0, ...xs.map((x) => score(x.title))); return m ? xs.filter((x) => score(x.title) === m) : []; };
  const hasApp = (t: string) => !!APPKW[j.apparatus]?.test(t);
  if (aud.length) {
    let pool = aud;
    const byName = best(pool); if (byName.length) pool = byName;
    if (pool.length > 1) { const byApp = pool.filter((x) => hasApp(x.title)); if (byApp.length) pool = byApp; }
    if (pool.length === 1 && (aud.length === 1 || byName.length || hasApp(pool[0].title))) return { id: pool[0].id, path: path + pool[0].title, auto: depth > 0 || aud.length > 1 };
    if (!dirs.length) return { err: `Folder berisi ${aud.length} berkas audio; pilih satu.`, cands: aud };
  }
  if (dirs.length && depth < 3) {
    const lv = norm(j.level || "");
    let next = best(dirs);
    if (next.length > 1) { const na = next.filter((x) => hasApp(x.title)); if (na.length) next = na; }
    if (!next.length && lv) next = dirs.filter((x) => norm(x.title) === lv || norm(x.title).includes(lv));
    if (!next.length) next = dirs.filter((x) => hasApp(x.title));
    if (!next.length && dirs.length === 1) next = dirs;
    if (next.length === 1) return resolveFolder(next[0].id, j, depth + 1, path + next[0].title + "/");
    return { err: `Folder berisi ${dirs.length} subfolder (${dirs.map((x) => x.title).slice(0, 6).join(", ")}); pilih berkasnya.`, cands: files };
  }
  return { err: files.length ? `Folder berisi ${files.length} berkas; pilih satu.` : `Folder kosong${path ? " (" + path.replace(/\/$/, "") + ")" : ""}.`, cands: files.length ? files : undefined };
}

Deno.serve(async (req) => {
  const key = req.headers.get("x-job-key") || "";
  const n = Math.min(5, Math.max(1, Number(new URL(req.url).searchParams.get("n") || 3)));
  const peek = new URL(req.url).searchParams.get("peek");
  if (peek) {
    const ok = await sb.rpc("music_job_save", { p_key: key, p_entry: "00000000-0000-0000-0000-000000000000", p_app: "X", p_status: "ok", p_path: null, p_name: null, p_bytes: null, p_mime: null, p_note: null, p_candidates: null });
    if (ok.error) return new Response("forbidden", { status: 403 });
    const r = await fetch(`https://drive.google.com/embeddedfolderview?id=${encodeURIComponent(peek)}`, { headers: { "user-agent": UA } });
    const html = await r.text();
    return new Response(JSON.stringify({ status: r.status, len: html.length, list: await listFolder(peek), sample: html.slice(0, 6000) }), { headers: { "content-type": "application/json" } });
  }
  const { data: jobs, error } = await sb.rpc("music_job_claim", { p_key: key, p_n: n });
  if (error) return new Response(JSON.stringify({ error: error.message }), { status: 403 });
  const done: unknown[] = [];
  for (const j of (jobs || []) as Job[]) {
    const save = (o: Record<string, unknown>) =>
      sb.rpc("music_job_save", {
        p_key: key, p_entry: j.entry_id, p_app: j.apparatus, p_status: o.status, p_path: o.path ?? null, p_name: o.name ?? null,
        p_bytes: o.bytes ?? null, p_mime: o.mime ?? null, p_note: o.note ?? null, p_candidates: o.candidates ?? null,
      });
    try {
      let fileId = j.drive_id;
      let note: string | null = null;
      if (j.kind === "folder") {
        const r = await resolveFolder(j.drive_id, j, 0, "");
        if ("err" in r) { await save({ status: r.cands ? "pick" : "fail", note: r.err, candidates: r.cands ?? null }); done.push([j.entry_id, j.apparatus, r.cands ? "pick" : "fail"]); continue; }
        fileId = r.id; note = r.auto ? `Dipilih otomatis dari folder: ${r.path}. Mohon dicek.` : null;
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
