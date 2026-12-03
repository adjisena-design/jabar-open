-- 03/12/2026: public_bulk_open tidak lagi memotong batas waktu lembar khusus (susulan/pemulihan)
-- ke registration_deadline saat pertama dibuka; batas dari jo.susulan_create / pulih_create tetap dipakai.
-- (string patch; lihat migrasi lembar_khusus_tetap_batas_waktunya). Pemicu: JO26-SL-031 (batas 3 Des 23.59 WIB)
-- terpotong ke 30 Nov saat klub membuka tautannya.

-- 03/12/2026 (lanjutan, migrasi lembar_khusus_lewat_batas_umum): lembar khusus juga tidak lagi diblokir batas
-- pendaftaran umum (registration_deadline) di: jo.bulk_auth (simpan/kirim/bayar), jo.bulk_public_json (locked),
-- jo.bulk_files_open / jo.bulk_files_until (unggah berkas). jo.bulk_tick tidak lagi menghapus baris draf lembar susulan
-- setelah batas umum + 1 hari. Batas lembar khusus = expires_at (dan settings.pay_until untuk bayar).
