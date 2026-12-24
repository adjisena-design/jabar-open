/* Kartu "Bagikan ke Instagram" di profil atlet (hasil.html). Gambar 1080x1920 dibuat di perangkat pengunjung.
   Foto atlet di bawah 10 tahun tidak diambil dari situs (pernyataan persetujuan pendaftaran);
   keluarga bisa menambahkan foto dari ponselnya sendiri. Foto itu tidak pernah diunggah. */
(function () {
  const JO = window.JO, t = JO.t, esc = JO.esc;
  JO.addDict({
    k_open: ['Bagikan ke Instagram', 'Share to Instagram'], k_open_s: ['Buat kartu prestasi', 'Make an achievement card'],
    k_title: ['Kartu prestasi', 'Achievement card'], k_style: ['Warna', 'Colour'],
    k_navy: ['Navy', 'Navy'], k_bara: ['Merah', 'Red'], k_terang: ['Terang', 'Light'],
    k_add: ['Tambah foto', 'Add a photo'], k_change: ['Ganti foto', 'Change photo'], k_reset: ['Pakai pas foto', 'Use ID photo'],
    k_zoom: ['Perbesar foto', 'Zoom photo'], k_drag: ['Geser foto di kartu untuk mengatur posisinya.', 'Drag the photo on the card to reposition it.'],
    k_local: ['Foto yang Anda pilih hanya dipakai di perangkat ini dan tidak diunggah ke situs.', 'The photo you choose stays on this device and is not uploaded to the website.'],
    k_u10: ['Sesuai pernyataan persetujuan saat pendaftaran, situs tidak menampilkan foto atlet di bawah 10 tahun. Tambahkan foto dari ponsel Anda.', 'As stated in the registration consent, the website does not show photos of athletes under 10. Add one from your phone.'],
    k_share: ['Bagikan', 'Share'], k_save: ['Simpan gambar', 'Save image'], k_hint: ['Setelah menekan Bagikan, pilih Instagram, lalu Cerita.', 'After tapping Share, choose Instagram, then Story.'],
    k_hint_save: ['Simpan gambar, lalu unggah sebagai Cerita di Instagram.', 'Save the image, then upload it as an Instagram Story.'],
    k_hold: ['Tekan lama gambar di atas, lalu pilih Simpan.', 'Press and hold the image above, then choose Save.'],
    k_saved: ['Gambar tersimpan.', 'Image saved.'], k_badphoto: ['Foto ini tidak bisa dibuka. Pilih foto lain (JPG atau PNG).', 'This photo could not be opened. Choose another (JPG or PNG).'],
    k_more: ['+{n} prestasi lain', '+{n} more'], k_rank: ['Peringkat', 'Rank'], k_of: ['dari {n}', 'of {n}'], k_part: ['Saya tampil di', 'I competed at'],
    k_mode: ['Jenis gambar', 'Image type'], k_m_grid: ['Grid foto', 'Photo grid'],
    k_prev: ['Pratinjau kartu prestasi {n}', 'Preview of the achievement card for {n}'],
  });
  const W = 1080, H = 1920, P = { x: 500, y: 348, w: 510, h: 680, r: 34 }, F = "'Hanken Grotesk', system-ui, sans-serif";
  const TH = {
    navy: { bg: '#10234a', bg2: '#1c3a75', tx: '#ffffff', mu: '#b9c7e4', ac: '#f0d48a', line: 'rgba(255,255,255,.16)', star: ['star-navy', .5], pop: 'star-gold', logo: 'jabar-open-white.webp', ph: '#2a4a8a' },
    bara: { bg: '#c8321f', bg2: '#e85a2c', tx: '#ffffff', mu: '#ffd9cc', ac: '#ffe6a6', line: 'rgba(255,255,255,.24)', star: ['star-red', .55], pop: 'star-white', logo: 'jabar-open-white.webp', ph: '#a62414' },
    terang: { bg: '#f3f6fc', bg2: '#dfe8f7', tx: '#13244a', mu: '#52648a', ac: '#b3301e', line: 'rgba(19,36,74,.14)', star: ['star-navy', .16], pop: 'star-red', logo: 'jabar-open.webp', ph: '#c6d3ea' },
  };
  const ORD = ['emas', 'perak', 'perunggu'], imgs = new Map();
  const load = (src) => { if (!imgs.has(src)) imgs.set(src, new Promise((ok) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => { imgs.delete(src); ok(null); }; i.src = src; })); return imgs.get(src); };
  const inApp = /Instagram|FBAN|FBAV|FB_IAB|Line\/|TikTok|musical_ly/i.test(navigator.userAgent);
  const canShare = () => { try { return !!(navigator.canShare && navigator.canShare({ files: [new File([new Blob(['x'], { type: 'image/jpeg' })], 'a.jpg', { type: 'image/jpeg' })] })); } catch (e) { return false; } };
  let theme = 'navy';
  const keep = new Map();   // foto pilihan pengunjung, selama halaman terbuka

  const modes = (cur) => `<div class="seg kt-m" role="radiogroup" aria-label="${esc(t('k_mode'))}">${[['card', 'k_title'], ['grid', 'k_m_grid']].map(([k, l]) => `<label><input type="radio" name="kmode" value="${k}" ${k === cur ? 'checked' : ''}>${esc(t(l))}</label>`).join('')}</div>`;
  function html(d) {
    return `<div class="kt"><h2>${esc(t('k_title'))}</h2>${modes('card')}
      <div class="kt-g"><div class="kt-pv"><canvas width="${W}" height="${H}" role="img" aria-label="${esc(t('k_prev', { n: d.name }))}"></canvas>
        <label class="kt-drop" hidden><input type="file" accept="image/*" data-kf><span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>${esc(t('k_add'))}</span></label><div class="kt-pan" hidden></div></div>
      <div class="kt-c"><div class="kt-st" role="radiogroup" aria-label="${esc(t('k_style'))}">${Object.keys(TH).map((k) => `<label><input type="radio" name="kth" value="${k}" ${k === theme ? 'checked' : ''}><i style="background:linear-gradient(135deg,${TH[k].bg2},${TH[k].bg})"></i>${esc(t('k_' + k))}</label>`).join('')}</div>
        <div class="kt-ph"><label class="btn btn-ghost kt-file"><input type="file" accept="image/*" data-kf><span data-kfl>${esc(t('k_add'))}</span></label><button type="button" class="btn btn-ghost" data-kreset hidden>${esc(t('k_reset'))}</button></div>
        <label class="kt-z" hidden><span>${esc(t('k_zoom'))}</span><input type="range" min="1" max="3" step="0.01" value="1"></label>
        <p class="tiny muted" data-knote></p>
        <div class="kt-go">${canShare() ? `<button type="button" class="btn btn-primary" data-kshare disabled>${esc(t('k_share'))}</button>` : ''}<button type="button" class="btn ${canShare() ? 'btn-ghost' : 'btn-primary'}" data-ksave disabled>${esc(t('k_save'))}</button></div>
        <p class="tiny muted" data-khint role="status">${esc(t(canShare() ? 'k_hint' : 'k_hint_save'))}</p></div></div></div>`;
  }

  async function sitePhoto(d) {   // pas foto asli bila boleh, bila gagal foto kecil
    if (d.path) { try { const r = await JO.sb.storage.from('dokumen').createSignedUrl(d.path, 600); if (r.data && r.data.signedUrl) { const b = await (await fetch(r.data.signedUrl)).blob(); const i = await fromBlob(b); if (i) return i; } } catch (e) { /* foto kecil */ } }
    return d.thumb ? load(d.thumb) : null;
  }
  async function fromBlob(b, mx) {
    const u = URL.createObjectURL(b);
    try {
      const i = await new Promise((ok, no) => { const m = new Image(); m.onload = () => ok(m); m.onerror = no; m.src = u; });
      const k = Math.min(1, (mx || 1800) / Math.max(i.naturalWidth, i.naturalHeight)), c = document.createElement('canvas');
      c.width = Math.max(1, Math.round(i.naturalWidth * k)); c.height = Math.max(1, Math.round(i.naturalHeight * k)); c.getContext('2d').drawImage(i, 0, 0, c.width, c.height); return c;
    } catch (e) { return null; } finally { URL.revokeObjectURL(u); }
  }

  const fname = (n, x) => 'jabar-open-2026-' + (x ? x + '-' : '') + n.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') + '.jpg';
  function actions(el, cv, get, hide, show) {   // tombol Bagikan dan Simpan, dipakai kartu dan grid
    const h = el.querySelector('[data-khint]'), sh = el.querySelector('[data-kshare]'); h.textContent = t(sh ? 'k_hint' : 'k_hint_save');
    const save = () => {
      const f = get(); if (!f) return; const old = el.querySelector('.kt-out'); if (old) old.remove();
      if (inApp) { const i = document.createElement('img'), r = new FileReader(); i.className = 'kt-out'; i.alt = cv.getAttribute('aria-label'); r.onload = () => { i.src = r.result; }; r.readAsDataURL(f); cv.hidden = true; cv.after(i); hide(); h.textContent = t('k_hold'); cv.parentNode.scrollIntoView({ block: 'nearest' }); if (show) el.addEventListener('change', () => { i.remove(); cv.hidden = false; show(); }, { once: true }); return; }
      const a = document.createElement('a'); a.href = URL.createObjectURL(f); a.download = f.name; a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 20000); h.textContent = t('k_saved');
    };
    el.querySelector('[data-ksave]').onclick = save;
    if (sh) sh.onclick = () => { const f = get(); if (f) navigator.share({ files: [f] }).catch((e) => { if (e && e.name !== 'AbortError') save(); }); };
  }

  function mount(root, d) {
    const el = root.querySelector('.kt'), $ = (s) => el.querySelector(s), cv = $('canvas'), g = cv.getContext('2d');
    const S = { img: null, own: false, z: 1, ox: .5, oy: .3, blob: null, n: 0 }; let site = null, tm = null, first = true;
    const alive = () => document.contains(cv), iw = (i) => i.naturalWidth || i.width, ih = (i) => i.naturalHeight || i.height;
    const ready = (on) => el.querySelectorAll('[data-kshare],[data-ksave]').forEach((b) => { b.disabled = !on; });
    const hint = (k) => { $('[data-khint]').textContent = t(k); };
    function ui() {
      $('.kt-drop').hidden = !!S.img || first; $('.kt-pan').hidden = !S.img; $('.kt-z').hidden = !S.img; $('.kt-z input').value = S.z;
      $('[data-kfl]').textContent = t(S.img ? 'k_change' : 'k_add'); $('[data-kreset]').hidden = !(S.own && site);
      $('[data-knote]').textContent = [!S.img && d.hidden ? t('k_u10') : '', S.img ? t('k_drag') : '', S.own || !S.img ? t('k_local') : ''].filter(Boolean).join(' ');
      const old = $('.kt-out'); if (old) { old.remove(); cv.hidden = false; }
    }
    async function draw() {
      const n = ++S.n, th = TH[theme]; S.blob = null; ready(false); clearTimeout(tm);
      const A = 'assets/img/', best = ORD.find((m) => d.count[m]);
      const [bigStar, pop, lg, gi, med, kl] = await Promise.all([load(`${A}deco/${th.star[0]}.webp`), load(`${A}deco/${th.pop}.webp`), load(`${A}brand/${th.logo}`), load(`${A}brand/${theme === 'terang' ? 'gi-jabar.webp' : 'gi-jabar-white.webp'}`), best ? load(`${A}medali-${best}-besar.webp`) : null, d.logo ? load(d.logo) : null,
        document.fonts ? Promise.all(['500 30px ', '700 30px ', '850 30px '].map((f) => document.fonts.load(f + F))).catch(() => 0) : 0]);
      if (n !== S.n || !alive()) return;
      paint(g, d, S, th, { bigStar, pop, lg, gi, med, kl });
      tm = setTimeout(() => cv.toBlob((b) => { if (n === S.n && b) { S.blob = new File([b], fname(d.name), { type: 'image/jpeg' }); ready(true); } }, 'image/jpeg', .93), 160);
    }
    async function pick(f) {
      if (!f) return; const i = await fromBlob(f); if (!alive()) return;
      if (!i) { hint('k_badphoto'); return; }
      Object.assign(S, { img: i, own: true, z: 1, ox: .5, oy: .3 }); keep.set(d.id, S.img); hint(canShare() ? 'k_hint' : 'k_hint_save'); ui(); draw();
    }
    el.addEventListener('change', (e) => { const x = e.target; if (x.matches('[data-kf]')) { pick(x.files[0]); x.value = ''; } else if (x.name === 'kth') { theme = x.value; ui(); draw(); } });
    $('.kt-z input').addEventListener('input', (e) => { S.z = +e.target.value; draw(); });
    $('[data-kreset]').onclick = () => { keep.delete(d.id); Object.assign(S, { img: site, own: false, z: 1, ox: .5, oy: .3 }); ui(); draw(); };
    const pan = $('.kt-pan'); let p0 = null;
    pan.addEventListener('pointerdown', (e) => { pan.setPointerCapture(e.pointerId); p0 = { x: e.clientX, y: e.clientY, ox: S.ox, oy: S.oy }; });
    pan.addEventListener('pointermove', (e) => {
      if (!p0 || !S.img) return; const b = pan.getBoundingClientRect(), k = Math.max(P.w / iw(S.img), P.h / ih(S.img)) * S.z, fx = iw(S.img) * k - P.w, fy = ih(S.img) * k - P.h, c = (v) => Math.min(1, Math.max(0, v));
      if (fx > 1) S.ox = c(p0.ox - (e.clientX - p0.x) / b.width * P.w / fx); if (fy > 1) S.oy = c(p0.oy - (e.clientY - p0.y) / b.height * P.h / fy); draw();
    });
    ['pointerup', 'pointercancel'].forEach((k) => pan.addEventListener(k, () => { p0 = null; }));
    actions(el, cv, () => S.blob, () => { $('.kt-pan').hidden = true; $('.kt-drop').hidden = true; });
    ui(); draw();
    sitePhoto(d).then((i) => { if (!alive()) return; first = false; site = i; const own = keep.get(d.id); S.img = own || i; S.own = !!own; ui(); draw(); });
  }

  // ---------- gambar ----------
  const rr = (g, x, y, w, h, r) => { g.beginPath(); g.moveTo(x + r, y); g.arcTo(x + w, y, x + w, y + h, r); g.arcTo(x + w, y + h, x, y + h, r); g.arcTo(x, y + h, x, y, r); g.arcTo(x, y, x + w, y, r); g.closePath(); };
  const font = (g, w, s, ls) => { g.font = `${w} ${s}px ${F}`; if ('letterSpacing' in g) g.letterSpacing = (ls || 0) + 'px'; };
  const fit = (g, s, max) => { if (g.measureText(s).width <= max) return s; while (s.length > 1 && g.measureText(s + '…').width > max) s = s.slice(0, -1); return s.trimEnd() + '…'; };
  const star = (g, im, cx, cy, s, a, rot) => { if (!im) return; g.save(); g.globalAlpha = a; g.translate(cx, cy); g.rotate(rot || 0); g.drawImage(im, -s / 2, -s / 2, s, s); g.restore(); };
  function ribbon(g, cx, bw, bot) {   // tali medali dari tepi atas sampai bot
    g.save(); g.beginPath(); g.rect(cx - bw / 2, 0, bw, bot); g.clip(); g.fillStyle = '#f5f6fa'; g.fillRect(cx - bw / 2, 0, bw, bot); const u = bw / 113;
    [['#e9722b', 0, 34], ['#1d3f86', 62, 26], ['#7fa6d8', 104, 12]].forEach(([c, o, w]) => { g.fillStyle = c; for (let y = -300 * u; y < bot + 200 * u; y += 168 * u) { g.beginPath(); g.moveTo(cx - bw / 2, y + o * u); g.lineTo(cx + bw / 2, y + (o + 74) * u); g.lineTo(cx + bw / 2, y + (o + 74 + w) * u); g.lineTo(cx - bw / 2, y + (o + w) * u); g.fill(); } }); g.restore();
  }
  function lines(g, name, max, sc) {   // satu atau dua baris, sebesar mungkin
    const w = name.split(/\s+/); let best = null;
    for (let i = 1; i <= w.length; i++) { const L = i === w.length ? [name] : [w.slice(0, i).join(' '), w.slice(i).join(' ')]; font(g, 850, 100, -3); const ws = L.map((s) => g.measureText(s).width), m = Math.max(...ws), s = Math.min(L.length === 1 ? 124 : 108, 100 * max / m), v = (L.length === 1 ? .86 : 1) * s - (L.length === 1 ? 0 : 6 * Math.abs(ws[0] - ws[1]) / m); if (!best || v > best.v) best = { L, s, v }; }
    best.s = Math.min(best.s, 108 * (sc || 1.2)); return best;
  }
  function paint(g, d, S, th, I) {
    const M = 70; g.clearRect(0, 0, W, H); g.textBaseline = 'alphabetic'; g.textAlign = 'left';
    const bg = g.createLinearGradient(0, 0, W * .6, H); bg.addColorStop(0, th.bg2); bg.addColorStop(.62, th.bg); g.fillStyle = bg; g.fillRect(0, 0, W, H);
    star(g, I.bigStar, 985, 330, 1240, th.star[1], .12); star(g, I.bigStar, 60, 1800, 760, th.star[1], .3);
    // logo
    if (I.lg) { const h = 104, w = h * I.lg.naturalWidth / I.lg.naturalHeight; g.drawImage(I.lg, P.x, 212, w, h); }
    if (I.gi) { const h = 78, w = h * I.gi.naturalWidth / I.gi.naturalHeight; g.drawImage(I.gi, P.x + P.w - w, 225, w, h); }
    // pita dan medali
    const best = ORD.find((m) => d.count[m]), cx = 262;
    if (best && I.med) {
      const mw = 366, mh = mw * I.med.naturalHeight / I.med.naturalWidth, my = 366, bw = mw * .31;
      g.save(); g.beginPath(); g.rect(cx - bw / 2, 0, bw, my + 16); g.clip(); g.fillStyle = '#f5f6fa'; g.fillRect(cx - bw / 2, 0, bw, my + 16);
      [['#e9722b', 0, 34], ['#1d3f86', 62, 26], ['#7fa6d8', 104, 12]].forEach(([c, o, w]) => { g.fillStyle = c; for (let y = -300; y < my + 200; y += 168) { g.beginPath(); g.moveTo(cx - bw / 2, y + o); g.lineTo(cx + bw / 2, y + o + 74); g.lineTo(cx + bw / 2, y + o + 74 + w); g.lineTo(cx - bw / 2, y + o + w); g.fill(); } });
      const sh = g.createLinearGradient(0, my - 90, 0, my + 16); sh.addColorStop(0, 'rgba(10,20,45,0)'); sh.addColorStop(1, 'rgba(10,20,45,.34)'); g.fillStyle = sh; g.fillRect(cx - bw / 2, my - 90, bw, 106); g.restore();
      g.save(); g.shadowColor = 'rgba(5,12,30,.45)'; g.shadowBlur = 44; g.shadowOffsetY = 20; g.drawImage(I.med, cx - mw / 2, my, mw, mh); g.restore();
    } else star(g, I.pop, cx, 560, 330, 1, .1);
    const cs = ORD.filter((m) => d.count[m]); g.fillStyle = th.tx;
    if (cs.length) {
      const one = cs.length === 1, fs = one ? 190 : cs.length === 2 ? 104 : 78; let y = one ? 948 : cs.length === 2 ? 900 : 866;
      cs.forEach((m, i) => {
        const lab = t('medal_' + m), n = String(d.count[m]);
        if (one) { g.textAlign = 'center'; font(g, 850, fs, -8); g.fillStyle = th.ac; g.fillText(n, cx, y); font(g, 750, 50, -1); g.fillStyle = th.tx; g.fillText(d.medali(lab), cx, y + 66, 380); g.textAlign = 'left'; } else {
          font(g, 850, fs, -4); g.fillStyle = i ? th.tx : th.ac; const nw = g.measureText(n).width; g.textAlign = 'right'; g.fillText(n, 206, y); g.textAlign = 'left'; font(g, 750, fs * .52, -1); g.fillStyle = th.tx; g.fillText(lab, 228, y); y += fs * 1.04; }
      });
    } else if (d.rank) { g.textAlign = 'center'; font(g, 750, 46, -1); g.fillText(t('k_rank'), cx, 800); font(g, 850, 170, -8); g.fillStyle = th.ac; g.fillText(d.rank.r, cx, 950); font(g, 600, 38); g.fillStyle = th.mu; g.fillText(t('k_of', { n: d.rank.n }), cx, 1006); g.textAlign = 'left'; } else { g.textAlign = 'center'; font(g, 600, 42); g.fillStyle = th.mu; g.fillText(t('k_part'), cx, 850); font(g, 850, 62, -2); g.fillStyle = th.tx; g.fillText('Jabar Open', cx, 920); g.fillText('2026', cx, 988); g.textAlign = 'left'; }
    // foto
    g.save(); g.shadowColor = 'rgba(5,12,30,.38)'; g.shadowBlur = 50; g.shadowOffsetY = 22; g.fillStyle = th.ph; rr(g, P.x, P.y, P.w, P.h, P.r); g.fill(); g.restore();
    g.save(); rr(g, P.x, P.y, P.w, P.h, P.r); g.clip();
    if (S.img) { const w0 = S.img.naturalWidth || S.img.width, h0 = S.img.naturalHeight || S.img.height, k = Math.max(P.w / w0, P.h / h0) * S.z, w = w0 * k, h = h0 * k; g.imageSmoothingQuality = 'high'; g.drawImage(S.img, P.x - (w - P.w) * S.ox, P.y - (h - P.h) * S.oy, w, h); } else {
      star(g, I.pop, P.x + P.w * .5, P.y + P.h * .5, 620, .22, .1); g.textAlign = 'center'; font(g, 850, 210, -8); g.fillStyle = th.tx; g.fillText(d.ini, P.x + P.w / 2, P.y + P.h / 2 + 72); g.textAlign = 'left'; }
    g.restore();
    star(g, I.pop, P.x + P.w - 6, P.y + P.h - 14, 150, 1, .2);
    // nama
    const nm = lines(g, d.name, W - 2 * M), lh = nm.s * .98; let y = 1078 + nm.s * .78; g.fillStyle = th.tx; font(g, 850, nm.s, -nm.s * .03);
    nm.L.forEach((s) => { g.fillText(s, M, y); y += lh; }); y += 84 - lh * .8;
    // klub
    let tx = M; if (I.kl) { g.save(); g.fillStyle = '#fff'; rr(g, M, y - 48, 70, 70, 16); g.fill(); g.clip(); g.drawImage(I.kl, M + 5, y - 43, 60, 60); g.restore(); tx = M + 90; }
    font(g, 700, 36, -.5); g.fillStyle = th.tx; g.fillText(fit(g, d.club, W - M - tx), tx, y - 16); font(g, 500, 30); g.fillStyle = th.mu; g.fillText(fit(g, d.sub, W - M - tx), tx, y + 20); y += 58;
    // prestasi
    const bot = 1712, N = d.items.length, two = N > 4, cap = two ? 2 * Math.min(4, Math.floor((bot - y) / 66)) : 4, L = N > cap ? d.items.slice(0, cap - 1) : d.items;
    const cols = two ? 2 : 1, cg = 44, cw = (W - 2 * M - (cols - 1) * cg) / cols, nr = Math.ceil(Math.min(N, cap) / cols), rh = Math.min(two ? 84 : 96, (bot - y) / nr), q = two ? .9 : Math.min(1.24, rh / 70), dots = d.items.some((z) => z.m), y0 = y;
    const cell = (i) => [M + Math.floor(i / nr) * (cw + cg), y0 + (i % nr) * rh];
    L.forEach((it, i) => {
      const [x0, cy] = cell(i), my = cy + rh / 2 + 1; let x = x0; g.fillStyle = th.line; g.fillRect(x0, cy, cw, 2);
      if (it.m) { g.fillStyle = { emas: '#e3b431', perak: '#c3cad6', perunggu: '#c4743e' }[it.m]; g.beginPath(); g.arc(x0 + 18, my, 16 * q, 0, 7); g.fill(); g.strokeStyle = 'rgba(255,255,255,.55)'; g.lineWidth = 3; g.beginPath(); g.arc(x0 + 18, my, 10 * q, 0, 7); g.stroke(); } if (dots) x += two ? 46 : 58;
      let r = x0 + cw; if (it.s) { g.textAlign = 'right'; font(g, 750, 38 * q, -.5); g.fillStyle = th.tx; g.fillText(it.s, r, my + 13 * q); r -= g.measureText(it.s).width + 20; g.textAlign = 'left'; }
      font(g, 700, 36 * q, -.5); g.fillStyle = th.tx; const nm2 = fit(g, it.l, r - x); g.fillText(nm2, x, my + 13 * q); x += g.measureText(nm2).width + 16;
      if (it.c && r - x > 90) { font(g, 500, 30 * q); g.fillStyle = th.mu; g.fillText(fit(g, it.c, r - x), x, my + 12 * q); }
    });
    if (L.length < N) { const [x0, cy] = cell(L.length); g.fillStyle = th.line; g.fillRect(x0, cy, cw, 2); font(g, 600, 32); g.fillStyle = th.mu; g.fillText(t('k_more', { n: N - L.length }), x0 + (dots ? 46 : 0), cy + rh / 2 + 12); }
    // kaki
    font(g, 700, 32, -.3); g.fillStyle = th.tx; g.fillText('gimnastikjabaropen2026.com', M, 1800); g.textAlign = 'right'; g.fillStyle = th.ac; g.fillText('@gimnastikjabar', W - M, 1800); g.textAlign = 'left';
  }
  window.JO_KARTU = { html, mount, util: { TH, ORD, F, load, fromBlob, canShare, actions, modes, fname, font, fit, rr, star, lines, ribbon } };
})();
