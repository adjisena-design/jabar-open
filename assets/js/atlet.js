/* Jabar Open 2026 — direktori atlet publik (dibuka otomatis 12 Des 2026 atau dari konsol) */
(function () {
  'use strict';
  const { t, esc, rpc } = JO;
  JO.addDict({
    at_title: ['Atlet', 'Athletes'],
    at_lead: ['Atlet dan tim beregu yang terdaftar penuh di Jabar Open 2026. Ketuk kartu untuk melihat profil, jadwal tampil, dan hasil.', 'Fully registered athletes and teams at Jabar Open 2026. Once the competition schedule or results are announced, tap a card to see start times and medals.'],
    at_soon_t: ['Segera hadir', 'Coming soon'],
    at_soon_d: ['Halaman ini sedang disiapkan. Pantau Instagram @gimnastikjabar.', 'This page is being prepared. Follow Instagram @gimnastikjabar.'],
    at_q: ['Nama atlet, tim, atau klub', 'Athlete, team or club name'],
    at_all_disc: ['Semua disiplin', 'All disciplines'], at_all_region: ['Semua kab/kota', 'All regencies/cities'],
    at_all_club: ['Semua klub', 'All clubs'], at_all_gender: ['Putra dan putri', 'Men and women'],
    at_m: ['Putra', 'Men'], at_f: ['Putri', 'Women'], at_x: ['Campuran', 'Mixed'],
    at_reset: ['Hapus saringan', 'Clear filters'],
    at_count: ['{a} atlet · {t} tim beregu', '{a} athletes · {t} teams'],
    at_count_a: ['{a} atlet', '{a} athletes'],
    at_none: ['Tidak ada atlet yang cocok dengan pencarian ini.', 'No athletes match this search.'],
    at_more: ['Muat lebih banyak', 'Load more'], at_shown: ['{n} dari {t} ditampilkan', 'Showing {n} of {t}'],
    at_team: ['Tim beregu', 'Team'], at_members: ['Anggota', 'Members'],
    at_view: ['Lihat jadwal & hasil', 'See schedule & results'],
    at_close: ['Tutup', 'Close'],
    at_sched: ['Jadwal', 'Schedule'], at_result: ['Hasil', 'Result'],
    at_session: ['Sesi', 'Session'], at_group: ['Grup', 'Group'], at_order: ['Urutan', 'Order'],
    at_rank: ['Peringkat {r}', 'Place {r}'], at_score: ['Nilai {s}', 'Score {s}'],
    at_pri: ['Priangan: peringkat {r}', 'Priangan: place {r}'],
    at_team_only: ['Khusus beregu', 'Team only'], at_dns: ['Tidak tampil', 'Did not start'],
    at_pending: ['Jadwal kategori ini belum diumumkan.', 'The schedule for this category has not been announced.'],
    at_exh: ['Eksibisi', 'Exhibition'], at_app_medals: ['Medali alat', 'Apparatus medals'],
    at_team_result: ['Hasil tim', 'Team result'], at_trophy: ['Piala', 'Trophy'],
    at_pdp: ['Pas foto atlet berusia di bawah 10 tahun tidak ditampilkan untuk melindungi data pribadi anak, sesuai UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi.', 'Photos of athletes under 10 are not shown, to protect children\'s personal data under Indonesian Law No. 27 of 2022 on Personal Data Protection.'],
    at_pdp_card: ['Foto disembunyikan · UU PDP', 'Photo hidden · data protection'],
    at_err: ['Data tidak bisa dimuat. Coba lagi.', 'Could not load the data. Please try again.'],
    at_age: ['{n} tahun', '{n} years old'], at_age_note: ['usia pada tahun kompetisi', 'age in competition year'],
    at_compete: ['Bertanding di', 'Competing in'], at_open: ['Lihat profil', 'View profile'],
    at_sched_wait: ['Menyusul setelah start list diumumkan.', 'Follows once the start list is published.'],
    at_res_wait: ['Menyusul setelah hasil diumumkan.', 'Follows once results are published.'],
    at_scores: ['Nilai per alat', 'Scores by apparatus'], at_total: ['Total', 'Total'],
  });
  const DISC = { MAG: ['Artistik Putra', "Men's Artistic"], WAG: ['Artistik Putri', "Women's Artistic"], RG: ['Ritmik', 'Rhythmic'], AER: ['Aerobik', 'Aerobic'] };
  const disc = (k) => (DISC[k] ? DISC[k][JO.lang === 'en' ? 1 : 0] : k);
  const gen = (g) => t(g === 'M' ? 'at_m' : g === 'F' ? 'at_f' : 'at_x');
  const PAGE = 24;
  const app = document.getElementById('app');
  const F = { q: '', discipline: '', region: '', club: '', gender: '' };
  let items = [], total = 0, nA = 0, nT = 0, filters = { regions: [], clubs: [] }, busy = false, reqId = 0;

  const initials = (n) => n.split(/\s+/).filter(Boolean).slice(0, 2).map((w) => w[0]).join('').toUpperCase();
  const icTeam = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><circle cx="8" cy="8" r="3"/><circle cx="16.5" cy="8.5" r="2.5"/><path d="M2.5 19c.6-3.2 2.8-5 5.5-5s4.9 1.8 5.5 5M14 14.3c.8-.4 1.6-.6 2.5-.6 2.3 0 4.2 1.6 4.8 4.3"/></svg>';
  const icPin = '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path d="M8 14.5s4.5-4.2 4.5-7.7A4.5 4.5 0 0 0 3.5 6.8c0 3.5 4.5 7.7 4.5 7.7z"/><circle cx="8" cy="6.8" r="1.6"/></svg>';
  const icLock = '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><rect x="3.5" y="7" width="9" height="6.5" rx="1.5"/><path d="M5.5 7V5a2.5 2.5 0 0 1 5 0v2"/></svg>';
  const icChev = '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M6 3.5L10.5 8 6 12.5"/></svg>';

  // nama kategori tanpa awalan disiplin (disiplin sudah tertulis di baris atas kartu)
  function shortCat(c, d) {
    const pre = DISC[d] ? DISC[d][JO.lang === 'en' ? 1 : 0] : '';
    return pre && c.toLowerCase().startsWith(pre.toLowerCase() + ' ') ? c.slice(pre.length + 1) : c;
  }
  function pdpBadge() {
    return `<span class="av-lock" tabindex="0" role="img" aria-label="${esc(t('at_pdp'))}" data-tip="${esc(t('at_pdp_card'))}">${icLock}</span>`;
  }
  function card(x) {
    const cats = JO.lang === 'en' ? x.cats_en : x.cats_id;
    const av = x.kind === 'team' ? `<span class="av av-team">${icTeam}</span>`
      : x.photo ? `<img class="av" src="${esc(x.photo)}" alt="" loading="lazy" width="104" height="104">` : `<span class="av av-ini" aria-hidden="true">${esc(initials(x.name))}</span>`;
    const avw = `<span class="avw">${av}${x.photo_hidden ? pdpBadge() : ''}</span>`;
    const second = x.kind === 'team' ? (x.members || []).join(', ') : x.region;
    const allCats = (cats || []).join(' · ');
    const inner = `${avw}<div class="ac-body">
        <h2 class="ac-name" title="${esc(x.name)}">${esc(x.name)}</h2>
        <p class="ac-club" title="${esc(x.club)}">${esc(x.club)}</p>
        <p class="ac-city" title="${esc(second)}">${x.kind === 'team' ? `<span class="sr-only">${esc(t('at_members'))}: </span>` : icPin}${esc(second)}</p>
        <p class="ac-cat" title="${esc(allCats)}"><span>${esc((cats || [])[0] || '')}${(cats || []).length > 1 ? ` <b>+${cats.length - 1}</b>` : ''}</span></p>
      </div>`;
    return x.has_detail
      ? `<li><button type="button" class="acard is-link" data-kind="${x.kind}" data-id="${esc(x.id)}" aria-haspopup="dialog" aria-label="${esc(t('at_open') + ': ' + x.name)}">${inner}<span class="ac-chev" aria-hidden="true">${icChev}</span></button></li>`
      : `<li><div class="acard">${inner}</div></li>`;
  }

  function opts(list, cur, allKey) {
    return `<option value="">${esc(t(allKey))}</option>` + list.map((o) => `<option value="${esc(o.v)}" ${o.v === cur ? 'selected' : ''}>${esc(o.l)}</option>`).join('');
  }
  function clubList() {
    return filters.clubs.filter((c) => !F.region || c.region === F.region).map((c) => ({ v: c.name, l: c.name }));
  }
  function countLine() {
    if (!total) return '';
    return esc(nT ? t('at_count', { a: nA, t: nT }) : t('at_count_a', { a: nA }));
  }
  function listHtml() {
    if (!items.length) return `<p class="empty">${esc(t('at_none'))}</p>`;
    return `<ul class="agrid">${items.map(card).join('')}</ul>
      ${items.length < total ? `<div class="amore"><p class="tiny muted">${esc(t('at_shown', { n: items.length, t: total }))}</p><button type="button" class="btn btn-ghost" id="more">${esc(t('at_more'))}</button></div>` : ''}`;
  }
  function drawList() {
    app.querySelector('#acount').innerHTML = countLine();
    const box = app.querySelector('#alist');
    box.innerHTML = listHtml();
    box.querySelectorAll('[data-kind]').forEach((b) => b.onclick = (e) => { if (e.target.closest('.av-lock')) return; openDetail(b.dataset.kind, b.dataset.id, b); });
    const m = box.querySelector('#more');
    if (m) m.onclick = () => load(true);
  }

  function render() {
    const any = F.q || F.discipline || F.region || F.club || F.gender;
    app.innerHTML = `<div class="page-head"><h1>${esc(t('at_title'))}</h1><p>${esc(t('at_lead'))}</p><p class="apdp small">${icLock}<span>${esc(t('at_pdp'))}</span></p></div>
      <section class="afilter" aria-label="${esc(t('at_q'))}">
        <div class="aq"><svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="9" cy="9" r="6"/><path d="M14 14l4 4"/></svg>
          <label class="sr-only" for="aq">${esc(t('at_q'))}</label><input id="aq" type="search" placeholder="${esc(t('at_q'))}" value="${esc(F.q)}" autocomplete="off"></div>
        <div class="asel">
          <select id="fd" aria-label="${esc(t('at_all_disc'))}">${opts(Object.keys(DISC).map((k) => ({ v: k, l: disc(k) })), F.discipline, 'at_all_disc')}</select>
          <select id="fr" aria-label="${esc(t('at_all_region'))}">${opts(filters.regions.map((r) => ({ v: r, l: r })), F.region, 'at_all_region')}</select>
          <select id="fc" aria-label="${esc(t('at_all_club'))}">${opts(clubList(), F.club, 'at_all_club')}</select>
          <select id="fg" aria-label="${esc(t('at_all_gender'))}">${opts([{ v: 'M', l: t('at_m') }, { v: 'F', l: t('at_f') }], F.gender, 'at_all_gender')}</select>
        </div>
      </section>
      <div class="acount"><p id="acount" class="small muted"></p>${any ? `<button type="button" class="btn-link small" id="reset">${esc(t('at_reset'))}</button>` : ''}</div>
      <div id="alist"></div>`;
    let timer;
    app.querySelector('#aq').oninput = (e) => { clearTimeout(timer); timer = setTimeout(() => { F.q = e.target.value.trim(); load(false); }, 280); };
    const sel = (id, k) => { app.querySelector(id).onchange = (e) => { F[k] = e.target.value; if (k === 'region') F.club = ''; load(false, true); }; };
    sel('#fd', 'discipline'); sel('#fr', 'region'); sel('#fc', 'club'); sel('#fg', 'gender');
    const r = app.querySelector('#reset');
    if (r) r.onclick = () => { Object.keys(F).forEach((k) => { F[k] = ''; }); load(false, true); };
    drawList();
  }

  async function load(append, rerender) {
    if (busy && append) return;
    const my = ++reqId; busy = true;
    const m = app.querySelector('#more'); if (m) m.classList.add('loading');
    try {
      const r = await rpc('public_athletes', { p: { ...F, offset: append ? items.length : 0, limit: PAGE } });
      if (my !== reqId) return;
      if (!r.open) { closed(); return; }
      items = append ? items.concat(r.items) : r.items;
      total = r.total; nA = r.athletes; nT = r.teams;
      if (rerender) render(); else drawList();
    } catch (e) {
      if (my === reqId) JO.toast(t('at_err'), 'bad');
    } finally { if (my === reqId) busy = false; }
  }

  // ---------- rincian: jadwal & hasil ----------
  function schedLine(s) {
    if (!s) return '';
    const parts = [s.session, s.day ? JO.fmtDate(s.day, { weekday: 'long', day: 'numeric', month: 'long' }) : '', s.start_time ? s.start_time.slice(0, 5).replace(':', '.') : ''].filter(Boolean);
    const pos = [(s.group || s.group_no) ? `${t('at_group')} ${s.group || s.group_no}` : '', s.start_order ? `${t('at_order')} ${s.start_order}` : ''].filter(Boolean);
    return `<div class="dl-row"><span class="dl-k">${esc(t('at_sched'))}</span><span>${esc(parts.join(' · ') || '–')}${pos.length ? `<br><span class="small muted">${esc(pos.join(' · '))}</span>` : ''}</span></div>`;
  }
  function resultLine(r) {
    if (!r || (r.rank == null && r.total == null)) return '';
    const bits = [];
    if (r.rank != null) bits.push(t('at_rank', { r: r.rank }));
    if (r.total != null) bits.push(t('at_score', { s: Number(r.total).toFixed(3) }));
    const medal = r.medal ? ` <span class="medal ${r.medal}"></span> ${esc(t('medal_' + r.medal))}` : '';
    const app = r.app_medals && Object.keys(r.app_medals).length
      ? `<br><span class="small muted">${esc(t('at_app_medals'))}: ${Object.entries(r.app_medals).map(([k, v]) => `${esc(k)} <span class="medal ${v}" title="${esc(t('medal_' + v))}"></span>`).join(' &nbsp;')}</span>` : '';
    const pri = r.priangan_rank ? `<br><span class="small muted">${esc(t('at_pri', { r: r.priangan_rank }))}${r.priangan_medal ? ` <span class="medal ${r.priangan_medal}"></span>` : ''}</span>` : '';
    return `<div class="dl-row"><span class="dl-k">${esc(t('at_result'))}</span><span><strong>${esc(bits.join(' · '))}</strong>${medal}${r.exhibition ? ` <span class="pill">${esc(t('at_exh'))}</span>` : ''}${app}${pri}</span></div>`;
  }
  function scoreGrid(r, apps) {
    const sc = r && r.scores; if (!sc || !Object.keys(sc).length) return '';
    const keys = (apps && apps.length ? apps : Object.keys(sc)).filter((k) => sc[k] != null);
    if (!keys.length) return '';
    return `<div class="dscores" aria-label="${esc(t('at_scores'))}">${keys.map((k) => `<span><small>${esc(k)}</small><b class="num">${Number(sc[k]).toFixed(3)}</b>${r.app_medals && r.app_medals[k] ? `<i class="medal ${r.app_medals[k]}" title="${esc(t('medal_' + r.app_medals[k]))}"></i>` : ''}</span>`).join('')}</div>`;
  }
  function entryBlock(e, title) {
    const name = JO.lang === 'en' ? e.name_en : e.name_id;
    const tags = [e.team_only ? `<span class="pill gold">${esc(t('at_team_only'))}</span>` : '', e.dns ? `<span class="pill bad">${esc(t('at_dns'))}</span>` : ''].join('');
    const sched = e.schedule ? schedLine(e.schedule) : `<div class="dl-row"><span class="dl-k">${esc(t('at_sched'))}</span><span class="muted">${esc(t('at_sched_wait'))}</span></div>`;
    const res = e.result && (e.result.rank != null || e.result.total != null) ? (e.result.scores && Object.keys(e.result.scores).length ? resultLine({ ...e.result, app_medals: null }) : resultLine(e.result)) + scoreGrid(e.result, e.apparatus)
      : `<div class="dl-row"><span class="dl-k">${esc(t('at_result'))}</span><span class="muted">${esc(t('at_res_wait'))}</span></div>`;
    return `<section class="dblock"><h3>${title ? esc(title) + '<br><span class="small muted dsub">' + esc(name) + '</span>' : esc(name)} ${tags}</h3>${sched}${res}</section>`;
  }
  function teamResult(r, label) {
    if (!r || (r.rank == null && r.total == null)) return '';
    const bits = [r.rank != null ? t('at_rank', { r: r.rank }) : '', r.total != null ? t('at_score', { s: Number(r.total).toFixed(3) }) : ''].filter(Boolean);
    const med = r.trophy ? ` <span class="medal ${['emas', 'perak', 'perunggu'][r.rank - 1]}"></span> ${esc(t('at_trophy'))}` : '';
    return `<section class="dblock dteam"><h3>${esc(label)}</h3><div class="dl-row"><span class="dl-k">${esc(t('at_result'))}</span><span><strong>${esc(bits.join(' · '))}</strong>${med}</span></div></section>`;
  }

  let dlg; let dlgAnim = null;
  const MOTION_OFF = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
  function closeDlg() {
    if (!dlg || !dlg.open || dlgAnim) return;
    if (MOTION_OFF || typeof dlg.animate !== 'function') { dlg.close(); return; }
    dlg.classList.add('closing');
    const phone = window.matchMedia('(max-width:620px)').matches;
    dlgAnim = dlg.animate(phone ? { transform: ['none', 'translateY(100%)'] } : { opacity: [1, 0], transform: ['none', 'translateY(12px) scale(.98)'] },
      { duration: phone ? 260 : 200, easing: 'cubic-bezier(.4,0,.2,1)', fill: 'forwards' });
    dlgAnim.onfinish = () => { const an = dlgAnim; dlgAnim = null; dlg.classList.remove('closing'); dlg.close(); if (an) an.cancel(); };
  }
  function bioHead(x, B) {
    const photo = B && B.photo ? B.photo : x.photo;
    const hidden = B ? B.photo_hidden : x.photo_hidden;
    const pic = x.kind === 'team' ? `<span class="pf-pic pf-team">${icTeam}</span>`
      : photo ? `<img class="pf-pic" src="${esc(photo)}" alt="${esc(x.name)}">`
      : `<span class="pf-pic pf-ini"><b>${esc(initials(x.name))}</b>${hidden ? `<span class="pf-lock">${icLock}</span>` : ''}</span>`;
    const place = B ? [B.kab_kota, B.province].filter(Boolean).join(', ') : x.region;
    const meta = B ? [B.age ? t('at_age', { n: B.age }) : '', gen(B.gender), disc(B.discipline)].filter(Boolean) : [disc(x.discipline), gen(x.gender)];
    return `<header class="pf">
      ${pic}
      <div class="pf-info">
        ${B && B.athlete_no ? `<span class="bib">${esc(B.athlete_no)}</span>` : ''}
        <h2>${esc(x.name)}</h2>
        <p class="pf-meta">${esc(meta.join(' · '))}</p>
        <p class="pf-club">${esc(B ? B.club : x.club)}</p>
        ${place ? `<p class="pf-city">${icPin}<span>${esc(place)}</span></p>` : ''}
        ${hidden ? `<p class="ac-pdp">${icLock}<span>${esc(t('at_pdp'))}</span></p>` : ''}
      </div>
      <button type="button" class="dx" aria-label="${esc(t('at_close'))}"><svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M4 4l8 8M12 4l-8 8"/></svg></button></header>`;
  }
  async function openDetail(kind, id, btn) {
    const x = items.find((i) => i.id === id && i.kind === kind); if (!x) return;
    if (!dlg) {
      dlg = document.createElement('dialog'); dlg.className = 'adlg'; document.body.appendChild(dlg);
      dlg.addEventListener('click', (e) => { if (e.target === dlg) closeDlg(); });
      dlg.addEventListener('cancel', (e) => { e.preventDefault(); closeDlg(); });
    }
    if (dlgAnim) { dlgAnim.onfinish = null; dlgAnim.cancel(); dlgAnim = null; dlg.classList.remove('closing'); }
    const paint = (B, body) => {
      dlg.innerHTML = bioHead(x, B) + `<div class="db">${body}</div>`;
      dlg.querySelector('.dx').onclick = closeDlg;
    };
    paint(null, '<div class="empty"><span class="spinner"></span></div>');
    dlg.onclose = () => { if (btn && document.contains(btn)) btn.focus(); };
    if (!dlg.open) dlg.showModal();
    try {
      const D = await rpc('public_athlete_detail', { p_kind: kind, p_id: id });
      if (!D.open) { dlg.close(); closed(); return; }
      if (kind === 'team') {
        paint(null, teamResult(D.result, t('at_team_result')) + `<h3 class="dsec">${esc(t('at_members'))}</h3>` + D.members.map((m) => entryBlock(m, m.name)).join(''));
      } else {
        paint(D.bio, `<h3 class="dsec">${esc(t('at_compete'))}</h3>` + D.entries.map((e) => entryBlock(e)).join('') + (D.teams || []).map((tm) => teamResult(tm.result, `${t('at_team')}: ${tm.name}`)).join(''));
      }
    } catch (e) { const box = dlg.querySelector('.db'); if (box) box.innerHTML = `<p class="note bad">${esc(e.message || t('at_err'))}</p>`; }
  }

  function closed() {
    app.innerHTML = `<div class="asoon"><img src="assets/img/brand/jabar-open.webp" alt="Jabar Open 2026" width="360" height="246">
      <h1>${esc(t('at_soon_t'))}</h1><p>${esc(t('at_soon_d'))}</p><a class="btn btn-ghost" href="index.html">${esc(t('nav_home'))}</a></div>`;
  }

  async function init() {
    JO.header('atlet.html'); JO.footer(); JO.applyI18n();
    try {
      const [fl, first] = await Promise.all([rpc('public_athletes_filters'), rpc('public_athletes', { p: { offset: 0, limit: PAGE } })]);
      if (!fl.open || !first.open) { closed(); JO.onLang(closed); return; }
      filters = { regions: fl.regions || [], clubs: fl.clubs || [] };
      items = first.items; total = first.total; nA = first.athletes; nT = first.teams;
    } catch (e) {
      // fungsi belum dipasang di database atau jaringan putus: tampilkan "segera" saja
      closed(); JO.onLang(closed); return;
    }
    render();
    JO.onLang(render);
  }
  init();
})();
