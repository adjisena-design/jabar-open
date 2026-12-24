/* Jabar Open 2026 — beranda: bahasa, navigasi, animasi muncul, hitung mundur, angka langsung, galeri */
(function () {
  'use strict';
  const EN = {
    n_sched: 'Agenda', n_fee: 'Fees', n_startlist: 'Schedule', n_athletes: 'Athletes', n_results: 'Results', n_live: 'Live score', n_merch: 'Merch', n_venue: 'Venue', n_venue_ft: '3D venue model',
    n_contact: 'Contact', n_faq: 'FAQ', n_partner: 'Partners',
    fq_eyebrow: 'Frequently asked', fq_title: 'Common questions, <em>answered here.</em>', fq_lead: 'Search by keyword or pick a category.', fq_all: 'Open the FAQ page', n_status: 'Check status', n_register: 'Register', n_verify: 'Verify a certificate', n_jury: 'Judge application',
    cl_eyebrow: 'Official notice · registration full',
    cl_title: 'Artistic &amp; Rhythmic registration <em>closes early.</em>',
    cl_lead: "Registration for <b>Men's Artistic, Women's Artistic and Rhythmic</b> closes on <b>Friday, 27 November 2026 at 18.00 WIB (UTC+7)</b>. <b>Aerobic</b> stays open until <b>30 November 2026 at 23.59 WIB</b>.",
    cl_k1: 'Closes today', cl_k1d: "Men's Artistic, Women's Artistic, Rhythmic · Friday, 27 November 2026",
    cl_k2: 'Pay, regular registration', cl_k2d: 'Artistic & Rhythmic · today, 27 November 2026',
    cl_k3: 'Pay, bulk registration', cl_k3d: 'Batches already sent · Monday, 30 November 2026',
    cl_k4: 'Aerobic stays open', cl_k4d: 'Registration & payment until Monday, 30 November 2026',
    cl_q1: "I registered for Artistic/Rhythmic but haven't paid. What now?",
    cl_a1: 'Regular registration (Register form): upload your payment proof by <b>today, 27 November 2026, 23.59 WIB</b> via <a href="status.html">Check status</a>. After that, registrations without payment proof are cancelled automatically.',
    cl_q2: 'My club uses bulk registration. What changes?',
    cl_a2: 'After 18.00 WIB, new Artistic and Rhythmic athletes can no longer be sent. Batches already sent can still be paid until <b>30 November 2026, 23.59 WIB</b>; unpaid batches are cancelled automatically after that.',
    cl_q3: "I've already uploaded my payment proof. Anything else?",
    cl_a3: 'No. Registrations with uploaded payment proof are safe and being verified by the committee.',
    cl_q4: 'Is Aerobic closing too?',
    cl_a4: 'No. Aerobic registration stays open until <b>30 November 2026, 23.59 WIB</b>, with the same payment deadline.',
    cl_q5: 'My registration was cancelled automatically, but I had transferred.',
    cl_a5: 'Your registration data is not deleted. Send the transfer proof and your registration code to <a href="mailto:jabaropen2026@gmail.com">jabaropen2026@gmail.com</a>; the committee will check and restore it if the payment is recorded.',
    cl_status: 'Check status & upload payment proof', cl_faq: 'Read in the FAQ',
    dk_eyebrow: 'Official photos', dk_title: 'Jabar Open 2026 photos <em>are ready to download.</em>',
    dk_lead: 'About <b>4,800 photos</b> from six competition days of Artistic, Rhythmic and Aerobic, sorted by day and discipline.',
    dk_btn: 'View the photos', dk_nt: 'Short link', dk_l1: 'Days 1 to 3 · Artistic', dk_l2: 'Days 4 and 5 · Rhythmic', dk_l3: 'Day 6 · Aerobic',
    ct_eyebrow: 'Official notice',
    ct_title: 'Certificates are <em>not available yet.</em>',
    ct_lead: 'Jabar Open 2026 certificates are awaiting issuance by <b>Puspreska</b>. No date has been set yet; once issued, they can be downloaded from the <a href="hasil.html">Results</a> page, and we will announce it here and on Instagram <b>@gimnastikjabar</b>.',
    ct_logo: 'Former logo (Puspresnas)', ct_logo_alt: 'Former Puspresnas logo: Kemendikdasmen, Pusat Prestasi Nasional',
    ct_l1: 'About the name change (Balai Bahasa Jateng, Kemendikdasmen, in Indonesian)', ct_l2: 'Ministerial Regulation No. 13 of 2026 (PDF, in Indonesian)',
    ct_faq: 'Read in the FAQ', ct_nt: 'Puspreska, formerly Puspresnas',
    ct_nd: '<b>Puspreska</b> (Pusat Pengembangan Prestasi dan Pembinaan Karakter) is the new name of <b>Puspresnas</b> (Pusat Prestasi Nasional, the National Achievement Centre) at the Ministry of Primary and Secondary Education.',
    h_t1: 'One arena.', h_t2: 'Four disciplines.', h_t3: 'Hundreds of dreams.',
    cta_reg: 'Register now', cta_doc: 'View the official photos', cta_res: 'Results & certificates', h_doc: '<b>±4,800</b> official photos · <a href="dokumentasi/">gimnastikjabaropen2026.com/dokumentasi</a>', cta_live: 'Live score', cta_fee: 'Agenda & fees', h_days: 'days to 12 December',
    h3_t1: 'Thank you,', h3_t2: '1,134 athletes.', h3_t3: 'Find your name.', cta_tk: 'Find your name', cta_tk2: 'See every name', h3_doc: 'Every name is inside <b>THANK YOU</b> · <a href="terima-kasih/">gimnastikjabaropen2026.com/terima-kasih</a>', h3_alt: 'THANK YOU slides made of the names of 1,134 Jabar Open 2026 athletes',
    h2_t1: 'Your medal.', h2_t2: 'Your story.', h2_t3: 'Share it.', cta_card: 'Make an achievement card', cta_grid: 'Make a photo grid', h2_doc: 'Find the athlete, then share the result to your Instagram Story.', h2_alt: 'A gymnast raising her fist and showing her Jabar Open 2026 achievement card on a phone',
    h_ath_alt: "Men's and women's artistic gymnasts",
    h_medals_alt: 'Jabar Open 2026 silver, gold and bronze medals with the official lanyard',
    c_eyebrow: 'Why we compete',
    c_title: 'We compete to grow, <em>not only to win.</em>',
    c1_t: 'Fair play', c1_d: 'The same arena, schedule and judging for everyone.',
    c2_t: 'Progress', c2_d: 'Medals for the top three, scores for everyone.',
    c3_t: 'The mother of all sports', c3_d: 'A movement foundation for almost every other sport.',
    m_tr: 'Say less, show more. To the stars, through hardship.', m_cite: 'Motto of Gimnastik Indonesia West Java',
    t_eyebrow: 'Registration tutorial', t_title: 'Register an athlete <em>in 6 steps.</em>',
    t_lead: 'Watch this one-minute video before filling in the form. Registration is done by the club: its owner, admin or coach.',
    t_s1: 'Enter the club contact person.', t_s2: 'Find and choose your club, or add a new one.',
    t_s3: 'Enter athlete details, upload documents, choose a category.', t_s4: 'Add a team if any, tick the declarations, submit.',
    t_s5: 'Pay by QRIS and upload the proof within 15 minutes.', t_s6: 'Once paid, download the AIC from the email or status page.',
    tm_eyebrow: 'Bulk registration tutorial', tm_title: '30 athletes or more? <em>Register them at once.</em>',
    tm_lead: 'For clubs registering 30 or more athletes: fill in one shared sheet, paste from Excel, pay by bank transfer. Use a laptop or computer (the portal is in Indonesian).',
    tm_open: 'Open bulk registration',
    t_dl: 'Download video', ft_console: 'Committee console', t_video: 'Jabar Open 2026 athlete registration tutorial video',
    i_eyebrow: 'About the championship',
    i_title: 'Open to all, <em>judged by the same standard.</em>',
    i_r3: 'Dates', i_r3v: '12–20 December 2026', i_r4: 'Venue', i_r5: 'Participants',
    i_r5v: 'Through clubs, schools or regency/city associations, including from abroad. No individual registration',
    i_r6: 'Registration', i_r6v: 'Online, by 30 November 2026',
    i_rules: 'Rules', i_r7: 'Regulations', i_r7v: 'FIG CoP 2025–2028 · TR 2025 · ALP without bonus',
    i_r8: 'Protests', i_r8v: 'None',
    more: 'Details',
    d1_w: '12–15 Dec', d2_w: '12–15 Dec', d3_w: '16–18 Dec', d4_w: '19–20 Dec',
    d1_n: "Men's Artistic", d2_n: "Women's Artistic", d3_n: 'Rhythmic', d4_n: 'Aerobic',
    l_fmt: 'Format', l_app: 'Apparatus', l_quota: 'Quota', l_note: 'Note', l_age: 'Age groups',
    v_aa: 'Individual all-around', v_quota: 'Up to 10 gymnasts per category per club', v_music: 'Music for Levels 4–6 is provided',
    l_team: 'Team', v_team: 'Levels 1–6, 1–6 gymnasts from one level, best 4 all-around scores count. Rp650,000 per team.',
    l_award: 'Awards', v_award_m: 'All-around places 1–6; Junior also has apparatus medals',
    v_award_w: 'All-around places 1–6; Levels 4–6, Pre Junior and Junior also have apparatus medals (max. 2 gymnasts per club)',
    l_rgmusic: 'Music', v_rgmusic: 'A Google Drive folder link per athlete is required at registration. It can be changed once on the <a href="musik.html">Music page</a>.',
    v_rgcat: 'Professional · Amateur', v_fest: 'Age groups use the festival system',
    v_aer1: 'Individual men, individual women, mixed pair', v_aer2: 'Individual men and women', v_final: 'Straight finals',
    ap_fx: 'Floor', ap_ph: 'Pommel horse', ap_sr: 'Rings', ap_vt: 'Vault', ap_pb: 'Parallel bars', ap_hb: 'High bar',
    ap_ub: 'Uneven bars', ap_bb: 'Balance beam', ap_fh: 'Freehand', ap_hoop: 'Hoop', ap_ball: 'Ball', ap_clubs: 'Clubs', ap_rib: 'Ribbon',
    sc_eyebrow: 'Provisional agenda', sc_title: 'Nine days, <em>three stages.</em>',
    sc_lead: 'The agenda may change. Sessions and start order are announced on the <a href="startlist.html">competition schedule</a> page after registration closes.',
    sc_alt: 'A female gymnast walking to the apparatus', sc_days: 'Day by day',
    dec26: 'December 2026', sc_art: "Artistic <em>Men's &amp; Women's</em>",
    day_sat12: 'Sat, 12 Dec', day_sun13: 'Sun, 13 Dec', day_mon14: 'Mon, 14 Dec', day_tue15: 'Tue, 15 Dec', day_wed16: 'Wed, 16 Dec', day_thu17: 'Thu, 17 Dec', day_fri18: 'Fri, 18 Dec', day_sat19: 'Sat, 19 Dec', day_sun20: 'Sun, 20 Dec', day_fri11: 'Fri, 11 Dec', sc_atm: 'Technical meeting on Zoom, 16.00 WIB', sc_rtm: 'Technical meeting on Zoom, 16.00 WIB', day_mon21: 'Mon, 21 Dec',
    sc_a1: 'Podium training, 4 sessions, 09.00 – 15.30', sc_a2: 'Competition · Sessions 1–3', sc_a3: 'Competition · Sessions 4–6', sc_a4: 'Competition · Sessions 7–9', sc_aj: 'Official schedule', sc_alink: 'Times and categories per session', sc_comp: 'Competition', sc_upp: 'Award ceremony', sc_tba: 'To be announced',
    sc_r1: 'Podium training and judges meeting, 08.00 – 18.00', sc_r2: 'KU 9–10, KU 5–6, KU 11–12 and award ceremony, 07.30 – 19.00', sc_r3: 'KU 7–8, Junior and award ceremony, 08.00 – 18.00', sc_r4: 'Participants depart', sc_rlink: 'Daily details and podium training order', sc_e0: 'Arrival, arena set-up, free practice', sc_e1: 'Official training 08.00 – 11.30, judges refresher, on-site technical meeting and opening rehearsal 13.00 – 14.00', sc_e2: 'Opening 09.00, competition 10.00 – 17.07, award ceremony 17.40', sc_e3: 'Participants depart', sc_elink: 'Competition order and official training slots',
    mem_eyebrow: 'From the arena', mem_title: 'Moments that <em>brought us here.</em>',
    at_eyebrow: 'Athlete registration is open', at_t1: 'This is your stage.', at_t2: 'Show who you are.',
    f_lead: 'Registered by the club (owner, admin or coach), up to 10 athletes per registration, by 30 November 2026.',
    f_head: 'Fee per athlete',
    f_r1: "Men's / Women's Artistic", f_r3: 'Rhythmic individual',
    f_r4: 'Aerobic individual <small>IM / IW</small>', f_r5: 'Aerobic mixed pair <small>MP, per pair</small>',
    f_r6: "Women's Artistic team <small>Levels 1–6, per team, on top of individual fees</small>",
    f_pri_t: 'Rhythmic Priangan',
    f_pri: 'A separate Rhythmic level below Amateur, only for Indonesian athletes with a West Java address from West Java clubs; foreign athletes may enter through a West Java club. No extra fee.',
    f_s1t: 'The club fills in the form', f_s2t: 'Pay with QRIS', f_s3t: 'Upload payment proof', f_s4t: 'Receive athlete cards (AIC)',
    at_alt: 'A female gymnast in a split leap on the beam', photo: 'Photo',
    mc_eyebrow: 'Official merchandise', mc_soon: 'Coming soon', mc_title: 'Limited edition. <em>Worn with pride.</em>',
    mc_alt: 'Jabar Open 2026 merchandise preview: t-shirt and water bottles',
    k_eyebrow: 'Get in touch', k_title: 'Questions? <em>We are here to help.</em>',
    k_mail_t: 'Registration and payment', k_mail_d: 'Include your registration code (JO26-…) for a faster reply.', k_mail_cta: 'Send an email',
    ig_lead: 'Announcements and competition schedules appear here first.', ig_cta: 'Follow on Instagram',
    k_wa: 'Discipline contacts', k_jury: 'A licensed judge who would like to officiate at Jabar Open 2026?', k_jury_cta: 'Apply as a judge',
    cp1: "Men's Artistic", cp2: "Women's Artistic", cp3: 'Rhythmic', cp4: 'Aerobic',
    cl_t1: 'See you at',
    ft_org: 'Organised by Gimnastik Indonesia (GI) West Java under KONI West Java.', ft_sec: 'Secretariat', ft_map: 'View on map',
    ft_links: 'Links', ft_credit: 'Built and maintained by Daffa Adjisena, M.B.A.', ft_partner: 'Partnership & sponsorship',
    pm_eyebrow: 'Prospective partners & sponsors', pm_title: 'Grow with <em>young gymnasts.</em>',
    pm_lead: 'Nine days, around 800 athletes with their families, and your logo in the arena, on athlete cards, certificates and results pages. See the partnership packages in our proposal (in Indonesian).',
    pm_cover_alt: 'Cover of the Jabar Open 2026 partnership proposal', pm_doc_t: 'Partnership proposal 2026', pm_doc_m: 'PDF · 15 pages · 3.8 MB · Indonesian',
    pm_inkind: 'In-kind', pm_view: 'View proposal', pm_dl: 'Download PDF',
    pm_form_t: 'Interested in partnering? Leave your contact.', pm_form_d: 'Our team will reach you on WhatsApp within 1–2 working days.',
    pm_f_name: 'Name', pm_f_company: 'Company / organisation', pm_f_phone: 'WhatsApp number', pm_f_inq: 'Needs or questions',
    pm_f_inq_ph: 'For example: interested in the Gold package, a booth, or product sampling', pm_send: 'Send', pm_or: 'or go straight to',
    pm_wa_t: 'WhatsApp Inda Sofia', pm_wa_d: 'Treasurer, Jabar Open 2026 · +62 821-1559-6852',
    pm_ok: 'Thank you. We have received your details and will contact you on WhatsApp soon.',
    pm_err_req: 'Please fill in name, company and WhatsApp number.', pm_err_net: 'Could not send. Check your connection, or contact us on WhatsApp.',
  };


  // ---------- banner penutupan awal: sembunyikan otomatis setelah tanggalnya ----------
  document.querySelectorAll('[data-until]').forEach((el) => { if (Date.now() >= Date.parse(el.dataset.until)) el.remove(); });

  // ---------- bahasa ----------
  const ID = {};
  document.querySelectorAll('[data-i18n]').forEach((el) => { ID[el.dataset.i18n] = el.textContent; });
  document.querySelectorAll('[data-i18n-html]').forEach((el) => { ID[el.dataset.i18nHtml] = el.innerHTML; });
  document.querySelectorAll('[data-i18n-alt]').forEach((el) => { ID[el.dataset.i18nAlt] = el.alt; });
  document.querySelectorAll('[data-i18n-ph]').forEach((el) => { ID[el.dataset.i18nPh] = el.placeholder; });
  Object.assign(ID, { pm_ok: 'Terima kasih. Data Anda sudah kami terima; tim kami akan segera menghubungi lewat WhatsApp.',
    pm_err_req: 'Isi nama, perusahaan, dan nomor WhatsApp.', pm_err_net: 'Gagal mengirim. Periksa koneksi, atau hubungi kami lewat WhatsApp.' });
  let LANG = 'id';
  function setLang(l) {
    LANG = l;
    const d = l === 'en' ? EN : ID;
    document.querySelectorAll('[data-i18n]').forEach((el) => { const v = d[el.dataset.i18n]; if (v) el.textContent = v; });
    document.querySelectorAll('[data-i18n-html]').forEach((el) => { const v = d[el.dataset.i18nHtml]; if (v) el.innerHTML = v; });
    document.querySelectorAll('[data-i18n-alt]').forEach((el) => { const v = d[el.dataset.i18nAlt]; if (v) el.alt = v; });
    document.querySelectorAll('[data-i18n-ph]').forEach((el) => { const v = d[el.dataset.i18nPh]; if (v) el.placeholder = v; });
    document.querySelectorAll('.lang-sw button').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.lang === l)));
    document.documentElement.lang = l;
    try { localStorage.setItem('jo26-lang', l); } catch (e) {}
    if (faq) faq.setLang(l);
  }
  let faq = null;
  document.querySelectorAll('.lang-sw button').forEach((b) => b.addEventListener('click', () => setLang(b.dataset.lang)));
  let saved = 'id'; try { saved = localStorage.getItem('jo26-lang') || 'id'; } catch (e) {}

  // ---------- galeri: gandakan set foto agar bisa bergerak tanpa putus ----------
  const reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // hero bergantian: dokumentasi foto, kartu prestasi, dan terima kasih (tiap 7 detik; berhenti saat disorot, difokus, dijeda, atau tab tidak aktif)
  (function () {
    const h = document.querySelector('.hero'); if (!h) return;
    const S = [...h.querySelectorAll('[data-sl]')], B = [...h.querySelectorAll('[data-hsl]')], pp = h.querySelector('.hero-pp'), T = 7000;
    if (S.length < 2) return; let i = 0, tm = null, off = reduce, hold = false, seen = true, tch = false;
    const lab = () => { const en = document.documentElement.lang === 'en'; B.forEach((b) => b.setAttribute('aria-label', b.dataset[en ? 'en' : 'id'])); pp.setAttribute('aria-label', pp.dataset[en ? 'en' : 'id'].split('|')[off ? 1 : 0]); };
    const arm = () => { clearTimeout(tm); const run = !off && !hold && seen && !document.hidden; h.classList.toggle('is-run', run); h.classList.toggle('is-off', off); if (run) tm = setTimeout(() => go(i + 1), T); };
    function go(n) {
      const p = i; i = (n + S.length) % S.length; if (p !== i) S.forEach((s, k) => { s.classList.toggle('is-on', k === i); s.classList.toggle('is-out', k === p); s.inert = k !== i; });
      B.forEach((b, k) => { if (k === i) b.setAttribute('aria-current', 'true'); else b.removeAttribute('aria-current'); }); arm();
    }
    B.forEach((b, k) => b.addEventListener('click', () => { hold = false; go(k); }));
    pp.addEventListener('click', () => { off = !off; hold = false; lab(); arm(); });
    h.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') { hold = true; arm(); } }); h.addEventListener('pointerleave', (e) => { if (e.pointerType === 'mouse') { hold = false; arm(); } });
    h.addEventListener('focusin', (e) => { if (e.target.matches(':focus-visible')) { hold = true; arm(); } }); h.addEventListener('focusout', () => { hold = false; arm(); });
    document.addEventListener('visibilitychange', arm);
    if ('IntersectionObserver' in window) new IntersectionObserver((e) => { seen = e[0].isIntersecting; arm(); }, { threshold: .25 }).observe(h);
    let x0 = 0, y0 = 0; h.addEventListener('touchstart', (e) => { x0 = e.touches[0].clientX; y0 = e.touches[0].clientY; }, { passive: true });
    h.addEventListener('touchend', (e) => { const dx = e.changedTouches[0].clientX - x0, dy = e.changedTouches[0].clientY - y0; if (Math.abs(dx) > 50 && Math.abs(dx) > 1.5 * Math.abs(dy)) go(i + (dx < 0 ? 1 : -1)); }, { passive: true });
    new MutationObserver(lab).observe(document.documentElement, { attributes: true, attributeFilter: ['lang'] }); lab(); arm();
  })();
  const strip = document.querySelector('.mem-strip');
  if (strip && !reduce) {
    const set = strip.querySelector('.mem-set');
    const clone = set.cloneNode(true);
    clone.setAttribute('aria-hidden', 'true');
    clone.querySelectorAll('img').forEach((img) => { img.alt = ''; });
    set.parentNode.appendChild(clone);
    strip.classList.add('go');
    strip.removeAttribute('tabindex');
  }
  if (saved === 'en') setLang('en');
  // galeri tanpa animasi (gerak dikurangi) memakai gulir bawaan: jaga agar tidak pernah bergeser vertikal
  if (strip) strip.addEventListener('scroll', () => { if (strip.scrollTop) strip.scrollTop = 0; }, { passive: true });

  // ---------- lipatan: buka-tutup halus ----------
  // <details> bawaan langsung melompat. Di sini tingginya dianimasikan, isinya memudar masuk.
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
  document.querySelectorAll('details').forEach(animateDetails);

  // ---------- menu Atlet: tampil hanya setelah direktori atlet dibuka ----------
  (function () {
    const C = window.JO_CONFIG; if (!C || !C.supabaseUrl) return;
    fetch(C.supabaseUrl + '/rest/v1/rpc/public_athletes_open', {
      method: 'POST', headers: { apikey: C.supabaseKey, Authorization: 'Bearer ' + C.supabaseKey, 'Content-Type': 'application/json' }, body: '{}',
    }).then((r) => (r.ok ? r.json() : false)).then((on) => {
      if (on === true) document.querySelectorAll('[data-athletes-nav]').forEach((x) => { x.hidden = false; });
    }).catch(() => {});
  })();

  // ---------- angka aturan pendaftaran (Konsol → Aturan pendaftaran) ----------
  (function () {
    const C = window.JO_CONFIG; if (!C || !C.supabaseUrl) return;
    fetch(C.supabaseUrl + '/rest/v1/rpc/public_rules', {
      method: 'POST', headers: { apikey: C.supabaseKey, Authorization: 'Bearer ' + C.supabaseKey, 'Content-Type': 'application/json' }, body: '{}',
    }).then((r) => (r.ok ? r.json() : null)).then((x) => {
      if (!x || !x.rules) return;
      const pm = Number(x.rules.proof_minutes), mx = Number(x.max_athletes);
      if (Number.isFinite(pm)) {
        ID.t_s5 = pm > 0 ? `Bayar QRIS dan unggah bukti dalam ${pm} menit.` : 'Bayar QRIS dan unggah bukti bayar.';
        EN.t_s5 = pm > 0 ? `Pay by QRIS and upload the proof within ${pm} minutes.` : 'Pay by QRIS and upload the payment proof.';
      }
      if (Number.isFinite(mx)) {
        if (ID.f_lead) ID.f_lead = ID.f_lead.replace(/hingga \d+ atlet/, `hingga ${mx} atlet`);
        if (EN.f_lead) EN.f_lead = EN.f_lead.replace(/up to \d+ athletes/, `up to ${mx} athletes`);
      }
      setLang(LANG);
    }).catch(() => {});
  })();

  // ---------- FAQ: tampil hanya bila ada pertanyaan terbit ----------
  const faqSec = document.getElementById('faq');
  if (faqSec && window.JOFaq) {
    faq = window.JOFaq.mount(document.getElementById('faq-box'), {
      lang: saved === 'en' ? 'en' : 'id', mode: 'landing',
      onReady: (has) => {
        faqSec.hidden = !has;
        document.querySelectorAll('[data-faq-nav]').forEach((x) => { x.hidden = !has; });
      },
      onRender: (box) => box.querySelectorAll('details').forEach(animateDetails),
    });
  }

  // ---------- navigasi ----------
  const nav = document.getElementById('nav');
  const burger = document.querySelector('.burger');
  const links = document.getElementById('nav-links');
  function closeMenu() { links.classList.remove('open'); burger.setAttribute('aria-expanded', 'false'); }
  burger.addEventListener('click', () => {
    const open = !links.classList.contains('open');
    links.classList.toggle('open', open);
    burger.setAttribute('aria-expanded', String(open));
  });
  links.querySelectorAll('a').forEach((a) => a.addEventListener('click', closeMenu));
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeMenu(); });
  const onScroll = () => nav.classList.toggle('scrolled', window.scrollY > 8);
  onScroll(); window.addEventListener('scroll', onScroll, { passive: true });

  // tandai menu sesuai bagian yang sedang dibaca
  if ('IntersectionObserver' in window) {
    const map = {};
    links.querySelectorAll('a[href^="#"]').forEach((a) => { map[a.getAttribute('href').slice(1)] = a; });
    const order = ['jadwal', 'kenangan', 'biaya', 'faq', 'mitra', 'kontak'];
    const seen = new Set();
    const secObs = new IntersectionObserver((entries) => {
      entries.forEach((en) => { if (en.isIntersecting) seen.add(en.target.id); else seen.delete(en.target.id); });
      const cur = order.find((id) => seen.has(id));
      const key = cur;
      Object.keys(map).forEach((id) => map[id].classList.toggle('on', id === key));
    }, { rootMargin: '-45% 0px -50% 0px' });
    order.forEach((id) => { const s = document.getElementById(id); if (s) secObs.observe(s); });

    // animasi muncul
    const rvObs = new IntersectionObserver((entries) => {
      entries.forEach((en) => { if (en.isIntersecting) { en.target.classList.add('in'); rvObs.unobserve(en.target); } });
    }, { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });
    document.querySelectorAll('.rv').forEach((el) => rvObs.observe(el));
  } else {
    document.querySelectorAll('.rv').forEach((el) => el.classList.add('in'));
  }

  // ---------- calon mitra: formulir singkat (tanpa SDK, lewat REST + kunci anon) ----------
  const pf = document.getElementById('p-form');
  if (pf) {
    const msg = document.getElementById('p-msg');
    const t = (k) => (LANG === 'en' ? EN : ID)[k];
    pf.addEventListener('submit', async (e) => {
      e.preventDefault();
      const f = Object.fromEntries(new FormData(pf).entries());
      let bad = false;
      ['name', 'company', 'phone'].forEach((k) => {
        const lab = pf.elements[k].closest('.p-f');
        const miss = k === 'phone' ? String(f[k] || '').replace(/[^0-9]/g, '').length < 9 : String(f[k] || '').trim().length < 2;
        lab.classList.toggle('bad', miss); if (miss) bad = true;
      });
      if (bad) { msg.className = 'p-msg bad'; msg.textContent = t('pm_err_req'); return; }
      const btn = pf.querySelector('.p-submit'); btn.disabled = true; msg.className = 'p-msg'; msg.textContent = '';
      try {
        const C = window.JO_CONFIG;
        const r = await fetch(C.supabaseUrl + '/rest/v1/rpc/public_partner_lead', {
          method: 'POST', headers: { apikey: C.supabaseKey, Authorization: 'Bearer ' + C.supabaseKey, 'Content-Type': 'application/json' },
          body: JSON.stringify({ p: { ...f, lang: LANG } }) });
        const j = await r.json().catch(() => ({}));
        if (!r.ok) throw new Error(j && j.message ? j.message : t('pm_err_net'));
        pf.reset(); msg.className = 'p-msg ok'; msg.textContent = t('pm_ok');
      } catch (err) {
        msg.className = 'p-msg bad'; msg.textContent = err && err.message && !/fetch/i.test(err.message) ? err.message : t('pm_err_net');
      } finally { btn.disabled = false; }
    });
    pf.querySelectorAll('input,textarea').forEach((el) => el.addEventListener('input', () => el.closest('.p-f') && el.closest('.p-f').classList.remove('bad')));
  }

  // ---------- hitung mundur (hari) ke 12 Desember 2026 07.00 WIB ----------
  const target = new Date('2026-12-12T07:00:00+07:00').getTime();
  function tick() {
    const d = Math.max(0, Math.ceil((target - Date.now()) / 864e5));
    const el = document.getElementById('st-days'); if (el) el.textContent = d;
  }
  tick(); setInterval(tick, 60000);

})();
