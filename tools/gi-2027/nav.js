/* Menu seragam Gimnastik Indonesia Jawa Barat.
   Sumber: tools/gi-2027/nav.js dan daftar MENU di tools/gi-2027/build.py.
   Berkas assets/js/gi-nav.js dibuat oleh build.py, jangan disunting langsung. */
(function () {
  'use strict';
  var HTML = __HTML__;
  var root = document.documentElement;

  function siap(h, pasangBahasa) {
    if (!h || h._siap) return h; h._siap = 1;
    percepat();
    var menu = h.querySelector('.nv-menu'), burger = h.querySelector('.burger');
    var grp = h.querySelector('.nv-grp'), tb = grp.querySelector('.nv-t');
    var sempit = matchMedia('(max-width:940px)'), halus = matchMedia('(hover:hover) and (pointer:fine)');
    var tunda = 0, sorot = 0;

    // halaman yang sedang dibuka
    var p = location.pathname;
    var k = /\/berita\//.test(p) ? 'berita' : (/(hasil|atlet|verifikasi|faq)\.html$/.exec(p) || [])[1] || (/(\/|index\.html)$/.test(p) ? 'beranda' : '');
    var kini = null;
    function tandai(x) {
      if (x === kini) return; kini = x;
      [].forEach.call(h.querySelectorAll('[aria-current]'), function (a) { a.removeAttribute('aria-current'); });
      var a = x && h.querySelector('[data-k="' + x + '"]');
      if (a) a.setAttribute('aria-current', x === k ? 'page' : 'true');
      grp.classList.toggle('aktif', !!(a && a.closest('.nv-drop')));
    }
    tandai(k);

    function laci(x) { clearTimeout(tunda); grp.classList.toggle('buka', x); tb.setAttribute('aria-expanded', String(x || sempit.matches)); }
    function panel(x) { menu.classList.toggle('open', x); burger.setAttribute('aria-expanded', String(x)); }

    // tahap tangkap: tombol menu hanya ditangani di sini, supaya skrip halaman lain tidak ikut membaliknya
    h.addEventListener('click', function (e) {
      if (e.target.closest('.burger')) { e.stopPropagation(); panel(!menu.classList.contains('open')); return; }
      if (e.target.closest('.nv-t')) { if (!sempit.matches) laci(Date.now() - sorot < 600 ? true : !grp.classList.contains('buka')); return; }
      if (e.target.closest('a')) { laci(false); panel(false); }
    }, true);
    document.addEventListener('click', function (e) {
      if (!grp.contains(e.target)) laci(false);
      if (!h.contains(e.target)) panel(false);
    });
    grp.addEventListener('mouseenter', function () { if (halus.matches && !sempit.matches) { sorot = Date.now(); laci(true); } });
    grp.addEventListener('mouseleave', function () { if (halus.matches && !sempit.matches) { clearTimeout(tunda); tunda = setTimeout(function () { laci(false); }, 220); } });
    grp.addEventListener('focusout', function (e) { if (!sempit.matches && !grp.contains(e.relatedTarget)) laci(false); });
    document.addEventListener('keydown', function (e) {
      if (e.key !== 'Escape') return;
      if (grp.classList.contains('buka')) { laci(false); tb.focus(); }
      else if (menu.classList.contains('open')) { panel(false); burger.focus(); }
    });
    var ubah = function () { laci(false); panel(false); };
    if (sempit.addEventListener) sempit.addEventListener('change', ubah); else sempit.addListener(ubah);
    laci(false);

    // beranda: pil menu mengikuti bagian yang sedang terlihat; tautan bagian berhenti tepat di bawah menu
    var PETA = { top: 'beranda', disiplin: 'disiplin', 'jabar-open': 'kilas', 'pengumuman-sertifikat': 'kilas', 'terima-kasih': 'kilas', momen: 'momen', arsip: 'arsip', napas: 'beranda', tentang: 'beranda', berita: 'berita', mitra: 'mitra', kontak: 'kontak' };
    var bagian = k === 'beranda' ? Object.keys(PETA).map(function (id) { return document.getElementById(id); }).filter(Boolean) : [];
    var kunci = 0, tuju = null, antre = 0, sentuh = 0;
    function lihat() {
      antre = 0;
      if (!bagian.length || kunci) return;
      var nb = h.getBoundingClientRect().bottom, garis = nb + (innerHeight - nb) * 0.4, pilih = bagian[0];
      for (var i = 0; i < bagian.length; i++) if (bagian[i].getBoundingClientRect().top <= garis) pilih = bagian[i];
      if (innerHeight + window.scrollY >= root.scrollHeight - 2) pilih = bagian[bagian.length - 1];
      tandai(PETA[pilih.id]);
    }
    // meluruskan posisi bila tinggi halaman di atasnya berubah (gambar atau huruf yang baru selesai dimuat)
    function luruskan() {
      if (!tuju || !tuju.isConnected) return;
      if (tuju.id === 'top') { if (window.scrollY > 1) window.scrollTo({ top: 0, behavior: 'instant' }); return; }
      var mau = h.getBoundingClientRect().bottom + (parseFloat(getComputedStyle(tuju).scrollMarginTop) || 0);
      var d = tuju.getBoundingClientRect().top - mau;
      var sisa = root.scrollHeight - innerHeight - window.scrollY;
      if (d > 2 && sisa < 2) return;
      if (Math.abs(d) > 2) window.scrollTo({ top: Math.max(0, window.scrollY + d), behavior: 'instant' });
    }
    function selesai() { if (!kunci) return; clearTimeout(kunci); kunci = 0; luruskan(); lihat(); }
    function menuju(el) {
      tuju = el; if (PETA[el.id]) tandai(PETA[el.id]);
      clearTimeout(kunci); kunci = setTimeout(selesai, 1600);
      [700, 1900, 3200].forEach(function (t) { setTimeout(function () { if (tuju === el && !kunci) luruskan(); }, t); });
    }
    if (bagian.length) {
      window.addEventListener('scrollend', function () { if (kunci) { clearTimeout(kunci); kunci = setTimeout(selesai, 60); } });
      // begitu pengunjung menggulir sendiri, posisi tidak lagi diluruskan
      ['wheel', 'touchstart', 'keydown', 'mousedown'].forEach(function (n) { window.addEventListener(n, function (e) { if (n === 'mousedown' && h.contains(e.target)) return; if (n === 'keydown' && e.key === 'Enter') return; tuju = null; if (kunci) { clearTimeout(kunci); kunci = 0; } }, { passive: true }); });
      document.addEventListener('click', function (e) {
        var a = e.target.closest && e.target.closest('a[href]');
        if (!a || a.target === '_blank' || a.origin !== location.origin || a.pathname !== location.pathname || a.hash.length < 2) return;
        var el = document.getElementById(decodeURIComponent(a.hash.slice(1)));
        if (el) setTimeout(function () { menuju(el); }, 0);
      });
      // datang dari halaman lain dengan #bagian: tunggu halaman selesai dimuat, lalu luruskan
      var datang = function () {
        var el = location.hash.length > 1 && document.getElementById(decodeURIComponent(location.hash.slice(1)));
        if (!el) { lihat(); return; }
        tuju = el; if (PETA[el.id]) tandai(PETA[el.id]);
        kunci = setTimeout(selesai, 400);
        [900, 1800, 3200].forEach(function (t) { setTimeout(function () { if (tuju === el) { luruskan(); lihat(); } }, t); });
      };
      if (document.readyState === 'complete') datang(); else window.addEventListener('load', datang);
    }

    var gulir = function () { h.classList.toggle('scrolled', window.scrollY > 8); if (bagian.length && !antre) antre = requestAnimationFrame(lihat); };
    window.addEventListener('scroll', gulir, { passive: true }); gulir();
    window.addEventListener('resize', function () { if (bagian.length && !antre) antre = requestAnimationFrame(lihat); });

    // bahasa: di beranda dan berita skrip halaman yang mengganti teks; di halaman lain menu mengurus dirinya sendiri
    var tr = pasangBahasa ? [].slice.call(h.querySelectorAll('[data-en]')) : [];
    tr.forEach(function (el) { el.dataset.idn = el.textContent; });
    function bahasa() {
      var en = root.lang === 'en';
      tr.forEach(function (el) { el.textContent = en ? el.dataset.en : el.dataset.idn; });
      [].forEach.call(h.querySelectorAll('[data-lang]'), function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === (en ? 'en' : 'id'))); });
    }
    new MutationObserver(bahasa).observe(root, { attributes: true, attributeFilter: ['lang'] });
    bahasa();
    return h;
  }

  // halaman lain terbuka lebih cepat: begitu tautannya disorot, disentuh, atau difokus, halamannya diambil lebih dulu
  var PRA_RENDER = true; var praSiap = 0;
  function percepat() {
    if (praSiap) return; praSiap = 1;
    var kon = navigator.connection; if (kon && kon.saveData) return;
    var bukan = '[target=_blank],[download],[href$=".pdf"],[href*="panitia"],[href*="juri"],[href^="mailto:"],[href^="tel:"]';
    if (PRA_RENDER && window.HTMLScriptElement && HTMLScriptElement.supports && HTMLScriptElement.supports('speculationrules')) {
      var sr = document.createElement('script'); sr.type = 'speculationrules';
      sr.textContent = JSON.stringify({ prerender: [{ where: { and: [{ href_matches: '/*' }, { not: { selector_matches: bukan } }] }, eagerness: 'moderate' }] });
      document.head.appendChild(sr); return;
    }
    var sudah = {}, tp = 0;
    function pra(a) {
      if (!a || a.origin !== location.origin || a.pathname === location.pathname || a.matches(bukan)) return;
      var u = a.origin + a.pathname + a.search; if (sudah[u]) return; sudah[u] = 1;
      var l = document.createElement('link'); l.rel = 'prefetch'; l.href = u; document.head.appendChild(l);
    }
    var dari = function (e) { return e.target && e.target.closest ? e.target.closest('a[href]') : null; };
    document.addEventListener('pointerover', function (e) { var a = dari(e); if (!a || e.pointerType === 'touch') return; clearTimeout(tp); tp = setTimeout(function () { pra(a); }, 65); }, { passive: true });
    document.addEventListener('touchstart', function (e) { pra(dari(e)); }, { passive: true });
    document.addEventListener('focusin', function (e) { pra(dari(e)); });
  }

  function pasang(base) {
    var h = document.querySelector('header.nv');
    if (h) return siap(h, false);
    var d = document.createElement('div');
    d.innerHTML = HTML.replace(/%B%/g, base || '');
    h = d.firstElementChild;
    document.body.insertBefore(h, document.body.firstChild);
    return siap(h, true);
  }

  window.GINav = { pasang: pasang };
  if (document.querySelector('header.nv')) siap(document.querySelector('header.nv'), false);
})();
