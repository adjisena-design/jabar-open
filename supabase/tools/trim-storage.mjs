#!/usr/bin/env node
/* =====================================================================
   Jabar Open 2026 — kurangi berkas Storage agar muat di Supabase Free (1 GB).

   Yang dihapus:
     * bucket "musik": semua berkas (musik lomba, ~889 MB, tidak dibackup)
     * bucket "dokumen": semua PDF (dokumen atlet, ~435 MB)
   Yang tetap: JPG di "dokumen" (pas foto, dipakai profil atlet & AIC),
   "bukti", "publik". Sisa sekitar 622 MB.

   JALANKAN HANYA SETELAH ZIP "Unduh berkas" dari Backup darurat tersimpan
   di Google Drive dan sudah dicoba dibuka.

   Pemakaian (di Terminal sendiri; service key jangan disimpan di repo):
     SUPABASE_URL="https://eyacnqlmhyyyatnlwhbe.supabase.co" \
     SUPABASE_SERVICE_KEY="..." node trim-storage.mjs            # uji coba: hanya daftar
     SUPABASE_URL=... SUPABASE_SERVICE_KEY=... node trim-storage.mjs --hapus
   ===================================================================== */
const base = (process.env.SUPABASE_URL || '').replace(/\/$/, '');
const key = process.env.SUPABASE_SERVICE_KEY;
const HAPUS = process.argv.includes('--hapus');
if (!base || !key) { console.error('Isi SUPABASE_URL dan SUPABASE_SERVICE_KEY.'); process.exit(1); }
const H = { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' };

async function list(bucket, prefix = '') {
  const out = [];
  for (let offset = 0; ; offset += 1000) {
    const r = await fetch(`${base}/storage/v1/object/list/${bucket}`, {
      method: 'POST', headers: H, body: JSON.stringify({ prefix, limit: 1000, offset, sortBy: { column: 'name', order: 'asc' } }),
    });
    if (!r.ok) throw new Error(`list ${bucket}/${prefix}: ${r.status} ${await r.text()}`);
    const rows = await r.json();
    for (const x of rows) {
      const p = prefix ? `${prefix}/${x.name}` : x.name;
      if (x.id === null) out.push(...await list(bucket, p)); // folder
      else out.push({ name: p, size: Number(x.metadata?.size) || 0 });
    }
    if (rows.length < 1000) return out;
  }
}

async function remove(bucket, names) {
  for (let i = 0; i < names.length; i += 100) {
    const r = await fetch(`${base}/storage/v1/object/${bucket}`, { method: 'DELETE', headers: H, body: JSON.stringify({ prefixes: names.slice(i, i + 100) }) });
    if (!r.ok) throw new Error(`hapus ${bucket}: ${r.status} ${await r.text()}`);
    process.stdout.write(`\r  ${bucket}: ${Math.min(i + 100, names.length)}/${names.length}`);
  }
  process.stdout.write('\n');
}

const mb = (b) => (b / 1048576).toFixed(0) + ' MB';
const musik = await list('musik');
const pdf = (await list('dokumen')).filter((f) => /\.pdf$/i.test(f.name));
const sum = (a) => a.reduce((s, f) => s + f.size, 0);
console.log(`musik: ${musik.length} berkas, ${mb(sum(musik))}`);
console.log(`dokumen PDF: ${pdf.length} berkas, ${mb(sum(pdf))}`);
if (!HAPUS) { console.log('\nUji coba saja. Tambahkan --hapus untuk menghapus.'); process.exit(0); }
await remove('musik', musik.map((f) => f.name));
await remove('dokumen', pdf.map((f) => f.name));
console.log('Selesai. Cek total di SQL: select sum((metadata->>\'size\')::bigint)/1048576 from storage.objects;');
