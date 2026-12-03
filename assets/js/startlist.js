/* Jabar Open 2026 — start list publik */
(function () {
  'use strict';
  const { t, esc, rpc } = JO;
  JO.addDict({
    sl_title: ['Jadwal pertandingan', 'Competition schedule'],
    sl_lead: ['Sesi, grup, dan urutan tampil resmi. Tidak ada registrasi ulang: datang sesuai jadwal sesi Anda di Gymnasium Arcamanik, Bandung.', 'Official sessions, groups and start order. There is no on-site check-in: come for your session at Gymnasium Arcamanik, Bandung.'],
    sl_empty: ['Jadwal pertandingan disiplin ini belum diumumkan. Pantau Instagram @gimnastikjabar.', 'The competition schedule for this discipline has not been announced yet. Follow Instagram @gimnastikjabar.'],
    sl_search: ['Cari nama atlet atau klub', 'Search athlete or club'],
    sl_session: ['Sesi', 'Session'], sl_group: ['Grup', 'Group'], sl_order: ['Urutan', 'Order'], sl_name: ['Nama', 'Name'], sl_club: ['Klub', 'Club'],
    sl_noresult: ['Tidak ada yang cocok.', 'No matches.'],
    sl_team_only: ['beregu', 'team'], sl_team_only_t: ['Khusus beregu: dinilai untuk tim, tidak diperingkat perorangan', 'Team only: scored for the team, not ranked individually'],
  });
  JO.addDict({
    sc_h_mag: ['Jadwal sesi Artistik Putra', "Men's Artistic session schedule"], sc_mag_note: ['Nomor sesi dipakai bersama Artistik Putri; sesi yang tidak tampil di sini khusus Artistik Putri.', "Session numbers are shared with Women's Artistic; sessions not shown here are Women's Artistic only."], sc_h_wag: ['Jadwal sesi Artistik Putri', "Women's Artistic session schedule"],
    sc_l: ['Jadwal resmi Artistik Putra dan Artistik Putri, 12–15 Desember 2026, Gymnasium Arcamanik, Bandung.', "Official Men's and Women's Artistic schedule, 12–15 December 2026, Gymnasium Arcamanik, Bandung."],
    sc_day: ['Hari', 'Day'], sc_ses: ['Sesi', 'Session'], sc_time: ['Jam', 'Time'], sc_cat: ['Level & kategori', 'Level & category'],
    sc_pt: ['Podium Training', 'Podium Training'],
    sl_empty_art: ['Grup dan urutan tampil disiplin ini belum diumumkan.', 'Groups and start order for this discipline have not been announced yet.'],
  });
  JO.addDict({
    sc_ph: ['Warm up', 'Warm up'], sc_mi: ['March in', 'March in'], sc_comp: ['Kompetisi', 'Competition'], sc_aw: ['Penghargaan', 'Awards'],
    sc_clubs: ['Klub', 'Clubs'], sc_mag: ['Artistik Putra', "Men's Artistic"], sc_wag: ['Artistik Putri', "Women's Artistic"], sc_compday: ['Kompetisi', 'Competition'],
  });
  // Jadwal resmi Artistik: lembar "Jadwal" di JBO 2026 - ARTISTIK PER SESI 021226 R1 (dikirim PM 3 Des 2026).
  // [hari, sesi, jam, disiplin, teks]; sesi 'PT1'..'PT4' = podium training.
  const ART = [
    ['2026-12-12', 'PT1', '09.00 – 10.30', ['WAG'], 'WAG L4 – L5'],
    ['2026-12-12', 'PT2', '10.30 – 12.00', ['MAG'], 'MAG Junior'],
    ['2026-12-12', 'PT2', '10.30 – 12.00', ['WAG'], 'WAG L4'],
    ['2026-12-12', 'PT3', '12.30 – 14.00', ['MAG'], 'MAG L4'],
    ['2026-12-12', 'PT3', '12.30 – 14.00', ['WAG'], 'WAG L4 – L5'],
    ['2026-12-12', 'PT4', '14.00 – 15.30', ['WAG'], 'WAG L4 – L6 – Pre Junior – Junior'],
    ['2026-12-13', '1', '07.30 – 09.30', ['WAG'], 'WAG L2 · 9+ (1)'],
    ['2026-12-13', '2', '09.30 – 12.00', ['WAG'], 'WAG L4 · 12+'],
    ['2026-12-13', '2', '09.30 – 12.00', ['WAG'], 'WAG L4 · 11-'],
    ['2026-12-13', '2', '09.30 – 12.00', ['WAG'], 'WAG L6'],
    ['2026-12-13', '2', '09.30 – 12.00', ['WAG'], 'WAG Pre Junior'],
    ['2026-12-13', '2', '09.30 – 12.00', ['WAG'], 'WAG Junior'],
    ['2026-12-13', '3', '13.00 – 15.30', ['WAG'], 'WAG L2 · 9+ (2)'],
    ['2026-12-13', '3', '13.00 – 15.30', ['WAG'], 'WAG L5 · 12-'],
    ['2026-12-13', '3', '13.00 – 15.30', ['WAG'], 'WAG L5 · 13+'],
    ['2026-12-14', '4', '07.30 – 11.40', ['MAG'], 'MAG L3 – L4 – Junior'],
    ['2026-12-14', '4', '08.00 – 10.00', ['WAG'], 'WAG L3 · 9-'],
    ['2026-12-14', '5', '10.30 – 12.30', ['WAG'], 'WAG L3 · 10+'],
    ['2026-12-14', '6', '13.00 – 15.00', ['MAG'], 'MAG L2'],
    ['2026-12-14', '6', '13.00 – 15.00', ['WAG'], 'WAG L1 · 6-'],
    ['2026-12-15', '7', '08.00 – 10.00', ['WAG'], 'WAG L1 · 7–8'],
    ['2026-12-15', '7', '08.00 – 10.00', ['MAG'], 'MAG L1'],
    ['2026-12-15', '8', '10.30 – 12.00', ['WAG'], 'WAG L1 · 9+'],
    ['2026-12-15', '8', '10.30 – 12.00', ['WAG'], 'WAG L2 · 6-'],
    ['2026-12-15', '9', '12.00 – 14.00', ['WAG'], 'WAG L2 · 7–8'],
  ];
  // Rincian waktu per sesi (kunci: hari|sesi|jam): [warm up, march in, kompetisi, penghargaan]
  const ART_PH = {
    '2026-12-13|1|07.30 – 09.30': ['07.30 – 08.00', '08.00 – 08.10', '08.10 – 09.30', '09.30 – 10.10'],
    '2026-12-13|2|09.30 – 12.00': ['09.30 – 10.15', '10.15 – 10.25', '10.25 – 12.00', '12.30 – 13.30'],
    '2026-12-13|3|13.00 – 15.30': ['13.00 – 13.45', '13.45 – 13.55', '13.55 – 15.30', '15.45 – 16.30'],
    '2026-12-14|4|07.30 – 11.40': ['07.30 – 08.30', '08.30 – 08.40', '08.40 – 11.40', '11.45 – 12.25'],
    '2026-12-14|4|08.00 – 10.00': ['08.00 – 08.30', '08.30 – 08.40', '08.40 – 10.00', '10.00 – 10.30'],
    '2026-12-14|5|10.30 – 12.30': ['10.30 – 11.00', '11.00 – 11.10', '11.10 – 12.30', '12.30 – 13.10'],
    '2026-12-14|6|13.00 – 15.00': ['13.00 – 13.30', '13.30 – 13.40', '13.40 – 15.00', '15.00 – 15.45'],
    '2026-12-15|7|08.00 – 10.00': ['08.00 – 08.30', '08.30 – 08.40', '08.40 – 10.00', '10.00 – 10.45'],
    '2026-12-15|8|10.30 – 12.00': ['10.30 – 11.00', '11.00 – 11.10', '11.10 – 12.00', '12.00 – 12.30'],
    '2026-12-15|9|12.00 – 14.00': ['12.00 – 12.30', '12.30 – 12.40', '12.40 – 14.00', '14.00 – 14.40'],
  };
  // Klub per sesi podium training (sesuai lembar panitia)
  // Klub per sesi podium training, nama lengkap (lembar panitia 021226 R1)
  const ART_PT_CLUBS = {
    PT1: ["Arena Gymnastics Club", "Citra Indra", "Fahmi Gymnastics Kids", "Fast Gym Artistic Gymnastics Club", "Flexa Gym", "Gymnast Fight Academy", "I Can Gymnastics", "Kanika Gymnastics Club", "Playfield Kids Academy"],
    PT2: ["Cirebon Gymnastics Club", "Citra Indra", "Galuh Gymnastik Ciamis", "Malang Gymnastic Academy", "Neo Gymnastics", "Phoenix Gym Academy", "Purvatara Gymnastics", "Rockstar Academy (Gymnastics Div.)", "Urca Gymnastics"],
    PT3: ["Gymnast Fight Academy", "Nika Gymnastics Club Jabar", "Nika Gymnastics Club Jakarta", "Rockstar Academy (Gymnastics Div.)", "Sanger Club", "SK Gymnastics", "Solo Gymnastics", "Tcc Gymnastics Club"],
    PT4: ["Aryon Gymnastic", "Fast Gym Artistic Gymnastics Club", "Flexa Gym", "Kanika Gymnastics Club", "Nika Gymnastics Club Jakarta", "Rockstar Academy (Gymnastics Div.)", "Rozora", "Sanger Club", "Tangerang Gymnastics Club (TGC)", "Unstoppable Gymnastic Club", "Urca Gymnastics", "Venus Gymnastic Club", "Wild Mild Jakarta", "Win Art Gymnastics Club"],
  };
  const catTxt = (x) => {
    const en = JO.lang === 'en';
    return x.replace(/MAG/g, en ? "Men's Artistic" : 'Artistik Putra').replace(/WAG/g, en ? "Women's Artistic" : 'Artistik Putri')
      .replace(/(\d+)\+/, en ? '$1 yrs & over' : '$1 thn & keatas').replace(/(\d+)-(?=\s|$)/, en ? '$1 yrs & under' : '$1 thn & kebawah')
      .replace(/(\d+)–(\d+)$/, en ? '$1–$2 yrs' : '$1–$2 thn');
  };
  const sesLabel = (s) => (/^PT\d/.test(s) ? t('sc_ses') + ' ' + s.slice(2) : t('sc_ses') + ' ' + s);
  // kategori tanpa awalan disiplin (tab sudah memisahkan Putra/Putri): "L4 · 12 thn & keatas" -> level tebal + umur
  const catParts = (x) => {
    const txt = catTxt(x).replace(/^Artistik Putr[ai] |^(Men|Women)'s Artistic /, '');
    const m = txt.match(/^(.*?)\s·\s(.*)$/);
    return m ? [m[1], m[2]] : [txt, ''];
  };
  function artSched(d) {
    const rows = ART.filter((r) => r[3].includes(d));
    const days = [];
    rows.forEach((r) => {
      let day = days.find((x) => x.d === r[0]); if (!day) days.push(day = { d: r[0], ses: [] });
      let se = day.ses.find((x) => x.s === r[1] && x.t === r[2]); if (!se) day.ses.push(se = { s: r[1], t: r[2], c: [], ph: ART_PH[r[0] + '|' + r[1] + '|' + r[2]], cl: ART_PT_CLUBS[r[1]] });
      se.c.push(catParts(r[4]));
    });
    const PH = [['sc_ph', 'wu'], ['sc_mi', 'mi'], ['sc_comp', 'co'], ['sc_aw', 'aw']];
    const phases = (ph) => (ph ? `<ol class="scx-ph">${PH.map(([k, c], i) => `<li class="${c}"><span class="${c}">${esc(t(k))}</span><b class="num">${esc(ph[i])}</b></li>`).join('')}</ol>` : '');
    return `<section class="card scx" style="margin-bottom:20px"><h2>${esc(t(d === 'MAG' ? 'sc_h_mag' : 'sc_h_wag'))}</h2>${d === 'MAG' ? `<p class="small muted" style="margin:4px 0 0">${esc(t('sc_mag_note'))}</p>` : ''}
      ${days.map((day) => {
        const pt = day.ses.every((se) => /^PT/.test(se.s));
        return `<div class="scx-day"><span class="scx-dn">${esc(JO.fmtDate(day.d, { weekday: 'long' }))}</span><span class="scx-dd">${esc(JO.fmtDate(day.d, { day: 'numeric', month: 'long', year: 'numeric' }))}</span><span class="scx-dt">${esc(pt ? t('sc_pt') : t('sc_compday'))}</span></div>
        <div class="scx-grid">
        ${day.ses.map((se) => `<article class="scx-card ${/^PT/.test(se.s) ? 'pt' : ''}">
          <header><span class="scx-tag">${esc(sesLabel(se.s))}</span><strong class="num">${esc(se.t)}</strong></header>
          <div class="scx-body">
            <ul class="scx-cats">${se.c.map(([lv, age]) => `<li><b>${esc(lv)}</b>${age ? `<span>${esc(age)}</span>` : ''}</li>`).join('')}</ul>
            ${se.cl ? `<details class="scx-clubs"><summary>${esc(t('sc_clubs'))} (${se.cl.length})</summary><ul>${se.cl.map((c) => `<li>${esc(c)}</li>`).join('')}</ul></details>` : ''}
            ${phases(se.ph)}
          </div></article>`).join('')}
        </div>`;
      }).join('')}
      </section>`;
  }
  // ---------- lipatan: buka-tutup halus (sama seperti beranda) ----------
  const reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  function animateDetails(d) {
    if (d.dataset.anim) return; d.dataset.anim = '1';
    const sum = d.querySelector(':scope > summary');
    const body = d.querySelector(':scope > :not(summary)');
    if (!sum || !body || reduce || typeof d.animate !== 'function') return;
    let anim = null; let fade = null; let closing = false;
    const edge = () => d.offsetHeight - d.clientHeight; // garis tepi details
    function done(isOpen) {
      d.open = isOpen;
      d.classList.remove('closing');
      anim = null; closing = false;
      d.style.height = ''; d.style.overflow = '';
    }
    function run(from, to, isOpen) {
      if (anim) { anim.onfinish = null; anim.cancel(); }
      if (fade) fade.cancel();
      anim = d.animate({ height: [from + 'px', to + 'px'] }, { duration: isOpen ? 420 : 320, easing: isOpen ? 'cubic-bezier(.22,.8,.24,1)' : 'cubic-bezier(.4,0,.2,1)' });
      fade = body.animate(isOpen ? { opacity: [0, 1], transform: ['translateY(-6px)', 'none'] } : { opacity: [1, 0] },
        { duration: isOpen ? 360 : 220, delay: isOpen ? 60 : 0, easing: 'ease-out', fill: 'both' });
      anim.onfinish = () => { done(isOpen); if (fade) { fade.cancel(); fade = null; } };
    }
    sum.addEventListener('click', (e) => {
      e.preventDefault();
      d.style.overflow = 'hidden';
      if (closing || !d.open) {
        // buka: kunci tinggi sekarang, tampilkan isi, lalu tumbuh ke tinggi penuh
        const from = d.offsetHeight;
        d.style.height = from + 'px';
        d.open = true; d.classList.remove('closing');
        closing = false;
        requestAnimationFrame(() => run(from, sum.offsetHeight + body.offsetHeight + edge(), true));
      } else {
        closing = true;
        d.classList.add('closing');
        run(d.offsetHeight, sum.offsetHeight + edge(), false);
      }
    });
  }
  // kartu jadwal digambar ulang setelah data dimuat, jadi lipatan disiapkan saat pertama disentuh
  document.addEventListener('click', (e) => {
    const sum = e.target.closest && e.target.closest('details > summary');
    if (sum && !sum.parentElement.dataset.anim) animateDetails(sum.parentElement);
  }, true);
  JO.addDict({
    rg_h: ['Jadwal Ritmik', 'Rhythmic schedule'],
    rg_l: ['Jadwal resmi Ritmik, 16–18 Desember 2026, Gymnasium Sport Jabar Arcamanik, Bandung.', 'Official Rhythmic schedule, 16–18 December 2026, Gymnasium Sport Jabar Arcamanik, Bandung.'],
    rg_pt: ['Podium Training', 'Podium Training'], rg_jm: ['Judges Meeting', 'Judges Meeting'], rg_upp: ['UPP (upacara penyerahan penghargaan)', 'Award ceremony'],
    rg_home: ['Kepulangan peserta', 'Participants depart'],
    rg_note: ['Technical Meeting dilaksanakan secara Zoom (jadwal menyusul). Jadwal detail diinformasikan pada saat TM.', 'The Technical Meeting will be held on Zoom (schedule to follow). Detailed timings will be shared at the TM.'],
    rg_pth: ['Urutan podium training, Rabu 16 Desember 2026', 'Podium training order, Wednesday 16 December 2026'],
    rg_no: ['No', 'No'], rg_club: ['Klub', 'Club'], rg_wu: ['Warm up', 'Warm up'], rg_fop: ['FOP', 'FOP'], rg_gym: ['gymnast', 'gymnasts'], rg_gymh: ['Gymnast', 'Gymnasts'], rg_total: ['Jumlah', 'Total'],
  });
  const RG_DAYS = [
    ['2026-12-16', '08.00 – 18.00', [['rg_pt'], ['rg_jm']]],
    ['2026-12-17', '07.30 – 19.00', [['KU 9 – 10', 'Floor, Hoop, Ball'], ['KU 5 – 6', 'Floor, Ball'], ['KU 11 – 12', 'Floor, Ball, Club'], ['rg_upp']]],
    ['2026-12-18', '08.00 – 18.00', [['KU 7 – 8', 'Floor, Hoop'], ['Junior', 'Hoop, Ball, Club, Ribbon'], ['rg_upp']]],
    ['2026-12-19', '', [['rg_home']]],
  ];
  const RG_PT = [
    ['1', [['Flexa Gymnastic', 13], ['Sumedang Gymnastic', 4], ['Indramayu Gymnastic', 1]], '07.00 – 08.00', '08.00 – 09.00'],
    ['2', [['Idola', 17]], '08.00 – 09.00', '09.00 – 10.00'],
    ['3', [['Arena Gymnastic', 18], ['Sensa Gymnastic', 1]], '09.00 – 10.00', '10.00 – 11.00'],
    ['5', [['Solo RG', 12], ['Persani Surakarta', 4]], '10.00 – 11.00', '11.00 – 12.00'],
    ['4', [['Jakritmik', 41]], '11.00 – 13.00', '12.00 – 14.00'],
    ['6', [['Blitz RG', 11], ['RG Bali', 6]], '13.00 – 14.00', '14.00 – 15.00'],
    ['7', [['Citra Indra', 7], ['Cirebon Gymnastic', 4]], '14.00 – 15.00', '15.00 – 16.00'],
    ['8', [['Wimilia', 7], ['Bang Indra Gymnastic', 2], ['Puslatcab Gresik', 1]], '15.00 – 16.00', '16.00 – 17.00'],
    ['9', [['Elastic', 6], ['Galuh Gymnastic', 5], ['Regie Gymnastic', 2]], '16.00 – 17.00', '17.00 – 18.00'],
  ];
  function rgSched() {
    const item = (x) => x.length === 1 ? `<li class="${x[0] === 'rg_upp' ? 'aw' : ''}"><b>${esc(t(x[0]))}</b></li>` : `<li><b>${esc(x[0])}</b><span>${esc(x[1])}</span></li>`;
    const kind = (d) => (d[2].some((x) => x[0] === 'rg_pt') ? 'pt' : d[1] ? '' : 'off');
    return `<section class="card scx" style="margin-bottom:20px"><h2>${esc(t('rg_h'))}</h2>
      <div class="scx-grid" style="margin-top:12px">
      ${RG_DAYS.map((d) => `<article class="scx-card ${kind(d)}">
        <header><span class="scx-tag">${esc(JO.fmtDate(d[0], { weekday: 'long' }))}</span><strong class="num">${esc(d[1] ? d[1] : JO.fmtDate(d[0], { day: 'numeric', month: 'long' }))}</strong></header>
        <div class="scx-body">${d[1] ? `<p class="scx-date">${esc(JO.fmtDate(d[0], { day: 'numeric', month: 'long', year: 'numeric' }))}</p>` : ''}<ul class="scx-cats">${d[2].map(item).join('')}</ul></div></article>`).join('')}
      </div>
      <p class="note" style="margin-top:14px">${esc(t('rg_note'))}</p>
      <div class="scx-day"><span class="scx-dn">${esc(t('rg_pth'))}</span><span class="scx-dt">${esc(t('sc_pt'))}</span></div>
      <div class="tbl-wrap"><table class="tbl tbl-pt"><thead><tr><th class="c">${esc(t('rg_no'))}</th><th>${esc(t('rg_club'))}</th><th class="r">${esc(t('rg_gymh'))}</th><th>${esc(t('rg_wu'))}</th><th>${esc(t('rg_fop'))}</th></tr></thead>
      ${RG_PT.map((r) => { const n = r[1].length; const rs = n > 1 ? n + 1 : 1; const sum = r[1].reduce((a2, c) => a2 + c[1], 0);
        return `<tbody class="pt-g">${r[1].map((c, i) => `<tr>${i === 0 ? `<td class="c num pt-no" rowspan="${rs}"><strong>${esc(r[0])}</strong></td>` : ''}<td class="pt-club">${esc(c[0])}</td><td class="r num pt-n">${c[1]}</td>${i === 0 ? `<td class="num pt-t" rowspan="${rs}">${esc(r[2])}</td><td class="num pt-t" rowspan="${rs}"><strong>${esc(r[3])}</strong></td>` : ''}</tr>`).join('')}${n > 1 ? `<tr class="pt-sum"><td class="pt-club muted">${esc(t('rg_total'))}</td><td class="r num pt-n"><strong>${sum}</strong></td></tr>` : ''}</tbody>`; }).join('')}
      </table></div></section>`;
  }
  const app = document.getElementById('app');
  const discs = ['MAG', 'WAG', 'RG', 'AER'];
  let tab = /^#(MAG|WAG|RG|AER)$/.test(location.hash) ? location.hash.slice(1) : 'MAG';
  let data = {}, q = '';
  const sess = (e) => [e.session, e.day ? JO.fmtDate(e.day, { weekday: 'short', day: 'numeric', month: 'short' }) : '', e.start_time ? e.start_time.slice(0, 5) : ''].filter(Boolean).join(', ');

  function body() {
    const cats = data[tab] || [];
    const art = (tab === 'MAG' || tab === 'WAG') ? artSched(tab) : tab === 'RG' ? rgSched() : '';
    if (!cats.length) return art + `<p class="empty">${esc(t(art ? 'sl_empty_art' : 'sl_empty'))}</p>`;
    const s = q.toLowerCase();
    let shown = 0;
    const html = cats.map((c) => {
      const rows = c.entries.filter((e) => !s || (e.athletes.map((a) => a.name).join(' ') + ' ' + e.club).toLowerCase().includes(s));
      if (!rows.length) return '';
      shown += rows.length;
      return `<section class="card" style="margin-bottom:16px"><h2>${esc(JO.lang === 'en' ? c.name_en : c.name_id)}</h2>
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th>${esc(t('sl_session'))}</th><th class="c">${esc(t('sl_group'))}</th><th class="c">${esc(t('sl_order'))}</th><th>${esc(t('sl_name'))}</th><th>${esc(t('sl_club'))}</th></tr></thead><tbody>
        ${rows.map((e) => `<tr><td class="small">${esc(sess(e))}</td><td class="c num">${e.group_no || '–'}</td><td class="c num"><strong>${e.start_order || '–'}</strong></td>
          <td>${e.athletes.map((a) => `${esc(a.name)} <span class="tiny muted">${esc(a.athlete_no || '')}</span>`).join('<br>')}${e.team_only ? ` <span class="pill gold" title="${esc(t('sl_team_only_t'))}">${esc(t('sl_team_only'))}</span>` : ''}</td>
          <td>${esc(e.club)}<br><span class="tiny muted">${esc(e.region || '')}</span></td></tr>`).join('')}
        </tbody></table></div></section>`;
    }).join('');
    return art + (shown ? html : `<p class="empty">${esc(t('sl_noresult'))}</p>`);
  }
  function render() {
    app.innerHTML = `<div class="page-head"><h1>${esc(t('sl_title'))}</h1><p>${esc(t('sl_lead'))}</p></div>
      <div class="tabs" role="tablist">${discs.map((k) => `<button role="tab" aria-selected="${tab === k}" data-tab="${k}">${esc(JO.DISC_NAME[k])}</button>`).join('')}</div>
      <div class="field" style="max-width:420px"><label class="sr-only" for="q">${esc(t('sl_search'))}</label><input id="q" type="search" placeholder="${esc(t('sl_search'))}" value="${esc(q)}"></div>
      <div id="list">${body()}</div>`;
    app.querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => { tab = b.dataset.tab; history.replaceState(null, '', '#' + tab); render(); });
    app.querySelector('#q').oninput = (e) => { q = e.target.value; app.querySelector('#list').innerHTML = body(); };
  }
  async function init() {
    JO.header('startlist.html'); JO.footer(); JO.applyI18n();
    try {
      const all = await rpc('public_startlist', { p_discipline: null });
      for (const d of discs) data[d] = [];
      all.forEach((c) => (data[c.discipline] || (data[c.discipline] = [])).push(c));
    } catch (e) { app.innerHTML = `<p class="note bad">${esc(e.message)}</p>`; return; }
    render();
    JO.onLang(render);
  }
  init();
})();
