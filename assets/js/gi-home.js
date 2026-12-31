(function () {
  'use strict';
  const $ = (s, r) => (r || document).querySelector(s), $$ = (s) => [...document.querySelectorAll(s)];
  const store = { get(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }, set(k, v) { try { localStorage.setItem(k, v); } catch (e) {} } };
  // Bahasa: Indonesia ada di HTML, Inggris di data-en. Kunci yang sama dengan halaman lain.
  const tr = $$('[data-en]'); tr.forEach((el) => { el.dataset.id = el.textContent; });
  const jeda = $('#jeda'), hv = $('#hv'); let lang = 'id';
  const label = () => { const off = jeda.classList.contains('off'); jeda.setAttribute('aria-label', lang === 'en' ? (off ? 'Play video' : 'Pause video') : (off ? 'Putar video' : 'Jeda video')); };
  function setLang(l) {
    lang = l === 'en' ? 'en' : 'id'; document.documentElement.lang = lang;
    tr.forEach((el) => { el.textContent = lang === 'en' ? el.dataset.en : el.dataset.id; });
    $$('[data-lang]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.lang === lang))); label();
  }
  $$('[data-lang]').forEach((b) => b.addEventListener('click', () => { setLang(b.dataset.lang); store.set('jo26-lang', lang); }));
  setLang(store.get('jo26-lang') || 'id');
  // Menu ponsel
  const bg = $('.burger'), links = $('#links');
  const menu = (o) => { links.classList.toggle('open', o); bg.setAttribute('aria-expanded', String(o)); };
  bg.addEventListener('click', () => menu(!links.classList.contains('open')));
  links.addEventListener('click', (e) => { if (e.target.closest('a')) menu(false); });
  addEventListener('keydown', (e) => { if (e.key === 'Escape' && links.classList.contains('open')) { menu(false); bg.focus(); } });
  document.addEventListener('click', (e) => { if (!e.target.closest('#nav')) menu(false); });
  // Video pembuka: tegak untuk layar tegak, mendatar untuk layar lebar. Hemat data dan gerak dikurangi: gambar saja.
  const tegak = matchMedia('(max-aspect-ratio:1/1)'), diam = matchMedia('(prefers-reduced-motion:reduce)'), c = navigator.connection;
  if (!diam.matches && !(c && (c.saveData || /2g/.test(c.effectiveType || '')))) {
    let mau = true, tampak = true;
    const main = () => { if (mau && tampak && !document.hidden) hv.play().catch(() => {}); else hv.pause(); };
    const muat = () => { hv.classList.remove('on'); hv.src = 'assets/video/hero-2027' + (tegak.matches ? '-hp' : '') + '.mp4'; main(); };
    hv.muted = true; hv.addEventListener('playing', () => { hv.classList.add('on'); jeda.hidden = false; });
    tegak.addEventListener('change', muat); document.addEventListener('visibilitychange', main);
    new IntersectionObserver((e) => { tampak = e[0].isIntersecting; main(); }).observe(hv);
    jeda.addEventListener('click', () => { mau = !mau; jeda.classList.toggle('off', !mau); label(); main(); });
    if (document.readyState === 'complete') muat(); else addEventListener('load', muat);
  }
  // Muncul saat digulir
  const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } }), { rootMargin: '0px 0px -6% 0px' });
  $$('.rv').forEach((el) => io.observe(el));
})();
