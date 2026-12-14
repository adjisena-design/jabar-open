/* =====================================================================
   Jabar Open 2026 — Public Live View v3 (11 Des 2026)
   TV / layar lebar : papan 1920×1080 diskalakan (desain sistem Jabar Open), transisi, sorotan nilai baru
   Ponsel / potret  : kartu vertikal, pilih kategori & alat sendiri
   Parameter URL:
     ?k=KUNCI&tv=1        TV venue (tanpa kuota penonton, tetap jalan saat publik dijeda)
     &slot=1|2            dua TV: bila 2 disiplin bertanding paralel, TV 1 = disiplin pertama (WAG), TV 2 = kedua (MAG);
                          bila hanya satu disiplin, keduanya menayangkan semua (TV 2 mulai dari slide berbeda)
     ?kat=ID&m=real|dummy kunci satu kategori        ?d=ART|MAG|WAG|RG|AER  hanya satu disiplin
     &lay=1|2|3           paksa layout di perangkat ini (juga lewat tombol di bilah / tombol 1-2-3 / 0 = ikuti konsol)
     ?demo=1              data contoh (tanpa server), untuk presentasi; &cam=URL kamera contoh
   Sinyal: TV venue = Supabase Realtime kanal privat "jo-live:real"/"jo-live:dummy" (hanya terima) + polling 10 dtk.
  Publik = cek versi public_live_ver tiap 3 dtk, feed penuh hanya bila berubah (+ cadangan 30 dtk), tanpa Realtime (14 Des 2026).
   ===================================================================== */
