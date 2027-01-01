/* Menu seragam Gimnastik Indonesia Jawa Barat.
   Sumber: tools/gi-2027/nav.js dan daftar MENU di tools/gi-2027/build.py.
   Berkas assets/js/gi-nav.js dibuat oleh build.py, jangan disunting langsung. */
(function () {
  'use strict';
  var HTML = "<header class=\"nv\" id=\"nav\"><div class=\"nv-in\"><a class=\"nv-logo\" href=\"%B%baru/\" aria-label=\"Gimnastik Indonesia Jawa Barat\"><img src=\"%B%assets/img/brand/gi-jabar.webp\" alt=\"Gimnastik Indonesia Jawa Barat\" width=\"520\" height=\"248\"></a><nav class=\"nv-menu\" id=\"nav-links\" aria-label=\"Menu utama\"><a class=\"nv-a\" data-k=\"beranda\" href=\"%B%baru/\" data-en=\"Home\">Beranda</a><a class=\"nv-a\" data-k=\"disiplin\" href=\"%B%baru/#disiplin\" data-en=\"Disciplines\">Disiplin</a><a class=\"nv-a\" data-k=\"berita\" href=\"%B%baru/berita/\" data-en=\"News\">Berita</a><div class=\"nv-grp\"><button class=\"nv-a nv-t\" type=\"button\" aria-expanded=\"false\" aria-controls=\"nv-jo\"><span>Jabar Open 2026</span><span class=\"nv-jt\" aria-hidden=\"true\"><svg viewBox=\"0 0 16 16\" aria-hidden=\"true\"><path d=\"M8 1.6v12.8M2.5 4.8l11 6.4M13.5 4.8l-11 6.4\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.7\" stroke-linecap=\"round\"/></svg><img class=\"w\" src=\"%B%assets/img/brand/jabar-open.webp\" alt=\"\" width=\"360\" height=\"246\"><img class=\"p\" src=\"%B%assets/img/brand/jabar-open-white.webp\" alt=\"\" width=\"600\" height=\"409\"></span><svg class=\"nv-c\" viewBox=\"0 0 12 12\" aria-hidden=\"true\"><path d=\"M2 4.2l4 4 4-4\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg></button><div class=\"nv-drop\" id=\"nv-jo\"><div class=\"nv-drop-in\"><a class=\"nv-d\" data-k=\"kilas\" href=\"%B%baru/#jabar-open\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M3 12a9 9 0 1 0 3-6.7L3 8\"/><path d=\"M3 3v5h5\"/><path d=\"M12 7v5l3.5 2\"/></svg><span data-en=\"Looking back\">Kilas balik</span></a><a class=\"nv-d\" data-k=\"hasil\" href=\"%B%baru/hasil.html\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z\"/><path d=\"M7 6H4v1a3 3 0 0 0 3 3M17 6h3v1a3 3 0 0 1-3 3\"/></svg><span data-en=\"Results\">Hasil</span></a><a class=\"nv-d\" data-k=\"kartu\" href=\"%B%baru/hasil.html#kartu\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><rect x=\"2.5\" y=\"5\" width=\"19\" height=\"14\" rx=\"2.5\"/><circle cx=\"8.5\" cy=\"10.5\" r=\"2\"/><path d=\"M5.5 15.8c.6-1.4 1.7-1.9 3-1.9s2.4.5 3 1.9M14.5 10h4M14.5 14h3\"/></svg><span data-en=\"Achievement card\">Kartu Prestasi</span></a><a class=\"nv-d\" data-k=\"atlet\" href=\"%B%baru/atlet.html\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"12\" cy=\"8\" r=\"4\"/><path d=\"M4 21c0-3.9 3.6-6 8-6s8 2.1 8 6\"/></svg><span data-en=\"Athletes\">Atlet</span></a><a class=\"nv-d\" data-k=\"verifikasi\" href=\"%B%baru/verifikasi.html\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z\"/><path d=\"M14 3v5h5M9 14.5l2 2 4-4\"/></svg><span data-en=\"Certificate check\">Verifikasi sertifikat</span></a><a class=\"nv-d\" data-k=\"momen\" href=\"%B%baru/#momen\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M4 8h3l2-3h6l2 3h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z\"/><circle cx=\"12\" cy=\"13\" r=\"3.5\"/></svg><span data-en=\"Moments\">Momen</span></a><a class=\"nv-d\" data-k=\"arsip\" href=\"%B%baru/#arsip\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z\"/><path d=\"M7.5 7.5h.01\"/></svg><span data-en=\"2026 categories and fees\">Kategori dan biaya 2026</span></a><a class=\"nv-d\" data-k=\"faq\" href=\"%B%baru/faq.html\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M9.6 9.4a2.5 2.5 0 1 1 3.6 2.3c-.8.4-1.2 1-1.2 1.8M12 17h.01\"/></svg><span>FAQ</span></a></div></div></div><a class=\"nv-a\" data-k=\"mitra\" href=\"%B%baru/#mitra\" data-en=\"Partners\">Mitra</a><a class=\"nv-a\" data-k=\"kontak\" href=\"%B%baru/#kontak\" data-en=\"Contact\">Kontak</a></nav><div class=\"nv-right\"><span class=\"lang-sw\" role=\"group\" aria-label=\"Bahasa / Language\"><button type=\"button\" data-lang=\"id\" aria-pressed=\"true\">ID</button><button type=\"button\" data-lang=\"en\" aria-pressed=\"false\">EN</button></span><button class=\"burger\" type=\"button\" aria-expanded=\"false\" aria-controls=\"nav-links\" aria-label=\"Menu\"><span></span></button></div></div></header>";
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
  var PRA_RENDER = false; var praSiap = 0;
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

;(function () {
  var s = {};
  function p(e) {
    var a = e.target.closest && e.target.closest('a[href]');
    if (!a || a.origin !== location.origin || a.pathname.indexOf('/baru/') < 0 || a.pathname === location.pathname || !/(\.html|\/)$/.test(a.pathname)) return;
    var m = /^(.*\/)([^\/]*)$/.exec(a.pathname), u = m[1] + 'isi-' + (m[2] || 'index.html').replace(/\.html$/, '') + '.js';
    if (s[u]) return; s[u] = 1;
    var l = document.createElement('link'); l.rel = 'prefetch'; l.as = 'script'; l.href = u; document.head.appendChild(l);
  }
  document.addEventListener('pointerover', p, { passive: true }); document.addEventListener('touchstart', p, { passive: true });
})();
