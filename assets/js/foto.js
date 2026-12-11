/* =====================================================================
   Jabar Open 2026 — Mode foto (konsol panitia, owner/superadmin/admin), 11 Des 2026
   Foto atlet di depan TV setelah pertandingan. Hanya HASIL RESMI (kategori yang hasilnya sudah
   dipublikasikan TD, sama dengan hasil.html). Operator mencari atlet, memilih satu prestasi
   (serba bisa, medali alat, Achievement) atau foto podium satu kategori.
   Dua cara ke layar:
   1) TV sendiri: peramban TV membuka foto.html dan menampilkan kode 6 angka; operator (HP/laptop)
      mengetik kode itu di sini. Pesan lewat kanal Realtime publik "jo-foto:<kode>". Yang dikirim hanya
      PERMINTAAN (kategori, entri, prestasi) + tautan pas foto; layar menyusun isinya sendiri dari hasil
      resmi (foto-data.js), jadi kode yang tertebak pun hanya bisa menampilkan hasil resmi.
   2) Laptop di HDMI: "Buka layar foto" membuka jendela kedua; pesan lewat BroadcastChannel "jo-foto".
   Pas foto: dibuka dengan sesi panitia (console_athlete_files + tautan bertanda tangan 15 menit);
   tidak ada login di TV. Keputusan PM 11 Des 2026: pas foto semua usia boleh tampil (layar sementara).
   ===================================================================== */
