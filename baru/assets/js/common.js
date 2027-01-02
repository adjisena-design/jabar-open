/* =====================================================================
   Jabar Open 2026 — fungsi bersama untuk semua halaman aplikasi
   Butuh: assets/js/config.js, assets/vendor/supabase-*.js
   ===================================================================== */
(function () {
  'use strict';
  const C = window.JO_CONFIG || {};
  const sb = window.supabase.createClient(C.supabaseUrl, C.supabaseKey, {
    auth: { persistSession: true, autoRefreshToken: true, storageKey: 'jo26-auth', detectSessionInUrl: false },
  });

  // ---------------- bahasa ----------------
  let lang = 'id';
  try { lang = localStorage.getItem('jo26-lang') || 'id'; } catch (e) {}
  const dict = { id: {}, en: {} };
  const langListeners = [];

  function addDict(d) {
    for (const k of Object.keys(d)) {
      dict.id[k] = d[k][0];
      dict.en[k] = d[k][1] !== undefined ? d[k][1] : d[k][0];
    }
  }
  // nilai aturan pendaftaran dari server (usia wali, menit bukti bayar, maks. atlet) dipakai di semua teks
  const ruleVars = { ga: 18, pm: 15, mx: 10 };
  function setRuleVars(o) { Object.assign(ruleVars, o || {}); }
  function t(key, vars) {
    let s = (dict[lang] && dict[lang][key]) || dict.id[key] || key;
    const all = Object.assign({}, ruleVars, vars || {});
    if (s.indexOf('{') >= 0) for (const v of Object.keys(all)) s = s.split('{' + v + '}').join(all[v]);
    return s;
  }
  function applyI18n(root) {
    (root || document).querySelectorAll('[data-i18n]').forEach((el) => { el.textContent = t(el.dataset.i18n); });
    (root || document).querySelectorAll('[data-i18n-html]').forEach((el) => { el.innerHTML = t(el.dataset.i18nHtml); });
    (root || document).querySelectorAll('[data-i18n-ph]').forEach((el) => { el.placeholder = t(el.dataset.i18nPh); });
    document.documentElement.lang = lang;
    document.querySelectorAll('.lang button').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.lang === lang)));
  }
  function setLang(l) {
    lang = l === 'en' ? 'en' : 'id';
    try { localStorage.setItem('jo26-lang', lang); } catch (e) {}
    applyI18n();
    langListeners.forEach((fn) => fn(lang));
  }
  function onLang(fn) { langListeners.push(fn); }

  addDict({
    nav_home: ['Beranda', 'Home'], nav_register: ['Daftar', 'Register'], nav_status: ['Cek status', 'Check status'],
    nav_startlist: ['Jadwal', 'Schedule'], nav_athletes: ['Atlet', 'Athletes'], nav_results: ['Hasil', 'Results'], nav_faq: ['FAQ', 'FAQ'], nav_partner: ['Mitra', 'Partners'], nav_contact: ['Kontak', 'Contact'], nav_moments: ['Momen', 'Moments'], nav_news: ['Berita', 'News'], footer_sec27: ['Sekretariat', 'Secretariat'], footer_built: ['Dibangun dan dikelola oleh', 'Built and maintained by'],
    menu: ['Menu', 'Menu'],
    footer_org: ['Diselenggarakan oleh Gimnastik Indonesia (GI) Jawa Barat', 'Organised by Gimnastik Indonesia (GI) West Java'],
    footer_contact: ['Pertanyaan pendaftaran', 'Registration questions'],
    footer_sec: ['Sekretariat KONI & GI Jawa Barat', 'KONI & GI West Java secretariat'],
    footer_jury: ['Pendaftaran juri', 'Judge application'], footer_verify: ['Verifikasi sertifikat', 'Verify a certificate'], footer_console: ['Konsol panitia', 'Committee console'],
    loading: ['Memuat…', 'Loading…'],
    err_network: ['Tidak bisa terhubung ke server. Periksa koneksi internet lalu coba lagi.', 'Cannot reach the server. Check your connection and try again.'],
    err_session: ['Sesi browser tidak bisa dibuat. Muat ulang halaman. Jika berulang, coba beberapa menit lagi.', 'Could not start a browser session. Reload the page; if it keeps happening, try again in a few minutes.'],
    status_menunggu_pembayaran: ['Menunggu pembayaran', 'Awaiting payment'],
    status_menunggu_verifikasi: ['Menunggu verifikasi', 'Awaiting verification'],
    status_lunas: ['Lunas', 'Paid'],
    status_perlu_perbaikan: ['Perlu perbaikan', 'Needs attention'],
    status_dibatalkan: ['Dibatalkan', 'Cancelled'],
    medal_emas: ['Emas', 'Gold'], medal_perak: ['Perak', 'Silver'], medal_perunggu: ['Perunggu', 'Bronze'],
    gender_M: ['Putra', 'Male'], gender_F: ['Putri', 'Female'],
  });

  // ---------------- format ----------------
  const fmtRp = (n) => 'Rp' + Number(n || 0).toLocaleString('id-ID');
  function fmtDate(d, opts) {
    if (!d) return '';
    const dt = typeof d === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(d) ? new Date(d + 'T00:00:00') : new Date(d);
    return dt.toLocaleDateString(lang === 'en' ? 'en-GB' : 'id-ID', opts || { day: 'numeric', month: 'long', year: 'numeric' });
  }
  function fmtDateTime(d) {
    if (!d) return '';
    return new Date(d).toLocaleString(lang === 'en' ? 'en-GB' : 'id-ID', { day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' });
  }
  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  }
  const statusClass = { menunggu_pembayaran: 'warn', menunggu_verifikasi: 'info', lunas: 'ok', perlu_perbaikan: 'bad', dibatalkan: '' };
  function statusPill(s) { return `<span class="pill ${statusClass[s] || ''}">${esc(t('status_' + s))}</span>`; }
  function amountHtml(total, uniqueCode) {
    const s = Number(total).toLocaleString('id-ID');
    if (!uniqueCode) return `<span class="amount">Rp${s}</span>`;
    const tail = s.slice(-3);
    return `<span class="amount">Rp${s.slice(0, -3)}<span class="uc">${tail}</span></span>`;
  }
  function compAge(birth, year) { return (year || 2026) - Number(String(birth).slice(0, 4)); }
  function isMinor(birth) {
    if (!birth) return false;
    const b = new Date(birth + 'T00:00:00'); const now = new Date();
    const age = Number(ruleVars.ga);
    const limit = new Date(b.getFullYear() + (Number.isFinite(age) ? age : 18), b.getMonth(), b.getDate());
    return limit > now;
  }

  // ---------------- server ----------------
  async function ensureSession() {
    const { data } = await sb.auth.getSession();
    if (data && data.session) return data.session.user.id;
    const res = await sb.auth.signInAnonymously();
    if (res.error) {
      const e = new Error(t('err_session') + ' (' + res.error.message + ')');
      e.cause = res.error; throw e;
    }
    return res.data.user.id;
  }
   /* ===== Turnstile — ditambahkan 2 November 2026 ===== */

// Fungsi yang dilewatkan Edge Function. Tambah entri di sini untuk melindungi endpoint lain.
// CATATAN: setiap halaman yang memanggil fungsi di daftar ini WAJIB punya widget Turnstile,
// kalau tidak fungsi itu akan selalu gagal di halaman tersebut.
const GUARDED_FN = {
  public_register: { action: 'register', map: (a) => a },
};

let joTsToken = null;
let joTsAt = 0;                 // kapan token terakhir diterima (ms)
const JO_TS_MAX_AGE = 240000;   // token Turnstile berlaku 300 dtk; perbarui bila lebih tua dari 4 menit

window.joTurnstileOk = function (token) {
  joTsToken = token;
  joTsAt = Date.now();
  document.dispatchEvent(new CustomEvent('jo:turnstile', { detail: { ready: true } }));
};

window.joTurnstileGone = function () {
  joTsToken = null;
  document.dispatchEvent(new CustomEvent('jo:turnstile', { detail: { ready: false } }));
};

function joTurnstileReset() {
  joTsToken = null;
  try { if (window.turnstile) window.turnstile.reset(); } catch (e) {}
}

// 4 Nov 2026: tab di latar belakang / ponsel tidur menahan timer auto-refresh Turnstile, sehingga
// widget tampil "Berhasil!" padahal tokennya sudah kedaluwarsa (Cloudflare: timeout-or-duplicate).
// Sebelum kirim: bila token kosong atau tua, minta token baru dan tunggu (maks. 20 dtk).
function joFreshToken() {
  if (joTsToken && Date.now() - joTsAt < JO_TS_MAX_AGE) return Promise.resolve(joTsToken);
  joTurnstileReset();
  return new Promise((resolve, reject) => {
    const done = (ok) => { clearTimeout(timer); document.removeEventListener('jo:turnstile', on); ok ? resolve(joTsToken) : reject(new Error('Verifikasi keamanan belum selesai. Tunggu tanda "Berhasil!" di bawah formulir, lalu tekan Kirim lagi. Isian Anda tidak hilang.')); };
    const on = (e) => { if (e.detail && e.detail.ready && joTsToken) done(true); };
    const timer = setTimeout(() => done(false), 20000);
    document.addEventListener('jo:turnstile', on);
  });
}

async function rpcGuarded(fn, args, retried) {
  const spec = GUARDED_FN[fn];

  await ensureSession();
  const { data: { session } } = await sb.auth.getSession();
  if (!session) throw new Error('Sesi browser belum siap. Muat ulang halaman.');

  const token = await joFreshToken();

  let res, out;
  try {
    res = await fetch(JO_CONFIG.supabaseUrl + '/functions/v1/guarded-submit', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ' + session.access_token,
        'apikey': JO_CONFIG.supabaseKey,
      },
      body: JSON.stringify({
        action: spec.action,
        turnstile_token: token,
        payload: spec.map(args || {}),
      }),
    });
    out = await res.json();
  } catch (e) {
    joTurnstileReset();
    throw new Error('Gagal menghubungi server. Periksa koneksi lalu coba lagi.');
  }

  // Token Turnstile sekali pakai: selalu bersihkan setelah dicoba, berhasil atau gagal.
  joTurnstileReset();

  // Token ditolak Cloudflare (kedaluwarsa/ganda): ambil token baru dan coba sekali lagi otomatis.
  if (res.status === 403 && !retried) return rpcGuarded(fn, args, true);

  if (!res.ok) {
    // Bentuk error dibuat sama persis dengan rpc() asli: message + hint + code,
    // supaya penanganan error di daftar.js tidak perlu diubah sama sekali.
    const err = new Error((out && out.message) || 'Permintaan gagal.');
    if (out && out.hint) err.hint = out.hint;
    if (out && out.code) err.code = out.code;
    throw err;
  }
  return out;
}

