/* =====================================================================
   Jabar Open 2026 — Mode foto (konsol panitia), 11 Des 2026
   Mode foto kini satu halaman mandiri (foto.html) yang dibuka langsung di laptop/TV sudut foto:
   ketik nama atlet → tampil layar penuh. Tanpa login, tanpa kode. Halaman konsol ini hanya
   petunjuk dan tombol pembuka.
   ===================================================================== */
(function () {
  'use strict';
  async function page(v) {
    const url = (window.JO_CONFIG && window.JO_CONFIG.siteUrl || 'https://gimnastikjabaropen2026.com/') + 'foto.html';
    v.innerHTML = `<h1>Mode foto</h1>
      <p class="muted">Layar untuk atlet berfoto di depan TV setelah tampil: nama, klub, medali atau peringkat, nilai, dan pas foto.</p>
      <section class="card">
        <p style="margin:0 0 12px">Buka di laptop yang tersambung ke TV sudut foto (atau di peramban TV dengan keyboard):<br><b>${url.replace(/^https?:\/\//, '')}</b></p>
        <div class="row" style="gap:8px;flex-wrap:wrap"><a class="btn btn-primary btn-sm" href="../foto.html" target="_blank" rel="noopener">Buka mode foto</a></div>
        <ol class="small" style="margin:14px 0 0;padding-left:20px;line-height:1.7">
          <li>Klik <b>Layar penuh</b>, lalu ketik nama atlet atau klub.</li>
          <li>Pilih atletnya. Bila punya beberapa prestasi, pilih yang ditampilkan (bisa juga foto podium kategori itu).</li>
          <li>Layar tampil penuh; kotak cari hilang sendiri. Gerakkan tetikus atau mulai mengetik untuk mencari lagi. <b>Esc</b> = kembali ke layar logo.</li>
        </ol>
        <p class="small muted" style="margin:12px 0 0">Hasil resmi tampil dengan medali. Nilai yang belum dikonfirmasi TD tampil dengan label <b>Nilai sementara · belum resmi</b> (peringkat dan nilai, tanpa medali). Pas foto: atlet di bawah 10 tahun hanya pada hari tampilnya (sampai 23.59 WIB), 10 tahun ke atas sampai akhir 20 Desember; di luar itu inisial nama. Hanya bisa dibuka di laptop/komputer dan TV, tidak di HP atau tablet.</p>
      </section>`;
  }
  window.JO_MOD = window.JO_MOD || {};
  window.JO_MOD.foto = { page };
})();
