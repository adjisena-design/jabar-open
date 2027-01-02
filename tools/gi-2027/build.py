#!/usr/bin/env python3
"""Rakit beranda Gimnastik Indonesia (GI) Jawa Barat (index.html).
Jalankan dari akar repo: python3 tools/gi-2027/build.py
Bagian FAQ, pengumuman sertifikat, "Mengapa kita bertanding", dan formulir mitra diambil dari
legacy-2026.html (beranda Jabar Open 2026) lalu disesuaikan; sisanya ditulis di sini."""
import re, json, pathlib, html as H
R = pathlib.Path(__file__).resolve().parents[2]
T = pathlib.Path(__file__).resolve().parent
old = (T / 'legacy-2026.html').read_text()
PETA = json.loads((T / 'peta.json').read_text())

EMAIL = 'info@gimnastikjabar.or.id'   # ganti ke info@gimnastikjabar.or.id setelah kotak suratnya aktif
MAPS = 'https://www.google.com/maps/search/?api=1&amp;query=Jl.+Tera+No.+24+Bandung'
IG = 'https://www.instagram.com/gimnastikjabar/'
DRV = 'https://drive.google.com/drive/folders/'

def sec(i):
    m = re.search(r'<section[^>]*\bid="%s"[^>]*>.*?</section>' % i, old, re.S)
    assert m, i
    return m.group(0)
def e(s): return H.escape(s, quote=True)
def t(idn, en, tag='span', cls=''):
    return '<%s%s data-en="%s">%s</%s>' % (tag, ' class="%s"' % cls if cls else '', e(en), idn, tag)

# ---------- elemen Identitas Visual 2027 ----------
def star(fill='#FF5436', cls=''):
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
# makna tiap bentuk (pedoman "Makna Elemen dan Ikon Gerak 2027")
MAKNA = [('bulat', 'salto', 'somersault'), ('lengkung', 'kayang', 'bridge'), ('seperempat', 'ayunan', 'swing'), ('setengah', 'lompatan', 'leap'),
         ('diagonal', 'split', 'split'), ('balok', 'keseimbangan', 'balance'), ('bintang', 'tampil', 'perform')]
WARNA = [('#FFE3DB', '#FF5436'), ('#13284A', '#FFFFFF'), ('#FF5436', '#FFFFFF'), ('#FFE3DB', '#13284A'), ('#13284A', '#E9C46F'), ('#FF5436', '#13284A'), ('#13284A', '#FF5436')]
GREY = {'#13284A': '#C8CCD3', '#FF5436': '#D9DCE1', '#E9C46F': '#E3E5E9', '#FFE3DB': '#F1F2F4', '#FFFFFF': '#FFFFFF'}
def tile(name, bg, fg, cls='kp'):
    def layer(b, f, c): return '<svg class="%s" viewBox="0 0 100 100"><rect width="100" height="100" fill="%s"/><g fill="%s">%s</g></svg>' % (c, b, f, SHAPES[name])
    return '<i class="%s">%s%s</i>' % (cls, layer(GREY[bg], GREY[fg], 'redup'), layer(bg, fg, 'nyala'))
def tile1(name, bg, fg, cls='kp1'):
    return '<svg class="%s" viewBox="0 0 100 100" aria-hidden="true" focusable="false"><rect width="100" height="100" fill="%s"/><g fill="%s">%s</g></svg>' % (cls, bg, fg, SHAPES[name])
def band():
    out = ''
    for rep in range(2):
        for k, (n, idn, en) in enumerate(MAKNA):
            bg, fg = WARNA[(k + rep * 3) % 7]
            out += '<span class="pk">%s%s</span>' % (tile(n, bg, fg), t(idn, en, 'b'))
    return out
IKON = {  # kotak 4 x 4,1; garis .52; hanya kepala yang merah-oranye
 'artistik': '<g fill="none" stroke="currentColor" stroke-width=".52"><path d="M.75 .5L2 1.55L3.25 .5"/><path d="M2 1.45V3.2"/><path d="M2 2.45L3.7 2.05"/><path d="M.2 3.46H3.8"/></g><circle class="kepala" cx="2" cy="0.62" r=".42" fill="#FF5436"/>',
 'ritmik': '<g fill="none" stroke="currentColor" stroke-width=".52"><path d="M1.4 1.45V3.8"/><path d="M1.4 1.95H2.3"/><path d="M1.5 2.55L.2 3.7"/><path d="M3.65 1.95A.68 .68 0 1 1 2.29 1.95A.68 .68 0 1 1 3.65 1.95Z"/></g><circle class="kepala" cx="1.4" cy="0.75" r=".42" fill="#FF5436"/>',
 'aerobik': '<g fill="none" stroke="currentColor" stroke-width=".52"><path d="M.55 .65V1.6H3.45V.65"/><path d="M2 1.6V2.6"/><path d="M.75 3.85L2 2.45L3.35 2.75V3.85"/></g><circle class="kepala" cx="2" cy="0.75" r=".42" fill="#FF5436"/>',
}
def ikon(n, cls='ik'): return '<svg class="%s" viewBox="-.1 0 4.2 4.1" aria-hidden="true" focusable="false">%s</svg>' % (cls, IKON[n])

ARROW = '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M2 8h11M9 4l4 4-4 4"/></svg>'
OUT = '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M4 12L12 4M5.5 4H12v6.5"/></svg>'
_AST = '<svg class="ast" viewBox="0 0 16 16" aria-hidden="true"><path d="M8 1.6v12.8M2.5 4.8l11 6.4M13.5 4.8l-11 6.4" fill="none" stroke="currentColor" stroke-width="2.7" stroke-linecap="round"/></svg>'
# tanda Jabar Open 2026: asterisk oranye dan logo kecil, tanpa keterangan
AST = '<span class="jo-t" role="img" aria-label="Jabar Open 2026">' + _AST + '<img class="jt-w" src="assets/img/brand/jabar-open.webp" alt="" width="360" height="246" loading="lazy"><img class="jt-p" src="assets/img/brand/jabar-open-white.webp" alt="" width="600" height="409" loading="lazy"></span>'
def chip(svg=ARROW): return '<i class="cp" aria-hidden="true">%s</i>' % svg

# ---------- menu seragam (1 Jan 2027): satu sumber untuk beranda, berita, dan halaman lain ----------
# (kunci, tujuan, Indonesia, Inggris). Tujuan yang diawali # adalah bagian beranda.
# urutan butir mengikuti urutan bagian di beranda, supaya pil menu selalu bergerak searah saat halaman digulir
MENU_KIRI = [('beranda', '#top', 'Beranda', 'Home'), ('disiplin', '#disiplin', 'Disiplin', 'Disciplines')]
MENU_JO = [('kilas', '#jabar-open', 'Kilas balik', 'Looking back'), ('hasil', 'hasil.html', 'Hasil', 'Results'),
           ('kartu', 'hasil.html#kartu', 'Kartu Prestasi', 'Achievement card'), ('atlet', 'atlet.html', 'Atlet', 'Athletes'),
           ('verifikasi', 'verifikasi.html', 'Verifikasi sertifikat', 'Certificate check'), ('momen', '#momen', 'Momen', 'Moments'),
           ('arsip', '#arsip', 'Kategori dan biaya 2026', '2026 categories and fees'), ('faq', 'faq.html', 'FAQ', 'FAQ')]
MENU_KANAN = [('berita', 'berita/', 'Berita', 'News'), ('mitra', '#mitra', 'Mitra', 'Partners'), ('kontak', '#kontak', 'Kontak', 'Contact')]
NAV_V = "0102k"
# ikon umum untuk tiap butir laci Jabar Open 2026 (garis, 24x24)
NAV_IK = {
    'kilas': '<path d="M3 12a9 9 0 1 0 3-6.7L3 8"/><path d="M3 3v5h5"/><path d="M12 7v5l3.5 2"/>',
    'hasil': '<path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0z"/><path d="M7 6H4v1a3 3 0 0 0 3 3M17 6h3v1a3 3 0 0 1-3 3"/>',
    'kartu': '<rect x="2.5" y="5" width="19" height="14" rx="2.5"/><circle cx="8.5" cy="10.5" r="2"/><path d="M5.5 15.8c.6-1.4 1.7-1.9 3-1.9s2.4.5 3 1.9M14.5 10h4M14.5 14h3"/>',
    'atlet': '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-3.9 3.6-6 8-6s8 2.1 8 6"/>',
    'verifikasi': '<path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5M9 14.5l2 2 4-4"/>',
    'momen': '<path d="M4 8h3l2-3h6l2 3h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z"/><circle cx="12" cy="13" r="3.5"/>',
    'arsip': '<path d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z"/><path d="M7.5 7.5h.01"/>',
    'faq': '<circle cx="12" cy="12" r="9"/><path d="M9.6 9.4a2.5 2.5 0 1 1 3.6 2.3c-.8.4-1.2 1-1.2 1.8M12 17h.01"/>',
}

def nav_html(mode, aktif=''):
    """mode: 'beranda' (tautan bagian tetap #...), 'berita' (satu folder lebih dalam), 'js' (awalan %B% diisi saat halaman dibuka)."""
    B = {'beranda': '', 'berita': '../', 'js': '%B%'}[mode]
    def ke(h):
        if h.startswith('#'):
            return h if mode == 'beranda' else B + 'index.html' + ('' if h == '#top' else h)
        return B + h
    def cur(k): return ' aria-current="page"' if k == aktif else ''
    def a(k, h, idn, en, cls='nv-a'):
        return '<a class="%s" data-k="%s" href="%s"%s%s>%s</a>' % (cls, k, ke(h), cur(k), '' if idn == en else ' data-en="%s"' % e(en), idn)
    def d(k, h, idn, en):
        ik = '<svg class="nv-i" viewBox="0 0 24 24" aria-hidden="true" focusable="false" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">%s</svg>' % NAV_IK[k]
        return '<a class="nv-d" data-k="%s" href="%s"%s>%s<span%s>%s</span></a>' % (k, ke(h), cur(k), ik, '' if idn == en else ' data-en="%s"' % e(en), idn)
    tanda = ('<span class="nv-jt" aria-hidden="true">' + _AST.replace(' class="ast"', '')
             + '<img class="w" src="%sassets/img/brand/jabar-open.webp" alt="" width="360" height="246"><img class="p" src="%sassets/img/brand/jabar-open-white.webp" alt="" width="600" height="409"></span>' % (B, B))
    laci = ('<div class="nv-grp"><button class="nv-a nv-t" type="button" aria-expanded="false" aria-controls="nv-jo"><span>Jabar Open 2026</span>' + tanda
            + '<svg class="nv-c" viewBox="0 0 12 12" aria-hidden="true"><path d="M2 4.2l4 4 4-4" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg></button>'
            + '<div class="nv-drop" id="nv-jo"><div class="nv-drop-in">' + ''.join(d(*m) for m in MENU_JO) + '</div></div></div>')
    return ('<header class="nv" id="nav"><div class="nv-in">'
            + '<a class="nv-logo" href="%s" aria-label="Gimnastik Indonesia Jawa Barat"><img src="%sassets/img/brand/gi-jabar.webp" alt="Gimnastik Indonesia Jawa Barat" width="520" height="248"></a>' % (ke('#top'), B)
            + '<nav class="nv-menu" id="nav-links" aria-label="Menu utama">' + ''.join(a(*m) for m in MENU_KIRI) + laci + ''.join(a(*m) for m in MENU_KANAN) + '</nav>'
            + '<div class="nv-right"><span class="lang-sw" role="group" aria-label="Bahasa / Language"><button type="button" data-lang="id" aria-pressed="true">ID</button><button type="button" data-lang="en" aria-pressed="false">EN</button></span>'
            + '<button class="burger" type="button" aria-expanded="false" aria-controls="nav-links" aria-label="Menu"><span></span></button></div>'
            + '</div></header>')

def tulis_nav_js():
    src = (pathlib.Path(__file__).parent / 'nav.js').read_text(encoding='utf-8')
    open('assets/js/gi-nav.js', 'w', encoding='utf-8').write(src.replace('__HTML__', json.dumps(nav_html('js'), ensure_ascii=False)))

# ---------- data Jabar Open 2026 (basis data, 31 Des 2026) ----------
DISC = [  # kode, nama id, nama en, atlet, kategori
 ('WAG', 'Artistik Putri', "Women's Artistic", 857, 15), ('MAG', 'Artistik Putra', "Men's Artistic", 66, 8),
 ('RG', 'Ritmik', 'Rhythmic', 161, 15), ('AER', 'Aerobik', 'Aerobic', 50, 10)]
KAT = {
 'WAG': [('Level 1', [('6 tahun ke bawah', 120), ('7–8 tahun', 101), ('9 tahun ke atas', 40)]), ('Level 2', [('6 tahun ke bawah', 27), ('7–8 tahun', 104), ('9 tahun ke atas', 141)]),
         ('Level 3', [('9 tahun ke bawah', 97), ('10 tahun ke atas', 105)]), ('Level 4', [('11 tahun ke bawah', 54), ('12 tahun ke atas', 25)]),
         ('Level 5', [('12 tahun ke bawah', 15), ('13 tahun ke atas', 3)]), ('Level 6', [('Semua umur', 7)]), ('Pre Junior', [('11–13 tahun', 3)]), ('Junior', [('14–15 tahun', 3)])],
 'MAG': [('Level 1', [('6 tahun ke bawah', 21), ('7 tahun ke atas', 5)]), ('Level 2', [('7 tahun ke bawah', 3), ('8–9 tahun', 10), ('10 tahun ke atas', 11)]),
         ('Level 3', [('Usia terbuka', 11)]), ('Level 4', [('Usia terbuka', 0)]), ('Junior', [('12–16 tahun', 4)])],
 'RG': [('Profesional', [('KU 5–6', 2), ('KU 7–8', 4), ('KU 9–10', 10), ('KU 11–12', 10), ('Junior', 11)]), ('Amatir', [('KU 5–6', 4), ('KU 7–8', 23), ('KU 9–10', 37), ('KU 11–12', 11), ('Junior', 14)]),
        ('Priangan', [('KU 5–6', 6), ('KU 7–8', 8), ('KU 9–10', 10), ('KU 11–12', 7), ('Junior', 4)])],
 'AER': [('Junior, 15–17 tahun', [('Perorangan putra', 4), ('Perorangan putri', 12), ('Pasangan campuran', 1)]), ('Youth, 12–14 tahun', [('Perorangan putra', 5), ('Perorangan putri', 9), ('Pasangan campuran', 3)]),
         ('National Development, 9–11 tahun', [('Perorangan putra', 2), ('Perorangan putri', 7)]), ('Pre National Development, 6–8 tahun', [('Perorangan putra', 2), ('Perorangan putri', 7)])],
}
assert sum(len(g[1]) for v in KAT.values() for g in v) == 48
def en_kat(s):
    for a, b in [(' tahun ke bawah', ' and under'), (' tahun ke atas', ' and over'), (' tahun', ''), ('Semua umur', 'All ages'), ('Usia terbuka', 'Open age'), ('Profesional', 'Professional'), ('Amatir', 'Amateur'),
                 ('Perorangan putra', "Men's individual"), ('Perorangan putri', "Women's individual"), ('Pasangan campuran', 'Mixed pair')]: s = s.replace(a, b)
    return s
DAYS = [  # hari, tanggal id, tanggal en, disiplin id, disiplin en, foto, folder Drive
 (1, 'Minggu, 13 Desember 2026', 'Sunday, 13 December 2026', 'Artistik Putri', "Women's Artistic", 815, '1ZrS1iZfzWGyq2ehlcl8ol5ebe5yr6tUK'),
 (2, 'Senin, 14 Desember 2026', 'Monday, 14 December 2026', 'Artistik Putra dan Putri', "Men's and Women's Artistic", 443, '1FDoPKLZX_IYBLP_DO2tAHhIWxTgMueqT'),
 (3, 'Selasa, 15 Desember 2026', 'Tuesday, 15 December 2026', 'Artistik Putra dan Putri', "Men's and Women's Artistic", 406, '1_58MxMt43vnxB2BzSeQTCcf42npWLW0Q'),
 (4, 'Kamis, 17 Desember 2026', 'Thursday, 17 December 2026', 'Ritmik', 'Rhythmic', 746, '1s3XRt2CU1rjlqVFSTEFxDJWVK9fCKb5P'),
 (5, 'Jumat, 18 Desember 2026', 'Friday, 18 December 2026', 'Ritmik', 'Rhythmic', 421, '14U5VeIc8BnYSBbhRZiEheu9zyj2PyQv5'),
 (6, 'Minggu, 20 Desember 2026', 'Sunday, 20 December 2026', 'Aerobik', 'Aerobic', 2005, '1BKYJ3EwSatIz1eI-0-lizTt9rmr8rFPz'),
]
# foto dinding Momen: nomor indeks foto, hari, tegak?
FOTO = [(6,1,0),(236,1,1),(403,1,1),(468,1,1),(536,1,0),(894,2,0),(896,2,0),(956,2,1),(959,2,1),(1002,2,0),(1265,3,0),(1403,3,1),(1477,3,0),(1502,3,0),(1547,3,1),
        (1776,4,0),(2041,4,1),(2104,4,0),(2105,4,0),(2123,4,1),(2590,5,0),(2631,5,0),(2666,5,0),(2776,5,0),(2794,5,1),(3621,6,0),(3917,6,0),(4431,6,0),(4436,6,1),(4603,6,0)]