/* ===== akhir blok Turnstile ===== */
  async function rpc(fn, args) {
     if (GUARDED_FN[fn]) return await rpcGuarded(fn, args);   // <-- HANYA baris ini yang baru
    let res;
    try { res = await sb.rpc(fn, args || {}); }
    catch (e) { throw new Error(t('err_network')); }
    if (res.error) {
      const msg = res.error.message || '';
      const e = new Error(/Failed to fetch|NetworkError|fetch failed/i.test(msg) ? t('err_network') : msg);
      e.hint = res.error.hint; e.code = res.error.code; throw e;
    }
    return res.data;
  }

  // ---------------- unggah berkas ----------------
  const MAX_BYTES = 5 * 1024 * 1024;
  function loadImage(file) {
    return new Promise((resolve, reject) => {
      const url = URL.createObjectURL(file);
      const img = new Image();
      img.onload = () => { URL.revokeObjectURL(url); resolve(img); };
      img.onerror = () => { URL.revokeObjectURL(url); reject(new Error('img')); };
      img.src = url;
    });
  }
  async function compressImage(file, maxSide, quality) {
    const img = await loadImage(file);
    const scale = Math.min(1, (maxSide || 1600) / Math.max(img.naturalWidth, img.naturalHeight));
    const w = Math.round(img.naturalWidth * scale), h = Math.round(img.naturalHeight * scale);
    const cv = document.createElement('canvas'); cv.width = w; cv.height = h;
    const ctx = cv.getContext('2d'); ctx.fillStyle = '#fff'; ctx.fillRect(0, 0, w, h); ctx.drawImage(img, 0, 0, w, h);
    return await new Promise((r) => cv.toBlob(r, 'image/jpeg', quality || 0.82));
  }
  // pas foto kecil 3:4 (dipotong di tengah) sebagai data URL JPEG, untuk kartu atlet
  async function photoThumb(file) {
    const img = await loadImage(file);
    const W = 240, H = 320, sw = img.naturalWidth, sh = img.naturalHeight;
    const r = Math.max(W / sw, H / sh), dw = sw * r, dh = sh * r;
    const cv = document.createElement('canvas'); cv.width = W; cv.height = H;
    const ctx = cv.getContext('2d'); ctx.fillStyle = '#fff'; ctx.fillRect(0, 0, W, H);
    ctx.drawImage(img, (W - dw) / 2, (H - dh) / 2, dw, dh);
    return cv.toDataURL('image/jpeg', 0.8);
  }
  addDict({
    up_type: ['Format berkas harus JPG, PNG, WEBP, atau PDF.', 'File must be JPG, PNG, WEBP or PDF.'],
    up_size: ['Ukuran berkas maksimal 5 MB.', 'Maximum file size is 5 MB.'],
    up_fail: ['Unggah gagal: {m}', 'Upload failed: {m}'],
  });
  async function uploadFile(bucket, file) {
    const uid = await ensureSession();
    let blob = file, type = file.type, ext;
    if (/^image\/(jpeg|png|webp|heic|heif)$/i.test(type) || /\.(jpe?g|png|webp|heic)$/i.test(file.name)) {
      try { blob = await compressImage(file, 1800, 0.82); type = 'image/jpeg'; ext = 'jpg'; }
      catch (e) { if (!/^image\/(jpeg|png|webp)$/.test(type)) throw new Error(t('up_type')); ext = type.split('/')[1].replace('jpeg', 'jpg'); }
    } else if (type === 'application/pdf' || /\.pdf$/i.test(file.name)) {
      type = 'application/pdf'; ext = 'pdf';
    } else {
      throw new Error(t('up_type'));
    }
    if (blob.size > MAX_BYTES) throw new Error(t('up_size'));
    const rand = Math.random().toString(36).slice(2, 8);
    const path = `${uid}/${Date.now().toString(36)}-${rand}.${ext}`;
    const buf = await blob.arrayBuffer();
    const { error } = await sb.storage.from(bucket).upload(path, buf, { contentType: type, upsert: false });
    if (error) throw new Error(t('up_fail', { m: error.message }));
    return { path, type, size: blob.size };
  }

  // ---------------- tampilan umum ----------------
  function toast(msg, kind) {
    const el = document.createElement('div');
    el.className = 'toast' + (kind === 'bad' ? ' bad' : '');
    el.setAttribute('role', kind === 'bad' ? 'alert' : 'status');
    el.textContent = msg;
    document.body.appendChild(el);
    setTimeout(() => el.remove(), kind === 'bad' ? 6000 : 3200);
  }
  // Halaman bergaya Identitas Visual 2027 (body.gi27): logo GI Jawa Barat dan menu lengkap seperti beranda.
  const GI27 = () => document.body.classList.contains('gi27');
  const STAR27 = '<svg viewBox="0 0 100 100" aria-hidden="true" focusable="false"><g fill="#FF5436">' + [0, 1, 2, 3, 4, 5, 6, 7].map((k) => `<rect x="43.87" y="0" width="12.26" height="32" transform="rotate(${k * 45} 50 50)"/>`).join('') + '</g></svg>';
  function header(active) {
    const base = relRoot();
    const g = GI27();
    const links = g ? [['baru/', 'nav_home'], ['baru/#momen', 'nav_moments'], ['baru/berita/', 'nav_news'], ['baru/hasil.html', 'nav_results'], ['baru/atlet.html', 'nav_athletes'], ['baru/verifikasi.html', 'footer_verify']].concat(['baru/startlist.html', 'status.html'].includes(active) ? [[active, active === 'status.html' ? 'nav_status' : 'nav_startlist']] : [])
      : [['baru/', 'nav_home'], ['baru/daftar.html', 'nav_register'], ['baru/status.html', 'nav_status'], ['baru/startlist.html', 'nav_startlist'], ['baru/atlet.html', 'nav_athletes'], ['baru/hasil.html', 'nav_results']];
    const tail = g ? `<a href="${base}baru/#mitra" data-i18n="nav_partner"></a><a href="${base}baru/#kontak" data-i18n="nav_contact"></a>` : '';
    // halaman bergaya 2027 memakai menu seragam (assets/js/gi-nav.js), sama persis dengan beranda dan berita
    if (g && window.GINav) {
      const nv = window.GINav.pasang(base);
      nv.querySelectorAll('[data-lang]').forEach((b) => b.addEventListener('click', () => setLang(b.dataset.lang)));
      return;
    }
    const h = document.createElement('header');
    h.className = 'topbar';
    h.innerHTML = `<div class="topbar-in">
      <a class="brand" href="${base}baru/">${g ? `<img src="${base}assets/img/brand/gi-jabar.webp" alt="Gimnastik Indonesia Jawa Barat" width="520" height="248">` : `<img src="${base}assets/img/brand/jabar-open.webp" alt="" width="360" height="246"><span>Jabar Open 2026</span>`}</a>
      <button class="menu-btn" type="button" aria-expanded="false" aria-controls="topnav" data-i18n="menu">Menu</button>
      <nav class="topnav" id="topnav">
        ${links.map(([href, key]) => `<a href="${base}${href}" data-i18n="${key}" ${active === href.replace('baru/', '') ? 'aria-current="page"' : ''}${href === 'atlet.html' && active !== href ? ' data-athletes-nav hidden' : ''}></a>`).join('')}
        <a href="${base}baru/faq.html" data-i18n="nav_faq" data-faq-nav ${active === 'faq.html' ? 'aria-current="page"' : 'hidden'}></a>${tail}
        <span class="lang" role="group" aria-label="Bahasa / Language"><button type="button" data-lang="id">ID</button><button type="button" data-lang="en">EN</button></span>
      </nav></div>`;
    document.body.prepend(h);
    h.querySelector('.menu-btn').addEventListener('click', (e) => {
      const nav = h.querySelector('.topnav'); const open = nav.classList.toggle('open');
      e.currentTarget.setAttribute('aria-expanded', String(open));
    });
    h.querySelectorAll('.lang button').forEach((b) => b.addEventListener('click', () => setLang(b.dataset.lang)));
    // tautan Atlet hanya tampil setelah direktori atlet dibuka (otomatis 12 Des atau dari konsol)
    if (active !== 'atlet.html') rpc('public_athletes_open').then((on) => { if (on) h.querySelectorAll('[data-athletes-nav]').forEach((a) => { a.hidden = false; }); }).catch(() => {});
    // tautan FAQ hanya tampil bila sudah ada pertanyaan terbit
    if (active !== 'faq.html' && window.JOFaq) window.JOFaq.count().then((n) => { if (n > 0) h.querySelectorAll('[data-faq-nav]').forEach((a) => { a.hidden = false; }); }).catch(() => {});
  }
  function footer() {
    const base = relRoot();
    const f = document.createElement('footer');
    f.className = 'footer';
    if (GI27()) {
      f.innerHTML = `<div class="footer-in">
      <div class="logos"><img src="${base}assets/img/logo-koni-gi.png?v=2" alt="KONI Jawa Barat dan Gimnastik Indonesia Jawa Barat" width="773" height="240"><img class="jo" src="${base}assets/img/brand/jabar-open.webp" alt="Jabar Open" width="360" height="246"></div>
      <div><div data-i18n="footer_org"></div>
      <address><span data-i18n="footer_sec27"></span>: Jl. Tera No. 24, Bandung</address>
      <div><span data-i18n="footer_contact"></span>: <a href="mailto:info@gimnastikjabar.or.id">info@gimnastikjabar.or.id</a> · Instagram <a href="https://www.instagram.com/gimnastikjabar/" target="_blank" rel="noopener">@gimnastikjabar</a></div>
      <div><a href="${base}baru/verifikasi.html" data-i18n="footer_verify"></a> · <a href="${base}panitia/" data-i18n="footer_console"></a></div>
      <div class="f-built"><span data-i18n="footer_built"></span> <a href="https://adjisena.com" target="_blank" rel="noopener">Daffa Adjisena, M.B.A.</a></div></div>
      </div>`;
      document.body.appendChild(f); return;
    }
    f.innerHTML = `<div class="footer-in">
      <div class="logos"><img class="jo" src="${base}assets/img/brand/jabar-open.webp" alt="Jabar Open" width="360" height="246"><img src="${base}assets/img/logo-koni-gi.png?v=2" alt="KONI Jawa Barat dan Gimnastik Indonesia Jawa Barat" width="773" height="240"></div>
      <div><div data-i18n="footer_org"></div>
      <div><span data-i18n="footer_contact"></span>: <a href="mailto:info@gimnastikjabar.or.id">info@gimnastikjabar.or.id</a> · Instagram <a href="https://www.instagram.com/gimnastikjabar/" target="_blank" rel="noopener">@gimnastikjabar</a></div>
      <div><a href="${base}juri.html" data-i18n="footer_jury"></a> · <a href="${base}baru/verifikasi.html" data-i18n="footer_verify"></a> · <a href="${base}panitia/" data-i18n="footer_console"></a></div>
      <address><span data-i18n="footer_sec"></span>: Jl. Padjajaran No. 37A, Pasir Kaliki, Kec. Cicendo, Kota Bandung 40171</address></div>
      </div>`;
    document.body.appendChild(f);
  }
  function relRoot() { return document.body.dataset.root || ''; }
  function qs(name) { return new URLSearchParams(location.search).get(name); }

  // ---------------- QR & PDF ----------------
  function siteUrl() { return (C.siteUrl || (location.origin + location.pathname.replace(/[^/]*$/, ''))).replace(/\/?$/, '/'); }
  function qrMatrix(text) {
    const q = window.qrcode(0, 'M'); q.addData(text); q.make();
    const n = q.getModuleCount(); const m = [];
    for (let r = 0; r < n; r++) { m.push([]); for (let c = 0; c < n; c++) m[r].push(q.isDark(r, c)); }
    return m;
  }
  function qrSvg(text, size) {
    const m = qrMatrix(text); const n = m.length; const q = 2; const s = size || 160;
    let rects = '';
    for (let r = 0; r < n; r++) for (let c = 0; c < n; c++) if (m[r][c]) rects += `M${c + q},${r + q}h1v1h-1z`;
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${n + 2 * q} ${n + 2 * q}" width="${s}" height="${s}" shape-rendering="crispEdges" role="img" aria-label="QR"><rect width="100%" height="100%" fill="#fff"/><path d="${rects}" fill="#13284a"/></svg>`;
  }
  function pdfQr(doc, text, x, y, size) {
    const m = qrMatrix(text); const n = m.length; const cell = size / n;
    doc.setFillColor(255, 255, 255); doc.rect(x - 1.5, y - 1.5, size + 3, size + 3, 'F');
    doc.setFillColor(19, 40, 74);
    for (let r = 0; r < n; r++) for (let c = 0; c < n; c++) if (m[r][c]) doc.rect(x + c * cell, y + r * cell, cell + 0.02, cell + 0.02, 'F');
  }
  const imgCache = {};
  async function imgData(src) {
    if (imgCache[src]) return imgCache[src];
    const res = await fetch(src); const blob = await res.blob();
    const data = await new Promise((r) => { const fr = new FileReader(); fr.onload = () => r(fr.result); fr.readAsDataURL(blob); });
    const dims = await new Promise((r) => { const i = new Image(); i.onload = () => r({ w: i.naturalWidth, h: i.naturalHeight }); i.src = data; });
    imgCache[src] = { data, ...dims };
    return imgCache[src];
  }
  const DISC_DATES = { MAG: '12–15 Desember 2026', WAG: '12–15 Desember 2026', RG: '16–18 Desember 2026', AER: '19–20 Desember 2026' };
  const DISC_NAME = { MAG: 'Artistik Putra', WAG: 'Artistik Putri', RG: 'Ritmik', AER: 'Aerobik' };

  // Athlete Identification Card (AIC) — kartu digital, ditunjukkan di venue (tidak perlu dicetak)
  async function ticketPdf(t_, docIn) {
    if (window.__joVendors) await window.__joVendors;
    const { jsPDF } = window.jspdf;
    const doc = docIn || new jsPDF({ unit: 'mm', format: 'a5', orientation: 'portrait' });
    if (docIn) doc.addPage('a5', 'portrait');
    const W = 148;
    // logo putih langsung di atas pita navy (tanpa kotak putih): Jabar Open | GI Jawa Barat
    const logo = await imgData(relRoot() + 'assets/img/brand/jabar-open-white.png');
    const gi = await imgData(relRoot() + 'assets/img/brand/gi-jabar-white.png');
    doc.setFillColor(19, 40, 74); doc.rect(0, 0, W, 46, 'F');
    doc.setFillColor(228, 200, 125); doc.rect(0, 46, W, 2.2, 'F');
    const lh = 25, lw = lh * logo.w / logo.h; doc.addImage(logo.data, 'PNG', 11, 10.5, lw, lh, 'jo-logo-w', 'FAST');
    const dx = 11 + lw + 5; doc.setDrawColor(90, 115, 160); doc.setLineWidth(0.35); doc.line(dx, 12, dx, 34);
    const gw = 31, gh = gw * gi.h / gi.w; doc.addImage(gi.data, 'PNG', dx + 5, 23 - gh / 2, gw, gh, 'gi-logo-w', 'FAST');
    const tx = W - 10;
    doc.setTextColor(168, 191, 224); doc.setFont('helvetica', 'normal'); doc.setFontSize(7.6);
    doc.text('Athlete Identification Card (AIC)', tx, 15, { align: 'right' });
    doc.setTextColor(255, 255, 255); doc.setFont('helvetica', 'bold'); doc.setFontSize(14);
    doc.text('Jabar Open 2026', tx, 22.5, { align: 'right' });
    doc.setFont('helvetica', 'normal'); doc.setFontSize(8.8);
    doc.text(DISC_NAME[t_.discipline] || t_.discipline, tx, 29, { align: 'right' });
    doc.text(DISC_DATES[t_.discipline] || '', tx, 34, { align: 'right' });

    // pas foto (3:4) di kanan
    const px = W - 12 - 33, py = 55, pw = 33, ph = 44;
    doc.setDrawColor(205, 214, 228); doc.setLineWidth(0.4); doc.rect(px - 0.6, py - 0.6, pw + 1.2, ph + 1.2);
    if (t_.photo) { try { doc.addImage(t_.photo, 'JPEG', px, py, pw, ph, undefined, 'FAST'); } catch (e) { /* lewati bila gagal */ } }
    else { doc.setFillColor(244, 246, 250); doc.rect(px, py, pw, ph, 'F'); doc.setFontSize(7); doc.setTextColor(140, 150, 170); doc.text(t_.docs_missing && t_.docs_missing.length ? ['Pas foto', 'belum diunggah'] : 'Pas foto', px + pw / 2, py + ph / 2, { align: 'center' }); }

    const tw = px - 12 - 6;
    doc.setTextColor(91, 107, 136); doc.setFont('helvetica', 'normal'); doc.setFontSize(9); doc.text('Nomor atlet', 12, 60);
    doc.setTextColor(19, 40, 74); doc.setFont('helvetica', 'bold'); doc.setFontSize(34);
    doc.text(t_.athlete_no || '-', 12, 74);
    doc.setFontSize(14); const nameLines = doc.splitTextToSize(t_.name, tw); doc.text(nameLines, 12, 84);
    let y = 84 + nameLines.length * 6;
    doc.setFont('helvetica', 'normal'); doc.setFontSize(10); doc.setTextColor(52, 71, 106);
    const clubL = doc.splitTextToSize(t_.club || 'Perorangan', tw); doc.text(clubL, 12, y); y = Math.max(y + clubL.length * 4.6 + 4, py + ph + 6);
    doc.setTextColor(91, 107, 136); doc.setFontSize(8.5); doc.text('Kategori', 12, y); y += 5;
    doc.setTextColor(19, 40, 74); doc.setFontSize(10.5);
    (t_.categories || []).forEach((c) => { const l = doc.splitTextToSize(c, W - 24); doc.text(l, 12, y); y += l.length * 5 + 1.5; });
    y += 2;
    if (t_.start) {
      doc.setTextColor(91, 107, 136); doc.setFontSize(8.5); doc.text('Jadwal tampil', 12, y); y += 5;
      doc.setTextColor(19, 40, 74); doc.setFontSize(10.5); doc.text(doc.splitTextToSize(t_.start, W - 24), 12, y);
    }
    // QR + status
    const qy = 144, qs_ = 34; pdfQr(doc, siteUrl() + 'verifikasi.html?c=' + t_.ticket_code, 12, qy, qs_);
    doc.setFillColor(230, 245, 236); doc.roundedRect(52, qy, 84, 13, 2, 2, 'F');
    doc.setTextColor(27, 127, 71); doc.setFont('helvetica', 'bold'); doc.setFontSize(12.5);
    doc.text('Lunas', 56, qy + 8.6);
    doc.setFont('helvetica', 'normal'); doc.setFontSize(8.5); doc.setTextColor(52, 71, 106);
    doc.text('Kode pendaftaran ' + t_.submission_code, 76, qy + 8.4);
    doc.setTextColor(91, 107, 136); doc.setFontSize(7.8);
    doc.text(doc.splitTextToSize('Kode verifikasi ' + t_.ticket_code + '. Panitia memindai QR ini; data dan pas foto atlet tampil di layar untuk dicocokkan.', 84), 52, qy + 19);
    doc.text(doc.splitTextToSize('Gymnasium Arcamanik, Jl. Pacuan Kuda No. 15b, Kota Bandung.', 84), 52, qy + 29);
    const miss = (t_.docs_missing || []).filter(Boolean);
    if (miss.length) {
      // pendaftaran massal: berkas boleh menyusul; AIC tetap terbit dengan tanda ini sampai berkas lengkap
      doc.setFillColor(253, 236, 232); doc.setDrawColor(222, 150, 135); doc.roundedRect(12, 181, W - 24, 10, 2, 2, 'FD');
      doc.setTextColor(170, 52, 30); doc.setFont('helvetica', 'bold'); doc.setFontSize(8);
      doc.text(doc.splitTextToSize('BERKAS BELUM LENGKAP: ' + miss.join(', '), W - 30)[0], 15, 185.2);
      doc.setFont('helvetica', 'normal'); doc.setFontSize(7.3);
      doc.text('Lengkapi sebelum kejuaraan; AIC diperbarui setelah berkas lengkap.', 15, 188.8);
    } else if (t_.bpjs_missing) {
      // tanda bagi panitia — BPJS Ketenagakerjaan belum diunggah saat pendaftaran
      doc.setFillColor(253, 243, 220); doc.setDrawColor(228, 200, 125); doc.roundedRect(12, 181, W - 24, 10, 2, 2, 'FD');
      doc.setTextColor(154, 98, 0); doc.setFont('helvetica', 'bold'); doc.setFontSize(8);
      doc.text('BPJS Ketenagakerjaan: BELUM DIUNGGAH', 15, 185.2);
      doc.setFont('helvetica', 'normal'); doc.setFontSize(7.3);
      doc.text('Wajib dibawa ke meja panitia di venue sebelum bertanding.', 15, 188.8);
    }
    doc.setDrawColor(223, 228, 238); doc.setLineWidth(0.2); doc.line(12, 194, W - 12, 194);
    doc.setTextColor(91, 107, 136); doc.setFont('helvetica', 'normal'); doc.setFontSize(7.3);
    doc.text(doc.splitTextToSize('Tunjukkan AIC ini dalam bentuk digital (ponsel) di venue; tidak perlu dicetak. Tidak ada registrasi ulang; datang sesuai jadwal di Instagram @gimnastikjabar dan situs Jabar Open 2026.', W - 24), 12, 198);
    if (t_.registered_by) {
      doc.setFontSize(7); doc.setTextColor(120, 132, 155);
      doc.text('Didaftarkan oleh: ' + t_.registered_by, 12, 206);
    }
    if (t_.reissued_at) {
      // AIC diterbitkan ulang setelah panitia mengganti pas foto/berkas; kode QR tetap sama
      const d = new Date(t_.reissued_at).toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'Asia/Jakarta' });
      doc.setFont('helvetica', 'bold'); doc.setFontSize(7); doc.setTextColor(154, 98, 0);
      doc.text('Diterbitkan ulang ' + d, W - 12, 206, { align: 'right' });
      doc.setFont('helvetica', 'normal');
    }
    return doc;
  }

  // Nama berkas logo Puspreska di assets/img/. Kosongkan ('') selama logonya belum diterima.
  const CERT_PUSPRESKA = '';
  async function certificatePdf(c, docIn) {
    if (window.__joVendors) await window.__joVendors;
    const { jsPDF } = window.jspdf;
    const doc = docIn || new jsPDF({ unit: 'mm', format: 'a4', orientation: 'landscape' });
    if (docIn) doc.addPage('a4', 'landscape');
    const W = 297, H = 210;
    const [logo, gi, koni, fgi, deco] = await Promise.all(['logo-jabar-open.png', 'logo-gi-jabar-cert.png', 'logo-koni-jabar.png', 'logo-fgi.png', 'cert-deco.png']
      .map((f) => imgData(relRoot() + 'assets/img/' + f + '?v=5')));
    // Logo Puspreska: tempatnya di tengah atas. Selama berkasnya (assets/img/logo-puspreska.png) belum ada, tempat itu kosong.
    const pus = CERT_PUSPRESKA ? await imgData(relRoot() + 'assets/img/' + CERT_PUSPRESKA).catch(() => null) : null;
    doc.setFillColor(19, 40, 74); doc.rect(0, 0, W, H, 'F');
    doc.setFillColor(255, 255, 255); doc.rect(9, 9, W - 18, H - 18, 'F');
    doc.setFillColor(228, 200, 125); doc.rect(9, 9, W - 18, 2.5, 'F');
    // elemen Jabar Open (bintang, tali, titik) samar di ruang kosong; isi sertifikat tetap paling menonjol
    doc.addImage(deco.data, 'PNG', 9, 11.5, W - 18, H - 20.5, 'jo-deco', 'FAST');
    // kiri: Jabar Open + GI Jawa Barat; kanan: KONI Jawa Barat + FGI pusat. Semua berpusat pada satu garis tengah.
    // Jabar Open & KONI sama tinggi; GI Jawa Barat & FGI sama lebar (logo resminya berbeda perbandingan).
    const YC = 27, LH = 15, GAP = 5, GIH = 12.5, LOGOW = GIH * gi.w / gi.h;
    const put = (im, key, x, h) => { const w = h * im.w / im.h; doc.addImage(im.data, 'PNG', x, YC - h / 2, w, h, key, 'FAST'); return w; };
    let lx = 24; lx += put(logo, 'jo-logo', lx, LH) + GAP; put(gi, 'jo-gi', lx, GIH);
    const fh = LOGOW * fgi.h / fgi.w; const kw = LH * koni.w / koni.h;
    put(fgi, 'jo-fgi', W - 24 - LOGOW, fh); put(koni, 'jo-koni', W - 24 - LOGOW - GAP - kw, LH);
    if (pus && pus.w) {   // muat dalam kotak 52 x 14 mm, di tengah, segaris dengan logo lain
      const k = Math.min(52 / pus.w, 14 / pus.h), pw = pus.w * k, ph = pus.h * k;
      doc.addImage(pus.data, 'PNG', W / 2 - pw / 2, YC - ph / 2, pw, ph, 'jo-pus', 'FAST');
    }
    // teks dikecilkan sampai muat; tidak pernah keluar dari lebar maxW
    const fit = (txt, size, min, maxW) => { let z = size; doc.setFontSize(z); while (z > min && doc.getTextWidth(txt) > maxW) { z -= 0.5; doc.setFontSize(z); } return z; };
    const appFest = !!c.apparatus && c.discipline === 'RG' && !/junior/i.test(c.category || '');   // 17 Des 2026: Ritmik KU = festival 50/30/20, banyak emas, bukan Juara 1
    const winner = !!c.team || !!c.medal || !!c.mini || !!c.priangan_medal;
    doc.setTextColor(19, 40, 74); doc.setFont('helvetica', 'bold'); doc.setFontSize(34);
    doc.text('Sertifikat', W / 2, 57, { align: 'center' });
    doc.setFont('helvetica', 'normal'); doc.setFontSize(13); doc.setTextColor(91, 107, 136);
    doc.text(c.team ? 'Juara Beregu' : c.apparatus ? (appFest ? 'Medali Per Alat' : 'Juara Per Alat') : winner ? 'Pemenang' : 'Peserta', W / 2, 66, { align: 'center' });
    doc.setFontSize(11); doc.text('diberikan kepada', W / 2, 79, { align: 'center' });
    doc.setTextColor(19, 40, 74); doc.setFont('helvetica', 'bold');
    // nama: 28 pt, dikecilkan sampai muat 190 mm; kalau di 18 pt masih terlalu lebar, dibagi dua baris
    const NAME = String(c.name || '').trim(), NW = 190;
    fit(NAME, 28, 18, NW);
    if (doc.getTextWidth(NAME) <= NW) doc.text(NAME, W / 2, 93, { align: 'center' });
    else {
      const ws = NAME.split(/\s+/); let cut = 1, best = Infinity;
      for (let i = 1; i < ws.length; i++) { const d = Math.abs(ws.slice(0, i).join(' ').length - ws.slice(i).join(' ').length); if (d < best) { best = d; cut = i; } }
      const two = ws.length > 1 ? [ws.slice(0, cut).join(' '), ws.slice(cut).join(' ')] : [NAME];
      const z = Math.min(...two.map((x) => fit(x, 18, 9, NW))); doc.setFontSize(z);
      if (two.length === 1) doc.text(two[0], W / 2, 93, { align: 'center' });
      else { doc.text(two[0], W / 2, 87.5, { align: 'center' }); doc.text(two[1], W / 2, 94.8, { align: 'center' }); }
    }
    doc.setFont('helvetica', 'normal'); doc.setTextColor(52, 71, 106); fit(c.club || '', 12, 8, NW);
    doc.text(c.club || '', W / 2, 101, { align: 'center' });
    let line;
    const mName = { emas: 'Medali Emas', perak: 'Medali Perak', perunggu: 'Medali Perunggu' };
    const mRank = { emas: 1, perak: 2, perunggu: 3 };
    if (c.team) line = `sebagai Juara ${c.rank} Beregu`;
    else if (appFest) line = `meraih ${mName[c.medal]} ${c.apparatus}`;
    else if (c.apparatus) line = `sebagai Juara ${mRank[c.medal]} ${c.apparatus} (${mName[c.medal]})`;
    else if (c.medal) line = `sebagai Juara ${c.rank} Serba Bisa (${mName[c.medal]})`;
    else if (c.mini) line = `meraih Peringkat ${c.rank} Serba Bisa`;
    else line = 'atas partisipasinya';
    doc.setTextColor(19, 40, 74); doc.setFont('helvetica', 'bold'); fit(line, 14, 9, NW);
    doc.text(line, W / 2, 114, { align: 'center' });
    doc.setFont('helvetica', 'normal'); doc.setTextColor(52, 71, 106); fit(c.category || '', 12, 8, NW);
    doc.text(c.category || '', W / 2, 122, { align: 'center' });
    doc.setFontSize(12);
    let yy = 129;
    if (c.priangan_rank) {
      const pl = c.priangan_medal ? `Kategori Priangan: Juara ${c.priangan_rank} (${mName[c.priangan_medal]})` : `Kategori Priangan: peringkat ${c.priangan_rank}`;
      doc.setTextColor(138, 106, 31); doc.text(pl, W / 2, yy, { align: 'center' }); yy += 7;
    }
    doc.setTextColor(91, 107, 136); doc.setFontSize(10.5);
    doc.text(`Jabar Open 2026, ${DISC_NAME[c.discipline] || ''}, Gymnasium Arcamanik Bandung, ${DISC_DATES[c.discipline] || 'Desember 2026'}`, W / 2, yy + 1, { align: 'center' });
    // tanda tangan
    const sig = c.signatories || [];
    const xs = [W / 2 - 62, W / 2 + 62];
    for (let i = 0; i < Math.min(2, sig.length); i++) {
      const s = sig[i];
      if (s.sig) {
        try {
          const im = await imgData(/^https?:/.test(s.sig) ? s.sig : relRoot() + s.sig);
          const sh = 24, sw = Math.min(56, sh * im.w / im.h);
          doc.addImage(im.data, 'PNG', xs[i] - sw / 2, 175 - sh, sw, sh, 'sig-' + i + '-' + s.sig.length, 'FAST');
        } catch (e) { /* tanda tangan gagal dimuat: lanjut tanpa gambar */ }
      }
      doc.setDrawColor(201, 209, 224); doc.line(xs[i] - 34, 176, xs[i] + 34, 176);
      doc.setTextColor(19, 40, 74); doc.setFont('helvetica', 'bold'); doc.setFontSize(10.5);
      doc.text(s.name, xs[i], 182, { align: 'center' });
      doc.setFont('helvetica', 'normal'); doc.setFontSize(9); doc.setTextColor(91, 107, 136);
      doc.text(s.title, xs[i], 187, { align: 'center' });
    }
    pdfQr(doc, siteUrl() + 'verifikasi.html?c=' + c.cert_code, 24, 160, 24);
    doc.setFontSize(7); doc.setTextColor(91, 107, 136);
    doc.text('Verifikasi: ' + c.cert_code, 24, 190);
    return doc;
  }

  // Sama dengan jo.cap_words / jo.name_case / jo.org_case di database.
  const capWords = (v) => String(v || '').trim().replace(/\s+/g, ' ').replace(/(^|[\s\-(\/.'])(\p{Ll})/gu, (m, a, b) => a + b.toUpperCase());
  // Nama orang: kata HURUF BESAR SEMUA diturunkan dulu (PUTU ALISA -> Putu Alisa)
  function nameCase(v) {
    return capWords(String(v || '').trim().split(/\s+/).map((w) => (/\p{Ll}/u.test(w) ? w : w.toLowerCase())).join(' '));
  }
  // Nama klub/tim: singkatan (PPOP, DKI) tetap, kecuali seluruh nama diketik huruf besar
  function orgCase(v) {
    const s = String(v || '');
    return capWords(/\p{Ll}/u.test(s) ? s : s.toLowerCase());
  }
  // pasang di formulir: rapikan saat kolom ditinggalkan
  function autoNameCase(root, sel, fn) {
    const f = fn || nameCase;
    root.addEventListener('focusout', (e) => {
      const el = e.target;
      if (!el.matches || !el.matches(sel)) return;
      const v = f(el.value);
      if (v !== el.value) { el.value = v; el.dispatchEvent(new Event('input', { bubbles: true })); }
    });
  }
  window.JO = {
    nameCase, orgCase, autoNameCase,
    sb, config: C, t, addDict, applyI18n, setLang, onLang, get lang() { return lang; },
    fmtRp, fmtDate, fmtDateTime, esc, statusPill, amountHtml, compAge, isMinor, setRuleVars, ruleVars,
    ensureSession, rpc, uploadFile, photoThumb, toast, header, footer, star27: STAR27, qs, siteUrl, qrSvg, ticketPdf, certificatePdf,
    DISC_DATES, DISC_NAME,
  };
})();

// Data wilayah (dipakai formulir & konsol)
window.JO_REGIONS = {
  provinces: ['Aceh', 'Sumatera Utara', 'Sumatera Barat', 'Riau', 'Kepulauan Riau', 'Jambi', 'Sumatera Selatan', 'Kepulauan Bangka Belitung', 'Bengkulu', 'Lampung', 'DKI Jakarta', 'Banten', 'Jawa Barat', 'Jawa Tengah', 'DI Yogyakarta', 'Jawa Timur', 'Bali', 'Nusa Tenggara Barat', 'Nusa Tenggara Timur', 'Kalimantan Barat', 'Kalimantan Tengah', 'Kalimantan Selatan', 'Kalimantan Timur', 'Kalimantan Utara', 'Sulawesi Utara', 'Gorontalo', 'Sulawesi Tengah', 'Sulawesi Barat', 'Sulawesi Selatan', 'Sulawesi Tenggara', 'Maluku', 'Maluku Utara', 'Papua', 'Papua Barat', 'Papua Barat Daya', 'Papua Tengah', 'Papua Pegunungan', 'Papua Selatan'],
  jabar: ['Kabupaten Bandung', 'Kabupaten Bandung Barat', 'Kabupaten Bekasi', 'Kabupaten Bogor', 'Kabupaten Ciamis', 'Kabupaten Cianjur', 'Kabupaten Cirebon', 'Kabupaten Garut', 'Kabupaten Indramayu', 'Kabupaten Karawang', 'Kabupaten Kuningan', 'Kabupaten Majalengka', 'Kabupaten Pangandaran', 'Kabupaten Purwakarta', 'Kabupaten Subang', 'Kabupaten Sukabumi', 'Kabupaten Sumedang', 'Kabupaten Tasikmalaya', 'Kota Bandung', 'Kota Banjar', 'Kota Bekasi', 'Kota Bogor', 'Kota Cimahi', 'Kota Cirebon', 'Kota Depok', 'Kota Sukabumi', 'Kota Tasikmalaya'],
};
