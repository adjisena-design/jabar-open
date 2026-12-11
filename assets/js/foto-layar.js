/* =====================================================================
   Jabar Open 2026 — Layar foto (foto.html), 11 Des 2026
   Jendela kedua yang ditaruh di TV sudut foto. Isinya dikirim dari Konsol panitia → Mode foto
   lewat BroadcastChannel "jo-foto" (peramban & situs yang sama, tanpa server).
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

  function render(p) {
    p = p || { kind: 'blank' };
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
  }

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
  } else {
    stage.insertAdjacentHTML('beforeend', '<p class="warn">Peramban ini tidak mendukung layar foto. Pakai Chrome atau Edge terbaru.</p>');
  }
})();
