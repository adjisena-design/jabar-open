#!/usr/bin/env python3
"""Rakit beranda gabungan GI Jawa Barat dari halaman lama (jabar-open-2026.html) + blok baru 2027.
Jalankan dari akar repo: python3 tools/hero-2027/merge.py"""
import re, pathlib
R = pathlib.Path(__file__).resolve().parents[2]
old = (R / 'tools/hero-2027/legacy-2026.html').read_text()
v1 = (R / 'tools/hero-2027/v1.html').read_text()

def sec(i):
    m = re.search(r'<section[^>]*\bid="%s"[^>]*>.*?</section>' % i, old, re.S)
    assert m, i
    return m.group(0)

pita = re.search(r'<svg class="pita d".*?</svg>', v1, re.S).group(0).replace('class="pita d"', 'class="h27-pita"')
formasi = re.search(r'<div class="formasi">(<svg.*?</svg>)', v1, re.S).group(1)
formasi = re.sub(r'(<svg[^>]*>)', r'\1<defs><clipPath id="kc"><rect width="100.6" height="100.6"/></clipPath></defs>', formasi, 1).replace('<g transform="translate(', '<g clip-path="url(#kc)" transform="translate(')
ikon = re.findall(r'<li class="rv">(<svg viewBox="0 0 4 4.1".*?</svg>)', v1, re.S)
assert len(ikon) == 3

def star(fill, cls=''):
    arms = ''.join('<rect x="43.87" y="0" width="12.26" height="32" transform="rotate(%d 50 50)"/>' % (k * 45) for k in range(8))
    return '<svg class="%s" viewBox="0 0 100 100" aria-hidden="true" focusable="false"><g fill="%s">%s</g></svg>' % (cls, fill, arms)

SHAPES = {
 'bulat': '<circle cx="50" cy="50" r="31"/>',
 'lengkung': '<path d="M0 100A100 100 0 0 1 100 0V36A64 64 0 0 0 36 100Z"/>',
 'seperempat': '<path d="M0 100V0A100 100 0 0 1 100 100Z"/>',
 'setengah': '<path d="M0 100A50 50 0 0 1 100 100Z"/>',
 'diagonal': '<path d="M0 74.6L74.6 0H100V25.4L25.4 100H0Z"/>',
 'balok': '<rect x="0" y="38" width="100" height="24"/>',
 'bintang': ''.join('<rect x="44.61" y="6" width="10.78" height="28.16" transform="rotate(%d 50 50)"/>' % (k * 45) for k in range(8)),
}
TILES = [('bulat', '#FFE3DB', '#FF5436'), ('lengkung', '#13284A', '#E9C46F'), ('seperempat', '#FF5436', '#FFE3DB'), ('bintang', '#13284A', '#FFFFFF'),
         ('setengah', '#E9C46F', '#13284A'), ('diagonal', '#FFE3DB', '#13284A'), ('balok', '#FF5436', '#13284A')]
GREY = {'#13284A': '#C8CCD3', '#FF5436': '#D9DCE1', '#E9C46F': '#E3E5E9', '#FFE3DB': '#F1F2F4', '#FFFFFF': '#FFFFFF'}
def tile(name, bg, fg):
    def layer(b, f, c): return '<svg class="%s" viewBox="0 0 100 100"><rect width="100" height="100" fill="%s"/><g fill="%s">%s</g></svg>' % (c, b, f, SHAPES[name])
    return '<i class="kp">%s%s</i>' % (layer(GREY[bg], GREY[fg], 'redup'), layer(bg, fg, 'nyala'))
keping = ''.join(tile(*t) for t in TILES)
def deco(name, bg, fg, cls): return '<svg class="deco27 %s" viewBox="0 0 100 100" aria-hidden="true" focusable="false"><rect width="100" height="100" rx="0" fill="%s"/><g fill="%s">%s</g></svg>' % (cls, bg, fg, SHAPES[name])

