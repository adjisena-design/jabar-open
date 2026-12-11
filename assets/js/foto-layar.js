/* =====================================================================
   Jabar Open 2026 — Layar foto (foto.html), 11 Des 2026
   Dibuka di peramban TV sudut foto (atau jendela kedua laptop di HDMI). Isinya dipilih dari Konsol panitia → Mode foto:
   - TV sendiri: layar menampilkan kode 6 angka; operator mengetik kode itu di konsol (HP/laptop). Pesan lewat kanal
     Realtime publik "jo-foto:<kode>". Konsol hanya mengirim PERMINTAAN; layar menyusun isinya sendiri dari hasil resmi
     (foto-data.js + public_results), dan hanya menerima tautan pas foto dari Storage Supabase sendiri. Tanpa login di TV.
   - Laptop di HDMI: BroadcastChannel "jo-foto" (peramban & situs yang sama).
   Tiga tampilan: kosong (logo & pita medali), satu atlet (nama, medali, nilai, pas foto), podium (1–3).
   Teks penting di bagian atas layar: atlet berdiri di depan TV menutupi bagian bawah.
   ?demo=solo | podium | blank : contoh tampilan untuk uji.
   ===================================================================== */
(function () {
  'use strict';
  var stage = document.getElementById('stage');
  var IMG = 'assets/img/';
  var MEDAL = { emas: 'Medali Emas', perak: 'Medali Perak', perunggu: 'Medali Perunggu' };
  var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); };
  var initials = function (n) { return String(n || '').split(/\s+/).filter(Boolean).map(function (w) { return w[0]; }).slice(0, 2).join('').toUpperCase(); };

  var fit = function () { var w = document.getElementById('wrap'); stage.style.transform = 'scale(' + Math.min(w.clientWidth / 1920, w.clientHeight / 1080) + ')'; };
  window.addEventListener('resize', fit); fit();
  document.addEventListener('dblclick', function () { var el = document.documentElement; if (document.fullscreenElement) document.exitFullscreen(); else (el.requestFullscreen || el.webkitRequestFullscreen || function () {}).call(el); });

  var head = function () {
    return '<div class="dots"></div><img class="st" src="' + IMG + 'deco/star-red.webp" alt="">' +
      '<header class="hd"><div class="logos"><img src="' + IMG + 'brand/jabar-open.webp" alt="Jabar Open 2026"><i></i><img class="gi" src="' + IMG + 'brand/gi-jabar.webp" alt="GI Jawa Barat"></div>' +
      '<p class="ev">Gymnasium Arcamanik, Bandung · 12–20 Desember 2026</p></header>' +
      '<img class="strip" src="' + IMG + 'hero/strip.webp" alt="">';
  };
  var ph = function (it, cls) {
    return '<div class="' + cls + '"' + (it.photo ? ' style="background-image:url(\'' + esc(it.photo) + '\')"' : '') + '>' + (it.photo ? '' : '<span>' + esc(initials(it.name)) + '</span>') + '</div>';
  };
  var disc = function (it) {
    var m = it.medal || ''; var place = it.place || (m === 'emas' ? 1 : m === 'perak' ? 2 : m === 'perunggu' ? 3 : '');
    return '<div class="md ' + esc(m || 'none') + '"><b>' + (it.ach ? '★' : esc(place)) + '</b></div>';
  };

  var badge = function () {};
  function render(p) {
    p = p || { kind: 'blank' };
    render.body(p); badge();
  }
  render.body = function (p) {
    var c = p.cat || {};
    if (p.kind === 'solo') {
      var it = p.items[0];
      stage.className = 'stage solo';
      stage.innerHTML = head() + '<main class="s">' + ph(it, 'pf') +
        '<div class="tx"><p class="eye">' + esc(c.disc_name) + ' · ' + esc(c.name) + '</p>' +
        '<p class="hi">Selamat,</p><h1>' + esc(it.name) + '</h1><p class="club">' + esc(it.club || '') + '</p>' +
        '<div class="aw">' + disc(it) + '<div><b>' + (it.medal ? MEDAL[it.medal] : 'Peringkat ' + esc(it.place)) + '</b><span>' + esc(it.label) + (it.score && it.score !== '–' ? ' · ' + (it.ach ? 'Score ' : '') + esc(it.score) : '') + '</span></div></div></div></main>';
    } else if (p.kind === 'podium') {
      var order = [1, 0, 2].map(function (i) { return p.items[i]; }).filter(Boolean);
      stage.className = 'stage podium';
      stage.innerHTML = head() + '<main class="p"><p class="eye">' + esc(c.disc_name) + ' · ' + esc(p.label || '') + '</p><h1>' + esc(c.name) + '</h1>' +
        '<div class="cols">' + order.map(function (it) {
          return '<div class="col p' + esc(it.place) + '">' + ph(it, 'pf') + '<div class="aw">' + disc(it) + '<div><b>' + esc(it.name) + '</b><span>' + esc(it.club || '') + ' · ' + esc(it.score) + '</span></div></div></div>';
        }).join('') + '</div></main>';
    } else {
      stage.className = 'stage blank';
      stage.innerHTML = head() + '<main class="b"><h1><span>Satu arena.</span><span><em>Empat disiplin.</em></span><span>Ratusan mimpi.</span></h1><p>Foto bersama para juara Jabar Open 2026</p></main>' +
        '<img class="ath" src="' + IMG + 'hero/athletes.webp" alt="">';
    }
  };

  var q = new URLSearchParams(location.search);
  var demo = q.get('demo');
  if (demo) {
    var cat = { disc_name: 'Artistik Putri', name: 'Level 4 · Pre Junior' };
    if (demo === 'solo') render({ kind: 'solo', cat: cat, items: [{ name: 'Kirana Ayu Lestari', club: 'Flexa Gym', medal: 'emas', place: 1, label: 'Serba Bisa', score: '47.449' }] });
    else if (demo === 'podium') render({ kind: 'podium', cat: cat, label: 'Serba Bisa', items: [
      { name: 'Kirana Ayu Lestari', club: 'Flexa Gym', medal: 'emas', place: 1, score: '47.449' },
      { name: 'Syifa Nurul Aini', club: 'Bekasi Star Gym', medal: 'perak', place: 2, score: '46.804' },
      { name: 'Tiara Anjani', club: 'Bandung Juara GC', medal: 'perunggu', place: 3, score: '45.045' }] });
    else render();
  } else render();

  if ('BroadcastChannel' in window) {
    var ch = new BroadcastChannel('jo-foto');
    ch.onmessage = function (e) { if (e.data && e.data.type === 'show') render(e.data.payload); };
    ch.postMessage({ type: 'hello' });
  }

  // ---------------- TV sendiri: kode 6 angka + Realtime ----------------
  var C = window.JO_CONFIG;
  if (demo || !C || !window.supabase || !window.JO_FOTO) { if (!demo && !('BroadcastChannel' in window)) stage.insertAdjacentHTML('beforeend', '<p class="warn">Layar foto tidak bisa tersambung. Muat ulang halaman.</p>'); return; }
  var code = '';
  try { code = localStorage.getItem('jo_foto_code') || ''; } catch (e) { /* abaikan */ }
  if (!/^\d{6}$/.test(code)) {
    var rnd = new Uint32Array(1); (window.crypto || window.msCrypto).getRandomValues(rnd);
    code = String(100000 + rnd[0] % 900000);
    try { localStorage.setItem('jo_foto_code', code); } catch (e) { /* abaikan */ }
  }
  var pretty = code.slice(0, 3) + ' ' + code.slice(3);
  var online = false;
  badge = function () {
    var old = document.getElementById('cd'); if (old) old.parentNode.removeChild(old);
    var big = stage.className.indexOf('blank') >= 0;
    stage.insertAdjacentHTML('beforeend', big
      ? '<div class="cd big" id="cd"><span>Kode layar</span><b>' + pretty + '</b><small>' + (online ? 'Panitia: Konsol → Mode foto → ketik kode ini' : 'Menyambung…') + '</small></div>'
      : '<div class="cd" id="cd"><i class="' + (online ? 'on' : '') + '"></i>Kode ' + pretty + '</div>');
  };
  badge();

  var PH = C.supabaseUrl + '/storage/v1/object/sign/dokumen/';
  var okPhoto = function (u) { return typeof u === 'string' && u.indexOf(PH) === 0 && !/["'()\\<>\s]/.test(u); };
  var cats = null, cfg = {}, loadedAt = 0;
  var rpc = function (fn, args) {
    return fetch(C.supabaseUrl + '/rest/v1/rpc/' + fn, { method: 'POST', headers: { apikey: C.supabaseKey, Authorization: 'Bearer ' + C.supabaseKey, 'Content-Type': 'application/json' }, body: JSON.stringify(args || {}) })
      .then(function (r) { if (!r.ok) throw new Error(fn + ' ' + r.status); return r.json(); });
  };
  var load = function () {
    return Promise.all([rpc('public_results', { p_discipline: null }), rpc('public_config').catch(function () { return {}; })])
      .then(function (x) { cats = x[0] || []; cfg = x[1] || {}; loadedAt = Date.now(); });
  };
  var sb = window.supabase.createClient(C.supabaseUrl, C.supabaseKey, { auth: { persistSession: false, autoRefreshToken: false } });
  var rt = sb.channel('jo-foto:' + code, { config: { broadcast: { self: false } } });
  var say = function (ev, p) { rt.send({ type: 'broadcast', event: ev, payload: p || {} }); };
  var handle = function (req) {
    if (!req || typeof req !== 'object') return;
    if (req.kind === 'blank') { render({ kind: 'blank' }); say('ack', { ok: true }); return; }
    var attempt = function () { return F.build(cats, cfg, req, okPhoto); };
    var F = window.JO_FOTO;
    var first = cats ? attempt() : null;
    // hasil belum dimuat, atau permintaan untuk hasil yang baru dipublikasikan: muat ulang (maks. sekali per 15 detik)
    var p = first ? Promise.resolve(first) : (Date.now() - loadedAt > 15000 || !cats ? load().then(attempt) : Promise.resolve(null));
    p.then(function (out) { if (out) { render(out); say('ack', { ok: true }); } else say('ack', { ok: false }); })
      .catch(function () { say('ack', { ok: false }); });
  };
  rt.on('broadcast', { event: 'show' }, function (m) { handle(m && m.payload && m.payload.req); })
    .on('broadcast', { event: 'ping' }, function () { say('hello'); })
    .subscribe(function (st) {
      online = st === 'SUBSCRIBED'; badge();
      if (online) say('hello');
    });
  load().catch(function () { /* dicoba lagi saat permintaan pertama */ });
})();
