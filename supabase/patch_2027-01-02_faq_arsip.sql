-- FAQ, 2 Jan 2027: pertanyaan yang masih berlaku dipisah (gi-jabar, puspreska), FAQ Jabar Open 2026 dipangkas.
-- Tidak ada yang dihapus. Butir yang digabung berstatus 'arsip'; tautan lamanya dialihkan oleh ALIAS di assets/js/faq-widget.js.
-- Keadaan sebelum perubahan: jo.faq_items_20270102 dan jo.faq_categories_20270102.
begin;
create table jo.faq_items_20270102 as select * from jo.faq_items;
create table jo.faq_categories_20270102 as select * from jo.faq_categories;
alter table jo.faq_items_20270102 enable row level security;
alter table jo.faq_categories_20270102 enable row level security;
revoke all on jo.faq_items_20270102, jo.faq_categories_20270102 from public, anon, authenticated;

insert into jo.faq_categories (key, name_id, name_en, sort, active) values
 ('gi-jabar', 'GI Jawa Barat', 'GI West Java', 1, true),
 ('puspreska', 'Sertifikat dan Puspreska', 'Certificates and Puspreska', 2, true);
update jo.faq_categories set name_id = 'Tentang acara', name_en = 'About the event' where key = 'umum';

insert into jo.faq_items (category, slug, sort, status, updated_by, q_id, a_id, q_en, a_en)
select category, slug, sort, 'terbit', 'Claude (atas permintaan Daffa Adjisena)', q_id, a_id, q_en, a_en from (values
('gi-jabar','tentang-gi-jabar',10,
'Apa itu Gimnastik Indonesia (GI) Jawa Barat?',
'Rumah bagi atlet, pelatih, klub, dan juri gimnastik di Jawa Barat, untuk tiga disiplin: **Artistik, Ritmik, dan Aerobik**. GI Jawa Barat juga menyelenggarakan kejuaraan terbuka Jabar Open.

Sekretariat: Jl. Tera No. 24, Bandung.',
'What is Gimnastik Indonesia (GI) West Java?',
'The home of gymnasts, coaches, clubs and judges in West Java, across three disciplines: **Artistic, Rhythmic and Aerobic**. GI West Java also organises the Jabar Open championship.

Office: Jl. Tera No. 24, Bandung.'),
('gi-jabar','kegiatan-2027',20,
'Apa saja kegiatan GI Jawa Barat pada 2027?',
'Kami menyiapkan lebih dari satu kegiatan. Programnya masih menunggu pengesahan pengurus, jadi belum ada tanggal yang bisa kami sampaikan. Pengumuman dibagikan lebih dulu di Instagram [@gimnastikjabar](https://www.instagram.com/gimnastikjabar/).',
'What is GI West Java planning for 2027?',
'We are preparing more than one event. The programme is still awaiting approval by the board, so there are no dates to share yet. Announcements appear first on Instagram [@gimnastikjabar](https://www.instagram.com/gimnastikjabar/).'),
('gi-jabar','kemitraan',30,
'Bagaimana cara menjadi mitra atau sponsor?',
'Buka bagian [Mitra](index.html#mitra) untuk mengunduh proposal kemitraan dan meninggalkan kontak. Tim kami menghubungi Anda lewat WhatsApp dalam 1–2 hari kerja.',
'How can we become a partner or sponsor?',
'Go to [Partners](index.html#mitra) to download the partnership proposal and leave your contact. Our team will reach you on WhatsApp within 1–2 working days.'),
('gi-jabar','foto-diturunkan',40,
'Bagaimana meminta foto atlet diturunkan?',
'Buka [Momen](index.html#momen), lalu pilih **Minta foto diturunkan**. Pesannya sudah disiapkan; lengkapi nama atlet, hubungan Anda dengan atlet, nomor WhatsApp, dan letak fotonya.',
'How do I ask for an athlete''s photo to be taken down?',
'Go to [Moments](index.html#momen) and choose the photo removal link. The message is already prepared; fill in the athlete''s name, your relationship to them, a WhatsApp number and where the photo is.'),
('gi-jabar','data-pribadi',50,
'Apakah dokumen identitas atlet masih disimpan?',
'Tidak. Dokumen identitas atlet dan juri Jabar Open 2026 **sudah dihapus** dari sistem situs ini, termasuk salinan cadangannya.

Nama, klub, hasil, dan foto tetap tampil sebagai catatan prestasi. Data pendaftaran dan bukti pembayaran tersimpan tertutup, hanya untuk panitia.',
'Are athletes'' identity documents still stored?',
'No. Identity documents of Jabar Open 2026 athletes and judges **have been deleted** from this website''s system, including backup copies.

Names, clubs, results and photos stay public as a record of achievement. Registration data and payment proofs are kept private, for the committee only.'),
('gi-jabar','situs-tidak-bisa-dibuka',60,
'Situs ini tidak bisa dibuka. Apa yang harus dilakukan?',
'Beberapa Wi-Fi publik (apartemen, kafe, kantor) memblokir alamat tertentu. Coba **data seluler** atau jaringan lain, lalu muat ulang. Bila tetap tidak bisa, kirim pesan ke Instagram [@gimnastikjabar](https://www.instagram.com/gimnastikjabar/).',
'This website won''t open. What should I do?',
'Some public Wi-Fi networks (apartments, cafés, offices) block certain addresses. Try **mobile data** or another network, then reload. If it still won''t open, message us on Instagram [@gimnastikjabar](https://www.instagram.com/gimnastikjabar/).'),

('puspreska','sertifikat',10,
'Kapan sertifikat Jabar Open 2026 bisa diunduh?',
'**Belum bisa diunduh.** Sertifikat masih menunggu penerbitan dari Puspreska, dan tanggalnya belum ditetapkan. Begitu terbit, sertifikat dapat diunduh dari halaman [Hasil](hasil.html). Kami umumkan di situs ini dan di Instagram [@gimnastikjabar](https://www.instagram.com/gimnastikjabar/).',
'When can Jabar Open 2026 certificates be downloaded?',
'**Not yet.** Certificates are still waiting to be issued by Puspreska, and no date has been set. Once issued, they can be downloaded from the [Results](hasil.html) page. We will announce it on this website and on Instagram [@gimnastikjabar](https://www.instagram.com/gimnastikjabar/).'),
('puspreska','puspreska',20,
'Apa itu Puspreska? Apakah berbeda dengan Puspresnas?',
'Lembaganya sama, namanya baru. **Puspreska** (Pusat Pengembangan Prestasi dan Pembinaan Karakter) adalah nama baru dari **Puspresnas** (Pusat Prestasi Nasional), Kementerian Pendidikan Dasar dan Menengah.

Sumber resmi:

- [Info perubahan nama (Balai Bahasa Jateng, Kemendikdasmen)](https://balaibahasajateng.kemendikdasmen.go.id/2026/10/dorong-apresiasi-talenta-murid-balai-bahasa-provinsi-jawa-tengah-gelar-webinar-dari-panggung-ftbi-ke-kurasi-puspreska/)
- [Permendikdasmen No. 13 Tahun 2026 (PDF)](https://bkhm.kemendikdasmen.go.id/wp-content/uploads/2026/06/SALINAN_PERMEN_13_2026_OTK_KEMENDIKDASMEN.pdf), Pasal 362–373',
'What is Puspreska? Is it different from Puspresnas?',
'Same institution, new name. **Puspreska** (Pusat Pengembangan Prestasi dan Pembinaan Karakter) is the new name of **Puspresnas** (Pusat Prestasi Nasional, the National Achievement Centre) at the Ministry of Primary and Secondary Education.

Official sources (in Indonesian):

- [About the name change (Balai Bahasa Jateng, Kemendikdasmen)](https://balaibahasajateng.kemendikdasmen.go.id/2026/10/dorong-apresiasi-talenta-murid-balai-bahasa-provinsi-jawa-tengah-gelar-webinar-dari-panggung-ftbi-ke-kurasi-puspreska/)
- [Ministerial Regulation No. 13 of 2026 (PDF)](https://bkhm.kemendikdasmen.go.id/wp-content/uploads/2026/06/SALINAN_PERMEN_13_2026_OTK_KEMENDIKDASMEN.pdf), Articles 362–373'),
('puspreska','hasil-sertifikat',30,
'Di mana melihat hasil dan mengecek keaslian sertifikat?',
'Semua nilai dan medali Jabar Open 2026 ada di halaman [Hasil](hasil.html), termasuk kartu prestasi untuk dibagikan. Setelah sertifikat terbit, keasliannya dicek lewat kode QR atau halaman [Verifikasi](verifikasi.html).',
'Where can I see results and check a certificate?',
'All Jabar Open 2026 scores and medals are on the [Results](hasil.html) page, along with achievement cards to share. Once certificates are issued, they can be checked through their QR code or the [Verify](verifikasi.html) page.'),

('umum','tentang',10,
'Kapan dan di mana Jabar Open 2026 diadakan?',
'**12–20 Desember 2026** di Gymnasium Arcamanik, Jl. Pacuan Kuda No. 15b, Bandung, diselenggarakan GI Jawa Barat di bawah KONI Jawa Barat.

- Artistik Putra dan Putri: 12–15 Desember
- Ritmik: 16–18 Desember
- Aerobik: 19–20 Desember',
'When and where was Jabar Open 2026 held?',
'**12–20 December 2026** at Gymnasium Arcamanik, Jl. Pacuan Kuda No. 15b, Bandung, organised by GI West Java under KONI West Java.

- Men''s and Women''s Artistic: 12–15 December
- Rhythmic: 16–18 December
- Aerobic: 19–20 December'),
('umum','siapa-boleh-ikut',20,
'Siapa yang boleh ikut?',
'Atlet dari klub, sekolah, atau pengkab/pengkot, termasuk atlet warga negara asing. Semua atlet didaftarkan lewat klub atau sekolahnya; tidak ada pendaftaran perorangan.',
'Who could take part?',
'Athletes from clubs, schools or regency/city associations, including foreign athletes. Every athlete was entered through a club or school; there was no individual registration.'),
('umum','peraturan',30,
'Peraturan apa yang dipakai? Apakah ada protes nilai?',
'Penilaian memakai CoP FIG 2025–2028, TR 2025, dan ALP tanpa bonus. Tidak ada protes nilai: dengan mendaftar, peserta menerima keputusan juri dan panitia.',
'Which rules applied? Could scores be protested?',
'Judging followed the FIG CoP 2025–2028, TR 2025 and ALP without bonus. There were no score protests: by registering, participants accepted the decisions of the judges and the committee.'),
('umum','jadwal-tampil',40,
'Di mana melihat jadwal tampil?',
'Sesi dan urutan tampil ada di halaman [Start list](startlist.html).',
'Where is the competition schedule?',
'Sessions and start order are on the [Start list](startlist.html) page.'),

('pendaftaran','penutupan-awal',10,
'Mengapa pendaftaran Artistik dan Ritmik ditutup lebih awal?',
'Karena kuotanya penuh. **Artistik Putra, Artistik Putri, dan Ritmik** ditutup 27 November 2026 pukul 18.00 WIB. **Aerobik** tetap dibuka sampai batas semula, 30 November 2026 pukul 23.59 WIB.

Pendaftaran tanpa bukti bayar sampai batasnya dibatalkan otomatis. Sudah transfer tetapi dibatalkan? Kirim bukti transfer dan kode pendaftaran ke info@gimnastikjabar.or.id.',
'Why did Artistic and Rhythmic registration close early?',
'Because registration was full. **Men''s Artistic, Women''s Artistic and Rhythmic** closed on 27 November 2026 at 18.00 WIB (UTC+7). **Aerobic** stayed open until the original deadline, 30 November 2026 at 23.59 WIB.

Registrations without payment proof by the deadline were cancelled automatically. Paid but cancelled? Send the transfer proof and registration code to info@gimnastikjabar.or.id.'),
('pendaftaran','cara-daftar',20,
'Bagaimana cara mendaftar?',
'Klub mengisi formulir daring, membayar lewat QRIS, lalu mengunggah bukti bayar. Setelah pembayaran diverifikasi dalam 1–2 hari kerja, kartu atlet (AIC) dikirim lewat email. Klub yang belum ada di daftar dapat ditambahkan langsung di formulir.

Pendaftaran Jabar Open 2026 sudah ditutup.',
'How did registration work?',
'Clubs filled in the online form, paid by QRIS and uploaded the payment proof. After the payment was verified, within 1–2 working days, the athlete card (AIC) was emailed. Clubs not yet listed could be added in the form.

Jabar Open 2026 registration is closed.'),
('pendaftaran','biaya',30,
'Berapa biaya pendaftarannya?',
'- Artistik Putra / Putri: Rp750.000 per atlet
- Beregu Artistik Putri (Level 1–6): Rp650.000 per tim, di luar biaya perorangan
- Ritmik (Profesional, Amatir, Priangan): Rp750.000 per atlet
- Aerobik perorangan: Rp300.000
- Aerobik pasangan campuran: Rp400.000 per pasangan

Ini biaya Jabar Open 2026, bukan kegiatan mendatang.',
'How much was the entry fee?',
'- Men''s / Women''s Artistic: Rp750,000 per athlete
- Women''s Artistic team (Levels 1–6): Rp650,000 per team, on top of individual fees
- Rhythmic (Professional, Amateur, Priangan): Rp750,000 per athlete
- Aerobic individual: Rp300,000
- Aerobic mixed pair: Rp400,000 per pair

These fees were for Jabar Open 2026, not for upcoming events.'),
('pendaftaran','jumlah-atlet',40,
'Berapa atlet yang bisa didaftarkan sekaligus?',
'Maksimal 10 atlet per pendaftaran, untuk satu disiplin; klub boleh mengirim beberapa pendaftaran. Kuota per klub per kategori: 10 pesenam untuk Artistik dan 4 atlet untuk Aerobik. Klub dengan 30 atlet atau lebih memakai pendaftaran massal.',
'How many athletes could be entered at once?',
'Up to 10 athletes per registration, for one discipline; a club could send several. Quota per club per category: 10 gymnasts for Artistic and 4 athletes for Aerobic. Clubs with 30 or more athletes used bulk registration.'),
('pendaftaran','pendaftaran-massal',50,
'Bagaimana pendaftaran massal untuk 30 atlet atau lebih?',
'Klub meminta kode akses ke panitia, lalu mengisi lembar atlet dari laptop atau komputer; data juga bisa ditempel dari Excel.

- Kode berlaku 7 hari sejak pertama dibuka, untuk satu pemilik dan maksimal 2 kolaborator.
- Batch pertama minimal 30 atlet, batch berikutnya bebas, maksimal 250 atlet.
- Dokumen diunggah per baris atau sekaligus.',
'How did bulk registration for 30 or more athletes work?',
'The club requested an access code from the committee, then filled in the athlete sheet on a laptop or computer; data could also be pasted from Excel.

- The code was valid for 7 days from first use, for one owner and up to 2 collaborators.
- The first batch needed at least 30 athletes, later batches any number, up to 250 athletes.
- Documents were uploaded per row or all at once.'),
('pendaftaran','kategori-usia',60,
'Bagaimana kategori usia ditentukan?',
'Dari **tahun lahir** (2026 dikurangi tahun lahir), jenis kelamin, dan disiplin. Formulir hanya menampilkan kategori yang sesuai. Ritmik hanya untuk putri.

- Ritmik: KU 5–6 (lahir 2020–2022), KU 7–8 (2018–2019), KU 9–10 (2016–2017), KU 11–12 (2014–2015), Junior (2011–2013)
- Aerobik: Junior (2009–2011), Youth (2012–2014), National Development (2015–2017), Pre National Development (2018–2022)
- Artistik: kelompok usia per level ada di [Kategori dan biaya 2026](index.html#arsip)',
'How were age categories decided?',
'By **year of birth** (2026 minus birth year), gender and discipline. The form only showed categories that fit. Rhythmic was for girls only.

- Rhythmic: AG 5–6 (born 2020–2022), AG 7–8 (2018–2019), AG 9–10 (2016–2017), AG 11–12 (2014–2015), Junior (2011–2013)
- Aerobic: Junior (2009–2011), Youth (2012–2014), National Development (2015–2017), Pre National Development (2018–2022)
- Artistic: the age groups per level are in [2026 categories and fees](index.html#arsip)'),
('pendaftaran','ritmik-level',70,
'Apa beda Ritmik Profesional, Amatir, dan Priangan?',
'Ketiganya level terpisah dengan kelompok umur yang sama, dan satu atlet hanya boleh ikut satu level. **Priangan** berada di bawah Amatir dan punya tabel medali sendiri, khusus atlet beralamat Jawa Barat yang didaftarkan klub Jawa Barat. Atlet asing boleh ikut lewat klub Jawa Barat.',
'What was the difference between Rhythmic Professional, Amateur and Priangan?',
'They were separate levels with the same age groups, and each athlete could enter one level only. **Priangan** sat below Amateur with its own medal table, for athletes with a West Java address entered by a West Java club. Foreign athletes could enter through a West Java club.'),
('pendaftaran','beregu',80,
'Bagaimana aturan Beregu Artistik Putri?',
'- Hanya Level 1–6, satu tim untuk satu level, berisi 1–6 pesenam; kelompok usia boleh campur.
- Satu klub boleh mengirim beberapa tim di level yang sama.
- Anggota "khusus beregu" dinilai untuk tim saja, tanpa peringkat perorangan.
- Nilai tim adalah jumlah 4 nilai serba bisa terbaik.
- Setiap anggota tim juara 1–3 mendapat sertifikat Juara Beregu.',
'How did the Women''s Artistic team event work?',
'- Levels 1–6 only, one team per level, 1–6 gymnasts; age groups could be mixed.
- A club could send several teams at the same level.
- "Team only" members were scored for the team, without an individual ranking.
- The team score was the sum of the best 4 all-around scores.
- Every member of a 1st–3rd place team receives a Team Champion certificate.'),
('pendaftaran','salah-data',90,
'Ada data atlet yang salah. Bagaimana memperbaikinya?',
'Kirim email ke [info@gimnastikjabar.or.id](mailto:info@gimnastikjabar.or.id) dengan kode pendaftaran (JO26-…) dan data yang perlu diperbaiki.',
'Some athlete details are wrong. How do I fix them?',
'Email [info@gimnastikjabar.or.id](mailto:info@gimnastikjabar.or.id) with the registration code (JO26-…) and what needs correcting.'),
('pendaftaran','tautan-status',100,
'Tautan halaman status hilang. Bagaimana membukanya lagi?',
'Buka [Cek status](status.html), lalu masukkan kode pendaftaran dan email penanggung jawab. Tautan baru dikirim ke email tersebut; periksa juga folder spam.',
'I lost the status page link. How do I open it again?',
'Go to [Check status](status.html) and enter the registration code and the contact email. A new link is sent to that email; check the spam folder too.'),

('pembayaran','cara-bayar',10,
'Bagaimana pembayaran dan verifikasinya?',
'Pembayaran lewat QRIS dengan nominal persis, termasuk tiga digit kode unik di belakangnya. Bukti bayar diunggah dalam 15 menit, lalu diverifikasi panitia dalam 1–2 hari kerja. Pendaftaran tanpa bukti bayar dihapus otomatis.',
'How did payment and verification work?',
'Payment was by QRIS for the exact amount, including a three-digit unique code at the end. The proof was uploaded within 15 minutes, then verified by the committee within 1–2 working days. Registrations without a proof were deleted automatically.'),
('pembayaran','massal-bayar',20,
'Bagaimana pembayaran pendaftaran massal?',
'Lewat transfer bank dalam 2×24 jam sejak batch dikirim, penuh atau dicicil maksimal 5 kali. Setiap bukti transfer diunggah di portal. Pembayaran sudah ditutup; **jangan mentransfer lagi** untuk Jabar Open 2026.',
'How was bulk registration paid?',
'By bank transfer within 2×24 hours of sending the batch, in full or in up to 5 transfers. Every transfer proof was uploaded in the portal. Payment is closed; **please do not transfer any more** for Jabar Open 2026.'),

('dokumen','dokumen-wajib',10,
'Dokumen apa saja yang diminta?',
'- Akte kelahiran dan pas foto (wajib)
- KTP dan ijazah, bila sudah punya
- Kartu BPJS Ketenagakerjaan: opsional saat mendaftar, wajib saat bertanding
- Atlet asing: paspor dan pas foto

Pas foto menghadap ke depan dengan latar polos, bukan swafoto. Dokumen identitas [sudah dihapus](faq.html#data-pribadi) setelah kejuaraan.',
'Which documents were required?',
'- Birth certificate and passport photo (required)
- National ID card and school certificate, if the athlete had them
- BPJS Ketenagakerjaan card: optional at registration, required to compete
- Foreign athletes: passport and passport photo

The photo had to face forward on a plain background, no selfies. Identity documents [have been deleted](faq.html#data-pribadi) after the championship.'),
('dokumen','medis-asuransi',20,
'Apakah panitia menanggung biaya cedera?',
'Panitia menyiapkan tenaga medis dan pertolongan pertama. Biaya perawatan lanjutan menjadi tanggung jawab peserta atau delegasi, karena itu peserta wajib memiliki BPJS atau asuransi.',
'Did the committee cover injury costs?',
'The committee provided medical staff and first aid. Further treatment was the responsibility of the participant or delegation, which is why participants had to have BPJS or insurance.'),

('musik','musik-format',10,
'Bagaimana mengirim dan mengganti musik Ritmik?',
'Satu tautan Google Drive (MP3 atau folder) untuk setiap nomor, dengan akses "Siapa saja yang memiliki link". Musik boleh diganti satu kali per atlet sampai start list kategorinya terbit.',
'How was Rhythmic music submitted and changed?',
'One Google Drive link (MP3 or folder) for each routine, shared with "Anyone with the link". Music could be changed once per athlete until the category''s start list was published.'),

('hari-h','apa-itu-aic',10,
'Apa itu Athlete Identification Card (AIC)?',
'Kartu identitas digital setiap atlet, berisi nomor atlet, pas foto, kategori, jadwal tampil, dan kode QR. AIC dikirim lewat email setelah pendaftaran lunas dan cukup ditunjukkan dari ponsel di venue, tanpa dicetak dan tanpa registrasi ulang.',
'What is the Athlete Identification Card (AIC)?',
'A digital ID card for each athlete with the athlete number, photo, categories, competition slot and a QR code. It was emailed once the registration was paid and only needed to be shown on a phone at the venue, with no printing and no on-site check-in.'),

('juri','daftar-juri',10,
'Bagaimana mendaftar sebagai juri?',
'Juri berbrevet mendaftar daring untuk satu disiplin: Artistik Putra, Artistik Putri, atau Ritmik, dengan identitas, pas foto, kartu BPJS Ketenagakerjaan, dan sertifikat brevet bila ada. Panitia menghubungi juri terpilih lewat WhatsApp.',
'How did judges apply?',
'Licensed judges applied online for one discipline: Men''s Artistic, Women''s Artistic or Rhythmic, with an ID, a passport photo, a BPJS Ketenagakerjaan card and the judging licence if available. The committee contacted selected judges by WhatsApp.')
) as d(category, slug, sort, q_id, a_id, q_en, a_en)
on conflict (slug) do update set category = excluded.category, sort = excluded.sort, q_id = excluded.q_id, a_id = excluded.a_id,
  q_en = excluded.q_en, a_en = excluded.a_en, updated_by = excluded.updated_by, updated_at = now();

-- isinya sudah masuk ke butir lain
update jo.faq_items set status = 'arsip', updated_at = now(), updated_by = 'Claude (atas permintaan Daffa Adjisena)'
 where slug in ('batas-pendaftaran','massal-masa-berlaku','massal-ponsel','massal-tempel-excel','kategori-tidak-muncul','priangan','klub-belum-ada',
  'atlet-asing','batas-15-menit','verifikasi-bayar','pas-foto','bpjs','ganti-musik','aic-kapan','registrasi-ulang');
commit;