BARIS = [[894,2041,2590,236,3917,1477,2794,6,4431,1403], [2776,468,1002,4436,1776,959,2666,536,2123,3621], [1547,2631,896,403,4603,1265,2105,956,1502,2104]]
assert sorted(sum(BARIS, [])) == sorted(f[0] for f in FOTO)
FD = {f[0]: f for f in FOTO}
def foto_btn(n, tab=True):
    _, hari, tegak = FD[n]; w, h = (373, 560) if tegak else (560, 373)
    return '<button type="button" class="mf%s" data-f="%d" data-h="%d"%s><img src="assets/img/gi/momen/m%d-s.webp" alt="" width="%d" height="%d" loading="lazy" decoding="async"></button>' % (' tg' if tegak else '', n, hari, '' if tab else ' tabindex="-1" aria-hidden="true"', n, w, h)
def baris(k):
    a = ''.join(foto_btn(n) for n in BARIS[k]); b = ''.join(foto_btn(n, False) for n in BARIS[k])
    return '<div class="mw-row r%d"><div class="mw-track">%s%s</div></div>' % (k + 1, a, b)

# ---------- peta sekretariat (data OpenStreetMap, digambar dengan warna identitas) ----------
def peta():
    lab = ''.join('<text x="%d" y="%d" transform="rotate(%d %d %d)">%s</text>' % (x, y, r, x, y, n) for n, x, y, r in PETA['label'])
    px, py = PETA['pin']
    return f'''<svg class="peta" viewBox="72 131 760 440" preserveAspectRatio="xMidYMid slice" role="img" aria-label="Peta sekitar Jl. Tera, Bandung">
  <rect x="-200" y="-200" width="1400" height="1200" fill="#F4F6FA"/>
  <path d="{PETA['w']}" fill="none" stroke="#DDE6F2" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
  <g fill="none" stroke-linecap="round" stroke-linejoin="round">
    <path d="{PETA['c']}" stroke="#fff" stroke-width="7"/>
    <path d="{PETA['b']}" stroke="#fff" stroke-width="12"/>
    <path d="{PETA['a']}" stroke="#D5DCE8" stroke-width="15"/>
    <path d="{PETA['a']}" stroke="#fff" stroke-width="11"/>
    <path d="{PETA['r']}" stroke="#13284A" stroke-width="3" stroke-dasharray="2 9" opacity=".55"/>
    <path d="{PETA['tera']}" stroke="#FFE3DB" stroke-width="20"/>
    <path d="{PETA['tera']}" stroke="#FF5436" stroke-width="8"/>
  </g>
  <g class="peta-lab">{lab}<text class="tera" x="{px + 40}" y="{py + 36}" transform="rotate(7 {px + 40} {py + 36})">Jl. Tera</text></g>
  <g class="pin" transform="translate({px} {py})"><circle class="denyut" r="30" fill="#FF5436"/><circle r="22" fill="#13284A"/><g transform="translate(-13 -13) scale(.26)" fill="#fff">{''.join('<rect x="43.87" y="0" width="12.26" height="32" transform="rotate(%d 50 50)"/>' % (k * 45) for k in range(8))}</g></g>
</svg>'''

# =====================================================================
head = f'''<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Gimnastik Indonesia (GI) Jawa Barat · Rumah gimnastik Jawa Barat</title>
<meta name="description" content="Situs resmi Gimnastik Indonesia (GI) Jawa Barat: hasil, sertifikat, foto, dan arsip Jabar Open 2026, serta kabar gimnastik artistik, ritmik, dan aerobik di Jawa Barat.">
<meta property="og:title" content="Gimnastik Indonesia (GI) Jawa Barat">
<meta property="og:description" content="Gimnastik Jawa Barat, terus bergerak. Hasil, foto, dan arsip Jabar Open 2026.">
<meta property="og:image" content="https://gimnastikjabar.or.id/assets/img/og.jpg">
<meta property="og:type" content="website">
<meta name="theme-color" content="#ffffff">
<link rel="icon" type="image/png" href="assets/img/gi/ikon/favicon.png">
<link rel="apple-touch-icon" href="assets/img/gi/ikon/apple-touch-icon.png">
<link rel="preload" as="font" type="font/woff2" crossorigin href="assets/fonts/hanken-grotesk-latin-wght-normal.woff2">
<link rel="preload" as="image" href="assets/img/gi/hero-2027.webp" media="(min-aspect-ratio:1/1)">
<link rel="preload" as="image" href="assets/img/gi/hero-2027-hp.webp" media="(max-aspect-ratio:1/1)">
<link rel="stylesheet" href="assets/css/landing.css?v=2412t">
<link rel="stylesheet" href="assets/css/faq.css?v=1512b">
<link rel="stylesheet" href="assets/css/gi-2027.css?v=0102n">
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
      <li><a href="#disiplin" data-en="Disciplines">Disiplin</a></li>
      <li><a href="#jabar-open">Jabar Open</a></li>
      <li><a href="#momen" data-en="Moments">Momen</a></li>
      <li><a href="#berita" data-en="News">Berita</a></li>
      <li><a href="hasil.html" data-i18n="n_results">Hasil</a></li>
      <li><a href="startlist.html" data-i18n="n_startlist">Jadwal</a></li>
      <li data-athletes-nav hidden><a href="atlet.html" data-i18n="n_athletes">Atlet</a></li>
      <li class="d-only"><a href="venue.html" data-i18n="n_venue">Venue</a></li>
      <li data-faq-nav hidden><a href="#faq" data-i18n="n_faq">FAQ</a></li>
      <li><a href="#mitra" data-i18n="n_partner">Mitra</a></li>
      <li><a href="#kontak" data-i18n="n_contact">Kontak</a></li>
      <li class="m-only"><a href="status.html" data-i18n="n_status">Cek status</a></li>
    </ul>
    <div class="nav-right">
      <span class="lang-sw" role="group" aria-label="Bahasa / Language"><button type="button" data-lang="id" aria-pressed="true">ID</button><button type="button" data-lang="en" aria-pressed="false">EN</button></span>
      <a href="status.html" class="nav-status" data-i18n="n_status">Cek status</a>
      <button class="burger" type="button" aria-expanded="false" aria-controls="nav-links" aria-label="Menu"><span></span></button>
    </div>
  </div>
</header>

<main id="main">
'''

hero = f'''
<!-- ============ PEMBUKA ============ -->
<section class="h27" id="top">
  <div class="h27-stage">
    <div class="h27-media" aria-hidden="true">
      <picture><source media="(max-aspect-ratio:1/1)" srcset="assets/img/gi/hero-2027-hp.webp"><img src="assets/img/gi/hero-2027.webp" alt="" width="1600" height="900" fetchpriority="high"></picture>
      <video id="hv" muted loop playsinline preload="none" tabindex="-1"></video>
      <div class="h27-veil"></div>
    </div>
    <div class="h27-in">
      <h1 class="h27-title"><b data-en="West Java gymnastics,">Gimnastik Jawa Barat,</b> <span class="l2">{t('terus bergerak.', 'always in motion.')}{star('#FF5436', 'h27-star')}</span></h1>
      <p class="h27-lead" data-en="A home for the athletes, coaches, clubs and judges who grow this sport in West Java.">Rumah bagi atlet, pelatih, klub, dan juri yang menumbuhkan gimnastik di Jawa Barat.</p>
      <div class="btns"><a class="btn btn-utama" href="#jabar-open"><span>Jabar Open 2026</span>{chip()}</a><a class="btn btn-ghost" href="#momen" data-en="See the moments">Lihat momen</a></div>
    </div>
    <button class="jeda" id="jeda" type="button" hidden aria-label="Jeda video"><svg viewBox="0 0 24 24" aria-hidden="true"><path class="p1" d="M7 5h3.6v14H7zM13.4 5H17v14h-3.6z"/><path class="p2" d="M8 5l11 7-11 7z"/></svg></button>
  </div>
  <div class="pk-band" id="keping">
    <p class="pk-cap">{t('Tujuh bentuk,', 'Seven shapes,')} <b data-en="one team.">satu tim.</b></p>
    <div class="pk-view" aria-hidden="true"><div class="pk-track">{band()}{band()}</div></div>
  </div>
</section>
'''

def dis(key, foto, nama, en, baris_id, baris_en, isi):
    return f'''<article class="dc rv">
        <img class="dc-f" src="assets/img/gi/disiplin/{foto}.webp" srcset="assets/img/gi/disiplin/{foto}-560.webp 560w, assets/img/gi/disiplin/{foto}.webp 900w" sizes="(max-width:900px) 92vw, 30vw" alt="" width="900" height="1125" loading="lazy">
        <span class="dc-ik">{ikon(key)}</span>
        <div class="dc-t">
          <h3 data-en="{en}">{nama}</h3>
          <p data-en="{e(baris_en)}">{baris_id}</p>
          <details class="dc-more"><summary>{t('Rincian', 'Details')}<i class="tog" aria-hidden="true"></i></summary><dl>{isi}</dl></details>
        </div>
      </article>'''
def dl(a, b, chips=None, en=None):
    if chips: return '<div><dt data-en="%s">%s</dt><dd class="cps">%s</dd></div>' % (e(b), a, ''.join(t(x, y) for x, y in chips))
    return '<div><dt data-en="%s">%s</dt><dd>%s</dd></div>' % (e(b), a, en)
disiplin = f'''
<!-- ============ DISIPLIN: foto asli dan rincian lipat ============ -->
<section class="sec dis27" id="disiplin">
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Tiga disiplin,', 'Three disciplines,')} <em data-en="one family.">satu keluarga.</em></h2>
      <p class="lead" data-en="Each has its own apparatus and rules. All three start from the same basics.">Masing-masing punya alat dan aturannya sendiri. Ketiganya berangkat dari dasar yang sama.</p>
    </div>
    <div class="dcs">
      {dis('artistik', 'artistik', 'Artistik', 'Artistic', 'Kekuatan dan kendali di atas alat.', 'Strength and control on the apparatus.',
           dl('Putri, 4 alat', "Women, 4 apparatus", [('Meja lompat', 'Vault'), ('Palang bertingkat', 'Uneven bars'), ('Balok keseimbangan', 'Balance beam'), ('Lantai', 'Floor')]) +
           dl('Putra, 6 alat', "Men, 6 apparatus", [('Lantai', 'Floor'), ('Kuda pelana', 'Pommel horse'), ('Gelang-gelang', 'Rings'), ('Meja lompat', 'Vault'), ('Palang sejajar', 'Parallel bars'), ('Palang tunggal', 'Horizontal bar')]) +
           dl('Jabar Open 2026', 'Jabar Open 2026', en='<a href="hasil.html#WAG">' + t('923 atlet, 23 kategori', '923 athletes, 23 categories') + '</a>'))}
      {dis('ritmik', 'ritmik', 'Ritmik', 'Rhythmic', 'Gerak dan musik dalam satu rangkaian.', 'Movement and music in one routine.',
           dl('Alat', 'Apparatus', [('Tanpa alat', 'Freehand'), ('Simpai', 'Hoop'), ('Bola', 'Ball'), ('Gada', 'Clubs'), ('Pita', 'Ribbon')]) +
           dl('Divisi', 'Divisions', [('Profesional', 'Professional'), ('Amatir', 'Amateur'), ('Priangan', 'Priangan')]) +
           dl('Jabar Open 2026', 'Jabar Open 2026', en='<a href="hasil.html#RG">' + t('161 atlet, 15 kategori', '161 athletes, 15 categories') + '</a>'))}
      {dis('aerobik', 'aerobik', 'Aerobik', 'Aerobic', 'Cepat, tepat, dan bertenaga mengikuti irama.', 'Fast, precise and powerful, on the beat.',
           dl('Nomor', 'Events', [('Perorangan putra', "Men's individual"), ('Perorangan putri', "Women's individual"), ('Pasangan campuran', 'Mixed pair')]) +
           dl('Kelompok', 'Groups', [('Junior', 'Junior'), ('Youth', 'Youth'), ('National Development', 'National Development'), ('Pre ND', 'Pre ND')]) +
           dl('Jabar Open 2026', 'Jabar Open 2026', en='<a href="hasil.html#AER">' + t('50 atlet, 10 kategori', '50 athletes, 10 categories') + '</a>'))}
    </div>
  </div>
</section>
'''

IK = {'WAG': 'artistik', 'MAG': 'artistik', 'RG': 'ritmik', 'AER': 'aerobik'}
def hrow(k, idn, en, n, c):
    ext = (' · ' + t('26 tim', '26 teams')) if k == 'WAG' else ''
    return f'''<a class="hr rv" href="hasil.html#{k}"><span class="hr-ik">{ikon(IK[k])}</span><b data-en="{e(en)}">{idn}</b><span class="hr-n"><strong data-n="{n}">{f"{n:,}".replace(",", ".")}</strong> {t('atlet', 'athletes')} · {c} {t('kategori', 'categories')}{ext}</span><span class="hr-go">{t('Lihat hasil', 'See results')}{chip()}</span></a>'''
def pill(href, idn, en, ext=False):
    return '<a class="pl27" href="%s"%s>%s%s</a>' % (href, ' target="_blank" rel="noopener"' if ext else '', t(idn, en), OUT if ext else ARROW)
hub = f'''
<!-- ============ JABAR OPEN 2026: hasil per disiplin ============ -->
<section class="sec mist jo27" id="jabar-open">
  <div class="wrap jo-in">
    <div class="jo-kiri rv">
      <img class="jo-logo" src="assets/img/brand/jabar-open.webp" alt="Jabar Open" width="360" height="246" loading="lazy">
      <h2 class="h2"><span class="angka-k"><strong data-n="1134">1.134</strong> {t('atlet,', 'athletes,')}</span> <em><span data-n="80">80</span> {t('klub,', 'clubs,')} <span data-n="14">14</span> {t('provinsi.', 'provinces.')}</em></h2>
      <p class="lead" data-en="Six competition days at Gymnasium Arcamanik, Bandung, 13–20 December 2026. Every score, medal and card stays open here.">Enam hari pertandingan di Gymnasium Arcamanik, Bandung, 13–20 Desember 2026. Semua nilai, medali, dan kartu tetap terbuka di sini.</p>
    </div>
    <div class="jo-kanan">
      <div class="hrs">{''.join(hrow(*d) for d in DISC)}</div>
      <div class="pls rv">
        {pill('hasil.html#kartu', 'Kartu prestasi', 'Achievement card')}{pill('verifikasi.html', 'Verifikasi sertifikat', 'Certificate check')}{pill('status.html', 'Status pendaftaran', 'Registration status')}{pill('startlist.html', 'Urutan tampil', 'Start lists')}{pill('#arsip', 'Kategori dan biaya', 'Categories and fees')}
      </div>
    </div>
  </div>
</section>
'''

cert = sec('pengumuman-sertifikat')
cert = re.sub(r'\s*<span class="ct-dots"[^>]*></span>', '', cert)
cert = re.sub(r'\s*<img class="ct-star[^>]*>', '\n      ' + tile1('setengah', '#FF5436', '#FFFFFF', 'kp1 ct-kp') + tile1('bulat', '#FFE3DB', '#FF5436', 'kp1 ct-kp k2'), cert)
assert 'ct-dots' not in cert and 'star-gold' not in cert