ARROW = '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M2 8h11M9 4l4 4-4 4"/></svg>'
OUT = '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M4 12L12 4M5.5 4H12v6.5"/></svg>'
DRV = 'https://drive.google.com/drive/folders/'
DAYS = [  # hari, tanggal id, tanggal en, disiplin id, disiplin en, penampilan, nilai, foto, folder
 (1, 'Minggu, 13 Desember', 'Sunday, 13 December', 'Artistik Putri', "Women's Artistic", 252, 1008, 815, '1ZrS1iZfzWGyq2ehlcl8ol5ebe5yr6tUK'),
 (2, 'Senin, 14 Desember', 'Monday, 14 December', 'Artistik Putra dan Putri', "Men's and Women's Artistic", 361, 1522, 443, '1FDoPKLZX_IYBLP_DO2tAHhIWxTgMueqT'),
 (3, 'Selasa, 15 Desember', 'Tuesday, 15 December', 'Artistik Putra dan Putri', "Men's and Women's Artistic", 297, 1236, 406, '1_58MxMt43vnxB2BzSeQTCcf42npWLW0Q'),
 (4, 'Kamis, 17 Desember', 'Thursday, 17 December', 'Ritmik', 'Rhythmic', 97, 279, 746, '1s3XRt2CU1rjlqVFSTEFxDJWVK9fCKb5P'),
 (5, 'Jumat, 18 Desember', 'Friday, 18 December', 'Ritmik', 'Rhythmic', 64, 186, 421, '14U5VeIc8BnYSBbhRZiEheu9zyj2PyQv5'),
 (6, 'Minggu, 20 Desember', 'Sunday, 20 December', 'Aerobik', 'Aerobic', 52, 52, 2005, '1BKYJ3EwSatIz1eI-0-lizTt9rmr8rFPz'),
]
idn = lambda n: f'{n:,}'.replace(',', '.')
enn = lambda n: f'{n:,}'
tabs = ''.join('<button type="button" role="tab" id="mt%d" aria-controls="mp%d" aria-selected="%s" tabindex="%d"><small data-en="Day">Hari</small><b>%d</b></button>' % (d[0], d[0], 'true' if d[0] == 1 else 'false', 0 if d[0] == 1 else -1, d[0]) for d in DAYS)
panels = ''
for h, tid, ten, did, den, pn, nl, ft, fo in DAYS:
    lz = '' if h == 1 else ' loading="lazy"'
    panels += f'''
      <article class="mp{' on' if h == 1 else ''}" id="mp{h}" role="tabpanel" aria-labelledby="mt{h}"{'' if h == 1 else ' hidden'}>
        <div class="mp-foto">
          <figure class="f-a"><img src="assets/img/gi/momen/h{h}a.webp" alt="" width="880" height="1100"{lz}></figure>
          <figure class="f-b"><img src="assets/img/gi/momen/h{h}b.webp" alt="" width="760" height="570"{lz}></figure>
          <figure class="f-c"><img src="assets/img/gi/momen/h{h}c.webp" alt="" width="760" height="570"{lz}></figure>
        </div>
        <div class="mp-teks">
          <p class="mp-tgl" data-en="{ten} 2026">{tid} 2026</p>
          <h3 class="mp-jdl"><b data-en="Day {h}">Hari {h}</b> <span data-en="{den}">{did}</span></h3>
          <dl class="mp-angka">
            <div><dd data-n="{pn}">{idn(pn)}</dd><dt data-en="scored performances">penampilan dinilai</dt></div>
            <div><dd data-n="{nl}">{idn(nl)}</dd><dt data-en="verified scores">nilai terverifikasi</dt></div>
            <div><dd data-n="{ft}">{idn(ft)}</dd><dt data-en="official photos">foto resmi</dt></div>
          </dl>
          <a class="btn btn-primary" href="{DRV}{fo}" target="_blank" rel="noopener"><span data-en="Open Day {h} photos">Buka foto Hari {h}</span>{OUT}</a>
        </div>
      </article>'''