(function () {
  'use strict';
  var C = window.JO_CONFIG;
  var q = new URLSearchParams(location.search);
  var DEMO = q.get('demo') === '1' || window.JO_LIVE_DEMO === true;   // JO_LIVE_DEMO: halaman demo terpisah
  var sb = DEMO ? null : window.supabase.createClient(C.supabaseUrl, C.supabaseKey, { auth: { persistSession: false, autoRefreshToken: false } });
  var app = document.getElementById('app');
  var KEY = q.get('k') || null;
  var TV = q.get('tv') === '1';
  var FS_ICON = '<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5"/></svg>';
  var FS_OFF = '<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 4v5H4M15 4v5h5M9 20v-5H4M15 20v-5h5"/></svg>';
  var FOTO = { on: false }, OPENMENU = null, SHOWCTL = null;
  // Mode foto hanya untuk laptop/komputer dan TV (sama dengan aturan di foto.html): HP & tablet tidak melihat tombolnya
  var FOTO_OK = (function () {
    var ua = navigator.userAgent || '';
    if (/SmartTV|SMART-TV|Tizen|Web0S|webOS|NetCast|BRAVIA|AFT[A-Z]|GoogleTV|Android TV|HbbTV|CrKey|Roku|VIDAA/i.test(ua)) return true;
    if (navigator.userAgentData && navigator.userAgentData.mobile) return false;
    if (/iPhone|iPod|iPad|Android|Mobi|Silk|Kindle|PlayBook|BlackBerry|Opera Mini|IEMobile/i.test(ua)) return false;
    if (/Macintosh/.test(ua) && navigator.maxTouchPoints > 1) return false;
    return !window.JO_LIVE_DEMO;
  })();
  var VENUE = !!KEY;
  // 13 Des 2026: hari lomba Ritmik (17–18 Des), TV venue (tv-a/tv-b) pindah ke layar Ritmik yang mengikuti Operator Musik
  var RG_DAYS = ['2026-12-17', '2026-12-18'];
  var rgDay = function () { return RG_DAYS.indexOf(new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 10)) >= 0; };
  if (VENUE && TV && !DEMO && rgDay()) { location.replace('rg-tv.html' + location.search); return; }
  if (VENUE && TV && !DEMO) setInterval(function () { if (rgDay()) location.replace('rg-tv.html' + location.search); }, 60000);
  var DISC = (q.get('d') || '').toUpperCase() || null;
  var SLOT = Number(q.get('slot')) || 0;
  var SEL = q.get('kat') ? (q.get('m') === 'dummy' ? 'dummy' : 'real') + ':' + Number(q.get('kat')) : 'all';
  var LKEY = 'jo_live_layout' + (SLOT ? '_' + SLOT : '');
  var URL_LAY = Number(q.get('lay')) || 0;
  var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); };
  var f3 = function (v) { return v == null ? '–' : Number(v).toFixed(3); };
  var DN = { MAG: 'Artistik Putra', WAG: 'Artistik Putri', RG: 'Ritmik', AER: 'Aerobik' };
  var DS = { MAG: 'MAG', WAG: 'WAG', RG: 'Ritmik', AER: 'Aerobik' };
  var DORD = ['WAG', 'MAG', 'RG', 'AER'];
  var DUMMY_TXT = 'SIMULASI PANITIA — BUKAN NILAI RESMI';
  var UNOFF = 'Nilai sementara, belum diverifikasi panitia · Hasil resmi di gimnastikjabaropen2026.com/hasil.html';
  var HARI = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  var BLN = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  var IMG = 'assets/img/';
  var img = function (p) { return (window.JO_ASSETS && window.JO_ASSETS[p]) || IMG + p; };
  var FRESH_MS = 20000;   // berapa lama baris atlet yang baru dinilai berkilau oranye
  var STAR = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 1.8l3.1 6.6 7.2.9-5.3 5 1.4 7.1L12 17.9l-6.4 3.5 1.4-7.1-5.3-5 7.2-.9z"/></svg>';
  var lsGet = function (k) { try { return localStorage.getItem(k); } catch (e) { return null; } };
  var lsSet = function (k, v) { try { if (v == null) localStorage.removeItem(k); else localStorage.setItem(k, v); } catch (e) { /* abaikan */ } };

  // tampilan ponsel: layar sempit, atau potret (iPad potret ikut kartu); TV & desktop memakai papan
  var mq = window.matchMedia('(max-width: 820px), (orientation: portrait) and (max-width: 1100px)');
  var MOBILE = !TV && mq.matches;

  // id perangkat (kursi penonton)
  var CID = (function () {
    var mk = function () { return 'v' + Array.from(crypto.getRandomValues(new Uint8Array(12)), function (b) { return b.toString(16).padStart(2, '0'); }).join(''); };
    var v = lsGet('jo_live_cid'); if (!v) { v = mk(); lsSet('jo_live_cid', v); } return v;
  })();

  function rpc(fn, args) {
    if (DEMO) return Promise.resolve(Demo.feed());
    return sb.rpc(fn, args || {}).then(function (r) { if (r.error) throw new Error(r.error.message); return r.data; });
  }
  function leave() {
    if (VENUE || DEMO) return;
    try {
      fetch(C.supabaseUrl + '/rest/v1/rpc/public_live_leave', { method: 'POST', keepalive: true,
        headers: { apikey: C.supabaseKey, Authorization: 'Bearer ' + C.supabaseKey, 'Content-Type': 'application/json' },
        body: JSON.stringify({ p_client: CID }) });
    } catch (e) { /* abaikan */ }
  }

  // ---------------- sinyal realtime ----------------
  var chans = [];
  var onTick = function () {};
  // 14 Des 2026: hanya TV venue (dan konsol) yang berlangganan Realtime. Penonton publik hanya polling 15 detik,
  // supaya kuota pesan Realtime proyek (500/detik) tidak pernah tersentuh beban publik dan TV A/B tetap bersih.
  function subscribe() {
    if (chans.length || DEMO || !VENUE) return;
    chans = ['jo-live:real', 'jo-live:dummy'].map(function (t) {
      return sb.channel(t, { config: { private: true } }).on('broadcast', { event: 'tick' }, function (m) { onTick(m && m.payload ? m.payload : {}); }).subscribe();
    });
  }
  function unsubscribe() { chans.forEach(function (c) { sb.removeChannel(c); }); chans = []; }

  // ---------------- kamera / siaran ----------------
  // YouTube: tautan video/live (watch?v=, youtu.be, /live/ID, /embed/ID), ID kanal (UC…) atau channel/UC… → live_stream?channel=
  // Instagram: tidak bisa disematkan; slot kamera menampilkan ajakan menonton di @akun
  function camInfo(url) {
    url = String(url || '').trim(); if (!url) return null;
    var m = url.match(/(?:^|\/channel\/|[?&]channel=)(UC[A-Za-z0-9_-]{20,})/);
    if (m) return { kind: 'yt', src: 'https://www.youtube.com/embed/live_stream?channel=' + m[1], watch: 'https://www.youtube.com/channel/' + m[1] + '/live' };
    m = url.match(/(?:youtu\.be\/|youtube\.com\/(?:live\/|watch\?v=|embed\/|shorts\/))([A-Za-z0-9_-]{6,})/);
    if (m) return { kind: 'yt', src: 'https://www.youtube.com/embed/' + m[1], watch: 'https://www.youtube.com/watch?v=' + m[1] };
    m = url.match(/instagram\.com\/([A-Za-z0-9_.]+)/) || url.match(/^@([A-Za-z0-9_.]+)$/);
    if (m) return { kind: 'ig', handle: m[1], watch: 'https://www.instagram.com/' + m[1] + '/live/' };
    if (/^https:\/\//.test(url)) return { kind: 'web', src: url, watch: url };
    return null;
  }
  var ytQ = 'autoplay=1&mute=1&playsinline=1&controls=0&rel=0&modestbranding=1&enablejsapi=1';
  function camHtml(info, i) {
    if (!info) return '<div class="cam-ph"><span class="ast">' + STAR + '</span>Kamera ' + (i + 1) + '</div>';
    if (info.kind === 'ig') return '<div class="cam-ig"><div class="igl">LIVE di Instagram</div><b>@' + esc(info.handle) + '</b><span>Buka Instagram, cari @' + esc(info.handle) + ', ketuk foto profil yang berlingkar LIVE</span></div>';
    var src = info.kind === 'yt' ? info.src + (info.src.indexOf('?') > 0 ? '&' : '?') + ytQ + '&origin=' + encodeURIComponent(location.origin) : info.src;
    return '<iframe data-cam="' + i + '" src="' + esc(src) + '" allow="autoplay; encrypted-media; picture-in-picture" allowfullscreen referrerpolicy="strict-origin-when-cross-origin"></iframe>';
  }
  // YouTube memberi tahu galat lewat postMessage (mis. 101/150 = penyematan tidak diizinkan, 100 = video tidak ada)
  var camDead = {};
  window.addEventListener('message', function (ev) {
    if (!/^https:\/\/(www\.)?youtube(-nocookie)?\.com$/.test(ev.origin || '')) return;
    var d = ev.data; try { if (typeof d === 'string') d = JSON.parse(d); } catch (e) { return; }
    if (!d || d.event !== 'onError') return;
    document.querySelectorAll('iframe[data-cam]').forEach(function (f) {
      if (f.contentWindow === ev.source) { camDead[f.dataset.cam] = true; f.outerHTML = '<div class="cam-ph off"><span class="ast">' + STAR + '</span>Siaran belum tersedia</div>'; }
    });
  });
  function hookCams(root) {
    (root || document).querySelectorAll('iframe[data-cam]').forEach(function (f) {
      f.addEventListener('load', function () { try { f.contentWindow.postMessage(JSON.stringify({ event: 'listening', id: 'cam' + f.dataset.cam }), '*'); } catch (e) { /* abaikan */ } });
    });
  }
  function watchLink(F) {
    var D = (F && F.display) || {};
    var w = D.watch || (F && F.watch) || '';
    if (w) { var i = camInfo(w); return i ? i.watch : (/^https:\/\//.test(w) ? w : ''); }
    var c = camInfo(D.cam1) || camInfo(D.cam2); return c ? c.watch : '';
  }
  var watchLabel = function (u) { return /instagram\.com/.test(u) ? 'Tonton live di Instagram' : 'Tonton siaran langsung'; };

  // ---------------- data papan ----------------
  var ST = { feed: null, view: null, slides: [], si: 0, pi: 0, lastSeen: {}, okAt: 0, timer: null, photos: {}, mode: 'board',
    prevRank: {}, prevTot: {}, rolled: {}, moves: {}, reveal: [], revealing: false, lastScore: null, sig: '' };

  function ranked(rows, sl) {
    if (sl.kind === 'ach') {
      return rows.map(function (r) { return { id: r.id, name: r.name, club: r.club, photo: r.photo, apps: r.apps || {}, n: r.n, total: r.total != null ? Number(r.total) : null, rank: r.start_order || '', so: r.start_order || 9999 }; })
        .sort(function (a, b) { return a.so - b.so || String(a.name).localeCompare(String(b.name)); });
    }
    var pick = function (r) {
      if (sl.kind === 'aa') {
        var L = Object.keys(r.apps || {}).map(function (k) { return r.apps[k]; });
        var sum = function (k) { return L.some(function (a) { return a[k] != null; }) ? L.reduce(function (s, a) { return s + Number(a[k] || 0); }, 0) : null; };
        return { d: sum('d'), e: sum('e'), a: sum('a'), pen: sum('pen'), total: r.total, n: r.n };
      }
      return r.apps && r.apps[sl.code];
    };
    var L = rows.map(function (r) { return { r: r, s: pick(r) }; }).filter(function (x) { return x.s && x.s.total != null; })
      .map(function (x) { return { id: x.r.id, name: x.r.name, club: x.r.club, photo: x.r.photo, d: x.s.d, e: x.s.e, a: x.s.a, pen: x.s.pen, total: Number(x.s.total), n: x.r.n }; });
    L.sort(function (a, b) { return b.total - a.total || String(a.name).localeCompare(String(b.name)); });
    L.forEach(function (x, i) { x.rank = i && x.total === L[i - 1].total ? L[i - 1].rank : i + 1; });
    return L;
  }
  function buildSlides(F) {
    var D = F.display || {}; var out = [];
    var boards = (F.boards || []);
    var withRows = boards.filter(function (b) { return b && b.rows && b.rows.length; });
    var use = withRows.length ? withRows : boards.filter(Boolean).slice(0, 1);
    use.forEach(function (b) {
      var bIdx = boards.indexOf(b); var apps = b.apparatus || [];
      if (b.category && b.category.achievement) { out.push({ b: bIdx, kind: 'ach' }); return; }
      if (apps.length <= 1) { out.push(apps[0] ? { b: bIdx, kind: 'app', code: apps[0].code, name: apps[0].name, single: true } : { b: bIdx, kind: 'aa' }); return; }
      out.push({ b: bIdx, kind: 'aa' });
      if (D.view !== 'aa') apps.filter(function (a) { return (b.rows || []).some(function (r) { return r.apps && r.apps[a.code]; }); })
        .forEach(function (a) { out.push({ b: bIdx, kind: 'app', code: a.code, name: a.name }); });
    });
    return out;
  }
  var slideKey = function (sl, b) { return (b && b.key) + '|' + sl.kind + '|' + (sl.code || ''); };

  // dua TV: pilih disiplin untuk slot ini
  function applySlot(F) {
    if (!SLOT || !F || !F.boards) return F;
    var ds = DORD.filter(function (d) { return F.boards.some(function (b) { return b && b.category && b.category.discipline === d && b.mode === 'real'; }); });
    if (ds.length < 2) return F;
    var mine = ds[(SLOT - 1) % ds.length];
    var keep = function (b) { return b && b.category && b.category.discipline === mine; };
    var G = Object.assign({}, F);
    G.boards = F.boards.filter(keep);
    G.streams = (F.streams || []).filter(function (s) { return s.discipline === mine; });
    G.sessions_now = (F.sessions_now || []).filter(function (s) { return s.discipline === mine; });
    G.slotDisc = mine;
    return G;
  }

  // layout efektif: tombol di TV (lokal) > ?lay= > konsol; tanpa kamera kembali ke papan penuh
  function localLay() { return Number(lsGet(LKEY)) || URL_LAY || 0; }
  function effLayout(D) {
    var want = localLay() || D.layout || 1;
    var c1 = camInfo(D.cam1) && !camDead[0], c2 = camInfo(D.cam2) && !camDead[1];
    if (DEMO) return want;
    if (want === 3 && !(c1 && c2)) want = (c1 || c2) ? 2 : 1;
    if (want === 2 && !(c1 || c2)) want = 1;
    return want;
  }
  function geom(layout) {
    if (layout === 2) return { x: 60, y: 176, w: 1090, h: 770, cam: [[1180, 176, 680, 383]], side: [1180, 583, 680, 363] };
    if (layout === 3) return { x: 60, y: 640, w: 1800, h: 306, cam: [[60, 176, 890, 440], [970, 176, 890, 440]] };
    return { x: 60, y: 176, w: 1800, h: 770, cam: [] };
  }
  function pagesOf(n, layout) {
    var D = ST.view.display || {}; var fN = D.first_n || 6; var nN = D.next_n || 10;
    if (layout === 3) return [[0, Math.min(3, n)]];
    var out = [[0, Math.min(n, fN)]]; var a = fN;
    while (a < n) { out.push([a, Math.min(n, a + nN)]); a += nN; }
    return out;
  }
  // 13 Des 2026: pas foto kecil (±19 KB, data URL) per entri, diambil sekali lalu disimpan selama halaman terbuka.
  // Tidak menahan tampilan: papan tampil dulu (inisial), foto ditempel begitu datang; nilai baru didahulukan.
  var TH = {}, thTry = {}, thQ = [], thRun = false;
  function patchThumb(id) {
    var u = TH[id]; if (!u) return;
    document.querySelectorAll('[data-eid="' + id + '"]').forEach(function (el) {
      el.style.backgroundImage = "url('" + u + "')"; var sp = el.querySelector('span'); if (sp) sp.remove();
    });
  }
  function pumpThumbs() {
    if (thRun || !thQ.length || DEMO) return Promise.resolve();
    thRun = true;
    var batch = thQ.splice(0, 10); var now = Date.now();
    batch.forEach(function (id) { thTry[id] = now; });
    return sb.rpc('public_live_thumbs', { p_ids: batch }).then(function (r) {
      var d = (r && r.data) || {};
      Object.keys(d).forEach(function (id) { var u = d[id]; if (typeof u === 'string' && /^data:image\/(jpeg|png|webp);base64,[A-Za-z0-9+\/=]+$/.test(u)) { TH[id] = u; patchThumb(id); } else TH[id] = ''; });
    }).catch(function () { /* dicoba lagi nanti */ }).then(function () { thRun = false; if (thQ.length) setTimeout(pumpThumbs, 150); });
  }
  function photoUrls(rows, prio) {
    if (DEMO) return Promise.resolve();
    var now = Date.now(), ids = [];
    (prio || []).forEach(function (id) { ids.push(id); });
    rows.slice().sort(function (a, b) { return (b.last_at || 0) - (a.last_at || 0); }).forEach(function (r) { if (r.photo) ids.push(r.id); });
    var front = [];
    ids.forEach(function (id) {
      if (id in TH || (thTry[id] && now - thTry[id] < 30000)) return;
      var k = thQ.indexOf(id); if (k >= 0) thQ.splice(k, 1);
      if ((prio || []).indexOf(id) >= 0) front.push(id); else thQ.push(id);
    });
    thQ = front.concat(thQ);
    var go = pumpThumbs();
    // foto nilai baru: tunggu sebentar (maks. 1,2 dtk) supaya banner langsung berfoto
    return front.length ? Promise.race([go, new Promise(function (r) { setTimeout(r, 1200); })]) : Promise.resolve();
  }
  var photoOf = function (x) { if (DEMO) return Demo.photo(x && x.photo); return x && TH[x.id]; };
  var initials = function (n) { return String(n).replace(/ – DUMMY TEST/g, '').split(/\s+/).filter(Boolean).map(function (w) { return w[0]; }).slice(0, 2).join('').toUpperCase(); };
  function phHtml(x, cls, style) {
    var p = photoOf(x);
    return '<div class="' + cls + '" data-eid="' + esc(x.id) + '" style="' + (style || '') + (p ? ';background-image:url(\'' + p + '\')' : '') + '">' + (p ? '' : '<span>' + esc(initials(x.name)) + '</span>') + '</div>';
  }
  var ACH_MED = function (s) { return s >= 9 ? ['emas', 'Gold'] : s >= 8.5 ? ['perak', 'Silver'] : s > 0 ? ['perunggu', 'Bronze'] : null; };
  var trunc3 = function (x) { return Math.trunc(Math.round(x * 1e7) / 1e4) / 1000; };
  function sessLabel(F, disc) { return (F.sessions_now || []).filter(function (s) { return s.discipline === disc; }).map(function (s) { return s.name; }).join(' & '); }

  // =====================================================================
  //  TV / LAYAR LEBAR
  // =====================================================================
  var tickerTxt = function (t) { return t || 'Jabar Open 2026 · Gymnasium Arcamanik, Bandung · 12–20 Desember 2026 · Jatuh, bangun, tampil!'; };
  function shellTV() {
    document.body.className = 'is-tv' + (TV ? ' tvmode' : '');
    // Kontrol mengambang di pojok kanan atas (keputusan PM 11 Des): menu (panel membuka ke kiri, mendatar) + ikon layar penuh.
    // Hilang sendiri setelah 3 detik tanpa gerakan tetikus/tombol; muncul lagi saat tetikus bergerak atau tombol ditekan.
    app.innerHTML = '<div class="fl show" id="bar"><div class="mnp" id="mnp" hidden></div>' +
      '<button type="button" id="mnb" class="mnb" aria-expanded="false" aria-controls="mnp" title="Menu" aria-label="Menu"><i></i></button>' +
      '<button type="button" id="fs" class="fsb" title="Layar penuh" aria-label="Layar penuh">' + FS_ICON + '</button></div>' +
      '<div class="lv-wrap" id="wrap"><div class="stage" id="stage">' +
      '<div class="bg"><span class="glow g1"></span><span class="glow g2"></span><span class="dots"></span>' +
      '<img class="deco st1" src="' + img('deco/star-red.webp') + '" alt=""></div>' +
      '<div class="hd"><div class="logos"><img class="lc" src="' + img('brand/jabar-open.webp') + '" alt="Jabar Open 2026"><img class="lw" src="' + img('brand/jabar-open-white.webp') + '" alt=""><i></i>' +
      '<img class="gi lc" src="' + img('brand/gi-jabar.webp') + '" alt="GI Jawa Barat"><img class="gi lw" src="' + img('brand/gi-jabar-white.webp') + '" alt=""></div>' +
      '<div class="tt"><div class="t1" id="t1">Jabar Open 2026 · Live Score</div><div class="t2" id="ttl">Public Live View</div></div>' +
      '<div class="right"><div class="pg" id="pg"></div><div class="unoff" title="Nilai sementara, belum diverifikasi panitia">Nilai sementara</div><div class="live"><span class="dot" id="dot"></span>LIVE</div></div></div>' +
      '<div class="dmy" id="dmy" hidden>' + DUMMY_TXT + '</div>' +
      '<div id="main"></div>' +
      '<div class="prog" id="prog"></div><div class="unoff-l">' + UNOFF + '</div><div class="foot" id="foot"></div>' +
      '<div class="ticker"><div class="tkl">INFO</div><div class="tkw"><div class="tk" id="tk"></div></div></div>' +
      '<div class="lt" id="lt"></div><div class="rv" id="rv"></div></div></div>';
    // Papan 1920x1080 diskalakan. Sisa layar (bila rasio bukan 16:9) diisi latar papan yang diperpanjang, bukan bilah kosong.
    // Bila tidak ada ruang di atas papan untuk tombol mengambang, angka/pil kanan atas digeser ke kiri (kelas tight).
    var fit = function () {
      var w = document.getElementById('wrap'), st = document.getElementById('stage');
      var s = Math.min(w.clientWidth / 1920, w.clientHeight / 1080);
      st.style.transform = 'scale(' + s + ')';
      var gy = (w.clientHeight - 1080 * s) / 2 / s, gx = (w.clientWidth - 1920 * s) / 2 / s;
      st.style.clipPath = 'inset(' + (-Math.ceil(gy) - 2) + 'px ' + (-Math.ceil(gx) - 2) + 'px)';
      st.style.setProperty('--gy', Math.ceil(gy) + 'px'); st.style.setProperty('--gx', Math.ceil(gx) + 'px');
      var tight = (w.clientHeight - 1080 * s) / 2 < 70;
      st.classList.toggle('tight', tight); st.style.setProperty('--ctl', Math.ceil(130 / s) + 'px');
    };
    window.addEventListener('resize', fit); fit();
    document.getElementById('fs').onclick = toggleFs;
    document.addEventListener('fullscreenchange', function () { var b = document.getElementById('fs'); b.innerHTML = document.fullscreenElement ? FS_OFF : FS_ICON; b.title = document.fullscreenElement ? 'Keluar layar penuh' : 'Layar penuh'; });
    document.addEventListener('dblclick', function () { if (!document.fullscreenElement && !FOTO.on) toggleFs(); });
    var bar = document.getElementById('bar'), h = null;
    var show = function () {
      bar.classList.add('show'); document.body.classList.remove('nocur'); clearTimeout(h);
      h = setTimeout(function () { if (bar.classList.contains('pin') || bar.matches(':focus-within')) return; bar.classList.remove('show'); document.body.classList.add('nocur'); }, 3000);
    };
    SHOWCTL = show;
    window.addEventListener('mousemove', show); window.addEventListener('keydown', show); window.addEventListener('touchstart', show, { passive: true }); bar.addEventListener('focusin', show); show();
    var mb = document.getElementById('mnb'), mp = document.getElementById('mnp');
    var openMenu = function (on) { mp.hidden = !on; mb.setAttribute('aria-expanded', on ? 'true' : 'false'); bar.classList.toggle('pin', on); if (on) { drawMenu(); var f = mp.querySelector('button,a'); if (f) f.focus(); } else show(); };
    OPENMENU = openMenu;
    mb.onclick = function (e) { e.stopPropagation(); openMenu(mp.hidden); };
    mp.addEventListener('click', function (e) { e.stopPropagation(); });
    document.addEventListener('click', function () { if (!mp.hidden) openMenu(false); });
    // pesan dari mode foto (iframe): gerakan/klik di dalamnya ikut memunculkan kontrol / menutup menu
    window.addEventListener('message', function (e) {
      if (e.origin !== location.origin || !e.data || e.data.jo !== 'foto') return;
      if (e.data.t === 'poke') show(); else if (e.data.t === 'click' && !mp.hidden) openMenu(false);
    });
    window.addEventListener('keydown', function (e) { if ((e.key === 'Escape' || e.key === 'Backspace' && e.target === document.body) && !mp.hidden) openMenu(false); });
  }
  // Menu (satu tombol): Tampilan layar, Pindah slide, dan (khusus demo) Demo. Bahasa sederhana + keterangan singkat.
  function drawMenu() {
    var el = document.getElementById('mnp'); if (!el) return;
    var cur = localLay();
    var opt = function (v, t, d) { return '<button type="button" class="mn-opt' + (cur === v ? ' on' : '') + '" data-l="' + v + '"><b>' + t + '</b><small>' + d + '</small></button>'; };
    var sw = function (k, on, t, d) { return '<button type="button" class="mn-sw' + (on ? ' on' : '') + '" data-s="' + k + '"><span><b>' + t + '</b><small>' + d + '</small></span><i aria-hidden="true"></i></button>'; };
    if (FOTO.on) {
      el.innerHTML = '<section><h4>Mode foto</h4><div class="mn-row"><button type="button" data-f="0" class="on">‹ Kembali ke live score</button></div></section>';
      el.querySelector('[data-f]').onclick = function () { fotoMode(false); };
      return;
    }
    var S = ST.streams || [];
    var kb = function (key, label, dm) { return '<button type="button" data-k="' + esc(key) + '" class="' + (SEL === key ? 'on' : '') + (dm ? ' dm' : '') + '">' + label + '</button>'; };
    el.innerHTML =
      (S.length > 1 || SEL !== 'all' ? '<section><h4>Kategori</h4><div class="mn-row">' + kb('all', 'Bergantian semua') +
        S.map(function (x) { return kb(x.key, esc(DS[x.discipline] || '') + ' · ' + esc(x.name) + (x.mode === 'dummy' ? ' <i>SIMULASI</i>' : ''), x.mode === 'dummy'); }).join('') +
        (SEL !== 'all' && !S.some(function (x) { return x.key === SEL; }) ? kb(SEL, 'Kategori pilihan') : '') + '</div></section>' : '') +
      '<section><h4>Tampilan layar</h4><div class="mn-opts">' +
        (DEMO ? '' : opt(0, 'Ikut panitia', 'Diatur dari konsol')) +
        opt(1, 'Papan nilai', 'Tanpa kamera') + opt(2, 'Papan + kamera', 'Satu siaran') + opt(3, 'Dua kamera', 'Tiga teratas') +
      '</div></section>' +
      '<section><h4>Pindah slide</h4><div class="mn-row">' +
        '<button type="button" data-n="-1" title="Slide sebelumnya">‹</button><button type="button" data-n="0" class="' + (ST.hold ? 'on' : '') + '" title="Jeda: slide berhenti berganti sampai ditekan lagi">' + (ST.hold ? 'Lanjutkan' : 'Jeda') + '</button><button type="button" data-n="1" title="Slide berikutnya">›</button>' +
      '</div></section>' +
      (ST.watchUrl ? '<section><h4>Siaran</h4><div class="mn-row"><a class="mn-a" href="' + esc(ST.watchUrl) + '" target="_blank" rel="noopener">' + esc(watchLabel(ST.watchUrl)) + '</a></div></section>' : '') +
      (FOTO_OK ? '<section><h4>Foto atlet</h4><div class="mn-row"><button type="button" data-f="1">Mode foto</button></div></section>' : '') +
      (DEMO ? '<section><h4>Demo</h4>' +
        '<div class="mn-row">' + sw('auto', Demo.auto, 'Nilai otomatis', 'Tiap 14 detik') + sw('reveal', Demo.reveal, 'Animasi', 'Nilai baru') +
        '<button type="button" data-d="normal">+ Nilai baru</button><button type="button" data-d="leader" title="Layar penuh Naik ke Puncak!">+ Naik ke puncak</button></div>' +
        '</section>' : '');
    el.querySelectorAll('[data-k]').forEach(function (b) { b.onclick = function () { pickStream(b.getAttribute('data-k')); drawMenu(); }; });
    var fb = el.querySelector('[data-f]'); if (fb) fb.onclick = function () { fotoMode(true); };
    el.querySelectorAll('[data-l]').forEach(function (x) { x.onclick = function () { setLay(Number(x.dataset.l)); }; });
    el.querySelectorAll('[data-n]').forEach(function (x) { x.onclick = function () { navSlide(Number(x.dataset.n)); drawMenu(); }; });
    el.querySelectorAll('[data-s]').forEach(function (x) {
      x.onclick = function () { if (x.dataset.s === 'auto') Demo.setAuto(!Demo.auto); else Demo.setReveal(!Demo.reveal); drawMenu(); };
    });
    el.querySelectorAll('[data-d]').forEach(function (x) { x.onclick = function () { Demo.push(x.dataset.d); toast(x.dataset.d === 'leader' ? 'Naik ke puncak' : 'Nilai baru masuk'); }; });
  }
  // navigasi di TV: tahan slide (mis. saat pengumuman/upacara) atau maju/mundur satu slide
  function navSlide(d) {
    if (ST.mode !== 'board' || !ST.slides.length || ST.revealing) return;
    if (d === 0) { ST.hold = !ST.hold; toast(ST.hold ? 'Slide dijeda' : 'Slide berganti lagi'); schedulePage(); return; }
    var sl = ST.slides[ST.si]; var n = pagesOf(ranked(ST.view.boards[sl.b].rows || [], sl).length, effLayout(ST.view.display || {})).length;
    if (d > 0 && ST.pi + 1 < n) { ST.pi++; renderTV('cascade'); schedulePage(); return; }
    if (d < 0 && ST.pi > 0) { ST.pi--; renderTV('cascade'); schedulePage(); return; }
    var nx = (ST.si + d + ST.slides.length) % ST.slides.length;
    turn(d > 0 ? 'right' : 'left', function () { ST.si = nx; ST.pi = 0; renderTV('cascade'); }); schedulePage();
  }
  function toggleFs() { var el = document.documentElement; if (document.fullscreenElement) document.exitFullscreen(); else (el.requestFullscreen || el.webkitRequestFullscreen || function () {}).call(el); }
  function setLay(v) {
    lsSet(LKEY, v ? String(v) : null); URL_LAY = 0; drawMenu();
    if (ST.mode === 'board' && ST.view) { ST.pi = 0; renderTV(true); schedulePage(); }
    toast(v ? ['', 'Papan nilai', 'Papan + kamera', 'Dua kamera'][v] : 'Ikut panitia');
  }
  window.addEventListener('keydown', function (e) {
    if (/INPUT|TEXTAREA/.test((e.target && e.target.tagName) || '') || MOBILE) return;
    if (e.key === '0' || e.key === '1' || e.key === '2' || e.key === '3') setLay(Number(e.key));
  });
  function toast(t) {
    // di bawah tombol menu (pojok kanan atas, di luar papan) agar tidak menutupi nilai
    var old = document.querySelector('.lv-toast'); if (old) old.remove();
    var el = document.createElement('div'); el.className = 'lv-toast'; el.textContent = t;
    document.body.appendChild(el); setTimeout(function () { el.remove(); }, 2600);
  }

  function setTicker(t) {
    var tk = document.getElementById('tk'); if (!tk) return;
    var txt = tickerTxt(t);
    if (tk.dataset.t !== txt) { tk.dataset.t = txt; tk.textContent = txt + '     ★     ' + txt + '     ★     '; tk.style.setProperty('--tk', Math.max(24, Math.round(txt.length / 3.5)) + 's'); }
  }
  function setHead(t1, t2, pg) {
    document.getElementById('t1').textContent = t1;
    var tl = document.getElementById('ttl');
    if (tl.getAttribute('data-h') !== t2) {
      tl.innerHTML = t2; tl.setAttribute('data-h', t2);
      // judul panjang (nama kategori + jenis slide): kecilkan huruf sampai muat satu baris, minimal 30px
      tl.style.fontSize = '';
      for (var fs = 50; fs > 30 && tl.scrollWidth > tl.clientWidth + 1; fs -= 2) tl.style.fontSize = (fs - 2) + 'px';
    }
    document.getElementById('pg').textContent = pg || '';
  }
  function setWatch(F) {
    var u = watchLink(F) || '';
    var a = document.getElementById('watch');
    if (a) { if (u) { a.href = u; a.textContent = watchLabel(u); a.hidden = false; } else a.hidden = true; }
    if (!MOBILE && u !== (ST.watchUrl || '')) { ST.watchUrl = u; menuRefresh(); }
  }
  var menuRefresh = function () { var m = document.getElementById('mnp'); if (m && !m.hidden) drawMenu(); };
  function pickStream(k) {
    SEL = k; var u = new URL(location.href);
    if (SEL === 'all') { u.searchParams.delete('kat'); u.searchParams.delete('m'); } else { var p = SEL.split(':'); u.searchParams.set('kat', p[1]); u.searchParams.set('m', p[0]); }
    history.replaceState(null, '', u); ST.si = 0; ST.pi = 0; ST.view = null; ST.sig = ''; pull();
  }
  // Mode foto di layar yang sama (keputusan PM 11 Des): foto.html dimuat di atas live score; menu → Kembali ke live score.
  function fotoMode(on) {
    var fr = document.getElementById('foto');
    if (on && !fr) {
      fr = document.createElement('iframe'); fr.id = 'foto'; fr.className = 'foto-fr'; fr.title = 'Mode foto'; fr.src = 'foto.html?embed=1';
      document.body.appendChild(fr);
    }
    if (fr) fr.hidden = !on;
    FOTO.on = !!on; document.body.classList.toggle('fotoon', FOTO.on);
    if (OPENMENU) OPENMENU(false);
    if (on && fr) setTimeout(function () { try { fr.focus(); fr.contentWindow.postMessage({ jo: 'live', t: 'focus' }, location.origin); } catch (e) { /* abaikan */ } }, 300);
  }

  var camKey = '';
  function frameTV(layout, dm) {
    var D = ST.view.display || {}; var g = geom(layout); var main = document.getElementById('main');
    var cams = [camInfo(DEMO && q.get('cam') ? q.get('cam') : D.cam1), camInfo(DEMO && q.get('cam') ? q.get('cam') : D.cam2)];
    var key = [layout, D.cam1 || '', D.cam2 || '', DEMO ? q.get('cam') : ''].join('|');
    document.getElementById('dmy').hidden = !dm;
    if (key === camKey && document.getElementById('rows')) return g;
    camKey = key;
    main.innerHTML = '<div class="board" id="board" style="left:' + g.x + 'px;top:' + g.y + 'px;width:' + g.w + 'px;height:' + g.h + 'px"><div class="cols" id="cols"></div><div class="rows" id="rows"></div></div>' +
      g.cam.map(function (c, i) { return '<div class="cam" style="left:' + c[0] + 'px;top:' + c[1] + 'px;width:' + c[2] + 'px;height:' + c[3] + 'px">' + camHtml(cams[i], i) + '<span class="camtag">● LIVE CAM ' + (i + 1) + '</span></div>'; }).join('') +
      (g.side ? '<div class="side" id="side" style="left:' + g.side[0] + 'px;top:' + g.side[1] + 'px;width:' + g.side[2] + 'px;height:' + g.side[3] + 'px"></div>' : '');
    hookCams(main);
    return g;
  }

  function renderTV(animate) {
    var F = ST.view; var D = F.display || {};
    if (ST.si >= ST.slides.length) ST.si = 0;
    var sl = ST.slides[ST.si]; var b = F.boards[sl.b]; var c = b.category || {};
    var layout = effLayout(D); var dm = b.mode === 'dummy';
    var stage = document.getElementById('stage');
    stage.classList.toggle('app', sl.kind === 'app' && !sl.single);
    stage.classList.toggle('ach', sl.kind === 'ach'); stage.classList.remove('idle');
    var g = frameTV(layout, dm);
    setTicker(dm ? F.ticker_dummy : F.ticker);
    var L = ranked(b.rows || [], sl); var P = pagesOf(L.length, layout);
    if (ST.pi >= P.length) ST.pi = 0;
    var from = (P[ST.pi] || [0, 0])[0], to = (P[ST.pi] || [0, 0])[1];
    var per = layout === 3 ? 3 : Math.max(Math.min(D.first_n || 6, 6), to - from, ST.pi === 0 ? (D.first_n || 6) : 0);
    var rowH = Math.min(150, Math.floor((g.h - 44) / per)); var gap = Math.max(8, Math.round(rowH * 0.1));
    var fs = Math.round(rowH * (sl.kind === 'ach' ? 0.33 : 0.35)); var ph = Math.round((rowH - gap) * 0.86);
    var narrow = g.w < 1300; var sz = Math.round(fs * (narrow ? 0.74 : 0.86));
    var sess = sessLabel(F, c.discipline);
    var t1 = 'Jabar Open 2026 · ' + (DN[c.discipline] || '') + (c.exhibition ? ' · Eksibisi' : '') + (sess ? ' · ' + sess : '');
    var sub = sl.kind === 'aa' ? 'Serba Bisa' : sl.kind === 'ach' ? 'Festival' : esc(sl.name);
    // 13 Des 2026: judul tanpa 'Artistik Putri/Putra' (sudah ada di baris kecil di atas) agar tidak terpotong di TV
    var nm = String(c.name || ''), dn = DN[c.discipline] || '';
    if (dn && nm.toLowerCase().indexOf(dn.toLowerCase() + ' ') === 0) nm = nm.slice(dn.length + 1);
    setHead(t1, esc(nm) + ' <em>' + sub + '</em>', L.length ? to + '/' + (c.competitors || L.length) : '');
    var cols = document.getElementById('cols'); var rowsEl = document.getElementById('rows');
    var tpl, head, rowHtml;
    var sk = slideKey(sl, b); var prev = ST.prevRank[sk] || {}; var moves = ST.moves[sk] || {};
    if (sl.kind === 'ach') {
      var apps = b.apparatus || []; var nA = c.n_apps || apps.length || 1;
      var sw = narrow ? 92 : Math.max(104, Math.min(140, Math.floor((g.w - 700) / (apps.length + 3))));
      tpl = Math.round(rowH * 0.62) + 'px ' + (ph * 0.8 + 14) + 'px minmax(0,1fr) ' + apps.map(function () { return sw + 'px'; }).join(' ') + ' ' + (sw + 14) + 'px ' + (sw + 30) + 'px ' + (narrow ? 130 : 170) + 'px';
      head = '<div>No</div><div></div><div>Atlet</div>' + apps.map(function (a) { return '<div class="r">' + esc(a.name || a.code) + '</div>'; }).join('') + '<div class="r">AA</div><div class="r">Score</div><div class="m">Medali</div>';
      rowHtml = function (x) {
        var done = x.n >= nA && x.total != null; var scv = x.total != null ? trunc3(x.total / nA) : null; var md = done ? ACH_MED(scv) : null;
        return '<div class="rk so" style="font-size:' + Math.round(fs * 0.9) + 'px">' + esc(x.rank) + '</div>' + phHtml(x, 'ph', 'width:' + Math.round(ph * 0.8) + 'px;height:' + ph + 'px;font-size:' + Math.round(fs * 0.55) + 'px') +
          '<div class="nm"><div class="n" style="font-size:' + fs + 'px">' + esc(x.name) + '</div><div class="c" style="font-size:' + Math.round(fs * 0.56) + 'px">' + esc(x.club || '') + '</div></div>' +
          apps.map(function (a) { return '<div class="sc" style="font-size:' + sz + 'px">' + (x.apps[a.code] ? f3(x.apps[a.code].total) : '<i>–</i>') + '</div>'; }).join('') +
          '<div class="sc" style="font-size:' + sz + 'px">' + f3(x.total) + '</div><div class="sc tot" style="font-size:' + Math.round(fs * 1.05) + 'px">' + (done ? f3(scv) : '<i>–</i>') + '</div>' +
          '<div class="m">' + (md ? '<span class="achm ' + md[0] + '" style="font-size:' + Math.round(fs * 0.6) + 'px">' + md[1] + '</span>' : '<i>' + x.n + '/' + nA + '</i>') + '</div>';
      };
    } else {
      var withA = L.some(function (x) { return x.a != null; });
      var num = narrow ? '128px' : '150px';
      tpl = Math.round(rowH * 0.78) + 'px ' + (Math.round(ph * 0.8) + 14) + 'px minmax(0,1fr) ' + num + ' ' + (narrow ? '136px' : '170px') + (withA ? ' ' + num : '') + ' ' + (narrow ? '124px' : '150px') + ' ' + (narrow ? '176px' : '220px');
      head = '<div>#</div><div></div><div>Atlet</div><div class="r">D</div><div class="r">' + (sl.kind === 'aa' ? 'E' : 'E (rata²)') + '</div>' + (withA ? '<div class="r">A</div>' : '') + '<div class="r">Pen</div><div class="r">Total</div>';
      rowHtml = function (x) {
        var mv = moves[x.id]; var mvh = mv ? '<span class="mv ' + (mv > 0 ? 'up' : 'dn') + '">' + (mv > 0 ? '▲' : '▼') + Math.abs(mv) + '</span>' : '';
        return '<div class="rk r' + (x.rank <= 3 ? x.rank : 'n') + '" style="font-size:' + Math.round(fs * 1.05) + 'px"><b>' + x.rank + '</b>' + mvh + '</div>' + phHtml(x, 'ph', 'width:' + Math.round(ph * 0.8) + 'px;height:' + ph + 'px;font-size:' + Math.round(fs * 0.55) + 'px') +
          '<div class="nm"><div class="n" style="font-size:' + fs + 'px">' + esc(x.name) + '</div><div class="c" style="font-size:' + Math.round(fs * 0.56) + 'px">' + esc(x.club || '') + '</div></div>' +
          '<div class="sc" style="font-size:' + sz + 'px">' + f3(x.d) + '</div><div class="sc" style="font-size:' + sz + 'px">' + f3(x.e) + '</div>' +
          (withA ? '<div class="sc" style="font-size:' + sz + 'px">' + f3(x.a) + '</div>' : '') +
          '<div class="sc pen" style="font-size:' + sz + 'px">' + (x.pen ? '−' + f3(x.pen) : '0.000') + '</div>' +
          '<div class="sc tot" style="font-size:' + Math.round(fs * (narrow ? 0.95 : 1.1)) + 'px">' + f3(x.total) + '</div>';
      };
    }
    cols.style.gridTemplateColumns = tpl; cols.style.fontSize = (narrow ? 15 : 18) + 'px'; cols.innerHTML = head;
    var before = {}; rowsEl.querySelectorAll('.row').forEach(function (r) { before[r.dataset.id] = r.style.transform; });
    rowsEl.innerHTML = L.slice(from, to).map(function (x, i) {
      return '<div class="row' + (sl.kind !== 'ach' && x.rank === 1 ? ' top1' : '') + (ST.lastScore && ST.lastScore.id === x.id && Date.now() - ST.lastScore.t < FRESH_MS ? ' fresh' : '') + '" data-id="' + x.id + '" style="height:' + (rowH - gap) + 'px;transform:translateY(' + (i * rowH) + 'px)">' +
        '<div class="ri" style="grid-template-columns:' + tpl + ';animation-delay:' + (animate === 'cascade' ? i * 70 : 0) + 'ms">' + rowHtml(x) + '</div></div>';
    }).join('') || '<div class="empty-b"><span class="ast">' + STAR + '</span>' + ((b.rows || []).length ? 'Menunggu nilai alat ini' : 'Menunggu nilai pertama') + '</div>';
    rowsEl.classList.toggle('cascade', animate === 'cascade');
    // total atlet yang baru dinilai bergulir dari nilai lama ke nilai baru (sekali saja)
    var prevT = ST.prevTot[sk] || {};
    if (sl.kind !== 'ach' && ST.lastScore && Date.now() - ST.lastScore.t < FRESH_MS) {
      var fx = L.find(function (x) { return x.id === ST.lastScore.id; }); var rkey = fx && sk + '|' + fx.id + '|' + fx.total;
      if (fx && !ST.rolled[rkey] && prevT[fx.id] !== fx.total) {
        ST.rolled[rkey] = 1; var tEl = rowsEl.querySelector('.row[data-id="' + fx.id + '"] .sc.tot');
        if (tEl) setTimeout(function () { rollScore(tEl, prevT[fx.id] || 0, fx.total, 1800); }, 350);
      }
    }
    var ctot = {}; L.forEach(function (x) { ctot[x.id] = x.total; }); ST.prevTot[sk] = ctot;
    if (animate === true) rowsEl.querySelectorAll('.row').forEach(function (r) {
      var old = before[r.dataset.id];
      if (old && old !== r.style.transform) { var nu = r.style.transform; r.style.transition = 'none'; r.style.transform = old; void r.offsetHeight; r.style.transition = ''; r.style.transform = nu; }
      else if (!old) r.classList.add('pop');
    });
    // peringkat sebelumnya per papan (untuk panah naik/turun)
    var cur = {}; L.forEach(function (x) { cur[x.id] = x.rank; }); ST.prevRank[sk] = cur; void prev;
    if (g.side) drawSide(F, b, sl, L);
    var nB = new Set(ST.slides.map(function (s) { return s.b; })).size;
    var foot = (b.rows || []).length + ' dari ' + (c.competitors || '–') + ' atlet sudah dinilai' + (P.length > 1 ? ' · slide ' + (ST.pi + 1) + '/' + P.length : '') + (nB > 1 ? ' · ' + nB + ' kategori bergantian' : '');
    if (sl.kind === 'ach') foot += ' · Score = AA ÷ ' + (c.n_apps || 1) + ' alat · Gold ≥ 9,000 · Silver ≥ 8,500';
    if (ST.view.slotDisc) foot += ' · TV ' + SLOT + ': ' + DN[ST.view.slotDisc];
    document.getElementById('foot').textContent = foot;
    var pr = document.getElementById('prog'); pr.style.transition = 'none'; pr.style.width = '0';
    if (P.length > 1 || ST.slides.length > 1) requestAnimationFrame(function () { requestAnimationFrame(function () { pr.style.transition = 'width ' + (D.page_secs || 8) + 's linear'; pr.style.width = '100%'; }); });
  }
  // panel samping (layout 2): nilai terakhir + tiga teratas
  function drawSide(F, b, sl, L) {
    var el = document.getElementById('side'); if (!el) return;
    var ls = ST.lastScore && ST.lastScore.board === b.key ? ST.lastScore : null;
    var lr = ls && (b.rows || []).find(function (r) { return r.id === ls.id; });
    var a = lr && lr.apps && lr.apps[ls.code];
    var top = sl.kind === 'ach' ? [] : L.slice(0, 3);
    el.innerHTML = '<div class="sd-h">Nilai terakhir</div>' + (a ? '<div class="sd-last">' + phHtml(lr, 'ph', 'width:92px;height:116px;font-size:30px') +
      '<div class="nm"><div class="n">' + esc(lr.name) + '</div><div class="c">' + esc(lr.club || '') + ' · ' + esc(appName(b, ls.code)) + '</div></div><div class="big">' + f3(a.total) + '</div></div>' : '<div class="sd-none">Belum ada</div>') +
      (top.length ? '<div class="sd-h">Tiga teratas · ' + (sl.kind === 'aa' ? 'Serba Bisa' : esc(sl.name || '')) + '</div>' + top.map(function (x) { return '<div class="sd-top"><b class="rk r' + x.rank + '">' + x.rank + '</b><span>' + esc(x.name) + '</span><em>' + f3(x.total) + '</em></div>'; }).join('') : '');
  }
  var appName = function (b, code) { var a = (b.apparatus || []).find(function (x) { return x.code === code; }); return a ? a.name : code; };

  // ---------------- angka bergulir (Odometer dari adjisena.com, milik sendiri) ----------------
  // Nilai x 1000 sebagai bilangan bulat; pemisah ribuan "." = koma desimal skor (12193 -> 12.193).
  // Kolom satuan berputar terus; kolom lebih tinggi hanya berputar saat kolom di bawahnya lewat 9 -> 0.
  var ODO_EASE = function (t) { return t === 1 ? 1 : 1 - Math.pow(2, -10 * t); };
  function odometer(el, opts) {
    opts = opts || {};
    var sep = opts.sep == null ? '.' : opts.sep, dur = opts.duration || 700, minCols = opts.minDigits || 4;
    var cols = [], seps = [], cur = 0, from = 0, to = 0, t0 = 0, raf = 0;
    el.classList.add('odo'); el.innerHTML = '';
    var strip = '<span class="odo-s">' + '01234567890'.split('').map(function (d) { return '<span>' + d + '</span>'; }).join('') + '</span>';
    var digits = function (v) { return Math.max(minCols, String(Math.floor(Math.abs(v))).length); };
    var ensure = function (n) {
      while (cols.length < n) {
        var p = cols.length;
        if (p > 0 && p % 3 === 0 && sep) { var s = document.createElement('span'); s.className = 'odo-sep'; s.textContent = sep; el.insertBefore(s, el.firstChild); seps[p] = s; }
        var c = document.createElement('span'); c.className = 'odo-c'; c.innerHTML = strip; el.insertBefore(c, el.firstChild); cols.push(c);
      }
    };
    var paint = function (v) {
      ensure(Math.max(digits(v), digits(to)));
      var live = digits(v);   // kolom puluhan muncul (melebar) begitu angka melewati 10
      for (var p = 0; p < cols.length; p++) {
        var unit = Math.pow(10, p), pos = Math.floor(v / unit) % 10;
        if (p === 0) pos = v % 10; else { var r = (v % unit) - (unit - 1); if (r > 0) pos += r; }   // berputar hanya saat bagian bawah lewat ...9 -> ...0
        cols[p].firstChild.style.transform = 'translateY(' + (-pos * 1.2).toFixed(4) + 'em)';
        var on = p < live; cols[p].classList.toggle('off', !on); if (seps[p]) seps[p].classList.toggle('off', !on);
      }
    };
    var tick = function (now) {
      var k = Math.min(1, (now - t0) / dur); cur = from + (to - from) * ODO_EASE(k); paint(Math.max(0, cur));
      if (k < 1) raf = requestAnimationFrame(tick); else { raf = 0; cur = to; paint(to); if (opts.onDone) opts.onDone(); }
    };
    var api = {
      set: function (v, o) {
        to = Math.max(0, Math.round(v));
        if ((o && o.instant) || REDUCED()) { cancelAnimationFrame(raf); raf = 0; cur = to; paint(to); if (!(o && o.instant) && opts.onDone) opts.onDone(); return api; }
        if (o && o.duration) dur = o.duration;
        from = cur; t0 = performance.now(); if (!raf) raf = requestAnimationFrame(tick); return api;
      }
    };
    api.set(opts.value || 0, { instant: true });
    return api;
  }
  var REDUCED = function () { return window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches; };
  var k1000 = function (v) { return Math.round(Number(v || 0) * 1000); };
  // gulirkan angka skor di elemen (teks "12.193") dari nilai lama ke nilai baru
  function rollScore(el, fromV, toV, ms, onDone) {
    if (!el) return; var neg = toV < 0;
    el.textContent = ''; if (neg) el.appendChild(document.createTextNode('−'));
    var s = document.createElement('span'); el.appendChild(s);
    odometer(s, { value: k1000(Math.abs(fromV || 0)), onDone: onDone }).set(k1000(Math.abs(toV)), { duration: ms || 1400 });
  }

  // ---------------- Page turn: gelombang warna Jabar Open, halaman berikutnya menunggu di belakangnya ----------------
  // Mengikuti "Page turn" (glass-sweep) di adjisena.com, tetapi ringan: tanpa WebGL & View Transitions (tidak ada di
  // banyak browser Smart TV). Gambar halaman lama (salinan DOM) ditaruh di depan, halaman baru langsung dipasang di
  // belakangnya; gelombang melintas dan memotong halaman lama tepat di belakang punggungnya. Hanya transform.
  // Warna dari belakang ke depan (revisi 11 Des, tanpa navy besar): jejak & badan merah-oranye, emas, garis biru tipis (aksen), garis putih.
  var PT = { W: 1920, H: 1080, bulge: 130, edge: 370, wake: 900, run: 1650 };
  var turning = false;
  function waveSvg() {
    var W = PT.wake + 40, H = PT.H, bulge = PT.bulge, front = PT.wake;
    // garis depan melengkung: tengah memimpin, ujung atas & bawah tertinggal sebanyak bulge
    var curve = function (off) {
      var pts = [];
      for (var y = -60; y <= H + 60; y += 40) { var t = (y - H / 2) / (H / 2 + 60); pts.push([front - off - bulge * t * t, y]); }
      return pts;
    };
    var band = function (o1, o2, fill) {
      var a = curve(o1), b = curve(o2).reverse();
      return '<path fill="' + fill + '" d="M' + a.concat(b).map(function (p) { return p[0].toFixed(1) + ' ' + p[1]; }).join(' L') + 'Z"/>';
    };
    var dots = ''; for (var i = 0; i < 26; i++) { var dy = (i * 97) % H, dx = front - 380 - ((i * 53) % 420); dots += '<circle cx="' + dx + '" cy="' + dy + '" r="' + (2 + (i % 3)) + '" fill="#fff4d6" opacity="' + (0.35 + (i % 4) * 0.15) + '"/>'; }
    return '<svg width="' + W + '" height="' + H + '" viewBox="0 0 ' + W + ' ' + H + '" aria-hidden="true"><defs>' +
      '<linearGradient id="ptw" x1="0" x2="1"><stop offset="0" stop-color="#ff7a52" stop-opacity="0"/><stop offset=".42" stop-color="#ff6a45" stop-opacity=".92"/><stop offset="1" stop-color="#ff5a3c"/></linearGradient>' +
      '<linearGradient id="ptr" x1="0" x2="1"><stop offset="0" stop-color="#ff5a3c"/><stop offset="1" stop-color="#e2452a"/></linearGradient>' +
      '<linearGradient id="ptg" x1="0" x2="1"><stop offset="0" stop-color="#e4c87d"/><stop offset="1" stop-color="#f6e3a8"/></linearGradient></defs>' +
      band(300, front, 'url(#ptw)') + band(110, 300, 'url(#ptr)') + band(46, 110, 'url(#ptg)') + band(26, 46, '#2c4c7b') + band(0, 26, '#ffffff') + dots + '</svg>';
  }
  var easeIO = function (k) { return k < 0.5 ? 4 * k * k * k : 1 - Math.pow(-2 * k + 2, 3) / 2; };
  function turn(from, change, done) {
    var st = document.getElementById('stage');
    if (!st || turning || MOBILE || REDUCED()) { change(); if (done) done(); return; }
    turning = true;
    var W = PT.W, right = from === 'right';
    var old = document.createElement('div'); old.className = 'pt-old';
    var inner = document.createElement('div'); inner.className = 'pt-in';
    Array.prototype.forEach.call(st.children, function (c) {
      if (/pt-|wipe/.test(c.className) || c.id === 'wipe') return;
      if (c.id === 'rv' && !/show/.test(c.className)) return;
      inner.appendChild(c.cloneNode(true));
    });
    inner.querySelectorAll('iframe').forEach(function (f) { var d = document.createElement('div'); d.className = 'cam-ph'; f.parentNode.replaceChild(d, f); });
    inner.querySelectorAll('[id]').forEach(function (e) { e.removeAttribute('id'); });
    inner.style.background = getComputedStyle(st).backgroundImage !== 'none' ? getComputedStyle(st).backgroundImage : '#fff';
    old.appendChild(inner);
    var wave = document.createElement('div'); wave.className = 'pt-wave' + (right ? ' rt' : ''); wave.innerHTML = waveSvg();
    st.appendChild(old); st.appendChild(wave);
    // sisa layar di atas/bawah papan (lihat fit): gelombang ikut memanjang agar menutup seluruh layar
    var gy = parseFloat(st.style.getPropertyValue('--gy')) || 0, sy = ' scaleY(' + ((PT.H + 2 * gy) / PT.H).toFixed(4) + ')';
    wave.style.top = (-gy) + 'px';
    inner.style.transformOrigin = (right ? '100%' : '0%') + ' 50%';
    try { change(); } catch (e) { /* halaman baru tetap diganti */ }
    var startX = -10, endX = W + PT.wake + 20, t0 = performance.now(), dur = PT.run;
    var frame = function (now) {
      var k = Math.min(1, (now - t0) / dur), X = startX + (endX - startX) * easeIO(k);
      var cut = Math.max(0, X - PT.edge);                      // berapa banyak halaman lama sudah tergulung
      var lean = 1 - 0.035 * Math.min(1, k * 2.2);             // halaman lama sedikit "condong" menjauh
      if (right) { old.style.transform = 'translateX(' + (-cut) + 'px)'; inner.style.transform = 'translateX(' + cut + 'px) scale(' + lean + ')'; wave.style.transform = 'translateX(' + (W - X + PT.wake) + 'px) scaleX(-1)' + sy; }
      else { old.style.transform = 'translateX(' + cut + 'px)'; inner.style.transform = 'translateX(' + (-cut) + 'px) scale(' + lean + ')'; wave.style.transform = 'translateX(' + (X - PT.wake) + 'px)' + sy; }
      if (k < 1) requestAnimationFrame(frame);
      else { old.remove(); wave.remove(); turning = false; if (done) done(); }
    };
    requestAnimationFrame(frame);
  }
  function slideTitle() { return ''; }

  function schedulePage() {
    clearTimeout(ST.timer);
    if (ST.mode !== 'board' || MOBILE || ST.revealing || ST.hold) return;
    ST.timer = setTimeout(function () {
      var sl = ST.slides[ST.si]; var b = ST.view.boards[sl.b];
      var n = pagesOf(ranked(b.rows || [], sl).length, effLayout(ST.view.display || {})).length;
      if (ST.pi + 1 < n) { ST.pi++; renderTV('cascade'); schedulePage(); return; }
      var nx = (ST.si + 1) % Math.max(1, ST.slides.length);
      if (nx === ST.si) { ST.pi = 0; renderTV('cascade'); schedulePage(); return; }
      turn('right', function () { ST.si = nx; ST.pi = 0; renderTV('cascade'); });
      schedulePage();
    }, ((ST.view.display || {}).page_secs || 8) * 1000);
  }

  // ---------------- sorotan nilai baru (layar penuh, TV) ----------------
  function revealHtml(ev) {
    var F = ST.view; var b = F.boards[ev.bi]; var c = b.category || {}; var r = (b.rows || []).find(function (x) { return x.id === ev.id; });
    if (!r) return '';
    var a = r.apps[ev.code] || {}; var ach = c.achievement;
    var L = ranked(b.rows || [], { kind: 'app', code: ev.code }); var me = L.find(function (x) { return x.id === ev.id; });
    var LA = ach ? [] : ranked(b.rows || [], { kind: 'aa' }); var meA = LA.find(function (x) { return x.id === ev.id; });
    var nA = c.n_apps || (b.apparatus || []).length || 1;
    var chips = [['D', a.d], ['E', a.e]].concat(a.a != null ? [['A', a.a]] : []).concat([['Pen', a.pen ? -a.pen : 0]]);
    var badge;
    if (ach) {
      var done = r.n >= nA; var scv = r.total != null ? trunc3(r.total / nA) : null; var md = done ? ACH_MED(scv) : null;
      badge = done ? '<div class="rv-rank"><small>Score</small><b>' + f3(scv) + '</b>' + (md ? '<span class="achm ' + md[0] + '">' + md[1] + '</span>' : '') + '</div>'
        : '<div class="rv-rank"><small>Alat dinilai</small><b>' + r.n + '/' + nA + '</b></div>';
    } else {
      badge = '<div class="rv-rank' + (me && me.rank === 1 ? ' gold' : '') + '"><small>Peringkat ' + esc(appName(b, ev.code)) + '</small><b>' + (me ? me.rank : '–') + '</b>' +
        (meA && (b.apparatus || []).length > 1 ? '<span class="aa">Serba Bisa: #' + meA.rank + ' · ' + f3(meA.total) + '</span>' : '') + '</div>';
    }
    return '<div class="rv-bg"><span class="dots"></span><img class="deco rs1" src="' + img('deco/star-gold.webp') + '" alt=""><img class="deco rkw" src="' + img('deco/string-red.webp') + '" alt=""></div>' +
      '<div class="rv-block"></div><img class="deco rs2" src="' + img('deco/star-gold.webp') + '" alt="">' +
      '<div class="rv-intro"><b>Naik ke Puncak!</b><span>' + esc(DN[c.discipline] || '') + ' · ' + esc(c.name || '') + '</span><em>' + (ev.big === 'aa' ? 'Serba Bisa' : esc(appName(b, ev.code))) + '</em></div>' +
      '<div class="rv-tag"><span class="dot"></span>NAIK KE PUNCAK' + (b.mode === 'dummy' ? ' · SIMULASI' : '') + '</div>' +
      '<div class="rv-photo">' + phHtml(r, 'ph', '') + '</div>' +
      '<div class="rv-body"><div class="rv-cat">' + esc(DN[c.discipline] || '') + ' · ' + esc(c.name || '') + '</div>' +
      '<div class="rv-name">' + esc(r.name) + '</div><div class="rv-club">' + esc(r.club || '') + '</div>' +
      '<div class="rv-app">' + esc(appName(b, ev.code)) + '</div>' +
      '<div class="rv-chips">' + chips.map(function (x, i) { return '<div class="chip" style="--i:' + i + '"><small>' + x[0] + '</small><b data-v="' + (x[1] == null ? '' : x[1]) + '">' + (x[1] == null ? '–' : '0.000') + '</b></div>'; }).join('') + '</div>' +
      '<div class="rv-total"><small>Total</small><b data-to="' + Number(a.total || 0) + '">0.000</b><span class="ring"></span></div>' + badge + '</div>' +
      '<div class="rv-unoff">Nilai sementara, belum diverifikasi panitia · Hasil resmi di gimnastikjabaropen2026.com/hasil.html</div>' +
      (!ach && me && me.rank === 1 ? '<div class="burst">' + [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11].map(function (i) { return '<span style="--a:' + (i * 30) + 'deg">' + STAR + '</span>'; }).join('') + '</div>' : '');
  }
  // urutan dramatis: D, E, (A), Pen bergulir satu per satu, lalu Total bergulir dari 0 dan "mendarat" (emas + hentakan),
  // lalu cap peringkat jatuh dan (peringkat 1) ledakan bintang
  function playReveal(el, quick) {
    el.classList.add('go');
    var chips = el.querySelectorAll('.chip b[data-v]'); var base = quick ? 250 : 450, step = quick ? 160 : 260, cd = quick ? 600 : 900;
    chips.forEach(function (b, i) { if (b.dataset.v === '') return; setTimeout(function () { rollScore(b, 0, Number(b.dataset.v), cd); }, base + i * step); });
    var tot = el.querySelector('.rv-total b'); var tStart = base + chips.length * step + (quick ? 150 : 350), tDur = quick ? 1500 : 2600;
    setTimeout(function () {
      el.querySelector('.rv-total').classList.add('rolling');
      rollScore(tot, 0, Number(tot.dataset.to), tDur, function () { el.querySelector('.rv-total').classList.remove('rolling'); el.querySelector('.rv-total').classList.add('landed'); el.classList.add('landed'); });
    }, tStart);
    return tStart + tDur;
  }
  // Aturan (disetujui PM 11 Des 2026): setiap nilai mendapat perlakuan yang SAMA, banner bawah "Nilai Baru!".
  // Layar penuh hanya untuk momen: NAIK KE PUNCAK (peringkat 1 baru) di satu alat (minimal 4 atlet sudah dinilai di alat itu) atau di
  // serba bisa (minimal 4 atlet punya total). Kategori Festival (tanpa peringkat) selalu banner.
  function bigMoment(ev) {
    var b = ST.view.boards[ev.bi]; var c = b.category || {}; if (c.achievement) return false;
    var rows = b.rows || []; var me = rows.find(function (r) { return r.id === ev.id; }); var a = me && me.apps[ev.code]; if (!a) return false;
    var others = rows.filter(function (r) { return r.id !== ev.id; });
    var oa = others.map(function (r) { return r.apps && r.apps[ev.code]; }).filter(Boolean);
    if (oa.length >= 3 && oa.every(function (x) { return Number(a.total) > Number(x.total); })) return 'app';
    if ((b.apparatus || []).length > 1) {
      var ot = others.filter(function (r) { return r.total != null; }).map(function (r) { return Number(r.total); });
      if (ot.length >= 3) { var mx = Math.max.apply(null, ot); if (Number(me.total) > mx && Number(me.total) - Number(a.total) <= mx) return 'aa'; }
    }
    return false;
  }
  function bannerHtml(ev) {
    var b = ST.view.boards[ev.bi]; var c = b.category || {}; var r = (b.rows || []).find(function (x) { return x.id === ev.id; }); if (!r) return '';
    var a = r.apps[ev.code] || {}; var nA = c.n_apps || (b.apparatus || []).length || 1; var side;
    if (c.achievement) {
      var done = r.n >= nA; var scv = r.total != null ? trunc3(r.total / nA) : null; var md = done ? ACH_MED(scv) : null;
      side = done ? '<div class="lt-rk"><small>Score</small><b>' + f3(scv) + '</b>' + (md ? '<span class="achm ' + md[0] + '">' + md[1] + '</span>' : '') + '</div>' : '<div class="lt-rk"><small>Alat dinilai</small><b>' + r.n + '/' + nA + '</b></div>';
    } else {
      var me = ranked(b.rows || [], { kind: 'app', code: ev.code }).find(function (x) { return x.id === ev.id; });
      side = '<div class="lt-rk' + (me && me.rank <= 3 ? ' r' + me.rank : '') + '"><small>Peringkat ' + esc(appName(b, ev.code)) + '</small><b>' + (me ? me.rank : '–') + '</b></div>';
    }
    var chips = [['D', a.d], ['E', a.e]].concat(a.a != null ? [['A', a.a]] : []).concat([['Pen', a.pen ? -a.pen : 0]]);
    return '<div class="lt-in"><div class="lt-flag"><span><i class="dot"></i>' + (b.mode === 'dummy' ? 'SIMULASI' : 'LIVE') + '</span><b>Nilai Baru!</b></div>' +
      '<div class="lt-body">' + phHtml(r, 'ph lt-ph', '') +
      '<div class="lt-info"><div class="lt-meta">' + esc(DN[c.discipline] || '') + ' · ' + esc(c.name || '') + ' · <b>' + esc(appName(b, ev.code)) + '</b></div>' +
      '<div class="lt-name">' + esc(r.name) + '</div><div class="lt-club">' + esc(r.club || '') + '</div>' +
      '<div class="lt-chips">' + chips.map(function (x) { return '<span><small>' + x[0] + '</small><b data-v="' + (x[1] == null ? '' : x[1]) + '">' + (x[1] == null ? '–' : '0.000') + '</b></span>'; }).join('') + '</div></div>' +
      '<div class="lt-tot"><small>Total</small><b>0.000</b></div>' + side + '</div></div>';
  }
  function bannerNext(ev, quick) {
    var el = document.getElementById('lt'); var html = bannerHtml(ev); if (!html) return false;
    ST.revealing = true; clearTimeout(ST.timer);
    renderTV(true);                                   // papan langsung memperlihatkan baris baru (berkilau oranye)
    el.innerHTML = html; el.className = 'lt show';
    var a = ((ST.view.boards[ev.bi].rows || []).find(function (x) { return x.id === ev.id; }) || { apps: {} }).apps[ev.code] || {};
    var openAt = quick ? 500 : 800;                    // "Nilai Baru!" tampil dulu, lalu banner terbuka
    setTimeout(function () {
      el.classList.add('go');
      el.querySelectorAll('.lt-chips b[data-v]').forEach(function (b, i) { if (b.dataset.v !== '') setTimeout(function () { rollScore(b, 0, Number(b.dataset.v), 700); }, 250 + i * 180); });
      setTimeout(function () { rollScore(el.querySelector('.lt-tot b'), 0, Number(a.total || 0), quick ? 1100 : 1700, function () { el.classList.add('landed'); }); }, 500);
    }, openAt);
    var hold = Math.max(3, Math.min(15, Number((ST.view.display || {}).reveal_secs) || 6)) * 1000;
    setTimeout(function () {
      el.classList.add('out');
      setTimeout(function () { el.className = 'lt'; el.innerHTML = ''; if (!revealNext()) { ST.revealing = false; renderTV(true); schedulePage(); } }, 600);
    }, openAt + (quick ? 2600 : Math.max(hold, 4500)));
    return true;
  }
  function revealNext() {
    var D = (ST.view && ST.view.display) || {};
    if (!ST.reveal.length || D.reveal === false || MOBILE) { ST.reveal = []; ST.revealing = false; return false; }
    var ev = ST.reveal.shift(); var el = document.getElementById('rv');
    ev.big = bigMoment(ev);
    if (!ev.big) return bannerNext(ev, ST.reveal.length >= 1) || revealNext();
    var html = revealHtml(ev); if (!html) return revealNext();
    ST.revealing = true; clearTimeout(ST.timer);
    var quick = ST.reveal.length >= 1;
    var hold = Math.max(3, Math.min(15, Number(D.reveal_secs) || 6)) * 1000;
    turn('left', function () { el.innerHTML = html; el.className = 'rv show'; }, function () {
      var intro = quick ? 900 : 1500;      // "Nilai Baru!" dulu, supaya penonton siap membaca nama & nilai
      var landAt = intro + 400;
      setTimeout(function () { landAt = playReveal(el, quick); }, intro);
      landAt += quick ? 2600 : 4400;
      setTimeout(function () {
        turn('right', function () { el.className = 'rv'; el.innerHTML = ''; if (!ST.reveal.length) renderTV(true); }, function () {
          if (!revealNext()) { ST.revealing = false; schedulePage(); }
        });
      }, landAt + (quick ? Math.min(hold, 2500) : Math.max(hold - 2000, 2500)));
    });
    return true;
  }

  // ---------------- layar khusus (TV & ponsel) ----------------
  function card(html, cls) {
    clearTimeout(ST.timer); camKey = '';
    if (MOBILE) { var m = document.getElementById('mbody'); if (m) m.innerHTML = '<div class="m-card ' + (cls || '') + '">' + html + '</div>'; var h = document.getElementById('mhead'); if (h) h.innerHTML = ''; return; }
    var stage = document.getElementById('stage'); stage.classList.remove('app', 'ach', 'idle');
    document.getElementById('dmy').hidden = true; document.getElementById('foot').textContent = ''; document.getElementById('pg').textContent = '';
    document.getElementById('prog').style.width = '0';
    setHead('Jabar Open 2026 · Live Score', 'Public Live View', '');
    document.getElementById('main').innerHTML = '<div class="lv-card-c ' + (cls || '') + '">' + html + '</div>';
    setTicker(ST.feed ? ST.feed.ticker : '');
  }
  var fmtDay = function (d) { return HARI[new Date(d + 'T12:00:00+07:00').getUTCDay()] + ', ' + Number(d.slice(8, 10)) + ' ' + BLN[Number(d.slice(5, 7)) - 1]; };
  function idle(F) {
    var n = F.next; var w = watchLink(F);
    if (!MOBILE) { idleTV(F); return; }
    card('<img class="m-idle-img" src="' + img('hero/athletes-800.webp') + '" alt="">' + '<span class="ast big">' + STAR + '</span><h2>Belum ada pertandingan yang sedang dinilai</h2>' +
      (n ? '<p class="nx"><small>Berikutnya</small><b>' + esc(DN[n.discipline] || '') + ' · ' + esc(n.name) + '</b>' + (n.title ? '<span>' + esc(n.title) + '</span>' : '') + '<em>' + fmtDay(n.day) + ' · ' + String(n.start_time).slice(0, 5) + ' WIB</em></p>' : '') +
      '<p class="sm">Halaman ini berganti sendiri begitu nilai pertama diverifikasi.</p>' +
      (MOBILE ? '<p class="acts"><a href="startlist.html">Start list & jadwal</a>' + (w ? '<a href="' + esc(w) + '" target="_blank" rel="noopener">' + watchLabel(w) + '</a>' : '') + '</p>' : ''));
  }
  // layar menunggu TV: hero beranda (tiga pesenam, pita medali), sesi berikutnya
  function idleTV(F) {
    clearTimeout(ST.timer); camKey = '';
    var n = F.next; var stage = document.getElementById('stage'); stage.classList.remove('app', 'ach'); stage.classList.add('idle');
    document.getElementById('dmy').hidden = true; document.getElementById('foot').textContent = ''; document.getElementById('pg').textContent = '';
    document.getElementById('prog').style.width = '0';
    setHead('Jabar Open 2026 · Live Score', 'Public Live View', '');
    document.getElementById('main').innerHTML = '<div class="idl">' +
      '<img class="idl-star" src="' + img('deco/star-red.webp') + '" alt="">' +
      '<h1 class="idl-t"><span>Satu arena.</span><span><em>Empat disiplin.</em></span><span>Ratusan mimpi.<img src="' + img('deco/star-red.webp') + '" alt=""></span></h1>' +
      (n ? '<div class="idl-nx"><small>Berikutnya</small><b>' + esc(DN[n.discipline] || '') + ' · ' + esc(n.name) + '</b>' + (n.title ? '<span>' + esc(n.title) + '</span>' : '') + '<em>' + fmtDay(n.day) + ' · ' + String(n.start_time).slice(0, 5) + ' WIB</em></div>'
         : '<div class="idl-nx"><small>Live score</small><b>Menunggu nilai pertama</b><span>Layar ini berganti sendiri begitu nilai diverifikasi.</span></div>') +
      '<img class="idl-ath" src="' + img('hero/athletes.webp') + '" alt="">' +
      '<img class="idl-strip" src="' + img('hero/strip.webp') + '" alt=""></div>';
    setTicker(ST.feed ? ST.feed.ticker : '');
  }
  var retryT = null;
  function full(F) {
    ST.mode = 'full'; unsubscribe();
    var secs = 30 + Math.floor(Math.random() * 30); var w = watchLink(F);
    card('<h2>Live View sedang penuh</h2><p>Penonton online dibatasi <b>' + (F.cap || 50) + ' perangkat</b> sekaligus agar layar di venue tetap lancar. Mencoba lagi otomatis dalam <b id="cd">' + secs + '</b> detik.</p>' +
      '<p class="acts">' + (w ? '<a class="pri" href="' + esc(w) + '" target="_blank" rel="noopener">' + watchLabel(w) + '</a>' : '') + '<a href="hasil.html">Hasil resmi</a><a href="startlist.html">Start list & jadwal</a></p>', 'wait');
    var left = secs; clearInterval(retryT);
    retryT = setInterval(function () { left--; var cd = document.getElementById('cd'); if (cd) cd.textContent = Math.max(0, left); if (left <= 0) { clearInterval(retryT); pull(); } }, 1000);
  }

  // =====================================================================
  //  PONSEL: kartu vertikal
  // =====================================================================
  var M = { board: null, tab: null, userPicked: false };
  function shellM() {
    document.body.className = 'is-m';
    app.innerHTML = '<header class="m-top"><a href="index.html" class="m-logo"><img src="' + img('brand/jabar-open.webp') + '" alt="Jabar Open 2026"><i></i><img src="' + img('brand/gi-jabar.webp') + '" alt="GI Jawa Barat"></a>' +
      '<span class="m-unoff">Nilai sementara</span><span class="m-live"><span class="dot" id="dot"></span>LIVE</span></header>' +
      '<div class="m-dmy" id="dmy" hidden>' + DUMMY_TXT + '</div><div id="mcam"></div><nav class="m-sw" id="sw"></nav><div id="mhead"></div><main id="mbody" class="m-body"></main>' +
      '<footer class="m-foot"><p>' + UNOFF + '</p><p class="acts"><a href="hasil.html">Hasil resmi</a><a href="startlist.html">Start list</a><a id="watch" target="_blank" rel="noopener" hidden></a></p></footer>' +
      '<div class="m-ticker"><div class="tk" id="tk"></div></div><div class="m-toast" id="mtoast"></div>';
  }
  function renderM() {
    var F = ST.view; var boards = (F.boards || []).filter(Boolean);
    var withRows = boards.filter(function (b) { return (b.rows || []).length; }); var list = withRows.length ? withRows : boards.slice(0, 1);
    if (!M.board || !list.some(function (b) { return b.key === M.board; })) { M.board = list[0].key; M.tab = null; }
    var b = list.find(function (x) { return x.key === M.board; }); var c = b.category || {};
    document.getElementById('dmy').hidden = b.mode !== 'dummy';
    setTicker(b.mode === 'dummy' ? F.ticker_dummy : F.ticker); setWatch(F);
    // kamera
    var D = F.display || {}; var cam = camInfo(DEMO && q.get('cam') ? q.get('cam') : D.cam1) || camInfo(D.cam2);
    var mc = document.getElementById('mcam'); var ck = cam ? (cam.src || cam.handle) : '';
    if (mc.dataset.k !== ck) { mc.dataset.k = ck; mc.innerHTML = cam ? '<div class="m-cam">' + camHtml(cam, 0) + '</div>' : ''; hookCams(mc); }
    // pilihan kategori
    var sw = document.getElementById('sw');
    sw.innerHTML = list.length > 1 ? list.map(function (x) { return '<button type="button" data-k="' + esc(x.key) + '" class="' + (x.key === M.board ? 'on' : '') + (x.mode === 'dummy' ? ' dm' : '') + '">' + esc(DS[x.category.discipline] || '') + ' · ' + esc(x.category.name) + '</button>'; }).join('') : '';
    sw.querySelectorAll('button').forEach(function (x) { x.onclick = function () { M.board = x.dataset.k; M.tab = null; M.userPicked = true; renderM(); window.scrollTo({ top: 0, behavior: 'smooth' }); }; });
    // tab alat
    var apps = b.apparatus || []; var tabs;
    if (c.achievement) tabs = [{ k: 'ach', t: 'Urutan tampil' }];
    else if (apps.length <= 1) tabs = [apps[0] ? { k: 'app:' + apps[0].code, t: apps[0].name } : { k: 'aa', t: 'Total' }];
    else tabs = [{ k: 'aa', t: 'Serba Bisa' }].concat(apps.map(function (a) { return { k: 'app:' + a.code, t: a.name }; }));
    if (!M.tab || !tabs.some(function (t) { return t.k === M.tab; })) M.tab = tabs[0].k;
    var sess = sessLabel(F, c.discipline);
    document.getElementById('mhead').innerHTML = '<section class="m-hero"><div class="m-eye">' + esc(DN[c.discipline] || '') + (sess ? ' · ' + esc(sess) : '') + (c.exhibition ? ' · Eksibisi' : '') + '</div>' +
      '<h1>' + esc(c.name || '') + '</h1><div class="m-meta"><span>' + (b.rows || []).length + ' dari ' + (c.competitors || '–') + ' atlet dinilai</span></div>' +
      '<span class="deco"><img src="' + img('deco/star-gold.webp') + '" alt=""></span></section>' +
      (tabs.length > 1 ? '<div class="m-tabs">' + tabs.map(function (t) { return '<button type="button" data-t="' + t.k + '" class="' + (t.k === M.tab ? 'on' : '') + '">' + esc(t.t) + '</button>'; }).join('') + '</div>' : '');
    document.querySelectorAll('.m-tabs button').forEach(function (x) { x.onclick = function () { M.tab = x.dataset.t; renderM(); }; });
    var sl = M.tab === 'ach' ? { kind: 'ach' } : M.tab === 'aa' ? { kind: 'aa' } : { kind: 'app', code: M.tab.slice(4) };
    var L = ranked(b.rows || [], sl); var nA = c.n_apps || apps.length || 1;
    var fresh = ST.lastScore && Date.now() - ST.lastScore.t < FRESH_MS ? ST.lastScore.id : null;
    var mb = document.getElementById('mbody'); var vk = M.board + '|' + M.tab; mb.classList.toggle('anim', M.vk !== vk); M.vk = vk;
    mb.innerHTML = L.length ? L.map(function (x) {
      if (sl.kind === 'ach') {
        var done = x.n >= nA && x.total != null; var scv = x.total != null ? trunc3(x.total / nA) : null; var md = done ? ACH_MED(scv) : null;
        return '<article class="mc' + (fresh === x.id ? ' fresh' : '') + '"><div class="mc-top"><b class="mc-rk so">' + esc(x.rank) + '</b>' + phHtml(x, 'mc-ph') +
          '<div class="mc-nm"><b>' + esc(x.name) + '</b><span>' + esc(x.club || '') + '</span></div><div class="mc-tot"><small>Score</small><b>' + (done ? f3(scv) : '–') + '</b>' + (md ? '<span class="achm ' + md[0] + '">' + md[1] + '</span>' : '') + '</div></div>' +
          '<div class="mc-apps">' + apps.map(function (a) { return '<span><small>' + esc(a.name) + '</small><b>' + (x.apps[a.code] ? f3(x.apps[a.code].total) : '–') + '</b></span>'; }).join('') + '<span><small>AA</small><b>' + f3(x.total) + '</b></span></div></article>';
      }
      return '<article class="mc' + (x.rank === 1 ? ' top1' : '') + (fresh === x.id ? ' fresh' : '') + '"><div class="mc-top"><b class="mc-rk r' + (x.rank <= 3 ? x.rank : 'n') + '">' + x.rank + '</b>' + phHtml(x, 'mc-ph') +
        '<div class="mc-nm"><b>' + esc(x.name) + '</b><span>' + esc(x.club || '') + '</span></div><div class="mc-tot"><small>Total</small><b>' + f3(x.total) + '</b></div></div>' +
        '<div class="mc-apps"><span><small>D</small><b>' + f3(x.d) + '</b></span><span><small>E</small><b>' + f3(x.e) + '</b></span>' + (x.a != null ? '<span><small>A</small><b>' + f3(x.a) + '</b></span>' : '') +
        '<span><small>Pen</small><b>' + (x.pen ? '−' + f3(x.pen) : '0.000') + '</b></span>' + (sl.kind === 'aa' && (b.apparatus || []).length > 1 ? '<span><small>Alat</small><b>' + x.n + '/' + apps.length + '</b></span>' : '') + '</div></article>';
    }).join('') : '<div class="m-card"><span class="ast big">' + STAR + '</span><h2>' + ((b.rows || []).length ? 'Menunggu nilai alat ini' : 'Menunggu nilai pertama') + '</h2></div>';
  }
  function toastM(ev) {
    var b = ST.view.boards[ev.bi]; var r = b && (b.rows || []).find(function (x) { return x.id === ev.id; }); if (!r) return;
    var a = r.apps[ev.code] || {}; var el = document.getElementById('mtoast');
    el.innerHTML = '<button type="button">' + phHtml(r, 'mc-ph') + '<span><small>Nilai baru · ' + esc(appName(b, ev.code)) + '</small><b>' + esc(r.name) + '</b><em>' + esc(b.category.name) + '</em></span><strong>' + f3(a.total) + '</strong></button>';
    el.className = 'm-toast show';
    rollScore(el.querySelector('strong'), 0, a.total, 1600);
    el.querySelector('button').onclick = function () { M.board = b.key; M.tab = b.category.achievement ? 'ach' : 'app:' + ev.code; el.className = 'm-toast'; renderM(); };
    clearTimeout(el._t); el._t = setTimeout(function () { el.className = 'm-toast'; }, 6000);
  }

  // ---------------- pilihan arus (bilah TV) ----------------
  function drawSwitch(F) {
    if (!MOBILE) { var sig = JSON.stringify((F.streams || []).map(function (x) { return x.key + x.name; })); if (sig !== ST.ssig) { ST.ssig = sig; ST.streams = F.streams || []; menuRefresh(); } }
    var sw = document.getElementById('sw'); if (!sw || MOBILE) return;
    var S = F.streams || [];
    if (S.length < 2 && SEL === 'all') { sw.innerHTML = S.length === 1 ? '<span class="one">' + esc(DS[S[0].discipline] || '') + ' · ' + esc(S[0].name) + (S[0].mode === 'dummy' ? ' <i>SIMULASI</i>' : '') + '</span>' : ''; return; }
    var btn = function (key, label, dm) { return '<button type="button" data-k="' + esc(key) + '" class="' + (SEL === key ? 'on' : '') + (dm ? ' dm' : '') + '">' + label + '</button>'; };
    var html = btn('all', 'Bergantian semua');
    S.forEach(function (s) { html += btn(s.key, esc(DS[s.discipline] || '') + ' · ' + esc(s.name) + (s.mode === 'dummy' ? ' <i>SIMULASI</i>' : ''), s.mode === 'dummy'); });
    if (SEL !== 'all' && !S.some(function (s) { return s.key === SEL; })) html += btn(SEL, 'Kategori pilihan', false);
    sw.innerHTML = html;
    sw.querySelectorAll('button').forEach(function (b) {
      b.onclick = function () {
        SEL = b.dataset.k; var u = new URL(location.href);
        if (SEL === 'all') { u.searchParams.delete('kat'); u.searchParams.delete('m'); } else { var p = SEL.split(':'); u.searchParams.set('kat', p[1]); u.searchParams.set('m', p[0]); }
        history.replaceState(null, '', u); ST.si = 0; ST.pi = 0; ST.view = null; ST.sig = ''; pull();
      };
    });
  }

  // nilai baru terverifikasi sejak tarikan sebelumnya (urut waktu)
  function findNew(prev, F) {
    var out = [];
    (F.boards || []).forEach(function (b, bi) {
      if (!b) return; (b.rows || []).forEach(function (r) {
        Object.keys(r.apps || {}).forEach(function (code) {
          var a = r.apps[code]; var k = b.key + ':' + r.id + ':' + code; var at = Number(a.at || 0);
          if (prev && (!prev[k] || prev[k] < at)) out.push({ bi: bi, board: b.key, id: r.id, code: code, at: at });
        });
      });
    });
    return out.sort(function (a, b) { return a.at - b.at; }).slice(-4);
  }
  // perubahan peringkat untuk panah ▲▼ (dibandingkan dengan tarikan sebelumnya)
  function computeMoves(F) {
    var mv = {};
    buildSlides(F).forEach(function (sl) {
      if (sl.kind === 'ach') return; var b = F.boards[sl.b]; var sk = slideKey(sl, b); var prev = ST.prevRank[sk]; if (!prev) return;
      var m = {}; ranked(b.rows || [], sl).forEach(function (x) { if (prev[x.id] && prev[x.id] !== x.rank) m[x.id] = prev[x.id] - x.rank; });
      mv[sk] = Object.assign({}, ST.moves[sk] || {}, m);
    });
    return mv;
  }

  var fetching = false, again = false, first = true, parked = false;
  function pull() {
    if (parked) return;
    if (fetching) { again = true; return; }
    fetching = true;
    var p = SEL === 'all' ? [null, null] : SEL.split(':');
    var fetchDisc = DISC;
    rpc('public_live_feed', { p_key: KEY, p_client: CID, p_cat: p[1] ? Number(p[1]) : null, p_mode: p[0], p_disc: fetchDisc }).then(function (F0) {
      ST.okAt = Date.now();
      if (F0.paused) { ST.mode = 'paused'; ST.view = null; var w = watchLink(F0); card('<h2>Tayangan publik sedang dijeda sementara</h2><p>Silakan coba lagi beberapa saat lagi.</p><p class="acts">' + (w ? '<a class="pri" href="' + esc(w) + '" target="_blank" rel="noopener">' + watchLabel(w) + '</a>' : '') + '<a href="hasil.html">Hasil resmi</a></p>'); return; }
      if (F0.full) { ST.view = null; full(F0); return; }
      clearInterval(retryT);
      if (ST.mode === 'full') first = true;
      subscribe(); ST.feed = F0;
      var F = applySlot(F0);
      drawSwitch(F); setWatch(F);
      var prev = ST.lastSeen; var seen = {};
      (F.boards || []).forEach(function (b) { if (b) (b.rows || []).forEach(function (r) { Object.keys(r.apps || {}).forEach(function (code) { seen[b.key + ':' + r.id + ':' + code] = Number(r.apps[code].at || 0); }); }); });
      var nw = first || ST.mode !== 'board' ? [] : findNew(prev, F);
      ST.lastSeen = seen;
      if (!(F.boards || []).filter(Boolean).length) { ST.view = F; ST.mode = 'idle'; ST.sig = ''; idle(F); return; }
      if (nw.length) { var last = nw[nw.length - 1]; ST.lastScore = { id: last.id, code: last.code, board: last.board, t: Date.now() }; }
      ST.moves = computeMoves(F);
      var sig = JSON.stringify([effLayout(F.display || {}), F.display, (F.boards || []).map(function (b) { return b && b.key; })]);
      var cfgChanged = ST.mode !== 'board' || sig !== ST.sig; ST.sig = sig;
      ST.view = F;
      var ns = buildSlides(F);
      if (cfgChanged || JSON.stringify(ns) !== JSON.stringify(ST.slides)) {
        var cur = ST.slides[ST.si]; ST.slides = ns;
        var k = cur ? ns.findIndex(function (s) { return s.b === cur.b && s.kind === cur.kind && s.code === cur.code; }) : -1;
        ST.si = k >= 0 && !cfgChanged ? k : (first && SLOT === 2 && ns.length > 1 ? Math.floor(ns.length / 2) : 0); if (cfgChanged) ST.pi = 0;
      }
      if (cfgChanged) camKey = '';
      var wasMode = ST.mode; ST.mode = 'board';
      return photoUrls(F.boards.flatMap(function (b) { return b ? (b.rows || []) : []; }), nw.map(function (x) { return x.id; })).then(function () {
        if (MOBILE) {
          renderM(); if (nw.length) toastM(nw[nw.length - 1]);
        } else {
          if (nw.length) {
            // arahkan papan ke slide/halaman atlet terakhir, lalu sorot
            var ev = nw[nw.length - 1];
            var si = ST.slides.findIndex(function (s) { return s.b === ev.bi && s.kind === 'app' && s.code === ev.code; });
            var cs = ST.slides[ST.si]; if (cs && cs.b === ev.bi && (cs.kind === 'aa' || cs.kind === 'ach')) si = ST.si;
            if (si < 0) si = ST.slides.findIndex(function (s) { return s.b === ev.bi; });
            if (si >= 0) ST.si = si;
            var sl = ST.slides[ST.si]; var L = ranked(F.boards[sl.b].rows || [], sl);
            var idx = L.findIndex(function (x) { return x.id === ev.id; }); var P = pagesOf(L.length, effLayout(F.display || {}));
            var pi = P.findIndex(function (r) { return idx >= r[0] && idx < r[1]; }); if (pi >= 0) ST.pi = pi;
            ST.reveal = ST.reveal.concat(nw);
            if (ST.revealing) return;
            if (!revealNext()) { renderTV(true); schedulePage(); }
          } else if (!ST.revealing) {
            renderTV(first || cfgChanged || wasMode !== 'board' ? 'cascade' : true);
            if (first || cfgChanged || wasMode !== 'board') schedulePage();
          }
        }
        first = false;
      });
    }).catch(function (e) {
      if (first) card('<h2>Gagal memuat</h2><p>' + esc(e.message) + '</p><p class="sm">Dicoba lagi otomatis.</p>');
    }).then(function () {
      fetching = false;
      var dot = document.getElementById('dot'); if (dot) dot.classList.toggle('stale', Date.now() - ST.okAt > 45000);
      if (again) { again = false; pull(); }
    });
  }

  // =====================================================================
  //  DEMO (?demo=1): data contoh untuk presentasi, tanpa server
  // =====================================================================
  var Demo = (function () {
    var names = ['Alesha Putri Ramadhani', 'Kirana Ayu Lestari', 'Nadia Salsabila', 'Aurelia Putri Wijaya', 'Syifa Nurul Aini', 'Zahra Khairunnisa', 'Bunga Citra Lestari', 'Raisa Fitriani', 'Tiara Anjani', 'Dinda Maharani', 'Keisha Amalia', 'Naura Azzahra'];
    var clubs = ['Bogor Gymnastics', 'Flexa Gym', 'Bandung Juara GC', 'Cirebon Gymnastic Club', 'Bekasi Star Gym', 'Depok Flip Academy'];
    var apps = [{ code: 'VT', name: 'Vault' }, { code: 'UB', name: 'Uneven Bars' }, { code: 'BB', name: 'Balance Beam' }, { code: 'FX', name: 'Floor Exercise' }];
    var seed = 7; var rnd = function () { seed = (seed * 16807) % 2147483647; return (seed - 1) / 2147483646; };
    var rows, queue, t = 1000;
    var auto = q.get('auto') !== '0', revealOn = q.get('reveal') !== '0';
    var lay = Number(q.get('lay')) || window.JO_LIVE_DEMO_LAY || 2;
    var setScore = function (r, code, d, e, pen) {
      r.apps[code] = { d: d, e: e, a: null, pen: pen, total: +(d + e - pen).toFixed(3), at: ++t };
      r.n = Object.keys(r.apps).length; r.total = +Object.keys(r.apps).reduce(function (s, k) { return s + r.apps[k].total; }, 0).toFixed(3);
    };
    var score = function (r, code) { setScore(r, code, +(2 + rnd() * 1.8).toFixed(3), +(7.2 + rnd() * 1.9).toFixed(3), rnd() < 0.15 ? 0.1 : 0); };
    // mulai (dan mulai ulang otomatis saat semua alat selesai, supaya pameran berjalan terus)
    var init = function () {
      rows = names.map(function (n, i) { return { id: i + 1, name: n, club: clubs[i % clubs.length], photo: null, apps: {}, total: null, n: 0, start_order: i + 1 }; });
      queue = []; rows.forEach(function (r) { apps.forEach(function (a) { queue.push([r, a.code]); }); });
      queue.sort(function () { return rnd() - 0.5; });
      for (var i = 0; i < 26; i++) { var x = queue.shift(); score(x[0], x[1]); }
    };
    init();
    // 'normal' = nilai berikutnya; 'leader' = nilai yang naik ke puncak (peringkat 1) di satu alat (layar penuh)
    var push = function (kind) {
      if (!queue.length) init();
      var i = 0;
      if (kind === 'leader') {
        i = queue.findIndex(function (x) { return rows.filter(function (r) { return r.apps[x[1]]; }).length >= 3; });
        if (i < 0) i = 0;
      }
      var x = queue.splice(i, 1)[0];
      if (kind === 'leader') {
        var mx = Math.max.apply(null, rows.map(function (r) { return r.apps[x[1]] ? r.apps[x[1]].total : 0; }));
        var d = +(3.4 + rnd() * 0.5).toFixed(3); var e = +Math.min(9.6, mx + 0.15 + rnd() * 0.35 - d).toFixed(3);
        if (d + e <= mx) d = +(mx - e + 0.2).toFixed(3);
        setScore(x[0], x[1], d, e, 0);
      } else score(x[0], x[1]);
      onTick({});
    };
    setInterval(function () { if (auto) push('normal'); }, Number(q.get('every')) * 1000 || 14000);
    return {
      push: push,
      get auto() { return auto; }, setAuto: function (v) { auto = v; },
      get reveal() { return revealOn; }, setReveal: function (v) { revealOn = v; onTick({}); },
      feed: function () {
        var R = JSON.parse(JSON.stringify(rows.filter(function (r) { return r.n; })));
        return { venue: true, display: { view: 'rotate', layout: lay, cam1: q.get('cam') || '', cam2: q.get('cam') || '', first_n: 6, next_n: 10, page_secs: Number(q.get('secs')) || 9, reveal: revealOn, reveal_secs: 6 },
          streams: [{ key: 'real:1', mode: 'real', id: 1, name: 'Level 4 · Pre Junior', discipline: 'WAG' }],
          boards: [{ key: 'real:1', mode: 'real', category: { id: 1, name: 'Level 4 · Pre Junior', discipline: 'WAG', competitors: 12, exhibition: false, achievement: false, n_apps: 4 }, apparatus: apps, rows: R }],
          sessions_now: [{ name: 'Sesi 2', discipline: 'WAG' }], ticker: 'CONTOH TAMPILAN (DEMO) · Nama dan nilai fiktif · Jabar Open 2026 · Gymnasium Arcamanik, Bandung · 12–20 Desember 2026', ticker_dummy: '' };
      },
      photo: function () { return null; }
    };
  })();
  // ---------------- mulai ----------------
  var built = null;
  function build() {
    MOBILE = !TV && mq.matches; built = MOBILE;
    if (MOBILE) shellM(); else shellTV();
    ST.sig = ''; camKey = ''; first = true; ST.lastSeen = {}; ST.reveal = []; ST.revealing = false;
    pull();
  }
  var onMq = function () { if ((!TV && mq.matches) !== built) build(); };
  if (mq.addEventListener) mq.addEventListener('change', onMq); else if (mq.addListener) mq.addListener(onMq);
  build();
  var t = null;
  onTick = function () {
    if (ST.mode === 'full' || parked) return;
    clearTimeout(t); t = setTimeout(pull, VENUE || DEMO ? 0 : 300 + Math.random() * 2200);
  };
  setInterval(function () { if (ST.mode !== 'full') pull(); }, VENUE ? 10000 : 30000);
  // 14 Des 2026: penonton publik cek "ada yang baru?" tiap 3 detik (±50 byte, tanpa Realtime).
  // Feed penuh (±55 KB) hanya diunduh bila versi berubah, kursi lepas, atau tayangan dijeda. Polling 30 dtk di atas = cadangan.
  var lastV = null, verBusy = false;
  if (!VENUE && !DEMO) setInterval(function () {
    if (verBusy || parked || document.hidden || ST.mode === 'full') return;
    verBusy = true;
    sb.rpc('public_live_ver', { p_client: CID }).then(function (r) {
      var d = r && r.data; if (r.error || !d) return;
      if (d.paused) { if (ST.mode !== 'paused') pull(); return; }
      if (ST.mode === 'paused') { pull(); return; }
      ST.okAt = Date.now();
      if (!d.seat || d.v !== lastV) pull();
      lastV = d.v;
    }).catch(function () {}).then(function () { verBusy = false; });
  }, 3000);
  setInterval(function () { var dot = document.getElementById('dot'); if (dot) dot.classList.toggle('stale', !DEMO && Date.now() - ST.okAt > 45000); }, 5000);
  // tab tersembunyi > 2 menit: lepas kursi supaya penonton lain bisa masuk
  var hideT = null;
  document.addEventListener('visibilitychange', function () {
    if (document.hidden) { if (!VENUE && !DEMO) hideT = setTimeout(function () { parked = true; unsubscribe(); leave(); }, 120000); }
    else { clearTimeout(hideT); if (parked) { parked = false; first = true; } pull(); }
  });
  window.addEventListener('pagehide', leave);
})();