hari = ''.join(f'''<a class="hari rv" href="{DRV}{fo}" target="_blank" rel="noopener"><small>{t('Hari', 'Day')} {h}</small><b data-en="{e(den)}">{did}</b><span><span data-n="{ft}">{f"{ft:,}".replace(",", ".")}</span> {t('foto', 'photos')}</span>{OUT}</a>''' for h, tid, ten, did, den, ft, fo in DAYS)
momen = f'''
<!-- ============ MOMEN: dinding foto miring yang terus bergerak ============ -->
<section class="sec momen" id="momen">
  <span id="kenangan"></span><span id="dokumentasi"></span>
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Momen yang', 'The moments that')} <em data-en="brought us here.">membawa kita ke sini.</em></h2>
      <p class="lead" data-en="Thirty of about 4,800 official photos. Tap one to open it.">Tiga puluh dari sekitar 4.800 foto resmi. Ketuk satu foto untuk membukanya.</p>
    </div>
  </div>
  <div class="mw" id="mw"><div class="mw-plane">{baris(0)}{baris(1)}{baris(2)}</div></div>
  <div class="wrap">
    <div class="haris">{hari}</div>
    <div class="m-kaki rv">
      <a class="btn btn-utama" href="{DRV}1ongIx0DxuW69U7-p3AZ7FGPzO-t_r8qb" target="_blank" rel="noopener">{t('Buka semua foto', 'Open all photos')}{chip(OUT)}</a>
      <button class="btn btn-ghost" type="button" data-turun="">{t('Minta foto diturunkan', 'Ask for a photo to be removed')}</button>
      <details class="more m-tips">
        <summary><span data-en="A quick way to find your photo">Cara cepat menemukan fotomu</span><i class="tog" aria-hidden="true"></i></summary>
        <ol>
          <li><span data-en="Check your athlete's day and session in the">Cek hari dan sesi atletmu di</span> <a href="startlist.html" data-en="competition schedule">jadwal pertandingan</a>.</li>
          <li data-en="Open that day's folder above.">Buka folder hari itu di atas.</li>
          <li data-en="Click a photo, then choose Download at the top right of Google Drive.">Klik foto, lalu pilih Unduh di pojok kanan atas Google Drive.</li>
        </ol>
      </details>
    </div>
  </div>
</section>
'''

tk = f'''
<!-- ============ TERIMA KASIH ============ -->
<section class="sec tk" id="terima-kasih">
  <div class="wrap">
    <div class="tk-box rv">
      <div class="tk-main">
        <h2 class="h2">{t('1.134 atlet,', '1,134 athletes,')} <em data-en="one Jabar Open.">satu Jabar Open.</em></h2>
        <p class="lead"><span data-en="Every Jabar Open 2026 athlete's name is inside the letters">Setiap nama atlet Jabar Open 2026 ada di dalam huruf</span> <b>THANK YOU</b>. <span data-en="Find your name, then save your thank-you card for Instagram Stories.">Cari namamu, lalu simpan kartu terima kasihmu untuk Cerita Instagram.</span></p>
        <div class="find" role="search">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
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

tentang = sec('tentang')
tentang = re.sub(r'\s*<img class="deco dc3[^>]*>', '', tentang)
semboyan = '<span class="mt-kp" aria-hidden="true">' + ''.join(tile1(n, *WARNA[[1, 2, 5, 6, 4, 2, 1][k]]) for k, (n, _, _) in enumerate(MAKNA)) + "</span>"
tentang = re.sub(r'\s*<img class="deco dc4[^>]*>', '', tentang).replace('</figcaption>', semboyan + '</figcaption>')
assert 'deco/' not in tentang

def kartu(cls, judul, en, isi_id, isi_en, gambar):
    return f'<article class="iv {cls} rv"><div class="iv-g" aria-hidden="true">{gambar}</div><h3 data-en="{en}">{judul}</h3><p data-en="{e(isi_en)}">{isi_id}</p></article>'
PITA = '<svg viewBox="0 0 200 110"><path d="M-10 88H66C100 88 110 64 97 52C84 40 62 50 68 70C74 88 104 88 128 88H148A20 20 0 0 0 168 68V44" fill="none" stroke="#FF5436" stroke-width="6.6" stroke-linejoin="round"/><g class="iv-st" fill="#FF5436">' + ''.join('<rect x="164.7" y="7" width="6.6" height="17.3" transform="rotate(%d 168 34)"/>' % (k * 45) for k in range(8)) + '</g></svg>'
SW = [('#FF5436', 'Merah-oranye', 'Red-orange', 'memimpin', 'leads'), ('#13284A', 'Navy', 'Navy', 'teks', 'text'), ('#FFFFFF', 'Putih', 'White', 'dasar', 'base'), ('#FFE3DB', 'Merah muda', 'Soft pink', 'bidang lembut', 'soft fields'), ('#E9C46F', 'Emas', 'Gold', 'aksen kecil', 'small accent')]
dua = f'''
<!-- ============ 2027: memperkenalkan Identitas Visual 2027 ============ -->
<section class="sec dua27" id="2027">
  <div class="wrap dua-in">
    <div class="rv">
      <h2 class="h2">{t('2026 baru', '2026 was only')} <em data-en="the warm-up.">pemanasan.</em></h2>
      <p class="baris"><span data-en="More">Lebih banyak</span> <b data-en="stages.">panggung.</b><br><span data-en="More">Lebih banyak</span> <b data-en="prizes.">hadiah.</b><br><span data-en="More">Lebih banyak</span> <b data-en="meaning.">arti.</b></p>
      <p class="lead" data-en="A new year comes with a new look. This is the visual identity of Gimnastik Indonesia (GI) West Java for 2027, and what each part stands for.">Tahun baru datang dengan wajah baru. Inilah identitas visual Gimnastik Indonesia (GI) Jawa Barat untuk 2027, beserta makna tiap bagiannya.</p>
      <a class="btn btn-utama" href="{IG}" target="_blank" rel="noopener">{t('Ikuti kabarnya di Instagram', 'Follow the news on Instagram')}{chip(OUT)}</a>
    </div>
    <div class="ivs">
      {kartu('iv-b', 'Bintang', 'The star', 'Delapan lengan menjangkau ke segala arah. Pusatnya terbuka: selalu ada tempat baru.', 'Eight arms reach in every direction. The centre stays open: there is always room.', star('#FF5436', 'spin27'))}
      {kartu('iv-p', 'Pita', 'The ribbon', 'Gerakan tanpa putus. Masuk, berputar, lalu naik menuju bintang.', 'Movement without a break. It enters, loops, then rises to the star.', PITA)}
      {kartu('iv-f', 'Formasi', 'The formation', 'Tujuh bentuk, satu tim: salto, kayang, ayunan, lompatan, split, keseimbangan, tampil.', 'Seven shapes, one team: somersault, bridge, swing, leap, split, balance, perform.', ''.join(tile(n, *WARNA[k], cls='kp fk') for k, (n, _, _) in enumerate(MAKNA)))}
      {kartu('iv-i', 'Ikon gerak', 'Motion icons', 'Titik merah adalah kepala. Atlet selalu menjadi pusat gerakannya.', 'The red dot is the head. The athlete is always the centre of the movement.', ikon('artistik') + ikon('ritmik') + ikon('aerobik'))}
      <ul class="sw rv" aria-label="Warna">{''.join('<li><i style="background:%s"></i><b data-en="%s">%s</b><small data-en="%s">%s</small></li>' % (c, en, idn, pen, pid) for c, idn, en, pid, pen in SW)}</ul>
    </div>
  </div>
</section>
'''

form = re.search(r'<form id="p-form".*?</form>', sec('mitra'), re.S).group(0)
form = form.replace('data-i18n-ph="pm_f_inq_ph" placeholder="Misalnya: tertarik paket Gold, ingin booth, atau sampling produk"', 'placeholder="Misalnya: ingin mendukung acara, membuka booth, atau sampling produk" data-en-ph="For example: supporting an event, a booth, or product sampling"')
assert 'paket Gold' not in form
def bentuk(n, k, judul, en, isi, isi_en):
    return f'<li class="rv">{tile1(n, *WARNA[k])}<div><b data-en="{e(en)}">{judul}</b><span data-en="{e(isi_en)}">{isi}</span></div></li>'
mitra = f'''
<!-- ============ MITRA: kemitraan dengan GI Jawa Barat, sepanjang tahun ============ -->
<section class="sec mitra27" id="mitra">
  <div class="wrap mt-in">
    <div class="mt-kiri">
      <div class="rv">
        <h2 class="h2">{t('Bermitra dengan gimnastik Jawa Barat,', 'Partner with West Java gymnastics,')} <em data-en="all year round.">sepanjang tahun.</em></h2>
        <p class="lead" data-en="Jabar Open is one stage among several. For 2027 we are preparing more than one event a year, and we are looking for partners who want to grow with the athletes, the clubs and their families.">Jabar Open hanyalah satu dari beberapa panggung. Untuk 2027 kami menyiapkan lebih dari satu kegiatan dalam setahun, dan mencari mitra yang ingin tumbuh bersama atlet, klub, dan keluarga mereka.</p>
      </div>
      <p class="mt-cat rv"><b data-en="Plan">Rencana</b> <span data-en="The 2027 programme is awaiting board approval. The forms below show the kind of partnership we have in mind, not a fixed schedule.">Program 2027 masih menunggu pengesahan pengurus. Bentuk di bawah menggambarkan jenis kemitraan yang kami bayangkan, bukan jadwal pasti.</span></p>
      <ul class="bentuk">
        {bentuk('bintang', 1, 'Kejuaraan terbuka', 'Open championship', 'Jabar Open, kejuaraan tahunan lintas provinsi: nama mitra di arena, kartu atlet, sertifikat, dan halaman hasil.', 'Jabar Open, the yearly multi-province championship: your name in the arena, on athlete cards, certificates and the results pages.')}
        {bentuk('setengah', 2, 'Pertunjukan publik', 'Public showcases', 'Atlet tampil di ruang publik kota, dekat dengan penonton umum. Ada ruang untuk booth, sampling, dan sesi coba.', 'Athletes perform in public city spaces, close to a general audience. Room for booths, sampling and try-it sessions.')}
        {bentuk('lengkung', 0, 'Kampanye digital', 'Digital campaigns', 'Kuis, kartu prestasi, dan cerita atlet di Instagram dan TikTok, sepanjang tahun.', 'Quizzes, achievement cards and athlete stories on Instagram and TikTok, all year.')}
        {bentuk('bulat', 4, 'Merchandise dan program sosial', 'Merchandise and social programme', 'Produk resmi dan kegiatan berbagi yang membawa nama mitra ke keluarga atlet.', 'Official products and giving-back activities that carry your name to the athletes’ families.')}
      </ul>
      <dl class="mt-angka rv">
        <div><dd data-n="1134">1.134</dd><dt data-en="athletes at Jabar Open 2026">atlet di Jabar Open 2026</dt></div>
        <div><dd data-n="80">80</dd><dt data-en="clubs from 14 provinces">klub dari 14 provinsi</dt></div>
        <div><dd><span data-n="395">395</span> <span data-en="k">ribu</span></dd><dt data-en="Instagram views in 30 days (29 Nov–28 Dec 2026)">tayangan Instagram dalam 30 hari (29 Nov–28 Des 2026)</dt></div>
      </dl>
    </div>
    <div class="p-form rv d1">
      {form}
      <p class="p-alt"><span data-en="Or write to">Atau tulis ke</span> <a href="mailto:{EMAIL}">{EMAIL}</a></p>
    </div>
  </div>
</section>
'''

kontak = f'''
<!-- ============ KONTAK ============ -->
<section class="sec mist kontak27" id="kontak">
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Ada pertanyaan?', 'Have a question?')} <em data-en="We are glad to help.">Kami siap membantu.</em></h2>
    </div>
    <div class="kt-grid">
      <div class="kt-kartu kt-mail rv">
        {tile1('lengkung', '#FFE3DB', '#FF5436')}
        <small>Email</small>
        <a class="kt-besar" href="mailto:{EMAIL}">{EMAIL}</a>
        <p data-en="Results, certificates, photos or partnership.">Hasil, sertifikat, foto, atau kemitraan.</p>
        <a href="mailto:{EMAIL}" class="btn btn-utama">{t('Kirim email', 'Send an email')}{chip()}</a>
      </div>
      <div class="kt-kartu kt-ig rv d1">
        {tile1('bulat', '#13284A', '#FF5436')}
        <small>Instagram</small>
        <a class="kt-besar" href="{IG}" target="_blank" rel="noopener">@gimnastikjabar</a>
        <p data-en="Announcements are shared here first.">Pengumuman dibagikan di sini lebih dulu.</p>
        <a class="btn btn-ghost" href="{IG}" target="_blank" rel="noopener">{t('Ikuti di Instagram', 'Follow on Instagram')}{OUT}</a>
      </div>
      <div class="kt-peta rv d2">
        <a class="kt-peta-a" href="{MAPS}" target="_blank" rel="noopener" aria-label="Buka lokasi sekretariat di Google Maps">{peta()}</a>
        <div class="kt-alamat">
          <span><small data-en="Secretariat">Sekretariat</small><b>Gimnastik Indonesia (GI) Jawa Barat</b><span>Jl. Tera No. 24, Bandung</span></span>
          <a class="btn btn-utama" href="{MAPS}" target="_blank" rel="noopener">{t('Buka di Google Maps', 'Open in Google Maps')}{chip(OUT)}</a>
        </div>
        <a class="osm" href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener">© OpenStreetMap</a>
      </div>
    </div>
  </div>
</section>
'''

def kat_blok(k, idn, en, n, c):
    grup = ''
    for g, isi in KAT[k]:
        grup += '<div class="kg"><b data-en="%s">%s</b><ul>%s</ul></div>' % (e(en_kat(g)), g, ''.join(
            '<li><span data-en="%s">%s</span><i>%s</i></li>' % (e(en_kat(a)), a, n2 if n2 else '–') for a, n2 in isi))
    return f'''<details class="ar-d" data-anim="1"><summary><span class="hr-ik">{ikon(IK[k])}</span><b data-en="{e(en)}">{idn}</b><small>{c} {t('kategori', 'categories')} · {n} {t('atlet', 'athletes')}</small><i class="tog" aria-hidden="true"></i></summary>
          <div class="kgs">{grup}</div>
          <p class="ar-cat"><span data-en="The number is athletes who competed (pairs for mixed pair). A dash means the category was opened without entries.">Angka adalah jumlah atlet yang tampil (pasangan untuk pasangan campuran). Tanda strip berarti kategori dibuka tanpa peserta.</span> <a href="hasil.html#{k}" data-en="See the results">Lihat hasilnya</a></p>
        </details>'''
def ag(tgl, judul, en, hari):
    return '<div class="ag"><span class="when"><b>%s</b><small data-en="December 2026">Desember 2026</small></span><h4 data-en="%s">%s</h4><ol>%s</ol></div>' % (tgl, e(en), judul, ''.join('<li><b data-en="%s">%s</b><span data-en="%s">%s</span></li>' % (e(a2), a, e(b2), b) for a, a2, b, b2 in hari))
BIAYA = [('Artistik Putra / Putri', "Men's / Women's Artistic", '', '', 'Rp750.000'), ('Beregu Artistik Putri', "Women's Artistic team", 'Level 1–6, per tim, di luar biaya perorangan', 'Level 1–6, per team, on top of individual fees', 'Rp650.000'),
         ('Ritmik perorangan', 'Rhythmic individual', 'Termasuk Ritmik Priangan, tanpa biaya tambahan', 'Includes Rhythmic Priangan, at no extra fee', 'Rp750.000'), ('Aerobik perorangan', 'Aerobic individual', 'Putra atau putri', 'Men or women', 'Rp300.000'),
         ('Aerobik pasangan campuran', 'Aerobic mixed pair', 'Per pasangan', 'Per pair', 'Rp400.000')]
arsip = f'''
<!-- ============ ARSIP JABAR OPEN 2026: kategori, agenda, biaya ============ -->
<section class="sec arsip" id="arsip">
  <span id="info"></span><span id="tutorial"></span><span id="penutupan"></span>
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Arsip', 'The')} <em data-en="Jabar Open 2026 archive.">Jabar Open 2026.</em></h2>
      <p class="lead" data-en="Kept for the record: what was contested, when, and what it cost to enter.">Disimpan untuk ditinjau kembali: apa yang dipertandingkan, kapan, dan berapa biaya pendaftarannya.</p>
    </div>
    <dl class="ar-fakta rv">
      <div><dt data-en="Dates">Waktu</dt><dd data-en="12–20 December 2026">12–20 Desember 2026</dd></div>
      <div><dt data-en="Venue">Lokasi</dt><dd>Gymnasium Arcamanik, Jl. Pacuan Kuda 15b, Bandung</dd></div>
      <div><dt data-en="Entry">Peserta</dt><dd data-en="Through clubs, schools or regional bodies, including from abroad">Lewat klub, sekolah, atau pengkab/pengkot, termasuk dari luar negeri</dd></div>
      <div><dt data-en="Rules">Peraturan</dt><dd data-en="FIG CoP 2025–2028 · TR 2025 · ALP without bonus">CoP FIG 2025–2028 · TR 2025 · ALP tanpa bonus</dd></div>
    </dl>
    <div class="ar-bagian rv" id="kategori">
      <h3>{t('Kategori yang dipertandingkan', 'Categories contested')} <small>48</small></h3>
      {''.join(kat_blok(*d) for d in DISC)}
    </div>
    <div class="ar-dua">
      <div class="ar-bagian rv" id="jadwal">
        <h3 data-en="Agenda">Agenda</h3>
        <div class="ags">
          {ag('12–15', 'Artistik Putra dan Putri', "Men's and Women's Artistic", [('Sab, 12', 'Sat, 12', 'Podium training, 4 sesi', 'Podium training, 4 sessions'), ('Min, 13', 'Sun, 13', 'Kompetisi, sesi 1–3', 'Competition, sessions 1–3'), ('Sen, 14', 'Mon, 14', 'Kompetisi, sesi 4–6', 'Competition, sessions 4–6'), ('Sel, 15', 'Tue, 15', 'Kompetisi, sesi 7–9', 'Competition, sessions 7–9')])}
          {ag('16–18', 'Ritmik', 'Rhythmic', [('Rab, 16', 'Wed, 16', 'Podium training dan rapat juri', 'Podium training and judges meeting'), ('Kam, 17', 'Thu, 17', 'KU 9–10, KU 5–6, KU 11–12', 'KU 9–10, KU 5–6, KU 11–12'), ('Jum, 18', 'Fri, 18', 'KU 7–8 dan Junior', 'KU 7–8 and Junior')])}
          {ag('19–20', 'Aerobik', 'Aerobic', [('Sab, 19', 'Sat, 19', 'Latihan resmi dan technical meeting', 'Official training and technical meeting'), ('Min, 20', 'Sun, 20', 'Pembukaan, pertandingan, penyerahan medali', 'Opening, competition, medal ceremony')])}
        </div>
        <p class="ar-cat"><a href="startlist.html" data-en="Sessions and start lists">Sesi dan urutan tampil</a></p>
      </div>
      <div class="ar-bagian rv" id="biaya">
        <h3 data-en="Entry fees">Biaya pendaftaran</h3>
        <ul class="ar-biaya">{''.join('<li><span><b data-en="%s">%s</b>%s</span><strong>%s</strong></li>' % (e(en), idn, ('<small data-en="%s">%s</small>' % (e(cen), cid)) if cid else '', rp) for idn, en, cid, cen, rp in BIAYA)}</ul>
        <p class="ar-cat" data-en="Per athlete unless stated. Registration closed on 30 November 2026.">Per atlet kecuali disebutkan lain. Pendaftaran ditutup 30 November 2026.</p>
      </div>
    </div>
  </div>