def door(href, t, ten, d, den, cls=''):
    return f'<a class="pintu-k rv {cls}" href="{href}"><h3 data-en="{ten}">{t}</h3><p data-en="{den}">{d}</p><span class="pn" aria-hidden="true">{ARROW}</span></a>'

# ---------- potongan lama yang disesuaikan ----------
kontak = sec('kontak')
kontak = re.sub(r'\s*<p class="jury-cta rv">.*?</p>', '', kontak, flags=re.S)
kontak = kontak.replace('<small data-i18n="k_mail_t">Pendaftaran dan pembayaran</small>', '<small data-en="Jabar Open email">Email Jabar Open</small>')
kontak = kontak.replace('<p data-i18n="k_mail_d">Sertakan kode pendaftaran (JO26-…) agar cepat ditangani.</p>', '<p data-en="Results, certificates, photos or partnership: write to us here.">Hasil, sertifikat, foto, atau kemitraan: tulis ke sini.</p>')
assert 'Email Jabar Open' in kontak and 'tulis ke sini' in kontak
kontak = kontak.replace('    <details class="more wa rv">', '''    <div class="alamat rv">
      <span class="al-ik" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M12 21s7-6.2 7-11.5A7 7 0 0 0 5 9.500C5 14.800 12 21 12 21z"/><circle cx="12" cy="9.500" r="2.500"/></svg></span>
      <span><small data-en="Secretariat">Sekretariat</small><b>Gimnastik Indonesia (GI) Jawa Barat</b><span>Jl. Tera No. 24, Bandung</span></span>
      <a class="btn btn-ghost" href="https://www.google.com/maps/search/?api=1&amp;query=Jl.+Tera+No.+24+Bandung" target="_blank" rel="noopener"><span data-i18n="ft_map">Lihat di peta</span>''' + OUT + '''</a>
    </div>
    <details class="more wa rv">''')
juri = '<p class="jury-cta"><span data-i18n="k_jury">Juri berbrevet dan ingin bertugas di Jabar Open 2026?</span> <a href="juri.html" data-i18n="k_jury_cta">Daftar sebagai juri</a></p>'
arsip = [sec('penutupan').replace(' data-until="2026-12-01T00:00:00+07:00"', ''), sec('tutorial'), sec('info'), sec('jadwal'), sec('biaya')]
assert 'data-until' not in arsip[0]
mitra = sec('mitra')

head = f'''<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Gimnastik Indonesia (GI) Jawa Barat · Rumah gimnastik Jawa Barat</title>
<meta name="description" content="Situs resmi Gimnastik Indonesia (GI) Jawa Barat: hasil, sertifikat, foto, dan arsip Jabar Open 2026, serta kabar gimnastik artistik, ritmik, dan aerobik di Jawa Barat.">
<meta property="og:title" content="Gimnastik Indonesia (GI) Jawa Barat">
<meta property="og:description" content="Gimnastik Jawa Barat, terus bergerak. Hasil, foto, dan arsip Jabar Open 2026.">
<meta property="og:image" content="https://gimnastikjabaropen2026.com/assets/img/og.jpg">
<meta property="og:type" content="website">
<meta name="theme-color" content="#ffffff">
<link rel="icon" href="assets/img/favicon.png">
<link rel="apple-touch-icon" href="assets/img/apple-touch-icon.png">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Hanken+Grotesk:wght@100..900&display=swap" rel="stylesheet">
<link rel="preload" as="image" href="assets/img/gi/hero-2027.webp" media="(min-aspect-ratio:1/1)">
<link rel="preload" as="image" href="assets/img/gi/hero-2027-hp.webp" media="(max-aspect-ratio:1/1)">
<link rel="stylesheet" href="assets/css/landing.css?v=2412t">
<link rel="stylesheet" href="assets/css/faq.css?v=1512b">
<link rel="stylesheet" href="assets/css/gi-2027.css?v=3112b">
<script>document.documentElement.classList.add('js')</script>
</head>
<body class="gi27">
<a class="sr-only" href="#main">Lewati ke konten</a>

<header class="nav" id="nav">
  <div class="nav-in">
    <a class="brand" href="#top" aria-label="Gimnastik Indonesia Jawa Barat, ke atas">
      <img class="gi" src="assets/img/brand/gi-jabar.webp" alt="Gimnastik Indonesia Jawa Barat" width="520" height="248">
    </a>
    <ul class="nav-links" id="nav-links">
      <li><a href="#jabar-open">Jabar Open 2026</a></li>
      <li><a href="#momen" data-en="Moments">Momen</a></li>
      <li><a href="#terima-kasih" data-en="Thank you">Terima kasih</a></li>
      <li data-faq-nav hidden><a href="#faq" data-i18n="n_faq">FAQ</a></li>
      <li><a href="#mitra" data-i18n="n_partner">Mitra</a></li>
      <li><a href="#kontak" data-i18n="n_contact">Kontak</a></li>
      <li class="m-only"><a href="hasil.html" data-i18n="n_results">Hasil</a></li>
    </ul>
    <div class="nav-right">
      <span class="lang-sw" role="group" aria-label="Bahasa / Language"><button type="button" data-lang="id" aria-pressed="true">ID</button><button type="button" data-lang="en" aria-pressed="false">EN</button></span>
      <a href="hasil.html" class="btn btn-primary nav-hasil" data-i18n="n_results">Hasil</a>
      <button class="burger" type="button" aria-expanded="false" aria-controls="nav-links" aria-label="Menu"><span></span></button>
    </div>
  </div>
</header>

<main id="main">
'''