(function () {
  'use strict';
  const LS = 'jo_foto_tv';
  const chan = ('BroadcastChannel' in window) ? new BroadcastChannel('jo-foto') : null;
  // status bersama antarhalaman konsol
  const S = { req: { kind: 'blank' }, payload: { kind: 'blank' }, code: '', ch: null, seen: 0, waiting: false, onStatus: null, resend: null };
  try { S.code = localStorage.getItem(LS) || ''; } catch (e) { /* abaikan */ }
  if (chan) chan.onmessage = (e) => { if (e.data && e.data.type === 'hello') chan.postMessage({ type: 'show', payload: S.payload }); };

  const loadData = (ver) => window.JO_FOTO ? Promise.resolve() : new Promise((res, rej) => {
    const s = document.createElement('script'); s.src = `../assets/js/foto-data.js?v=${ver}`;
    s.onload = () => res(); s.onerror = () => rej(new Error('berkas foto-data tidak bisa dimuat')); document.head.appendChild(s);
  });

  const status = () => { if (S.onStatus) S.onStatus(); };
  function tvConnect(code) {
    tvDisconnect();
    S.code = code; try { localStorage.setItem(LS, code); } catch (e) { /* abaikan */ }
    S.seen = 0; S.waiting = true; status();
    const ch = JO.sb.channel('jo-foto:' + code, { config: { broadcast: { self: false } } });
    S.ch = ch;
    ch.on('broadcast', { event: 'hello' }, () => { const fresh = !S.seen; S.seen = Date.now(); S.waiting = false; status(); if (!fresh && S.resend) S.resend(); })
      .on('broadcast', { event: 'ack' }, (m) => { S.seen = Date.now(); S.waiting = false; if (m.payload && m.payload.ok === false) JO.toast('TV belum menemukan hasil ini. Coba lagi sebentar.', 'bad'); status(); })
      .subscribe((st) => { if (st === 'SUBSCRIBED') ch.send({ type: 'broadcast', event: 'ping', payload: {} }); });
    setTimeout(() => { if (S.ch === ch && !S.seen) { S.waiting = false; status(); } }, 7000);
  }
  function tvDisconnect() {
    if (S.ch) { try { JO.sb.removeChannel(S.ch); } catch (e) { /* abaikan */ } }
    S.ch = null; S.seen = 0; S.waiting = false;
  }
  function deliver(req, payload) {
    S.req = req; S.payload = payload;
    if (chan) chan.postMessage({ type: 'show', payload });
    if (S.ch) S.ch.send({ type: 'broadcast', event: 'show', payload: { req } });
  }

  async function page(v, ctx) {
    const { api, esc, signed, toast, version } = ctx;
    await loadData(version);
    const F = window.JO_FOTO;
    let cats = [], cfg = {};
    const load = async () => {
      const [res, c] = await Promise.all([api('public_results', { p_discipline: null }), api('public_config').catch(() => ({}))]);
      cats = res || []; cfg = c || {};
    };
    await load();
    const appName = F.appNamer(cfg);
    const photoCache = {};
    const photoOf = async (athleteId) => {
      if (!athleteId) return null;
      const hit = photoCache[athleteId]; if (hit && Date.now() - hit.t < 10 * 60000) return hit.url;   // tautan berlaku 15 menit
      let url = null;
      try { const R = await api('console_athlete_files', { p_athlete: athleteId }); url = R.files && R.files.photo ? await signed('dokumen', R.files.photo) : null; } catch (e) { url = null; }
      photoCache[athleteId] = { url, t: Date.now() };
      return url;
    };
    // permintaan + pas foto terbaru → kirim ke laptop (BroadcastChannel) dan TV (kode)
    const show = async (req) => {
      const c = cats.find((x) => String(x.category_id) === String(req.c));
      const rows = !c ? [] : req.kind === 'solo' ? (c.results || []).filter((r) => String(r.entry_id) === String(req.e)) : req.kind === 'podium' ? F.podiumRows(c) : [];
      const ph = {};
      for (const r of rows) { const id = F.firstId(r); const u = await photoOf(id); if (u) ph[id] = u; }
      const full = Object.assign({}, req, { ph });
      const payload = F.build(cats, cfg, full);
      if (!payload) { toast('Hasil ini tidak ditemukan.', 'bad'); return false; }
      deliver(full, payload);
      return true;
    };
    S.resend = () => { if (S.req.kind !== 'blank') show(S.req); else deliver(S.req, S.payload); };

    let q = '', dsc = '';
    const tvLine = () => {
      if (!S.ch) return `<span class="small muted">Belum terhubung ke TV.</span>`;
      if (S.seen) return `<span class="small" style="color:#16794c"><b>Terhubung ke TV</b> · kode ${esc(S.code)}</span> <button class="btn btn-ghost btn-sm" id="tv-off">Putuskan</button>`;
      if (S.waiting) return `<span class="small muted">Menghubungi TV dengan kode ${esc(S.code)}…</span>`;
      return `<span class="small" style="color:#b42318">TV dengan kode ${esc(S.code)} belum menjawab. Cek kodenya dan pastikan foto.html terbuka di TV.</span> <button class="btn btn-ghost btn-sm" id="tv-off">Batal</button>`;
    };
    const nowLine = () => S.payload.kind === 'blank' ? 'Layar: kosong (logo Jabar Open)' : 'Sedang tampil: ' + esc(S.payload.title || '');
    const bindOff = () => { const b = v.querySelector('#tv-off'); if (b) b.onclick = () => { tvDisconnect(); S.code = ''; try { localStorage.removeItem(LS); } catch (e) { /* abaikan */ } draw(); }; };
    S.onStatus = () => { const el = v.querySelector('#tv-st'); if (el) { el.innerHTML = tvLine(); bindOff(); } else S.onStatus = null; };

    const draw = () => {
      const qq = q.trim().toLowerCase();
      const list = cats.filter((c) => !dsc || c.discipline === dsc).map((c) => {
        const rows = (c.results || []).filter((r) => !qq || F.nameOf(r).toLowerCase().includes(qq) || String(r.club || '').toLowerCase().includes(qq));
        return { c, rows };
      }).filter((x) => x.rows.length);
      v.innerHTML = `<h1>Mode foto</h1>
        <p class="muted">Foto atlet di depan TV setelah pertandingan. Hanya hasil resmi (kategori yang hasilnya sudah dipublikasikan).</p>
        <section class="card">
          <h3 style="margin:0 0 6px">Layar foto</h3>
          <p class="small muted" style="margin:0 0 10px">Di TV, buka <b>gimnastikjabaropen2026.com/foto.html</b>. TV menampilkan kode 6 angka; ketik kode itu di sini.</p>
          <div class="row" style="gap:8px;flex-wrap:wrap;align-items:center">
            <input id="tv-code" inputmode="numeric" autocomplete="off" maxlength="6" placeholder="Kode TV" value="${esc(S.code)}" style="width:130px;font-size:18px;letter-spacing:.15em">
            <button class="btn btn-primary btn-sm" id="tv-go">Hubungkan</button>
            <span id="tv-st">${tvLine()}</span></div>
          <div class="row" style="gap:8px;flex-wrap:wrap;align-items:center;margin-top:12px;padding-top:12px;border-top:1px solid var(--line,#e2e8f1)">
            <button class="btn btn-ghost btn-sm" id="blank">Kosongkan layar</button>
            <button class="btn btn-ghost btn-sm" id="open">Laptop di HDMI: buka layar foto</button>
            <button class="btn btn-ghost btn-sm" id="reload">Muat ulang hasil</button></div>
          <p class="small" id="now" style="margin:10px 0 0">${nowLine()}</p></section>
        <section class="card" style="margin-top:14px"><div class="row" style="gap:8px;flex-wrap:wrap">
          <input id="q" placeholder="Cari nama atlet atau klub" value="${esc(q)}" style="flex:1;min-width:200px">
          <select id="d"><option value="">Semua disiplin</option>${Object.keys(F.DN).map((k) => `<option value="${k}" ${dsc === k ? 'selected' : ''}>${F.DN[k]}</option>`).join('')}</select></div>
          ${!cats.length ? '<p class="empty" style="margin-top:14px">Belum ada hasil resmi. Kategori muncul di sini setelah TD mengonfirmasi dan mempublikasikan hasilnya.</p>' :
            !list.length ? '<p class="empty" style="margin-top:14px">Tidak ada yang cocok.</p>' :
            list.map(({ c, rows }) => `<div style="margin-top:16px"><div class="row" style="justify-content:space-between;gap:8px;flex-wrap:wrap">
              <h3 style="margin:0">${esc(F.DN[c.discipline] || '')} · ${esc(c.name_id)}</h3>
              <button class="btn btn-ghost btn-sm" data-pod="${c.category_id}">Foto podium (juara 1–3)</button></div>
              <div class="table-wrap" style="margin-top:6px"><table class="tbl"><tbody>${rows.slice(0, qq ? 999 : 12).map((r) => {
                const fs = F.feats(c, r, appName);
                return `<tr><td style="width:44px" class="small">${r.rank ? '#' + r.rank : '–'}</td><td><b>${esc(F.nameOf(r))}</b><div class="small muted">${esc(r.club || '')}</div></td>
                  <td>${fs.map((f) => `<button class="btn btn-sm ${f.medal === 'emas' ? 'btn-primary' : 'btn-ghost'}" style="margin:2px" data-c="${c.category_id}" data-e="${esc(r.entry_id)}" data-f="${esc(f.id)}">${esc(f.text)}</button>`).join('') || '<span class="small muted">–</span>'}</td></tr>`;
              }).join('')}</tbody></table></div>${!qq && rows.length > 12 ? `<p class="small muted">${rows.length - 12} atlet lain: ketik nama untuk mencari.</p>` : ''}</div>`).join('')}</section>`;
      const on = (s, fn) => { const el = v.querySelector(s); if (el) el.onclick = fn; };
      bindOff();
      const ci = v.querySelector('#tv-code');
      const go = () => { const code = ci.value.replace(/\D/g, ''); if (code.length !== 6) { toast('Kode TV terdiri dari 6 angka.', 'bad'); return; } tvConnect(code); };
      on('#tv-go', go); ci.onkeydown = (e) => { if (e.key === 'Enter') go(); };
      on('#open', () => { const w = window.open('../foto.html', 'jofoto', 'popup,width=1280,height=720'); if (!w) toast('Jendela diblokir peramban. Izinkan pop-up untuk situs ini.', 'bad'); else setTimeout(() => chan && chan.postMessage({ type: 'show', payload: S.payload }), 1200); });
      on('#blank', () => { deliver({ kind: 'blank' }, { kind: 'blank' }); draw(); });
      on('#reload', async () => { await load(); toast('Hasil resmi dimuat ulang.'); draw(); });
      const qi = v.querySelector('#q'); qi.oninput = () => { q = qi.value; const pos = qi.selectionStart; draw(); const n = v.querySelector('#q'); n.focus(); n.setSelectionRange(pos, pos); };
      v.querySelector('#d').onchange = (e) => { dsc = e.target.value; draw(); };
      v.querySelectorAll('[data-e]').forEach((b) => b.onclick = async () => {
        b.disabled = true;
        if (await show({ kind: 'solo', c: b.dataset.c, e: b.dataset.e, f: b.dataset.f })) toast('Tampil di layar foto.');
        draw();
      });
      v.querySelectorAll('[data-pod]').forEach((b) => b.onclick = async () => {
        const c = cats.find((x) => String(x.category_id) === b.dataset.pod);
        if (!F.podiumRows(c).length) { toast('Kategori ini tidak punya juara 1–3 (mis. Achievement atau eksibisi).', 'bad'); return; }
        b.disabled = true;
        if (await show({ kind: 'podium', c: b.dataset.pod })) toast('Podium tampil di layar foto.');
        draw();
      });
    };
    if (S.code && !S.ch) tvConnect(S.code);
    draw();
  }

  window.JO_MOD = window.JO_MOD || {};
  window.JO_MOD.foto = { page };
})();
