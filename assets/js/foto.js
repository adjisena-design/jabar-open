/* =====================================================================
   Jabar Open 2026 — Mode foto (konsol panitia, owner/superadmin/admin), 11 Des 2026
   Foto atlet di depan TV setelah pertandingan. Hanya HASIL RESMI (kategori yang hasilnya sudah
   dipublikasikan TD, sama dengan hasil.html). Operator mencari atlet, memilih satu prestasi
   (serba bisa, medali alat, Achievement) atau foto podium satu kategori; layar foto di TV
   (foto.html, jendela kedua) berganti seketika lewat BroadcastChannel di peramban yang sama.
   Pas foto: dibuka dengan sesi panitia (console_athlete_files + tautan bertanda tangan 15 menit);
   keputusan PM 11 Des 2026: pas foto semua usia boleh tampil di layar ini (layar sementara).
   ===================================================================== */
(function () {
  'use strict';
  const DN = { MAG: 'Artistik Putra', WAG: 'Artistik Putri', RG: 'Ritmik', AER: 'Aerobik' };
  const MEDAL = { emas: 'Emas', perak: 'Perak', perunggu: 'Perunggu' };
  const f3 = (v) => (v == null ? '–' : Number(v).toFixed(3));
  const chan = ('BroadcastChannel' in window) ? new BroadcastChannel('jo-foto') : null;
  let last = { kind: 'blank' };
  const send = (p) => { last = p; if (chan) chan.postMessage({ type: 'show', payload: p }); };
  if (chan) chan.onmessage = (e) => { if (e.data && e.data.type === 'hello') chan.postMessage({ type: 'show', payload: last }); };

  async function page(v, ctx) {
    const { api, esc, signed, toast } = ctx;
    const [res, cfg] = await Promise.all([api('public_results', { p_discipline: null }), api('public_config').catch(() => ({}))]);
    const DISC = Object.fromEntries(((cfg && cfg.disciplines) || []).map((d) => [d.code, d]));
    const appName = (disc, code) => { const a = ((DISC[disc] || {}).apparatus || []).find((y) => y.code === code); return a ? a.id : code; };
    const cats = res || [];
    const photoCache = {};
    const photoOf = async (athleteId) => {
      if (!athleteId) return null;
      const hit = photoCache[athleteId]; if (hit && Date.now() - hit.t < 10 * 60000) return hit.url;   // tautan berlaku 15 menit
      let url = null;
      try { const F = await api('console_athlete_files', { p_athlete: athleteId }); url = F.files && F.files.photo ? await signed('dokumen', F.files.photo) : null; } catch (e) { url = null; }
      photoCache[athleteId] = { url, t: Date.now() };
      return url;
    };
    const nameOf = (r) => (r.athletes || []).map((a) => a.name).join(' & ');
    // semua prestasi satu baris hasil, terpenting dulu
    const feats = (c, r) => {
      const out = [];
      if (r.ach_medal) out.push({ k: 'ach', medal: r.ach_medal, label: 'Achievement', score: r.ach_score, text: 'Achievement · ' + MEDAL[r.ach_medal] });
      if (r.medal || r.award_rank) out.push({ k: 'aa', medal: r.medal, place: r.award_rank, label: (c.apparatus || []).length > 1 ? 'Serba Bisa' : appName(c.discipline, (c.apparatus || [])[0]), score: r.total,
        text: ((c.apparatus || []).length > 1 ? 'Serba Bisa' : appName(c.discipline, (c.apparatus || [])[0])) + ' · ' + (r.medal ? MEDAL[r.medal] : 'Peringkat ' + r.award_rank) });
      Object.keys(r.app_medals || {}).forEach((code) => out.push({ k: 'app', medal: r.app_medals[code], label: appName(c.discipline, code), score: (r.scores || {})[code], text: appName(c.discipline, code) + ' · ' + MEDAL[r.app_medals[code]] }));
      if (!out.length && r.rank) out.push({ k: 'aa', place: r.rank, label: 'Serba Bisa', score: r.total, text: 'Peringkat ' + r.rank });
      return out;
    };
    const catOut = (c) => ({ name: c.name_id, discipline: c.discipline, disc_name: DN[c.discipline] || '' });

    let q = '', dsc = '';
    const draw = () => {
      const qq = q.trim().toLowerCase();
      const list = cats.filter((c) => !dsc || c.discipline === dsc).map((c) => {
        const rows = (c.results || []).filter((r) => !qq || nameOf(r).toLowerCase().includes(qq) || String(r.club || '').toLowerCase().includes(qq));
        return { c, rows };
      }).filter((x) => x.rows.length);
      v.innerHTML = `<h1>Mode foto</h1>
        <p class="muted">Foto atlet di depan TV setelah pertandingan. Hanya hasil resmi (kategori yang hasilnya sudah dipublikasikan).</p>
        <section class="card"><div class="row" style="gap:8px;flex-wrap:wrap;align-items:center">
          <button class="btn btn-primary btn-sm" id="open">Buka layar foto</button>
          <button class="btn btn-ghost btn-sm" id="blank">Kosongkan layar</button>
          <span class="small muted">Seret jendela layar foto ke TV, lalu klik dua kali di jendela itu untuk layar penuh. Pilihan di bawah langsung tampil di sana.</span></div>
          <p class="small" id="now" style="margin:10px 0 0">${last.kind === 'blank' ? 'Layar: kosong (logo Jabar Open)' : 'Sedang tampil: ' + esc(last.title || '')}</p></section>
        <section class="card" style="margin-top:14px"><div class="row" style="gap:8px;flex-wrap:wrap">
          <input id="q" placeholder="Cari nama atlet atau klub" value="${esc(q)}" style="flex:1;min-width:220px">
          <select id="d"><option value="">Semua disiplin</option>${Object.keys(DN).map((k) => `<option value="${k}" ${dsc === k ? 'selected' : ''}>${DN[k]}</option>`).join('')}</select></div>
          ${!cats.length ? '<p class="empty" style="margin-top:14px">Belum ada hasil resmi. Kategori muncul di sini setelah TD mengonfirmasi dan mempublikasikan hasilnya.</p>' :
            !list.length ? '<p class="empty" style="margin-top:14px">Tidak ada yang cocok.</p>' :
            list.map(({ c, rows }) => `<div style="margin-top:16px"><div class="row" style="justify-content:space-between;gap:8px;flex-wrap:wrap">
              <h3 style="margin:0">${esc(DN[c.discipline] || '')} · ${esc(c.name_id)}</h3>
              <button class="btn btn-ghost btn-sm" data-pod="${c.category_id}">Foto podium (juara 1–3)</button></div>
              <div class="table-wrap" style="margin-top:6px"><table class="tbl"><tbody>${rows.slice(0, qq ? 999 : 12).map((r) => {
                const fs = feats(c, r);
                return `<tr><td style="width:44px" class="small">${r.rank ? '#' + r.rank : '–'}</td><td><b>${esc(nameOf(r))}</b><div class="small muted">${esc(r.club || '')}</div></td>
                  <td>${fs.map((f, i) => `<button class="btn btn-sm ${f.medal === 'emas' ? 'btn-primary' : 'btn-ghost'}" style="margin:2px" data-c="${c.category_id}" data-e="${esc(r.entry_id)}" data-i="${i}">${esc(f.text)}</button>`).join('') || '<span class="small muted">–</span>'}</td></tr>`;
              }).join('')}</tbody></table></div>${!qq && rows.length > 12 ? `<p class="small muted">${rows.length - 12} atlet lain: ketik nama untuk mencari.</p>` : ''}</div>`).join('')}</section>`;
      const on = (s, fn) => { const el = v.querySelector(s); if (el) el.onclick = fn; };
      on('#open', () => { const w = window.open('../foto.html', 'jofoto', 'popup,width=1280,height=720'); if (!w) toast('Jendela diblokir peramban. Izinkan pop-up untuk situs ini.', 'bad'); else setTimeout(() => send(last), 1200); });
      on('#blank', () => { send({ kind: 'blank' }); draw(); });
      const qi = v.querySelector('#q'); qi.oninput = () => { q = qi.value; const pos = qi.selectionStart; draw(); const n = v.querySelector('#q'); n.focus(); n.setSelectionRange(pos, pos); };
      v.querySelector('#d').onchange = (e) => { dsc = e.target.value; draw(); };
      v.querySelectorAll('[data-e]').forEach((b) => b.onclick = async () => {
        const c = cats.find((x) => String(x.category_id) === b.dataset.c); const r = c.results.find((x) => String(x.entry_id) === b.dataset.e); const f = feats(c, r)[Number(b.dataset.i)];
        b.disabled = true;
        const photo = await photoOf((r.athletes || [])[0] && r.athletes[0].id);
        send({ kind: 'solo', title: nameOf(r) + ' · ' + f.text, cat: catOut(c), items: [{ name: nameOf(r), club: r.club, photo, medal: f.medal || null, place: f.place || null, label: f.label, score: f3(f.score), ach: f.k === 'ach' }] });
        toast('Tampil di layar foto.'); draw();
      });
      v.querySelectorAll('[data-pod]').forEach((b) => b.onclick = async () => {
        const c = cats.find((x) => String(x.category_id) === b.dataset.pod);
        const top = (c.results || []).filter((r) => r.medal).sort((a, z) => (a.award_rank || 9) - (z.award_rank || 9)).slice(0, 3);
        if (!top.length) { toast('Kategori ini tidak punya juara 1–3 (mis. Achievement atau eksibisi).', 'bad'); return; }
        b.disabled = true;
        const items = [];
        for (const r of top) items.push({ name: nameOf(r), club: r.club, photo: await photoOf((r.athletes || [])[0] && r.athletes[0].id), medal: r.medal, place: r.award_rank, score: f3(r.total) });
        send({ kind: 'podium', title: 'Podium ' + c.name_id, cat: catOut(c), label: (c.apparatus || []).length > 1 ? 'Serba Bisa' : appName(c.discipline, (c.apparatus || [])[0]), items });
        toast('Podium tampil di layar foto.'); draw();
      });
    };
    draw();
  }

  window.JO_MOD = window.JO_MOD || {};
  window.JO_MOD.foto = { page };
})();