hero = f'''
<!-- ============ PEMBUKA: video dalam panggung membulat ============ -->
<section class="h27" id="top">
  <div class="h27-stage">
    <div class="h27-media" aria-hidden="true">
      <picture><source media="(max-aspect-ratio:1/1)" srcset="assets/img/gi/hero-2027-hp.webp"><img src="assets/img/gi/hero-2027.webp" alt="" width="1600" height="900" fetchpriority="high"></picture>
      <video id="hv" muted loop playsinline preload="none" tabindex="-1"></video>
      <div class="h27-veil"></div>
    </div>
    {pita}
    <div class="h27-in">
      <p class="h27-kick"><i></i><span data-en="Gimnastik Indonesia (GI) West Java">Gimnastik Indonesia (GI) Jawa Barat</span></p>
      <h1 class="h27-title"><b data-en="West Java gymnastics,">Gimnastik Jawa Barat,</b> <span data-en="always in motion.">terus bergerak.</span></h1>
      <p class="h27-lead" data-en="A home for the athletes, coaches, clubs and judges who grow this sport in West Java.">Rumah bagi atlet, pelatih, klub, dan juri yang menumbuhkan gimnastik di Jawa Barat.</p>
      <div class="btns"><a class="btn btn-ro" href="#jabar-open"><span>Jabar Open 2026</span>{ARROW}</a><a class="btn btn-ghost" href="#momen" data-en="Six days, one story">Enam hari, satu cerita</a></div>
    </div>
    <button class="jeda" id="jeda" type="button" hidden aria-label="Jeda video"><svg viewBox="0 0 24 24" aria-hidden="true"><path class="p1" d="M7 5h3.6v14H7zM13.400 5H17v14h-3.600z"/><path class="p2" d="M8 5l11 7-11 7z"/></svg></button>
  </div>
  <div class="keping" id="keping" aria-hidden="true">{keping}</div>
</section>
'''

