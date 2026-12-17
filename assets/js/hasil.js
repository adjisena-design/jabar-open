/* Jabar Open 2026 — hasil & perolehan medali (publik) */
(function () {
  'use strict';
  const { t, esc, rpc } = JO;
  JO.addDict({
    h_title: ['Hasil & perolehan medali', 'Results & medal table'],
    h_lead: ['Hasil resmi dipublikasikan setelah upacara penyerahan penghargaan (UPP) setiap disiplin.', 'Official results are published after each discipline\'s award ceremony.'],
    h_medals: ['Perolehan medali', 'Medal table'], h_general: ['Jabar Open', 'Jabar Open'], h_priangan: ['Priangan', 'Priangan'],
    h_by_region: ['Per kabupaten / kota', 'By regency / city'], h_by_club: ['Per klub', 'By club'],
    h_name: ['Nama', 'Name'], h_club: ['Klub', 'Club'], h_total: ['Total', 'Total'],
    h_gold: ['Emas', 'Gold'], h_silver: ['Perak', 'Silver'], h_bronze: ['Perunggu', 'Bronze'],
    h_empty: ['Belum ada hasil yang dipublikasikan untuk disiplin ini.', 'No results published for this discipline yet.'],
    h_empty_medal: ['Tabel medali terisi setelah hasil pertama dipublikasikan.', 'The medal table fills in once the first results are published.'],
    h_pri_note: ['Atlet Jawa Barat yang mengikuti kategori Priangan diperingkat ulang dari hasil yang sama.', 'West Java athletes in the Priangan category are re-ranked from the same results.'],
    h_exhibition: ['Eksibisi: medali tidak dihitung dalam perolehan.', 'Exhibition: medals do not count toward the table.'],
    h_rank: ['Per.', 'Rank'], h_avg: ['Rata-rata', 'Average'], h_ach: ['Festival', 'Festival'],
    h_ach_note: ['Medali Festival: Score = total serba bisa ÷ jumlah alat (Putri 4, Putra 6), dipotong 3 desimal; ≥ 9,000 Emas, 8,500–8,999 Perak, di bawah 8,500 Perunggu (tetap diberikan walau tidak tampil di semua alat). Serba bisa peringkat 1–6: Emas, Perak, Perunggu, lalu medali mini Emas, Perak, Perunggu.', 'Festival medals: Score = all-around total ÷ number of apparatus (women 4, men 6), truncated to 3 decimals; ≥ 9.000 Gold, 8.500–8.999 Silver, below 8.500 Bronze (also given when not all apparatus were performed). All-around places 1–6: Gold, Silver, Bronze, then mini Gold, Silver, Bronze.'], h_pri_rank: ['Priangan', 'Priangan'],
    h_published: ['Dipublikasikan {d}', 'Published {d}'],
    h_mini: ['mini {r}', 'mini {r}'], h_mini4: ['mini emas', 'mini gold'], h_mini5: ['mini perak', 'mini silver'], h_mini6: ['mini perunggu', 'mini bronze'],
    h_aa_title: ['Serba Bisa (All Around)', 'All-Around'], h_ach_title: ['Festival (urut tampil)', 'Festival (start order)'], h_no: ['No.', 'No.'], h_aa: ['AA', 'AA'], h_score: ['Score', 'Score'], h_medal: ['Medali', 'Medal'], h_capped: ['batas klub', 'club cap'],
    h_capped_t: ['Maks. 2 pesenam per klub untuk setiap penghargaan; penghargaan turun ke pesenam berikutnya.', 'Max. 2 gymnasts per club per award; the award passes to the next gymnast.'],
    h_rules_fest: ['Medali per alat (festival): 50% teratas emas, 30% perak, 20% perunggu, ditandai di kolom alat. Medali serba bisa untuk peringkat 1–3.', 'Apparatus medals (festival): top 50% gold, next 30% silver, 20% bronze, marked in the apparatus columns. All-around medals go to places 1–3.'],
    h_rules_app: ['Medali per alat untuk peringkat 1–3 ditandai di kolom alat.', 'Apparatus medals (places 1–3) are marked in the apparatus columns.'],
    h_team: ['Beregu {d} {l}', 'Team {d} {l}'],
    h_team_note: ['Nilai tim adalah jumlah {k} nilai serba bisa terbaik dari anggotanya. Nilai yang dihitung ditebalkan.', 'The team score is the sum of the best {k} all-around scores among its members. Counted scores are in bold.'],
    h_team_name: ['Tim', 'Team'], h_members: ['Anggota', 'Members'],
  });
  const app = document.getElementById('app');
  let R = [], TR = [], M = { general: null, priangan: null }, tab = 'medals', pri = false, K = 4;

  function medalTable(rows, labelKey) {
    if (!rows.length) return `<p class="empty">${esc(t('h_empty_medal'))}</p>`;
    return `<div class="tbl-wrap"><table class="tbl"><thead><tr><th class="c">#</th><th>${esc(t(labelKey))}</th>
      <th class="c"><span class="medal emas"></span> <span class="sr-only">${esc(t('h_gold'))}</span></th>
      <th class="c"><span class="medal perak"></span> <span class="sr-only">${esc(t('h_silver'))}</span></th>
      <th class="c"><span class="medal perunggu"></span> <span class="sr-only">${esc(t('h_bronze'))}</span></th>
      <th class="c">${esc(t('h_total'))}</th></tr></thead><tbody>
      ${rows.map((r, i) => `<tr><td class="c rank">${i + 1}</td><td>${esc(r.label)}${r.region && labelKey === 'h_club' ? `<br><span class="tiny muted">${esc(r.region)}</span>` : ''}</td>
        <td class="c num">${r.emas}</td><td class="c num">${r.perak}</td><td class="c num">${r.perunggu}</td><td class="c num"><strong>${r.total}</strong></td></tr>`).join('')}
      </tbody></table></div>`;
  }
  function renderMedals(box) {
    const m = pri ? M.priangan : M.general;
    box.innerHTML = `<div class="row" style="margin-bottom:16px"><div class="seg" role="radiogroup">
        <label><input type="radio" name="mt" value="0" ${!pri ? 'checked' : ''}>${esc(t('h_general'))}</label>
        <label><input type="radio" name="mt" value="1" ${pri ? 'checked' : ''}>${esc(t('h_priangan'))}</label></div>
        ${pri ? `<span class="small muted">${esc(t('h_pri_note'))}</span>` : ''}</div>
      <div class="grid-2" style="align-items:start">
        <div><h2>${esc(t('h_by_region'))}</h2>${medalTable(m.by_region, 'h_name')}</div>
        <div><h2>${esc(t('h_by_club'))}</h2>${medalTable(m.by_club, 'h_club')}</div>
      </div>`;
    box.querySelectorAll('input[name=mt]').forEach((r) => r.onchange = () => { pri = r.value === '1'; renderMedals(box); });
  }
  function teamSection(lv) {
    return `<section class="card" style="margin-bottom:16px"><h2>${esc(t('h_team', { d: JO.DISC_NAME[lv.discipline] || lv.discipline, l: lv.level }))}</h2>
      <p class="tiny muted">${esc(t('h_published', { d: JO.fmtDateTime(lv.published_at) }))}. ${esc(t('h_team_note', { k: K }))}</p>
      <div class="tbl-wrap"><table class="tbl"><thead><tr><th class="c">${esc(t('h_rank'))}</th><th>${esc(t('h_team_name'))}</th><th>${esc(t('h_members'))}</th><th class="r">${esc(t('h_total'))}</th></tr></thead><tbody>
      ${lv.results.map((r) => `<tr><td class="c"><span class="rank">${r.rank || '–'}</span>${r.trophy ? ` <span class="medal ${['emas', 'perak', 'perunggu'][r.rank - 1] || ''}"></span>` : ''}</td>
        <td><strong>${esc(r.name)}</strong><br><span class="tiny muted">${esc(r.club)}${r.region ? ', ' + esc(r.region) : ''}</span></td>
        <td class="small">${r.members.map((m) => `${esc(m.name)} <span class="num ${m.counted ? '' : 'muted'}">${m.total != null ? (m.counted ? '<strong>' + Number(m.total).toFixed(3) + '</strong>' : Number(m.total).toFixed(3)) : '–'}</span>`).join('<br>')}</td>
        <td class="r num"><strong>${r.total != null ? Number(r.total).toFixed(3) : '–'}</strong></td></tr>`).join('')}
      </tbody></table></div></section>`;
  }
  function appName(x) { const d = (((window.JO_DISC || {})[tab] || {}).apparatus || []).find((y) => y.code === x); return d ? (JO.lang === 'en' ? d.en : d.id) : x; }
  function achTable(c, apps) {
    const L = c.results.filter((r) => !r.team_only).slice().sort((a, b) => (a.start_order || 9999) - (b.start_order || 9999));
    const f = (v) => (v != null ? Number(v).toFixed(3) : '–');
    return `<h3 style="margin:18px 0 6px">${esc(t('h_ach_title'))}</h3>
      <div class="tbl-wrap"><table class="tbl"><thead><tr><th class="c">${esc(t('h_no'))}</th><th>${esc(t('h_name'))}</th><th>${esc(t('h_club'))}</th>
        ${apps.map((a) => `<th class="r" title="${esc(appName(a))}">${esc(a)}</th>`).join('')}<th class="r">${esc(t('h_aa'))}</th><th class="r">${esc(t('h_score'))}</th><th class="c">${esc(t('h_medal'))}</th></tr></thead><tbody>
        ${L.map((r) => `<tr><td class="c">${r.start_order || ''}</td><td>${r.athletes.map((a) => esc(a.name)).join('<br>')}</td><td class="small">${esc(r.club)}</td>
          ${apps.map((a) => `<td class="r num">${f(r.scores && r.scores[a])}</td>`).join('')}<td class="r num">${f(r.total)}</td><td class="r num"><strong>${f(r.ach_score)}</strong></td>
          <td class="c">${r.ach_medal ? `<span class="medal ${r.ach_medal}"></span> <span class="small">${esc(t('medal_' + r.ach_medal))}</span>` : '–'}</td></tr>`).join('')}
      </tbody></table></div>`;
  }
  function renderDisc(box, code) {
    const cats = R.filter((c) => c.discipline === code);
    const teams = TR.filter((x) => x.discipline === code);
    if (!cats.length && !teams.length) { box.innerHTML = `<p class="empty">${esc(t('h_empty'))}</p>`; return; }
    const disc = (window.JO_DISC || {})[code] || {};
    box.innerHTML = cats.map((c) => {
      const apps = c.apparatus || [];
      const anyPri = c.results.some((r) => r.priangan);
      const ach = c.results.some((r) => r.ach_medal);

      return `<section class="card" style="margin-bottom:16px"><h2>${esc(JO.lang === 'en' ? c.name_en : c.name_id)}</h2>
        <p class="tiny muted">${esc(t('h_published', { d: JO.fmtDateTime(c.published_at) }))}${c.exhibition ? '. ' + esc(t('h_exhibition')) : ''}${c.results.some((r) => r.app_medals && Object.keys(r.app_medals).length) ? '. ' + esc(t(c.discipline === 'RG' && !/junior/i.test(c.name_id || '') ? 'h_rules_fest' : 'h_rules_app')) : ''}${ach ? '. ' + esc(t('h_ach_note')) : ''}</p>
        ${ach ? `<h3 style="margin:14px 0 6px">${esc(t('h_aa_title'))}</h3>` : ''}
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th class="c">${esc(t('h_rank'))}</th><th>${esc(t('h_name'))}</th><th>${esc(t('h_club'))}</th>
          ${apps.length > 1 ? apps.map((a) => `<th class="r" title="${esc(appName(a))}">${esc(a)}</th>`).join('') : ''}
          <th class="r">${esc(t('h_total'))}</th>${anyPri ? `<th class="c">${esc(t('h_pri_rank'))}</th>` : ''}</tr></thead><tbody>
          ${c.results.map((r) => `<tr><td class="c"><span class="rank">${r.rank || '–'}</span>${r.medal ? ` <span class="medal ${r.medal}" title="${esc(t('medal_' + r.medal))}"></span>` : ''}${r.mini ? `<br><span class="tiny muted">${esc([4, 5, 6].includes(r.award_rank) ? t('h_mini' + r.award_rank) : t('h_mini', { r: r.award_rank }))}</span>` : ''}${r.capped ? `<br><span class="tiny muted" title="${esc(t('h_capped_t'))}">${esc(t('h_capped'))}</span>` : ''}</td>
            <td>${r.athletes.map((a) => `${esc(a.name)} <span class="tiny muted">${esc(a.athlete_no || '')}</span>`).join('<br>')}</td>
            <td>${esc(r.club)}<br><span class="tiny muted">${esc(r.region || '')}</span></td>
            ${apps.length > 1 ? apps.map((a) => `<td class="r num">${r.scores && r.scores[a] != null ? Number(r.scores[a]).toFixed(3) : '–'}${a === 'VT' && r.vt1 != null ? `<br><span class="tiny muted">${JO.lang === 'en' ? 'AA: V1' : 'SB: L1'} ${Number(r.vt1).toFixed(3)}</span>` : ''}${r.app_medals && r.app_medals[a] ? ` <span class="medal ${r.app_medals[a]}" title="${esc(t('medal_' + r.app_medals[a]))} ${esc(appName(a))}"></span>` : ''}</td>`).join('') : ''}
            <td class="r num"><strong>${r.total != null ? Number(r.total).toFixed(3) : '–'}</strong></td>
            ${anyPri ? `<td class="c">${r.priangan_rank ? `<span class="num">${r.priangan_rank}</span>${r.priangan_medal ? ` <span class="medal ${r.priangan_medal}"></span>` : ''}` : ''}</td>` : ''}</tr>`).join('')}
          ${(c.dns || []).map((r) => `<tr class="muted"><td class="c"><span class="pill bad">DNS</span></td>
            <td>${r.athletes.map((a) => `${esc(a.name)} <span class="tiny muted">${esc(a.athlete_no || '')}</span>`).join('<br>')}</td>
            <td>${esc(r.club)}<br><span class="tiny muted">${esc(r.region || '')}</span></td>
            ${apps.length > 1 ? apps.map(() => '<td class="r">–</td>').join('') : ''}<td class="r"><strong>DNS</strong></td>${anyPri ? '<td></td>' : ''}</tr>`).join('')}
        </tbody></table></div>${ach ? achTable(c, apps) : ''}</section>`;
    }).join('') + teams.map(teamSection).join('');
  }
  function render() {
    const tabs = [['medals', t('h_medals')], ['MAG', JO.DISC_NAME.MAG], ['WAG', JO.DISC_NAME.WAG], ['RG', JO.DISC_NAME.RG], ['AER', JO.DISC_NAME.AER]];
    app.innerHTML = `<div class="page-head"><h1>${esc(t('h_title'))}</h1><p>${esc(t('h_lead'))}</p></div>
      <div class="tabs" role="tablist">${tabs.map(([k, l]) => `<button role="tab" aria-selected="${tab === k}" data-tab="${k}">${esc(l)}</button>`).join('')}</div>
      <div id="tabbox"></div>`;
    app.querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => { tab = b.dataset.tab; history.replaceState(null, '', '#' + tab); render(); });
    const box = app.querySelector('#tabbox');
    if (tab === 'medals') renderMedals(box); else renderDisc(box, tab);
  }
  async function init() {
    JO.header('hasil.html'); JO.footer(); JO.applyI18n();
    if (/^#(MAG|WAG|RG|AER|medals)$/.test(location.hash)) tab = location.hash.slice(1);
    try {
      const [res, mg, mp, cfg, tr] = await Promise.all([rpc('public_results', { p_discipline: null }), rpc('public_medal_table', { p_priangan: false }), rpc('public_medal_table', { p_priangan: true }), rpc('public_config'),
        rpc('public_team_results', { p_discipline: null }).catch(() => [])]);
      R = res; M.general = mg; M.priangan = mp; TR = tr || []; K = cfg.registration.team_counting || 4;
      window.JO_DISC = Object.fromEntries(cfg.disciplines.map((d) => [d.code, d]));
    } catch (e) { app.innerHTML = `<p class="note bad">${esc(e.message)}</p>`; return; }
    render();
    JO.onLang(render);
  }
  init();
})();