</section>
'''

footer = f'''
</main>

<footer class="footer">
  <div class="footer-in">
    <p class="f-bye">{t('Sampai jumpa di', 'See you in')} <em>2027.</em>{star('#FF5436', 'f-star')}</p>
    <div class="f-brand">
      <div class="logos">
        <img class="kg" src="assets/img/logo-koni-gi.png?v=2" alt="KONI Jawa Barat dan Gimnastik Indonesia Jawa Barat" width="773" height="240" loading="lazy">
        <img class="jo" src="assets/img/brand/jabar-open.webp" alt="Jabar Open" width="360" height="246" loading="lazy">
      </div>
      <p data-en="The official site of Gimnastik Indonesia (GI) West Java, organiser of Jabar Open.">Situs resmi Gimnastik Indonesia (GI) Jawa Barat, penyelenggara Jabar Open.</p>
    </div>
    <div class="f-addr">
      <h4 data-en="Secretariat">Sekretariat</h4>
      <address><b>Gimnastik Indonesia (GI) Jawa Barat</b><br>Jl. Tera No. 24, Bandung</address>
      <p><a class="f-map" href="{MAPS}" target="_blank" rel="noopener">{t('Lihat di peta', 'View on map')}{OUT}</a></p>
      <p class="f-mail"><a href="mailto:{EMAIL}">{EMAIL}</a></p>
    </div>
    <div class="f-links">
      <h4 data-en="Links">Tautan</h4>
      <ul>
        <li><a href="hasil.html" data-i18n="n_results">Hasil</a></li>
        <li><a href="verifikasi.html" data-i18n="n_verify">Verifikasi sertifikat</a></li>
        <li><a href="status.html" data-i18n="n_status">Cek status</a></li>
        <li><a href="startlist.html" data-i18n="n_startlist">Jadwal</a></li>
        <li data-athletes-nav hidden><a href="atlet.html" data-i18n="n_athletes">Atlet</a></li>
        <li data-faq-nav hidden><a href="faq.html">FAQ</a></li>
        <li class="d-only"><a href="venue.html" data-i18n="n_venue_ft">Model 3D venue</a></li>
        <li><a href="#mitra" data-en="Partnership">Kemitraan</a></li>
        <li><a href="#arsip" data-en="2026 archive">Arsip 2026</a></li>
      </ul>
    </div>
  </div>
  <div class="footer-bottom">
    <span>© 2027 Gimnastik Indonesia (GI) Jawa Barat</span>
    <span>{t('Dibangun dan dikelola oleh', 'Built and maintained by')} <a href="https://adjisena.com" target="_blank" rel="noopener">Daffa Adjisena, M.B.A.</a> · <a href="https://adjisena.com" target="_blank" rel="noopener">adjisena.com</a></span>
    <a class="f-console" href="panitia/"><svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><rect x="3" y="7" width="10" height="7" rx="1.5"/><path d="M5.5 7V5a2.5 2.5 0 0 1 5 0v2"/></svg><span data-i18n="ft_console">Konsol panitia</span></a>
  </div>
</footer>

<dialog class="fv" id="fv" aria-label="Foto">
  <div class="fv-in">
    <button class="x" type="button" data-tutup aria-label="Tutup">×</button>
    <div class="fv-g"><img id="fv-i" alt=""></div>
    <div class="fv-t">
      <p><b id="fv-h"></b><span id="fv-d"></span></p>
      <div class="fv-a"><a class="btn btn-utama" id="fv-f" target="_blank" rel="noopener"><span id="fv-fl"></span>{chip(OUT)}</a><button class="fv-turun" type="button" id="fv-x" data-en="Ask for this photo to be removed">Minta foto ini diturunkan</button></div>
    </div>
  </div>
</dialog>
<dialog class="td" id="td" aria-labelledby="td-j">
  <form class="td-in" id="td-f" novalidate>
    <div class="hd"><h3 id="td-j" data-en="Ask for a photo to be removed">Minta foto diturunkan</h3><button class="x" type="button" data-tutup aria-label="Tutup">×</button></div>
    <p class="td-p" data-en="These photos document the championship. If you are the athlete, a parent or the club and would like one taken down from this site and the photo folders, tell us which one. We check every request and reply on WhatsApp.">Foto-foto ini adalah dokumentasi kejuaraan. Bila Anda atlet, orang tua, atau klub dan ingin satu foto diturunkan dari situs ini dan folder foto, beri tahu kami fotonya. Setiap permintaan kami periksa dan kami balas lewat WhatsApp.</p>
    <label class="p-f"><span data-en="Your name">Nama Anda</span><input name="name" autocomplete="name" required maxlength="120"></label>
    <label class="p-f"><span data-en="You are">Anda adalah</span><select name="relation" required><option value="orang_tua" data-en="Parent or guardian">Orang tua atau wali</option><option value="atlet" data-en="The athlete">Atlet</option><option value="klub" data-en="Coach or club">Pelatih atau klub</option><option value="lainnya" data-en="Other">Lainnya</option></select></label>
    <label class="p-f"><span data-en="WhatsApp number">Nomor WhatsApp</span><input name="phone" type="tel" inputmode="tel" autocomplete="tel" required placeholder="08xx xxxx xxxx" maxlength="20"></label>
    <label class="p-f"><span data-en="Which photo">Foto yang dimaksud</span><input name="photo" required maxlength="500" placeholder="Misalnya: Hari 2, nama berkas, atau tautan Google Drive" data-en-ph="For example: Day 2, the file name, or a Google Drive link"></label>
    <label class="p-f"><span data-en="Reason (optional)">Alasan (boleh dikosongkan)</span><textarea name="reason" rows="2" maxlength="1000"></textarea></label>
    <label class="p-hp" aria-hidden="true">Website<input name="website" tabindex="-1" autocomplete="off"></label>
    <p class="p-msg" id="td-m" role="status" aria-live="polite"></p>
    <button class="btn btn-utama" type="submit">{t('Kirim permintaan', 'Send request')}{chip()}</button>
  </form>
</dialog>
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

<script>window.GI_HARI = {json.dumps([[d[1], d[2], d[3], d[4], DRV + d[6]] for d in DAYS], ensure_ascii=False)};</script>
<script src="assets/js/config.js"></script>
<script src="assets/js/faq-widget.js?v=1512b"></script>
<script src="assets/js/landing.js?v=2412c"></script>
<script src="assets/js/ticker.js?v=1511b"></script>
<script src="assets/js/gi-2027.js?v=0102k"></script>
</body>
</html>
'''


# ---------- jeda: satu kalimat dan bintang yang melintas, tanpa informasi ----------
jeda = f"""
<!-- ============ JEDA: ruang bernapas ============ -->
<section class="sec mist jeda27" id="napas" aria-label="Jatuh. Bangun. Tampil.">
  <div class="jd-busur" aria-hidden="true"><i class="jd-garis"></i><i class="jd-lengan">{star('#FF5436', 'jd-bintang')}</i></div>
  <div class="wrap"><p class="jd-kata">{t('Jatuh.', 'Fall.')} {t('Bangun.', 'Rise.')} <b data-en="Perform.">Tampil.</b></p></div>
</section>
"""

# ---------- potensi: sorot berpindah dari satu atlet ke atlet berikutnya ----------
POT = [(236, 'Belajar jatuh dengan aman', 'Learning to fall safely'), (1403, 'Berani tampil di depan juri', 'Brave enough to face the judges'), (2041, 'Naik satu level tiap musim', 'One level up each season'),
       (4436, 'Membawa nama klub dan daerah', 'Carrying the club and the region'), (1547, 'Menuju panggung nasional', 'On the way to the national stage')]
KONF = ''.join('<i style="--x:%d%%;--d:%.1fs;--t:%.1fs;--s:%d">%s</i>' % ((k * 37 + 5) % 97, -(k * 1.7 % 11), 9 + (k * 5 % 7), 10 + (k * 7 % 12), tile1(MAKNA[k % 7][0], *WARNA[(k * 3) % 7])) for k in range(20))
potensi = f"""
<!-- ============ POTENSI: yang kecil hari ini ============ -->
<section class="sec mist potensi" id="potensi">
  <div class="pt-konf" aria-hidden="true">{KONF}</div>
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Yang kecil hari ini,', 'Small today,')} <em data-en="champions tomorrow.">juara nanti.</em></h2>
      <p class="lead"><strong data-n="677">677</strong> <span data-en="of the 1,134 athletes at Jabar Open 2026 were not yet 10 years old.">dari 1.134 atlet Jabar Open 2026 belum genap 10 tahun.</span></p>
    </div>
  </div>
  <div class="pt-view"><div class="pt-row" id="pt-row">{''.join(f'<button type="button" class="pt-k" aria-pressed="false"><span class="pt-f"><img class="abu" src="assets/img/gi/momen/m{n}-s.webp" alt="" width="373" height="560" loading="lazy"><img class="warna" src="assets/img/gi/momen/m{n}-s.webp" alt="" width="373" height="560" loading="lazy"></span><b data-en="{e(en)}">{idn}</b></button>' for n, idn, en in POT)}</div></div>
  <div class="wrap"><p class="pt-cat rv" data-en="Each line describes the path of the sport in general, not the athlete in the photo.">Setiap kalimat menggambarkan perjalanan gimnastik secara umum, bukan atlet di dalam foto.</p></div>
</section>
"""

# ---------- berita: ringkasan dengan gaya sendiri, tautan ke media asal ----------
BERITA = json.loads((T / 'berita.json').read_text())
BLN = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember']
BLN_EN = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
def tgl(iso):
    y, m, d = [int(x) for x in iso.split('-')]
    return '<time datetime="%s" data-en="%d %s %d">%d %s %d</time>' % (iso, d, BLN_EN[m - 1], y, d, BLN[m - 1], y)
def foto_b(b, besar=False):
    if not b['foto']:
        return f'<span class="bf rusak"><i class="bf-k" aria-hidden="true">{tile1("bintang", "#FFE3DB", "#FF5436")}</i></span>'
    return f'<span class="bf" data-warna><img src="{e(b["foto"])}" alt="" referrerpolicy="no-referrer" loading="{"eager" if besar else "lazy"}" decoding="async"><i class="bf-k" aria-hidden="true">{tile1("bintang", "#FFE3DB", "#FF5436")}</i></span>'
def kartu_b(b, akar=''):
    return f'<article class="bk rv"><a class="bk-a" href="{akar}berita/{b["slug"]}.html">{foto_b(b)}<span class="bk-m">{tgl(b["tgl"])} · {e(b["media"])}</span><h3 data-en="{e(b["judul_en"])}">{b["judul"]}</h3><span class="bk-go">{t("Baca ringkasan", "Read the summary")}{ARROW}</span></a></article>'
berita = f"""
<!-- ============ BERITA ============ -->
<section class="sec berita27" id="berita">
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Gimnastik Jawa Barat', 'West Java gymnastics')} <em data-en="in the news.">dalam berita.</em></h2>
      <a class="btn btn-ghost" href="berita/">{t('Semua berita', 'All news')}{ARROW}</a>
    </div>
    <div class="bks">{''.join(kartu_b(b) for b in [x for x in BERITA if x['foto']][:4])}</div>
  </div>
</section>
"""
def hal_berita(judul, isi, aktif=''):
    return f"""<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{judul} · Gimnastik Indonesia (GI) Jawa Barat</title>
<meta name="theme-color" content="#ffffff">
<link rel="icon" type="image/png" href="../assets/img/gi/ikon/favicon.png">
<link rel="apple-touch-icon" href="../assets/img/gi/ikon/apple-touch-icon.png">
<link rel="preload" as="font" type="font/woff2" crossorigin href="../assets/fonts/hanken-grotesk-latin-wght-normal.woff2">
<link rel="stylesheet" href="../assets/css/landing.css?v=2412t">
<link rel="stylesheet" href="../assets/css/gi-2027.css?v=0102n">
<link rel="stylesheet" href="../assets/css/gi-nav.css?v={NAV_V}">
</head>
<body class="gi27 hal-berita">
{nav_html('berita', 'berita')}
<main id="main">
{isi}
</main>
<footer class="footer"><div class="footer-bottom">
  <span>© 2027 Gimnastik Indonesia (GI) Jawa Barat</span>
  <span>{t('Ringkasan ditulis oleh GI Jawa Barat. Foto dan artikel asli milik media masing-masing.', 'Summaries are written by GI West Java. Photos and original articles belong to their outlets.')}</span>
</div></footer>
<script src="../assets/js/gi-berita.js?v=0101h"></script>
<script src="../assets/js/gi-nav.js?v={NAV_V}"></script>
</body>
</html>
"""
def tulis_berita():
    d = R / 'berita'; d.mkdir(exist_ok=True)
    daftar = f"""<section class="sec"><div class="wrap">
  <div class="sec-head"><h1 class="h2">{t('Gimnastik Jawa Barat', 'West Java gymnastics')} <em data-en="in the news.">dalam berita.</em></h1>
  <p class="lead" data-en="Short summaries in our own words. Each one links to the original article.">Ringkasan singkat dengan kata-kata kami sendiri. Setiap ringkasan menaut ke artikel aslinya.</p></div>
  <div class="bks bks-semua">{''.join(kartu_b(b, '../') for b in BERITA)}</div>
</div></section>"""
    (d / 'index.html').write_text(hal_berita('Berita', daftar, 'daftar'))
    for k, b in enumerate(BERITA):
        lain = [x for x in BERITA if x is not b and x['foto']][:3]
        isi = f"""<article class="sec ba"><div class="wrap ba-in">
  <a class="ba-kembali" href="./">{ARROW}<span data-en="All news">Semua berita</span></a>
  <p class="ba-m">{tgl(b['tgl'])} · {e(b['kota'])}</p>
  <h1 data-en="{e(b['judul_en'])}">{b['judul']}</h1>
  <figure class="ba-f"{(' style="max-width:%dpx"' % b['lebar']) if b.get('lebar') else ''}>{foto_b(b, True)}<figcaption>{(t('Foto:', 'Photo:') + ' ' + e(b['kredit'])) if b['foto'] else t('Foto tersedia di artikel asli.', 'The photo is in the original article.')}</figcaption></figure>
  <div class="ba-isi">{''.join(f'<p data-en="{e(y)}">{x}</p>' for x, y in zip(b['isi'].split(chr(10) * 2), b['isi_en'].split(chr(10) * 2)))}</div>
  <div class="ba-asal">
    <p><small data-en="Source">Sumber</small><b>{e(b['media'])}</b>{('<span>' + e(b['penulis']) + '</span>') if b['penulis'] else ''}</p>
    <a class="btn btn-utama" href="{e(b['url'])}" target="_blank" rel="noopener">{t('Baca artikel asli', 'Read the original article')}{chip(OUT)}</a>
  </div>
</div></article>
<section class="sec mist"><div class="wrap"><div class="sec-head"><h2 class="h2" data-en="More news">Berita lainnya</h2></div><div class="bks">{''.join(kartu_b(x, '../') for x in lain)}</div></div></section>"""
        (d / (b['slug'] + '.html')).write_text(hal_berita(b['judul'], isi))
    print('berita', len(BERITA))

# ---------- revisi kedua (1 Jan 2027): satu layar per bagian, pita kembali, tautan lama yang masih relevan saja ----------
head = re.sub(r'<ul class="nav-links" id="nav-links">.*?</ul>', '''<ul class="nav-links" id="nav-links">
      <li><a href="#disiplin" data-en="Disciplines">Disiplin</a></li>
      <li><a href="#jabar-open">Jabar Open</a></li>
      <li><a href="#momen" data-en="Moments">Momen</a></li>
      <li><a href="#berita" data-en="News">Berita</a></li>
      <li><a href="hasil.html" data-en="Results">Hasil</a></li>
      <li><a href="#mitra" data-en="Partners">Mitra</a></li>
      <li><a href="#kontak" data-en="Contact">Kontak</a></li>
    </ul>''', head, flags=re.S)
head = re.sub(r'\s*<a href="status.html" class="nav-status"[^>]*>.*?</a>', '', head)
hero = hero.replace('<section class="h27" id="top">', '<section class="h27 penuh" id="top">')

# sertifikat: satu bidang merah-oranye penuh, tepat di bawah pembuka
cert = f'''
<!-- ============ PENGUMUMAN SERTIFIKAT: bidang merah-oranye ============ -->
<section class="sec layar cert27" id="pengumuman-sertifikat" aria-labelledby="ct-title">
<svg class="c27-pita" viewBox="0 0 1440 700" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><path d="M-40 610H960C1100 610 1150 500 1085 430C1020 362 908 408 926 500C942 586 1040 610 1150 610H1256A110 110 0 0 0 1366 500V150" fill="none" stroke="#fff" stroke-width="20" stroke-linejoin="round"/><g fill="#fff">{''.join('<rect x="1356" y="54" width="20" height="36" transform="rotate(%d 1366 112)"/>' % (k * 45) for k in range(8))}</g></svg>
  <div class="c27-kp" aria-hidden="true">{''.join(tile1(n, a, b) for n, a, b in (('seperempat', '#FF6A4F', '#FF8A73'), ('bulat', '#13284A', '#FF5436'), ('setengah', '#FF6A4F', '#FFE3DB'), ('diagonal', '#FF6A4F', '#FF8A73'), ('lengkung', '#FFE3DB', '#FF5436'), ('balok', '#FF6A4F', '#FF8A73'), ('bintang', '#13284A', '#E9C46F')))}</div>
  <div class="wrap c27-in">
    <div class="rv">
      <h2 class="h2" id="ct-title">{t('Sertifikat', 'Certificates')} <em data-en="cannot be downloaded yet.">belum dapat diunduh.</em></h2>
      <p class="lead"><span data-en="Jabar Open 2026 certificates are waiting to be issued by">Sertifikat Jabar Open 2026 sedang menunggu penerbitan dari</span> <b>Puspreska</b>. <span data-en="No date has been set. Once issued, they can be downloaded from the">Tanggalnya belum ditetapkan. Begitu terbit, sertifikat dapat diunduh dari halaman</span> <a href="hasil.html" data-en="Results">Hasil</a> <span data-en="page, and we will announce it here and on Instagram">dan kami umumkan di sini serta di Instagram</span> <b>@gimnastikjabar</b>.</p>
      <div class="btns"><a class="btn btn-putih" href="faq.html#sertifikat">{t('Baca di FAQ', 'Read the FAQ')}</a></div>
    </div>
    <aside class="c27-cat rv d1">{tile1('seperempat', '#FFE3DB', '#FF5436', 'kp1 c27-sudut')}
      <figure><img src="assets/img/brand/puspresnas-lama.webp" alt="Logo lama Puspresnas: Kemendikdasmen, Pusat Prestasi Nasional" width="900" height="168" loading="lazy"><figcaption data-en="Old logo (Puspresnas)">Logo lama (Puspresnas)</figcaption></figure>
      <b data-en="Puspreska, formerly Puspresnas">Puspreska, dahulu Puspresnas</b>
      <p><b>Puspreska</b> <span data-en="(Centre for Achievement Development and Character Building) is the new name of">(Pusat Pengembangan Prestasi dan Pembinaan Karakter) adalah nama baru dari</span> <b>Puspresnas</b> <span data-en="(National Achievement Centre), Ministry of Primary and Secondary Education.">(Pusat Prestasi Nasional), Kementerian Pendidikan Dasar dan Menengah.</span></p>
      <ul>
        <li><a href="https://balaibahasajateng.kemendikdasmen.go.id/2026/10/dorong-apresiasi-talenta-murid-balai-bahasa-provinsi-jawa-tengah-gelar-webinar-dari-panggung-ftbi-ke-kurasi-puspreska/" target="_blank" rel="noopener" data-en="About the name change (Balai Bahasa Jateng, Kemendikdasmen)">Info perubahan nama (Balai Bahasa Jateng, Kemendikdasmen)</a></li>
        <li><a href="https://bkhm.kemendikdasmen.go.id/wp-content/uploads/2026/06/SALINAN_PERMEN_13_2026_OTK_KEMENDIKDASMEN.pdf" target="_blank" rel="noopener" data-en="Ministerial Regulation No. 13 of 2026 (PDF)">Permendikdasmen No. 13 Tahun 2026 (PDF)</a></li>
      </ul>
    </aside>
  </div>
