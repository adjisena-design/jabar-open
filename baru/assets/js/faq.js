/* Jabar Open 2026 — halaman FAQ */
(function () {
  'use strict';
  const { t, esc } = JO;
  JO.addDict({
    f_title: ['Pertanyaan yang sering diajukan', 'Frequently asked questions'],
    f_lead: ['Tentang GI Jawa Barat, sertifikat, dan Puspreska. Pertanyaan Jabar Open 2026 tersimpan di arsip.', 'About GI West Java, certificates and Puspreska. Jabar Open 2026 questions are kept in the archive.'],
    f_empty: ['Daftar pertanyaan sedang disiapkan panitia. Sementara itu, hubungi kami lewat kontak di bawah.', 'The committee is preparing the questions. Meanwhile, reach us through the contacts below.'],
    f_help_t: ['Belum menemukan jawabannya?', 'Still need an answer?'],
    f_mail_t: ['Email', 'Email'],
    f_mail_d: ['Hasil, sertifikat, foto, atau kemitraan.', 'Results, certificates, photos or partnership.'],
    f_ig: ['Pengumuman dibagikan di sini lebih dulu.', 'Announcements appear here first.'],
    f_wa: ['Narahubung Jabar Open 2026 per disiplin (WhatsApp)', 'Jabar Open 2026 discipline contacts (WhatsApp)'],
    f_send: ['Kirim email', 'Send an email'],
    cp_mag: ['Artistik Putra', "Men's Artistic"], cp_wag: ['Artistik Putri', "Women's Artistic"], cp_rg: ['Ritmik', 'Rhythmic'], cp_aer: ['Aerobik', 'Aerobic'],
  });
  const WA = [['cp_mag', 'Fegie Rizkia Mulyana', '0811-2348-753'], ['cp_wag', 'Vici Ayu', '0856-2383-455'],
    ['cp_rg', 'Yuanita Vidya M', '0815-6361-1403'], ['cp_aer', 'Mustika Fitri', '0816-605-281']];
  const waUrl = (n) => 'https://wa.me/62' + n.replace(/\D/g, '').replace(/^0/, '');

  function help() {
    document.getElementById('faq-help').innerHTML = `<h2>${esc(t('f_help_t'))}</h2>
      <div class="faq-contacts">
        <div><p class="small muted" style="margin:0 0 2px">${esc(t('f_mail_t'))}</p>
          <p style="margin:0"><a href="mailto:info@gimnastikjabar.or.id"><strong>info@gimnastikjabar.or.id</strong></a></p>
          <p class="small" style="margin:4px 0 0">${esc(t('f_mail_d'))}</p></div>
        <div><p class="small muted" style="margin:0 0 2px">Instagram</p>
          <p style="margin:0"><a href="https://www.instagram.com/gimnastikjabar/" target="_blank" rel="noopener"><strong>@gimnastikjabar</strong></a></p>
          <p class="small" style="margin:4px 0 0">${esc(t('f_ig'))}</p></div>
      </div>`;
  }

  // kontak WhatsApp per disiplin adalah narahubung kejuaraan 2026, jadi ikut di arsip
  const kontak2026 = () => `<div class="faq-wa-box"><h3 class="faq-cat">${esc(t('f_wa'))}</h3>
      <ul class="faq-wa">${WA.map(([k, n, p]) => `<li><span class="small muted">${esc(t(k))}</span><span>${esc(n)}</span><a href="${waUrl(p)}" target="_blank" rel="noopener">${esc(p)}</a></li>`).join('')}</ul></div>`;

  function init() {
    JO.header('faq.html'); JO.footer(); JO.applyI18n();
    help();
    const box = document.getElementById('faq-box');
    const w = window.JOFaq.mount(box, {
      lang: JO.lang, mode: 'page', arsipAkhir: kontak2026,
      onRender: (b) => { if (window.GIGerak) window.GIGerak.semuaRinci(b); },
      onReady: (has) => {
        if (has === false) box.innerHTML = `<p class="note info" style="margin:0">${esc(t('f_empty'))}</p>`;
        try { sessionStorage.setItem('jo26-faq', has ? '1' : '0'); } catch (e) {}
      },
    });
    JO.onLang((l) => { w.setLang(l); help(); });
  }
  init();
})();