disiplin = f'''
<!-- ============ DISIPLIN ============ -->
<section class="sec dis27" id="disiplin">
  {deco('lengkung', '#FFE3DB', '#FF5436', 'dk1 float')}
  <div class="wrap">
    <div class="sec-head rv">
      <div>
        <p class="eyebrow" data-en="What we nurture">Yang kami bina</p>
        <h2 class="h2"><span data-en="Three disciplines,">Tiga disiplin,</span> <em data-en="one family.">satu keluarga.</em></h2>
      </div>
      <p class="lead" data-en="Each has its own apparatus and rules; all three start from the same basics.">Masing-masing punya alat dan aturannya sendiri; ketiganya berangkat dari dasar yang sama.</p>
    </div>
    <ul class="dis">
      <li class="rv" tabindex="0">{ikon[0]}<h3 data-en="Artistic">Artistik</h3><p data-en="Strength and control on floor, vault, bars and beam. Men and women compete on different apparatus.">Kekuatan dan kendali di lantai, meja lompat, palang, dan balok. Putra dan putri memakai alat yang berbeda.</p></li>
      <li class="rv d1" tabindex="0">{ikon[1]}<h3 data-en="Rhythmic">Ritmik</h3><p data-en="Movement and music in one routine, with ribbon, hoop, ball, clubs or rope.">Gerak dan musik dalam satu rangkaian, dengan pita, simpai, bola, gada, atau tali.</p></li>
      <li class="rv d2" tabindex="0">{ikon[2]}<h3 data-en="Aerobic">Aerobik</h3><p data-en="Fast, precise and energetic, performed alone or as a team to an upbeat rhythm.">Cepat, tepat, dan bertenaga, dibawakan sendiri atau bersama tim mengikuti irama.</p></li>
    </ul>
  </div>
</section>
'''

hub = f'''
<!-- ============ JABAR OPEN 2026: pintu ke semua layanan ============ -->
<section class="sec mist jo27" id="jabar-open">
  {star('#E9C46F', 'deco27 dk2 spin27')}
  <div class="wrap">
    <div class="jo-head rv">
      <div>
        <p class="eyebrow" data-en="The championship">Kejuaraan</p>
        <h2 class="h2">Jabar Open 2026, <em data-en="all in one place.">semua di satu tempat.</em></h2>
        <p class="lead" data-en="Held at Gymnasium Arcamanik, Bandung, on 12–20 December 2026. Results, cards and certificates stay open here.">Berlangsung di Gymnasium Arcamanik, Bandung, 12–20 Desember 2026. Hasil, kartu, dan sertifikat tetap terbuka di sini.</p>
      </div>
      <img class="jo-logo float" src="assets/img/brand/jabar-open.webp" alt="Jabar Open" width="360" height="246" loading="lazy">
    </div>
    <dl class="angka rv">
      <div><dd data-n="1134">1.134</dd><dt data-en="athletes">atlet</dt></div>
      <div><dd data-n="14">14</dd><dt data-en="provinces">provinsi</dt></div>
      <div><dd data-n="6">6</dd><dt data-en="competition days">hari pertandingan</dt></div>
      <div><dd data-n="4800" data-pre="±">±4.800</dd><dt data-en="official photos">foto resmi</dt></div>
    </dl>
    <div class="pintu">
      {door('hasil.html', 'Hasil dan medali', 'Results and medals', 'Nilai dan peringkat per kategori, klub, dan kota.', 'Scores and rankings by category, club and city.', 'besar')}
      {door('hasil.html#kartu', 'Kartu prestasi', 'Achievement card', 'Cari nama atlet, lalu bagikan.', 'Find a name, then share it.', 'd1')}
      {door('#momen', 'Foto resmi', 'Official photos', 'Enam hari, tersusun per hari.', 'Six days, sorted by day.', 'd2')}
      {door('#terima-kasih', 'THANK YOU', 'THANK YOU', '1.134 nama dalam satu karya.', '1,134 names in one artwork.', 'd1')}
      {door('verifikasi.html', 'Verifikasi sertifikat', 'Certificate check', 'Cek keaslian lewat kodenya.', 'Check a certificate by its code.', 'd2')}
      {door('status.html', 'Status pendaftaran', 'Registration status', 'Lihat kembali data pendaftaranmu.', 'Look up your registration again.', 'd3')}
    </div>
  </div>
</section>
'''

