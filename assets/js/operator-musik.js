/* =====================================================================
   Jabar Open 2026 — Operator Musik Ritmik (konsol juri /juri/#/musik)
   13 Des 2026. Satu karpet, dua panel juri bergantian per atlet (A, B, A, B...).
   Musik diputar dari salinan di penyimpanan sendiri (bukan Google Drive).
   Beban server: 1 panggilan antrean saat dibuka + tiap 30 detik, berkas audio
   diunduh sekali ke memori browser lalu diputar dari memori.
   ===================================================================== */
(function () {
  'use strict';
  const APPS = ['FH', 'ROPE', 'HOOP', 'BALL', 'CLUBS', 'RIBBON'];
  const APP_ID = { FH: 'Tanpa Alat (Floor)', ROPE: 'Tali', HOOP: 'Simpai (Hoop)', BALL: 'Bola', CLUBS: 'Gada (Clubs)', RIBBON: 'Pita (Ribbon)' };
  const BLOB = new Map();      // path -> object URL (sudah di memori)
  const LOADING = new Map();   // path -> Promise
  const PH = new Map();        // athlete id -> data URL
  const ST = { day: null, sel: null, vol: 1, view: 'putar' };
  let audio = null; let fadeT = null; let rafT = null;

  const css = `
  .om{display:grid;grid-template-columns:minmax(0,1fr) 340px;gap:16px;align-items:start}
  @media (max-width:1100px){.om{grid-template-columns:1fr}}
  .om-now{padding:20px}
  .om-top{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-bottom:12px}
  .om-panel{display:inline-flex;align-items:center;justify-content:center;min-width:34px;height:34px;padding:0 10px;border-radius:10px;font-weight:800;font-size:1rem;color:#fff;background:#e9543c}
  .om-panel.B{background:#13284a}
  .om-id{display:grid;grid-template-columns:150px minmax(0,1fr);gap:18px;align-items:center}
  @media (max-width:560px){.om-id{grid-template-columns:96px minmax(0,1fr)}}
  .om-pic{width:100%;aspect-ratio:3/4;object-fit:cover;border-radius:14px;border:1px solid var(--line);background:var(--paper);display:grid;place-items:center}
  .om-pic b{font-size:2rem;font-weight:800;color:var(--ink-2)}
  .om-id h2{margin:4px 0 2px;font-size:clamp(1.3rem,2.6vw,2rem);line-height:1.15;color:var(--ink)}
  .om-id .club{font-weight:700;margin:0}
  .om-id .meta{color:var(--muted);margin:4px 0 0;font-size:.92rem}
  .om-app{display:inline-block;margin-top:10px;padding:6px 12px;border-radius:999px;background:#fdeae4;color:#7d2614;font-weight:800}
  .om-time{display:flex;align-items:baseline;gap:14px;margin:18px 0 6px;flex-wrap:wrap}
  .om-time .rem{font-size:clamp(2.6rem,7vw,4.4rem);font-weight:800;font-variant-numeric:tabular-nums;line-height:1;color:var(--ink)}
  .om-time .tot{color:var(--muted);font-variant-numeric:tabular-nums}
  .om-bar{height:10px;border-radius:99px;background:var(--line);overflow:hidden;cursor:pointer}
  .om-bar i{display:block;height:100%;width:0;background:#e9543c}
  .om-ctl{display:flex;gap:10px;flex-wrap:wrap;margin-top:16px;align-items:center}
  .om-ctl .btn{min-height:52px;font-size:1rem;padding:0 20px}
  .om-ctl .play{min-width:150px}
  .om-vol{display:flex;align-items:center;gap:8px;margin-left:auto;font-size:.85rem;color:var(--muted)}
  .om-vol input{width:130px;accent-color:#e9543c}
  .om-kbd{margin-top:12px;font-size:.78rem;color:var(--muted)}
  .om-kbd kbd{border:1px solid var(--line-2);border-bottom-width:2px;border-radius:5px;padding:0 5px;font:inherit;font-weight:700;color:var(--ink-2);background:#fff}
  .om-warn{margin-top:14px}
  .om-extra{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px;padding-top:14px;border-top:1px solid var(--line)}
  .om-side h3{margin:0 0 8px;font-size:.95rem}
  .om-next{list-style:none;margin:0;padding:0;display:grid;gap:8px}
  .om-next button{width:100%;text-align:left;display:grid;grid-template-columns:30px 40px minmax(0,1fr) auto;gap:10px;align-items:center;border:1px solid var(--line);background:#fff;border-radius:12px;padding:8px 10px;cursor:pointer;font:inherit;color:inherit}
  .om-next button:hover{border-color:#e9543c}
  .om-next button[aria-current=true]{border-color:#e9543c;box-shadow:0 0 0 2px #fdeae4}
  .om-next .om-panel{min-width:30px;height:30px;font-size:.85rem;padding:0}
  .om-next .pic{width:40px;height:40px;border-radius:9px;object-fit:cover;background:var(--paper);display:grid;place-items:center;font-weight:800;font-size:.8rem;color:var(--ink-2);border:1px solid var(--line)}
  .om-next .nm{min-width:0}.om-next .nm b{display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
  .om-next .nm small{color:var(--muted);display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
  .om-dot{width:10px;height:10px;border-radius:50%;background:#2e9e5b}
  .om-dot.load{background:#d9a400}.om-dot.bad{background:#d23b2b}.om-dot.off{background:var(--line-2)}
  .om-tabs{display:flex;gap:6px;margin:0 0 14px;flex-wrap:wrap;align-items:center}
  .om-tabs button{font:inherit;font-weight:700;border:1px solid var(--line);background:#fff;border-radius:10px;padding:8px 14px;cursor:pointer;color:var(--ink-2)}
  .om-tabs button[aria-selected=true]{background:#e9543c;border-color:#e9543c;color:#fff}
  .om-tabs select{margin-left:auto;width:auto;min-width:200px;flex:0 0 auto}
  @media (max-width:560px){.om-tabs select{margin-left:0;width:100%}.om-ctl .btn{flex:1 1 auto}.om-vol{margin-left:0;width:100%}.om-vol input{flex:1}}

  .om-tabs button small{font-weight:600;opacity:.7;margin-left:4px}
  .card.oa{padding:0;overflow:hidden}
  .oa-sum{display:flex;align-items:center;gap:6px;flex-wrap:wrap;margin:-4px 0 12px;font-size:.88rem;font-weight:700;color:var(--ink-2)}
  .oa-k{display:inline-block;width:10px;height:10px;border-radius:3px;margin-left:4px}.oa-k.bad{background:#d23b2b}.oa-k.warn{background:#d9a400}
  .oa-g{display:flex;align-items:center;gap:10px;padding:10px 16px;background:var(--paper);border-bottom:1px solid var(--line);position:sticky;top:0;z-index:1}
  .oa-g .om-panel{min-width:26px;height:26px;font-size:.78rem;padding:0 7px;border-radius:8px}
  .oa-g b{font-size:.92rem}.oa-g span:last-child{color:var(--muted);font-size:.86rem;font-weight:600}
  .oa-r{display:grid;grid-template-columns:34px minmax(220px,1fr) minmax(0,1.6fr) auto auto;gap:16px;align-items:center;padding:9px 16px 9px 13px;border-bottom:1px solid var(--line);border-left:3px solid transparent}
  .oa-r:last-child{border-bottom:0}
  .oa-r.bad{background:#fdeeec;border-left-color:#d23b2b}
  .oa-r.warn{background:#fff6dc;border-left-color:#d9a400}
  .oa-r.done:not(.bad):not(.warn){opacity:.62}
  .oa-no{font-weight:800;color:var(--muted);text-align:right;font-variant-numeric:tabular-nums}
  .oa-who{min-width:0}.oa-who b{display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
  .oa-who small{display:block;color:var(--muted);font-size:.8rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
  .oa-mu{min-width:0;display:flex;flex-wrap:wrap;gap:4px;align-items:center}
  .oa-note{flex-basis:100%;font-size:.8rem;line-height:1.35;font-weight:600}
  .oa-r.bad .oa-note{color:#a8281b}.oa-r.warn .oa-note{color:#7a5600}
  .pill.warn{background:#fdf0c4;color:#7a5600}
  .oa-src{cursor:help}
  .oa-pl{font-size:.8rem}
  @media (max-width:760px){.oa-r{grid-template-columns:28px minmax(0,1fr) auto;row-gap:6px}.oa-mu{grid-column:2 / span 2}.oa-pl{grid-column:2}.oa-r .btn{grid-row:1;grid-column:3}}
    .om-list td{vertical-align:middle}
  .om-list tr.done td{color:var(--muted)}
  .om-prog{font-size:.85rem;color:var(--muted);margin:4px 0 0}
  `;
  const injectCss = () => { if (document.getElementById('om-css')) return; const s = document.createElement('style'); s.id = 'om-css'; s.textContent = css; document.head.appendChild(s); };

  const mmss = (s) => { if (!Number.isFinite(s) || s < 0) return '–:––'; const m = Math.floor(s / 60); const x = Math.floor(s % 60); return m + ':' + String(x).padStart(2, '0'); };
  const ini = (n) => String(n || '').split(/\s+/).filter(Boolean).slice(0, 2).map((x) => x[0]).join('').toUpperCase();
  const wa = (p) => { let d = String(p || '').replace(/[^0-9]/g, ''); if (!d) return ''; if (d.startsWith('0')) d = '62' + d.slice(1); return 'https://wa.me/' + d; };

  async function page(v, ctx) {
    injectCss();
    const { api, esc, dialog, toast, setPageTimer, ME } = ctx;
    let Q = null;
    const load = async (quiet) => {
      try { Q = await api('console_music_queue', { p_day: ST.day }); }
      catch (e) { if (!quiet) v.innerHTML = `<p class="note bad">${esc(e.message)}</p>`; return false; }
      if (!ST.day) ST.day = Q.day;
      build(); return true;
    };

    // ---------- antrean: per panel, urut sesi -> alat -> urutan tampil ----------
    let A = { A: [], B: [] }; let ALL = [];
    function build() {
      const cats = {}; (Q.categories || []).forEach((c) => { cats[c.id] = c; });
      const byS = {}; (Q.entries || []).forEach((e) => { (byS[e.session_id] = byS[e.session_id] || []).push(e); });
      A = { A: [], B: [] };
      (Q.sessions || []).forEach((s) => {
        const ents = byS[s.id] || [];
        const apps = APPS.filter((a) => ents.some((e) => (cats[e.category_id] || {}).apparatus && cats[e.category_id].apparatus.includes(a)));
        apps.forEach((a) => {
          ents.filter((e) => cats[e.category_id] && cats[e.category_id].apparatus.includes(a))
            .sort((p, q) => ((p.app_order && p.app_order[a]) || p.start_order || 999) - ((q.app_order && q.app_order[a]) || q.start_order || 999))
            .forEach((e) => {
              const m = (e.music || {})[a] || {};
              const last = m.last || null;
              (A[s.panel] || (A[s.panel] = [])).push({ key: e.entry_id + '|' + a, e, app: a, m, s, cat: cats[e.category_id],
                no: (e.app_order && e.app_order[a]) || e.start_order, done: e.status === 'dns' || !!(last && last.action !== 'reset'), last });
            });
        });
      });
      ALL = [].concat(A.A || [], A.B || []);
    }
    const nextOf = (p) => (A[p] || []).find((x) => !x.done) || null;
    // panel berikutnya = kebalikan panel yang terakhir diputar; bila habis, panel yang masih ada
    function suggest() {
      const lastPlayed = ALL.filter((x) => x.last && x.last.action === 'play').sort((p, q) => String(q.last.at).localeCompare(String(p.last.at)))[0];
      const order = lastPlayed && lastPlayed.s.panel === 'A' ? ['B', 'A'] : ['A', 'B'];
      for (const p of order) { const n = nextOf(p); if (n) return n; }
      return null;
    }
    const cur = () => ALL.find((x) => x.key === ST.sel) || null;

    // ---------- audio: unduh sekali ke memori ----------
    async function fetchAudio(it) {
      const path = it && it.m && it.m.status === 'ok' && it.m.path;
      if (!path) return null;
      if (BLOB.has(path)) return BLOB.get(path);
      if (LOADING.has(path)) return LOADING.get(path);
      const pr = (async () => {
        const { data, error } = await JO.sb.storage.from('musik').createSignedUrl(path, 4 * 3600);
        if (error) throw error;
        const r = await fetch(data.signedUrl); if (!r.ok) throw new Error('Unduh musik gagal (' + r.status + ')');
        const u = URL.createObjectURL(await r.blob()); BLOB.set(path, u); return u;
      })();
      LOADING.set(path, pr);
      try { return await pr; } catch (e) { LOADING.delete(path); throw e; }
    }
    const state = (it) => {
      if (!it.m || it.m.status !== 'ok' || !it.m.path) return 'bad';
      if (BLOB.has(it.m.path)) return 'ok';
      return 'load';
    };
    function prefetch() {
      const list = [cur()].concat((A.A || []).filter((x) => !x.done).slice(0, 3), (A.B || []).filter((x) => !x.done).slice(0, 3)).filter(Boolean);
      (async () => { for (const it of list) { try { await fetchAudio(it); } catch (e) { /* ditandai merah */ } } drawSide(); })();
    }
    async function loadPhotos(items) {
      const ids = [...new Set(items.flatMap((it) => (it.e.athletes || []).filter((a) => a.has_photo && !PH.has(a.id)).map((a) => a.id)))].slice(0, 30);
      if (!ids.length) return;
      ids.forEach((id) => PH.set(id, ''));
      try { const r = await api('console_music_photos', { p_ids: ids }); Object.entries(r || {}).forEach(([k, u]) => PH.set(k, u)); drawNow(true); drawSide(); } catch (e) { /* tanpa foto */ }
    }
    const picOf = (it, cls) => { const a = (it.e.athletes || [])[0]; const u = a && PH.get(a.id); return u ? `<img class="${cls}" src="${u}" alt="">` : `<span class="${cls}"><b>${esc(ini(it.e.name))}</b></span>`; };

    // ---------- tampilan ----------
    v.innerHTML = `<div class="page-head"><h1>Musik Ritmik</h1></div><div id="omtabs"></div><div id="ombody"><p class="empty"><span class="spinner"></span></p></div>`;
    const tabs = v.querySelector('#omtabs'); const body = v.querySelector('#ombody');
    function drawTabs() {
      const nBad = ALL.filter((x) => x.m.status !== 'ok' || x.m.flagged).length;
      tabs.innerHTML = `<div class="om-tabs" role="tablist">
        <button type="button" role="tab" data-v="putar" aria-selected="${ST.view === 'putar'}">Putar</button>
        <button type="button" role="tab" data-v="semua" aria-selected="${ST.view === 'semua'}">Semua musik (${ALL.length})${nBad ? ` · <span style="color:${ST.view === 'semua' ? '#fff' : '#d23b2b'}">${nBad} bermasalah</span>` : ''}</button>
        ${Q.full && Q.days.length > 1 ? `<select id="omday" aria-label="Hari">${Q.days.map((d) => `<option value="${d}" ${d === ST.day ? 'selected' : ''}>${esc(JO.fmtDate(d))}</option>`).join('')}</select>` : `<span class="small muted" style="margin-left:auto">${esc(JO.fmtDate(Q.day))}</span>`}</div>
        ${Q.day > Q.today ? `<p class="note info small" style="margin:0 0 14px">Uji coba sebelum hari lomba (${esc(JO.fmtDate(Q.day))}). Tanda "sudah diputar" hari ini hanya berlaku hari ini; di hari lomba antrean mulai lagi dari atlet pertama.</p>` : ''}`;
      tabs.querySelectorAll('[data-v]').forEach((b) => b.onclick = () => { ST.view = b.dataset.v; drawTabs(); draw(); });
      const dd = tabs.querySelector('#omday'); if (dd) dd.onchange = async () => { stop(true); ST.day = dd.value; ST.sel = null; await load(); draw(); };
    }
    function draw() { if (ST.view === 'semua') return drawAll(); drawPlayer(); }

    function drawPlayer() {
      if (!ALL.length) { body.innerHTML = '<p class="empty">Belum ada atlet Ritmik di hari ini.</p>'; return; }
      if (!cur()) { const s = suggest(); ST.sel = s ? s.key : ALL[ALL.length - 1].key; }
      body.innerHTML = `<div class="om"><section class="card om-now" id="omnow"></section><aside class="card om-side" id="omside"></aside></div>`;
      drawNow(); drawSide(); prefetch(); loadPhotos([cur()].concat(upcoming()).filter(Boolean));
    }

    function drawNow(keepAudio) {
      const box = body.querySelector('#omnow'); if (!box) return;
      const it = cur(); if (!it) return;
      const playingThis = audio && audio.__key === it.key;
      const ok = it.m.status === 'ok' && it.m.path;
      const meta = [it.cat ? it.cat.name : '', it.s.name, 'Urutan ' + (it.no || '–')].filter(Boolean).join(' · ');
      const ct = it.e.contact || {};
      box.innerHTML = `<div class="om-top"><span class="om-panel ${it.s.panel}">${esc(it.s.panel)}</span><b>Panel ${esc(it.s.panel)}</b>
          ${it.done && it.e.status !== 'dns' ? `<span class="pill ok">Sudah diputar ${it.last ? esc(ctx.dt(it.last.at)) : ''}</span>` : ''}${it.e.status === 'dns' ? '<span class="pill bad">DNS</span>' : ''}
          ${it.m.flagged ? `<span class="pill bad" title="${esc(it.m.flag_note || '')}">Ditandai bermasalah</span>` : ''}</div>
        <div class="om-id">${picOf(it, 'om-pic')}<div><h2>${esc(it.e.name)}</h2><p class="club">${esc(it.e.club || '')}</p><p class="meta">${esc(meta)}</p>
          <span class="om-app">${esc(APP_ID[it.app] || it.app)}</span></div></div>
        ${ok ? `<div class="om-time"><span class="rem" id="omrem">${playingThis ? '' : '–:––'}</span><span class="tot" id="omtot"></span></div>
          <div class="om-bar" id="ombar" title="Geser posisi"><i id="omfill"></i></div>
          <div class="om-ctl"><button type="button" class="btn btn-primary play" id="omplay">Putar</button>
            <button type="button" class="btn btn-ghost" id="omstop">Stop</button>
            <button type="button" class="btn btn-ghost" id="omfade">Fade out</button>
            <button type="button" class="btn btn-ghost" id="omnext">Berikutnya</button>
            <label class="om-vol">Volume <input type="range" id="omvol" min="0" max="1" step="0.05" value="${ST.vol}"></label></div>
          <p class="om-kbd"><kbd>Spasi</kbd> putar/jeda · <kbd>Esc</kbd> stop · <kbd>F</kbd> fade out · <kbd>N</kbd> atlet berikutnya</p>`
          : `<p class="note bad om-warn"><b>Musik belum tersedia.</b> ${esc(it.m.note || (it.m.status === 'pick' ? 'Folder berisi beberapa berkas, belum dipilih.' : 'Salinan belum ada.'))}${it.m.src_url ? ` <a href="${esc(it.m.src_url)}" target="_blank" rel="noopener">Buka tautan asli</a>` : ''}</p>
            <div class="om-ctl"><button type="button" class="btn btn-ghost" id="omnext">Berikutnya</button></div>`}
        ${it.m.flagged ? `<p class="note warn small om-warn">Catatan masalah: ${esc(it.m.flag_note || '')}</p>` : ''}
        ${it.m.source === 'upload' ? `<p class="small muted" style="margin:10px 0 0">Musik pengganti dari venue: ${esc(it.m.file_name || '')}</p>` : ''}
        <div class="om-extra">
          <label class="btn btn-ghost btn-sm" style="cursor:pointer">Ganti MP3<input type="file" id="omfile" accept="audio/*,.mp3,.m4a,.wav" hidden></label>
          ${it.m.flagged ? '<button type="button" class="btn btn-ghost btn-sm" id="omunflag">Hapus tanda masalah</button>' : '<button type="button" class="btn btn-ghost btn-sm" id="omflag">Tandai bermasalah</button>'}
          ${it.done && it.e.status !== 'dns' ? '<button type="button" class="btn btn-ghost btn-sm" id="omreset">Tandai belum diputar</button>' : (it.e.status !== 'dns' ? '<button type="button" class="btn btn-ghost btn-sm" id="omskip">Lewati (tandai selesai)</button>' : '')}
          ${wa(ct.phone) ? `<a class="btn btn-ghost btn-sm" target="_blank" rel="noopener" href="${wa(ct.phone)}">WhatsApp klub${ct.name ? ': ' + esc(ct.name) : ''}</a>` : ''}
        </div>`;
      const q = (s) => box.querySelector(s);
      if (q('#omplay')) {
        q('#omplay').onclick = () => toggle();
        q('#omstop').onclick = () => stop();
        q('#omfade').onclick = () => fade();
        q('#omvol').oninput = (ev) => { ST.vol = Number(ev.target.value); if (audio && !fadeT) audio.volume = ST.vol; };
        q('#ombar').onclick = (ev) => { if (!audio || audio.__key !== it.key || !audio.duration) return; const r = ev.currentTarget.getBoundingClientRect(); audio.currentTime = Math.max(0, Math.min(1, (ev.clientX - r.left) / r.width)) * audio.duration; tick(); };
      }
      if (q('#omnext')) q('#omnext').onclick = () => goNext();
      if (q('#omflag')) q('#omflag').onclick = () => flag(it);
      if (q('#omunflag')) q('#omunflag').onclick = () => act(it, 'unflag');
      if (q('#omskip')) q('#omskip').onclick = () => act(it, 'done').then(() => goNext());
      if (q('#omreset')) q('#omreset').onclick = () => act(it, 'reset');
      q('#omfile').onchange = (ev) => replace(it, ev.target.files[0]);
      if (!keepAudio || !playingThis) { if (ok) loadDur(it); }
      tick();
    }
    async function loadDur(it) {
      const tot = body.querySelector('#omtot');
      try { const u = await fetchAudio(it); const a = new Audio(); a.preload = 'metadata'; a.src = u;
        a.onloadedmetadata = () => { if (cur() && cur().key === it.key) { const t = body.querySelector('#omtot'); const r = body.querySelector('#omrem'); if (t) t.textContent = 'durasi ' + mmss(a.duration); if (r && !(audio && audio.__key === it.key)) r.textContent = mmss(a.duration); } }; }
      catch (e) { if (tot) tot.innerHTML = `<span style="color:#d23b2b">${esc(e.message)}</span>`; }
      drawSide();
    }
    function tick() {
      cancelAnimationFrame(rafT);
      const it = cur(); const rem = body.querySelector('#omrem'); const fill = body.querySelector('#omfill'); const pb = body.querySelector('#omplay');
      if (!it || !audio || audio.__key !== it.key) { if (pb) pb.textContent = 'Putar'; if (fill) fill.style.width = '0'; return; }
      if (rem && audio.duration) rem.textContent = '-' + mmss(audio.duration - audio.currentTime);
      if (fill && audio.duration) fill.style.width = (audio.currentTime / audio.duration * 100) + '%';
      const t = body.querySelector('#omtot'); if (t && audio.duration) t.textContent = mmss(audio.currentTime) + ' / ' + mmss(audio.duration);
      if (pb) pb.textContent = audio.paused ? 'Lanjutkan' : 'Jeda';
      if (!audio.paused) rafT = requestAnimationFrame(tick);
    }
    async function toggle() {
      const it = cur(); if (!it || it.m.status !== 'ok') return;
      if (audio && audio.__key === it.key) { if (audio.paused) { await audio.play(); } else audio.pause(); tick(); return; }
      stop(true);
      let u; try { u = await fetchAudio(it); } catch (e) { toast('Musik tidak bisa dimuat: ' + e.message, 'bad'); return; }
      audio = new Audio(u); audio.__key = it.key; audio.volume = ST.vol;
      audio.onended = () => { tick(); toast('Musik selesai.'); goNext(true); };
      try { await audio.play(); } catch (e) { toast('Browser menolak memutar: ' + e.message, 'bad'); return; }
      tick();
      act(it, 'play', null, true);
    }
    function stop(silent) {
      clearInterval(fadeT); fadeT = null;
      if (audio) { const k = audio.__key; audio.pause(); audio.currentTime = 0; audio = null; if (!silent) { const it = ALL.find((x) => x.key === k); if (it) act(it, 'stop', null, true); } }
      tick();
    }
    function fade() {
      if (!audio || audio.paused || fadeT) return;
      const a = audio; const v0 = a.volume; const t0 = performance.now();
      fadeT = setInterval(() => { const p = Math.min(1, (performance.now() - t0) / 3000); a.volume = v0 * (1 - p); if (p >= 1) { clearInterval(fadeT); fadeT = null; stop(); } }, 50);
    }
    function goNext(afterEnd) {
      const s = suggest(); const c = cur();
      let n = s;
      if (n && c && n.key === c.key) { const i = ALL.indexOf(c); n = ALL.slice(i + 1).find((x) => !x.done) || null; }
      if (!n) { if (!afterEnd) toast('Semua atlet hari ini sudah diputar.'); return; }
      if (!afterEnd) stop(true);
      if (afterEnd && audio) { /* musik sudah selesai */ audio = null; }
      ST.sel = n.key; drawNow(); drawSide(); prefetch(); loadPhotos([n].concat(upcoming()));
    }
    const upcoming = () => [].concat((A.A || []).filter((x) => !x.done).slice(0, 3), (A.B || []).filter((x) => !x.done).slice(0, 3));

    function drawSide() {
      const box = body.querySelector('#omside'); if (!box || ST.view !== 'putar') return;
      const s = suggest();
      const li = (it) => `<li><button type="button" data-k="${it.key}" aria-current="${it.key === ST.sel}">
          <span class="om-panel ${it.s.panel}">${esc(it.s.panel)}</span>${picOf(it, 'pic')}
          <span class="nm"><b>${esc(it.no || '')}. ${esc(it.e.name)}</b><small>${esc(APP_ID[it.app] || it.app)} · ${esc(it.e.club || '')}</small></span>
          <span class="om-dot ${it.m.flagged ? 'bad' : state(it)}" title="${it.m.flagged ? 'Bermasalah' : { ok: 'Siap diputar', load: 'Belum dimuat', bad: 'Musik belum tersedia' }[state(it)]}"></span></button></li>`;
      const col = (p) => { const rest = (A[p] || []).filter((x) => !x.done); const done = (A[p] || []).length - rest.length;
        return (A[p] || []).length ? `<h3 style="margin-top:14px">Panel ${p} <span class="small muted">· ${done}/${(A[p] || []).length} selesai</span></h3>
          <ul class="om-next">${rest.slice(0, 3).map(li).join('') || '<li class="small muted">Selesai semua.</li>'}</ul>` : ''; };
      box.innerHTML = `<h3>Berikutnya</h3>${s ? `<ul class="om-next">${li(s)}</ul>` : '<p class="small muted">Tidak ada lagi.</p>'}${col('A')}${col('B')}
        <p class="om-prog">Titik hijau = musik sudah di memori laptop ini, kuning = belum dimuat, merah = bermasalah.</p>`;
      box.querySelectorAll('[data-k]').forEach((b) => b.onclick = () => { if (audio && !audio.paused && audio.__key !== b.dataset.k) { if (!confirm('Musik masih berputar. Pindah atlet dan hentikan musik?')) return; stop(); } ST.sel = b.dataset.k; drawNow(); drawSide(); prefetch(); loadPhotos([cur()].concat(upcoming()).filter(Boolean)); });
    }

    function drawAll() {
      const flt = ST.flt || 'semua';
      const sev = (it) => (it.m.status !== 'ok' ? 'bad' : it.m.flagged ? 'warn' : '');
      const rows = ALL.filter((x) => flt === 'semua' || (flt === 'masalah' ? !!sev(x) : flt === 'belum' ? !x.done : x.done));
      const nBad = ALL.filter((x) => sev(x) === 'bad').length, nWarn = ALL.filter((x) => sev(x) === 'warn').length;
      let lastG = '';
      const auto = (n) => { const m = /folder: (.*)\. Mohon/.exec(n || ''); return m ? m[1] : ''; };
      const row = (it) => {
        const g = it.s.panel + '|' + it.s.id + '|' + it.app; let head = '';
        if (g !== lastG) { lastG = g; head = `<div class="oa-g"><span class="om-panel ${it.s.panel}">${esc(it.s.panel)}</span><b>${esc(it.s.name)}</b><span>${esc(APP_ID[it.app] || it.app)}</span></div>`; }
        const sv = sev(it); const ap = auto(it.m.note);
        const pills = it.m.status === 'ok'
          ? `<span class="pill ok">Siap</span>${it.m.source === 'upload' ? ' <span class="pill">Pengganti venue</span>' : ''}${ap ? ` <span class="pill oa-src" title="${esc(ap)}">Dari folder klub</span>` : ''}`
          : `<span class="pill bad">${it.m.status === 'pick' ? 'Pilih berkas' : 'Belum ada musik'}</span>`;
        const note = sv === 'bad' ? (it.m.note || '') : sv === 'warn' ? (it.m.flag_note || '') : '';
        const played = it.e.status === 'dns' ? 'DNS' : it.last && it.last.action !== 'reset' ? esc(ctx.dt(it.last.at)) : '';
        return head + `<div class="oa-r ${sv}${it.done ? ' done' : ''}">
          <span class="oa-no">${esc(it.no || '')}</span>
          <span class="oa-who"><b>${esc(it.e.name)}</b><small>${esc(it.e.club || '')} · ${esc(it.cat ? it.cat.name.replace(/^Ritmik /, '') : '')}</small></span>
          <span class="oa-mu">${pills}${sv === 'warn' ? ' <span class="pill warn">Ditandai</span>' : ''}${note ? `<small class="oa-note">${esc(note)}</small>` : ''}</span>
          <span class="oa-pl">${played ? `<span class="pill ok">Diputar ${played}</span>` : ''}</span>
          <button type="button" class="btn btn-ghost btn-sm" data-go="${it.key}">Buka</button></div>`;
      };
      body.innerHTML = `<div class="om-tabs">${[['semua', 'Semua', ALL.length], ['masalah', 'Bermasalah', nBad + nWarn], ['belum', 'Belum diputar', ALL.filter((x) => !x.done).length], ['sudah', 'Sudah diputar', ALL.filter((x) => x.done).length]].map(([k, l, n]) => `<button type="button" data-f="${k}" aria-selected="${flt === k}">${l} <small>${n}</small></button>`).join('')}</div>
        ${nBad || nWarn ? `<p class="oa-sum">${nBad ? `<span class="oa-k bad"></span>${nBad} belum ada musik` : ''}${nBad && nWarn ? ' · ' : ''}${nWarn ? `<span class="oa-k warn"></span>${nWarn} ditandai, perlu dicek` : ''}</p>` : ''}
        <div class="card oa" style="padding:0">${rows.map(row).join('') || '<p class="empty">Tidak ada.</p>'}</div>`;
      body.querySelectorAll('[data-f]').forEach((b) => b.onclick = () => { ST.flt = b.dataset.f; drawAll(); });
      body.querySelectorAll('[data-go]').forEach((b) => b.onclick = () => { ST.sel = b.dataset.go; ST.view = 'putar'; drawTabs(); draw(); });
    }

    // ---------- aksi ----------
    async function act(it, action, note, quiet) {
      try { await api('console_music_act', { p_entry: it.e.entry_id, p_app: it.app, p_action: action, p_note: note || null }); }
      catch (e) { toast(e.message, 'bad'); return; }
      if (action === 'play') { it.last = { action: 'play', at: new Date().toISOString() }; it.done = true; }
      if (action === 'done') { it.last = { action: 'done', at: new Date().toISOString() }; it.done = true; }
      if (action === 'reset') { it.last = { action: 'reset', at: new Date().toISOString() }; it.done = it.e.status === 'dns'; }
      if (action === 'flag') { it.m.flagged = true; it.m.flag_note = note; }
      if (action === 'unflag') { it.m.flagged = false; it.m.flag_note = null; }
      if (!quiet) toast({ flag: 'Ditandai bermasalah.', unflag: 'Tanda masalah dihapus.', done: 'Ditandai selesai.', reset: 'Ditandai belum diputar.' }[action] || 'Tersimpan.');
      drawTabs(); if (ST.view === 'putar') { drawNow(true); drawSide(); } else drawAll();
    }
    async function flag(it) {
      const r = await dialog({ title: 'Tandai musik bermasalah', ok: 'Tandai', okClass: 'btn-bad',
        body: `<p class="small"><b>${esc(it.e.name)}</b> · ${esc(APP_ID[it.app] || it.app)}</p><label class="field"><span class="f">Masalahnya</span><input id="fn" autocomplete="off" placeholder="mis. lagu salah, terpotong, pelatih bawa file baru"></label>`,
        onOk: (d) => { const n = d.querySelector('#fn').value.trim(); if (n.length < 3) throw new Error('Tulis masalahnya singkat.'); return n; } });
      if (r) act(it, 'flag', r);
    }
    async function replace(it, file) {
      if (!file) return;
      if (file.size > 25 * 1024 * 1024) { toast('Berkas terlalu besar (maks 25 MB).', 'bad'); return; }
      const ok = await dialog({ title: 'Ganti musik?', ok: 'Ganti musik', body: `<p>Musik <b>${esc(it.e.name)}</b> · ${esc(APP_ID[it.app] || it.app)} diganti dengan <b>${esc(file.name)}</b> (${(file.size / 1048576).toFixed(1)} MB). Tercatat di log atas nama Anda.</p>` });
      if (!ok) return;
      const ext = (file.name.match(/\.([a-z0-9]{2,4})$/i) || [, 'mp3'])[1].toLowerCase();
      const path = `ganti/${it.e.entry_id}/${it.app}-${Date.now()}.${ext}`;
      try {
        toast('Mengunggah…');
        const { error } = await JO.sb.storage.from('musik').upload(path, file, { contentType: file.type || 'audio/mpeg', upsert: false });
        if (error) throw error;
        await api('console_music_replace', { p_entry: it.e.entry_id, p_app: it.app, p_path: path, p_name: file.name, p_bytes: file.size, p_mime: file.type || 'audio/mpeg' });
        BLOB.set(path, URL.createObjectURL(file));
        Object.assign(it.m, { path, status: 'ok', source: 'upload', file_name: file.name, flagged: false, flag_note: null, note: null });
        toast('Musik diganti.'); drawTabs(); drawNow(); drawSide();
      } catch (e) { toast('Gagal mengganti: ' + (e.message || e), 'bad'); }
    }

    // ---------- pintasan papan ketik ----------
    const onKey = (ev) => {
      if (!document.body.contains(body) || ST.view !== 'putar') return;
      if (ev.target && /^(INPUT|TEXTAREA|SELECT)$/.test(ev.target.tagName) && ev.target.type !== 'range') return;
      if (document.querySelector('dialog[open]')) return;
      if (ev.code === 'Space') { ev.preventDefault(); toggle(); }
      else if (ev.key === 'Escape') { stop(); }
      else if (ev.key === 'f' || ev.key === 'F') { fade(); }
      else if (ev.key === 'n' || ev.key === 'N') { if (audio && !audio.paused) return; goNext(); }
    };
    if (window.__omKey) document.removeEventListener('keydown', window.__omKey);
    window.__omKey = onKey; document.addEventListener('keydown', onKey);

    if (!(await load())) return;
    drawTabs(); draw();
    // segarkan antrean tiap 30 detik (satu panggilan ringan) tanpa mengganggu musik yang berputar
    setPageTimer(async () => {
      if (!document.body.contains(body)) return;
      const keep = ST.sel; if (await load(true)) { ST.sel = keep; drawTabs(); if (ST.view === 'putar') { drawNow(true); drawSide(); } else drawAll(); }
    }, 30000);
  }

  window.JO_MOD = window.JO_MOD || {};
  window.JO_MOD['operator-musik'] = { page };
})();
