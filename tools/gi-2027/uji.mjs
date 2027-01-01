// Membuat halaman uji terkunci untuk ditaruh di cabang main pada subfolder sendiri.
// Pakai: GI_KODE=<kode> node tools/gi-2027/uji.mjs <folder-keluaran> [nama-subfolder]
// Kode TIDAK disimpan di repo: hanya dibaca dari variabel lingkungan saat merakit.
// Isi halaman (HTML) dienkripsi AES-GCM dengan kunci turunan PBKDF2 dari kode.
// Catatan: berkas pendukung (gambar, CSS, JS) di subfolder ini tetap bisa dibuka lewat alamat langsungnya.
import { webcrypto as wc } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

const kode = process.env.GI_KODE; const out = process.argv[2]; const sub = process.argv[3] || 'baru';
if (!kode || !out) { console.error('GI_KODE dan folder keluaran wajib ada'); process.exit(1); }
const ITER = 600000;
const BARU = ['assets/css/gi-2027.css', 'assets/css/gi-nav.css', 'assets/css/gi-app.css', 'assets/css/hasil.css', 'assets/js/gi-2027.js', 'assets/js/gi-nav.js', 'assets/js/gi-berita.js', 'assets/js/common.js', 'assets/js/hasil.js', 'assets/js/terima-kasih.js', 'assets/js/faq.js', 'assets/js/faq-widget.js', 'assets/doc/proposal-kemitraan-gi-jawa-barat.pdf', 'assets/video/hero-2027.mp4', 'assets/video/hero-2027-hp.mp4'];
const DIRS = ['assets/img/gi', 'assets/fonts', 'assets/data'];
const AKAR = ['hasil', 'status', 'startlist', 'atlet', 'faq', 'verifikasi', 'daftar', 'massal', 'susulan', 'pulih', 'musik', 'venue'];
const HALAMAN = ['index.html', ...AKAR.map((n) => n + '.html'), ...fs.readdirSync('berita').filter((f) => f.endsWith('.html')).map((f) => 'berita/' + f)];
const b64 = (u) => Buffer.from(u).toString('base64');
// berkas yang dibutuhkan halaman sesudah dibuka: diambil bersamaan dengan isi terenkripsi, supaya langsung tampil
function pramuat(html, nama) {
  const ke = (h) => /^https?:/.test(h) || nama.startsWith('berita/') ? h : h.startsWith(sub + '/') ? h.slice(sub.length + 1) : '../' + h;
  const o = [];
  for (const m of html.matchAll(/<link rel="preload"[^>]*>/g)) o.push(m[0].replace(/href="([^"]*)"/, (x, h) => `href="${ke(h)}"`));
  for (const m of html.matchAll(/<link rel="stylesheet" href="([^"]*)"/g)) o.push(`<link rel="preload" as="style" href="${ke(m[1])}">`);
  return o.join('\n') + '\n';
}