momen = f'''
<!-- ============ MOMEN: enam hari, satu cerita (menggantikan galeri lama dan halaman Dokumentasi) ============ -->
<section class="sec momen" id="momen">
  <span id="kenangan"></span><span id="dokumentasi"></span>
  {deco('seperempat', '#13284A', '#E9C46F', 'dk3 float')}
  <div class="wrap">
    <div class="sec-head rv">
      <div>
        <p class="eyebrow" data-i18n="mem_eyebrow">Dari arena</p>
        <h2 class="h2"><span data-en="The moments that">Momen yang</span> <em data-en="brought us here.">membawa kita ke sini.</em></h2>
      </div>
      <p class="lead" data-en="Six days, one story. Pick a day: the photos, the discipline and the numbers change with it.">Enam hari, satu cerita. Pilih harinya: foto, disiplin, dan angkanya ikut berganti.</p>
    </div>
    <div class="m-tabs rv" role="tablist" aria-label="Hari pertandingan" id="m-tabs"><span class="m-pil" aria-hidden="true"></span>{tabs}</div>
    <div class="m-panels rv" id="m-panels">{panels}
    </div>
    <div class="m-kaki rv">
      <a class="btn btn-ghost" href="{DRV}1ongIx0DxuW69U7-p3AZ7FGPzO-t_r8qb" target="_blank" rel="noopener"><span data-en="Open all photos">Buka semua foto</span>{OUT}</a>
      <details class="more m-tips">
        <summary><span data-en="A quick way to find your photo">Cara cepat menemukan fotomu</span><i class="tog" aria-hidden="true"></i></summary>
        <ol>
          <li><span data-en="Check your athlete's day and session in the">Cek hari dan sesi atletmu di</span> <a href="startlist.html" data-en="competition schedule">jadwal pertandingan</a>.</li>
          <li data-en="Pick that day above, then open its photo folder.">Pilih hari itu di atas, lalu buka folder fotonya.</li>
          <li data-en="Click a photo, then choose Download at the top right of Google Drive.">Klik foto, lalu pilih Unduh di pojok kanan atas Google Drive.</li>
        </ol>
      </details>
    </div>
  </div>
</section>
'''

tk = f'''
<!-- ============ TERIMA KASIH (dahulu halaman terima-kasih/) ============ -->
<section class="sec tk" id="terima-kasih">
  <div class="wrap">
    <div class="tk-box rv">
      <span class="tk-dots" aria-hidden="true"></span>
      {star('#FF5436', 'tk-star spin27')}
      <div class="tk-main">
        <p class="eyebrow" data-en="Thank you">Terima kasih</p>
        <h2 class="h2"><span data-en="1,134 athletes,">1.134 atlet,</span> <em data-en="one Jabar Open.">satu Jabar Open.</em></h2>
        <p class="lead"><span data-en="Every Jabar Open 2026 athlete's name is inside the letters">Setiap nama atlet Jabar Open 2026 ada di dalam huruf</span> <b>THANK YOU</b>. <span data-en="Find your name, then save your thank-you card for Instagram Stories.">Cari namamu, lalu simpan kartu terima kasihmu untuk Cerita Instagram.</span></p>
        <div class="find" role="search">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.500-3.500"/></svg>
          <input id="q" type="search" placeholder="Ketik nama atlet" data-en-ph="Type an athlete's name" autocomplete="off" enterkeyhint="search" aria-label="Cari nama atlet">
        </div>
        <ul class="res" id="res" aria-live="polite"></ul>
        <p class="empty" id="emp" hidden data-en="Name not found yet. Try the first name or the last name only.">Nama belum ditemukan. Coba ketik nama depan atau nama belakang saja.</p>
      </div>
      <div class="peek">
        <img class="zoomable" data-k="1" src="assets/img/terima-kasih/slide_02_T.webp?v=q" alt="Slide huruf T" width="540" height="720" loading="lazy">
        <img class="zoomable" data-k="0" src="assets/img/terima-kasih/slide_01_cover.webp?v=q" alt="Sampul THANK YOU" width="540" height="720" loading="lazy">
      </div>
    </div>
    <details class="more tk-semua">
      <summary><span data-en="All names, by letter">Semua nama, per huruf</span><small data-en="A to Z, eight letters">A sampai Z, delapan huruf</small><i class="tog" aria-hidden="true"></i></summary>
      <div class="letters" id="letters"></div>
    </details>
  </div>
</section>
'''