</section>
'''

# disiplin: foto bernada navy, rincian muncul sebagai lapisan pudar di dalam kartu yang sama
def dis(key, foto, nama, en, baris_id, baris_en, isi):
    return f'''<article class="dc rv">
        <img class="dc-f" src="assets/img/gi/disiplin/{foto}.webp" srcset="assets/img/gi/disiplin/{foto}-560.webp 560w, assets/img/gi/disiplin/{foto}.webp 900w" sizes="(max-width:900px) 92vw, 30vw" alt="" width="900" height="1125" loading="lazy">
        <div class="dc-isi" id="dc-{key}"><dl>{isi}</dl></div>
        <span class="dc-ik">{ikon(key)}</span>
        <div class="dc-t">
          <h3 data-en="{en}">{nama}</h3>
          <p data-en="{e(baris_en)}">{baris_id}</p>
          <button class="dc-tb" type="button" aria-expanded="false" aria-controls="dc-{key}">{t('Rincian', 'Details')}<i class="tog" aria-hidden="true"></i></button>
        </div>
      </article>'''
m = re.search(r"<div class=\"dcs\">\n(.*?)\n    </div>", disiplin, re.S)
disiplin = disiplin.replace('class="sec dis27"', 'class="sec layar dis27"')
# revisi keenam: di ponsel kartu disiplin berjajar ke samping; tiga garis kecil menunjukkan posisi
disiplin = disiplin.replace('\n    </div>\n  </div>\n</section>', '\n    </div>\n    <div class="dc-bar" aria-hidden="true"><i class="on"></i><i></i><i></i></div>\n  </div>\n</section>')
assert 'dc-bar' in disiplin
disiplin = re.sub(r'<details class="dc-more"><summary>.*?</summary><dl>(.*?)</dl></details>', r'<button class="dc-tb" type="button" aria-expanded="false">' + t('Rincian', 'Details') + r'<i class="tog" aria-hidden="true"></i></button>', disiplin, flags=re.S) if False else disiplin
def _dc(mm):
    isi = mm.group(1); return '<div class="dc-isi"><dl>' + isi + '</dl></div>'
disiplin = re.sub(r'(<span class="dc-ik">.*?</span>)(\s*<div class="dc-t">.*?)<details class="dc-more"><summary>(.*?)</summary><dl>(.*?)</dl></details>',
                  lambda mm: '<div class="dc-isi"><dl>' + mm.group(4) + '</dl></div>' + mm.group(1) + mm.group(2) + '<button class="dc-tb" type="button" aria-expanded="false">' + mm.group(3) + '</button>', disiplin, flags=re.S)
assert disiplin.count('dc-tb') == 3 and 'dc-more' not in disiplin

# Jabar Open 2026: foto atlet utuh yang memudar ke navy, angka sebagai teks biasa
def hrow(k, idn, en, n, c):
    ext = (' · ' + t('26 tim', '26 teams')) if k == 'WAG' else ''
    return f'''<a class="hr" href="hasil.html#{k}"><span class="hr-ik">{ikon(IK[k])}</span><b data-en="{e(en)}">{idn}</b><span class="hr-n"><strong>{f"{n:,}".replace(",", ".")}</strong> {t('atlet', 'athletes')} · {c} {t('kategori', 'categories')}{ext}</span><span class="hr-go">{t('Lihat hasil', 'See results')}{chip()}</span></a>'''
def pill(href, idn, en):
    return '<a class="pl27" href="%s">%s%s</a>' % (href, t(idn, en), AST)
hub = f'''
<!-- ============ JABAR OPEN 2026: hasil per disiplin ============ -->
<section class="sec layar jo27 terang" id="jabar-open">
  <div class="jo-foto" aria-hidden="true"><img src="assets/img/sched/jadwal.webp" srcset="assets/img/sched/jadwal-600.webp 600w, assets/img/sched/jadwal.webp 1100w" sizes="(max-width:900px) 100vw, 44vw" alt="" width="1100" height="1375" loading="lazy"></div>
  <div class="wrap jo-in">
    <div class="jo-isi">
      <div class="rv">
        <h2 class="h2"><span data-n="1134">1.134</span> {t('atlet,', 'athletes,')} <em><span data-n="80">80</span> {t('klub,', 'clubs,')} <span data-n="14">14</span> {t('provinsi.', 'provinces.')}</em></h2>
        <p class="lead" data-en="Jabar Open 2026: six competition days at Gymnasium Arcamanik, Bandung, 13–20 December 2026. Every score, medal and card stays open here.">Jabar Open 2026: enam hari pertandingan di Gymnasium Arcamanik, Bandung, 13–20 Desember 2026. Semua nilai, medali, dan kartu tetap terbuka di sini.</p>
      </div>
      <div class="hrs rv d1">{''.join(hrow(*d) for d in DISC)}</div>
      <div class="pls rv d2">{pill('hasil.html#kartu', 'Kartu prestasi', 'Achievement card')}{pill('verifikasi.html', 'Verifikasi sertifikat', 'Certificate check')}{pill('atlet.html', 'Cari atlet', 'Find an athlete')}{pill('#arsip', 'Kategori dan biaya 2026', '2026 categories and fees')}</div>
    </div>
  </div>
</section>
'''

# momen: latar navy, terus bergerak, satu layar
hari = ''.join(f'''<a class="bh-h" href="{DRV}{fo}" target="_blank" rel="noopener"><small>{t('Hari', 'Day')} {h}</small><b data-en="{e(den.split("'")[0].replace('Men', 'Artistic').replace('Women', 'Artistic'))}">{did.split(' ')[0]}</b></a>''' for h, tid, ten, did, den, ft, fo in DAYS)
_sub = 'Permintaan menurunkan foto'
_isi = '(LENGKAPI SEMUA BAGIAN DALAM KURUNG, LALU HAPUS BARIS INI SEBELUM MENGIRIM)\n\nHalo Gimnastik Indonesia Jawa Barat,\n\nSaya meminta foto berikut diturunkan dari situs.\n\nNama atlet di foto: (NAMA ATLET)\nNama saya dan hubungan dengan atlet: (NAMA ANDA, MISALNYA ORANG TUA ATAU PELATIH)\nNomor WhatsApp untuk verifikasi: (NOMOR WHATSAPP ANDA)\nLetak foto: (HARI KE BERAPA ATAU TAUTAN FOTO)\nPosisi atlet di foto: (MISALNYA KIRI, TENGAH, ATAU WARNA BAJU)\n\nTerima kasih.'
_sub_en = 'Photo removal request'
_isi_en = '(FILL IN EVERY PART IN BRACKETS, THEN DELETE THIS LINE BEFORE SENDING)\n\nHello Gimnastik Indonesia Jawa Barat,\n\nPlease remove the following photo from the site.\n\nAthlete in the photo: (ATHLETE NAME)\nMy name and relation to the athlete: (YOUR NAME, FOR EXAMPLE PARENT OR COACH)\nWhatsApp number for verification: (YOUR WHATSAPP NUMBER)\nWhere the photo appears: (WHICH DAY OR THE PHOTO LINK)\nWhere the athlete is in the photo: (FOR EXAMPLE LEFT, CENTRE, OR SHIRT COLOUR)\n\nThank you.'
from urllib.parse import quote as _q
def _mailto(su, isi): return 'mailto:' + EMAIL + '?subject=' + _q(su) + '&body=' + _q(isi)
momen = f'''
<!-- ============ MOMEN: dinding foto miring yang terus bergerak ============ -->
<section class="sec layar momen" id="momen">
  <span id="kenangan"></span><span id="dokumentasi"></span>
  <div class="mo-latar" aria-hidden="true">{tile1('bulat', 'none', '#fff', 'kp1 mo-k k1')}{tile1('lengkung', 'none', '#fff', 'kp1 mo-k k2')}{tile1('bintang', 'none', '#fff', 'kp1 mo-k k3')}</div>
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Momen yang', 'The moments that')} <em data-en="brought us here.">membawa kita ke sini.</em></h2>
      <p class="lead" data-en="Thirty of about 4,800 official photos. Tap one to open it.">Tiga puluh dari sekitar 4.800 foto resmi. Ketuk satu foto untuk membukanya.</p>
    </div>
  </div>
  <div class="mw" id="mw"><div class="mw-plane">{baris(0)}{baris(1)}{baris(2)}</div></div>
  <div class="wrap">
    <div class="m-kaki rv">
      <div class="bh" id="bh">
        <a class="bh-semua" href="{DRV}1ongIx0DxuW69U7-p3AZ7FGPzO-t_r8qb" target="_blank" rel="noopener">{t('Buka semua foto', 'Open all photos')}{AST}</a>
        <button class="bh-plus" type="button" aria-expanded="false" aria-controls="bh-hari" aria-label="Pilih per hari" data-en-label="Choose a day"><i aria-hidden="true"></i></button>
        <div class="bh-hari" id="bh-hari">{hari}</div>
      </div>
      <p class="m-cat"><span data-en="Not comfortable with your photo being shown?">Tidak nyaman fotomu ditampilkan?</span> <a data-turun href="{_mailto(_sub, _isi)}" data-href-en="{_mailto(_sub_en, _isi_en)}" data-href-id="{_mailto(_sub, _isi)}" data-en="Ask us to take it down">Minta foto diturunkan</a></p>
    </div>
  </div>
</section>
'''
tk = tk.replace('class="sec tk"', 'class="sec layar tk"')
_a, _b = tk.index('<div class="peek">'), tk.index('</div>\n    </div>\n    <details class="more tk-semua">')
tk = tk[:_a] + f'''<div class="tk-dua">
        <figure class="tk-f"><div class="peek">
          <img class="zoomable" data-k="1" src="assets/img/terima-kasih/slide_02_T.webp?v=q" alt="Slide huruf T" width="540" height="720" loading="lazy">
          <img class="zoomable" data-k="0" src="assets/img/terima-kasih/slide_01_cover.webp?v=q" alt="Sampul THANK YOU" width="540" height="720" loading="lazy">
        </div><figcaption><b data-en="Thank-you card">Kartu terima kasih</b><small data-en="Find your name on the left.">Cari namamu di kolom pencarian.</small></figcaption></figure>
        <figure class="tk-f"><a class="tk-kp" href="hasil.html#kartu"><img src="assets/img/hasil/contoh-kartu.webp" alt="Contoh kartu prestasi: medali, nama atlet, dan nilai" width="540" height="960" loading="lazy"></a>
        <figcaption><b data-en="Achievement card">Kartu prestasi</b><small data-en="Your medals and scores on one card.">Medali dan nilaimu dalam satu kartu.</small><a class="tk-go" href="hasil.html#kartu">{t('Buat kartu prestasi', 'Make an achievement card')}{AST}</a></figcaption></figure>
      ''' + tk[_b:]
tk = tk.replace('<em data-en="one Jabar Open.">satu Jabar Open.</em></h2>', '<em data-en="one Jabar Open.">satu Jabar Open.</em>&#8288;' + AST + '</h2>')
tk = tk.replace('<span data-en="Find your name, then save your thank-you card for Instagram Stories.">Cari namamu, lalu simpan kartu terima kasihmu untuk Cerita Instagram.</span>', '<span data-en="Find your name and save your thank-you card, or make an achievement card with your medals and scores.">Cari namamu dan simpan kartu terima kasihmu, atau buat kartu prestasi berisi medali dan nilaimu.</span>')
assert 'tk-dua' in tk and 'Buat kartu prestasi' in tk

