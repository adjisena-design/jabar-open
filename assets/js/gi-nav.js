/* Menu seragam Gimnastik Indonesia Jawa Barat.
   Sumber: tools/gi-2027/nav.js dan daftar MENU di tools/gi-2027/build.py.
   Berkas assets/js/gi-nav.js dibuat oleh build.py, jangan disunting langsung. */
(function () {
  'use strict';
  var HTML = "<header class=\"nv\" id=\"nav\"><div class=\"nv-in\"><a class=\"nv-logo\" href=\"%B%index.html\" aria-label=\"Gimnastik Indonesia Jawa Barat\"><img src=\"%B%assets/img/brand/gi-jabar.webp\" alt=\"Gimnastik Indonesia Jawa Barat\" width=\"520\" height=\"248\"></a><nav class=\"nv-menu\" id=\"nav-links\" aria-label=\"Menu utama\"><a class=\"nv-a\" data-k=\"beranda\" href=\"%B%index.html\" data-en=\"Home\">Beranda</a><a class=\"nv-a\" data-k=\"disiplin\" href=\"%B%index.html#disiplin\" data-en=\"Disciplines\">Disiplin</a><a class=\"nv-a\" data-k=\"berita\" href=\"%B%berita/\" data-en=\"News\">Berita</a><div class=\"nv-grp\"><button class=\"nv-a nv-t\" type=\"button\" aria-expanded=\"false\" aria-controls=\"nv-jo\"><span>Jabar Open 2026</span><span class=\"nv-jt\" aria-hidden=\"true\"><svg viewBox=\"0 0 16 16\" aria-hidden=\"true\"><path d=\"M8 1.6v12.8M2.5 4.8l11 6.4M13.5 4.8l-11 6.4\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.7\" stroke-linecap=\"round\"/></svg><img class=\"w\" src=\"%B%assets/img/brand/jabar-open.webp\" alt=\"\" width=\"360\" height=\"246\"><img class=\"p\" src=\"%B%assets/img/brand/jabar-open-white.webp\" alt=\"\" width=\"600\" height=\"409\"></span><svg class=\"nv-c\" viewBox=\"0 0 12 12\" aria-hidden=\"true\"><path d=\"M2 4.2l4 4 4-4\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg></button><div class=\"nv-drop\" id=\"nv-jo\"><div class=\"nv-drop-in\"><a class=\"nv-d\" data-k=\"kilas\" href=\"%B%index.html#jabar-open\" data-en=\"Looking back\">Kilas balik</a><a class=\"nv-d\" data-k=\"hasil\" href=\"%B%hasil.html\" data-en=\"Results\">Hasil</a><a class=\"nv-d\" data-k=\"kartu\" href=\"%B%hasil.html#kartu\" data-en=\"Achievement card\">Kartu Prestasi</a><a class=\"nv-d\" data-k=\"atlet\" href=\"%B%atlet.html\" data-en=\"Athletes\">Atlet</a><a class=\"nv-d\" data-k=\"verifikasi\" href=\"%B%verifikasi.html\" data-en=\"Certificate check\">Verifikasi sertifikat</a><a class=\"nv-d\" data-k=\"momen\" href=\"%B%index.html#momen\" data-en=\"Moments\">Momen</a><a class=\"nv-d\" data-k=\"arsip\" href=\"%B%index.html#arsip\" data-en=\"2026 categories and fees\">Kategori dan biaya 2026</a><a class=\"nv-d\" data-k=\"faq\" href=\"%B%faq.html\">FAQ</a></div></div></div><a class=\"nv-a\" data-k=\"mitra\" href=\"%B%index.html#mitra\" data-en=\"Partners\">Mitra</a><a class=\"nv-a\" data-k=\"kontak\" href=\"%B%index.html#kontak\" data-en=\"Contact\">Kontak</a></nav><div class=\"nv-right\"><span class=\"lang-sw\" role=\"group\" aria-label=\"Bahasa / Language\"><button type=\"button\" data-lang=\"id\" aria-pressed=\"true\">ID</button><button type=\"button\" data-lang=\"en\" aria-pressed=\"false\">EN</button></span><button class=\"burger\" type=\"button\" aria-expanded=\"false\" aria-controls=\"nav-links\" aria-label=\"Menu\"><span></span></button></div></div></header>";
  var root = document.documentElement;

  function siap(h, pasangBahasa) {
    if (!h || h._siap) return h; h._siap = 1;
    var menu = h.querySelector('.nv-menu'), burger = h.querySelector('.burger');
    var grp = h.querySelector('.nv-grp'), tb = grp.querySelector('.nv-t');
    var sempit = matchMedia('(max-width:940px)'), halus = matchMedia('(hover:hover) and (pointer:fine)');
    var tunda = 0, sorot = 0;

    // halaman yang sedang dibuka
    var p = location.pathname;
    var k = /\/berita\//.test(p) ? 'berita' : (/(hasil|atlet|verifikasi|faq)\.html$/.exec(p) || [])[1] || (/(\/|index\.html)$/.test(p) ? 'beranda' : '');
    [].forEach.call(h.querySelectorAll('[aria-current]'), function (a) { a.removeAttribute('aria-current'); });
    var a = k && h.querySelector('[data-k="' + k + '"]');
    if (a) { a.setAttribute('aria-current', 'page'); grp.classList.toggle('aktif', !!a.closest('.nv-drop')); }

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

    var gulir = function () { h.classList.toggle('scrolled', window.scrollY > 8); };
    window.addEventListener('scroll', gulir, { passive: true }); gulir();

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
