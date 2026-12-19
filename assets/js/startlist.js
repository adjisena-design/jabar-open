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
    sc_tm_art: ['Technical Meeting Artistik Putra & Putri: Jumat, 11 Desember 2026, pukul 16.00 WIB, via Zoom Meetings.', "Technical Meeting, Men's & Women's Artistic: Friday 11 December 2026, 16.00 WIB (UTC+7), via Zoom Meetings."],
    sc_zoom_join: ['Gabung Zoom', 'Join Zoom'],
    sc_h_mag: ['Jadwal sesi Artistik Putra', "Men's Artistic session schedule"], sc_mag_note: ['Nomor sesi dipakai bersama Artistik Putri; sesi yang tidak tampil di sini khusus Artistik Putri.', "Session numbers are shared with Women's Artistic; sessions not shown here are Women's Artistic only."], sc_h_wag: ['Jadwal sesi Artistik Putri', "Women's Artistic session schedule"],
    sc_l: ['Jadwal resmi Artistik Putra dan Artistik Putri, 12–15 Desember 2026, Gymnasium Arcamanik, Bandung.', "Official Men's and Women's Artistic schedule, 12–15 December 2026, Gymnasium Arcamanik, Bandung."],
    sc_day: ['Hari', 'Day'], sc_ses: ['Sesi', 'Session'], sc_time: ['Jam', 'Time'], sc_cat: ['Level & kategori', 'Level & category'],
    sc_pt: ['Podium Training', 'Podium Training'],
    sl_empty_art: ['Grup dan urutan tampil disiplin ini belum diumumkan.', 'Groups and start order for this discipline have not been announced yet.'],
  });
  JO.addDict({
    sl_empty_aer: ['Daftar urutan tampil per atlet Aerobik menyusul.', 'The Aerobic start order per athlete will follow.'],
    sl_pt_ath: ['Atlet', 'Athletes'], sl_seelist: ['Lihat start list sesi ini', 'See this session\'s start list'],
    sl_bysess: ['Start list per sesi', 'Start list by session'], sl_bysess_l: ['Urutan tampil resmi per sesi, alur, dan grup. Ketuk sesi untuk melihat daftarnya.', 'Official start order by session, rotation stream and group. Tap a session to see its list.'],
    sl_pdf: ['Unduh start list lengkap (PDF)', 'Download full start list (PDF)'], sl_pdf_pt: ['PDF podium training', 'Podium training PDF'], sl_pdf_c: ['versi panitia', 'committee version'], sl_pdf_ses: ['PDF sesi ini', 'This session (PDF)'],
    sl_pdf_n: ['PDF dibuat dari data halaman ini, jadi isinya selalu sama. Versi panitia disediakan sebagai arsip.', 'The PDF is built from this page\'s data, so they always match. The committee version is kept as an archive.'],
    sl_lane: ['Alur', 'Stream'], sl_grp: ['Grup', 'Group'], sl_athletes: ['atlet', 'athletes'], sl_cat: ['Kategori', 'Category'], sl_start: ['Mulai di', 'Starts on'],
    sl_rot: ['Rotasi alat', 'Apparatus rotation'], sl_rotn: ['Rotasi', 'Rotation'], sl_dns: ['DNS', 'DNS'], sl_allses: ['Semua sesi', 'All sessions'],
    sl_loading: ['Memuat start list...', 'Loading start list...'], sl_found: ['{n} hasil di semua sesi', '{n} results across all sessions'],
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
    ['2026-12-14', '4', '08.00 – 11.00', ['WAG'], 'WAG L3 · 9-'],
    ['2026-12-14', '5', '11.00 – 13.30', ['WAG'], 'WAG L3 · 10+'],
    ['2026-12-14', '6', '14.00 – 16.15', ['MAG'], 'MAG L2'],
    ['2026-12-14', '6', '14.00 – 16.15', ['WAG'], 'WAG L1 · 6-'],
    ['2026-12-15', '7', '08.00 – 10.00', ['WAG'], 'WAG L1 · 7–8'],
    ['2026-12-15', '7', '08.00 – 10.00', ['MAG'], 'MAG L1'],
    ['2026-12-15', '8', '10.30 – 12.00', ['WAG'], 'WAG L1 · 9+'],
    ['2026-12-15', '8', '10.30 – 12.00', ['WAG'], 'WAG L2 · 6-'],
    ['2026-12-15', '9', '12.30 – 15.00', ['WAG'], 'WAG L2 · 7–8'],
  ];
  // Rincian waktu per sesi (kunci: hari|sesi|jam): [warm up, march in, kompetisi, penghargaan]
  const ART_PH = {
    '2026-12-13|1|07.30 – 09.30': ['07.30 – 08.00', '08.00 – 08.10', '08.10 – 09.30', '09.30 – 10.10'],
    '2026-12-13|2|09.30 – 12.00': ['09.30 – 10.15', '10.15 – 10.25', '10.25 – 12.00', '12.30 – 13.30'],
    '2026-12-13|3|13.00 – 15.30': ['13.00 – 13.45', '13.45 – 13.55', '13.55 – 15.30', '15.45 – 16.30'],
    '2026-12-14|4|07.30 – 11.40': ['07.30 – 08.30', '08.30 – 08.40', '08.40 – 11.40', '11.45 – 12.25'],
    '2026-12-14|4|08.00 – 11.00': ['08.00 – 08.30', '08.30 – 08.40', '08.40 – 11.00', '11.00 – 11.30'],
    '2026-12-14|5|11.00 – 13.30': ['11.00 – 11.30', '11.30 – 11.40', '11.40 – 13.30', '13.30 – 14.10'],
    '2026-12-14|6|14.00 – 16.15': ['14.00 – 14.30', '14.30 – 14.40', '14.40 – 16.15', '16.15 – 17.00'],
    '2026-12-15|7|08.00 – 10.00': ['08.00 – 08.30', '08.30 – 08.40', '08.40 – 10.00', '10.00 – 10.45'],
    '2026-12-15|8|10.30 – 12.00': ['10.30 – 11.00', '11.00 – 11.10', '11.10 – 12.00', '12.00 – 12.30'],
    '2026-12-15|9|12.30 – 15.00': ['12.30 – 13.00', '13.00 – 13.10', '13.10 – 15.00', '15.00 – 15.40'],
  };
  // Klub per sesi podium training (sesuai lembar panitia)
  // Klub per sesi podium training, nama lengkap (lembar panitia 041226 R2_1 + Devihana ke PT3, disetujui Bu Woro & Kang Fegie 5 Des; Malang Gymnastic Academy PT2 -> PT4, 12 Des)
  const ART_PT_CLUBS = {
    PT1: ["Arena Gymnastics Club", "Citra Indra", "Fahmi Gymnastics Kids", "Flexa Gym", "Gymnast Fight Academy", "I Can Gymnastics", "Kanika Gymnastics Club", "Playfield Kids Academy"],
    PT2: ["Cirebon Gymnastics Club", "Citra Indra", "Galuh Gymnastik Ciamis", "Neo Gymnastics", "Phoenix Gym Academy", "Purvatara Gymnastics", "Rockstar Academy (Gymnastics Div.)", "Urca Gymnastics"],
    PT3: ["Fast Gym Artistic Gymnastics Club", "Gymnast Fight Academy", "Nika Gymnastics Club Jabar", "Nika Gymnastics Club Jakarta", "Rockstar Academy (Gymnastics Div.)", "Sanger Club", "SK Gymnastics", "Solo Gymnastics", "Tcc Gymnastics Club"],
    PT4: ["Aryon Gymnastic", "Fast Gym Artistic Gymnastics Club", "Flexa Gym", "Kanika Gymnastics Club", "Malang Gymnastic Academy", "Nika Gymnastics Club Jakarta", "Rockstar Academy (Gymnastics Div.)", "Rozora", "Sanger Club", "Tangerang Gymnastics Club (TGC)", "Unstoppable Gymnastic Club", "Urca Gymnastics", "Venus Gymnastic Club", "Wild Mild Jakarta", "Win Art Gymnastics Club"],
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
  const ZOOM_URL = 'https://zoom.us/j/97264852492?pwd=aLwgqZ2Z09DZoQXOuy0cPw0l9aWEAD.1';
  const ZOOM = `<span class="sc-zoom"><a href="${ZOOM_URL}" target="_blank" rel="noopener">${esc(t('sc_zoom_join'))}</a> · Meeting ID <b class="num">972 6485 2492</b> · Passcode <b class="num">496490</b></span>`;
  let PT_ATH = null;   // daftar atlet podium training (dari start list panitia), dimuat sekali
  const catShort = (name) => name.replace(/^Artistik Putr[ai] /, '').replace(/^Level (\d)/, 'L$1').replace(/ \(([^)]*)\)$/, ' · $1');
  function ptList(rows, d) {
    const mine = rows.filter((r) => (d === 'MAG' ? /Putra/ : /Putri/).test(r[3]));
    if (!mine.length) return '';
    return `<details class="scx-clubs scx-ath"><summary>${esc(t('sl_pt_ath'))} (${mine.length})</summary><ol>${mine.map((r) => `<li><span class="num">${r[0]}</span><b>${esc(r[1])}</b><small>${esc(r[2])} · ${esc(catShort(r[3]))}</small></li>`).join('')}</ol></details>`;
  }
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
      <p class="sc-tm">${esc(t('sc_tm_art'))} ${ZOOM}</p>
      ${days.map((day) => {
        const pt = day.ses.every((se) => /^PT/.test(se.s));
        return `<div class="scx-day"><span class="scx-dn">${esc(JO.fmtDate(day.d, { weekday: 'long' }))}</span><span class="scx-dd">${esc(JO.fmtDate(day.d, { day: 'numeric', month: 'long', year: 'numeric' }))}</span><span class="scx-dt">${esc(pt ? t('sc_pt') : t('sc_compday'))}</span></div>
        <div class="scx-grid">
        ${day.ses.map((se) => `<article class="scx-card ${/^PT/.test(se.s) ? 'pt' : ''}">
          <header><span class="scx-tag">${esc(sesLabel(se.s))}</span><strong class="num">${esc(se.t)}</strong></header>
          <div class="scx-body">
            <ul class="scx-cats">${se.c.map(([lv, age]) => `<li><b>${esc(lv)}</b>${age ? `<span>${esc(age)}</span>` : ''}</li>`).join('')}</ul>
            ${se.cl ? `<details class="scx-clubs"><summary>${esc(t('sc_clubs'))} (${se.cl.length})</summary><ul>${se.cl.map((c) => `<li>${esc(c)}</li>`).join('')}</ul></details>` : ''}
            ${PT_ATH && PT_ATH[se.s] ? ptList(PT_ATH[se.s], d) : ''}
            ${/^PT/.test(se.s) ? '' : `<a class="scx-jump" href="#sl-${d}-${esc(se.s)}" data-jump="${esc(se.s)}">${esc(t('sl_seelist'))} &rarr;</a>`}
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
    rg_note: ['Technical Meeting Ritmik: Jumat, 11 Desember 2026, pukul 16.00 WIB, via Zoom Meetings. Jadwal detail diinformasikan pada saat TM.', 'Rhythmic Technical Meeting: Friday 11 December 2026, 16.00 WIB (UTC+7), via Zoom Meetings. Detailed schedule will be shared at the TM.'],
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
      <p class="note sc-tm" style="margin-top:14px">${esc(t('rg_note'))} ${ZOOM}</p>
      <div class="scx-day"><span class="scx-dn">${esc(t('rg_pth'))}</span><span class="scx-dt">${esc(t('sc_pt'))}</span></div>
      <div class="tbl-wrap"><table class="tbl tbl-pt"><thead><tr><th class="c">${esc(t('rg_no'))}</th><th>${esc(t('rg_club'))}</th><th class="r">${esc(t('rg_gymh'))}</th><th>${esc(t('rg_wu'))}</th><th>${esc(t('rg_fop'))}</th></tr></thead>
      ${RG_PT.map((r) => { const n = r[1].length; const rs = n > 1 ? n + 1 : 1; const sum = r[1].reduce((a2, c) => a2 + c[1], 0);
        return `<tbody class="pt-g">${r[1].map((c, i) => `<tr>${i === 0 ? `<td class="c num pt-no" rowspan="${rs}"><strong>${esc(r[0])}</strong></td>` : ''}<td class="pt-club">${esc(c[0])}</td><td class="r num pt-n">${c[1]}</td>${i === 0 ? `<td class="num pt-t" rowspan="${rs}">${esc(r[2])}</td><td class="num pt-t" rowspan="${rs}"><strong>${esc(r[3])}</strong></td>` : ''}</tr>`).join('')}${n > 1 ? `<tr class="pt-sum"><td class="pt-club muted">${esc(t('rg_total'))}</td><td class="r num pt-n"><strong>${sum}</strong></td></tr>` : ''}</tbody>`; }).join('')}
      </table></div></section>`;
  }
  // ---------- start list per sesi (artistik) ----------
  const PDF_V = '1214f';
  const APPS = { WAG: ['VT', 'UB', 'BB', 'FX'], MAG: ['FX', 'PH', 'SR', 'VT', 'PB', 'HB'] };
  const APPN = { VT: ['Meja Lompat', 'Vault'], UB: ['Palang Bertingkat', 'Uneven Bars'], BB: ['Balok Keseimbangan', 'Beam'], FX: ['Lantai', 'Floor'],
    PH: ['Kuda Pelana', 'Pommel Horse'], SR: ['Gelang-gelang', 'Rings'], PB: ['Palang Sejajar', 'Parallel Bars'], HB: ['Palang Tunggal', 'High Bar'] };
  const appName = (k) => (APPN[k] ? APPN[k][JO.lang === 'en' ? 1 : 0] : k);
  // rotasi resmi (halaman terakhir start list panitia): rotasi -> grup per alat
  function rotation(d, groups) {
    if (d === 'WAG') {
      const mk = (g) => [[g[0], g[1], g[2], g[3]], [g[3], g[0], g[1], g[2]], [g[2], g[3], g[0], g[1]], [g[1], g[2], g[3], g[0]]];
      const out = []; if (groups.some((g) => 'ABCD'.includes(g))) out.push([1, mk('ABCD')]); if (groups.some((g) => 'EFGH'.includes(g))) out.push([2, mk('EFGH')]);
      return out;
    }
    if (groups.includes('K')) return [[0, [['I', 'J', 'K', '', '', ''], ['K', 'I', 'J', '', '', ''], ['J', 'K', 'I', '', '', ''], ['', '', '', 'I', 'J', 'K'], ['', '', '', 'K', 'I', 'J'], ['', '', '', 'J', 'K', 'I']]]];
    return [[0, [['I', 'J', '', '', '', ''], ['J', 'I', '', '', '', ''], ['', '', 'I', 'J', '', ''], ['', '', 'J', 'I', '', ''], ['', '', '', '', 'I', 'J'], ['', '', '', '', 'J', 'I']]]];
  }
  const startApp = (rot, d, g) => { for (const [, rows] of rot) { const i = rows[0].indexOf(g); if (i >= 0) return APPS[d][i]; } return ''; };
  const hm = (x) => (x ? x.slice(0, 5).replace(':', '.') : '');
  const sesWhen = (x) => [JO.fmtDate(x.day, { weekday: 'long', day: 'numeric', month: 'long' }), [hm(x.start_time), hm(x.end_time)].filter(Boolean).join(' – ')].join(' · ');
  let SES = {}; let curSes = {};
  function rowHtml(e, showSes) {
    const a = e.athletes || [];
    return `<tr class="${e.status === 'dns' ? 'off' : ''}"><td class="c num sl-no"><strong>${e.start_order || '–'}</strong></td>
      <td><div class="stk"><span class="stk-t">${a.map((x) => esc(x.name)).join(' / ')}${e.status === 'dns' ? ` <span class="pill bad">${esc(t('sl_dns'))}</span>` : ''}</span><span class="stk-s">${esc(e.club || '')}${e.region ? ` · ${esc(e.region)}` : ''}</span></div></td>
      <td class="small">${esc(catShort(JO.lang === 'en' ? e.category_en || e.category_id_name : e.category_id_name))}</td>
      ${showSes ? `<td class="small nowrap">${esc(showSes)}</td>` : ''}</tr>`;
  }
  const thead = (showSes) => `<thead><tr><th class="c">${esc(t('sl_order'))}</th><th>${esc(t('sl_name'))} / ${esc(t('sl_club'))}</th><th>${esc(t('sl_cat'))}</th>${showSes ? `<th>${esc(t('sl_session'))}</th>` : ''}</tr></thead>`;
  function sesBlock(d, x) {
    const groups = [...new Set(x.entries.map((e) => e.group).filter(Boolean))].sort();
    const rot = rotation(d, groups);
    const lanes = [...new Set(x.entries.map((e) => e.lane || 0))].sort();
    const rotTbl = rot.map(([lane, rows]) => `<div class="sl-rot"><table class="tbl"><thead><tr><th class="c">${esc(t('sl_rotn'))}</th>${APPS[d].map((k) => `<th class="c" title="${esc(appName(k))}">${k}</th>`).join('')}</tr></thead><tbody>
        ${rows.map((r, i) => `<tr><td class="c num">${i + 1}</td>${r.map((g) => `<td class="c"><b>${g ? esc(g) : ''}</b></td>`).join('')}</tr>`).join('')}</tbody></table>${lane ? `<small>${esc(t('sl_lane'))} ${lane}</small>` : ''}</div>`).join('');
    return `<section class="card sl-ses" id="sl-${d}-${esc(x.name.replace(/\D/g, ''))}">
      <header class="sl-sh"><span class="scx-tag">${esc(x.name)}</span><div><h3>${esc(x.title || '')}</h3><p>${esc(sesWhen(x))} · ${x.entries.length} ${esc(t('sl_athletes'))}</p></div>
        <a class="btn btn-ghost sl-sespdf" href="assets/files/startlist/Start-List-${d === 'WAG' ? 'Putri' : 'Putra'}-Sesi-${x.name.replace(/\D/g, '')}.pdf?v=${PDF_V}" download>${esc(t('sl_pdf_ses'))}</a></header>
      <details class="scx-clubs sl-rotd"><summary>${esc(t('sl_rot'))}</summary><div class="sl-rots">${rotTbl}</div></details>
      ${lanes.map((ln) => `${ln ? `<h4 class="sl-lane">${esc(t('sl_lane'))} ${ln}</h4>` : ''}
        ${groups.filter((g) => x.entries.some((e) => e.group === g && (e.lane || 0) === ln)).map((g) => {
          const rows = x.entries.filter((e) => e.group === g && (e.lane || 0) === ln);
          const sa = startApp(rot, d, g);
          return `<div class="sl-grp"><div class="sl-gh"><b>${esc(t('sl_grp'))} ${esc(g)}</b><span>${rows.length} ${esc(t('sl_athletes'))}</span>${sa ? `<span class="sl-sa">${esc(t('sl_start'))} ${esc(appName(sa))}</span>` : ''}</div>
            <div class="tbl-wrap"><table class="tbl sl-tbl">${thead(false)}<tbody>${rows.map((e) => rowHtml(e, '')).join('')}</tbody></table></div></div>`;
        }).join('')}`).join('')}
    </section>`;
  }
  function sesView(d) {
    const list = SES[d];
    if (list === undefined) { loadSes(d); return `<section class="card"><p class="muted">${esc(t('sl_loading'))}</p></section>`; }
    if (!list.length) return `<p class="empty">${esc(t('sl_empty_art'))}</p>`;
    const head = `<section class="sl-head"><div><h2>${esc(t('sl_bysess'))}</h2><p class="muted">${esc(t('sl_bysess_l'))}</p></div>
      <div class="sl-dl"><a class="btn btn-primary sl-pdf" href="assets/files/startlist/Start-List-Artistik-Jabar-Open-2026.pdf?v=${PDF_V}" download>${esc(t('sl_pdf'))}</a>
      <a class="small sl-pdf2" href="assets/files/startlist/Podium-Training-Artistik.pdf?v=${PDF_V}" download>${esc(t('sl_pdf_pt'))}</a> · <a class="small sl-pdf2" href="assets/files/Start-List-Artistik-Jabar-Open-2026.pdf" download>${esc(t('sl_pdf_c'))}</a></div></section><p class="small muted sl-pdfn">${esc(t('sl_pdf_n'))}</p>`;
    const s = q.toLowerCase().trim();
    if (s) {
      const hits = [];
      list.forEach((x) => x.entries.forEach((e) => { if (((e.athletes || []).map((a) => a.name + ' ' + (a.athlete_no || '')).join(' ') + ' ' + e.club).toLowerCase().includes(s)) hits.push([x, e]); }));
      return head + `<section class="card"><p class="small muted">${esc(t('sl_found', { n: hits.length }))}</p>${hits.length ? `<div class="tbl-wrap"><table class="tbl sl-tbl">${thead(true)}<tbody>${hits.map(([x, e]) => rowHtml(e, `${x.name} · ${t('sl_grp')} ${e.group || '–'} · ${JO.fmtDate(x.day, { weekday: 'short', day: 'numeric', month: 'short' })} ${hm(x.start_time)}`)).join('')}</tbody></table></div>` : ''}</section>`;
    }
    const cur = curSes[d] && list.find((x) => x.name === curSes[d]) ? curSes[d] : list[0].name;
    curSes[d] = cur;
    return head + `<div class="sl-chips" role="tablist">${list.map((x) => `<button type="button" role="tab" data-ses="${esc(x.name)}" aria-selected="${x.name === cur}"><b>${esc(x.name)}</b><small>${esc(JO.fmtDate(x.day, { weekday: 'short', day: 'numeric', month: 'short' }))} · ${esc(hm(x.start_time))}</small></button>`).join('')}</div>
      ${sesBlock(d, list.find((x) => x.name === cur))}`;
  }
  async function loadSes(d) {
    if (loadSes[d]) return; loadSes[d] = 1;
    try { SES[d] = await rpc('public_startlist_sessions', { p_discipline: d }); } catch (e) { SES[d] = []; }
    if (tab === d) { const l = document.getElementById('list'); if (l) l.innerHTML = body(); }
  }
  async function loadPT() {
    try { const r = await fetch('assets/files/podium-training-artistik.json?v=1212a', { cache: 'no-cache' }); PT_ATH = await r.json(); } catch (e) { PT_ATH = {}; }
    if (tab === 'MAG' || tab === 'WAG') { const l = document.getElementById('list'); if (l) l.innerHTML = body(); }
  }
  // ---------- jadwal aerobik (lembar "Jadwal kegiatan" panitia, 4 Des 2026) ----------
  JO.addDict({
    ae_h: ['Jadwal Aerobik', 'Aerobic schedule'], ae_l: ['Jadwal resmi Gimnastik Aerobik, 18–21 Desember 2026, Gimnasium Arcamanik Sports Center, Bandung. Bila ada perubahan akan diinformasikan kemudian.', 'Official Aerobic Gymnastics schedule, 18–21 December 2026, Arcamanik Sports Center, Bandung. Changes will be announced.'],
    ae_allday: ['Sepanjang hari', 'All day'], ae_comp: ['Urutan pertandingan, Minggu 20 Desember 2026', 'Competition order, Sunday 20 December 2026'],
    ae_tr: ['Jadwal latihan resmi, Sabtu 19 Desember 2026', 'Official training slots, Saturday 19 December 2026'],
    ae_tr_l: ['Setiap kelompok bergeser tiap 30 menit: Pemanasan 1, lalu Pemanasan 2, lalu lantai pertandingan. Angka = jumlah atlet.', 'Each group moves every 30 minutes: Warm-up 1, then Warm-up 2, then the competition floor. Numbers = athletes.'],
    ae_grp: ['Kelompok', 'Group'], ae_p1: ['Pemanasan 1', 'Warm-up 1'], ae_p2: ['Pemanasan 2', 'Warm-up 2'], ae_fl: ['Lantai pertandingan', 'Competition floor'],
    ae_pdf: ['Unduh jadwal Aerobik (PDF panitia, revisi 19 Des)', 'Download Aerobic schedule (committee PDF, revised 19 Dec)'], ae_who: ['Peserta', 'For'],
  });
  const AER_DAYS = [
    ['2026-12-18', [['ae_allday', 'Kedatangan', 'Arrival'], ['ae_allday', 'Persiapan dan set up area pertandingan', 'Competition area set-up'], ['ae_allday', 'Latihan mandiri', 'Free practice']]],
    ['2026-12-19', [['08.00 – 11.30', 'Latihan resmi sesuai jadwal', 'Official training (see slots below)'], ['10.00 – 12.00', 'Penyegaran juri', 'Judges refresher'],
      ['13.00 – 14.00', 'Technical meeting / rapat orientasi di lokasi (official delegasi, 1 orang)', 'Technical meeting / orientation, on site (1 delegation official)'], ['13.00 – 14.00', 'Latihan pembukaan disiplin gimnastik aerobik (atlet)', 'Opening ceremony rehearsal (athletes)'], ['13.00 – 14.00', 'Latihan mass dance (atlet)', 'Mass dance rehearsal (athletes)']]],
    ['2026-12-20', [['09.00 – 19.45', 'Pembukaan, pertandingan, upacara penghormatan pemenang, penutupan', 'Opening, competition, award ceremony, closing']]],
    ['2026-12-21', [['ae_allday', 'Kepulangan', 'Departure']]],
  ];
  // revisi panitia 19 Des 2026 (R1912)
  const AER_COMP = [
    ['09.00 – 09.40', 'cer', 'Pembukaan Gimnastik, disiplin Gimnastik Aerobik', 'Opening, Aerobic Gymnastics'], ['09.42 – 09.47', 'cer', 'Mass Dance', 'Mass Dance'],
    ['09.47 – 09.55', 'prep', 'Persiapan pertandingan', 'Competition preparation'],
    ['10.00 – 10.14', 'comp', 'Pre National Development Individual Men', ''], ['10.14 – 11.03', 'comp', 'Pre National Development Individual Women', ''],
    ['11.03 – 11.17', 'comp', 'National Development Individual Men', ''], ['11.17 – 12.06', 'comp', 'National Development Individual Women', ''],
    ['12.06 – 13.30', 'brk', 'ISHOMA (istirahat, salat, makan)', 'Lunch and prayer break'],
    ['13.30 – 14.05', 'comp', 'Youth Individual Men', ''], ['14.05 – 15.08', 'comp', 'Youth Individual Women', ''],
    ['15.08 – 15.35', 'brk', 'Rehat', 'Break'],
    ['15.35 – 15.56', 'comp', 'Youth Mix Pair', ''], ['15.56 – 16.24', 'comp', 'Junior Individual Men', ''], ['16.24 – 17.48', 'comp', 'Junior Individual Women', ''], ['17.48 – 17.55', 'comp', 'Junior Mix Pair', ''],
    ['17.55 – 18.20', 'prep', 'Persiapan upacara penghormatan pemenang', 'Award ceremony preparation'], ['18.20 – 19.20', 'aw', 'Upacara penghormatan pemenang', 'Award ceremony'],
    ['19.25 – 19.35', 'cer', 'Foto bersama', 'Group photo'], ['19.35 – 19.45', 'cer', 'Penutupan disiplin Gimnastik Aerobik', 'Closing, Aerobic Gymnastics'],
  ];
  const AER_TR = [
    [[['Al Bahri Gym Club', 1], ['MAN 2 Brebes', 1], ['SAGC Jakarta', 3], ['SAGC Kota Bogor', 1]], '08.00 – 08.30', '08.30 – 09.00', '09.00 – 09.30'],
    [[['POPB DKI Jakarta', 7], ['PPOP DKI Jakarta', 2], ['Gymnastics Q', 4]], '08.30 – 09.00', '09.00 – 09.30', '09.30 – 10.00'],
    [[['Marshall Gym Club', 3], ['Arena Gym Club Bdg', 1], ['Sportifit Aer Gym Club Bdg', 1]], '09.00 – 09.30', '09.30 – 10.00', '10.00 – 10.30'],
    [[['FGI Sumedang', 1], ['Aer Gym Yogyakarta', 1], ['Wimilia Semarang', 3], ['Spobda Jambi', 3]], '09.30 – 10.00', '10.00 – 10.30', '10.30 – 11.00'],
    [[['Aer Gym Way Kanan', 3], ['Aer Gym Pesawaran', 3], ['Aer Gym LPG Timur', 2], ['Aer Gym LPG Utara', 3], ['Aer Gym BDR LPG', 3]], '10.00 – 10.30', '10.30 – 11.00', '11.00 – 11.30'],
  ];
  function aerSched() {
    const en = JO.lang === 'en';
    return `<section class="card scx" style="margin-bottom:20px"><h2>${esc(t('ae_h'))}</h2><p class="small muted" style="margin:4px 0 0">${esc(t('ae_l'))}</p>
      <div class="scx-grid" style="margin-top:12px">${AER_DAYS.map(([d, items]) => `<article class="scx-card ${d === '2026-12-20' ? '' : d === '2026-12-19' ? 'pt' : 'off'}">
        <header><span class="scx-tag">${esc(JO.fmtDate(d, { weekday: 'long' }))}</span><strong class="num">${esc(JO.fmtDate(d, { day: 'numeric', month: 'long' }))}</strong></header>
        <div class="scx-body"><ul class="scx-cats ae-items">${items.map((x) => `<li><span class="num">${esc(x[0] === 'ae_allday' ? t('ae_allday') : x[0])}</span><b>${esc(en ? x[2] : x[1])}</b></li>`).join('')}</ul></div></article>`).join('')}</div>
      <a class="btn btn-ghost sl-pdf" style="margin-top:14px" href="assets/files/Jadwal-Aerobik-Jabar-Open-2026.pdf?v=1912" download>${esc(t('ae_pdf'))}</a></section>
      <section class="card" style="margin-bottom:20px"><h2>${esc(t('ae_comp'))}</h2>
        <ol class="ae-run">${AER_COMP.map((r) => `<li class="${r[1]}"><span class="num">${esc(r[0])}</span><b>${esc(en && r[3] ? r[3] : r[2])}</b></li>`).join('')}</ol></section>
      <section class="card" style="margin-bottom:20px"><h2>${esc(t('ae_tr'))}</h2><p class="small muted" style="margin:4px 0 12px">${esc(t('ae_tr_l'))}</p>
        <div class="tbl-wrap"><table class="tbl ae-tr"><thead><tr><th class="c">${esc(t('ae_grp'))}</th><th>${esc(t('sl_club'))}</th><th class="c">${esc(t('ae_p1'))}</th><th class="c">${esc(t('ae_p2'))}</th><th class="c">${esc(t('ae_fl'))}</th></tr></thead>
        <tbody>${AER_TR.map((g, i) => `<tr><td class="c num"><strong>${i + 1}</strong></td><td><ul class="ae-clubs">${g[0].map(([c, n]) => `<li>${esc(c)} <span class="num muted">${n}</span></li>`).join('')}</ul></td><td class="c num nowrap">${g[1]}</td><td class="c num nowrap">${g[2]}</td><td class="c num nowrap"><strong>${g[3]}</strong></td></tr>`).join('')}</tbody></table></div></section>`;
  }
  const app = document.getElementById('app');
  const discs = ['MAG', 'WAG', 'RG', 'AER'];
  let tab = /^#(MAG|WAG|RG|AER)$/.test(location.hash) ? location.hash.slice(1) : 'MAG';
  let data = {}, q = '';
  const sess = (e) => [e.session, e.day ? JO.fmtDate(e.day, { weekday: 'short', day: 'numeric', month: 'short' }) : '', e.start_time ? e.start_time.slice(0, 5) : ''].filter(Boolean).join(', ');

  function body() {
    const cats = data[tab] || [];
    if (tab === 'MAG' || tab === 'WAG') return artSched(tab) + sesView(tab);
    const art = tab === 'RG' ? rgSched() : tab === 'AER' ? aerSched() : '';
    if (!cats.length) return art + `<p class="empty">${esc(t(tab === 'AER' ? 'sl_empty_aer' : art ? 'sl_empty_art' : 'sl_empty'))}</p>`;
    const s = q.toLowerCase();
    let shown = 0;
    const html = cats.map((c) => {
      const rows = c.entries.filter((e) => !s || (e.athletes.map((a) => a.name).join(' ') + ' ' + e.club).toLowerCase().includes(s));
      if (!rows.length) return '';
      shown += rows.length;
      const sg = rows.some((e) => sess(e) || e.group_no);
      return `<section class="card" style="margin-bottom:16px"><h2>${esc(JO.lang === 'en' ? c.name_en : c.name_id)}</h2>
        <div class="tbl-wrap"><table class="tbl"><thead><tr>${sg ? `<th>${esc(t('sl_session'))}</th>${tab === 'AER' ? '' : `<th class="c">${esc(t('sl_group'))}</th>`}` : ''}<th class="c">${esc(t('sl_order'))}</th><th>${esc(t('sl_name'))}</th><th>${esc(t('sl_club'))}</th></tr></thead><tbody>
        ${rows.map((e) => `<tr>${sg ? `<td class="small">${esc(sess(e))}</td>${tab === 'AER' ? '' : `<td class="c num">${e.group_no || '–'}</td>`}` : ''}<td class="c num"><strong>${e.start_order || '–'}</strong></td>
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
    app.querySelector('#list').addEventListener('click', (e) => {
      const c = e.target.closest('[data-ses]');
      if (c) { curSes[tab] = c.dataset.ses; app.querySelector('#list').innerHTML = body(); const el = app.querySelector('.sl-ses'); if (el) el.scrollIntoView({ behavior: 'smooth', block: 'start' }); return; }
      const j = e.target.closest('[data-jump]');
      if (j) { e.preventDefault(); curSes[tab] = 'Sesi ' + j.dataset.jump; q = ''; app.querySelector('#q').value = ''; app.querySelector('#list').innerHTML = body(); const el = app.querySelector('.sl-chips'); if (el) el.scrollIntoView({ behavior: 'smooth', block: 'start' }); }
    });
  }
  async function init() {
    JO.header('startlist.html'); JO.footer(); JO.applyI18n();
    try {
      const all = await rpc('public_startlist', { p_discipline: null });
      for (const d of discs) data[d] = [];
      all.forEach((c) => (data[c.discipline] || (data[c.discipline] = [])).push(c));
      // Aerobik: hanya yang ada di jadwal panitia, kategori menurut urutan tampil
      const AER_ORD = [44, 45, 42, 43, 39, 40, 41, 36, 37, 38];
      data.AER = data.AER.map((c) => ({ ...c, entries: c.entries.filter((e) => e.start_order) })).sort((p, q) => AER_ORD.indexOf(p.category_id) - AER_ORD.indexOf(q.category_id));
    } catch (e) { app.innerHTML = `<p class="note bad">${esc(e.message)}</p>`; return; }
    render();
    loadPT();
    JO.onLang(render);
  }
  init();
})();