dua = f'''
<!-- ============ 2027 ============ -->
<section class="sec dua27" id="2027">
  <div class="wrap dua-in">
    <div class="rv">
      <p class="eyebrow" data-en="What comes next">Selanjutnya</p>
      <h2 class="h2"><span data-en="2026 was only">2026 baru</span> <em data-en="the warm-up.">pemanasan.</em></h2>
      <p class="baris"><span data-en="More">Lebih banyak</span> <b data-en="stages.">panggung.</b><br><span data-en="More">Lebih banyak</span> <b data-en="prizes.">hadiah.</b><br><span data-en="More">Lebih banyak</span> <b data-en="meaning.">arti.</b></p>
      <a class="btn btn-ro" href="https://www.instagram.com/gimnastikjabar/" target="_blank" rel="noopener"><span data-en="Follow the news on Instagram">Ikuti kabarnya di Instagram</span>{OUT}</a>
    </div>
    <div class="formasi rv d1" aria-hidden="true">{formasi}</div>
  </div>
</section>
'''

arsip_html = f'''
<!-- ============ ARSIP JABAR OPEN 2026: bagian yang sudah tidak berlaku, disimpan utuh ============ -->
<section class="arsip" id="arsip">
  <div class="wrap">
    <details class="arsip-d" id="arsip-d">
      <summary>
        <span class="ar-ik" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M4 7h16v12a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7zM3 4h18v3H3zM10 11h4"/></svg></span>
        <span class="ar-tx"><b data-en="Jabar Open 2026 archive">Arsip Jabar Open 2026</b><small data-en="Registration, fees, agenda and earlier notices. No longer in effect; kept in full for accountability.">Pendaftaran, biaya, agenda, dan pengumuman lama. Sudah tidak berlaku; disimpan utuh untuk pertanggungjawaban.</small></span>
        <i class="tog" aria-hidden="true"></i>
      </summary>
      <div class="arsip-isi">
        <p class="ar-cap"><b data-en="Archive">Arsip</b> <span data-en="This is how these sections looked during the championship. Dates, prices and forms below are closed.">Beginilah bagian-bagian ini tampil selama kejuaraan. Tanggal, harga, dan formulir di bawah sudah ditutup.</span></p>
        {chr(10).join(arsip)}
        <div class="ar-juri">{juri}</div>
      </div>
    </details>
  </div>
</section>
'''

