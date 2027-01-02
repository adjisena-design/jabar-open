/* Menu seragam Gimnastik Indonesia Jawa Barat.
   Sumber: tools/gi-2027/nav.js dan daftar MENU di tools/gi-2027/build.py.
   Berkas assets/js/gi-nav.js dibuat oleh build.py, jangan disunting langsung. */
(function () {
  'use strict';
  var HTML = "<header class=\"nv\" id=\"nav\"><div class=\"nv-in\"><a class=\"nv-logo\" href=\"%B%baru/\" aria-label=\"Gimnastik Indonesia Jawa Barat\"><img src=\"%B%assets/img/brand/gi-jabar.webp\" alt=\"Gimnastik Indonesia Jawa Barat\" width=\"520\" height=\"248\"></a><nav class=\"nv-menu\" id=\"nav-links\" aria-label=\"Menu utama\"><a class=\"nv-a\" data-k=\"beranda\" href=\"%B%baru/\" data-en=\"Home\">Beranda</a><a class=\"nv-a\" data-k=\"disiplin\" href=\"%B%baru/#disiplin\" data-en=\"Disciplines\">Disiplin</a><div class=\"nv-grp\"><button class=\"nv-a nv-t\" type=\"button\" aria-expanded=\"false\" aria-controls=\"nv-jo\"><span>Jabar Open 2026</span><span class=\"nv-jt\" aria-hidden=\"true\"><svg viewBox=\"0 0 16 16\" aria-hidden=\"true\"><path d=\"M8 1.6v12.8M2.5 4.8l11 6.4M13.5 4.8l-11 6.4\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.7\" stroke-linecap=\"round\"/></svg><img class=\"w\" src=\"%B%assets/img/brand/jabar-open.webp\" alt=\"\" width=\"360\" height=\"246\"><img class=\"p\" src=\"%B%assets/img/brand/jabar-open-white.webp\" alt=\"\" width=\"600\" height=\"409\"></span><svg class=\"nv-c\" viewBox=\"0 0 12 12\" aria-hidden=\"true\"><path d=\"M2 4.2l4 4 4-4\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg></button><div class=\"nv-drop\" id=\"nv-jo\"><div class=\"nv-drop-in\"><a class=\"nv-d\" data-k=\"kilas\" href=\"%B%baru/#jabar-open\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M3 12a9 9 0 1 0 3-6.7L3 8\"/><path d=\"M3 3v5h5\"/><path d=\"M12 7v5l3.5 2\"/></svg><span data-en=\"Looking back\">Kilas balik</span></a><a class=\"nv-d\" data-k=\"hasil\" href=\"%B%baru/hasil.html\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z\"/><path d=\"M7 6H4v1a3 3 0 0 0 3 3M17 6h3v1a3 3 0 0 1-3 3\"/></svg><span data-en=\"Results\">Hasil</span></a><a class=\"nv-d\" data-k=\"kartu\" href=\"%B%baru/hasil.html#kartu\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><rect x=\"2.5\" y=\"5\" width=\"19\" height=\"14\" rx=\"2.5\"/><circle cx=\"8.5\" cy=\"10.5\" r=\"2\"/><path d=\"M5.5 15.8c.6-1.4 1.7-1.9 3-1.9s2.4.5 3 1.9M14.5 10h4M14.5 14h3\"/></svg><span data-en=\"Achievement card\">Kartu Prestasi</span></a><a class=\"nv-d\" data-k=\"atlet\" href=\"%B%baru/atlet.html\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"12\" cy=\"8\" r=\"4\"/><path d=\"M4 21c0-3.9 3.6-6 8-6s8 2.1 8 6\"/></svg><span data-en=\"Athletes\">Atlet</span></a><a class=\"nv-d\" data-k=\"verifikasi\" href=\"%B%baru/verifikasi.html\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z\"/><path d=\"M14 3v5h5M9 14.5l2 2 4-4\"/></svg><span data-en=\"Certificate check\">Verifikasi sertifikat</span></a><a class=\"nv-d\" data-k=\"momen\" href=\"%B%baru/#momen\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M4 8h3l2-3h6l2 3h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z\"/><circle cx=\"12\" cy=\"13\" r=\"3.5\"/></svg><span data-en=\"Moments\">Momen</span></a><a class=\"nv-d\" data-k=\"arsip\" href=\"%B%baru/#arsip\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z\"/><path d=\"M7.5 7.5h.01\"/></svg><span data-en=\"2026 categories and fees\">Kategori dan biaya 2026</span></a><a class=\"nv-d\" data-k=\"faq\" href=\"%B%baru/faq.html\"><svg class=\"nv-i\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M9.6 9.4a2.5 2.5 0 1 1 3.6 2.3c-.8.4-1.2 1-1.2 1.8M12 17h.01\"/></svg><span>FAQ</span></a></div></div></div><a class=\"nv-a\" data-k=\"berita\" href=\"%B%baru/berita/\" data-en=\"News\">Berita</a><a class=\"nv-a\" data-k=\"mitra\" href=\"%B%baru/#mitra\" data-en=\"Partners\">Mitra</a><a class=\"nv-a\" data-k=\"kontak\" href=\"%B%baru/#kontak\" data-en=\"Contact\">Kontak</a></nav><div class=\"nv-right\"><span class=\"lang-sw\" role=\"group\" aria-label=\"Bahasa / Language\"><button type=\"button\" data-lang=\"id\" aria-pressed=\"true\">ID</button><button type=\"button\" data-lang=\"en\" aria-pressed=\"false\">EN</button></span><button class=\"burger\" type=\"button\" aria-expanded=\"false\" aria-controls=\"nav-links\" aria-label=\"Menu\"><span></span></button></div></div></header>";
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
    var tandai = function (x) {
      if (x === kini) return; kini = x;
      [].forEach.call(h.querySelectorAll('[aria-current]'), function (a) { a.removeAttribute('aria-current'); });
      var a = x && h.querySelector('[data-k="' + x + '"]');
      if (a) a.setAttribute('aria-current', x === k ? 'page' : 'true');
      grp.classList.toggle('aktif', !!(a && a.closest('.nv-drop')));
    };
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
    var ubah = function () { laci(false); panel(false); if (typeof geser === 'function') geser(true); };
    if (sempit.addEventListener) sempit.addEventListener('change', ubah); else sempit.addListener(ubah);
    laci(false);

    // pil biru: satu pil yang meluncur dari butir ke butir (hanya transform), tidak berkedip dari butir ke butir
    var pil = document.createElement('span'); pil.className = 'nv-pil'; pil.setAttribute('aria-hidden', 'true'); pil.innerHTML = '<i></i><i></i><i></i>';
    menu.insertBefore(pil, menu.firstChild); h.classList.add('nv-js');
    var ki = pil.children, pilAda = false;
    function geser(langsung) {
      var a = h.querySelector('.nv-menu > .nv-a[aria-current], .nv-grp.aktif > .nv-t');
      if (sempit.matches || !a || !a.offsetWidth) { pil.classList.remove('ada'); pilAda = false; return; }
      var m = menu.getBoundingClientRect(), r = a.getBoundingClientRect();
      var x = Math.round((r.left - m.left) * 10) / 10, w = Math.round(r.width * 10) / 10, t = r.height;
      if (langsung || !pilAda) pil.classList.add('diam');
      pil.style.top = (r.top - m.top) + 'px'; pil.style.height = t + 'px'; pil.style.setProperty('--t', t + 'px');
      ki[0].style.transform = 'translateX(' + x + 'px)';
      ki[1].style.transform = 'translateX(' + (x + t / 2 - 1) + 'px) scaleX(' + Math.max(0, (w - t + 2) / 100) + ')';
      ki[2].style.transform = 'translateX(' + (x + w - t) + 'px)';
      if (langsung || !pilAda) { void pil.offsetWidth; pil.classList.remove('diam'); }
      pil.classList.add('ada'); pilAda = true;
    }
    var tandaiAsli = tandai;
    tandai = function (x) { var lama = kini; tandaiAsli(x); if (kini !== lama) geser(false); };
    geser(true);
    if (window.ResizeObserver) new ResizeObserver(function () { geser(true); }).observe(menu);
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(function () { geser(true); });

    // beranda: pil menu mengikuti bagian yang sedang terlihat; tautan bagian berhenti tepat di bawah menu.
    // Bagian tanpa butir menu (jeda, tentang) tidak memindahkan pil: pil tetap di butir terakhir, jadi tidak bolak-balik.
    var PETA = { top: 'beranda', disiplin: 'disiplin', 'jabar-open': 'kilas', 'pengumuman-sertifikat': 'kilas', 'terima-kasih': 'kilas', momen: 'momen', arsip: 'arsip', napas: '', tentang: '', berita: 'berita', mitra: 'mitra', kontak: 'kontak' };
    var bagian = k === 'beranda' ? Object.keys(PETA).map(function (id) { return document.getElementById(id); }).filter(Boolean) : [];
    var kunci = 0, batas = 0, tuju = null, antre = 0, calon = null, tCalon = 0, tGulir = 0;
    function diam() { return performance.now() - tGulir > 220; }
    function lihat() {
      antre = 0;
      if (!bagian.length || kunci) return;
      var nb = h.getBoundingClientRect().bottom, garis = nb + (innerHeight - nb) * 0.4, pilih = bagian[0];
      for (var i = 0; i < bagian.length; i++) if (bagian[i].getBoundingClientRect().top <= garis) pilih = bagian[i];
      if (innerHeight + window.scrollY >= root.scrollHeight - 2) pilih = bagian[bagian.length - 1];
      var x = PETA[pilih.id]; if (!x) return;
      // pindah hanya setelah bagian itu bertahan sebentar, supaya gulir cepat tidak membuat pil melompat-lompat
      if (x === kini) { calon = null; clearTimeout(tCalon); return; }
      if (x === calon) return;
      calon = x; clearTimeout(tCalon); tCalon = setTimeout(function () { if (calon === x && !kunci) tandai(x); calon = null; }, 130);
    }
    // meluruskan posisi bila tinggi halaman di atasnya berubah (gambar atau huruf yang baru selesai dimuat)
    // Hanya dipanggil setelah gulir diam: meluruskan di tengah gulir halus membuat halaman meloncat di akhir.
    // Selisih kecil dirapikan seketika (tak terlihat); selisih besar digulir halus, bukan diloncati.
    function luruskan() {
      if (!tuju || !tuju.isConnected) return;
      var cara = (GERAK && GERAK.diam) ? 'instant' : 'smooth';
      if (tuju.id === 'top') { if (window.scrollY > 1) window.scrollTo({ top: 0, behavior: window.scrollY > 6 ? cara : 'instant' }); return; }
      var mau = h.getBoundingClientRect().bottom + (parseFloat(getComputedStyle(tuju).scrollMarginTop) || 0);
      var d = tuju.getBoundingClientRect().top - mau;
      var sisa = root.scrollHeight - innerHeight - window.scrollY;
      if (d > 2 && sisa < 2) return;
      if (Math.abs(d) > 2) window.scrollTo({ top: Math.max(0, window.scrollY + d), behavior: Math.abs(d) > 6 ? cara : 'instant' });
    }
    // selama gulir otomatis berjalan pil ditahan di tujuan; dilepas setelah gulir diam 160 md (paling lama 4 detik)
    function selesai() { if (!kunci) return; clearTimeout(kunci); clearTimeout(batas); kunci = 0; calon = null; clearTimeout(tCalon); luruskan(); lihat(); }
    function tahan(ms) { clearTimeout(kunci); kunci = setTimeout(selesai, ms); }
    function menuju(el) {
      tuju = el; calon = null; clearTimeout(tCalon);
      if (PETA[el.id]) tandai(PETA[el.id]);
      tahan(700); clearTimeout(batas); batas = setTimeout(selesai, 4000);
      [1200, 2400, 3600].forEach(function (t) { setTimeout(function () { if (tuju === el && !kunci && diam()) luruskan(); }, t); });
    }
    if (bagian.length) {
      window.addEventListener('scroll', function () { tGulir = performance.now(); if (kunci) tahan(160); }, { passive: true });
      // begitu pengunjung menggulir sendiri, posisi tidak lagi diluruskan; pil tetap ditahan sampai gulir diam
      ['wheel', 'touchstart', 'keydown', 'mousedown'].forEach(function (n) { window.addEventListener(n, function (e) { if (n === 'mousedown' && h.contains(e.target)) return; if (n === 'keydown' && e.key === 'Enter') return; tuju = null; }, { passive: true }); });
      document.addEventListener('click', function (e) {
        var a = e.target.closest && e.target.closest('a[href]');
        if (!a || a.target === '_blank' || a.origin !== location.origin || a.pathname !== location.pathname || a.hash.length < 2) return;
        var el = document.getElementById(decodeURIComponent(a.hash.slice(1)));
        if (el) menuju(el);
      }, true);
      // datang dari halaman lain dengan #bagian: tunggu halaman selesai dimuat, lalu luruskan
      var datang = function () {
        var el = location.hash.length > 1 && document.getElementById(decodeURIComponent(location.hash.slice(1)));
        if (!el) { lihat(); return; }
        tuju = el; if (PETA[el.id]) tandai(PETA[el.id]);
        tahan(400); batas = setTimeout(selesai, 4000);
        [1200, 2400, 3600].forEach(function (t) { setTimeout(function () { if (tuju === el && !kunci && diam()) { luruskan(); lihat(); } }, t); });
      };
      if (document.readyState === 'complete') datang(); else window.addEventListener('load', datang);
    }

    var gulir = function () { h.classList.toggle('scrolled', window.scrollY > 8); if (bagian.length && !antre) antre = requestAnimationFrame(lihat); };
    window.addEventListener('scroll', gulir, { passive: true }); gulir();
    window.addEventListener('resize', function () { if (bagian.length && !antre) antre = requestAnimationFrame(lihat); });

    // ganti bahasa: isi halaman meredup sebentar, teks ditukar saat redup, lalu muncul lagi (tidak bertukar seketika)
    var lewat = false;
    h.addEventListener('click', function (e) {
      var b = e.target.closest && e.target.closest('[data-lang]');
      if (!b || lewat || GERAK.diam) return;
      if (b.dataset.lang === (root.lang === 'en' ? 'en' : 'id')) return;
      e.stopPropagation(); e.preventDefault();
      if (root.classList.contains('g-ganti')) return;
      root.classList.add('g-ganti');
      setTimeout(function () { lewat = true; b.click(); lewat = false; requestAnimationFrame(function () { root.classList.remove('g-ganti'); }); }, 170);
    }, true);

    // bahasa: di beranda dan berita skrip halaman yang mengganti teks; di halaman lain menu mengurus dirinya sendiri
    var tr = pasangBahasa ? [].slice.call(h.querySelectorAll('[data-en]')) : [];
    tr.forEach(function (el) { el.dataset.idn = el.textContent; });
    function bahasa() {
      var en = root.lang === 'en';
      tr.forEach(function (el) { el.textContent = en ? el.dataset.en : el.dataset.idn; });
      [].forEach.call(h.querySelectorAll('[data-lang]'), function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === (en ? 'en' : 'id'))); });
      geser(true);
    }
    new MutationObserver(bahasa).observe(root, { attributes: true, attributeFilter: ['lang'] });
    bahasa();
    return h;
  }

  /* Gerak bersama: dipakai beranda, Hasil, FAQ, dan halaman lain supaya semua buka-tutup terasa sama.
     Lama dan kurva mengikuti token di gi-nav.css (--g1 ketukan, --g2 buka-tutup, --g3 perpindahan besar). */
  var GERAK = (function () {
    var diam = window.matchMedia && matchMedia('(prefers-reduced-motion:reduce)').matches;
    var E = 'cubic-bezier(.16,1,.3,1)', BUKA = 460, TUTUP = 380;
    var bisa = typeof document.documentElement.animate === 'function';
    // <details>: tingginya tumbuh dan menyusut, isinya memudar
    function rinci(d) {
      if (!d || d.dataset.anim) return; d.dataset.anim = '1';
      var sum = d.querySelector(':scope > summary'); if (!sum || diam || !bisa) return;
      var isi = function () { return [].filter.call(d.children, function (c) { return c !== sum; }); };
      var a = null, pudar = [], menutup = false;
      function beres(buka) { d.open = buka; d.classList.remove('closing'); a = null; menutup = false; d.style.height = ''; d.style.overflow = ''; pudar.forEach(function (x) { x.cancel(); }); pudar = []; }
      function jalan(dari, ke, buka) {
        if (a) { a.onfinish = null; a.cancel(); } pudar.forEach(function (x) { x.cancel(); });
        a = d.animate({ height: [dari + 'px', ke + 'px'] }, { duration: buka ? BUKA : TUTUP, easing: E });
        pudar = isi().map(function (c) { return c.animate(buka ? { opacity: [0, 1], transform: ['translateY(-8px)', 'none'] } : { opacity: [1, 0] }, { duration: buka ? 400 : 220, delay: buka ? 70 : 0, easing: 'ease-out', fill: 'both' }); });
        a.onfinish = function () { beres(buka); };
      }
      sum.addEventListener('click', function (e) {
        e.preventDefault();
        var tepi = d.offsetHeight - d.clientHeight;
        d.style.overflow = 'hidden';
        if (menutup || !d.open) {
          var dari = d.offsetHeight; d.style.height = dari + 'px'; d.open = true; d.classList.remove('closing'); menutup = false;
          requestAnimationFrame(function () { var t = sum.offsetHeight + tepi; isi().forEach(function (c) { var cs = getComputedStyle(c); t += c.offsetHeight + (parseFloat(cs.marginTop) || 0) + (parseFloat(cs.marginBottom) || 0); }); d.style.height = ''; var penuh = d.offsetHeight; d.style.height = dari + 'px'; jalan(dari, penuh || t, true); });
        } else { menutup = true; d.classList.add('closing'); jalan(d.offsetHeight, sum.offsetHeight + tepi, false); }
      });
    }
    function semuaRinci(akar) { [].forEach.call((akar || document).querySelectorAll('details'), rinci); }
    // isi yang baru ditukar (tab, saringan): muncul lembut di tempatnya
    function muncul(el, ringan) {
      if (!el || diam || !bisa) return;
      el.animate({ opacity: [0, 1], transform: [ringan ? 'none' : 'translateY(10px)', 'none'] }, { duration: ringan ? 300 : 460, easing: E });
    }
    // blok biasa (bukan <details>) yang dibuka-tutup dengan atribut hidden. Blok yang sangat tinggi hanya dianimasikan setinggi layar.
    function lipat(el, buka, selesai) {
      if (!el) return;
      if (el._ga) { el._ga.onfinish = null; el._ga.cancel(); el._ga = null; el.style.overflow = ''; }
      if (diam || !bisa) { el.hidden = !buka; if (selesai) selesai(); return; }
      if (buka) el.hidden = false;
      // hanya bagian yang terlihat di layar yang dianimasikan; sisanya di bawah layar muncul sekaligus tanpa terlihat
      var batas = Math.max(240, window.innerHeight - el.getBoundingClientRect().top + 60);
      var h = Math.min(el.offsetHeight, batas), cs = getComputedStyle(el), pa = cs.paddingTop, pb = cs.paddingBottom;
      el.style.overflow = 'hidden';
      var nol = { height: '0px', paddingTop: '0px', paddingBottom: '0px', opacity: 0 }, penuh = { height: h + 'px', paddingTop: pa, paddingBottom: pb, opacity: 1 };
      var a = el.animate(buka ? [nol, penuh] : [penuh, nol], { duration: buka ? BUKA : TUTUP, easing: E });
      el._ga = a;
      a.onfinish = function () { el._ga = null; el.style.overflow = ''; if (!buka) el.hidden = true; if (selesai) selesai(); };
    }
    // garis penunjuk tab yang meluncur ke tab terpilih (transform saja)
    function garisTab(wadah, pilih) {
      if (!wadah) return;
      var g = wadah.querySelector(':scope > .g-garis');
      if (!g) { g = document.createElement('i'); g.className = 'g-garis'; g.setAttribute('aria-hidden', 'true'); wadah.appendChild(g); g.style.transition = 'none'; }
      var b = wadah.querySelector(pilih); if (!b) { g.style.opacity = '0'; return; }
      g.style.opacity = '1';
      g.style.transform = 'translateX(' + b.offsetLeft + 'px) scaleX(' + (b.offsetWidth / 100) + ')';
      requestAnimationFrame(function () { g.style.transition = ''; });
    }
    return { diam: diam, E: E, rinci: rinci, semuaRinci: semuaRinci, muncul: muncul, lipat: lipat, garisTab: garisTab };
  })();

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
  window.GIGerak = GERAK;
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
