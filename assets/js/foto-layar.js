/* =====================================================================
   Jabar Open 2026 — Mode foto (foto.html), 11 Des 2026 (versi sederhana)
   Satu halaman di layar sudut foto (laptop di HDMI, atau TV dengan keyboard). Ketik nama atlet →
   pilih → (bila punya beberapa prestasi) pilih yang ditampilkan → tampil layar penuh. Tanpa login.
   Data:
   - Hasil RESMI: public_results (kategori yang sudah dipublikasikan TD). Medali, peringkat, nilai.
   - Nilai SEMENTARA + pas foto: public_foto_feed (kategori yang sudah ada nilai terverifikasi tetapi belum
     dipublikasikan). Tampil dengan label "Nilai sementara · belum resmi", peringkat & nilai saja, tanpa medali.
   - Pas foto (keputusan PM 11 Des): atlet di bawah 10 tahun hanya pada hari tampilnya sampai 23.59 WIB;
     10 tahun ke atas sejak tampil sampai akhir 20 Des 2026. Di luar itu inisial nama. Aturan dijaga
     database (kebijakan "jo: mode foto baca pas foto"); halaman ini hanya meminta.
   - Hanya untuk laptop/komputer dan TV: HP dan tablet ditolak (pemeriksaan peramban; bukan pengaman
     utama, pengaman utamanya aturan waktu di database). Tutup setelah 20 Des 2026.
   Teks penting di bagian atas layar: atlet berdiri di depan TV menutupi bagian bawah.
   Kontrol (kotak cari) tersembunyi 3 detik setelah tampil; gerakkan tetikus / tekan tombol untuk
   memunculkan lagi. Esc = kembali ke layar kosong. ?demo=solo | podium | blank | sementara.
   ===================================================================== */
