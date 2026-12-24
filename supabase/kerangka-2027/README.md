# Kerangka Jabar Open 2027

Sistem lengkap Jabar Open 2026 tanpa data peserta, untuk dipakai ulang.

| Berkas | Isi |
|---|---|
| `kerangka.sql` | Seluruh struktur database: 64 tabel, 459 fungsi, aturan akses, dan tempat berkas. Diekspor dari database aktif 24 Desember 2026. |
| `isi_awal.sql` | Disiplin, 50 kategori, tingkat beregu, FAQ (draf), dan pengaturan 2026. |

`supabase/setup.sql` adalah versi lama (November 2026) dan tidak lengkap. Jangan dipakai untuk memulai 2027.

## Memasang di proyek baru

1. Buat proyek Supabase baru yang kosong. **Jangan** menjalankan berkas ini di proyek 2026.
2. SQL Editor: jalankan `kerangka.sql`, lalu `isi_awal.sql`.
3. Hasil terakhir menampilkan **kode owner** dan **secret email** satu kali. Simpan di tempat aman.
4. Authentication: nyalakan **Anonymous sign-ins**. Tanpa ini formulir dan konsol tidak bisa dibuka.
5. `assets/js/config.js`: ganti `supabaseUrl`, `supabaseKey` (publishable key), dan `siteUrl`.
6. Edge Functions: pasang `guarded-submit` dan `rg-music-copy`. Isi `TURNSTILE_SECRET_KEY` dan ganti `ALLOWED_ORIGINS` bila domain berubah.
7. Email: buat proyek Apps Script dari `email/Code.gs`, isi Script properties, lalu jalankan `ujiKoneksi` dan `pasangJadwal`.

## Wajib disesuaikan sebelum pendaftaran dibuka

- Nama acara, tahun, tanggal, tempat, dan batas pendaftaran.
- **Tahun lahir setiap kategori.** Angkanya masih untuk 2026, jadi umumnya perlu digeser satu tahun.
- Biaya, QRIS, rekening, kontak tiap disiplin, dan penanda tangan sertifikat (semua kosong atau dari 2026).
- FAQ: periksa tanggal dan nomor, lalu terbitkan. Semua masih draf.
- Janji di formulir tentang penghapusan dokumen identitas: tetapkan tanggalnya.

Pendaftaran, hasil, dan sertifikat tertutup sejak awal.

## Yang sudah dan belum diuji (24 Desember 2026)

Sudah, di PostgreSQL 17 kosong: kedua berkas berjalan tanpa galat, semua fungsi lolos pemeriksaan, login owner berhasil, tabel tidak bisa dibaca pengunjung.

Belum: pendaftaran, pembayaran, penilaian, dan sertifikat dari awal sampai akhir di proyek Supabase baru. Lakukan gladi penuh sebelum dibuka untuk umum.