footer = f'''
</main>

<footer class="footer">
  <div class="footer-in">
    <p class="f-bye"><span data-i18n="cl_t1">Sampai jumpa di</span> <em>2027.</em>{star('#FF5436', 'f-star')}</p>
    <div class="f-brand">
      <div class="logos">
        <img class="kg" src="assets/img/logo-koni-gi.png?v=2" alt="KONI Jawa Barat dan Gimnastik Indonesia Jawa Barat" width="773" height="240" loading="lazy">
        <img class="jo" src="assets/img/brand/jabar-open.webp" alt="Jabar Open" width="360" height="246" loading="lazy">
      </div>
      <p data-en="The official site of Gimnastik Indonesia (GI) West Java, organiser of Jabar Open.">Situs resmi Gimnastik Indonesia (GI) Jawa Barat, penyelenggara Jabar Open.</p>
    </div>
    <div class="f-addr">
      <h4 data-i18n="ft_sec">Sekretariat</h4>
      <address><b>Gimnastik Indonesia (GI) Jawa Barat</b><br>Jl. Tera No. 24, Bandung</address>
      <a class="f-map" href="https://www.google.com/maps/search/?api=1&amp;query=Jl.+Tera+No.+24+Bandung" target="_blank" rel="noopener"><span data-i18n="ft_map">Lihat di peta</span> {OUT}</a>
      <p class="f-mail"><a href="mailto:jabaropen2026@gmail.com">jabaropen2026@gmail.com</a></p>
    </div>
    <div class="f-links">
      <h4 data-i18n="ft_links">Tautan</h4>
      <ul>
        <li><a href="hasil.html" data-i18n="n_results">Hasil</a></li>
        <li><a href="verifikasi.html" data-i18n="n_verify">Verifikasi sertifikat</a></li>
        <li><a href="status.html" data-i18n="n_status">Cek status</a></li>
        <li><a href="startlist.html" data-i18n="n_startlist">Jadwal</a></li>
        <li data-athletes-nav hidden><a href="atlet.html" data-i18n="n_athletes">Atlet</a></li>
        <li data-faq-nav hidden><a href="faq.html">FAQ</a></li>
        <li class="d-only"><a href="venue.html" data-i18n="n_venue_ft">Model 3D venue</a></li>
        <li><a href="#mitra" data-i18n="ft_partner">Kemitraan &amp; sponsor</a></li>
        <li><a href="#arsip" data-en="2026 archive">Arsip 2026</a></li>
      </ul>
    </div>
  </div>
  <div class="footer-bottom">
    <span>© 2027 Gimnastik Indonesia (GI) Jawa Barat</span>
    <span data-i18n="ft_credit">Dibangun dan dikelola oleh Daffa Adjisena, M.B.A.</span>
    <a class="f-console" href="panitia/"><svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><rect x="3" y="7" width="10" height="7" rx="1.500"/><path d="M5.500 7V5a2.500 2.500 0 0 1 5 0v2"/></svg><span data-i18n="ft_console">Konsol panitia</span></a>
  </div>
</footer>

<dialog class="lb" id="lb" aria-label="Slide ukuran penuh">
  <div class="bar"><b id="lbt">THANK YOU</b><span class="lb-r"><a class="dl" id="lbd" download data-en="Download">Unduh</a><button class="x" type="button" id="lbx" aria-label="Tutup">×</button></span></div>
  <div class="stage" id="lbs"><img id="lbi" alt=""></div>
  <button class="lbnav prev" type="button" id="lbp" aria-label="Slide sebelumnya">‹</button>
  <button class="lbnav next" type="button" id="lbn" aria-label="Slide berikutnya">›</button>
</dialog>
<dialog class="tk-card" id="dlg" aria-labelledby="dt">
  <div class="tk-in">
    <div class="hd"><h3 id="dt" data-en="Thank-you card">Kartu terima kasih</h3><button class="x" type="button" id="xx" aria-label="Tutup">×</button></div>
    <canvas id="cv" width="1080" height="1920" aria-label="Pratinjau kartu terima kasih"></canvas>
    <div class="acts"><button class="tk-pri" type="button" id="save" data-en="Save image">Simpan gambar</button><button class="tk-sec" type="button" id="share" data-en="Share">Bagikan</button></div>
    <p class="note"><span data-en="Post it to Instagram Stories and tag">Unggah ke Cerita Instagram dan tandai</span> <b>@gimnastikjabar</b>. <span data-en="The image is made on your phone; nothing is uploaded to the site.">Gambar dibuat di ponselmu, tidak ada yang diunggah ke situs.</span></p>
  </div>
</dialog>

<script src="assets/js/config.js"></script>
<script src="assets/js/faq-widget.js?v=1512b"></script>
<script src="assets/js/landing.js?v=2412c"></script>
<script src="assets/js/ticker.js?v=1511b"></script>
<script src="assets/js/gi-2027.js?v=3112b"></script>
</body>
</html>
'''

html = head + hero + disiplin + hub + '\n' + sec('pengumuman-sertifikat') + '\n' + momen + tk + '\n' + sec('tentang') + '\n' + dua + '\n' + sec('faq') + '\n' + mitra + '\n' + kontak + '\n' + arsip_html + footer
(R / 'index.html').write_text(html)
print('index.html', len(html))
