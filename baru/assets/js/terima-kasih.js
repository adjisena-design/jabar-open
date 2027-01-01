(function () {
  'use strict';
  const D = window.TK, L = D.L, N = D.n, I = D.i;
  const norm = (s) => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9 ]/g, ' ').replace(/\s+/g, ' ').trim();
  const KEY = N.map(norm);
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const $ = (id) => document.getElementById(id);
  const q = $('q'), res = $('res'), emp = $('emp'), box = $('letters'), dlg = $('dlg'), cv = $('cv');
  const count = L.split('').map((_, k) => I.filter((x) => x === k).length);

  // huruf: daftar nama per huruf (dilipat)
  const slide = (k) => `assets/img/terima-kasih/slide_${String(k + 2).padStart(2, '0')}_${L[k]}.webp?v=q`;
  const EN = () => document.documentElement.lang === 'en';
  const build = () => { box.innerHTML = L.split('').map((c, k) => {
    const list = N.map((n, j) => [n, j]).filter(([, j]) => I[j] === k);
    return `<details id="h${k}"><summary><span class="lt">${c}</span><span><b>${EN() ? 'Letter' : 'Huruf'} ${c} · slide ${k + 2} ${EN() ? 'of' : 'dari'} 9</b><small>${count[k]} ${EN() ? 'names' : 'nama'} · ${esc(list[0][0])} – ${esc(list[list.length - 1][0])}</small></span><svg class="chev" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="m6 9 6 6 6-6"/></svg></summary>
      <div class="body"><div><img class="zoomable" data-k="${k + 1}" loading="lazy" src="${slide(k)}" alt="Slide huruf ${c} berisi nama atlet" width="540" height="720"><span class="lb-hint">${EN() ? 'Tap for full size' : 'Ketuk untuk ukuran penuh'}</span></div><ul>${list.map(([n, j]) => `<li data-j="${j}">${esc(n)}</li>`).join('')}</ul></div></details>`;
  }).join(''); };
  build();

  // pencarian
  let last = [];
  function search() {
    const v = norm(q.value);
    if (v.length < 2) { res.innerHTML = ''; emp.hidden = true; return; }
    const parts = v.split(' ');
    last = [];
    for (let j = 0; j < N.length && last.length < 12; j++) if (parts.every((p) => KEY[j].split(' ').some((w) => w.startsWith(p)) || KEY[j].includes(p))) last.push(j);
    emp.hidden = last.length > 0;
    res.innerHTML = last.map((j) => `<li><button type="button" data-j="${j}"><span><b>${esc(N[j])}</b><small>${EN() ? 'In letter' : 'Ada di huruf'} ${L[I[j]]} · slide ${I[j] + 2}</small></span><span class="lt">${L[I[j]]}</span></button></li>`).join('');
  }
  q.addEventListener('input', search);
  res.addEventListener('click', (e) => { const b = e.target.closest('button[data-j]'); if (b) pick(+b.dataset.j); });
  box.addEventListener('click', (e) => { const li = e.target.closest('li[data-j]'); if (li) pick(+li.dataset.j); });

  function pick(j) {
    document.querySelectorAll('.letters li.hit').forEach((x) => x.classList.remove('hit'));
    const det = $('h' + I[j]); det.open = true;
    const li = det.querySelector(`li[data-j="${j}"]`); if (li) li.classList.add('hit');
    open(j);
  }

  // gambar kartu
  const img = (src) => new Promise((ok) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => ok(null); i.src = src; });
  let assets = null;
  async function load() {
    if (assets) return assets;
    await Promise.all(['300 96px', '400 46px', '800 150px', '700 30px'].map((f) => document.fonts.load(f + ' "Hanken Grotesk"').catch(() => 0)));
    const [jo, gi, wm, star, str] = await Promise.all(['assets/img/brand/jabar-open-white.webp', 'assets/img/brand/gi-jabar-white.webp', 'assets/img/terima-kasih/wm-white.png', 'assets/img/deco/star-red.webp', 'assets/img/deco/string-red.webp'].map(img));
    assets = { jo, gi, wm, star, str }; return assets;
  }
  const FONT = '"Hanken Grotesk", system-ui, sans-serif';
  function dots(x, cx, cy, r) {
    for (let y = cy - r; y < cy + r; y += 26) for (let xx = cx - r; xx < cx + r; xx += 26) {
      const d = Math.hypot(xx - cx, y - cy) / r; if (d > 1) continue;
      x.globalAlpha = 0.16 * (1 - d); x.beginPath(); x.arc(xx, y, 3, 0, 7); x.fill();
    }
    x.globalAlpha = 1;
  }
  function wrapFit(x, text, maxW, maxSize, minSize, maxLines) {
    for (let s = maxSize; s >= minSize; s -= 4) {
      x.font = `800 ${s}px ${FONT}`;
      const words = text.split(' '), lines = []; let cur = '';
      for (const w of words) { const t = cur ? cur + ' ' + w : w; if (x.measureText(t).width > maxW && cur) { lines.push(cur); cur = w; } else cur = t; }
      lines.push(cur);
      if (lines.length <= maxLines && lines.every((l) => x.measureText(l).width <= maxW)) return { s, lines };
    }
    x.font = `800 ${minSize}px ${FONT}`; return { s: minSize, lines: [text] };
  }
  async function draw(j) {
    const a = await load(), x = cv.getContext('2d'), W = 1080, H = 1920, name = N[j], c = L[I[j]];
    x.fillStyle = '#13284a'; x.fillRect(0, 0, W, H);
    x.fillStyle = '#fff'; dots(x, 120, 380, 330); dots(x, 960, 1640, 360);
    // huruf besar di latar
    x.font = `800 1500px ${FONT}`; x.textAlign = 'center'; x.textBaseline = 'alphabetic'; x.fillStyle = 'rgba(255,255,255,.055)'; x.fillText(c, W / 2, 1520);
    // logo
    const hs = [86, 86, 150], ims = [a.jo, a.gi, a.wm];
    const ws = ims.map((im, k) => (im ? im.width * hs[k] / im.height : 0)), gap = 46, tot = ws[0] + ws[1] + ws[2] + gap * 4 - 30;
    let lx = (W - tot) / 2; const cy = 190; x.strokeStyle = 'rgba(255,255,255,.35)'; x.lineWidth = 3;
    ims.forEach((im, k) => { if (k === 2) lx -= 30; if (im) x.drawImage(im, lx, cy - hs[k] / 2, ws[k], hs[k]); lx += ws[k]; if (k < 2) { x.beginPath(); x.moveTo(lx + gap, cy - 32); x.lineTo(lx + gap, cy + 32); x.stroke(); lx += gap * 2; } });
    if (a.star) { x.save(); x.translate(940, 560); x.rotate(0.2); x.drawImage(a.star, -70, -70, 140, 140); x.restore(); }
    // teks
    x.fillStyle = '#c8d4ea'; x.font = `300 96px ${FONT}`; x.fillText('Terima kasih,', W / 2, 700);
    const f = wrapFit(x, name, 920, 150, 76, 3); x.fillStyle = '#fff'; x.font = `800 ${f.s}px ${FONT}`;
    const lh = f.s * 1.02, top = 700 + 40 + f.s * 0.9; f.lines.forEach((l, k) => x.fillText(l, W / 2, top + k * lh));
    let y = top + (f.lines.length - 1) * lh + 110;
    x.fillStyle = '#dce4f2'; x.font = `400 46px ${FONT}`; x.fillText('telah jatuh, bangun, dan tampil', W / 2, y); x.fillText('di Jabar Open 2026.', W / 2, y + 62);
    y += 150; x.font = `700 32px ${FONT}`; const chip = `Namamu ada di huruf ${c}`, cw = x.measureText(chip).width + 64;
    x.fillStyle = '#e4c87d'; x.beginPath(); x.roundRect((W - cw) / 2, y - 44, cw, 66, 33); x.fill(); x.fillStyle = '#13284a'; x.fillText(chip, W / 2, y);
    if (a.str) x.drawImage(a.str, 70, 1430, 170, 170 * a.str.height / a.str.width);
    x.fillStyle = '#fff'; x.font = `800 44px ${FONT}`; x.fillText('Sampai jumpa di Jabar Open 2027.', W / 2, 1660);
    x.fillStyle = '#9fb2d3'; x.font = `400 30px ${FONT}`; x.fillText('12–20 Desember 2026 · Gymnasium Arcamanik, Bandung', W / 2, 1730);
    x.fillStyle = '#e4c87d'; x.font = `700 30px ${FONT}`; x.fillText('@gimnastikjabar · gimnastikjabaropen2026.com', W / 2, 1790);
  }
  let cur = -1;
  async function open(j) { cur = j; await draw(j); if (!dlg.open) dlg.showModal(); }
  $('xx').addEventListener('click', () => dlg.close());
  dlg.addEventListener('click', (e) => { if (e.target === dlg) dlg.close(); });
  const slug = (s) => norm(s).replace(/ /g, '-');
  const blob = () => new Promise((ok) => cv.toBlob(ok, 'image/png'));
  $('save').addEventListener('click', async () => {
    const b = await blob(), u = URL.createObjectURL(b), a = document.createElement('a');
    a.href = u; a.download = `terima-kasih-${slug(N[cur])}.png`; document.body.appendChild(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(u), 4000);
  });
  $('share').addEventListener('click', async () => {
    const b = await blob(), file = new File([b], `terima-kasih-${slug(N[cur])}.png`, { type: 'image/png' });
    if (navigator.canShare && navigator.canShare({ files: [file] })) { try { await navigator.share({ files: [file], title: 'Terima kasih, Jabar Open 2026' }); } catch (e) { /* dibatalkan */ } }
    else $('save').click();
  });


  // penampil slide ukuran penuh
  const lb = $('lb'), lbi = $('lbi'), lbs = $('lbs'), FILES = ['slide_01_cover'].concat(L.split('').map((c, k) => `slide_${String(k + 2).padStart(2, '0')}_${c}`));
  let li = 0;
  function show(k) {
    li = (k + FILES.length) % FILES.length; lbs.classList.remove('big');
    const src = `assets/img/terima-kasih/${FILES[li]}-full.webp?v=q`;
    lbi.style.opacity = .3; lbi.onload = () => (lbi.style.opacity = 1); lbi.src = src;
    lbi.alt = li ? `Slide huruf ${L[li - 1]}` : 'Sampul THANK YOU';
    $('lbt').textContent = EN() ? (li ? `Letter ${L[li - 1]} · slide ${li + 1} of 9` : 'Cover · slide 1 of 9') : (li ? `Huruf ${L[li - 1]} · slide ${li + 1} dari 9` : 'Sampul · slide 1 dari 9');
    $('lbd').href = src; $('lbd').download = `jabar-open-2026-thank-you-${li + 1}.webp`;
    if (!lb.open) lb.showModal();
  }
  document.addEventListener('click', (e) => { const z = e.target.closest('.zoomable'); if (z) { e.preventDefault(); show(+z.dataset.k); } });
  $('lbx').addEventListener('click', () => lb.close());
  $('lbp').addEventListener('click', () => show(li - 1));
  $('lbn').addEventListener('click', () => show(li + 1));
  lbi.addEventListener('click', () => lbs.classList.toggle('big'));
  lb.addEventListener('keydown', (e) => { if (e.key === 'ArrowLeft') show(li - 1); if (e.key === 'ArrowRight') show(li + 1); });
  let sx = null;
  lbs.addEventListener('touchstart', (e) => { if (e.touches.length === 1 && !lbs.classList.contains('big')) sx = e.touches[0].clientX; else sx = null; }, { passive: true });
  lbs.addEventListener('touchend', (e) => { if (sx == null) return; const dx = e.changedTouches[0].clientX - sx; if (Math.abs(dx) > 50) show(li + (dx < 0 ? 1 : -1)); sx = null; });

  new MutationObserver(() => { build(); search(); }).observe(document.documentElement, { attributes: true, attributeFilter: ['lang'] });
})();