# jeda: satu kalimat dan satu pita panjang, dari kiri, satu lingkaran, naik ke bintang
_lengan = ''.join('<rect x="1169" y="60" width="22" height="57.6" transform="rotate(%d 1180 150)"/>' % (k * 45) for k in range(8))
jeda = f"""
<!-- ============ JEDA: ruang bernapas, pita panjang ============ -->
<section class="sec layar jeda27" id="napas" aria-label="Satu gerakan, tanpa putus.">
  <div class="wrap"><p class="jd-kata"><b data-en="One movement,">Satu gerakan,</b> <span data-en="unbroken.">tanpa putus.</span></p></div>
  <div class="jd-pita" aria-hidden="true"><div class="jd-buka"><div class="jd-dlm"><svg viewBox="0 0 1440 620" preserveAspectRatio="xMidYMax slice"><path d="M-40 520H600C760 520 800 400 730 330C660 262 540 310 560 410C578 500 690 520 800 520H1080A100 100 0 0 0 1180 420V226" fill="none" stroke="#FF5436" stroke-width="22" stroke-linejoin="round"/></svg></div></div>
    <svg class="jd-bt" viewBox="0 0 1440 620" preserveAspectRatio="xMidYMax slice"><g fill="#FF5436">{_lengan}</g></svg></div>
</section>
"""

# tentang: angka besar, kartu semboyan dihias pola keping
tentang = sec('tentang')
tentang = re.sub(r'\s*<img class="deco dc[34][^>]*>', '', tentang)
tentang = re.sub(r'<span class="no">0(\d)</span>', r'<span class="pn" aria-hidden="true">\1</span>', tentang)
_pola = '<span class="mt-pola" aria-hidden="true">' + ''.join(tile1(MAKNA[(k * 3 + 1) % 7][0], *(('#FF5436', '#FFFFFF') if k == 5 else [('#F1F2F4', '#D9DCE1'), ('#E3E5E9', '#C8CCD3'), ('#D9DCE1', '#F1F2F4')][k % 3])) for k in range(12)) + '</span>'
tentang = tentang.replace('<blockquote>', _pola + '<blockquote>').replace('class="sec cause"', 'class="sec layar mist cause"')

# potensi: lima pesenam (gambar AI), sorot berpindah
POT = [('Belajar jatuh dengan aman', 'Learning to fall safely'), ('Berani tampil di depan juri', 'Brave enough to face the judges'), ('Naik satu level tiap musim', 'One level up each season'),
       ('Membawa nama klub dan daerah', 'Carrying the club and the region'), ('Menuju panggung nasional', 'On the way to the national stage')]
KONF = ''.join('<i style="--x:%d%%;--d:%.1fs;--t:%.1fs;--s:%d">%s</i>' % ((k * 37 + 5) % 97, -(k * 1.7 % 11), 9 + (k * 5 % 7), 10 + (k * 7 % 12), tile1(MAKNA[k % 7][0], *WARNA[(k * 3) % 7])) for k in range(14))
potensi = f"""
<!-- ============ POTENSI: yang kecil hari ini ============ -->
<section class="sec layar potensi" id="potensi">
  <div class="pt-konf" aria-hidden="true">{KONF}</div>
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Yang kecil hari ini,', 'Small today,')} <em data-en="champions tomorrow.">juara nanti.</em></h2>
      <p class="lead"><strong data-n="677">677</strong> <span data-en="of the 1,134 athletes at Jabar Open 2026 were not yet 10 years old.">dari 1.134 atlet Jabar Open 2026 belum genap 10 tahun.</span></p>
    </div>
    <div class="pt-row" id="pt-row">{''.join(f'<button type="button" class="pt-k" aria-pressed="false" data-id="{e(idn)}" data-en2="{e(en)}" aria-label="{e(idn)}"><img src="assets/img/gi/potensi/p{k + 1}.webp" alt="" width="682" height="908" loading="lazy"></button>' for k, (idn, en) in enumerate(POT))}</div>
    <p class="pt-kal" id="pt-kal" aria-live="polite"></p>
    <p class="pt-cat" data-en="Illustrations made with AI, not real athletes.">Ilustrasi dibuat dengan AI, bukan atlet sungguhan.</p>
  </div>
</section>
"""

# mitra: satu layar, bidang merah muda, proposal PDF
def bentuk(n, k, judul, en, isi, isi_en):
    return f'<li>{tile1(n, *WARNA[k])}<b data-en="{e(en)}">{judul}</b></li>'
mitra = f'''
<!-- ============ MITRA: kemitraan dengan GI Jawa Barat, sepanjang tahun ============ -->
<section class="sec layar mitra27" id="mitra">
  <div class="wrap mt-in">
    <div class="mt-kiri rv">
      <h2 class="h2">{t('Bermitra dengan gimnastik Jawa Barat,', 'Partner with West Java gymnastics,')} <em data-en="all year round.">sepanjang tahun.</em></h2>
      <p class="lead" data-en="Jabar Open is one stage among several. For 2027 we are preparing more than one event a year. The programme is still awaiting board approval.">Jabar Open hanyalah satu dari beberapa panggung. Untuk 2027 kami menyiapkan lebih dari satu kegiatan dalam setahun. Programnya masih menunggu pengesahan pengurus.</p>
      <ul class="bentuk">
        {bentuk('bintang', 1, 'Kejuaraan terbuka', 'Open championship', '', '')}{bentuk('setengah', 2, 'Pertunjukan publik', 'Public showcases', '', '')}{bentuk('lengkung', 0, 'Kampanye digital', 'Digital campaigns', '', '')}{bentuk('bulat', 4, 'Merchandise dan program sosial', 'Merchandise and social programme', '', '')}
      </ul>
      <dl class="mt-angka">
        <div><dd data-n="1134">1.134</dd><dt data-en="athletes at Jabar Open 2026">atlet di Jabar Open 2026</dt></div>
        <div><dd data-n="80">80</dd><dt data-en="clubs from 14 provinces">klub dari 14 provinsi</dt></div>
        <div><dd><span data-n="395">395</span> <span data-en="k">ribu</span></dd><dt data-en="Instagram views in 30 days (29 Nov–28 Dec 2026)">tayangan Instagram, 30 hari (29 Nov–28 Des 2026)</dt></div>
      </dl>
      <a class="btn btn-ghost mt-pdf" href="assets/doc/proposal-kemitraan-jabar-open-2026.pdf" target="_blank" rel="noopener">{t('Proposal kemitraan Jabar Open 2026 (PDF)', 'Jabar Open 2026 partnership proposal (PDF)')}{OUT}</a>
    </div>
    <div class="p-form rv d1">
      {form}
      <p class="p-alt"><span data-en="Or write to">Atau tulis ke</span> <a href="mailto:{EMAIL}">{EMAIL}</a></p>
    </div>
  </div>
</section>
'''
kontak = kontak.replace('class="sec mist kontak27"', 'class="sec layar kontak27"')

# arsip: jelas sebagai acuan 2026, semua rincian terlipat
arsip = f'''
<!-- ============ ARSIP JABAR OPEN 2026: acuan, bukan pendaftaran ============ -->
<section class="sec layar mist arsip" id="arsip">
  <span id="info"></span><span id="tutorial"></span><span id="penutupan"></span><span id="kategori"></span><span id="jadwal"></span><span id="biaya"></span>
  <div class="wrap">
    <div class="sec-head rv">
      <h2 class="h2">{t('Arsip', 'The')} <em data-en="Jabar Open 2026 archive.">Jabar Open 2026.</em></h2>
      <p class="lead" data-en="Kept as a reference. Registration is closed; the categories and fees below are those of Jabar Open 2026, not of a coming event.">Disimpan sebagai acuan. Pendaftaran sudah ditutup; kategori dan biaya di bawah adalah milik Jabar Open 2026, bukan kegiatan mendatang.</p>
    </div>
    <dl class="ar-fakta rv">
      <div><dt data-en="Dates">Waktu</dt><dd data-en="12–20 December 2026">12–20 Desember 2026</dd></div>
      <div><dt data-en="Venue">Lokasi</dt><dd>Gymnasium Arcamanik, Jl. Pacuan Kuda 15b, Bandung</dd></div>
      <div><dt data-en="Entry">Peserta</dt><dd data-en="Through clubs, schools or regional bodies, including from abroad">Lewat klub, sekolah, atau pengkab/pengkot, termasuk dari luar negeri</dd></div>
      <div><dt data-en="Rules">Peraturan</dt><dd data-en="FIG CoP 2025–2028 · TR 2025 · ALP without bonus">CoP FIG 2025–2028 · TR 2025 · ALP tanpa bonus</dd></div>
    </dl>
    <div class="ar-lipat rv d1">
      {''.join(kat_blok(*d) for d in DISC)}
      <details class="ar-d" data-anim="1"><summary><span class="hr-ik">{tile1('balok', '#FFE3DB', '#13284A')}</span><b data-en="Agenda 2026">Agenda 2026</b><small data-en="12–20 December">12–20 Desember</small><i class="tog" aria-hidden="true"></i></summary>
        <div class="ags">
          {ag('12–15', 'Artistik Putra dan Putri', "Men's and Women's Artistic", [('Sab, 12', 'Sat, 12', 'Podium training, 4 sesi', 'Podium training, 4 sessions'), ('Min, 13', 'Sun, 13', 'Kompetisi, sesi 1–3', 'Competition, sessions 1–3'), ('Sen, 14', 'Mon, 14', 'Kompetisi, sesi 4–6', 'Competition, sessions 4–6'), ('Sel, 15', 'Tue, 15', 'Kompetisi, sesi 7–9', 'Competition, sessions 7–9')])}
          {ag('16–18', 'Ritmik', 'Rhythmic', [('Rab, 16', 'Wed, 16', 'Podium training dan rapat juri', 'Podium training and judges meeting'), ('Kam, 17', 'Thu, 17', 'KU 9–10, KU 5–6, KU 11–12', 'KU 9–10, KU 5–6, KU 11–12'), ('Jum, 18', 'Fri, 18', 'KU 7–8 dan Junior', 'KU 7–8 and Junior')])}
          {ag('19–20', 'Aerobik', 'Aerobic', [('Sab, 19', 'Sat, 19', 'Latihan resmi dan technical meeting', 'Official training and technical meeting'), ('Min, 20', 'Sun, 20', 'Pembukaan, pertandingan, penyerahan medali', 'Opening, competition, medal ceremony')])}
        </div>
      </details>
      <details class="ar-d" data-anim="1"><summary><span class="hr-ik">{tile1('bulat', '#FFE3DB', '#FF5436')}</span><b data-en="2026 entry fees">Biaya pendaftaran 2026</b><small data-en="for reference">sebagai acuan</small><i class="tog" aria-hidden="true"></i></summary>
        <ul class="ar-biaya">{''.join('<li><span><b data-en="%s">%s</b>%s</span><strong>%s</strong></li>' % (e(en), idn, ('<small data-en="%s">%s</small>' % (e(cen), cid)) if cid else '', rp) for idn, en, cid, cen, rp in BIAYA)}</ul>
        <p class="ar-cat" data-en="Jabar Open 2026 fees, per athlete unless stated. Registration closed on 30 November 2026.">Biaya Jabar Open 2026, per atlet kecuali disebutkan lain. Pendaftaran ditutup 30 November 2026.</p>
      </details>
    </div>
  </div>
</section>
'''

# kaki: alamat cukup di bagian Kontak
footer = re.sub(r'\s*<div class="f-addr">.*?</div>\n(?=\s*<div class="f-links">)', '\n', footer, flags=re.S)
footer = re.sub(r'<ul>\s*<li><a href="hasil.html".*?</ul>', '''<ul>
        <li><a href="hasil.html" data-en="Results">Hasil</a></li>
        <li><a href="hasil.html#kartu" data-en="Achievement card">Kartu prestasi</a></li>
        <li><a href="verifikasi.html" data-en="Certificate check">Verifikasi sertifikat</a></li>
        <li><a href="atlet.html" data-en="Athletes">Atlet</a></li>
        <li><a href="berita/" data-en="News">Berita</a></li>
        <li><a href="#mitra" data-en="Partnership">Kemitraan</a></li>
        <li><a href="#arsip" data-en="2026 archive">Arsip 2026</a></li>
        <li><a href="mailto:%s">%s</a></li>
      </ul>''' % (EMAIL, EMAIL), footer, flags=re.S)
footer = footer.replace('<script src="assets/js/ticker.js?v=1511b"></script>\n', '').replace('<script src="assets/js/faq-widget.js?v=1512b"></script>\n', '')
assert 'f-addr' not in footer and 'ticker' not in footer
berita = berita.replace('class="sec berita27"', 'class="sec layar berita27"')

def bersih(x):
    x = re.sub(r'\s*<p class="eyebrow"[^>]*>.*?</p>', '', x)
    return x
tentang = bersih(tentang)
# ---------- revisi keempat (1 Jan 2027): palet Jabar Open (putih, abu, navy, emas; oranye hanya aksen) ----------
head = head.replace('<body class="gi27">', '<body class="gi27 pal-jo">')
# sertifikat: kembali putih, pola titik lama diganti keping Formasi
cert = re.sub(r'<svg class="c27-pita".*?</svg>\s*', '', cert, flags=re.S)
cert = re.sub(r'<div class="c27-kp" aria-hidden="true">.*?</div>\n', '', cert, flags=re.S)
cert = re.sub(r'<svg class="kp1 c27-sudut".*?</svg>', '', cert, flags=re.S)
_pola28 = '<div class="c28-pola" aria-hidden="true">' + ''.join(tile1(MAKNA[(k * 3 + 2) % 7][0], *(('#13284A', '#E9C46F') if k == 3 else ('#FF5436', '#FFFFFF') if k == 10 else [('#EEF2F8', '#DCE3EF'), ('#E3E9F3', '#CBD5E6'), ('#DCE3EF', '#EEF2F8')][k % 3])) for k in range(15)) + '</div>'
cert = cert.replace('<div class="wrap c27-in">', '<div class="wrap"><div class="c28 rv">' + _pola28 + '<div class="c27-in">').replace('    </aside>\n  </div>\n</section>', '    </aside>\n  </div></div></div>\n</section>')
cert = cert.replace('class="sec layar cert27"', 'class="sec layar cert27 cert28"').replace('<a class="btn btn-putih" href="faq.html#sertifikat">' + t('Baca di FAQ', 'Read the FAQ') + '</a>', '<a class="btn btn-utama" href="faq.html#sertifikat">' + t('Baca di FAQ', 'Read the FAQ') + chip() + '</a>')
assert 'c28-pola' in cert and 'c27-sudut' not in cert and 'btn-utama' in cert and cert.count('</section>') == 1
# disiplin: tanpa kalimat di bawah nama, ikon pindah ke samping nama
disiplin = re.sub(r'(<span class="dc-ik">.*?</span>)(\s*)<div class="dc-t">\s*(<h3[^>]*>.*?</h3>)\s*<p[^>]*>.*?</p>', r'\2<div class="dc-t"><div class="dc-n">\1\3</div>', disiplin, flags=re.S)
assert disiplin.count('class="dc-n"') == 3
# Jabar Open: kartu prestasi sudah punya bagian sendiri di bawah
_n = hub.count('class="pl27"')
hub = re.sub(r'<a class="pl27" href="hasil\.html#kartu">.*?</a>', '', hub, count=1, flags=re.S)
assert hub.count('class="pl27"') == _n - 1
# kartu: pencarian di kiri dengan daftar tinggi, judul dan tiga kenang-kenangan di kanan
def _kn(cls, gambar, judul, en, ket, ket_en, tombol):
    return f'<figure class="kn {cls}"><div class="kn-g">{gambar}</div><figcaption><b data-en="{e(en)}">{judul}</b><small data-en="{e(ket_en)}">{ket}</small>{tombol}</figcaption></figure>'
