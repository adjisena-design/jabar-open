/* Beranda gabungan GI Jawa Barat 2027. Berjalan berdampingan dengan landing.js
   (bahasa data-i18n, menu, lipatan halus, FAQ, formulir mitra tetap di sana). */
(function () {
  'use strict';
  const $ = (s, r) => (r || document).querySelector(s), $$ = (s, r) => [...(r || document).querySelectorAll(s)];
  const root = document.documentElement;
  const diam = matchMedia('(prefers-reduced-motion:reduce)').matches;
  const en = () => root.lang === 'en';
  const fmt = (n) => Number(n).toLocaleString(en() ? 'en-US' : 'id-ID');

  // ---------- bahasa untuk teks baru: Indonesia di HTML, Inggris di data-en ----------
  const tr = $$('[data-en]'); tr.forEach((el) => { el.dataset.idn = el.textContent; });
  const ph = $$('[data-en-ph]'); ph.forEach((el) => { el.dataset.idnPh = el.placeholder; });
  const angka = $$('[data-n]');
  const tulisAngka = (el, v) => { el.textContent = (el.dataset.pre || '') + fmt(v); };
  function bahasa() {
    const e = en();
    tr.forEach((el) => { el.textContent = e ? el.dataset.en : el.dataset.idn; });
    ph.forEach((el) => { el.placeholder = e ? el.dataset.enPh : el.dataset.idnPh; });
    angka.forEach((el) => { if (!el._jalan) tulisAngka(el, el.dataset.n); });
    label();
  }
  new MutationObserver(bahasa).observe(root, { attributes: true, attributeFilter: ['lang'] });

  // ---------- video pembuka ----------
  const jeda = $('#jeda'), hv = $('#hv'), h27 = $('.h27');
  function label() { if (!jeda) return; const off = jeda.classList.contains('off'); jeda.setAttribute('aria-label', en() ? (off ? 'Play video' : 'Pause video') : (off ? 'Putar video' : 'Jeda video')); }
  const c = navigator.connection;
  if (hv && !diam && !(c && (c.saveData || /2g/.test(c.effectiveType || '')))) {
    const tegak = matchMedia('(max-aspect-ratio:1/1)'); let mau = true, tampak = true;
    const main = () => { if (mau && tampak && !document.hidden) hv.play().catch(() => {}); else hv.pause(); };
    const muat = () => { hv.classList.remove('on'); hv.src = 'assets/video/hero-2027' + (tegak.matches ? '-hp' : '') + '.mp4'; main(); };
    hv.muted = true; hv.addEventListener('playing', () => { hv.classList.add('on'); jeda.hidden = false; });
    tegak.addEventListener('change', muat); document.addEventListener('visibilitychange', main);
    new IntersectionObserver((e) => { tampak = e[0].isIntersecting; h27.classList.toggle('jauh', !tampak); main(); }).observe(h27);
    jeda.addEventListener('click', () => { mau = !mau; jeda.classList.toggle('off', !mau); label(); main(); });
    if (document.readyState === 'complete') muat(); else addEventListener('load', muat);
  }

  // ---------- keping: satu menyala dan berputar 90 derajat, yang lain redup ----------
  const kp = $$('#keping .kp');
  if (kp.length) {
    let i = 0, t = null, lihat = false; const sudut = kp.map(() => 0);
    const langkah = () => { kp.forEach((k) => k.classList.remove('on')); sudut[i] += 90; kp[i].style.setProperty('--a', sudut[i] + 'deg'); kp[i].classList.add('on'); i = (i + 1) % kp.length; };
    const atur = () => { clearInterval(t); t = null; if (lihat && !document.hidden && !diam) t = setInterval(langkah, 1100); };
    kp[3].classList.add('on');
    new IntersectionObserver((e) => { lihat = e[0].isIntersecting; atur(); }).observe($('#keping'));
    document.addEventListener('visibilitychange', atur);
  }

  // ---------- angka menghitung naik ----------
  function hitung(el, ms) {
    const v = +el.dataset.n; if (diam || !v) { tulisAngka(el, v); return; }
    const t0 = performance.now(); el._jalan = true;
    (function f(t) { const p = Math.min(1, (t - t0) / ms), q = 1 - Math.pow(1 - p, 4); tulisAngka(el, Math.round(v * q)); if (p < 1) requestAnimationFrame(f); else el._jalan = false; })(t0);
  }
  const ioA = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { ioA.unobserve(e.target); $$('[data-n]', e.target).forEach((d, k) => setTimeout(() => hitung(d, 1300), k * 90)); } }), { threshold: .3 });
  $$('.angka').forEach((a) => ioA.observe(a));

  // ---------- ikon disiplin: titik berpindah, tubuh menyusul ----------
  const gerak = (li) => { li.classList.remove('go'); void li.offsetWidth; li.classList.add('go'); };
  const ioD = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { ioD.unobserve(e.target); setTimeout(() => gerak(e.target), 350); } }), { threshold: .5 });
  $$('.dis li').forEach((li) => { ioD.observe(li); li.addEventListener('pointerenter', () => gerak(li)); li.addEventListener('click', () => gerak(li)); li.addEventListener('focus', () => gerak(li)); });

  // ---------- momen: enam hari, satu cerita ----------
  const tabs = $$('#m-tabs [role=tab]'), pil = $('.m-pil'), wadah = $('#m-panels');
  if (tabs.length) {
    let kini = 0, kunci = null;
    const panel = (k) => document.getElementById('mp' + (k + 1));
    function pilih(k, fokus) {
      k = (k + tabs.length) % tabs.length; if (k === kini) return;
      const lama = panel(kini), baru = panel(k); kini = k;
      tabs.forEach((b, j) => { b.setAttribute('aria-selected', String(j === k)); b.tabIndex = j === k ? 0 : -1; });
      pil.style.setProperty('--i', k); if (fokus) tabs[k].focus();
      clearTimeout(kunci); $$('.mp', wadah).forEach((p) => { if (p !== lama && p !== baru) { p.hidden = true; p.classList.remove('on', 'out'); } });
      $$('img[loading]', baru).forEach((im) => im.removeAttribute('loading'));
      lama.classList.add('out'); lama.classList.remove('on');
      kunci = setTimeout(() => {
        lama.hidden = true; lama.classList.remove('out'); baru.hidden = false; void baru.offsetWidth; baru.classList.add('on');
        $$('[data-n]', baru).forEach((d, j) => setTimeout(() => hitung(d, 900), j * 70));
      }, diam ? 0 : 230);
    }
    tabs.forEach((b, k) => b.addEventListener('click', () => pilih(k)));
    $('#m-tabs').addEventListener('keydown', (e) => {
      if (e.key === 'ArrowRight') { e.preventDefault(); pilih(kini + 1, true); } else if (e.key === 'ArrowLeft') { e.preventDefault(); pilih(kini - 1, true); }
      else if (e.key === 'Home') { e.preventDefault(); pilih(0, true); } else if (e.key === 'End') { e.preventDefault(); pilih(tabs.length - 1, true); }
    });
    // geser mendatar di area foto untuk berganti hari; gerak tegak tetap milik halaman
    let x0 = null, y0 = 0;
    wadah.addEventListener('touchstart', (e) => { x0 = e.touches[0].clientX; y0 = e.touches[0].clientY; }, { passive: true });
    wadah.addEventListener('touchend', (e) => { if (x0 == null) return; const dx = e.changedTouches[0].clientX - x0, dy = e.changedTouches[0].clientY - y0; x0 = null; if (Math.abs(dx) > 56 && Math.abs(dx) > 1.6 * Math.abs(dy)) pilih(kini + (dx < 0 ? 1 : -1)); }, { passive: true });
  }

  // ---------- formasi 2027: satu keping berputar 90 derajat pada ketukan ----------
  const fk = $$('.formasi svg > g > g');
  if (fk.length && !diam) {
    const a = fk.map((g) => { const m = /rotate\((-?\d+)/.exec(g.getAttribute('transform') || ''); return m ? +m[1] : 0; });
    fk.forEach((g, k) => { g.style.transform = 'rotate(' + a[k] + 'deg)'; });
    let t = null, lihat = false, n = 0;
    const atur = () => { clearInterval(t); t = null; if (lihat && !document.hidden) t = setInterval(() => { const k = (n = (n + 7) % fk.length); a[k] += 90; fk[k].style.transform = 'rotate(' + a[k] + 'deg)'; }, 900); };
    new IntersectionObserver((e) => { lihat = e[0].isIntersecting; atur(); }).observe($('.formasi'));
    document.addEventListener('visibilitychange', atur);
  }

  // ---------- hiasan berputar berhenti saat di luar layar ----------
  const ioS = new IntersectionObserver((es) => es.forEach((e) => e.target.classList.toggle('jauh', !e.isIntersecting)));
  $$('.spin27').forEach((s) => ioS.observe(s));

  // ---------- terima kasih: data nama dimuat saat bagian ini mendekat ----------
  const tk = $('#terima-kasih'); let tkMuat = false;
  function muatTK() {
    if (tkMuat) return; tkMuat = true;
    const a = document.createElement('script'); a.src = 'assets/js/terima-kasih-data.js?v=3012a';
    a.onload = () => { const b = document.createElement('script'); b.src = 'assets/js/terima-kasih.js?v=3112b'; document.body.appendChild(b); };
    document.body.appendChild(a);
  }
  if (tk) { new IntersectionObserver((e, o) => { if (e[0].isIntersecting) { o.disconnect(); muatTK(); } }, { rootMargin: '900px 0px' }).observe(tk); }

  // ---------- tautan lama: #jadwal, #biaya, #info, #tutorial, #penutupan kini di dalam arsip ----------
  const arsip = $('#arsip-d');
  function keHash(h, halus) {
    if (!h || h.length < 2) return; let el; try { el = document.getElementById(decodeURIComponent(h.slice(1))); } catch (e) { return; } if (!el) return;
    if (h === '#terima-kasih') muatTK();
    if (arsip && (el === $('#arsip') || arsip.contains(el)) && !arsip.open) { arsip.open = true; }
    if (arsip && arsip.contains(el)) setTimeout(() => el.scrollIntoView({ behavior: halus && !diam ? 'smooth' : 'auto', block: 'start' }), 60);
  }
  addEventListener('hashchange', () => keHash(location.hash, true));
  if (location.hash) addEventListener('load', () => keHash(location.hash, false));

  bahasa();
})();