function salin(src, dst) { fs.mkdirSync(path.dirname(dst), { recursive: true }); fs.copyFileSync(src, dst); }
function jalan(d) { return fs.readdirSync(d, { withFileTypes: true }).flatMap((e) => e.isDirectory() ? jalan(path.join(d, e.name)) : [path.join(d, e.name)]); }
// alamat di dalam JS salinan: berkas yang berubah diambil dari subfolder uji, sisanya dari akar situs
function ubahJs(s) {
  for (const n of AKAR) if (n !== 'hasil') s = s.replaceAll(`['${n}.html', `, `['${sub}/${n}.html', `);
  for (const n of AKAR) s = s.replaceAll('${base}' + n + '.html', '${base}' + sub + '/' + n + '.html');
  s = s.replaceAll('%B%index.html', '%B%' + sub + '/').replaceAll('%B%berita/', '%B%' + sub + '/berita/');
  for (const n of AKAR) s = s.replaceAll('%B%' + n + '.html', '%B%' + sub + '/' + n + '.html');
  return s.replaceAll("'assets/img/gi/", `'${sub}/assets/img/gi/`).replaceAll("'assets/data/", `'${sub}/assets/data/`).replaceAll("'assets/video/hero-2027'", `'${sub}/assets/video/hero-2027'`)
    .replaceAll("'assets/js/terima-kasih.js", `'${sub}/assets/js/terima-kasih.js`)
    .replaceAll("['index.html', 'nav_home']", `['${sub}/', 'nav_home']`).replaceAll("['index.html#momen'", `['${sub}/#momen'`).replaceAll("['berita/', 'nav_news']", `['${sub}/berita/', 'nav_news']`).replaceAll("['hasil.html', 'nav_results']", `['${sub}/hasil.html', 'nav_results']`)
    .replaceAll('${base}index.html#', '${base}' + sub + '/#').replaceAll('href="${base}index.html"', 'href="${base}' + sub + '/"')
    .replaceAll("active === href ?", `active === href.replace('${sub}/', '') ?`)
    .replaceAll('var PRA_RENDER = true;', 'var PRA_RENDER = false;');
}
const PRA_ISI = `
;(function () {
  var s = {};
  function p(e) {
    var a = e.target.closest && e.target.closest('a[href]');
    if (!a || a.origin !== location.origin || a.pathname.indexOf('/${sub}/') < 0 || a.pathname === location.pathname || !/(\\.html|\\/)$/.test(a.pathname)) return;
    var m = /^(.*\\/)([^\\/]*)$/.exec(a.pathname), u = m[1] + 'isi-' + (m[2] || 'index.html').replace(/\\.html$/, '') + '.js';
    if (s[u]) return; s[u] = 1;
    var l = document.createElement('link'); l.rel = 'prefetch'; l.as = 'script'; l.href = u; document.head.appendChild(l);
  }
  document.addEventListener('pointerover', p, { passive: true }); document.addEventListener('touchstart', p, { passive: true });
})();
`;
// halaman berita ada satu folder lebih dalam dan memakai alamat relatif, tanpa <base>
function ubahBerita(s) {
  s = s.replace('<head>', '<head>\n<meta name="robots" content="noindex,nofollow,noarchive">');
  s = s.replaceAll('../assets/', '../../assets/');
  for (const f of BARU) s = s.replaceAll('../../' + f, '../' + f);
  for (const d of DIRS) s = s.replaceAll('../../' + d + '/', '../' + d + '/');
  return s.replaceAll('href="../index.html#', 'href="../#').replaceAll('href="../index.html"', 'href="../"');
}
function ubahHtml(s, nama) {
  if (nama.startsWith('berita/')) return ubahBerita(s);
  s = s.replace('<head>', '<head>\n<base href="../">\n<meta name="robots" content="noindex,nofollow,noarchive">');
  for (const f of BARU) s = s.replaceAll(f, sub + '/' + f);
  for (const d of DIRS) s = s.replaceAll(d + '/', sub + '/' + d + '/');
  s = s.replace(/href="#([^"]*)"/g, (m, h) => `href="${sub}/${nama === 'index.html' ? '' : nama}#${h}"`);
  s = s.replace(/href="berita\//g, `href="${sub}/berita/`).replace(/href="index\.html/g, `href="${sub}/`);
  for (const n of AKAR) s = s.replaceAll(`href="${n}.html`, `href="${sub}/${n}.html`);
  return s;
}
const KUNCI = (judul) => `<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex,nofollow,noarchive">
<title>${judul}</title>
IKON
<script>try{if(localStorage.getItem('gi-uji'))document.documentElement.className='ada'}catch(e){}</script>
PRAMUAT<style>
.ada form{display:none}
*{box-sizing:border-box}body{margin:0;min-height:100vh;display:grid;place-items:center;background:#fff;color:#13284A;font:17px/1.5 'Hanken Grotesk',system-ui,-apple-system,'Segoe UI',sans-serif}
form[hidden]{display:none}form{width:min(360px,calc(100% - 40px));text-align:center}
svg{width:54px;height:54px;margin-bottom:18px}
h1{font-size:26px;letter-spacing:-.03em;margin:0 0 6px}p{margin:0 0 20px;color:#34476a}
input{width:100%;min-height:58px;border-radius:999px;border:1.5px solid #13284A;font:inherit;font-size:24px;letter-spacing:.4em;text-align:center;padding:0 0 0 .4em;color:#13284A;background:#fff}
input:focus{outline:3px solid #FF5436;outline-offset:3px}
button{width:100%;min-height:54px;margin-top:12px;border:0;border-radius:999px;background:#13284A;color:#fff;font:inherit;font-weight:700;cursor:pointer}
button:disabled{opacity:.6}
#m{min-height:1.5em;margin:12px 0 0;color:#b42318;font-size:15px}
</style>
</head>
<body>
<form id="f" autocomplete="off">
  <svg viewBox="0 0 100 100" aria-hidden="true"><g fill="#FF5436">${[0, 1, 2, 3, 4, 5, 6, 7].map((k) => `<rect x="43.87" y="0" width="12.26" height="32" transform="rotate(${k * 45} 50 50)"/>`).join('')}</g></svg>
  <h1>Halaman uji</h1>
  <p>Masukkan enam angka kode akses.</p>
  <input id="k" inputmode="numeric" pattern="[0-9]*" maxlength="6" aria-label="Kode akses" autofocus>
  <button type="submit">Buka</button>
  <p id="m" role="alert"></p>
</form>
<script src="isi-NAMA.js"></script>
<script>
(function () {
  var D = window.GI_UJI, f = document.getElementById('f'), k = document.getElementById('k'), m = document.getElementById('m'), SS = 'gi-uji', H = document.documentElement;
  function u(s) { return Uint8Array.from(atob(s), function (c) { return c.charCodeAt(0); }); }
  function buka(raw) {
    return crypto.subtle.importKey('raw', raw, 'AES-GCM', false, ['decrypt']).then(function (key) { return crypto.subtle.decrypt({ name: 'AES-GCM', iv: u(D.iv) }, key, u(D.data)); })
      .then(function (buf) { try { localStorage.setItem(SS, btoa(String.fromCharCode.apply(null, new Uint8Array(raw)))); } catch (e) {} var h = new TextDecoder().decode(buf); document.open(); document.write(h); document.close(); });
  }
  function turunkan(kode) {
    return crypto.subtle.importKey('raw', new TextEncoder().encode(kode), 'PBKDF2', false, ['deriveBits'])
      .then(function (b) { return crypto.subtle.deriveBits({ name: 'PBKDF2', hash: 'SHA-256', salt: u(D.salt), iterations: D.iter }, b, 256); });
  }
  var simpan = null; try { simpan = localStorage.getItem(SS); } catch (e) {}
  // kunci tersimpan: sembunyikan formulir, lalu buka setelah halaman selesai dimuat (menulis ulang dokumen sebelum 'load' membuat skrip halaman tidak jalan)
  if (simpan) { f.hidden = true; var mulai = function () { setTimeout(function () { buka(u(simpan).buffer).catch(function () { try { localStorage.removeItem(SS); } catch (e) {} f.hidden = false; H.className = ''; }); }, 0); };
    if (document.readyState === 'complete') mulai(); else addEventListener('load', mulai); }
  f.addEventListener('submit', function (e) {
    e.preventDefault(); var b = f.querySelector('button'); b.disabled = true; m.textContent = '';
    turunkan(k.value.trim()).then(buka).catch(function () { m.textContent = 'Kode belum tepat.'; b.disabled = false; k.select(); });
  });
})();
</script>
</body>
</html>
`;