_tk_semua = tk[tk.index('<details class="more tk-semua">'):tk.index('</details>') + 10]
tk = f'''
<!-- ============ KARTU: terima kasih, prestasi, grid foto ============ -->
<section class="sec layar tk tk28" id="terima-kasih">
  <div class="wrap">
    <div class="tk-box rv">
      <div class="tk-cari">
        <div class="find" role="search">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
          <input id="q" type="search" placeholder="Ketik nama atlet" data-en-ph="Type an athlete's name" autocomplete="off" enterkeyhint="search" aria-label="Cari nama atlet">
        </div>
        <ul class="res" id="res" aria-live="polite"></ul>
        <p class="empty" id="emp" hidden data-en="Name not found yet. Try the first name or the last name only.">Nama belum ditemukan. Coba ketik nama depan atau nama belakang saja.</p>
        <div class="tk-kosong"><span aria-hidden="true">{"".join("<i>%s</i>" % c for c in "THANKYOU")}</span><p data-en="Type at least two letters. Matching names appear here; tap one to open its card.">Ketik sedikitnya dua huruf. Nama yang cocok muncul di sini; ketuk satu untuk membuka kartunya.</p></div>
      </div>
      <div class="tk-kanan">
        <h2 class="h2">{t('Cari namamu,', 'Find your name,')} <em data-en="keep your card.">simpan kartumu.</em>&#8288;{AST}</h2>
        <p class="lead" data-en="Three keepsakes from Jabar Open 2026, sized for Instagram Stories.">Tiga kenang-kenangan Jabar Open 2026, seukuran Cerita Instagram.</p>
        <div class="kns">
          {_kn('k-tk', '<img class="zoomable" data-k="1" src="assets/img/terima-kasih/slide_02_T.webp?v=q" alt="Kartu terima kasih warna terang, huruf T" width="540" height="720" loading="lazy"><img class="zoomable" data-k="0" src="assets/img/terima-kasih/slide_01_cover.webp?v=q" alt="Kartu terima kasih warna navy" width="540" height="720" loading="lazy">', 'Kartu terima kasih', 'Thank-you card', 'Dua warna. Namamu ada di dalam hurufnya.', 'Two colours. Your name is inside the letters.', '<a class="tk-go" href="#q" data-fokus="q">' + t('Cari namamu', 'Find your name') + '</a>')}
          {_kn('k-kp', '<img src="assets/img/gi/kartu/contoh-kartu-terang.webp?v=2" alt="Contoh kartu prestasi warna terang" width="540" height="960" loading="lazy"><img src="assets/img/gi/kartu/contoh-kartu-bara.webp?v=2" alt="Contoh kartu prestasi warna merah" width="540" height="960" loading="lazy"><img src="assets/img/hasil/contoh-kartu.webp" alt="Contoh kartu prestasi warna navy" width="540" height="960" loading="lazy">', 'Kartu prestasi', 'Achievement card', 'Tiga warna. Medali dan nilaimu.', 'Three colours. Your medals and scores.', '<a class="tk-go" href="hasil.html#kartu">' + t('Buat kartu', 'Make a card') + '</a>')}
          {_kn('k-gr', '<img src="assets/img/hasil/contoh-grid.webp" alt="Contoh grid foto Momen Jabar Open 2026" width="540" height="960" loading="lazy">', 'Grid foto', 'Photo grid', 'Untuk Add Yours di Instagram.', 'For Add Yours on Instagram.', '<a class="tk-go" href="hasil.html#grid">' + t('Buat grid', 'Make a grid') + '</a>')}
        </div>
      </div>
    </div>
    {_tk_semua}
  </div>
</section>
'''
hero = hero.replace('<span>Jabar Open 2026</span>{0}'.format(chip()), '<span>Jabar Open 2026</span>' + AST + chip())
assert hero.count('class="jo-t"') == 1
arsip = arsip.replace('Jabar Open 2026.</em></h2>', 'Jabar Open 2026.</em>&#8288;' + AST + '</h2>')
# jeda: pita latar berjalan tanpa henti dan deret keping di dasar
def _ulang(seg, n=3, w=1440):
    return ' '.join(re.sub(r'\{(-?\d+)\}', lambda m: str(int(m.group(1)) + k * w), seg) for k in range(n))
_pA = 'M{0} 380' + _ulang('C{180} 380 {260} 330 {440} 330C{600} 330 {700} 300 {650} 230C{596} 158 {480} 196 {494} 282C{510} 372 {640} 350 {800} 350C{1040} 350 {1200} 380 {1440} 380')
_pB = 'M{0} 470' + _ulang('C{200} 470 {280} 400 {480} 400C{680} 400 {760} 520 {960} 520C{1160} 520 {1240} 470 {1440} 470')
_pC = 'M{0} 300' + _ulang('C{240} 300 {360} 250 {600} 250C{840} 250 {900} 330 {1060} 330C{1220} 330 {1300} 300 {1440} 300')
_pA, _pB, _pC = (x.replace('{0}', '0') for x in (_pA, _pB, _pC))
def _pita(cls, d, warna, tebal):
    return f'<svg class="jd-r {cls}" viewBox="0 0 4320 620" preserveAspectRatio="none"><path d="{d}" fill="none" stroke="{warna}" stroke-width="{tebal}" stroke-linecap="round" stroke-linejoin="round"/></svg>'
