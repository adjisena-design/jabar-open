/* Jabar Open 2026 — hasil & perolehan medali (publik)
   24 Des 2026: baris bisa diketuk (kab/kota, klub, atlet), profil atlet, logo klub, pencarian, saringan, kategori lipat, tata letak ponsel. */
(function () {
  'use strict';
  const { t, esc, rpc } = JO;
  JO.addDict({
    h_title: ['Hasil & perolehan medali', 'Results & medal table'],
    h_lead: ['Hasil resmi Jabar Open 2026. Ketuk nama atlet, klub, atau kab/kota untuk melihat rinciannya.', 'Official Jabar Open 2026 results. Tap an athlete, club or city to see the details.'],
    h_medals: ['Perolehan medali', 'Medal table'], h_general: ['Jabar Open', 'Jabar Open'], h_priangan: ['Priangan', 'Priangan'],
    h_by_region: ['Per kabupaten / kota', 'By regency / city'], h_by_club: ['Per klub', 'By club'],
    h_name: ['Nama', 'Name'], h_club: ['Klub', 'Club'], h_tim: ['Tim', 'Team'], h_total: ['Total', 'Total'],
    h_gold: ['Emas', 'Gold'], h_silver: ['Perak', 'Silver'], h_bronze: ['Perunggu', 'Bronze'],
    h_empty: ['Belum ada hasil yang dipublikasikan untuk disiplin ini.', 'No results published for this discipline yet.'],
    h_empty_medal: ['Belum ada medali untuk pilihan ini.', 'No medals for this selection yet.'],
    h_medal_note: ['Yang dihitung: medali serba bisa dan medali per alat. Medali Festival Artistik dan medali mini tidak masuk tabel ini.', 'Counted here: all-around and apparatus medals. Artistic Festival medals and mini medals are not included.'],
    h_pri_note: ['Khusus kategori Ritmik Priangan.', 'Rhythmic Priangan categories only.'],
    h_exhibition: ['Eksibisi: medali tidak dihitung dalam perolehan.', 'Exhibition: medals do not count toward the table.'],
    h_rank: ['Per.', 'Rank'],
    h_tie_w: ['Total sama: urutan ditentukan dari jumlah 3 nilai alat terbaik. Masih sama: 2 terbaik, lalu 1 terbaik, lalu total nilai E, lalu total nilai D.', 'Equal totals: order is decided by the sum of the 3 best apparatus scores. Still equal: best 2, then best 1, then total E, then total D.'],
    h_tie_m: ['Total sama: urutan ditentukan dari jumlah 5 nilai alat terbaik. Masih sama: 4, 3, 2, lalu 1 terbaik, lalu total nilai E, lalu total nilai D.', 'Equal totals: order is decided by the sum of the 5 best apparatus scores. Still equal: best 4, 3, 2, then 1, then total E, then total D.'],
    h_fest_note_c: ['Medali sama, peringkat sama. Klub yang hanya meraih medali Festival tidak masuk urutan ini. Cari nama klub untuk melihat medalinya.', 'Equal medals share a rank. Clubs with only Festival medals are not ranked here. Search for the club to see its medals.'],
    h_fest_note_r: ['Medali sama, peringkat sama. Kab/kota yang hanya meraih medali Festival tidak masuk urutan ini. Cari nama kab/kota untuk melihat medalinya.', 'Equal medals share a rank. Cities with only Festival medals are not ranked here. Search for the city to see its medals.'],
    h_ach_note: ['Medali Festival: Score = total serba bisa ÷ jumlah alat (Putri 4, Putra 6), dipotong 3 desimal; ≥ 9,000 Emas, 8,500–8,999 Perak, di bawah 8,500 Perunggu (tetap diberikan walau tidak tampil di semua alat). Serba bisa peringkat 1–6: Emas, Perak, Perunggu, lalu medali mini Emas, Perak, Perunggu.', 'Festival medals: Score = all-around total ÷ number of apparatus (women 4, men 6), truncated to 3 decimals; ≥ 9.000 Gold, 8.500–8.999 Silver, below 8.500 Bronze (also given when not all apparatus were performed). All-around places 1–6: Gold, Silver, Bronze, then mini Gold, Silver, Bronze.'],
    h_published: ['Dipublikasikan {d}', 'Published {d}'],
    h_mini: ['mini {r}', 'mini {r}'], h_mini4: ['mini emas', 'mini gold'], h_mini5: ['mini perak', 'mini silver'], h_mini6: ['mini perunggu', 'mini bronze'],
    h_aa_title: ['Serba bisa', 'All-around'], h_ach_title: ['Festival', 'Festival'], h_no: ['No.', 'No.'], h_aa: ['AA', 'AA'], h_score: ['Score', 'Score'], h_medal: ['Medali', 'Medal'], h_capped: ['batas klub', 'club cap'],
    h_capped_t: ['Maks. 2 pesenam per klub untuk setiap penghargaan; penghargaan turun ke pesenam berikutnya.', 'Max. 2 gymnasts per club per award; the award passes to the next gymnast.'],
    h_rules_fest: ['Medali per alat (festival): 50% teratas emas, 30% perak, 20% perunggu, ditandai di samping nilai alat.', 'Apparatus medals (festival): top 50% gold, next 30% silver, 20% bronze, marked next to the apparatus score.'],
    h_rules_aa3: ['Medali serba bisa untuk peringkat 1–3.', 'All-around medals go to places 1–3.'],
    h_rules_noaa: ['Tidak ada serba bisa di kategori ini karena hanya {n} peserta.', 'No all-around in this category because there were only {n} athletes.'],
    h_rules_app: ['Medali per alat untuk peringkat 1–3, ditandai di samping nilai alat.', 'Apparatus medals for places 1–3, marked next to the apparatus score.'],
    h_rules_max2: ['Setiap atlet maksimal mendapat 2 medali alat, jadi medali bisa turun ke atlet berikutnya.', 'Each athlete can win at most 2 apparatus medals, so a medal may pass to the next athlete.'],
    h_team: ['Beregu {d} {l}', 'Team {d} {l}'],
    h_rank_n: ['Peringkat {n}', 'Rank {n}'], h_n_members: ['{n} anggota', '{n} members'],
    h_team_note: ['Nilai tim adalah jumlah {k} nilai serba bisa terbaik dari anggotanya. Nilai yang dihitung ditebalkan.', 'The team score is the sum of the best {k} all-around scores among its members. Counted scores are in bold.'],
    h_hero: ['Hasil &amp; <em>perolehan medali.</em>', 'Results &amp; <em>medal table.</em>'], h_hero_alt: ['Pesenam putri menunjukkan kartu prestasi Jabar Open 2026 di ponsel', 'A gymnast showing her Jabar Open 2026 achievement card on a phone'],
    h_cele: ['Rayakan di Instagram', 'Celebrate on Instagram'], h_w_card: ['Medali dan nilai', 'Medals and scores'], h_w_grid: ['Untuk Add Yours', 'For Add Yours'],
    h_q_ath: ['Ketik nama atlet', 'Type an athlete\'s name'], h_want_card: ['Ketik nama atlet, lalu ketuk namanya untuk membuat kartu prestasi.', 'Type a name, then tap it to make the achievement card.'], h_want_grid: ['Ketik nama atlet, lalu ketuk namanya untuk membuat grid foto.', 'Type a name, then tap it to make the photo grid.'],
    h_grid: ['Buat grid foto', 'Make a photo grid'], h_grid_s: ['Untuk Add Yours di Instagram', 'For Add Yours on Instagram'],
    h_festival: ['Festival', 'Festival'], h_card_team: ['Juara {r} Beregu', 'Team, place {r}'],
    h_team_name: ['Tim', 'Team'], h_members: ['Anggota', 'Members'],
    h_q: ['Cari atlet, klub, atau kota', 'Search athlete, club or city'], h_q_clear: ['Hapus pencarian', 'Clear search'],
    h_q_none: ['Tidak ada yang cocok dengan “{q}”. Coba sebagian nama saja.', 'Nothing matches “{q}”. Try part of the name.'],
    h_q_n: ['{n} atlet ditemukan', '{n} athletes found'], h_places: ['Klub dan kab/kota', 'Clubs and cities'],
    h_all_disc: ['Semua disiplin', 'All disciplines'], h_all: ['Semua', 'All'], h_all_club: ['Semua klub', 'All clubs'], h_all_cat: ['Semua kategori', 'All categories'],
    h_filter_club: ['Saring klub', 'Filter by club'], h_filter_cat: ['Pilih kategori', 'Choose a category'], h_reset: ['Hapus saringan', 'Clear filters'],
    h_n_ath: ['{n} atlet', '{n} athletes'], h_n_ent: ['{n} pasangan', '{n} pairs'], h_n_cat: ['{n} kategori', '{n} categories'],
    h_show_all: ['Tampilkan semua ({n})', 'Show all ({n})'], h_show_less: ['Tampilkan lebih sedikit', 'Show fewer'],
    h_rules: ['Cara penilaian', 'How medals are awarded'], h_start_order: ['Urut tampil, dikelompokkan per klub.', 'In start order, grouped by club.'],
    h_no_filter: ['Tidak ada atlet yang cocok dengan saringan ini.', 'No athletes match these filters.'],
    h_top: ['Kembali ke atas', 'Back to top'], h_close: ['Tutup', 'Close'], h_back: ['Kembali', 'Back'],
    h_medalists: ['Peraih medali', 'Medallists'], h_others: ['Atlet lainnya', 'Other athletes'], h_athletes: ['Atlet', 'Athletes'],
    h_clubs_here: ['Klub', 'Clubs'], h_pair_note: ['Medali pasangan dihitung satu.', 'A pair medal counts as one.'],
    h_tl_main: ['Medali serba bisa dan alat', 'All-around and apparatus medals'], h_tl_fest: ['Medali Festival', 'Festival medals'], h_fest_win: ['Peraih medali Festival', 'Festival medallists'], h_fest_more: ['Peraih medali Festival lainnya', 'Other Festival medallists'],
    h_no_medal: ['Belum ada medali serba bisa atau alat.', 'No all-around or apparatus medals.'],
    h_achieve: ['Prestasi', 'Achievements'], h_place: ['Peringkat {r} dari {n}', 'Place {r} of {n}'], h_fest: ['Festival {m}', 'Festival {m}'],
    h_age: ['{n} tahun', '{n} years old'], h_m: ['Putra', 'Men'], h_f: ['Putri', 'Women'], h_dns: ['Tidak tampil', 'Did not start'],
    h_scores: ['Nilai per alat', 'Scores by apparatus'], h_avg: ['Rata-rata', 'Average'], h_with: ['bersama {n}', 'with {n}'], h_v1: ['Serba bisa memakai Lompatan 1: {s}', 'All-around uses Vault 1: {s}'],
    h_pdp: ['Foto atlet di bawah 10 tahun tidak ditampilkan untuk melindungi data pribadi anak (UU No. 27 Tahun 2022).', 'Photos of athletes under 10 are not shown, to protect children\'s personal data (Law No. 27 of 2022).'],
    h_cert: ['Unduh sertifikat', 'Download certificate'], h_cert_s: ['Belum tersedia', 'Not available yet'],
    h_cert_t: ['Sertifikat masih menunggu Puspreska (dahulu Puspresnas). Begitu siap, kami umumkan di halaman ini dan di Instagram @gimnastikjabar, lalu tombol ini aktif.', 'Certificates are still awaiting Puspreska (formerly Puspresnas). Once they are ready we will announce it on this page and on Instagram @gimnastikjabar, and this button will become active.'],
    h_err: ['Data tidak bisa dimuat. Coba lagi.', 'Could not load the data. Please try again.'], h_team_res: ['Beregu: {n}', 'Team: {n}'],
  });
  const app = document.getElementById('app');
  const DISCS = ['MAG', 'WAG', 'RG', 'AER'], LOGO = window.JO_KLUB_LOGO || {}, MED = ['emas', 'perak', 'perunggu'];
  let R = [], TR = [], K = 4;
  let tab = 'medals', pri = false, mdisc = '', mside = 'region', q = '', chip = '', club = '', want = '';
  const open = new Set(), tmOpen = new Set(), view = {}, full = {}, fest = {};   // status tiap kategori
  let ATH = new Map(), ENT = [];

  // ---------- alat bantu ----------
  const ic = {
    chev: '<svg class="ic" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M6 3.5L10.5 8 6 12.5"/></svg>',
    lock: '<svg class="ic" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><rect x="3.5" y="7" width="9" height="6.5" rx="1.5"/><path d="M5.5 7V5a2.5 2.5 0 0 1 5 0v2"/></svg>',
    x: '<svg class="ic" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M4 4l8 8M12 4l-8 8"/></svg>',
    pin: '<svg class="ic" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path d="M8 14.5s4.5-4.2 4.5-7.7A4.5 4.5 0 0 0 3.5 6.8c0 3.5 4.5 7.7 4.5 7.7z"/><circle cx="8" cy="6.8" r="1.6"/></svg>',
    find: '<svg class="ic" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="9" cy="9" r="6"/><path d="M14 14l4 4"/></svg>',
    dl: '<svg class="ic" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path d="M8 2.5v7.5M4.8 7L8 10.2 11.2 7M3 13.3h10"/></svg>',
  };
  const f3 = (v) => (v != null ? Number(v).toFixed(3) : '–');
  const ini = (n) => String(n || '').replace(/[()]/g, '').split(/\s+/).filter(Boolean).slice(0, 2).map((w) => w[0]).join('').toUpperCase();
  const norm = (s) => String(s || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[’'`]/g, '');
  const dname = (d) => JO.DISC_NAME[d] || d;
  const cname = (c) => (JO.lang === 'en' ? c.name_en : c.name_id) || c.name_id;
  const ccat = (c) => { const n = cname(c); for (const p of [dname(c.discipline), 'Artistik Putra', 'Artistik Putri', 'Ritmik', 'Aerobik', "Men's Artistic", "Women's Artistic", 'Rhythmic', 'Aerobic']) if (n.toLowerCase().startsWith(p.toLowerCase() + ' ')) return n.slice(p.length + 1); return n; };
  const apn = (d, x) => { const o = (((window.JO_DISC || {})[d] || {}).apparatus || []).find((y) => y.code === x); return o ? (JO.lang === 'en' ? o.en : o.id) : x; };
  const dot = (m, lab) => `<span class="medal ${m}" role="img" aria-label="${esc(lab || t('medal_' + m))}" title="${esc(lab || t('medal_' + m))}"></span>`;
  const logo = (name, cls) => (LOGO[name] ? `<span class="klogo ${cls || ''}"><img src="assets/img/klub/${LOGO[name]}.webp" alt="" loading="lazy" width="160" height="160"></span>` : `<span class="klogo is-ini ${cls || ''}" aria-hidden="true">${esc(ini(name))}</span>`);
  const face = (a, cls) => `<span class="ph ${cls || ''}" data-pid="${esc(a.id)}" aria-hidden="true"><b>${esc(ini(a.name))}</b></span>`;
  const divLabel = (c) => (c.discipline === 'RG' ? (c.division || c.level) : c.level);
  const medalsOf = (e) => {   // medali yang masuk tabel perolehan
    const o = []; if (e.r.medal) o.push({ m: e.r.medal, l: t('h_aa_title') });
    (e.c.apparatus || []).forEach((a) => { const m = e.r.app_medals && e.r.app_medals[a]; if (m) o.push({ m, l: e.c.apparatus.length > 1 ? apn(e.c.discipline, a) : t('h_aa_title') }); });
    return o;
  };
  const miniLabel = (r) => ([4, 5, 6].includes(r.award_rank) ? t('h_mini' + r.award_rank) : t('h_mini', { r: r.award_rank }));

  function index() {
    ENT = []; ATH = new Map();
    const add = (a, r, e) => { let x = ATH.get(a.id); if (!x) { x = { id: a.id, name: a.name, no: a.athlete_no, gender: a.gender, club: r.club, mclub: r.medal_club || r.club, region: r.region, ent: [] }; ATH.set(a.id, x); } x.ent.push(e); };
    R.forEach((c) => {
      c.results.forEach((r) => { const e = { c, r }; ENT.push(e); r.athletes.forEach((a) => add(a, r, e)); });
      (c.dns || []).forEach((r) => { const e = { c, r, dns: true }; r.athletes.forEach((a) => add(a, r, e)); });
    });
    ATH.forEach((x) => { x.hay = norm([x.name, x.no, x.club, x.mclub, x.region].join(' ')); });
  }
  function tally(key, o) {   // sama dengan jo.medal_table: medali serba bisa + medali per alat
    const m = new Map();
    ENT.forEach((e) => {
      if (e.c.exhibition || (o.pri != null && !!e.c.jabar_only !== o.pri) || (o.disc && e.c.discipline !== o.disc)) return;
      const ms = medalsOf(e); if (!ms.length) return;
      const k = key === 'region' ? e.r.region : (e.r.medal_club || e.r.club);
      let x = m.get(k); if (!x) { x = { label: k, region: e.r.region, emas: 0, perak: 0, perunggu: 0, total: 0 }; m.set(k, x); }
      if (e.r.region !== x.region) x.region = '';
      ms.forEach((y) => { x[y.m]++; x.total++; });
    });
    const L = [...m.values()].sort((a, b) => b.emas - a.emas || b.perak - a.perak || b.perunggu - a.perunggu || a.label.localeCompare(b.label));
    L.forEach((x, i) => { const q = L[i - 1]; x.rk = q && MED.every((y) => q[y] === x[y]) ? q.rk : i + 1; });   // medali sama = peringkat sama
    return L;
  }

  // ---------- foto: dimuat hanya saat terlihat, 24 per permintaan ----------
  const PH = new Map(); let queue = new Set(), qt = null, io = null;
  function putFace(el, d) {
    if (!d) return;
    if (d.p) { const im = new Image(); im.alt = ''; im.src = d.p; el.appendChild(im); el.classList.add('has'); } else if (d.h && !el.querySelector('.ph-lock')) el.insertAdjacentHTML('beforeend', `<i class="ph-lock" title="${esc(t('h_pdp'))}">${ic.lock}</i>`);
  }
  async function flush() {
    qt = null; const ids = [...queue]; queue.clear();
    for (let i = 0; i < ids.length; i += 24) {
      const part = ids.slice(i, i + 24);
      try {
        const d = await rpc('public_result_thumbs', { p_ids: part });
        part.forEach((id) => { PH.set(id, d[id] || {}); document.querySelectorAll(`.ph[data-pid="${id}"]`).forEach((el) => { if (!el.dataset.ok) { el.dataset.ok = 1; putFace(el, PH.get(id)); } }); });
      } catch (e) { /* inisial tetap tampil */ }
    }
  }
  function faces(root) {
    if (!io) io = 'IntersectionObserver' in window ? new IntersectionObserver((es) => es.forEach((x) => { if (x.isIntersecting) { io.unobserve(x.target); wantFace(x.target); } }), { rootMargin: '160px' }) : { observe: wantFace, unobserve() {} };
    root.querySelectorAll('.ph[data-pid]:not([data-ok])').forEach((el) => io.observe(el));
  }
  function wantFace(el) {
    const id = el.dataset.pid;
    if (PH.has(id)) { if (!el.dataset.ok) { el.dataset.ok = 1; putFace(el, PH.get(id)); } return; }
    queue.add(id); if (!qt) qt = setTimeout(flush, 90);
  }

  // ---------- tabel perolehan medali ----------
  function festOnly(kind, rows) {   // ada klub/wilayah yang hanya meraih medali Festival di pilihan ini
    if (pri) return false;
    const has = new Set(rows.map((x) => x.label));
    return ENT.some((e) => e.r.ach_medal && !e.c.exhibition && !e.c.jabar_only && (!mdisc || e.c.discipline === mdisc) && !has.has(kind === 'region' ? e.r.region : (e.r.medal_club || e.r.club)));
  }
  function medalTable(kind) {
    const rows = tally(kind, { pri, disc: mdisc }), id = 'm-' + kind, N = 12;
    if (!rows.length) return `<p class="empty">${esc(t('h_empty_medal'))}</p>`;
    const L = full[id] ? rows : rows.slice(0, N);
    return `<div class="mt" role="table"><div class="mt-h" role="row"><span role="columnheader">#</span><span role="columnheader">${esc(t(kind === 'region' ? 'h_name' : 'h_club'))}</span>
        ${MED.map((m) => `<span role="columnheader" class="c">${dot(m)}</span>`).join('')}<span role="columnheader" class="c">${esc(t('h_total'))}</span><span></span></div>
      ${L.map((r) => `<button type="button" class="mt-r" role="row" data-open="${kind}" data-key="${esc(r.label)}"><span class="mt-n" role="cell">${r.rk}</span>
        <span class="mt-l" role="cell">${kind === 'club' ? logo(r.label) : ''}<span><b>${esc(r.label)}</b>${kind === 'club' && r.region ? `<small>${esc(r.region)}</small>` : ''}</span></span>
        ${MED.map((m) => `<span role="cell" class="c num ${r[m] ? '' : 'z'}">${r[m]}</span>`).join('')}<span role="cell" class="c num mt-t">${r.total}</span>${ic.chev}</button>`).join('')}</div>
      ${rows.length > N ? `<button type="button" class="btn btn-ghost more" data-full="${id}">${esc(full[id] ? t('h_show_less') : t('h_show_all', { n: rows.length }))}</button>` : ''}${festOnly(kind, rows) ? `<p class="small muted mt-note">${esc(t(kind === 'region' ? 'h_fest_note_r' : 'h_fest_note_c'))}</p>` : ''}`;
  }
  const chips = (list, cur, attr) => `<div class="chips" role="group">${list.map(([v, l]) => `<button type="button" class="chip" aria-pressed="${v === cur}" data-${attr}="${esc(v)}">${esc(l)}</button>`).join('')}</div>`;
  function medalsHtml() {
    return `<div class="fbar"><div class="seg" role="radiogroup">
        <label><input type="radio" name="mt" value="0" ${!pri ? 'checked' : ''}>${esc(t('h_general'))}</label>
        <label><input type="radio" name="mt" value="1" ${pri ? 'checked' : ''}>${esc(t('h_priangan'))}</label></div>
        ${pri ? '' : chips([['', t('h_all_disc')], ...DISCS.map((d) => [d, dname(d)])], mdisc, 'mdisc')}</div>
      <p class="small muted hnote">${pri ? esc(t('h_pri_note')) + ' ' : ''}${esc(t('h_medal_note'))}</p>
      <div class="seg mside" role="radiogroup"><label><input type="radio" name="ms" value="region" ${mside === 'region' ? 'checked' : ''}>${esc(t('h_by_region'))}</label><label><input type="radio" name="ms" value="club" ${mside === 'club' ? 'checked' : ''}>${esc(t('h_by_club'))}</label></div>
      <div class="mcols" data-side="${mside}"><section data-s="region"><h2>${esc(t('h_by_region'))}</h2>${medalTable('region')}</section><section data-s="club"><h2>${esc(t('h_by_club'))}</h2>${medalTable('club')}</section></div>`;
  }

  // ---------- kategori ----------
  const nameBtn = (a) => `<button type="button" class="nm" data-open="athlete" data-key="${esc(a.id)}">${esc(a.name)}</button>`;
  const apCell = (c, r, a) => `<td class="r num ap">${f3(r.scores && r.scores[a])}${r.app_medals && r.app_medals[a] ? ' ' + dot(r.app_medals[a], `${t('medal_' + r.app_medals[a])} ${apn(c.discipline, a)}`) : ''}</td>`;
  const apLine = (c, r) => { const L = (c.apparatus || []).filter((a) => r.app_medals && r.app_medals[a]); return L.length && c.apparatus.length > 1 ? `<span class="apm">${L.map((a) => `<span>${dot(r.app_medals[a])} ${esc(apn(c.discipline, a))}</span>`).join('')}</span>` : ''; };
  const first = (r) => (r.athletes[0] || {}).id;
  function podium(c) {
    const P = c.results.filter((r) => r.medal).slice(0, 4); if (!P.length) return '';
    return `<div class="podium">${P.map((r) => `<button type="button" class="pod ${r.medal}" data-open="athlete" data-key="${esc(first(r))}"><img class="pod-m" src="assets/img/medali-${r.medal}.webp" alt="${esc(t('medal_' + r.medal))}" width="156" height="180" loading="lazy">
      <span class="pod-f">${r.athletes.map((a) => face(a, 'md')).join('')}</span><span class="pod-t"><b>${r.athletes.map((a) => esc(a.name)).join(' & ')}</b><small>${logo(r.club, 'xs')}<span>${esc(r.club)}</span></small></span><span class="pod-s num">${f3(r.total)}</span></button>`).join('')}</div>`;
  }
  function aaTable(c) {
    const apps = (c.apparatus || []).length > 1 ? c.apparatus : [], N = 10;
    const all = c.results.filter((r) => !club || r.club === club), dns = (c.dns || []).filter((r) => !club || r.club === club);
    const isFull = full[c.code] || club, L = isFull ? all : all.slice(0, N);
    if (!all.length && !dns.length) return `<p class="empty">${esc(t('h_no_filter'))}</p>`;
    const tk = { WAG: 'h_tie_w', MAG: 'h_tie_m' }[c.discipline];   // catatan pemisah nilai seri, hanya bila ada total sama yang tampil
    const tie = tk && L.some((r) => r.total != null && c.results.some((q) => q !== r && q.total != null && +q.total === +r.total));
    return `<div class="tw"><table class="rt"><thead><tr>${c.no_aa ? '' : `<th class="c">${esc(t('h_rank'))}</th>`}<th>${esc(t('h_name'))}</th>${apps.map((a) => `<th class="r ap" title="${esc(apn(c.discipline, a))}">${esc(a)}</th>`).join('')}<th class="r">${esc(t('h_total'))}</th></tr></thead><tbody>
      ${L.map((r) => `<tr data-open="athlete" data-key="${esc(first(r))}" class="${r.medal ? 'top' : ''}">${c.no_aa ? '' : `<td class="c rk"><span class="rank">${r.rank || '–'}</span>${r.medal ? ' ' + dot(r.medal) : ''}${r.mini ? `<small>${esc(miniLabel(r))}</small>` : ''}${r.capped ? `<small title="${esc(t('h_capped_t'))}">${esc(t('h_capped'))}</small>` : ''}</td>`}
        <td class="who"><span class="wh">${logo(r.club, 'sm')}<span>${r.athletes.map(nameBtn).join('')}<small>${esc(r.club)}${r.region ? ' · ' + esc(r.region) : ''}</small>${apLine(c, r)}</span></span></td>
        ${apps.map((a) => apCell(c, r, a)).join('')}<td class="r num tot">${f3(r.total)}</td></tr>`).join('')}
      ${isFull || all.length <= N ? dns.map((r) => `<tr class="is-dns" data-open="athlete" data-key="${esc(first(r))}">${c.no_aa ? '' : '<td class="c rk">–</td>'}<td class="who"><span class="wh">${logo(r.club, 'sm')}<span>${r.athletes.map(nameBtn).join('')}<small>${esc(r.club)}</small></span></span></td>${apps.map(() => '<td class="r ap">–</td>').join('')}<td class="r"><span class="pill bad">DNS</span></td></tr>`).join('') : ''}
      </tbody></table></div>
      ${!club && all.length > N ? `<button type="button" class="btn btn-ghost more" data-full="${esc(c.code)}">${esc(full[c.code] ? t('h_show_less') : t('h_show_all', { n: all.length }))}</button>` : ''}${tie ? `<p class="small muted mt-note">${esc(t(tk))}</p>` : ''}`;
  }
  function festTable(c) {
    const apps = c.apparatus || [], N = 30, key = c.code + ':f', fm = fest[c.code] || '';
    const base = c.results.filter((r) => !club || r.club === club);
    const n = (m) => base.filter((r) => r.ach_medal === m).length;
    const all = base.filter((r) => !fm || r.ach_medal === fm).sort((a, b) => (a.session_id || 0) - (b.session_id || 0) || (a.start_order || 9999) - (b.start_order || 9999));
    const isFull = full[key] || club, L = isFull ? all : all.slice(0, N), cols = apps.length + 4;
    let last = null; const cnt = {}; let run = -1; const runs = [];
    all.forEach((r) => { const k = r.session_id + '|' + r.club; if (k !== last) { runs.push(0); last = k; } runs[runs.length - 1]++; }); last = null;
    return `<div class="fsum" role="group">${[['', t('h_all'), base.length], ...MED.map((m) => [m, t('medal_' + m), n(m)])].map(([m, l, k]) => `<button type="button" class="fs ${m}" aria-pressed="${fm === m}" data-fest="${esc(c.code)}" data-m="${m}">${m ? dot(m) : ''}<span>${esc(l)}</span><b class="num">${k}</b></button>`).join('')}</div>
      <p class="tiny muted hnote">${esc(t('h_start_order'))}</p>
      ${L.length ? `<div class="tw"><table class="rt ft"><thead><tr><th class="c">${esc(t('h_no'))}</th><th>${esc(t('h_name'))}</th>${apps.map((a) => `<th class="r ap" title="${esc(apn(c.discipline, a))}">${esc(a)}</th>`).join('')}<th class="r ap">${esc(t('h_aa'))}</th><th class="r">${esc(t('h_score'))}</th><th class="md">${esc(t('h_medal'))}</th></tr></thead><tbody>
      ${L.map((r) => { const k = r.session_id + '|' + r.club; let g = ''; if (k !== last) { last = k; run++; cnt.i = 0; g = `<tr class="grp"><td colspan="${cols + 1}"><button type="button" data-open="club" data-key="${esc(r.medal_club || r.club)}">${logo(r.club, 'sm')}<b>${esc(r.club)}</b><small>${esc(t('h_n_ath', { n: runs[run] }))}</small></button></td></tr>`; } cnt.i++;
        return g + `<tr class="${cnt.i % 2 ? '' : 'alt'}" data-open="athlete" data-key="${esc(first(r))}"><td class="c no num">${r.start_order || ''}</td><td class="who">${r.athletes.map(nameBtn).join('')}</td>${apps.map((a) => `<td class="r num ap">${f3(r.scores && r.scores[a])}</td>`).join('')}<td class="r num ap">${f3(r.total)}</td><td class="r num tot">${f3(r.ach_score)}</td><td class="md">${r.ach_medal ? `<span class="mp ${r.ach_medal}">${dot(r.ach_medal)}<span>${esc(t('medal_' + r.ach_medal))}</span></span>` : '–'}</td></tr>`; }).join('')}
      </tbody></table></div>` : `<p class="empty">${esc(t('h_no_filter'))}</p>`}
      ${!club && all.length > N ? `<button type="button" class="btn btn-ghost more" data-full="${esc(key)}">${esc(full[key] ? t('h_show_less') : t('h_show_all', { n: all.length }))}</button>` : ''}`;
  }
  function rules(c, ach) {
    const o = [], app = c.results.some((r) => r.app_medals && Object.keys(r.app_medals).length);
    if (c.exhibition) o.push(t('h_exhibition'));
    if (app) o.push(t(c.discipline === 'RG' && !c.max2 ? 'h_rules_fest' : 'h_rules_app'));
    if (app && c.max2) o.push(t('h_rules_max2'));
    if (c.no_aa) o.push(t('h_rules_noaa', { n: c.results.length })); else if (!ach) o.push(t('h_rules_aa3'));
    if (ach) o.push(t('h_ach_note'));
    o.push(t('h_published', { d: JO.fmtDateTime(c.published_at) }) + '.');
    return `<details class="rules"><summary>${ic.chev}${esc(t('h_rules'))}</summary><p>${o.map(esc).join(' ')}</p></details>`;
  }
  function catBody(c) {
    const ach = c.results.some((r) => r.ach_medal), v = view[c.code] || 'aa';
    return `<div class="cb-top">${ach ? `<div class="seg" role="radiogroup"><label><input type="radio" name="v-${esc(c.code)}" data-view="${esc(c.code)}" value="aa" ${v === 'aa' ? 'checked' : ''}>${esc(t('h_aa_title'))}</label><label><input type="radio" name="v-${esc(c.code)}" data-view="${esc(c.code)}" value="ft" ${v === 'ft' ? 'checked' : ''}>${esc(t('h_ach_title'))}</label></div>` : ''}${rules(c, ach)}</div>
      ${v === 'ft' ? festTable(c) : (club ? '' : podium(c)) + aaTable(c)}`;
  }
  function catCard(c) {
    const on = open.has(c.code), g = c.results.filter((r) => r.medal === 'emas')[0];
    const n = c.results.filter((r) => !club || r.club === club).length, pair = c.results.some((r) => r.athletes.length > 1);
    return `<section class="hcat" id="c-${esc(c.code)}" data-cat="${esc(c.code)}"><h2><button type="button" class="hcat-h" aria-expanded="${on}" data-toggle="${esc(c.code)}"><span class="hcat-t"><b>${esc(ccat(c))}</b><small>${esc(t(pair ? 'h_n_ent' : 'h_n_ath', { n }))}${g ? ` <span class="hcat-g">${dot('emas')} ${g.athletes.map((a) => esc(a.name)).join(' & ')}</span>` : ''}</small></span>${ic.chev}</button></h2>
      <div class="hcat-b" ${on ? '' : 'hidden'}>${on ? catBody(c) : ''}</div></section>`;
  }
  function teamSection(lv) {
    // judul kartu selalu nama klub; label tim hanya bila klub itu punya lebih dari satu tim di level ini
    const jml = {}, urut = {}; lv.results.forEach((r) => { jml[r.club] = (jml[r.club] || 0) + 1; });
    const label = (r) => {
      if (jml[r.club] < 2) return '';
      const m = /tim\s*\(?\s*(\d+)\s*\)?/i.exec(r.name); if (m) return t('h_tim') + ' ' + m[1];
      const kata = new Set(r.club.toLowerCase().split(/\s+/)), sisa = r.name.split(/\s+/).filter((w) => !kata.has(w.toLowerCase())).join(' ');
      urut[r.club] = (urut[r.club] || 0) + 1; return sisa || t('h_tim') + ' ' + urut[r.club];
    };
    // kepala kartu selalu setinggi yang sama; daftar anggota terlipat dan dibuka lewat baris di bawahnya
    return `<section class="hcat is-team"><div class="tmh"><h2 class="hcat-tm">${esc(t('h_team', { d: dname(lv.discipline), l: lv.level }))}</h2><p class="hnote">${esc(t('h_team_note', { k: K }))}</p></div>
      <div class="tms">${lv.results.map((r, n) => { const lb = label(r), key = `${lv.discipline}-${lv.level}-${n}`.replace(/[^A-Za-z0-9-]+/g, '_'), on = tmOpen.has(key); return `<article class="tm${on ? ' buka' : ''}">
        <header>${logo(r.club, 'md')}<span class="tm-n">${lb ? `<small class="tm-l">${esc(lb)}</small>` : ''}<strong>${esc(r.club)}</strong></span><span class="tm-t"><span class="tm-r">${r.trophy ? dot(MED[r.rank - 1]) : ''}<span>${r.rank ? esc(t('h_rank_n', { n: r.rank })) : '–'}</span></span><b class="num">${f3(r.total)}</b></span></header>
        <button type="button" class="tm-x" aria-expanded="${on}" aria-controls="tm-${key}" data-tm="${key}"><span>${esc(t('h_n_members', { n: r.members.length }))}</span>${ic.chev}</button>
        <div class="tm-d" id="tm-${key}"><ul>${r.members.map((m) => `<li class="${m.counted ? '' : 'tak'}"><button type="button" class="nm" data-open="athlete" data-key="${esc(m.athlete_id)}">${esc(m.name)}</button><span class="num">${m.total != null ? f3(m.total) : '–'}</span></li>`).join('')}</ul></div></article>`; }).join('')}</div></section>`;
  }
  const catsHere = () => R.filter((c) => c.discipline === tab && (c.results.length || (c.dns || []).length));
  const catsShown = () => catsHere().filter((c) => (!chip || divLabel(c) === chip) && (!club || c.results.some((r) => r.club === club) || (c.dns || []).some((r) => r.club === club)));
  function discHtml() {
    const cats = catsHere(), teams = TR.filter((x) => x.discipline === tab && (!chip || x.level === chip));
    if (!cats.length && !teams.length) return `<p class="empty">${esc(t('h_empty'))}</p>`;
    const divs = [...new Set(cats.map(divLabel))], clubs = [...new Set(cats.flatMap((c) => c.results.map((r) => r.club)))].sort((a, b) => a.localeCompare(b)), S = catsShown();
    return `<div class="fbar">${divs.length > 1 ? chips([['', t('h_all')], ...divs.map((d) => [d, d])], chip, 'chip') : ''}
        <div class="fsel"><label><span class="sr-only">${esc(t('h_filter_cat'))}</span><select id="fcat"><option value="">${esc(t('h_filter_cat'))}</option>${cats.map((c) => `<option value="${esc(c.code)}">${esc(ccat(c))}</option>`).join('')}</select></label>
        <label><span class="sr-only">${esc(t('h_filter_club'))}</span><select id="fclub"><option value="">${esc(t('h_all_club'))}</option>${clubs.map((x) => `<option ${x === club ? 'selected' : ''} value="${esc(x)}">${esc(x)}</option>`).join('')}</select></label></div></div>
      <div class="fcount"><span class="small muted">${esc(t('h_n_cat', { n: S.length }))}</span>${chip || club ? `<button type="button" class="btn-link small" data-reset="1">${esc(t('h_reset'))}</button>` : ''}</div>
      <div id="cats">${S.map(catCard).join('') || `<p class="empty">${esc(t('h_no_filter'))}</p>`}${teams.map(teamSection).join('')}</div>`;
  }

  // ---------- pencarian ----------
  function athRow(x, o) {   // baris atlet di pencarian dan rincian
    o = o || {}; const E = x.ent.filter((e) => o.pri == null || !!e.c.jabar_only === o.pri).filter((e) => !o.disc || e.c.discipline === o.disc);
    return `<button type="button" class="ar" data-open="${o.to || 'athlete'}" data-key="${esc(x.id)}">${face(x)}<span class="ar-t"><b>${esc(x.name)}</b>${o.noclub ? '' : `<small>${logo(x.mclub, 'xs')}<span>${esc(x.club)}</span></small>`}
      ${E.map((e) => { const ms = e.dns ? [] : medalsOf(e); const extra = e.dns ? t('h_dns') : e.r.mini ? miniLabel(e.r) : '', fe = e.dns ? '' : e.r.ach_medal;
        return `<span class="ar-e"><span class="ar-c">${esc(dname(e.c.discipline))} · ${esc(ccat(e.c))}</span>${ms.length || fe ? `<span class="ar-m">${ms.map((m) => `<span class="mp ${m.m}">${dot(m.m)}<span>${esc(m.l)}</span></span>`).join('')}${fe ? `<span class="mp ${fe}">${dot(fe)}<span>${esc(t('h_fest', { m: t('medal_' + fe).toLowerCase() }))}</span></span>` : ''}</span>` : ''}${extra ? `<span class="ar-x">${esc(extra)}</span>` : ''}</span>`; }).join('')}</span>${ic.chev}</button>`;
  }
  function searchHtml() {
    const words = norm(q).split(/\s+/).filter(Boolean);
    const hit = [...ATH.values()].filter((x) => words.every((w) => x.hay.includes(w)));
    const nm = (x) => (words.every((w) => norm(x.name).includes(w)) ? 0 : 1);
    hit.sort((a, b) => nm(a) - nm(b) || a.name.localeCompare(b.name));
    const pl = [], seen = new Set();
    ATH.forEach((x) => { [['club', x.mclub], ['region', x.region]].forEach(([k, l]) => { if (l && !seen.has(k + l) && words.every((w) => norm(l).includes(w))) { seen.add(k + l); pl.push([k, l]); } }); });
    if (!hit.length && !pl.length) return `<p class="empty">${esc(t('h_q_none', { q }))}</p>`;
    const N = 20, L = full.q ? hit.slice(0, 200) : hit.slice(0, N);
    return `${pl.length ? `<h2 class="sh">${esc(t('h_places'))}</h2><div class="pls">${pl.slice(0, 8).map(([k, l]) => `<button type="button" class="pl" data-open="${k}" data-key="${esc(l)}">${k === 'club' ? logo(l, 'sm') : `<span class="klogo sm is-pin">${ic.pin}</span>`}<b>${esc(l)}</b></button>`).join('')}</div>` : ''}
      <h2 class="sh">${esc(t('h_q_n', { n: hit.length }))}</h2><div class="als two">${L.map((x) => athRow(x, { to: want && x.ent.some((e) => !e.dns) ? want : '' })).join('')}</div>
      ${hit.length > N && !full.q ? `<button type="button" class="btn btn-ghost more" data-full="q">${esc(t('h_show_all', { n: hit.length }))}</button>` : ''}`;
  }

  // ---------- kerangka halaman ----------
  function box(keep) {
    const b = app.querySelector('#tabbox'); if (!b) return;
    const y = keep ? window.scrollY : null;
    app.querySelector('.tabs').hidden = q.length > 1; app.querySelector('.hh').classList.toggle('is-q', q.length > 1);
    b.innerHTML = q.length > 1 ? searchHtml() : tab === 'medals' ? medalsHtml() : discHtml();
    faces(b); if (y != null) window.scrollTo(0, y);
  }
  function setWant() {   // dari hero: hasil pencarian langsung membuka kartu atau grid atlet itu
    app.querySelectorAll('[data-want]').forEach((z) => z.setAttribute('aria-pressed', z.dataset.want === want));
    app.querySelector('#hq').placeholder = t(want ? 'h_q_ath' : 'h_q'); app.querySelector('.hh-n').textContent = want ? t('h_want_' + want) : ''; if (q.length > 1) box();
  }
  function render() {
    const tabs = [['medals', t('h_medals')], ...DISCS.map((d) => [d, dname(d)])];
    const mk = (k, a, b, img) => `<button type="button" class="hh-c" data-want="${k}" aria-pressed="${want === k}"><img src="assets/img/hasil/${img}.webp" alt="" width="540" height="960"><span><b>${esc(t(a))}</b><small>${esc(t(b))}</small></span>${ic.chev}</button>`;
    app.innerHTML = `<section class="hh"><span class="hh-s">${JO.star27}</span>
      <h1>${t('h_hero')}</h1>
      <div class="hh-v"><img src="assets/img/hero/atlet-kartu.webp" srcset="assets/img/hero/atlet-kartu-640.webp 640w, assets/img/hero/atlet-kartu.webp 1090w" sizes="(max-width:760px) 62vw, 42vw" alt="${esc(t('h_hero_alt'))}" width="1090" height="1228" fetchpriority="high"></div>
      <div class="hh-t"><p>${esc(t('h_lead'))}</p>
      <div class="hq">${ic.find}<label class="sr-only" for="hq">${esc(t('h_q'))}</label><input id="hq" type="search" enterkeyhint="search" autocomplete="off" placeholder="${esc(t(want ? 'h_q_ath' : 'h_q'))}" value="${esc(q)}"><button type="button" class="hq-x" aria-label="${esc(t('h_q_clear'))}" ${q ? '' : 'hidden'}>${ic.x}</button></div>
      <p class="hh-n" role="status">${want ? esc(t('h_want_' + want)) : ''}</p>
      <p class="hh-k">${esc(t('h_cele'))}</p><div class="hh-b">${mk('card', 'k_title', 'h_w_card', 'contoh-kartu')}${mk('grid', 'g_title', 'h_w_grid', 'contoh-grid')}</div></div></section>
      <div class="tabs htabs" role="tablist">${tabs.map(([k, l]) => `<button role="tab" aria-selected="${tab === k}" data-tab="${k}">${esc(l)}</button>`).join('')}</div>
      <div id="tabbox"></div>`;
    const inp = app.querySelector('#hq'), x = app.querySelector('.hq-x'); let tm;
    inp.oninput = () => { x.hidden = !inp.value; clearTimeout(tm); tm = setTimeout(() => { q = inp.value.trim(); full.q = false; box(); }, 180); };
    x.onclick = () => { inp.value = ''; q = ''; x.hidden = true; box(); inp.focus(); };
    box();
    const tb = app.querySelector('.htabs'), on = tb.querySelector('[aria-selected=true]');
    if (on) tb.scrollLeft = on.offsetLeft - (tb.clientWidth - on.offsetWidth) / 2;
    G.garisTab(tb, '[aria-selected=true]');
  }
  function redrawCat(code) {
    const s = document.getElementById('c-' + code), c = R.find((z) => z.code === code); if (!s || !c) return;
    const b = s.querySelector('.hcat-b'), on = open.has(code);
    s.querySelector('.hcat-h').setAttribute('aria-expanded', on); b.hidden = !on; b.innerHTML = on ? catBody(c) : ''; if (on) faces(b);
  }
  const G = window.GIGerak || { muncul() {}, lipat(el, on, f) { el.hidden = !on; if (f) f(); }, garisTab() {} };
  const lembut = () => app.querySelectorAll('#cats, .mcols').forEach((x) => G.muncul(x, true));   // hasil saringan muncul lembut, tombolnya sendiri tidak berkedip
  const toCat = (code, smooth) => { const s = document.getElementById('c-' + code); if (s) s.scrollIntoView({ block: 'start', behavior: smooth && !STILL ? 'smooth' : 'auto' }); };
  const STILL = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);

  document.addEventListener('click', (e) => {
    const g = (s) => e.target.closest(s); let b;
    if ((b = g('[data-want]'))) { want = want === b.dataset.want ? '' : b.dataset.want; setWant(); if (want) { const i = app.querySelector('#hq'); i.focus({ preventScroll: true }); i.scrollIntoView({ block: 'center', behavior: STILL ? 'auto' : 'smooth' }); } return; }
    if ((b = g('[data-tab]'))) { tab = b.dataset.tab; chip = ''; club = ''; history.replaceState(history.state, '', '#' + tab); app.querySelectorAll('[data-tab]').forEach((z) => z.setAttribute('aria-selected', z === b)); b.scrollIntoView({ inline: 'center', block: 'nearest' }); G.garisTab(b.parentNode, '[aria-selected=true]'); box(); G.muncul(app.querySelector('#tabbox')); return; }
    if ((b = g('[data-open]'))) { const s = window.getSelection && String(window.getSelection()); if (s && !e.target.closest('button')) return; push({ k: b.dataset.open, id: b.dataset.key, pri: q.length > 1 || (tab !== 'medals' && !stack.length) ? null : stack.length ? stack[stack.length - 1].pri : pri, disc: tab === 'medals' && !stack.length && !pri ? mdisc : '' }, b); return; }
    if ((b = g('[data-tm]'))) { const k = b.dataset.tm, on = !tmOpen.has(k); if (on) tmOpen.add(k); else tmOpen.delete(k); b.closest('.tm').classList.toggle('buka', on); b.setAttribute('aria-expanded', String(on)); return; }
    if ((b = g('[data-toggle]'))) {
      const c = b.dataset.toggle, s = document.getElementById('c-' + c), bd = s && s.querySelector('.hcat-b');
      const nb = (document.querySelector('header.nv, .topbar') || { getBoundingClientRect: () => ({ bottom: 0 }) }).getBoundingClientRect().bottom;
      if (open.has(c)) {
        open.delete(c); b.setAttribute('aria-expanded', 'false');
        // kepala kategori sedang menempel di atas (isi sudah tergulir jauh): tutup langsung dan kembali ke kepalanya, supaya halaman tidak melompat
        if (!bd || s.getBoundingClientRect().top < nb) { redrawCat(c); toCat(c); G.muncul(s, true); }
        else G.lipat(bd, false, () => redrawCat(c));
      } else { open.add(c); redrawCat(c); G.lipat(bd, true); }
      return;
    }
    if ((b = g('[data-full]'))) { const k = b.dataset.full, was = full[k]; full[k] = !was; const s = b.closest('.hcat'); if (s) { redrawCat(s.dataset.cat); if (was) toCat(s.dataset.cat); G.muncul(s.querySelector('.hcat-b'), true); } else { box(true); lembut(); } return; }
    if ((b = g('[data-fest]'))) { fest[b.dataset.fest] = fest[b.dataset.fest] === b.dataset.m ? '' : b.dataset.m; redrawCat(b.dataset.fest); { const z = document.getElementById('c-' + b.dataset.fest); if (z) G.muncul(z.querySelector('.hcat-b'), true); } return; }
    if ((b = g('[data-chip]'))) { chip = b.dataset.chip; const S = catsShown(); if (chip && S.length === 1) open.add(S[0].code); box(true); lembut(); return; }
    if ((b = g('[data-mdisc]'))) { mdisc = b.dataset.mdisc; box(true); lembut(); return; }
    if (g('[data-reset]')) { chip = ''; club = ''; box(true); lembut(); return; }
    if (g('.totop')) { window.scrollTo({ top: 0, behavior: STILL ? 'auto' : 'smooth' }); }
  });
  document.addEventListener('change', (e) => {
    const el = e.target;
    if (el.name === 'mt') { pri = el.value === '1'; if (pri) mdisc = ''; box(true); lembut(); const n = app.querySelector('input[name=mt]:checked'); if (n) n.focus({ preventScroll: true }); } else if (el.name === 'ms') { mside = el.value; app.querySelector('.mcols').dataset.side = mside; lembut(); } else if (el.dataset.view) { view[el.dataset.view] = el.value; redrawCat(el.dataset.view); { const z = document.getElementById('c-' + el.dataset.view); if (z) G.muncul(z.querySelector('.hcat-b table, .hcat-b .tw, .hcat-b') , true); } const n = document.querySelector(`[data-view="${el.dataset.view}"][value="${el.value}"]`); if (n) n.focus({ preventScroll: true }); } else if (el.id === 'fclub') { club = el.value; if (club) catsShown().forEach((c) => open.add(c.code)); box(true); lembut(); } else if (el.id === 'fcat' && el.value) { const c = el.value; chip = ''; club = ''; open.clear(); open.add(c); box(); toCat(c, true); }
  });

  // ---------- jendela rincian (tombol Kembali di ponsel menutup satu tingkat) ----------
  let dlg = null, stack = [], opener = null;
  function ensureDlg() {
    if (dlg) return; dlg = document.createElement('dialog'); dlg.className = 'adlg hdlg'; document.body.appendChild(dlg);
    dlg.addEventListener('click', (e) => { if (e.target === dlg || e.target.closest('.dx')) history.go(-stack.length); else if (e.target.closest('.dbk')) history.back(); else { const c = e.target.closest('[data-dd]'); if (c) { stack[stack.length - 1].disc = c.dataset.dd; paint(); } } });
    dlg.addEventListener('change', (e) => { if (e.target.name === 'kmode') { stack[stack.length - 1].k = e.target.value; paint(true); const r = dlg.querySelector('[name=kmode]:checked'); if (r) r.focus({ preventScroll: true }); } });
    dlg.addEventListener('cancel', (e) => { e.preventDefault(); history.back(); });
  }
  function push(v, btn) {
    ensureDlg(); if (v.k === 'athlete' && !ATH.has(v.id)) return;
    if (stack.length) stack[stack.length - 1].y = dlg.scrollTop; else opener = btn;
    stack.push(v); history.pushState({ d: stack.length }, '', location.href); paint(true);
  }
  window.addEventListener('popstate', (e) => {
    const d = Math.min((e.state && e.state.d) || 0, stack.length); if (!dlg || d === stack.length) return;
    stack.length = d;
    if (!d) { document.documentElement.classList.remove('dlg-on'); dlg.close(); if (opener && document.contains(opener)) opener.focus({ preventScroll: true }); } else paint();
  });
  const show = () => { if (!dlg.open) { document.documentElement.classList.add('dlg-on'); dlg.showModal(); } };
  function paint(fresh) {
    const v = stack[stack.length - 1];
    if ((v.k === 'card' || v.k === 'grid') && !BIO.has(v.id) && !v.tried) {   // dibuka langsung dari hero: ambil data foto dulu
      dlg.innerHTML = bar() + '<div class="empty"><span class="spinner"></span></div>'; show();
      v.tried = true; loadBio(v).then(() => { if (stack[stack.length - 1] === v) paint(true); }); return;
    }
    if (v.k === 'card' || v.k === 'grid') { const d = cardData(v.id), X = v.k === 'grid' ? JO_GRID : JO_KARTU; dlg.innerHTML = bar() + X.html(d); show(); dlg.setAttribute('aria-label', t(v.k === 'grid' ? 'g_title' : 'k_title')); dlg.scrollTop = 0; X.mount(dlg, d); return; }
    dlg.innerHTML = v.k === 'athlete' ? athView(v) : placeView(v);
    dlg.setAttribute('aria-label', v.k === 'athlete' ? ATH.get(v.id).name : v.id);
    show();
    dlg.scrollTop = fresh ? 0 : v.y || 0; faces(dlg);
    if (v.k === 'athlete') loadBio(v);
  }
  const bar = () => `<div class="dbar">${stack.length > 1 ? `<button type="button" class="dbk">${ic.chev}${esc(t('h_back'))}</button>` : '<span></span>'}<button type="button" class="dx" aria-label="${esc(t('h_close'))}">${ic.x}</button></div>`;

  function placeView(v) {
    const isC = v.k === 'club', o = { pri: v.pri, disc: v.disc };
    const key = (e) => (isC ? (e.r.medal_club || e.r.club) : e.r.region);
    const mine = [...ATH.values()].map((x) => ({ x, ent: x.ent.filter((e) => key(e) === v.id && (v.pri == null || !!e.c.jabar_only === v.pri)) })).filter((y) => y.ent.length);
    const discs = DISCS.filter((d) => mine.some((y) => y.ent.some((e) => e.c.discipline === d)));
    if (v.disc && !discs.includes(v.disc)) v.disc = o.disc = '';
    const T = tally(isC ? 'club' : 'region', o).find((r) => r.label === v.id) || { emas: 0, perak: 0, perunggu: 0, total: 0, region: (mine[0] || { x: {} }).x.region };
    const cur = mine.map((y) => ({ x: y.x, ent: y.ent.filter((e) => !v.disc || e.c.discipline === v.disc) })).filter((y) => y.ent.length);
    const sc = (y) => { const c = [0, 0, 0]; y.ent.forEach((e) => { if (!e.dns && !e.c.exhibition) medalsOf(e).forEach((m) => c[MED.indexOf(m.m)]++); }); return c; };
    cur.forEach((y) => { y.s = sc(y); });
    const by = (a, b) => b.s[0] - a.s[0] || b.s[1] - a.s[1] || b.s[2] - a.s[2] || a.x.name.localeCompare(b.x.name);
    // medali Festival dihitung terpisah: tidak masuk tabel perolehan medali
    const F = { emas: 0, perak: 0, perunggu: 0 }; mine.forEach((y) => y.ent.forEach((e) => { if (!e.dns && !e.c.exhibition && e.r.ach_medal && e.r.athletes[0].id === y.x.id) F[e.r.ach_medal]++; }));
    const nF = F.emas + F.perak + F.perunggu, isF = (y) => y.ent.some((e) => !e.dns && !e.c.exhibition && e.r.ach_medal), fr = (y) => Math.min(...y.ent.map((e) => (e.r && e.r.ach_medal ? MED.indexOf(e.r.ach_medal) : 9)));
    const tiles = (O, c) => `<ul class="tl ${c}">${MED.map((m) => `<li class="${m}"><img src="assets/img/medali-${m}.webp" alt="" width="156" height="180"><b class="num">${O[m]}</b><span>${esc(t('medal_' + m))}</span></li>`).join('')}</ul>`;
    const win = cur.filter((y) => y.s.some(Boolean)).sort(by), fes = cur.filter((y) => !y.s.some(Boolean) && isF(y)).sort((a, b) => fr(a) - fr(b) || a.x.name.localeCompare(b.x.name)), rest = cur.filter((y) => !y.s.some(Boolean) && !isF(y)).sort(by);
    const pair = win.some((y) => y.ent.some((e) => e.r.athletes.length > 1 && medalsOf(e).length));
    const clubs = isC ? [] : [...new Set(cur.map((y) => y.x.mclub))].sort((a, b) => a.localeCompare(b));
    return `${bar()}<header class="plh">${isC ? logo(v.id, 'lg') : `<span class="klogo lg is-pin">${ic.pin}</span>`}<div><h2>${esc(v.id)}</h2><p>${isC && T.region ? esc(T.region) + ' · ' : ''}${esc(t('h_n_ath', { n: cur.length }))}${v.pri ? ' · ' + esc(t('h_priangan')) : ''}</p></div>
        ${T.total || !nF ? (nF ? `<p class="tl-h">${esc(t('h_tl_main'))}</p>` : '') + tiles(T, '') : ''}${nF ? `<p class="tl-h">${esc(t('h_tl_fest'))}</p>` + tiles(F, 'is-f') : ''}</header>
      <div class="db">${discs.length > 1 ? chips([['', t('h_all')], ...discs.map((d) => [d, dname(d)])], v.disc || '', 'dd') : ''}
        ${clubs.length > 1 ? `<h3 class="dsec">${esc(t('h_clubs_here'))} (${clubs.length})</h3><div class="pls">${clubs.map((l) => `<button type="button" class="pl" data-open="club" data-key="${esc(l)}">${logo(l, 'sm')}<b>${esc(l)}</b></button>`).join('')}</div>` : ''}
        ${win.length || !fes.length ? `<h3 class="dsec">${esc(t('h_medalists'))} (${win.length})</h3>` : ''}${win.length ? `<div class="als">${win.map((y) => athRow(y.x, { ...o, noclub: isC })).join('')}</div>${pair ? `<p class="tiny muted hnote">${esc(t('h_pair_note'))}</p>` : ''}` : fes.length ? '' : `<p class="small muted">${esc(t('h_no_medal'))}</p>`}
        ${fes.length ? `<h3 class="dsec">${esc(t(win.length ? 'h_fest_more' : 'h_fest_win'))} (${fes.length})</h3><div class="als">${fes.map((y) => athRow(y.x, { ...o, noclub: isC })).join('')}</div>` : ''}
        ${rest.length ? `<details class="oth" ${win.length || fes.length ? '' : 'open'}><summary>${ic.chev}${esc(t('h_others'))} (${rest.length})</summary><div class="als">${rest.map((y) => athRow(y.x, { ...o, noclub: isC })).join('')}</div></details>` : ''}</div>`;
  }

  const shareBtn = (id, k, a, b, p) => `<button type="button" class="kt-open is-${k}" data-open="${k}" data-key="${esc(id)}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" aria-hidden="true">${p}</svg><span><b>${esc(t(a))}</b><small>${esc(t(b))}</small></span>${ic.chev}</button>`;
  const BIO = new Map();
  const teamsOf = (id) => TR.flatMap((lv) => lv.results.filter((r) => r.members.some((m) => m.athlete_id === id && !m.dns)).map((r) => ({ lv, r })));
  function cardData(id) {   // isi kartu Instagram (assets/js/kartu.js)
    const x = ATH.get(id), B = BIO.get(id) || {}, count = { emas: 0, perak: 0, perunggu: 0 }, items = [], ran = x.ent.filter((e) => !e.dns), many = ran.length > 1;
    ran.forEach((e) => {
      const { c, r } = e, cc = many ? ccat(c) : '', one = (c.apparatus || []).length < 2;
      medalsOf(e).forEach((y, i) => { count[y.m]++; const a = (c.apparatus || []).find((z) => apn(c.discipline, z) === y.l && r.app_medals && r.app_medals[z]); items.push({ m: y.m, l: one ? ccat(c) : y.l, c: one ? '' : cc, s: f3(a && !(i === 0 && r.medal) ? r.scores[a] : r.total) }); });
      if (r.ach_medal) { count[r.ach_medal]++; items.push({ m: r.ach_medal, l: t('h_festival'), c: cc, s: f3(r.ach_score) }); }
      if (r.mini) items.push({ m: '', l: miniLabel(r), c: cc, s: r.medal ? '' : f3(r.total) });
    });
    teamsOf(id).filter(({ r }) => r.rank && r.rank <= 3).forEach(({ lv, r }) => items.push({ m: MED[r.rank - 1], l: t('h_card_team', { r: r.rank }), c: lv.level, s: f3(r.total) }));
    items.sort((a, b) => (MED.indexOf(a.m) + 4) % 4 - (MED.indexOf(b.m) + 4) % 4);
    const top = ran.filter((e) => e.r.rank && e.r.rank <= 10).sort((a, b) => a.r.rank - b.r.rank)[0];
    if (!items.length) ran.forEach((e) => items.push({ m: '', l: ccat(e.c), c: '', s: f3(e.r.total) }));
    return { id, discs: [...new Set(x.ent.map((e) => e.c.discipline))], name: x.name, ini: ini(x.name), club: x.club, logo: LOGO[x.club] ? `assets/img/klub/${LOGO[x.club]}.webp` : '', count, items,
      sub: [...new Set(ran.map((e) => dname(e.c.discipline)))].concat(many ? [] : ran.map((e) => ccat(e.c))).join(' · '), rank: top ? { r: top.r.rank, n: top.c.results.filter((z) => z.rank != null).length } : null,
      thumb: B.photo || '', path: B.photo_path || '', hidden: !!B.photo_hidden, medali: (l) => (JO.lang === 'en' ? l + ' medal' + (Object.values(count).reduce((a, b) => a + b, 0) > 1 ? 's' : '') : 'Medali ' + l.toLowerCase()) };
  }
  function athView(v) {
    const x = ATH.get(v.id), B = BIO.get(x.id), meta = [B && B.age ? t('h_age', { n: B.age }) : '', x.gender === 'M' ? t('h_m') : x.gender === 'F' ? t('h_f') : '', [...new Set(x.ent.map((e) => dname(e.c.discipline)))].join(', ')].filter(Boolean);
    const place = B ? [...new Set([B.kab_kota, B.province].filter(Boolean))].join(', ') : x.region;
    const pic = B && B.photo ? `<img class="pf-pic" src="${esc(B.photo)}" alt="${esc(x.name)}">` : `<span class="pf-pic pf-ini"><b>${esc(ini(x.name))}</b>${B && B.photo_hidden ? `<span class="pf-lock">${ic.lock}</span>` : ''}</span>`;
    const teams = teamsOf(x.id);
    return `${bar()}<header class="pf">${pic}<div class="pf-info">${x.no ? `<span class="bib">${esc(x.no)}</span>` : ''}<h2>${esc(x.name)}</h2><p class="pf-meta">${esc(meta.join(' · '))}</p>
        <button type="button" class="pf-k" data-open="club" data-key="${esc(x.mclub)}">${logo(x.mclub, 'sm')}<b>${esc(x.club)}</b>${ic.chev}</button>${place ? `<p class="pf-city">${ic.pin}<span>${esc(place)}</span></p>` : ''}</div></header>
      <div class="db"><h3 class="dsec">${esc(t('h_achieve'))}</h3>${x.ent.map((e) => entry(x, e)).join('')}
        ${teams.map(({ lv, r }) => `<section class="en"><h4>${esc(t('h_team_res', { n: r.name }))}<small>${esc(dname(lv.discipline))} · ${esc(lv.level)}</small></h4><p class="en-r"><strong>${esc(t('h_place', { r: r.rank, n: lv.results.length }))}</strong> · ${f3(r.total)}</p></section>`).join('')}
        ${B && x.ent.some((e) => !e.dns) ? `<div class="kt-two">${shareBtn(x.id, 'card', 'k_open', 'k_open_s', '<path d="M12 15V4M8 7.5L12 3.5l4 4M5 12.5v6A1.5 1.5 0 0 0 6.5 20h11a1.5 1.5 0 0 0 1.5-1.5v-6"/>')}${shareBtn(x.id, 'grid', 'h_grid', 'h_grid_s', '<rect x="4" y="4" width="7" height="7" rx="1.5"/><rect x="13" y="4" width="7" height="7" rx="1.5"/><rect x="4" y="13" width="7" height="7" rx="1.5"/><path d="M16.5 13.5v6M13.5 16.5h6"/>')}</div>` : ''}
        <details class="cert"><summary><span class="cert-b">${ic.dl}<span>${esc(t('h_cert'))}</span></span><span class="cert-s">${ic.lock}${esc(t('h_cert_s'))}${ic.chev}</span></summary><p>${esc(t('h_cert_t'))}</p></details>
        ${B && B.photo_hidden ? `<p class="tiny muted pdp">${ic.lock}<span>${esc(t('h_pdp'))}</span></p>` : ''}</div>`;
  }
  function entry(x, e) {
    const { c, r } = e, w = r.athletes.filter((a) => a.id !== x.id).map((a) => a.name).join(', ');
    const h = `<h4>${esc(ccat(c))}<small>${esc(dname(c.discipline))}${w ? ' · ' + esc(t('h_with', { n: w })) : ''}</small></h4>`;
    if (e.dns) return `<section class="en">${h}<p><span class="pill bad">${esc(t('h_dns'))}</span></p></section>`;
    const ms = medalsOf(e), big = ms.map((m) => `<li class="${m.m}"><img src="assets/img/medali-${m.m}.webp" alt="" width="156" height="180"><span><b>${esc(t('medal_' + m.m))}</b><small>${esc(m.l)}</small></span></li>`).join('');
    const sub = [r.mini ? `<span class="pill gold">${esc(miniLabel(r))}</span>` : '', r.ach_medal ? `<span class="mp ${r.ach_medal}">${dot(r.ach_medal)}<span>${esc(t('h_fest', { m: t('medal_' + r.ach_medal).toLowerCase() }))}</span></span>` : ''].join('');
    const nn = c.results.filter((z) => z.rank != null).length, apps = c.apparatus || [];
    return `<section class="en">${h}${big ? `<ul class="bm">${big}</ul>` : ''}
      <div class="en-r"><span>${r.rank ? `<strong>${esc(t('h_place', { r: r.rank, n: nn }))}</strong>` : ''}${sub}</span><span class="en-t"><small>${esc(t('h_total'))}</small><b class="num">${f3(r.total)}</b></span>${r.ach_score != null ? `<span class="en-t"><small>${esc(t('h_avg'))}</small><b class="num">${f3(r.ach_score)}</b></span>` : ''}</div>
      ${apps.length > 1 ? `<div class="sg" aria-label="${esc(t('h_scores'))}">${apps.map((a) => `<span class="${r.app_medals && r.app_medals[a] ? r.app_medals[a] : ''}"><small>${esc(apn(c.discipline, a))}</small><b class="num">${f3(r.scores && r.scores[a])}</b></span>`).join('')}</div>` : ''}
      ${r.vt1 != null ? `<p class="tiny muted hnote">${esc(t('h_v1', { s: f3(r.vt1) }))}</p>` : ''}</section>`;
  }
  async function loadBio(v) {
    if (BIO.has(v.id)) return;
    try { BIO.set(v.id, (await rpc('public_result_bio', { p_id: v.id })) || {}); } catch (e) { return; }
    if (v.k !== 'athlete') return;
    if (stack.length && stack[stack.length - 1] === v) { const y = dlg.scrollTop; v.y = y; paint(); }
  }

  async function init() {
    JO.header('hasil.html'); JO.footer(); JO.applyI18n();
    if (/^#(MAG|WAG|RG|AER|medals)$/.test(location.hash)) tab = location.hash.slice(1);
    if (/^#(kartu|grid)$/.test(location.hash)) want = location.hash === '#grid' ? 'grid' : 'card';   // dari hero beranda
    history.replaceState(null, '', location.href);
    // Hasil sudah final dan dibekukan: halaman membaca satu berkas tetap (assets/data/hasil-2026.json), bukan basis data.
    // Berkas dibuat ulang dengan: python3 tools/gi-2027/bekukan_hasil.py (lihat keterangan di berkas itu).
    // Bila berkas tidak bisa diambil, halaman kembali bertanya ke basis data seperti dulu.
    const BEKU = 'baru/assets/data/hasil-2026.json?v=675c052163';
    const pakai = (res, cfg, tr) => { R = res; TR = tr || []; K = cfg.registration.team_counting || 4; window.JO_DISC = Object.fromEntries(cfg.disciplines.map((d) => [d.code, d])); };
    try { localStorage.removeItem('jo26-hasil-1'); } catch (e) {}   // salinan lama di peramban tidak dipakai lagi
    let beku = null;
    try { const f = await fetch(BEKU, { credentials: 'same-origin' }); if (f.ok) beku = await f.json(); } catch (e) { beku = null; }
    if (beku && Array.isArray(beku.r) && beku.c && beku.c.disciplines) pakai(beku.r, beku.c, beku.t);
    else {
      try { const x = await Promise.all([rpc('public_results', { p_discipline: null }), rpc('public_config'), rpc('public_team_results', { p_discipline: null }).catch(() => [])]); pakai(x[0], x[1], x[2]); }
      catch (e) { app.innerHTML = `<p class="note bad">${esc(e.message)}</p>`; return; }
    }
    index(); render(); if (want && window.matchMedia('(hover:hover)').matches) app.querySelector('#hq').focus({ preventScroll: true }); JO.onLang(() => { render(); if (stack.length) paint(); });
    const up = document.createElement('button'); up.type = 'button'; up.className = 'totop'; up.setAttribute('aria-label', t('h_top')); up.innerHTML = ic.chev; document.body.appendChild(up);
    let y0 = window.scrollY; const st = () => { const y = window.scrollY, d = y - y0; if (Math.abs(d) < 6 && y > 900) return; y0 = y; up.classList.toggle('on', y > 900 && d < 0); }; window.addEventListener('scroll', st, { passive: true });
    const hh = () => { const bar0 = document.querySelector('header.nv, .topbar'); document.documentElement.style.setProperty('--tb', (bar0 ? bar0.offsetHeight : 66) + 'px'); }; hh(); window.addEventListener('resize', hh);
  }
  window.JO_HASIL = { tally: (k, o) => tally(k, o) };
  init();
})();