(function () {
  'use strict';
  var stage = document.getElementById('stage');
  var IMG = 'assets/img/';
  var MEDAL = { emas: 'Medali Emas', perak: 'Medali Perak', perunggu: 'Medali Perunggu' };
  var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); };
  var initials = function (n) { return String(n || '').split(/\s+/).filter(Boolean).map(function (w) { return w[0]; }).slice(0, 2).join('').toUpperCase(); };
  var f3 = function (v) { return v == null ? '–' : Number(v).toFixed(3); };
  var norm = function (s) { return String(s || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, ''); };

  var fit = function () { var w = document.getElementById('wrap'); stage.style.transform = 'scale(' + Math.min(w.clientWidth / 1920, w.clientHeight / 1080) + ')'; };
  window.addEventListener('resize', fit); fit();
  var fullscreen = function () { var el = document.documentElement; if (document.fullscreenElement) document.exitFullscreen(); else (el.requestFullscreen || el.webkitRequestFullscreen || function () {}).call(el); };

  // ---------------- tampilan ----------------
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
  var TMP = '<p class="interim">Nilai sementara · belum resmi · hasil resmi di gimnastikjabaropen2026.com</p>';

  function render(p) {
    p = p || { kind: 'blank' };
    var c = p.cat || {};
    if (p.kind === 'solo') {
      var it = p.items[0];
      var big = it.medal ? MEDAL[it.medal] : it.place ? 'Peringkat ' + esc(it.place) : esc(it.label);
      var small = it.medal || it.place ? esc(it.label) + (it.score && it.score !== '–' ? ' · ' + (it.ach ? 'Score ' : '') + esc(it.score) : '') : (it.score && it.score !== '–' ? 'Score ' + esc(it.score) : '');
      stage.className = 'stage solo';
      stage.innerHTML = head() + '<main class="s">' + ph(it, 'pf') +
        '<div class="tx"><p class="eye">' + esc(c.disc_name) + ' · ' + esc(c.name) + '</p>' + (p.interim ? TMP : '') +
        '<p class="hi">Selamat,</p><h1>' + esc(it.name) + '</h1><p class="club">' + esc(it.club || '') + '</p>' +
        '<div class="aw">' + (it.medal || it.place || it.ach ? disc(it) : '') + '<div><b>' + big + '</b><span>' + small + '</span></div></div></div></main>';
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
    UI.showing = p.kind !== 'blank';
    UI.poke();
  }

  // ---------------- kontrol (di luar panggung, ukuran layar asli) ----------------
  var UI = { showing: false, poke: function () {} };
  var q = new URLSearchParams(location.search);
  var demo = q.get('demo');
  if (demo) {
    var cat = { disc_name: 'Artistik Putri', name: 'Level 4 · Pre Junior' };
    var D = {
      solo: { kind: 'solo', cat: cat, items: [{ name: 'Kirana Ayu Lestari', club: 'Flexa Gym', medal: 'emas', place: 1, label: 'Serba Bisa', score: '47.449' }] },
      sementara: { kind: 'solo', interim: true, cat: cat, items: [{ name: 'Kirana Ayu Lestari', club: 'Flexa Gym', place: 2, label: 'Serba Bisa', score: '47.449' }] },
      podium: { kind: 'podium', cat: cat, label: 'Serba Bisa', items: [
        { name: 'Kirana Ayu Lestari', club: 'Flexa Gym', medal: 'emas', place: 1, score: '47.449' },
        { name: 'Syifa Nurul Aini', club: 'Bekasi Star Gym', medal: 'perak', place: 2, score: '46.804' },
        { name: 'Tiara Anjani', club: 'Bandung Juara GC', medal: 'perunggu', place: 3, score: '45.045' }] }
    };
    render(D[demo] || null);
    return;
  }

  // HP & tablet ditolak (TV & laptop/komputer saja)
  var touchSmall = function () {
    var ua = navigator.userAgent || '';
    if (/SmartTV|SMART-TV|Tizen|Web0S|webOS|NetCast|BRAVIA|AFT[A-Z]|GoogleTV|Android TV|HbbTV|CrKey|Roku|VIDAA/i.test(ua)) return false;
    if (navigator.userAgentData && navigator.userAgentData.mobile) return true;
    if (/iPhone|iPod|iPad|Android|Mobi|Silk|Kindle|PlayBook|BlackBerry|Opera Mini|IEMobile/i.test(ua)) return true;
    if (/Macintosh/.test(ua) && navigator.maxTouchPoints > 1) return true;   // iPad yang mengaku Mac
    return false;
  };
  if (touchSmall()) {
    render();
    document.body.insertAdjacentHTML('beforeend', '<div class="gate"><div><b>Mode foto hanya untuk layar di venue</b><p>Buka halaman ini di laptop/komputer yang tersambung ke TV, atau di peramban TV. Tidak bisa dibuka di HP atau tablet.</p><a href="hasil.html">Lihat hasil resmi</a></div></div>');
    return;
  }

  var C = window.JO_CONFIG, F = window.JO_FOTO;
  if (!C || !window.supabase || !F) { render(); stage.insertAdjacentHTML('beforeend', '<p class="warn">Mode foto tidak bisa dimuat. Muat ulang halaman.</p>'); return; }
  var sb = window.supabase.createClient(C.supabaseUrl, C.supabaseKey, { auth: { persistSession: false, autoRefreshToken: false } });
  var rpc = function (fn, args) { return sb.rpc(fn, args || {}).then(function (r) { if (r.error) throw new Error(r.error.message); return r.data; }); };

  document.body.insertAdjacentHTML('beforeend',
    '<div class="ui" id="ui"><div class="bar"><input id="q" type="search" autocomplete="off" spellcheck="false" placeholder="Ketik nama atlet atau klub…">' +
    '<button id="fs" type="button">Layar penuh</button></div><div class="list" id="list"></div><div class="pick" id="pick"></div>' +
    '<p class="state" id="state">Memuat data…</p></div>');
  var ui = document.getElementById('ui'), qi = document.getElementById('q'), list = document.getElementById('list'), pick = document.getElementById('pick'), state = document.getElementById('state');
  document.getElementById('fs').onclick = function () { fullscreen(); qi.focus(); };
  // Dimuat di dalam live score (live.html → Menu → Mode foto): layar penuh diatur halaman live; gerakan/klik dikabarkan ke sana
  if (q.get('embed') === '1' && window.parent !== window) {
    document.getElementById('fs').style.display = 'none';
    var tell = function (t) { try { window.parent.postMessage({ jo: 'foto', t: t }, location.origin); } catch (e) { /* abaikan */ } };
    document.addEventListener('mousemove', function () { tell('poke'); });
    document.addEventListener('keydown', function () { tell('poke'); });
    document.addEventListener('click', function () { tell('click'); });
    window.addEventListener('message', function (e) { if (e.origin === location.origin && e.data && e.data.jo === 'live' && e.data.t === 'focus') qi.focus(); });
  }
  var hideT = null;
  UI.poke = function () {
    ui.classList.remove('hide'); document.body.classList.remove('nocur');
    clearTimeout(hideT);
    if (UI.showing) hideT = setTimeout(function () { if (document.activeElement === qi && qi.value) return; ui.classList.add('hide'); document.body.classList.add('nocur'); qi.blur(); }, 3000);
  };
  document.addEventListener('mousemove', function () { UI.poke(); });
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') { if (pick.innerHTML) { pick.innerHTML = ''; return; } if (qi.value) { qi.value = ''; drawList(); return; } render(); return; }
    UI.poke();
    if (document.activeElement !== qi && e.key.length === 1 && !e.ctrlKey && !e.metaKey && !e.altKey) { qi.focus(); }
  });

  // ---------------- data ----------------
  var official = [], cfg = {}, live = [], photos = {}, loadedAt = 0, items = [];
  var load = function () {
    return Promise.all([
      rpc('public_results', { p_discipline: null }).catch(function () { return null; }),
      rpc('public_config').catch(function () { return {}; }),
      rpc('public_foto_feed').catch(function () { return null; })
    ]).then(function (x) {
      if (x[2] && x[2].closed) { closed(); return; }
      if (x[0]) official = x[0];
      cfg = x[1] || cfg;
      if (x[2]) { live = (x[2].boards || []).filter(function (b) { return b && b.category; }); photoPath = x[2].photos || {}; }
      loadedAt = Date.now();
      index();
      state.textContent = items.length ? '' : 'Belum ada nilai. Atlet muncul di sini setelah nilainya masuk.';
    });
  };
  // pas foto: path per entri dari public_foto_feed (hanya yang boleh tampil), ditandatangani seperti live score
  var photoPath = {};
  var isClosed = false;
  var closed = function () {
    isClosed = true; render(); ui.style.display = 'none';
    stage.insertAdjacentHTML('beforeend', '<div class="gate"><div><b>Mode foto sudah ditutup</b><p>Terima kasih telah berpartisipasi di Jabar Open 2026. Hasil resmi ada di gimnastikjabaropen2026.com/hasil.html.</p></div></div>');
  };
  var signPhotos = function (paths) {
    var now = Date.now();
    var need = paths.filter(function (p, i) { return p && paths.indexOf(p) === i && (!photos[p] || photos[p].exp < now); });
    if (!need.length) return Promise.resolve();
    return sb.storage.from('dokumen').createSignedUrls(need, 20 * 60).then(function (r) {
      (r.data || []).forEach(function (x) { photos[x.path] = { url: x.signedUrl || null, exp: now + 15 * 60000 }; });
    }).catch(function () { need.forEach(function (p) { photos[p] = { url: null, exp: now + 2 * 60000 }; }); });
  };
  var photoFor = function (entryId) { var p = photoPath[entryId]; return p && photos[p] && photos[p].url || null; };

  // peringkat sementara (sama dengan papan live score)
  var rankRows = function (rows, code) {
    var L = rows.map(function (r) { var s = code ? r.apps && r.apps[code] && r.apps[code].total : r.total; return { r: r, t: s == null ? null : Number(s) }; })
      .filter(function (x) { return x.t != null; }).sort(function (a, b) { return b.t - a.t; });
    var out = {}; L.forEach(function (x, i) { out[x.r.id] = { rank: i && x.t === L[i - 1].t ? out[L[i - 1].r.id].rank : i + 1, total: x.t }; });
    return out;
  };

  function index() {
    var appName = F.appNamer(cfg);
    var pub = {};
    items = [];
    official.forEach(function (c) {
      pub[c.category_id] = true;
      (c.results || []).forEach(function (r) {
        var fs = F.feats(c, r, appName);
        var opts = fs.map(function (f) { return { text: f.text, req: { kind: 'solo', c: c.category_id, e: r.entry_id, f: f.id } }; });
        if (F.podiumRows(c).length) opts.push({ text: 'Foto podium kategori ini', req: { kind: 'podium', c: c.category_id } });
        if (fs.length) items.push({ name: F.nameOf(r), club: r.club, cat: (F.DN[c.discipline] || '') + ' · ' + c.name_id, official: true, opts: opts, entry: r.entry_id });
      });
    });
    live.forEach(function (b) {
      var c = b.category; if (pub[c.id]) return;
      var apps = b.apparatus || [], rows = b.rows || [];
      var aa = rankRows(rows, null);
      var per = {}; apps.forEach(function (a) { per[a.code] = rankRows(rows, a.code); });
      var catOut = { name: c.name, disc_name: F.DN[c.discipline] || '' };
      rows.forEach(function (r) {
        var opts = [];
        var mk = function (label, rk, total, ach) {
          return { text: label + (rk && !ach ? ' · peringkat ' + rk : '') + ' · ' + f3(total), show: { kind: 'solo', interim: true, cat: catOut, entry: r.id,
            items: [{ name: r.name, club: r.club, place: ach ? null : rk, label: label, score: f3(total) }] } };
        };
        if (c.achievement) { if (r.total != null) opts.push(mk('Festival', null, r.total, true)); }
        else {
          if (apps.length > 1 && aa[r.id]) opts.push(mk('Serba Bisa', aa[r.id].rank, aa[r.id].total));
          apps.forEach(function (a) { var x = per[a.code][r.id]; if (x) opts.push(mk(a.name || appName(c.discipline, a.code), x.rank, x.total)); });
        }
        if (opts.length) items.push({ name: r.name, club: r.club, cat: catOut.disc_name + ' · ' + c.name, official: false, opts: opts, entry: r.id });
      });
    });
  }

  // ---------------- cari & pilih ----------------
  var sel = 0, shown = [];
  function drawList() {
    pick.innerHTML = '';
    var t = norm(qi.value.trim());
    if (!t) { list.innerHTML = ''; shown = []; return; }
    shown = items.filter(function (it) { return norm(it.name).indexOf(t) >= 0 || norm(it.club).indexOf(t) >= 0; })
      .sort(function (a, b) { return (norm(b.name).indexOf(t) === 0) - (norm(a.name).indexOf(t) === 0) || (b.official - a.official) || String(a.name).localeCompare(String(b.name)); })
      .slice(0, 8);
    sel = Math.min(sel, Math.max(shown.length - 1, 0));
    list.innerHTML = shown.length ? shown.map(function (it, i) {
      return '<button type="button" class="it' + (i === sel ? ' on' : '') + '" data-i="' + i + '"><span><b>' + esc(it.name) + '</b><small>' + esc(it.club || '') + ' · ' + esc(it.cat) + '</small></span>' +
        '<em class="' + (it.official ? 'ok' : 'tmp') + '">' + (it.official ? 'Resmi' : 'Sementara') + '</em></button>';
    }).join('') : '<p class="none">Tidak ditemukan. Atlet muncul setelah nilainya masuk live score atau hasilnya dipublikasikan.</p>';
    Array.prototype.forEach.call(list.querySelectorAll('[data-i]'), function (b) { b.onclick = function () { choose(shown[Number(b.getAttribute('data-i'))]); }; });
  }
  qi.addEventListener('input', function () { sel = 0; drawList(); if (Date.now() - loadedAt > 30000) load().then(drawList); });
  qi.addEventListener('keydown', function (e) {
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { e.preventDefault(); if (!shown.length) return; sel = (sel + (e.key === 'ArrowDown' ? 1 : shown.length - 1)) % shown.length; drawList(); }
    else if (e.key === 'Enter' && shown[sel]) { e.preventDefault(); choose(shown[sel]); }
  });
  function choose(it) {
    list.innerHTML = '';
    if (it.opts.length === 1) { go(it, it.opts[0]); return; }
    pick.innerHTML = '<p>' + esc(it.name) + ' · pilih yang ditampilkan</p>' + it.opts.map(function (o, i) { return '<button type="button" data-o="' + i + '"' + (i === 0 ? ' class="on"' : '') + '>' + esc(o.text) + '</button>'; }).join('');
    var bs = pick.querySelectorAll('[data-o]');
    Array.prototype.forEach.call(bs, function (b) { b.onclick = function () { go(it, it.opts[Number(b.getAttribute('data-o'))]); }; });
    if (bs[0]) bs[0].focus();
  }
  pick.addEventListener('keydown', function (e) {
    var bs = Array.prototype.slice.call(pick.querySelectorAll('[data-o]')); var i = bs.indexOf(document.activeElement);
    if (e.key === 'ArrowDown' || e.key === 'ArrowRight') { e.preventDefault(); bs[(i + 1) % bs.length].focus(); }
    if (e.key === 'ArrowUp' || e.key === 'ArrowLeft') { e.preventDefault(); bs[(i + bs.length - 1) % bs.length].focus(); }
  });
  function go(it, o) {
    pick.innerHTML = ''; qi.value = ''; qi.blur();
    var entries = o.req && o.req.kind === 'podium'
      ? F.podiumRows(official.filter(function (c) { return String(c.category_id) === String(o.req.c); })[0] || {}).map(function (r) { return r.entry_id; })
      : [it.entry];
    signPhotos(entries.map(function (e) { return photoPath[e]; })).then(function () {
      var p;
      if (o.show) { p = JSON.parse(JSON.stringify(o.show)); p.items[0].photo = photoFor(it.entry); }
      else {
        var ph = {};
        official.forEach(function (c) { if (String(c.category_id) === String(o.req.c)) (c.results || []).forEach(function (r) { var u = photoFor(r.entry_id); if (u) ph[F.firstId(r)] = u; }); });
        p = F.build(official, cfg, Object.assign({}, o.req, { ph: ph }));
      }
      render(p);
    });
  }

  render();
  qi.focus();
  load().catch(function () { state.textContent = 'Data belum bisa dimuat. Periksa internet, lalu muat ulang.'; });
  setInterval(function () { if (!UI.showing && !isClosed) load().catch(function () { /* coba lagi */ }); }, 60000);
})();
