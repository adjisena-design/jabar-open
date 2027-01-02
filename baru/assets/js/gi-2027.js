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
  let tulisAngka = (el, v) => { el.textContent = fmt(v); };
  function bahasa() {
    const e = en();
    tr.forEach((el) => { el.textContent = e ? el.dataset.en : el.dataset.idn; });
    ph.forEach((el) => { el.placeholder = e ? el.dataset.enPh : el.dataset.idnPh; });
    angka.forEach((el) => tulisAngka(el, el.dataset.n));
    label(); document.dispatchEvent(new Event('gi-bahasa'));
  }
  new MutationObserver(bahasa).observe(root, { attributes: true, attributeFilter: ['lang'] });

  // ---------- video pembuka ----------
  const jeda = $('#jeda'), hv = $('#hv'), h27 = $('.h27');
  function label() { if (!jeda) return; const off = jeda.classList.contains('off'); jeda.setAttribute('aria-label', en() ? (off ? 'Play video' : 'Pause video') : (off ? 'Putar video' : 'Jeda video')); }
  const c = navigator.connection;
  if (hv && !diam && !(c && (c.saveData || /2g/.test(c.effectiveType || '')))) {
    const tegak = matchMedia('(max-aspect-ratio:1/1)'); let mau = true, tampak = true;
    const main = () => { if (mau && tampak && !document.hidden) hv.play().catch(() => {}); else hv.pause(); };
    const muat = () => { hv.classList.remove('on'); hv.src = 'baru/assets/video/hero-2027' + (tegak.matches ? '-hp' : '') + '.mp4'; main(); };
    hv.muted = true; hv.addEventListener('playing', () => { hv.classList.add('on'); jeda.hidden = false; });
    tegak.addEventListener('change', muat); document.addEventListener('visibilitychange', main);
    new IntersectionObserver((e) => { tampak = e[0].isIntersecting; h27.classList.toggle('jauh', !tampak); main(); }).observe(h27);
    jeda.addEventListener('click', () => { mau = !mau; jeda.classList.toggle('off', !mau); label(); main(); });
    if (document.readyState === 'complete') muat(); else addEventListener('load', muat);
  }

  // ---------- berhenti saat di luar layar ----------
  const ioJ = new IntersectionObserver((es) => es.forEach((e) => e.target.classList.toggle('jauh', !e.isIntersecting)), { rootMargin: '80px 0px' });
  $$('#keping, #mw, .kt-peta, .iv, .f-bye, .motto').forEach((s) => ioJ.observe(s));

  // ---------- pita keping: keping yang melintas di tengah menyala ----------
  const pv = $('.pk-view');
  if (pv) {
    const pks = $$('.pk', pv);
    if (diam) { pks.forEach((p, k) => p.classList.toggle('on', k % 7 === 3)); }
    else {
      const io = new IntersectionObserver((es) => es.forEach((e) => e.target.classList.toggle('on', e.isIntersecting)), { root: pv, rootMargin: '0px -47% 0px -47%' });
      pks.forEach((p) => io.observe(p));
    }
    pv.addEventListener('click', () => pv.classList.toggle('henti'));
  }

  // ---------- spanduk di bawah pembuka: berganti pada selang tetap, tombol berikutnya, dan geser di layar sentuh ----------
  const sp = $('#keping.sp28');
  if (sp) {
    const ss = $$('.sp', sp), fg = $$('.sp-f', sp), bs = $$('.sp-bar i', sp), nx = $('.sp-next', sp);
    let k = 0;
    const ke = (n) => {
      k = (n + ss.length) % ss.length;
      ss.forEach((x, i) => x.classList.toggle('on', i === k));
      fg.forEach((x, i) => x.classList.toggle('on', i === k));
      bs.forEach((x) => x.classList.remove('on'));
      void sp.offsetWidth; bs[k].classList.add('on');
    };
    // selang mengikuti garis kemajuan: saat garis penuh, kabar berganti; garis berhenti saat disentuh, difokus, atau di luar layar
    sp.addEventListener('animationend', (e) => { if (e.animationName === 'sp-isi') ke(k + 1); });
    nx.addEventListener('click', () => ke(k + 1));
    if (matchMedia('(hover:hover)').matches) {
      sp.addEventListener('mouseenter', () => sp.classList.add('henti'));
      sp.addEventListener('mouseleave', () => { if (!sp.querySelector(':focus-visible')) sp.classList.remove('henti'); });
    }
    sp.addEventListener('focusin', (e) => { if (e.target.matches(':focus-visible')) sp.classList.add('henti'); });
    sp.addEventListener('focusout', (e) => { if (!sp.contains(e.relatedTarget) && !sp.matches(':hover')) sp.classList.remove('henti'); });
    let x0 = null, y0 = 0;
    sp.addEventListener('touchstart', (e) => { x0 = e.touches[0].clientX; y0 = e.touches[0].clientY; sp.classList.add('henti'); }, { passive: true });
    sp.addEventListener('touchend', (e) => {
      sp.classList.remove('henti'); if (x0 === null) return;
      const dx = e.changedTouches[0].clientX - x0, dy = e.changedTouches[0].clientY - y0; x0 = null;
      if (Math.abs(dx) > 44 && Math.abs(dx) > 1.5 * Math.abs(dy)) ke(k + (dx < 0 ? 1 : -1));
    }, { passive: true });
    const lab = () => { nx.setAttribute('aria-label', en() ? nx.dataset.enLabel : 'Kabar berikutnya'); };
    lab(); document.addEventListener('gi-bahasa', lab);
  }

  // ---------- angka odometer: tiap digit bergulir ke tempatnya ----------
  function pasang(el) {
    if (el._teks) { el.textContent = fmt(el.dataset.n); return; }
    const s = fmt(el.dataset.n), jalan = el._sudah || diam;
    el.setAttribute('aria-label', s);
    el.innerHTML = '<span class="od' + (jalan ? ' jalan' : '') + '" aria-hidden="true">' + [...s].map((ch, k) => /\d/.test(ch)
      ? '<span class="od-k"><span style="--d:' + ch + ';transition-delay:' + (k * 70) + 'ms"><i>0</i><i>1</i><i>2</i><i>3</i><i>4</i><i>5</i><i>6</i><i>7</i><i>8</i><i>9</i></span></span>' : '<span>' + ch + '</span>').join('') + '</span>';
  }
  tulisAngka = pasang;
  const ioA = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { ioA.unobserve(e.target); e.target._sudah = true; const o = e.target.firstElementChild; if (o) requestAnimationFrame(() => o.classList.add('jalan')); setTimeout(() => { const el = e.target; el.textContent = fmt(el.dataset.n); el.removeAttribute('aria-label'); el._teks = true; }, 2200); } }), { threshold: .6 });
  angka.forEach((a) => { pasang(a); ioA.observe(a); });

  // ---------- jeda: kata menyala saat terlihat ----------
  const jd = $('#napas');
  if (jd) { ioJ.observe(jd); new IntersectionObserver((e, o) => { if (e[0].isIntersecting) { jd.classList.add('tampak'); o.disconnect(); } }, { threshold: .45 }).observe(jd); }

  // ---------- potensi: sorot berpindah, ketuk untuk memilih ----------
  const pr = $('#pt-row');
  if (pr) {
    const ks = $$('.pt-k', pr), sec = $('#potensi'), kal = $('#pt-kal'); let n = 2, t = null, lihat = false;
    ioJ.observe(sec);
    const tulis = () => { kal.textContent = root.lang === 'en' ? ks[n].dataset.en2 : ks[n].dataset.id; kal.classList.remove('ganti'); };
    const pilih = (k, geser) => {
      n = (k + ks.length) % ks.length;
      ks.forEach((b, i) => { b.classList.toggle('on', i === n); b.setAttribute('aria-pressed', String(i === n)); });
      kal.classList.add('ganti'); setTimeout(tulis, diam ? 0 : 300);
      if (geser && pr.scrollWidth > pr.clientWidth + 4) pr.scrollTo({ left: ks[n].offsetLeft + ks[n].offsetWidth / 2 - pr.clientWidth / 2, behavior: diam ? 'auto' : 'smooth' });
    };
    const atur = () => { clearInterval(t); t = null; if (!diam && lihat && !document.hidden) t = setInterval(() => pilih(n + 1, true), 3000); };
    ks.forEach((b, i) => { b.addEventListener('click', () => { pilih(i, true); atur(); }); b.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') { pilih(i); atur(); } }); });
    new IntersectionObserver((e) => { lihat = e[0].isIntersecting; atur(); }, { threshold: .3 }).observe(sec);
    document.addEventListener('visibilitychange', atur); document.addEventListener('gi-bahasa', tulis);
    pilih(n);
  }

  // ---------- disiplin: rincian memudar masuk di dalam kartu yang sama ----------
  $$('.dc-tb').forEach((b) => b.addEventListener('click', () => {
    const k = b.closest('.dc'), buka = !k.classList.contains('buka');
    $$('.dc.buka').forEach((x) => { x.classList.remove('buka'); $('.dc-tb', x).setAttribute('aria-expanded', 'false'); });
    k.classList.toggle('buka', buka); b.setAttribute('aria-expanded', String(buka));
  }));
  // baris disiplin di ponsel: garis penunjuk mengikuti kartu yang sedang tampil
  const rel = $('.dis27 .dcs'), grs = $$('.dc-bar i');
  if (rel && grs.length) {
    let tunggu = 0;
    const tanda = () => { tunggu = 0; const ks = $$('.dc', rel); if (rel.scrollWidth <= rel.clientWidth + 4 || !ks.length) return;
      const lg = ks.length > 1 ? ks[1].offsetLeft - ks[0].offsetLeft : 1, akhir = rel.scrollLeft >= rel.scrollWidth - rel.clientWidth - 6;
      const n = akhir ? ks.length - 1 : Math.max(0, Math.min(ks.length - 1, Math.round(rel.scrollLeft / lg)));
      grs.forEach((g, i) => g.classList.toggle('on', i === n)); };
    rel.addEventListener('scroll', () => { if (!tunggu) tunggu = requestAnimationFrame(tanda); }, { passive: true });
  }
  $$('a[data-fokus]').forEach((a) => a.addEventListener('click', (e) => { const f = document.getElementById(a.dataset.fokus); if (f) { e.preventDefault(); f.focus({ preventScroll: true }); f.scrollIntoView({ block: 'center', behavior: matchMedia('(prefers-reduced-motion:reduce)').matches ? 'auto' : 'smooth' }); } }));
  $$('.dis27 .dc').forEach((k) => k.addEventListener('touchstart', () => { $$('.dc.warna').forEach((x) => x !== k && x.classList.remove('warna')); k.classList.add('warna'); }, { passive: true }));

  // ---------- momen: foto terbuka dari tempatnya, lalu kembali ke sana ----------
  const mw = $('#mw'), fv = $('#fv'), td = $('#td');
  const HARI = window.GI_HARI || [];
  let fotoKini = null;
  const kotak = (el) => el.getBoundingClientRect();
  function terbang(dlg, dari, masuk) {
    if (diam || !dari || !dlg.animate) return null;
    const a = kotak(dari), b = kotak(dlg); if (!a.width || !b.width) return null;
    const s = Math.max(.08, a.width / b.width);
    const f = { transform: 'translate(' + (a.left + a.width / 2 - b.left - b.width / 2) + 'px,' + (a.top + a.height / 2 - b.top - b.height / 2) + 'px) scale(' + s + ')', opacity: .2 };
    const t = { transform: 'none', opacity: 1 };
    return dlg.animate(masuk ? [f, t] : [t, f], { duration: masuk ? 520 : 300, easing: masuk ? 'cubic-bezier(.16,1,.3,1)' : 'cubic-bezier(.5,0,.8,.4)', fill: 'both' });
  }
  function isiFoto() {
    if (!fotoKini) return; const h = HARI[fotoKini.h - 1] || []; const e = en();
    $('#fv-h').textContent = (e ? 'Day ' : 'Hari ') + fotoKini.h + ' · ' + (e ? h[3] : h[2]);
    $('#fv-d').textContent = e ? h[1] : h[0];
    $('#fv-fl').textContent = e ? 'Open this day\'s folder' : 'Buka folder hari ini';
    $('#fv-f').href = h[4] || '#';
    $('#fv-i').alt = (e ? 'Official Jabar Open 2026 photo, day ' : 'Foto resmi Jabar Open 2026, hari ') + fotoKini.h;
  }
  function tutup(dlg) {
    if (!dlg.open) return;
    const a = terbang(dlg, dlg._asal && document.contains(dlg._asal) ? dlg._asal : null, false);
    const selesai = () => { if (a) a.cancel(); dlg.close(); };
    if (a) a.onfinish = selesai; else selesai();
  }
  function buka(dlg, dari) {
    dlg._asal = dari; dlg.showModal(); const a = terbang(dlg, dari, true); if (a) a.onfinish = () => a.cancel();
  }
  const tf = $('#td-f'), tm = $('#td-m');
  function bukaTurun(dari, ref) {
    if (!td) return; tm.className = 'p-msg'; tm.textContent = '';
    if (ref) tf.elements.photo.value = ref;
    buka(td, dari);
  }
  if (mw && fv) {
    mw.addEventListener('click', (ev) => {
      const b = ev.target.closest('.mf'); if (!b) return;
      const im = $('img', b), besar = $('#fv-i');
      fotoKini = { f: b.dataset.f, h: +b.dataset.h };
      besar.width = im.naturalWidth || im.width; besar.height = im.naturalHeight || im.height;
      besar.src = im.currentSrc || im.src; isiFoto();
      const penuh = new Image(); const id = fotoKini.f;
      penuh.onload = () => { if (fotoKini && fotoKini.f === id) { besar.width = penuh.naturalWidth; besar.height = penuh.naturalHeight; besar.src = penuh.src; } };
      penuh.src = 'baru/assets/img/gi/momen/m' + id + '.webp';
      mw.classList.add('henti'); buka(fv, b);
    });
    fv.addEventListener('close', () => { mw.classList.remove('henti'); });
    $('#fv-x').addEventListener('click', () => {
      const ref = fotoKini ? ((en() ? 'Day ' : 'Hari ') + fotoKini.h + ', foto ' + fotoKini.f) : '';
      const dari = fv._asal; fv.close(); bukaTurun(dari, ref);
    });
    // sentuhan: dinding berhenti selama jari menahan, jalan lagi setelah dilepas
    mw.addEventListener('touchstart', () => mw.classList.add('henti'), { passive: true });
    mw.addEventListener('touchend', () => setTimeout(() => { if (!fv.open) mw.classList.remove('henti'); }, 1200), { passive: true });
  }
  [fv, td, $('#ts')].forEach((d) => {
    if (!d) return;
    d.addEventListener('click', (ev) => { if (ev.target === d || ev.target.closest('[data-tutup]')) tutup(d); });
    d.addEventListener('cancel', (ev) => { ev.preventDefault(); tutup(d); });
  });

  // ---------- arsip: kartu melebar dari tempatnya dan kembali ke sana; kartu lain bergeser halus, tidak melompat ----------
  (() => {
    const wadah = $('.ar-lipat'); if (!wadah) return;
    const ks = $$(':scope > .ar-d', wadah);
    const E = 'cubic-bezier(.16,1,.3,1)', MS = 520;
    const kotak = () => ks.map((d) => d.getBoundingClientRect());
    const anak = (d) => [...d.children].filter((c) => c.tagName !== 'SUMMARY');
    const bersih = (d) => { ['height', 'width', 'justifySelf', 'zIndex', 'position'].forEach((k) => { d.style[k] = ''; }); anak(d).forEach((c) => { c.style.width = ''; c.style.maxWidth = ''; }); };
    const geserLain = (F, T) => { const L = kotak(); ks.forEach((d, i) => { if (d === T) return; const dx = F[i].left - L[i].left, dy = F[i].top - L[i].top; if (Math.abs(dx) > 1 || Math.abs(dy) > 1) d.animate({ transform: ['translate(' + dx + 'px,' + dy + 'px)', 'none'] }, { duration: MS, easing: E }); }); return L; };
    ks.forEach((T, i) => {
      const sum = $(':scope > summary', T);
      sum.addEventListener('click', (ev) => {
        ev.preventDefault();
        if (T._gerak) return;                                   // satu gerak selesai dulu
        const buka = !T.open;
        if (diam || typeof T.animate !== 'function') { T.open = buka; return; }
        const F = kotak(), tepi = T.offsetHeight - T.clientHeight;
        let keH, keW;
        if (buka) {
          T.open = true;
          keH = T.offsetHeight; keW = T.offsetWidth;
          anak(T).forEach((c) => { c.style.width = c.offsetWidth + 'px'; c.style.maxWidth = 'none'; });
        } else {
          anak(T).forEach((c) => { c.style.width = c.offsetWidth + 'px'; c.style.maxWidth = 'none'; });
          T.classList.add('menutup');
          keW = T.offsetWidth; keH = sum.offsetHeight + tepi;
        }
        T.style.height = F[i].height + 'px';
        const L = geserLain(F, T);
        const kanan = buka ? F[i].left > L[i].left + 1 : L[i].left > F[i].left + 1;
        T.style.justifySelf = kanan ? 'end' : 'start'; T.style.position = 'relative'; T.style.zIndex = '2';
        const dx = kanan ? F[i].right - L[i].right : F[i].left - L[i].left, dy = F[i].top - L[i].top;
        const a = T.animate({ width: [F[i].width + 'px', keW + 'px'], height: [F[i].height + 'px', keH + 'px'], transform: ['translate(' + dx + 'px,' + dy + 'px)', 'none'] }, { duration: MS, easing: E });
        const pudar = anak(T).map((c) => c.animate(buka ? { opacity: [0, 1], transform: ['translateY(-8px)', 'none'] } : { opacity: [1, 0] }, { duration: buka ? 420 : 200, delay: buka ? 110 : 0, easing: 'ease-out', fill: 'both' }));
        T._gerak = a;
        a.onfinish = a.oncancel = () => { T._gerak = null; if (!buka) T.open = false; T.classList.remove('menutup'); bersih(T); pudar.forEach((x) => x.cancel()); };
      });
    });
  })();

  // ---------- permintaan menurunkan foto ----------
  // tautan surel siap kirim; tombol di penampil foto tetap membuka formulir
  const suratTurun = () => $$('a[data-turun]').forEach((a) => { a.href = en() ? a.dataset.hrefEn : a.dataset.hrefId; });
  suratTurun(); document.addEventListener('gi-bahasa', suratTurun);
  // Di komputer tautan surel sering tidak membuka apa pun (tidak ada aplikasi email). Di sana tautan membuka jendela kecil:
  // tulis di Gmail, buka aplikasi email, atau salin pesannya. Di ponsel tautan tetap langsung membuka aplikasi email.
  const ts = $('#ts');
  if (ts) {
    const urai = (href) => { const m = /^mailto:([^?]*)\?subject=([^&]*)&body=(.*)$/.exec(href) || []; return { ke: decodeURIComponent(m[1] || ''), judul: decodeURIComponent(m[2] || ''), isi: decodeURIComponent(m[3] || '') }; };
    const aman = (x) => x.replace(/[&<>]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]));
    const isiTs = () => {
      const a = $('a[data-turun]'); if (!a) return; const u = urai(a.href);
      $('#ts-a').textContent = u.ke;
      $('#ts-isi').innerHTML = aman(u.isi).replace(/\([^()a-z]*[A-Z][^()a-z]*\)/g, '<b>$&</b>');
      $('#ts-app').href = a.href;
      $('#ts-gmail').href = 'https://mail.google.com/mail/?view=cm&fs=1&to=' + encodeURIComponent(u.ke) + '&su=' + encodeURIComponent(u.judul) + '&body=' + encodeURIComponent(u.isi);
      ts._teks = u.isi; ts._ke = u.ke; ts._judul = u.judul;
    };
    document.addEventListener('gi-bahasa', () => { if (ts.open) isiTs(); });
    $$('a[data-turun]').forEach((a) => a.addEventListener('click', (ev) => {
      if (!matchMedia('(hover:hover) and (pointer:fine)').matches) return;   // layar sentuh: langsung aplikasi email
      ev.preventDefault(); isiTs(); buka(ts, a);
    }));
    const sl = $('#ts-salin');
    sl.addEventListener('click', async () => {
      const teks = (en() ? 'To: ' : 'Kepada: ') + ts._ke + '\n' + (en() ? 'Subject: ' : 'Judul: ') + ts._judul + '\n\n' + ts._teks;
      let ok = false;
      try { await navigator.clipboard.writeText(teks); ok = true; } catch (e) {
        const t = document.createElement('textarea'); t.value = teks; t.style.position = 'fixed'; t.style.opacity = '0'; ts.appendChild(t); t.select();
        try { ok = document.execCommand('copy'); } catch (x) {} t.remove();
      }
      if (!ok) { const r = document.createRange(); r.selectNodeContents($('#ts-isi')); const g = getSelection(); g.removeAllRanges(); g.addRange(r); return; }
      const lama = sl.textContent; sl.textContent = en() ? sl.dataset.salinEn : sl.dataset.salin; sl.classList.add('ok');
      setTimeout(() => { sl.textContent = en() ? sl.dataset.en : sl.dataset.idn || lama; sl.classList.remove('ok'); }, 2200);
    });
  }
  $$('button[data-turun]').forEach((b) => b.addEventListener('click', () => bukaTurun(b, '')));
  const bh = $('#bh');
  if (bh) {
    const bp = $('.bh-plus', bh);
    const atur = (o) => { bh.classList.toggle('buka', o); bp.setAttribute('aria-expanded', String(o)); };
    bp.addEventListener('click', () => atur(!bh.classList.contains('buka')));
    // ketuk di luar atau Escape menutup kembali
    document.addEventListener('click', (e) => { if (bh.classList.contains('buka') && !bh.contains(e.target)) atur(false); });
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && bh.classList.contains('buka')) { atur(false); bp.focus(); } });
    const lab = () => bp.setAttribute('aria-label', en() ? bp.dataset.enLabel : 'Pilih per hari'); lab(); document.addEventListener('gi-bahasa', lab);
  }
  if (tf) {
    const P = {
      id: { req: 'Mohon isi nama, nomor WhatsApp, dan foto yang dimaksud.', net: 'Belum terkirim. Periksa sambungan internet lalu coba lagi.', ok: 'Permintaan diterima. Kami periksa dan kabari lewat WhatsApp.' },
      en: { req: 'Please fill in your name, WhatsApp number and which photo.', net: 'Not sent. Check your connection and try again.', ok: 'Request received. We will check it and reply on WhatsApp.' } };
    tf.addEventListener('submit', async (ev) => {
      ev.preventDefault(); const t = P[en() ? 'en' : 'id'];
      const f = Object.fromEntries(new FormData(tf).entries()); let bad = false;
      ['name', 'phone', 'photo'].forEach((k) => {
        const miss = k === 'phone' ? String(f[k] || '').replace(/[^0-9]/g, '').length < 9 : String(f[k] || '').trim().length < 2;
        tf.elements[k].closest('.p-f').classList.toggle('bad', miss); if (miss) bad = true;
      });
      if (bad) { tm.className = 'p-msg bad'; tm.textContent = t.req; return; }
      const btn = $('button[type=submit]', tf); btn.disabled = true; tm.className = 'p-msg'; tm.textContent = '';
      try {
        const C = window.JO_CONFIG;
        const r = await fetch(C.supabaseUrl + '/rest/v1/rpc/public_photo_takedown', { method: 'POST',
          headers: { apikey: C.supabaseKey, Authorization: 'Bearer ' + C.supabaseKey, 'Content-Type': 'application/json' },
          body: JSON.stringify({ p: Object.assign({}, f, { lang: en() ? 'en' : 'id' }) }) });
        const j = await r.json().catch(() => ({}));
        if (!r.ok) throw new Error(j && j.hint ? j.hint : t.net);
        tf.reset(); tm.className = 'p-msg ok'; tm.textContent = t.ok;
      } catch (err) { tm.className = 'p-msg bad'; tm.textContent = err && err.message && !/fetch|network/i.test(err.message) ? err.message : t.net; }
      finally { btn.disabled = false; }
    });
    $$('input,textarea', tf).forEach((el) => el.addEventListener('input', () => el.closest('.p-f') && el.closest('.p-f').classList.remove('bad')));
  }

  // ---------- kartu Formasi: satu keping menyala bergantian ----------
  const fk = $$('.iv-f .kp');
  if (fk.length) {
    let t = null, n = 6, lihat = false; const kartu = $('.iv-f');
    fk[n].classList.add('on');
    const atur = () => { clearInterval(t); t = null; if (!diam && lihat && !document.hidden) t = setInterval(() => { fk[n].classList.remove('on'); n = (n + 1) % fk.length; fk[n].classList.add('on'); }, 1100); };
    new IntersectionObserver((e) => { lihat = e[0].isIntersecting; atur(); }).observe(kartu);
    document.addEventListener('visibilitychange', atur);
  }

  // ---------- terima kasih: data nama dimuat saat bagian ini mendekat ----------
  // daftar nama per huruf dibuat belakangan oleh terima-kasih.js: tiap lipatannya ikut buka-tutup halus
  { const lt = $('#letters'); if (lt && window.GIGerak && window.MutationObserver) new MutationObserver(() => window.GIGerak.semuaRinci(lt)).observe(lt, { childList: true }); }
  const tk = $('#terima-kasih'); let tkMuat = false;
  function muatTK() {
    if (tkMuat) return; tkMuat = true;
    const a = document.createElement('script'); a.src = 'assets/js/terima-kasih-data.js?v=3012a';
    a.onload = () => { const b = document.createElement('script'); b.src = 'baru/assets/js/terima-kasih.js?v=3112b'; document.body.appendChild(b); };
    document.body.appendChild(a);
  }
  // Dimuat hanya setelah gulir berhenti di dekat bagian ini. Kalau dimuat saat halaman sedang digulir otomatis
  // melewatinya (misalnya menuju Mitra), membangun seribu lebih nama membuat gulir tersendat.
  if (tk) {
    let dekat = false, tTK = 0;
    const coba = () => { clearTimeout(tTK); if (dekat && !tkMuat) tTK = setTimeout(() => { if (dekat) { io.disconnect(); removeEventListener('scroll', coba); muatTK(); } }, 260); };
    const io = new IntersectionObserver((e) => { dekat = e[0].isIntersecting; coba(); }, { rootMargin: '900px 0px' });
    io.observe(tk); addEventListener('scroll', coba, { passive: true });
  }
  if (location.hash === '#terima-kasih') muatTK();
  addEventListener('hashchange', () => { if (location.hash === '#terima-kasih') muatTK(); });

  // ---------- foto berita: cadangan bila foto media asal tidak termuat; berwarna saat disentuh ----------
  $$('.bf').forEach((f) => {
    const im = $('img', f); if (!im) return; const rusak = () => f.classList.add('rusak');
    if (im.complete && !im.naturalWidth) rusak(); else im.addEventListener('error', rusak);
    f.closest('a').addEventListener('touchstart', () => f.classList.add('warna'), { passive: true });
  });

  // ---------- menu lipat: tutup setelah memilih ----------
  const links = $('#nav-links'), burger = $('.burger');
  if (links && burger) links.addEventListener('click', (e) => { if (e.target.closest('a')) { links.classList.remove('open'); burger.setAttribute('aria-expanded', 'false'); } });

  new MutationObserver(isiFoto).observe(root, { attributes: true, attributeFilter: ['lang'] });
  bahasa();
})();