_latar = '<div class="jd-latar" aria-hidden="true">' + _pita('r1', _pA, '#DDE1E8', 18) + _pita('r2', _pB, '#E9C46F', 10) + _pita('r3', _pC, '#13284A', 5) + '</div>'
_set = ''.join(tile1(MAKNA[(k * 3 + k // 7) % 7][0], *(('#13284A', '#E9C46F') if k % 11 == 4 else ('#FF5436', '#FFFFFF') if k % 11 == 9 else [('#F1F2F4', '#D9DCE1'), ('#E3E5E9', '#C8CCD3'), ('#D9DCE1', '#F1F2F4')][k % 3])) for k in range(33))
_mq = '<div class="jd-mq" aria-hidden="true"><div class="jd-mq-in">' + _set + _set + '</div></div>'
assert jeda.count('<div class="jd-pita" aria-hidden="true">') == 1 and jeda.count('</div>\n</section>') == 1
jeda = jeda.replace('<div class="jd-pita" aria-hidden="true">', _latar + '\n  <div class="jd-pita" aria-hidden="true">').replace('</div>\n</section>', '</div>\n  ' + _mq + '\n</section>')
# kemitraan: bidang emas, pola Formasi abu di sisi kanan
_pola_mt = '<div class="mt-pola28" aria-hidden="true">' + ''.join(tile1(MAKNA[(k * 3 + k // 4) % 7][0], *(('#13284A', '#FF5436') if k == 13 else [('#F1F2F4', '#D9DCE1'), ('#E3E5E9', '#C8CCD3'), ('#D9DCE1', '#F1F2F4'), ('#ECEEF1', '#CFD3DA')][(k + k // 4) % 4])) for k in range(36)) + '</div>'
assert mitra.count('<section class="sec layar mitra27" id="mitra">') == 1
mitra = mitra.replace('<section class="sec layar mitra27" id="mitra">', '<section class="sec layar mitra27 emas" id="mitra">\n  ' + _pola_mt)
# ---------- revisi kelima (1 Jan 2027, malam): bagian kontak dengan peta menjadi kaki halaman ----------
_kaki_lama = re.search(r'<footer class="footer">.*?</footer>', footer, flags=re.S).group(0)
_konsol = re.search(r'<a class="f-console".*?</a>', _kaki_lama, flags=re.S).group(0)
_kredit = re.search(r'<span><span data-en="Built and maintained by">.*?</span>\s*(?=<a class="f-console")', _kaki_lama, flags=re.S).group(0).strip()
# revisi keenam: titik pemisah tetap menempel pada nama situs saat baris terlipat
_kredit6 = re.sub(r'</a>\s*·\s*(<a [^>]*>adjisena\.com</a>)', r'</a> <span class="k28-tk"><i>· </i>\1</span>', _kredit.replace('<span><span data-en="Built', '<span class="k28-kr"><span data-en="Built', 1))
assert 'k28-tk' in _kredit6 and 'k28-kr' in _kredit6
_bar = f"""
    <div class="k28-bar">
      <div class="k28-logo"><img class="kg" src="assets/img/logo-koni-gi.png?v=2" alt="KONI Jawa Barat dan Gimnastik Indonesia Jawa Barat" width="773" height="240" loading="lazy"><img class="jo" src="assets/img/brand/jabar-open.webp" alt="Jabar Open" width="360" height="246" loading="lazy"></div>
      <nav class="k28-nav" aria-label="Tautan"><a href="hasil.html" data-en="Results">Hasil</a><a href="hasil.html#kartu" data-en="Achievement card">Kartu prestasi</a><a href="verifikasi.html" data-en="Certificate check">Verifikasi sertifikat</a><a href="atlet.html" data-en="Athletes">Atlet</a><a href="berita/" data-en="News">Berita</a><a href="#mitra" data-en="Partnership">Kemitraan</a><a href="#arsip" data-en="2026 archive">Arsip 2026</a></nav>
    </div>
    <div class="k28-bawah"><span>© 2027 Gimnastik Indonesia (GI) Jawa Barat</span>{_kredit6}{_konsol}</div>
"""
assert kontak.count('<section class="sec layar kontak27" id="kontak">') == 1
kontak = kontak.replace('<section class="sec layar kontak27" id="kontak">', '<footer class="sec layar kontak27 kaki28" id="kontak">')
_i = kontak.rindex('  </div>\n</section>')
kontak = kontak[:_i] + _bar + '  </div>\n</footer>\n'
footer = footer.replace(_kaki_lama, kontak.strip())
# ---------- bab "Kilas balik Jabar Open 2026": pembuka, sertifikat, kartu, momen, arsip; pita bergerak menutupnya ----------
_h2_lama = re.search(r'<h2 class="h2">.*?</h2>\s*<p class="lead".*?</p>', hub, flags=re.S).group(0)
_h2_baru = f"""<h2 class="h2"><span data-en="Looking back:">Kilas balik</span> <em>Jabar Open 2026.&#8288;{AST}</em></h2>
        <p class="kl-angka"><span><b data-n="1134">1.134</b> <span data-en="athletes">atlet</span></span><span><b data-n="80">80</b> <span data-en="clubs">klub</span></span><span><b data-n="14">14</b> <span data-en="provinces">provinsi</span></span></p>
        <p class="lead" data-en="Six competition days at Gymnasium Arcamanik, Bandung, 13–20 December 2026. Every score, medal and card stays open here.">Enam hari pertandingan di Gymnasium Arcamanik, Bandung, 13–20 Desember 2026. Semua nilai, medali, dan kartu tetap terbuka di sini.</p>"""
hub = hub.replace(_h2_lama, _h2_baru)
_pola_kl = '<div class="kl-pola" aria-hidden="true">' + ''.join(tile1(MAKNA[(k * 3 + 1 + k // 7) % 7][0], *(('#13284A', '#E9C46F') if k % 13 == 6 else ('#FF5436', '#FFFFFF') if k % 13 == 11 else [('#E9EDF4', '#D5DCE8'), ('#DDE3EC', '#C6CFDD'), ('#D5DCE8', '#E9EDF4')][k % 3])) for k in range(30)) + '</div>'
_i = hub.rindex('</section>')
hub = hub[:_i] + '  ' + _pola_kl + '\n' + hub[_i:]
_tab = f'<div class="kl-rel" aria-hidden="true"><span class="kl-tab">{_AST}<span data-en="Looking back · Jabar Open 2026">Kilas balik · Jabar Open 2026</span></span></div>'
kilas = '\n<div class="kilas" id="kilas">\n' + _tab + hub + cert + tk + momen + arsip + '\n</div>\n'
_pdf_lama = re.search(r'<a class="btn btn-ghost mt-pdf" href="[^"]*"[^>]*><span data-en="[^"]*">[^<]*</span>', mitra).group(0)
mitra = mitra.replace(_pdf_lama, '<a class="btn btn-ghost mt-pdf" href="assets/doc/proposal-kemitraan-gi-jawa-barat.pdf?v=2" target="_blank" rel="noopener"><span data-en="Partnership proposal (PDF, in Indonesian)">Proposal kemitraan (PDF)</span>')
# sampul proposal (halaman 1 PDF yang sama) sebagai gambar kecil di samping tombolnya; tautan kedua ini disembunyikan dari pembaca layar karena tombolnya sudah ada
_pp = re.search(r'<a class="btn btn-ghost mt-pdf".*?</a>', mitra, re.S).group(0)
mitra = mitra.replace(_pp, '<div class="pp-baris"><a class="pp-sampul" href="assets/doc/proposal-kemitraan-gi-jawa-barat.pdf?v=2" target="_blank" rel="noopener" aria-hidden="true" tabindex="-1"><img src="assets/img/gi/proposal-sampul.webp" width="520" height="736" alt="" loading="lazy" decoding="async"></a>' + _pp + '</div>')
# ---------- spanduk di bawah pembuka: tiga kabar Jabar Open 2026 yang berganti pada selang tetap ----------
_SP = [  # tujuan, judul id, judul en, ajakan id, ajakan en
    ('hasil.html#kartu', 'Medalimu, ceritamu.', 'Your medals, your story.', 'Buat kartu prestasi', 'Make an achievement card'),
    ('#terima-kasih', 'Namamu ada di huruf THANK YOU.', 'Your name is inside THANK YOU.', 'Cari namamu', 'Find your name'),
    ('#momen', 'Satu arena, ratusan mimpi.', 'One arena, hundreds of dreams.', 'Buka dokumentasi foto', 'Open the photo documentation'),
]
_sp_isi = ''.join(
    '<a class="sp%s" href="%s" data-k="%d"><span class="sp-t"><b data-en="%s">%s</b> <span class="sp-s"><span data-en="%s">%s</span>%s</span></span>%s</a>'
    % (' on' if k == 0 else '', h, k, e(jen), jid, e(aen), aid, AST, chip())
    for k, (h, jid, jen, aid, aen) in enumerate(_SP))
_sp_fig = (
    '<div class="sp-f f0 on"><img src="assets/img/gi/spanduk/kartu.webp" alt="" width="568" height="640"></div>'
    '<div class="sp-f f1"><img class="a" src="assets/img/gi/spanduk/tk-terang.webp" alt="" width="420" height="560" loading="lazy"><img class="b" src="assets/img/gi/spanduk/tk-navy.webp" alt="" width="420" height="560" loading="lazy"></div>'
    '<div class="sp-f f2"><i class="sp-kilat"></i>' + star('#FF5436', 'sp-bintang') + '<img src="assets/img/gi/spanduk/dokumentasi-3.webp" alt="" width="720" height="798" loading="lazy"></div>')
_spanduk = f'''<div class="pk-band sp28" id="keping" role="region" aria-roledescription="carousel" aria-label="Jabar Open 2026">
    <div class="sp-kartu">
      <div class="sp-isi" aria-live="off">{_sp_isi}</div>
      <div class="pk-view" aria-hidden="true"><div class="pk-track">{band()}{band()}</div></div>
      <div class="sp-ctl"><span class="sp-bar" aria-hidden="true"><i class="on"><u></u></i><i><u></u></i><i><u></u></i></span><button class="sp-next" type="button" aria-label="Kabar berikutnya" data-en-label="Next banner"><svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 3l5 5-5 5"/></svg></button></div>
    </div>
    <div class="sp-figs" aria-hidden="true">{_sp_fig}</div>
  </div>'''
_pk_lama = re.search(r'<div class="pk-band" id="keping">.*?</div>\n  </div>\n', hero, flags=re.S).group(0)
hero = hero.replace(_pk_lama, _spanduk + '\n')

# ---------- revisi ketujuh (1 Jan 2027, malam): gaya proposal PDF di seluruh situs ----------
# tiap bagian punya dekorasi, jenisnya berselang: pita oranye dan Bintang, aset nyata (medali, atlet), Ikon Gerak, keping Formasi
import random
ABU7 = [('#F1F3F7', '#DDE2EA'), ('#E6EAF0', '#CFD5DF'), ('#DDE2EA', '#F1F3F7'), ('#CFD5DF', '#F1F3F7'), ('#F1F3F7', '#CFD5DF')]
def pola7(kol, bar, seed, cls, warna=ABU7, aksen=None, muat='xMaxYMin slice'):
    r = random.Random(seed); o = ''; prev = None
    for j in range(bar):
        for i in range(kol):
            n = r.choice([k for k in SHAPES if k != prev]); prev = n
            bg, fg = (aksen or {}).get((i, j)) or r.choice(warna)
            rot = r.choice([0, 90, 180, 270]) if n != 'bintang' else 0
            o += f'<g transform="translate({i * 100} {j * 100})"><rect width="100.6" height="100.6" fill="{bg}"/><g fill="{fg}" transform="rotate({rot} 50 50)">{SHAPES[n]}</g></g>'
    return f'<svg class="{cls}" viewBox="0 0 {kol * 100} {bar * 100}" preserveAspectRatio="{muat}" aria-hidden="true" focusable="false">{o}</svg>'
def _bt7(cx, cy, r, c='#FF5436'):
    w, a = .245 * r, .36 * r
    return f'<g fill="{c}">' + ''.join(f'<rect x="{cx - w / 2:.2f}" y="{cy - r:.2f}" width="{w:.2f}" height="{r - a:.2f}" transform="rotate({k * 45} {cx} {cy})"/>' for k in range(8)) + '</g>'
def pita7(cls, vb, d, d2='', bintang='', tebal=18):
    emas = f'<path d="{d2}" stroke="#E9C46F" stroke-width="{tebal / 3.6:.1f}"/>' if d2 else ''
    return (f'<svg class="dk dk-pita {cls}" viewBox="{vb}" fill="none" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false">'
            f'{emas}<path d="{d}" stroke="#FF5436" stroke-width="{tebal}"/>{bintang}</svg>')
# ikon garis yang umum dikenal menggantikan keping abstrak sebagai penanda isi
IK7 = {
 'piala': '<path d="M8 4h8v5a4 4 0 0 1-8 0Z"/><path d="M8 6H5a3 3 0 0 0 3 4M16 6h3a3 3 0 0 1-3 4"/><path d="M12 13v4M8.5 20h7"/>',
 'panggung': '<path d="M4 4h16v13H4Z"/><path d="M4 4c0 5 2 8 5 9M20 4c0 5-2 8-5 9"/><path d="M2 20.5h20"/>',
 'megafon': '<path d="M4 10v4h3l8 4V6l-8 4Z"/><path class="ak" d="M18.2 9.4a4 4 0 0 1 0 5.2"/><path d="M7.4 14l1.1 5h2.2"/>',
 'kaus': '<path d="M8.5 4L3 7l2 4 2-1v10h10V10l2 1 2-4-5.5-3a3.5 3.5 0 0 1-7 0Z"/>',
 'surat': '<rect x="3" y="5" width="18" height="14" rx="2.4"/><path class="ak" d="M3.6 7.4l8.4 6 8.4-6"/>',
 'instagram': '<rect x="3.5" y="3.5" width="17" height="17" rx="5"/><circle cx="12" cy="12" r="4"/><circle class="ti" cx="17" cy="7" r="1.15"/>',
 'kalender': '<rect x="3.5" y="5" width="17" height="15" rx="2.4"/><path d="M3.5 10h17M8 3v4M16 3v4"/><path class="ak" d="M8 14h3"/>',
 'harga': '<path d="M3.5 11.5V4h7.5l9.5 9.5-7.5 7.5Z"/><circle class="ti" cx="7.8" cy="8.3" r="1.3"/>',
 'koran': '<path d="M5 5h12v14H6.5A2.5 2.5 0 0 1 4 16.5V5Z"/><path d="M17 9h3v7.5a2.5 2.5 0 0 1-2.5 2.5"/><path d="M8 9h6M8 12.5h6M8 16h3.5"/>',
 'pin': '<path d="M12 21s7-6.2 7-11.5a7 7 0 0 0-14 0C5 14.8 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.4"/>',
}
def ik7(n, cls='kp1 ik7'):
    return '<svg class="%s" viewBox="0 0 24 24" aria-hidden="true" focusable="false">%s</svg>' % (cls, IK7[n])
def _tukar(blok, lama, baru, n=1):
    assert blok.count(lama) == n, (lama[:60], blok.count(lama))
    return blok.replace(lama, baru)
for _a, _b in zip((('bintang', 1), ('setengah', 2), ('lengkung', 0), ('bulat', 4)), ('piala', 'panggung', 'megafon', 'kaus')):
    mitra = _tukar(mitra, '<li>' + tile1(_a[0], *WARNA[_a[1]]), '<li>' + ik7(_b))
footer = _tukar(footer, tile1('lengkung', '#FFE3DB', '#FF5436') + '\n        <small>Email</small>', ik7('surat') + '\n        <small>Email</small>')
footer = _tukar(footer, tile1('bulat', '#13284A', '#FF5436') + '\n        <small>Instagram</small>', ik7('instagram') + '\n        <small>Instagram</small>')
_pin_lama = re.search(r'<circle r="22" fill="#13284A"/><g transform="translate\(-13 -13\) scale\(\.26\)" fill="#fff">.*?</g>', footer, flags=re.S).group(0)
footer = footer.replace(_pin_lama, '<circle r="22" fill="#13284A"/><g transform="translate(-13.2 -13.8) scale(1.1)" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">' + IK7['pin'] + '</g>')
kilas = _tukar(kilas, '<span class="hr-ik">' + tile1('balok', '#FFE3DB', '#13284A') + '</span>', '<span class="hr-ik">' + ik7('kalender', 'ik7 ik7-l') + '</span>')
kilas = _tukar(kilas, '<span class="hr-ik">' + tile1('bulat', '#FFE3DB', '#FF5436') + '</span>', '<span class="hr-ik">' + ik7('harga', 'ik7 ik7-l') + '</span>')
_bfk = '<i class="bf-k" aria-hidden="true">' + tile1("bintang", "#FFE3DB", "#FF5436") + '</i>'
_bfk7 = '<i class="bf-k" aria-hidden="true">' + ik7('koran', 'ik7 ik7-b') + '</i>'
assert _bfk in berita
berita = berita.replace(_bfk, _bfk7)
_foto_b_lama = foto_b
def foto_b(b, besar=False): return _foto_b_lama(b, besar).replace(_bfk, _bfk7)
def _sisip(blok, buka, kelas, isi):
    assert blok.count(buka) == 1, buka
    tag = re.sub(r'class="([^"]*)"', lambda m: 'class="%s %s"' % (m.group(1), kelas), buka, count=1)
    return blok.replace(buka, tag + '\n  ' + isi)
# disiplin: pita abu dan emas dengan satu lingkaran, berujung Bintang
def _dalam(blok, buka, isi):
    i = blok.index(buka); j = blok.index('<div class="wrap">', i)
    tag = re.sub(r'class="([^"]*)"', lambda m: 'class="%s dk7"' % m.group(1), buka, count=1)
    return blok[:i] + tag + blok[i + len(buka):j] + '<div class="wrap">\n    ' + isi + blok[j + len('<div class="wrap">'):]
_PITA_DIS = pita7('dk-dis', '0 0 760 160', 'M790 112H520C472 112 446 88 456 60C468 28 518 32 524 66C529 98 486 112 436 112H212A38 38 0 0 1 174 74V72', 'M790 138H470C420 138 400 128 350 128H250', _bt7(174, 38, 26))
disiplin = _dalam(disiplin, '<section class="sec layar dis27" id="disiplin">', _PITA_DIS)
# kartu: medali emas Jabar Open 2026 di sudut kotak
_b_tk = '<img class="dk dk-tk" src="assets/img/medali-emas-besar.webp" alt="" width="620" height="698" loading="lazy" decoding="async">'
assert kilas.count('<div class="tk-box rv">') == 1
kilas = kilas.replace('<div class="tk-box rv">', '<div class="tk-box rv">\n      ' + _b_tk, 1)
# arsip: tiga Ikon Gerak besar di samping judul
_i_ar = '<div class="dk dk-ikon dk-ar" aria-hidden="true">' + ''.join(ikon(n, 'dk-ik') for n in ('artistik', 'ritmik', 'aerobik')) + '</div>'
arsip_buka = '<section class="sec layar mist arsip" id="arsip">'
kilas = _dalam(kilas, arsip_buka, _i_ar)
# nilai: lima atlet di kanan atas, semboyan di kartu navy
assert tentang.count('<div class="cause-head rv">') == 1
tentang = tentang.replace('<div class="cause-head rv">', '<div class="cause-head rv">\n      <img class="dk-tt" src="assets/img/gi/atlet/lima.webp" alt="" width="1100" height="441" loading="lazy" decoding="async">')
_pola_tt = pola7(4, 3, 27, 'mt-pola7', warna=[('#1A3159', '#223C69'), ('#16294D', '#1F3863'), ('#1F3863', '#182E55')], aksen={(3, 0): ('#13284A', '#E9C46F')}, muat='xMaxYMin slice')
tentang = re.sub(r'<span class="mt-pola" aria-hidden="true">.*?</span>', lambda m: _pola_tt, tentang, count=1, flags=re.S)
assert 'mt-pola7' in tentang
# revisi kesebelas (2 Jan 2027): bidang navy memakai resep halaman 3 proposal PDF: terang di tengah, keping senada memudar dari tepi
GELAP7 = [('#1A3159', '#223C69'), ('#16294D', '#1F3863'), ('#1F3863', '#182E55')]
_pola_mo = pola7(4, 6, 31, 'mo-pola7', warna=GELAP7, muat='xMaxYMin slice')
assert kilas.count('<div class="mo-latar" aria-hidden="true">') == 1
kilas = re.sub(r'(<div class="mo-latar" aria-hidden="true">).*?(</div>)', lambda m: m.group(1) + _pola_mo + m.group(2), kilas, count=1, flags=re.S)
assert 'mo-pola7' in kilas and 'mo-k k1' not in kilas
# keping yang sama sebagai berkas, untuk bidang navy kecil di halaman dalam (pita hari pada jadwal)
_pola_berkas = pola7(8, 1, 44, 'x', warna=GELAP7).replace(' class="x"', ' xmlns="http://www.w3.org/2000/svg"').replace(' aria-hidden="true" focusable="false"', '')
open('assets/img/gi/pola-navy.svg', 'w', encoding='utf-8').write(_pola_berkas)
# berita: pita panjang di dasar bagian
berita = _sisip(berita, re.search(r'<section class="[^"]*" id="berita">', berita).group(0), 'dk7',
    pita7('dk-br', '0 0 1440 200', 'M-30 120H360C430 120 470 150 540 150H820C872 150 896 122 884 96C870 64 822 70 820 106C818 138 866 150 914 150H1470',
          'M-30 164H300C380 164 420 186 500 186H1470'))
# kemitraan: bidang pudar emas, keping abu memudar di sisi kanan
_pola_mt7 = '<div class="dk dk-mt" aria-hidden="true">' + pola7(6, 8, 41, 'dk-ubin') + '</div>'
mitra = re.sub(r'<div class="mt-pola28" aria-hidden="true">.*?</div>', lambda m: _pola_mt7, mitra, count=1, flags=re.S)
assert 'dk-mt' in mitra and 'mt-pola28' not in mitra
mitra = mitra.replace('class="sec layar mitra27 emas"', 'class="sec layar mitra27 pudar"')

# sertifikat: contoh sertifikat sungguhan (data contoh) di samping judul
_ct_h2 = re.search(r'<h2 class="h2" id="ct-title">.*?</h2>', kilas, flags=re.S).group(0)
assert kilas.count(_ct_h2) == 1
kilas = kilas.replace(_ct_h2, '<div class="ct-kepala">' + _ct_h2 + '<img class="ct-contoh" src="assets/img/gi/sertifikat-contoh.webp" alt="Contoh sertifikat Jabar Open 2026" width="720" height="509" loading="lazy" decoding="async"></div>')

# halaman berita: palet yang sama, pita di daftar, keping di sisi artikel
_hal_berita_lama = hal_berita
_POLA_BA = pola7(3, 6, 53, 'dk dk-ba', aksen={(1, 1): ('#13284A', '#E9C46F'), (2, 3): ('#FF5436', '#FFFFFF')})
def hal_berita(judul, isi, aktif=''):
    h = _hal_berita_lama(judul, isi, aktif)
    assert h.count('<body class="gi27 hal-berita">') == 1
    h = h.replace('<body class="gi27 hal-berita">', '<body class="gi27 pal-jo hal-berita">')
    if aktif == 'daftar':
        assert h.count('<section class="sec"><div class="wrap">') == 1
        return h.replace('<section class="sec"><div class="wrap">', '<section class="sec dk7 bi7"><div class="wrap">\n  ' + _PITA_DIS)
    assert h.count('<article class="sec ba">') == 1
    return h.replace('<article class="sec ba">', '<article class="sec ba dk7">' + _POLA_BA)

# ================= REVISI KESEMBILAN =================
# kaki: logo sama besar, tautan jadi tombol terpisah dengan ikon umum, kredit sejajar dengan tombol di atasnya dan tombol konsol
IK9 = dict(NAV_IK)
IK9['berita'] = IK7['koran']
IK9['mitra'] = '<path d="M11 7.5L8.6 5.8a2 2 0 0 0-2.4.1L3 8.5v6l2 1.5"/><path d="M13 7.5l2.4-1.7a2 2 0 0 1 2.4.1L21 8.5v6l-2.2 1.7"/><path d="M5 16l4.2 3.3a2 2 0 0 0 2.5 0l1-.8M11 7.5l-2.6 2.6a1.6 1.6 0 0 0 2.3 2.3L12 11l6.8 5.2"/>'
def _ik9(n): return '<svg class="k28-i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false">%s</svg>' % IK9[n]
_NAV9 = [('hasil', 'hasil.html', 'Hasil', 'Results'), ('kartu', 'hasil.html#kartu', 'Kartu prestasi', 'Achievement card'), ('verifikasi', 'verifikasi.html', 'Verifikasi sertifikat', 'Certificate check'),
         ('atlet', 'atlet.html', 'Atlet', 'Athletes'), ('berita', 'berita/', 'Berita', 'News'), ('mitra', '#mitra', 'Kemitraan', 'Partnership'), ('arsip', '#arsip', 'Arsip 2026', '2026 archive')]
_kaki9_lama = re.search(r'<div class="k28-bar">.*?<div class="k28-bawah">.*?</a></div>\n', footer, flags=re.S).group(0)
assert _kaki9_lama.count('f-console') == 1 and _kaki9_lama.count('k28-kr') == 1
_kredit9 = re.search(r'<span class="k28-kr">.*</span>(?=<a class="f-console")', _kaki9_lama, flags=re.S).group(0)
_konsol9 = re.search(r'<a class="f-console".*?</a>', _kaki9_lama, flags=re.S).group(0)
_kaki9 = f"""<div class="k28-kaki">
      <div class="k28-logo"><img class="k28-kg" src="assets/img/logo-koni-gi.png?v=2" alt="KONI Jawa Barat dan Gimnastik Indonesia Jawa Barat" width="773" height="240" loading="lazy"><img class="jo" src="assets/img/brand/jabar-open.webp" alt="Jabar Open" width="360" height="246" loading="lazy"></div>
      <nav class="k28-nav" aria-label="Tautan">{''.join(f'<a href="{h}">{_ik9(k)}<span data-en="{e(en)}">{idn}</span></a>' for k, h, idn, en in _NAV9)}</nav>
      <span class="k28-cp">© 2027 Gimnastik Indonesia (GI) Jawa Barat</span>
      <div class="k28-kanan">{_kredit9}{_konsol9}</div>
    </div>
"""
footer = footer.replace(_kaki9_lama, _kaki9)

# permintaan menurunkan foto di komputer: jendela kecil dengan pilihan Gmail, aplikasi email, atau salin (tidak bergantung pada aplikasi email)
_ts = f"""<dialog class="td ts" id="ts" aria-labelledby="ts-j">
  <div class="td-in">
    <div class="hd"><h3 id="ts-j" data-en="Ask for a photo to be removed">Minta foto diturunkan</h3><button class="x" type="button" data-tutup aria-label="Tutup">×</button></div>
    <p class="td-p"><span data-en="Send this message to">Kirim pesan ini ke</span> <b id="ts-a"></b>. <span data-en="Fill in the parts in CAPITALS inside brackets first.">Lengkapi dulu bagian berhuruf KAPITAL di dalam kurung.</span></p>
    <pre class="ts-isi" id="ts-isi" tabindex="0"></pre>
    <div class="ts-aksi">
      <a class="btn btn-utama" id="ts-gmail" target="_blank" rel="noopener"><span data-en="Write in Gmail">Tulis di Gmail</span>{chip(OUT)}</a>
      <a class="btn btn-ghost" id="ts-app"><span data-en="Open my email app">Buka aplikasi email</span></a>
      <button class="btn btn-ghost" type="button" id="ts-salin" data-en="Copy the message" data-salin="Pesan disalin" data-salin-en="Message copied">Salin pesan</button>
    </div>
  </div>
</dialog>
"""
assert kilas.count('<dialog class="td" id="td"') + footer.count('<dialog class="td" id="td"') + momen.count('<dialog class="td" id="td"') >= 0

# menu seragam
head = re.sub(r'<header class="nav" id="nav">.*?</header>', lambda m: nav_html('beranda', 'beranda'), head, flags=re.S)
head = head.replace('</head>', '<link rel="stylesheet" href="assets/css/gi-nav.css?v=%s">\n</head>' % NAV_V, 1)
footer = footer.replace('<script src="assets/js/gi-2027.js', '<script src="assets/js/gi-nav.js?v=%s"></script>\n<script src="assets/js/gi-2027.js' % NAV_V, 1)
tulis_nav_js()
html = head + hero + disiplin + kilas + jeda + '\n' + tentang + '\n' + berita + mitra + footer
assert html.count('<dialog class="td" id="td"') == 1
html = html.replace('<dialog class="td" id="td"', _ts + '<dialog class="td" id="td"')
for bad in ('deco/', 'juri.html', 'paket Gold', 'penutupan-awal', 'zoom.us', 'btn-gold', 'h27-kick', 'class="eyebrow"', 'class="no"'):
    assert bad not in html, bad
(R / 'index.html').write_text(html)
print('index.html', len(html))
tulis_berita()
