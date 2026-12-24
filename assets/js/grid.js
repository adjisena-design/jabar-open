/* "Grid foto" untuk Instagram Story (Add Yours) di hasil.html, satu mekanisme dengan kartu.js.
   Foto dipilih dari perangkat pengunjung (mis. hasil unduhan folder Dokumentasi), diolah di perangkat itu, tidak diunggah. */
(function () {
  const JO = window.JO, t = JO.t, esc = JO.esc, U = window.JO_KARTU.util, { font, fit, rr, star, lines, load, TH, ORD } = U;
  const PROMPT = 'Momen Jabar Open 2026-ku';
  JO.addDict({
    g_title: ['Grid foto', 'Photo grid'], g_add: ['Pilih foto', 'Choose photos'], g_more: ['Tambah foto', 'Add photos'], g_n: ['{a} dari {b} foto', '{a} of {b} photos'],
    g_size: ['Ukuran grid', 'Grid size'], g_card: ['Sertakan medali dan nama', 'Include medals and name'], g_mix: ['Acak susunan', 'Shuffle'], g_del: ['Hapus foto', 'Remove photo'], g_rep: ['Ganti foto', 'Replace photo'],
    g_s1: ['Cari foto atletmu di folder Dokumentasi, lalu unduh.', 'Find your athlete in the Documentation folders and download the photos.'], g_day: ['Hari {n}', 'Day {n}'],
    g_s2: ['Pilih semua fotonya sekaligus di sini.', 'Choose all of the photos here at once.'],
    g_s3: ['Bagikan ke Cerita Instagram, lalu buka menu stiker dan pilih Add Yours dengan judul ini:', 'Share to your Instagram Story, then open the sticker menu and choose Add Yours with this prompt:'],
    g_copy: ['Salin', 'Copy'], g_copied: ['Tersalin', 'Copied'], g_busy: ['Menyiapkan foto {a} dari {b}', 'Preparing photo {a} of {b}'], g_bad: ['{n} foto tidak bisa dibuka (pakai JPG atau PNG).', '{n} photos could not be opened (use JPG or PNG).'],
    g_full: ['Grid penuh, {n} foto tidak dimasukkan.', 'The grid is full, {n} photos were left out.'], g_tap: ['Ketuk satu foto untuk mengatur, mengganti, atau menghapusnya.', 'Tap a photo to adjust, replace or remove it.'], g_adj: ['Geser foto di grid untuk mengatur posisinya.', 'Drag the photo in the grid to reposition it.'],
    g_local: ['Foto diolah di perangkat ini dan tidak diunggah ke situs.', 'Photos are processed on this device and not uploaded to the website.'],
    g_moment: ['Momen', 'Moments at'], g_cell: ['Kotak foto {n}', 'Photo slot {n}'], g_prev: ['Pratinjau grid foto {n}', 'Preview of the photo grid for {n}'],
  });
  const DRIVE = 'https://drive.google.com/drive/folders/', ART = [[1, '1ZrS1iZfzWGyq2ehlcl8ol5ebe5yr6tUK'], [2, '1FDoPKLZX_IYBLP_DO2tAHhIWxTgMueqT'], [3, '1_58MxMt43vnxB2BzSeQTCcf42npWLW0Q']];
  const FOLD = { MAG: ART, WAG: ART, RG: [[4, '1s3XRt2CU1rjlqVFSTEFxDJWVK9fCKb5P'], [5, '14U5VeIc8BnYSBbhRZiEheu9zyj2PyQv5']], AER: [[6, '1BKYJ3EwSatIz1eI-0-lizTt9rmr8rFPz']] };
  const W = 1080, H = 1920, G = { x: 54, y: 372, w: 972, h: 1210, gap: 14 }, keep = new Map();
  let theme = 'navy';
  const cap = (n, card) => (card ? { 2: 3, 3: 5, 4: 12 }[n] : n * n);
  function cells(n, card) {   // kotak foto + kotak medali (2x2 di tengah untuk 4x4, pojok untuk 3x3, satu kotak untuk 2x2)
    const w = (G.w - (n - 1) * G.gap) / n, h = (G.h - (n - 1) * G.gap) / n, at = n === 4 ? 1 : 0, sp = n === 2 ? 1 : 2, L = [];
    for (let r = 0; r < n; r++) for (let c = 0; c < n; c++) if (!card || !(c >= at && c < at + sp && r >= at && r < at + sp)) L.push({ x: G.x + c * (w + G.gap), y: G.y + r * (h + G.gap), w, h });
    return { L, card: card ? { x: G.x + at * (w + G.gap), y: G.y + at * (h + G.gap), w: sp * w + (sp - 1) * G.gap, h: sp * h + (sp - 1) * G.gap } : null };
  }
  function html(d) {
    const f = [...new Map(d.discs.flatMap((k) => FOLD[k] || [])).entries()], share = U.canShare();
    return `<div class="kt"><h2>${esc(t('g_title'))}</h2>${U.modes('grid')}
      <div class="kt-g"><div class="kt-pv"><canvas width="${W}" height="${H}" role="img" aria-label="${esc(t('g_prev', { n: d.name }))}"></canvas><div class="gr-ov"></div></div>
      <div class="kt-c">
        <ol class="gr-st"><li><p>${esc(t('g_s1'))}</p><div class="gr-f">${f.map(([n, id]) => `<a href="${DRIVE}${id}" target="_blank" rel="noopener">${esc(t('g_day', { n }))}</a>`).join('')}</div></li>
          <li><p>${esc(t('g_s2'))}</p><label class="btn btn-primary kt-file"><input type="file" accept="image/*" multiple data-gf><span data-gfl></span></label></li>
          <li><p>${esc(t('g_s3'))}</p><div class="gr-p"><b>${PROMPT}</b><button type="button" data-gcopy>${esc(t('g_copy'))}</button></div></li></ol>
        <div class="gr-one" hidden><label class="kt-z"><span>${esc(t('k_zoom'))}</span><input type="range" min="1" max="3" step="0.01" value="1"></label><div class="kt-ph"><label class="btn btn-ghost kt-file"><input type="file" accept="image/*" data-gr><span>${esc(t('g_rep'))}</span></label><button type="button" class="btn btn-ghost" data-gdel>${esc(t('g_del'))}</button></div></div>
        <p class="tiny muted" data-gnote role="status"></p>
        <div class="gr-n" role="radiogroup" aria-label="${esc(t('g_size'))}">${[2, 3, 4].map((n) => `<label><input type="radio" name="gsz" value="${n}">${n} × ${n}</label>`).join('')}</div>
        <div class="kt-st" role="radiogroup" aria-label="${esc(t('k_style'))}">${Object.keys(TH).map((k) => `<label><input type="radio" name="gth" value="${k}" ${k === theme ? 'checked' : ''}><i style="background:linear-gradient(135deg,${TH[k].bg2},${TH[k].bg})"></i>${esc(t('k_' + k))}</label>`).join('')}</div>
        <div class="gr-x"><label class="gr-ck"><input type="checkbox" data-gcard>${esc(t('g_card'))}</label><button type="button" data-gmix>${esc(t('g_mix'))}</button></div>
        <p class="tiny muted">${esc(t('g_local'))}</p>
        <div class="kt-go">${share ? `<button type="button" class="btn btn-primary" data-kshare disabled>${esc(t('k_share'))}</button>` : ''}<button type="button" class="btn ${share ? 'btn-ghost' : 'btn-primary'}" data-ksave disabled>${esc(t('k_save'))}</button></div>
        <p class="tiny muted" data-khint role="status"></p></div></div></div>`;
  }

  function mount(root, d) {
    const el = root.querySelector('.kt'), $ = (s) => el.querySelector(s), cv = $('canvas'), g = cv.getContext('2d'), ov = $('.gr-ov');
    const S = keep.get(d.id) || { ph: [], n: 4, card: true, manual: false }; keep.set(d.id, S);
    let sel = -1, seq = 0, tm = null, blob = null, busy = false; const alive = () => document.contains(cv), note = (s) => { $('[data-gnote]').textContent = s; };
    const lay = () => cells(S.n, S.card), trans = (p, c) => { const k = Math.max(c.w / p.c.width, c.h / p.c.height) * p.z; return { w: p.c.width * k, h: p.c.height * k }; };
    const ready = (on) => el.querySelectorAll('[data-kshare],[data-ksave]').forEach((b) => { b.disabled = !on; });
    function ui() {
      const L = lay().L, m = cap(S.n, S.card), n = Math.min(S.ph.length, m); if (sel >= n) sel = -1;
      $('[data-gfl]').textContent = t(S.ph.length ? 'g_more' : 'g_add'); el.querySelectorAll('[name=gsz]').forEach((r) => { r.checked = +r.value === S.n; }); $('[data-gcard]').checked = S.card; $('[data-gmix]').hidden = n < 2;
      ov.innerHTML = L.map((c, i) => { const st = `left:${c.x / W * 100}%;top:${c.y / H * 100}%;width:${c.w / W * 100}%;height:${c.h / H * 100}%`; return i < n ? `<button type="button" class="gr-c${i === sel ? ' on' : ''}" data-i="${i}" aria-pressed="${i === sel}" aria-label="${esc(t('g_cell', { n: i + 1 }))}" style="${st}"></button>` : `<label class="gr-c is-e" style="${st}"><input type="file" accept="image/*" multiple data-gf aria-label="${esc(t('g_cell', { n: i + 1 }))}"><span aria-hidden="true">+</span></label>`; }).join('');
      $('.gr-one').hidden = sel < 0; if (sel >= 0) $('.gr-one input[type=range]').value = S.ph[sel].z;
      if (!busy) note(n ? `${t('g_n', { a: n, b: m })}. ${t(sel < 0 ? 'g_tap' : 'g_adj')}` : '');
    }
    async function draw() {
      const n = ++seq, th = TH[theme], A = 'assets/img/', best = ORD.find((m) => d.count[m]); blob = null; ready(false); clearTimeout(tm);
      const [bs, pop, lg, med, kl] = await Promise.all([load(`${A}deco/${th.star[0]}.webp`), load(`${A}deco/${th.pop}.webp`), load(`${A}brand/${th.logo}`), best ? load(`${A}medali-${best}-besar.webp`) : null, d.logo ? load(d.logo) : null, document.fonts ? Promise.all(['500 30px ', '700 30px ', '850 30px '].map((f) => document.fonts.load(f + U.F))).catch(() => 0) : 0]);
      if (n !== seq || !alive()) return; paint(g, d, S, th, { bs, pop, lg, med, kl }, lay(), trans);
      if (S.ph.length && !busy) tm = setTimeout(() => cv.toBlob((b) => { if (n === seq && b) { blob = new File([b], U.fname(d.name, 'grid'), { type: 'image/jpeg' }); ready(true); } }, 'image/jpeg', .93), 180);
    }
    const refresh = () => { ui(); draw(); };
    async function read(files) {
      const ok = []; let bad = 0; busy = true;
      for (let i = 0; i < files.length; i++) { note(t('g_busy', { a: i + 1, b: files.length })); const c = await U.fromBlob(files[i], 1100); if (!alive()) break; if (c) ok.push({ c, z: 1, ox: .5, oy: .32 }); else bad++; }
      busy = false; return { ok, bad };
    }
    async function add(files) {
      if (busy || !files.length) return; files = [...files]; const room = S.manual ? cap(S.n, S.card) : cap(4, S.card), take = files.slice(0, Math.max(0, room - S.ph.length)), left = files.length - take.length;
      const { ok, bad } = await read(take); S.ph.push(...ok);
      if (!S.manual) S.n = [2, 3, 4].find((n) => cap(n, S.card) >= S.ph.length) || 4;
      if (!alive()) return; sel = -1; refresh(); const x = [bad ? t('g_bad', { n: bad }) : '', left ? t('g_full', { n: left }) : ''].filter(Boolean).join(' '); if (x) note(x);
    }
    el.addEventListener('change', async (e) => {
      const x = e.target;
      if (x.matches('[data-gf]')) { const f = [...x.files]; x.value = ''; add(f); } else if (x.matches('[data-gr]')) { const f = [...x.files], i = sel; x.value = ''; if (!f.length || busy) return; const { ok, bad } = await read(f); if (ok[0] && S.ph[i]) S.ph[i] = ok[0]; if (alive()) { refresh(); if (bad) note(t('g_bad', { n: bad })); } } else if (x.name === 'gsz') { S.n = +x.value; S.manual = true; sel = -1; refresh(); } else if (x.name === 'gth') { theme = x.value; draw(); } else if (x.matches('[data-gcard]')) { S.card = x.checked; if (!S.manual) S.n = [2, 3, 4].find((n) => S.ph.length && cap(n, S.card) >= S.ph.length) || 4; sel = -1; refresh(); }
    });
    $('.gr-one input[type=range]').addEventListener('input', (e) => { if (S.ph[sel]) { S.ph[sel].z = +e.target.value; draw(); } });
    $('[data-gdel]').onclick = () => { S.ph.splice(sel, 1); sel = -1; refresh(); };
    $('[data-gmix]').onclick = () => { const a = S.ph; for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } sel = -1; refresh(); };
    $('[data-gcopy]').onclick = async (e) => { const b = e.currentTarget; try { await navigator.clipboard.writeText(PROMPT); b.textContent = t('g_copied'); setTimeout(() => { b.textContent = t('g_copy'); }, 2000); } catch (x) { const r = document.createRange(); r.selectNodeContents(b.previousElementSibling); const s = getSelection(); s.removeAllRanges(); s.addRange(r); } };
    let p0 = null, moved = false;
    ov.addEventListener('pointerdown', (e) => { const b = e.target.closest('[data-i]'); moved = false; if (!b || +b.dataset.i !== sel) return; b.setPointerCapture(e.pointerId); const q = S.ph[sel]; p0 = { x: e.clientX, y: e.clientY, ox: q.ox, oy: q.oy }; });
    ov.addEventListener('pointermove', (e) => { if (!p0 || !S.ph[sel]) return; const c = lay().L[sel], q = S.ph[sel], T = trans(q, c), k = W / cv.getBoundingClientRect().width, fx = T.w - c.w, fy = T.h - c.h, cl = (v) => Math.min(1, Math.max(0, v)), dx = (e.clientX - p0.x) * k, dy = (e.clientY - p0.y) * k; if (Math.abs(dx) + Math.abs(dy) > 12) moved = true; if (fx > 1) q.ox = cl(p0.ox - dx / fx); if (fy > 1) q.oy = cl(p0.oy - dy / fy); draw(); });
    ['pointerup', 'pointercancel'].forEach((k) => ov.addEventListener(k, () => { p0 = null; }));
    ov.addEventListener('click', (e) => { const b = e.target.closest('[data-i]'); if (!b || moved) return; const i = +b.dataset.i; sel = sel === i ? -1 : i; ui(); const f = ov.querySelector(`[data-i="${i}"]`); if (f) f.focus({ preventScroll: true }); });
    U.actions(el, cv, () => blob, () => { ov.hidden = true; }, () => { ov.hidden = false; });
    refresh();
  }

  function paint(g, d, S, th, I, Y, trans) {
    g.clearRect(0, 0, W, H); g.textAlign = 'left'; g.textBaseline = 'alphabetic';
    const bg = g.createLinearGradient(0, 0, W * .6, H); bg.addColorStop(0, th.bg2); bg.addColorStop(.62, th.bg); g.fillStyle = bg; g.fillRect(0, 0, W, H);
    star(g, I.bs, 1000, 210, 900, th.star[1], .12); star(g, I.bs, 70, 1800, 760, th.star[1], .3);
    let lw = 0; if (I.lg) { const h = 112; lw = h * I.lg.naturalWidth / I.lg.naturalHeight; g.drawImage(I.lg, G.x + G.w - lw, 226, lw, h); }
    font(g, 500, 44, -1); g.fillStyle = th.mu; g.fillText(t('g_moment'), G.x, 264); font(g, 850, 74, -2.4); g.fillStyle = th.tx; g.fillText('Jabar Open 2026', G.x, 334, G.w - lw - 40);
    Y.L.forEach((c, i) => {
      const p = S.ph[i], R = S.n === 4 ? 20 : 28; g.save(); rr(g, c.x, c.y, c.w, c.h, R); g.clip();
      if (p) { const T = trans(p, c); g.imageSmoothingQuality = 'high'; g.drawImage(p.c, c.x - (T.w - c.w) * p.ox, c.y - (T.h - c.h) * p.oy, T.w, T.h); } else { g.fillStyle = th.ph; g.fillRect(c.x, c.y, c.w, c.h); star(g, I.pop, c.x + c.w / 2, c.y + c.h / 2, Math.min(c.w, c.h) * .95, .22, i * .35); }
      g.restore();
    });
    if (Y.card) tile(g, d, th, I, Y.card, S.n === 4 ? 20 : 28);
    font(g, 700, 32, -.3); g.fillStyle = th.tx; g.fillText('gimnastikjabaropen2026.com', G.x, 1810); g.textAlign = 'right'; g.fillStyle = th.ac; g.fillText('@gimnastikjabar', G.x + G.w, 1810); g.textAlign = 'left';
  }
  function tile(g, d, th, I, c, R) {   // kartu medali ringkas, ukuran dasar 480x598
    const k = c.w / 480, h = c.h / k, inv = th === TH.terang ? { bg: '#13284a', tx: '#fff', mu: '#b9c7e4', ac: '#f0d48a' } : { bg: '#ffffff', tx: '#13244a', mu: '#52648a', ac: '#b3301e' };
    g.save(); rr(g, c.x, c.y, c.w, c.h, R); g.clip(); g.translate(c.x, c.y); g.scale(k, k); g.fillStyle = inv.bg; g.fillRect(0, 0, 480, h);
    const best = ORD.find((m) => d.count[m]), M = 32; star(g, I.pop, 430, 60, 330, .22, .2);
    if (best && I.med) { const mw = 214, mh = mw * I.med.naturalHeight / I.med.naturalWidth; U.ribbon(g, M + mw / 2, mw * .31, 62); g.drawImage(I.med, M, 52, mw, mh); }
    const cs = ORD.filter((m) => d.count[m]); let y = cs.length === 1 ? 200 : cs.length === 2 ? 158 : 128;
    if (cs.length === 1) { font(g, 850, 150, -6); g.fillStyle = inv.ac; g.fillText(String(d.count[cs[0]]), 280, y); font(g, 750, 34, -.6); g.fillStyle = inv.tx; g.fillText(d.medali(t('medal_' + cs[0])), 280, y + 48, 176); } else cs.forEach((m, i) => { font(g, 850, 66, -2); g.fillStyle = i ? inv.tx : inv.ac; g.fillText(String(d.count[m]), 274, y); font(g, 700, 31, -.5); g.fillStyle = inv.tx; g.fillText(t('medal_' + m), 324, y - 3); y += 70; });
    if (!cs.length) { star(g, I.pop, 130, 150, 180, 1, .1); font(g, 500, 30); g.fillStyle = inv.mu; if (d.rank) { g.fillText(t('k_rank'), 260, 112); font(g, 850, 120, -5); g.fillStyle = inv.ac; g.fillText(String(d.rank.r), 256, 214); } else { g.fillText(t('k_part'), 240, 140, 220); font(g, 850, 40, -1.4); g.fillStyle = inv.tx; g.fillText('Jabar Open', 240, 186, 220); } }
    const nm = lines(g, d.name, 480 - 2 * M, .62), lh = nm.s * .99; y = h - 122 - (nm.L.length - 1) * lh; font(g, 850, nm.s, -nm.s * .03); g.fillStyle = inv.tx; nm.L.forEach((s) => { g.fillText(s, M, y); y += lh; });
    let x = M; const by = h - 88; if (I.kl) { g.save(); g.fillStyle = '#fff'; rr(g, M, by, 54, 54, 12); g.fill(); g.clip(); g.drawImage(I.kl, M + 3, by + 3, 48, 48); g.restore(); x += 66; }
    font(g, 700, 25, -.3); g.fillStyle = inv.tx; g.fillText(fit(g, d.club, 480 - M - x), x, by + 22); font(g, 500, 22); g.fillStyle = inv.mu; g.fillText(fit(g, d.sub, 480 - M - x), x, by + 50); g.restore();
  }
  window.JO_GRID = { html, mount };
})();
