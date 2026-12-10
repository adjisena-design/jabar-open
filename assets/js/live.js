/* =====================================================================
   Jabar Open 2026 — Public Live View (otomatis, 5 Des 2026)
   live.html                 : semua yang sedang dinilai (resmi + simulasi bila ditayangkan), bergantian
   ?kat=ID&m=real|dummy      : kunci satu kategori
   ?d=ART|MAG|WAG|RG|AER     : hanya satu disiplin (mis. dua TV untuk pertandingan paralel)
   ?k=KUNCI                  : TV venue (tidak dihitung kuota penonton, tetap jalan saat publik dijeda)
   &tv=1                     : layar penuh tanpa bilah (bilah muncul saat mouse digerakkan)
   Penonton publik dibatasi (default 50 perangkat); sisanya menunggu dan dicoba ulang otomatis.
   Sinyal: Supabase Realtime kanal privat "jo-live:real"/"jo-live:dummy" (hanya terima) + polling cadangan.
   ===================================================================== */
(function () {
  'use strict';
  const C = window.JO_CONFIG;
  const sb = window.supabase.createClient(C.supabaseUrl, C.supabaseKey, { auth: { persistSession: false, autoRefreshToken: false } });
  const app = document.getElementById('app');
  const q = new URLSearchParams(location.search);
  const KEY = q.get('k') || null;
  const TV = q.get('tv') === '1';
  const VENUE = !!KEY;
  const DISC = (q.get('d') || '').toUpperCase() || null;
  let SEL = q.get('kat') ? `${q.get('m') === 'dummy' ? 'dummy' : 'real'}:${Number(q.get('kat'))}` : 'all';
  const esc = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const f3 = (v) => (v == null ? '–' : Number(v).toFixed(3));
  const DN = { MAG: 'Artistik Putra', WAG: 'Artistik Putri', RG: 'Ritmik', AER: 'Aerobik' };
  const DS = { MAG: 'MAG', WAG: 'WAG', RG: 'Ritmik', AER: 'Aerobik' };
  const DUMMY_TXT = 'SIMULASI PANITIA SEDANG DILAKSANAKAN — BUKAN NILAI RESMI';
  const UNOFF = 'Nilai live tidak resmi dan dapat berubah · Hasil resmi: gimnastikjabaropen2026.com/hasil.html';
  const HARI = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  const BLN = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

  // id perangkat (kursi penonton)
  const CID = (() => {
    const mk = () => 'v' + Array.from(crypto.getRandomValues(new Uint8Array(12)), (b) => b.toString(16).padStart(2, '0')).join('');
    try { let v = localStorage.getItem('jo_live_cid'); if (!v) { v = mk(); localStorage.setItem('jo_live_cid', v); } return v; } catch (e) { return mk(); }
  })();

  async function rpc(fn, args) {
    const r = await sb.rpc(fn, args || {});
    if (r.error) throw new Error(r.error.message);
    return r.data;
  }
  function leave() {
    if (VENUE) return;
    try {
      fetch(`${C.supabaseUrl}/rest/v1/rpc/public_live_leave`, { method: 'POST', keepalive: true,
        headers: { apikey: C.supabaseKey, Authorization: `Bearer ${C.supabaseKey}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({ p_client: CID }) });
    } catch (e) { /* abaikan */ }
  }

  // ---------------- sinyal realtime (kanal privat, hanya terima) ----------------
  let chans = [];
  let onTick = () => {};
  function subscribe() {
    if (chans.length) return;
    chans = ['jo-live:real', 'jo-live:dummy'].map((t) => sb.channel(t, { config: { private: true } })
      .on('broadcast', { event: 'tick' }, (m) => onTick(m && m.payload ? m.payload : {})).subscribe());
  }
  function unsubscribe() { chans.forEach((c) => sb.removeChannel(c)); chans = []; }

  // ---------------- kerangka halaman ----------------
  const ST = { feed: null, slides: [], si: 0, pi: 0, flash: null, lastSeen: {}, okAt: 0, timer: null, photos: {}, mode: 'board' };

  function shell() {
    app.innerHTML = `<div class="lv-bar${TV ? ' tvbar' : ''}" id="bar"><a href="index.html" class="home" title="Situs Jabar Open 2026">Jabar Open 2026</a>
        <div class="sw" id="sw"></div><span class="sp"></span><a href="hasil.html" class="off">Hasil resmi</a><button type="button" id="fs">Layar penuh</button></div>
      <div class="lv-wrap ${TV ? '' : 'withbar'}" id="wrap"><div class="stage" id="stage"></div></div>`;
    const fit = () => { const w = document.getElementById('wrap'); const s = Math.min(w.clientWidth / 1920, w.clientHeight / 1080); document.getElementById('stage').style.transform = `scale(${s})`; };
    addEventListener('resize', fit); fit();
    document.getElementById('fs').onclick = () => { const el = document.documentElement; if (document.fullscreenElement) document.exitFullscreen(); else (el.requestFullscreen || el.webkitRequestFullscreen || (() => {})).call(el); };
    document.addEventListener('dblclick', () => { const el = document.documentElement; if (!document.fullscreenElement && el.requestFullscreen) el.requestFullscreen(); });
    if (TV) { let h = null; const bar = document.getElementById('bar'); addEventListener('mousemove', () => { bar.classList.add('show'); clearTimeout(h); h = setTimeout(() => bar.classList.remove('show'), 4000); }); }
  }

  function drawSwitch(F) {
    const sw = document.getElementById('sw'); if (!sw) return;
    const S = F.streams || [];
    if (S.length < 2 && SEL === 'all') { sw.innerHTML = S.length === 1 ? `<span class="one">${esc(DS[S[0].discipline] || '')} · ${esc(S[0].name)}${S[0].mode === 'dummy' ? ' <i>SIMULASI</i>' : ''}</span>` : ''; return; }
    const btn = (key, label, dm) => `<button type="button" data-k="${esc(key)}" class="${SEL === key ? 'on' : ''}${dm ? ' dm' : ''}">${label}</button>`;
    let html = btn('all', 'Bergantian semua');
    S.forEach((s) => { html += btn(s.key, `${esc(DS[s.discipline] || '')} · ${esc(s.name)}${s.mode === 'dummy' ? ' <i>SIMULASI</i>' : ''}`, s.mode === 'dummy'); });
    if (SEL !== 'all' && !S.some((s) => s.key === SEL)) html += btn(SEL, 'Kategori pilihan', false);
    sw.innerHTML = html;
    sw.querySelectorAll('button').forEach((b) => b.onclick = () => {
      SEL = b.dataset.k;
      const u = new URL(location.href);
      if (SEL === 'all') { u.searchParams.delete('kat'); u.searchParams.delete('m'); } else { const [m, id] = SEL.split(':'); u.searchParams.set('kat', id); u.searchParams.set('m', m); }
      history.replaceState(null, '', u);
      ST.si = 0; ST.pi = 0; ST.feed = null; pull();
    });
  }

  // ---------------- papan ----------------
  function ranked(rows, sl) {
    if (sl.kind === 'ach') {
      return rows.map((r) => ({ id: r.id, name: r.name, club: r.club, photo: r.photo, apps: r.apps || {}, n: r.n, total: r.total != null ? Number(r.total) : null, rank: r.start_order || '', so: r.start_order || 9999 }))
        .sort((a, b) => a.so - b.so || String(a.name).localeCompare(String(b.name)));
    }
    const pick = (r) => {
      if (sl.kind === 'aa') {
        const L = Object.values(r.apps || {});
        const sum = (k) => (L.some((a) => a[k] != null) ? L.reduce((s, a) => s + Number(a[k] || 0), 0) : null);
        return { d: sum('d'), e: sum('e'), a: sum('a'), pen: sum('pen'), total: r.total };
      }
      return r.apps && r.apps[sl.code];
    };
    const L = rows.map((r) => ({ r, s: pick(r) })).filter((x) => x.s && x.s.total != null)
      .map((x) => ({ id: x.r.id, name: x.r.name, club: x.r.club, photo: x.r.photo, d: x.s.d, e: x.s.e, a: x.s.a, pen: x.s.pen, total: Number(x.s.total) }));
    L.sort((a, b) => b.total - a.total || String(a.name).localeCompare(String(b.name)));
    L.forEach((x, i) => { x.rank = i && x.total === L[i - 1].total ? L[i - 1].rank : i + 1; });
    return L;
  }
  function buildSlides(F) {
    const D = F.display || {}; const out = [];
    const boards = (F.boards || []).filter(Boolean);
    const withRows = boards.filter((b) => b.rows && b.rows.length);
    const use = withRows.length ? withRows : boards.slice(0, 1);
    use.forEach((b, bi) => {
      const bIdx = boards.indexOf(b); const apps = b.apparatus || [];
      if (b.category && b.category.achievement) { out.push({ b: bIdx, kind: 'ach' }); return; }
      if (apps.length <= 1) { out.push(apps[0] ? { b: bIdx, kind: 'app', code: apps[0].code, name: apps[0].name, single: true } : { b: bIdx, kind: 'aa' }); return; }
      out.push({ b: bIdx, kind: 'aa' });
      if (D.view !== 'aa') apps.filter((a) => (b.rows || []).some((r) => r.apps && r.apps[a.code])).forEach((a) => out.push({ b: bIdx, kind: 'app', code: a.code, name: a.name }));
      void bi;
    });
    return out;
  }
  function pagesOf(n) {
    const D = ST.feed.display || {}; const fN = D.first_n || 6; const nN = D.next_n || 10;
    if (D.layout === 3) return [[0, Math.min(3, n)]];
    const out = [[0, Math.min(n, fN)]]; let a = fN;
    while (a < n) { out.push([a, Math.min(n, a + nN)]); a += nN; }
    return out;
  }
  function geom(layout) {
    if (layout === 2) return { x: 60, y: 186, w: 1020, h: 760, cam: [[1110, 186, 750, 760]] };
    if (layout === 3) return { x: 60, y: 640, w: 1800, h: 310, cam: [[60, 176, 890, 450], [970, 176, 890, 450]] };
    return { x: 60, y: 186, w: 1800, h: 760, cam: [] };
  }
  function embed(url) {
    if (!url) return '';
    let id = null;
    const m = url.match(/(?:youtu\.be\/|youtube\.com\/(?:live\/|watch\?v=|embed\/|shorts\/))([A-Za-z0-9_-]{6,})/);
    if (m) id = m[1];
    const src = id ? `https://www.youtube.com/embed/${id}?autoplay=1&mute=1&playsinline=1&controls=0&rel=0&modestbranding=1` : url;
    if (!/^https:\/\//.test(src)) return '';
    return `<iframe src="${esc(src)}" allow="autoplay; encrypted-media; picture-in-picture" allowfullscreen referrerpolicy="strict-origin-when-cross-origin"></iframe>`;
  }
  async function photoUrls(paths) {
    const now = Date.now();
    const need = [...new Set(paths.filter(Boolean))].filter((p) => !ST.photos[p] || ST.photos[p].exp < now);
    if (!need.length) return;
    try {
      const { data } = await sb.storage.from('dokumen').createSignedUrls(need, 3 * 3600);
      (data || []).forEach((x) => { ST.photos[x.path] = x.signedUrl ? { url: x.signedUrl, exp: now + 150 * 60000 } : { url: null, exp: now + 5 * 60000 }; });
    } catch (e) { need.forEach((p) => { ST.photos[p] = { url: null, exp: now + 5 * 60000 }; }); }
  }

  let camKey = '';
  function renderStatic(board) {
    const F = ST.feed; const D = F.display || {}; const st = document.getElementById('stage');
    const g = geom(D.layout); const dm = board && board.mode === 'dummy';
    const key = ['board', D.layout, D.cam1 || '', D.cam2 || '', dm].join('|');
    if (key !== camKey) {
      camKey = key; st.className = 'stage';
      st.innerHTML = `<div class="hd"><img src="assets/img/brand/jabar-open-white.webp" alt="" width="600" height="409"><div class="tt"><div class="t1" id="t1"></div><div class="t2" id="ttl"></div></div>
          <div class="right"><div class="pg" id="pg"></div><div class="unoff">Tidak resmi</div><div class="live"><span class="dot" id="dot"></span>LIVE</div></div></div>
        ${dm ? `<div class="dmy">${DUMMY_TXT}</div>` : ''}
        <div class="board" id="board" style="left:${g.x}px;top:${g.y}px;width:${g.w}px;height:${g.h}px"><div class="cols" id="cols"></div><div class="rows" id="rows"></div></div>
        ${g.cam.map((c, i) => `<div class="cam" style="left:${c[0]}px;top:${c[1]}px;width:${c[2]}px;height:${c[3]}px">${embed(i ? D.cam2 : D.cam1) || 'Kamera ' + (i + 1)}</div>`).join('')}
        <div class="prog" id="prog"></div><div class="unoff-l">${UNOFF}</div><div class="foot" id="foot"></div>
        <div class="ticker"><div class="tk" id="tk"></div></div>`;
    }
    setTicker(dm ? F.ticker_dummy : F.ticker);
  }
  function setTicker(t) {
    const tk = document.getElementById('tk'); if (!tk) return;
    const txt = t || 'Jabar Open 2026 · Gymnasium Arcamanik, Bandung · 12–20 Desember 2026 · Nilai live belum resmi; hasil resmi di gimnastikjabaropen2026.com/hasil.html';
    if (tk.dataset.t !== txt) { tk.dataset.t = txt; tk.textContent = txt + '     ·     ' + txt; tk.parentNode.style.setProperty('--tk', Math.max(20, Math.round(txt.length / 4)) + 's'); }
  }

  // Festival / Achievement (MAG L1-4, WAG L1-3): urut nomor tampil, tanpa peringkat; Score = AA / jumlah alat (dipotong 3 desimal)
  const ACH_MED = (s) => (s >= 9 ? ['emas', 'Gold'] : s >= 8.5 ? ['perak', 'Silver'] : s >= 6.5 ? ['perunggu', 'Bronze'] : null);
  const trunc3 = (x) => Math.trunc(Math.round(x * 1e7) / 1e4) / 1000;
  function renderAch(b, L, from, to, P, animate) {
    const D = ST.feed.display || {}; const g = geom(D.layout); const c = b.category || {};
    const apps = b.apparatus || []; const nA = c.n_apps || apps.length || 1;
    const per = D.layout === 3 ? 3 : (ST.pi === 0 ? (D.first_n || 6) : (D.next_n || 10));
    const rowH = Math.min(150, Math.floor((g.h - 40) / per)); const gap = Math.max(6, Math.round(rowH * 0.1));
    const fs = Math.round(rowH * 0.34); const narrow = g.w < 1300;
    const sw = narrow ? 82 : Math.max(96, Math.min(130, Math.floor((g.w - 640) / (apps.length + 3))));
    const tpl = `${Math.round(rowH * 0.8)}px 1fr ${apps.map(() => sw + 'px').join(' ')} ${sw + 20}px ${sw + 20}px ${narrow ? 120 : 170}px`;
    document.getElementById('t1').textContent = `Jabar Open 2026 · ${DN[c.discipline] || ''}${(ST.feed.sessions_now || []).length ? ' · ' + ST.feed.sessions_now.filter((s) => s.discipline === c.discipline).map((s) => s.name).join(' & ') : ''}`;
    document.getElementById('ttl').innerHTML = `${esc(c.name || '')} · <em>Achievement</em>`;
    document.getElementById('pg').textContent = L.length ? `(${to}/${c.competitors || L.length})` : '';
    const cols = document.getElementById('cols');
    cols.style.gridTemplateColumns = tpl; cols.style.fontSize = (narrow ? 15 : 18) + 'px';
    cols.innerHTML = `<div>No</div><div>Atlet</div>${apps.map((a) => `<div style="text-align:right">${esc(a.name || a.code)}</div>`).join('')}<div style="text-align:right">AA</div><div style="text-align:right">Score</div><div style="text-align:center">Medali</div>`;
    const rowsEl = document.getElementById('rows');
    const sz = Math.round(fs * 0.85);
    rowsEl.innerHTML = L.slice(from, to).map((x, i) => {
      const done = x.n >= nA && x.total != null; const sc = x.total != null ? trunc3(x.total / nA) : null; const m = done ? ACH_MED(sc) : null;
      return `<div class="row${ST.flash === x.id ? ' flash' : ''}" data-id="${x.id}" style="height:${rowH - gap}px;transform:translateY(${i * rowH}px);grid-template-columns:${tpl}">
        <div class="rk" style="font-size:${Math.round(fs * 0.95)}px">${esc(x.rank)}</div>
        <div class="nm"><div class="n" style="font-size:${fs}px">${esc(x.name)}</div><div class="c" style="font-size:${Math.round(fs * 0.55)}px">${esc(x.club || '')} · ${esc(c.name || '')}</div></div>
        ${apps.map((a) => `<div class="sc" style="font-size:${sz}px">${x.apps[a.code] ? f3(x.apps[a.code].total) : '–'}</div>`).join('')}
        <div class="sc" style="font-size:${sz}px">${f3(x.total)}</div>
        <div class="sc tot" style="font-size:${fs}px">${done ? f3(sc) : '–'}</div>
        <div class="sc" style="font-size:${sz}px;text-align:center">${m ? `<span class="achm ${m[0]}">${m[1]}</span>` : '–'}</div></div>`;
    }).join('') || '<div class="empty-b">Menunggu nilai pertama</div>';
    if (animate) rowsEl.querySelectorAll('.row').forEach((r) => { r.style.opacity = 0; requestAnimationFrame(() => { r.style.opacity = 1; }); });
    const nB = new Set(ST.slides.map((s) => s.b)).size;
    document.getElementById('foot').textContent = `${(b.rows || []).length} dari ${c.competitors || '–'} atlet sudah dinilai · Score = AA ÷ ${nA} alat · Gold ≥ 9,000 · Silver ≥ 8,500 · Bronze ≥ 6,500${P.length > 1 ? ` · slide ${ST.pi + 1}/${P.length}` : ''}${nB > 1 ? ` · ${nB} kategori bergantian` : ''}`;
    const pr = document.getElementById('prog'); pr.style.transition = 'none'; pr.style.width = '0';
    if (P.length > 1 || ST.slides.length > 1) requestAnimationFrame(() => { pr.style.transition = `width ${D.page_secs || 8}s linear`; pr.style.width = '100%'; });
    return P.length;
  }
  function renderBoard(animate) {
    const F = ST.feed; const D = F.display || {}; const st = document.getElementById('stage');
    if (ST.si >= ST.slides.length) ST.si = 0;
    const sl = ST.slides[ST.si]; const b = F.boards[sl.b];
    renderStatic(b);
    if (sl.kind === 'ach') {
      st.classList.remove('app');
      const LA = ranked(b.rows || [], sl); const PA = pagesOf(LA.length); if (ST.pi >= PA.length) ST.pi = 0;
      const [fa, ta] = PA[ST.pi] || [0, 0];
      return renderAch(b, LA, fa, ta, PA, animate);
    }
    st.classList.toggle('app', sl.kind === 'app' && !sl.single);
    const L = ranked(b.rows || [], sl);
    const P = pagesOf(L.length);
    if (ST.pi >= P.length) ST.pi = 0;
    const [from, to] = P[ST.pi] || [0, 0];
    const g = geom(D.layout);
    const per = D.layout === 3 ? 3 : (ST.pi === 0 ? (D.first_n || 6) : (D.next_n || 10));
    const rowH = Math.min(150, Math.floor((g.h - 40) / per));
    const gap = Math.max(6, Math.round(rowH * 0.1));
    const fs = Math.round(rowH * 0.36), ph = Math.round(rowH * 0.8);
    const narrow = g.w < 1300;
    const withA = L.some((x) => x.a != null);
    const num = narrow ? '100px' : '150px';
    const tpl = `${Math.round(rowH * 0.8)}px ${Math.round(ph * 0.8) + 16}px 1fr ${num} ${narrow ? '120px' : '170px'}${withA ? ' ' + num : ''} ${narrow ? '120px' : '160px'} ${narrow ? '150px' : '210px'}`;
    const c = b.category || {};
    document.getElementById('t1').textContent = `Jabar Open 2026 · ${DN[c.discipline] || ''}${c.exhibition ? ' · Eksibisi' : ''}${(F.sessions_now || []).length ? ' · ' + F.sessions_now.filter((s) => s.discipline === c.discipline).map((s) => s.name).join(' & ') : ''}`;
    document.getElementById('ttl').innerHTML = `${esc(c.name || '')} · <em>${sl.kind === 'aa' ? 'Serba Bisa' : esc(sl.name)}</em>`;
    document.getElementById('pg').textContent = L.length ? `(${to}/${c.competitors || L.length})` : '';
    const cols = document.getElementById('cols');
    cols.style.gridTemplateColumns = tpl; cols.style.fontSize = (narrow ? 16 : 20) + 'px';
    cols.innerHTML = `<div>#</div><div></div><div>Atlet</div><div style="text-align:right">D</div><div style="text-align:right">${sl.kind === 'aa' ? 'E' : 'E (rata²)'}</div>${withA ? '<div style="text-align:right">A</div>' : ''}<div style="text-align:right">Pen</div><div style="text-align:right">Total</div>`;
    const rowsEl = document.getElementById('rows');
    const before = {}; rowsEl.querySelectorAll('.row').forEach((r) => { before[r.dataset.id] = r.style.transform; });
    rowsEl.innerHTML = L.slice(from, to).map((x, i) => {
      const p = x.photo && ST.photos[x.photo] && ST.photos[x.photo].url;
      const ini = String(x.name).replace(/ – DUMMY TEST/g, '').split(/\s+/).map((w) => w[0]).slice(0, 2).join('').toUpperCase();
      const sz = Math.round(fs * 0.85);
      return `<div class="row${x.rank === 1 ? ' r1' : ''}${ST.flash === x.id ? ' flash' : ''}" data-id="${x.id}" style="height:${rowH - gap}px;transform:translateY(${i * rowH}px);grid-template-columns:${tpl}">
        <div class="rk" style="font-size:${Math.round(fs * 1.15)}px">${x.rank}</div>
        <div class="ph" style="width:${Math.round(ph * 0.8)}px;height:${ph}px;font-size:${Math.round(fs * 0.6)}px;${p ? `background-image:url('${esc(p)}')` : ''}">${p ? '' : esc(ini)}</div>
        <div class="nm"><div class="n" style="font-size:${fs}px">${esc(x.name)}</div><div class="c" style="font-size:${Math.round(fs * 0.55)}px">${esc(x.club || '')}</div></div>
        <div class="sc" style="font-size:${sz}px">${f3(x.d)}</div><div class="sc" style="font-size:${sz}px">${f3(x.e)}</div>
        ${withA ? `<div class="sc" style="font-size:${sz}px">${f3(x.a)}</div>` : ''}
        <div class="sc" style="font-size:${sz}px">${x.pen ? '-' + f3(x.pen) : '0.000'}</div>
        <div class="sc tot" style="font-size:${Math.round(fs * 1.05)}px">${f3(x.total)}</div></div>`;
    }).join('') || `<div class="empty-b">${(b.rows || []).length ? 'Menunggu nilai alat ini' : 'Menunggu nilai pertama'}</div>`;
    if (animate) rowsEl.querySelectorAll('.row').forEach((r) => {
      const old = before[r.dataset.id];
      if (old && old !== r.style.transform) { const nu = r.style.transform; r.style.transition = 'none'; r.style.transform = old; void r.offsetHeight; r.style.transition = ''; r.style.transform = nu; }
      else if (!old) { r.style.opacity = 0; requestAnimationFrame(() => { r.style.opacity = 1; }); }
    });
    const nB = new Set(ST.slides.map((s) => s.b)).size;
    document.getElementById('foot').textContent = `${(b.rows || []).length} dari ${c.competitors || '–'} atlet sudah dinilai${P.length > 1 ? ` · slide ${ST.pi + 1}/${P.length}` : ''}${nB > 1 ? ` · ${nB} kategori bergantian` : ''}`;
    const pr = document.getElementById('prog'); pr.style.transition = 'none'; pr.style.width = '0';
    if (P.length > 1 || ST.slides.length > 1) requestAnimationFrame(() => { pr.style.transition = `width ${D.page_secs || 8}s linear`; pr.style.width = '100%'; });
    return P.length;
  }
  function schedulePage() {
    clearTimeout(ST.timer);
    if (ST.mode !== 'board') return;
    ST.timer = setTimeout(() => {
      const sl = ST.slides[ST.si]; const b = ST.feed.boards[sl.b];
      const n = pagesOf(ranked(b.rows || [], sl).length).length;
      ST.flash = null;
      if (ST.pi + 1 < n) ST.pi++; else { ST.pi = 0; ST.si = (ST.si + 1) % Math.max(1, ST.slides.length); }
      renderBoard(false); schedulePage();
    }, ((ST.feed.display || {}).page_secs || 8) * 1000);
  }

  // ---------------- layar khusus ----------------
  function card(html, cls) {
    clearTimeout(ST.timer); camKey = '';
    const st = document.getElementById('stage'); st.className = 'stage';
    st.innerHTML = `<div class="hd"><img src="assets/img/brand/jabar-open-white.webp" alt="" width="600" height="409"><div class="tt"><div class="t1">Jabar Open 2026 · Live Score</div><div class="t2">Public Live View</div></div>
      <div class="right"><div class="unoff">Tidak resmi</div><div class="live"><span class="dot" id="dot"></span>LIVE</div></div></div>
      <div class="lv-card-c ${cls || ''}">${html}</div><div class="unoff-l">${UNOFF}</div><div class="ticker"><div class="tk" id="tk"></div></div>`;
    setTicker(ST.feed ? ST.feed.ticker : '');
  }
  const fmtDay = (d) => `${HARI[new Date(d + 'T12:00:00+07:00').getUTCDay()]}, ${Number(d.slice(8, 10))} ${BLN[Number(d.slice(5, 7)) - 1]}`;
  function idle(F) {
    const n = F.next;
    card(`<h2>Belum ada pertandingan yang sedang dinilai</h2>
      ${n ? `<p>Berikutnya: <b>${esc(n.name)} ${esc(DN[n.discipline] || '')}</b>${n.title ? ' · ' + esc(n.title) : ''}<br>${fmtDay(n.day)} · ${String(n.start_time).slice(0, 5)} WIB</p>` : ''}
      <p class="sm">Halaman ini berganti sendiri begitu nilai pertama diverifikasi. Jadwal lengkap: gimnastikjabaropen2026.com/startlist.html</p>`);
  }
  let retryT = null;
  function full(F) {
    ST.mode = 'full'; unsubscribe();
    const secs = 30 + Math.floor(Math.random() * 30);
    card(`<h2>Live View sedang penuh</h2>
      <p>Penonton online dibatasi <b>${F.cap || 50} perangkat</b> sekaligus agar layar di venue tetap lancar. Halaman ini mencoba lagi otomatis dalam <b id="cd">${secs}</b> detik.</p>
      <p class="acts"><a href="hasil.html">Hasil resmi</a><a href="startlist.html">Start list & jadwal</a><a href="index.html">Situs Jabar Open 2026</a></p>`, 'wait');
    let left = secs; clearInterval(retryT);
    retryT = setInterval(() => { left--; const cd = document.getElementById('cd'); if (cd) cd.textContent = Math.max(0, left); if (left <= 0) { clearInterval(retryT); pull(); } }, 1000);
  }

  // nilai baru terverifikasi: lompat ke papan/alat/halaman atlet itu, lalu sorot
  function findNew(prev, F) {
    let best = null;
    (F.boards || []).forEach((b, bi) => b && (b.rows || []).forEach((r) => Object.entries(r.apps || {}).forEach(([code, a]) => {
      const k = b.key + ':' + r.id + ':' + code; const at = Number(a.at || 0);
      if (prev && (!prev[k] || prev[k] < at) && (!best || at > best.at)) best = { bi, id: r.id, code, at };
    })));
    return best;
  }

  let fetching = false, again = false, first = true, parked = false;
  async function pull() {
    if (parked) return;
    if (fetching) { again = true; return; }
    fetching = true;
    try {
      const [m, id] = SEL === 'all' ? [null, null] : SEL.split(':');
      const F = await rpc('public_live_feed', { p_key: KEY, p_client: CID, p_cat: id ? Number(id) : null, p_mode: m, p_disc: DISC });
      ST.okAt = Date.now();
      if (F.paused) { ST.mode = 'paused'; ST.feed = null; card('<h2>Tayangan publik sedang dijeda sementara</h2><p>Silakan coba lagi beberapa saat lagi. Hasil resmi tetap ada di halaman Hasil.</p><p class="acts"><a href="hasil.html">Hasil resmi</a></p>'); return; }
      if (F.full) { ST.feed = null; full(F); return; }
      clearInterval(retryT);
      if (ST.mode === 'full') first = true;
      subscribe();
      drawSwitch(F);
      const prev = ST.lastSeen; const seen = {};
      (F.boards || []).forEach((b) => b && (b.rows || []).forEach((r) => Object.entries(r.apps || {}).forEach(([code, a]) => { seen[b.key + ':' + r.id + ':' + code] = Number(a.at || 0); })));
      const nw = first || ST.mode !== 'board' ? null : findNew(prev, F);
      ST.lastSeen = seen;
      const oldKeys = ST.feed ? JSON.stringify([ST.feed.display, (ST.feed.boards || []).map((b) => b && b.key)]) : '';
      ST.feed = F;
      if (!(F.boards || []).filter(Boolean).length) { ST.mode = 'idle'; idle(F); return; }
      const cfgChanged = ST.mode !== 'board' || oldKeys !== JSON.stringify([F.display, F.boards.map((b) => b && b.key)]);
      const ns = buildSlides(F);
      if (cfgChanged || JSON.stringify(ns) !== JSON.stringify(ST.slides)) { const cur = ST.slides[ST.si]; ST.slides = ns; const k = cur ? ns.findIndex((s) => s.b === cur.b && s.kind === cur.kind && s.code === cur.code) : -1; ST.si = k >= 0 && !cfgChanged ? k : 0; if (cfgChanged) ST.pi = 0; }
      if (cfgChanged) camKey = '';
      ST.mode = 'board';
      await photoUrls(F.boards.flatMap((b) => (b ? (b.rows || []).map((r) => r.photo) : [])));
      if (nw) {
        ST.flash = nw.id;
        let si = ST.slides.findIndex((s) => s.b === nw.bi && s.kind === 'app' && s.code === nw.code);
        const cur = ST.slides[ST.si];
        if (cur && cur.b === nw.bi && cur.kind === 'aa') si = ST.si;
        if (si < 0) si = ST.slides.findIndex((s) => s.b === nw.bi);
        if (si >= 0) ST.si = si;
        const sl = ST.slides[ST.si]; const L = ranked(F.boards[sl.b].rows || [], sl);
        const idx = L.findIndex((x) => x.id === nw.id); const P = pagesOf(L.length);
        const pi = P.findIndex(([a, b2]) => idx >= a && idx < b2);
        const same = pi === ST.pi && cur === sl;
        if (pi >= 0) ST.pi = pi;
        renderBoard(same); ST.flash = null; schedulePage();
      } else {
        renderBoard(!first && !cfgChanged); if (first || cfgChanged) schedulePage();
      }
      first = false;
    } catch (e) {
      if (first) card(`<h2>Gagal memuat</h2><p>${esc(e.message)}</p><p class="sm">Dicoba lagi otomatis.</p>`);
    } finally {
      fetching = false;
      const dot = document.getElementById('dot'); if (dot) dot.classList.toggle('stale', Date.now() - ST.okAt > 45000);
      if (again) { again = false; pull(); }
    }
  }

  shell();
  let t = null;
  onTick = (p) => {
    if (ST.mode === 'full' || parked) return;
    clearTimeout(t); t = setTimeout(pull, VENUE ? 0 : 300 + Math.random() * 2200);
  };
  pull();
  setInterval(() => { if (ST.mode !== 'full') pull(); }, VENUE ? 10000 : 20000);
  setInterval(() => { const dot = document.getElementById('dot'); if (dot) dot.classList.toggle('stale', Date.now() - ST.okAt > 45000); }, 5000);
  // tab tersembunyi > 2 menit: lepas kursi supaya penonton lain bisa masuk
  let hideT = null;
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) { if (!VENUE) hideT = setTimeout(() => { parked = true; unsubscribe(); leave(); }, 120000); }
    else { clearTimeout(hideT); if (parked) { parked = false; first = true; } pull(); }
  });
  addEventListener('pagehide', leave);
})();