fs.mkdirSync(out, { recursive: true });
const salt = wc.getRandomValues(new Uint8Array(16));
const bits = await wc.subtle.deriveBits({ name: 'PBKDF2', hash: 'SHA-256', salt, iterations: ITER }, await wc.subtle.importKey('raw', new TextEncoder().encode(kode), 'PBKDF2', false, ['deriveBits']), 256);
const key = await wc.subtle.importKey('raw', bits, 'AES-GCM', false, ['encrypt']);
for (const nama of HALAMAN) {
  const html = ubahHtml(fs.readFileSync(nama, 'utf8'), nama);
  const iv = wc.getRandomValues(new Uint8Array(12));
  const data = new Uint8Array(await wc.subtle.encrypt({ name: 'AES-GCM', iv }, key, new TextEncoder().encode(html)));
  const n = path.basename(nama, '.html'); fs.mkdirSync(path.dirname(path.join(out, nama)), { recursive: true });
  fs.writeFileSync(path.join(path.dirname(path.join(out, nama)), `isi-${n}.js`), `window.GI_UJI=${JSON.stringify({ iter: ITER, salt: b64(salt), iv: b64(iv), data: b64(data) })};\n`);
  fs.writeFileSync(path.join(out, nama), KUNCI('Halaman uji · Gimnastik Indonesia (GI) Jawa Barat').replace('isi-NAMA.js', `isi-${n}.js`).replace('PRAMUAT', () => pramuat(html, nama)).replace('IKON', () => { const b = nama.startsWith('berita/') ? '../' : ''; return `<link rel="icon" type="image/png" href="${b}assets/img/gi/ikon/favicon.png">\n<link rel="apple-touch-icon" href="${b}assets/img/gi/ikon/apple-touch-icon.png">`; }));
}
for (const f of BARU) { if (f.endsWith('.js')) { fs.mkdirSync(path.dirname(path.join(out, f)), { recursive: true }); fs.writeFileSync(path.join(out, f), ubahJs(fs.readFileSync(f, 'utf8')) + (f.endsWith('gi-nav.js') ? PRA_ISI : '')); } else salin(f, path.join(out, f)); }
for (const d of DIRS) for (const f of jalan(d)) salin(f, path.join(out, f));
console.log('selesai:', out, jalan(out).length, 'berkas');
