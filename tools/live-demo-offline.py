#!/usr/bin/env python3
"""Membuat satu berkas HTML mandiri berisi demo Public Live View (data fiktif) untuk pameran luring.

Semua dimasukkan ke dalam satu berkas: live.css, live.js, gambar (data URI) dan huruf Hanken Grotesk (woff2),
jadi berjalan di peramban mana pun tanpa internet dan tanpa server Supabase.

    python3 tools/live-demo-offline.py <folder berkas huruf woff2> <keluaran.html>

Huruf: npm pack @fontsource-variable/hanken-grotesk, lalu ambil package/files/hanken-grotesk-latin(-ext)-wght-normal.woff2.
"""
import base64, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
FONTS = pathlib.Path(sys.argv[1])
OUT = pathlib.Path(sys.argv[2])
IMGS = ['brand/jabar-open.webp', 'brand/jabar-open-white.webp', 'brand/gi-jabar.webp', 'brand/gi-jabar-white.webp',
        'deco/star-red.webp', 'deco/star-gold.webp', 'deco/string-red.webp', 'hero/athletes.webp', 'hero/athletes-800.webp', 'hero/strip.webp']

def b64(p):
    return base64.b64encode(pathlib.Path(p).read_bytes()).decode()

font_css = ''
for name, rng in [('latin', 'U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD'),
                  ('latin-ext', 'U+0100-02BA,U+02BD-02C5,U+02C7-02CC,U+02CE-02D7,U+02DD-02FF,U+0304,U+0308,U+0329,U+1D00-1DBF,U+1E00-1E9F,U+1EF2-1EFF,U+2020,U+20A0-20AB,U+20AD-20C0,U+2113,U+2C60-2C7F,U+A720-A7FF')]:
    f = FONTS / f'hanken-grotesk-{name}-wght-normal.woff2'
    font_css += "@font-face{font-family:'Hanken Grotesk';font-style:normal;font-display:block;font-weight:100 900;src:url(data:font/woff2;base64,%s) format('woff2');unicode-range:%s}\n" % (b64(f), rng)

assets = ',\n'.join("'%s':'data:image/webp;base64,%s'" % (p, b64(ROOT / 'assets/img' / p)) for p in IMGS)
css = (ROOT / 'assets/css/live.css').read_text()
js = (ROOT / 'assets/js/live.js').read_text()

html = f"""<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Jabar Open 2026 · Live View (demo)</title>
<meta name="robots" content="noindex">
<meta name="color-scheme" content="only light">
<style>
{font_css}{css}
</style>
</head>
<body>
<div id="app"><div class="lv-msg">Memuat demo…</div></div>
<script>
/* Demo luring: nama & nilai fiktif, tanpa server. Tombol di bilah atas: Otomatis (nilai baru tiap 14 detik),
   Picu nilai baru, Picu pemimpin baru, Sorotan nyala/mati, Layout 1-2-3, Tahan, Sebelumnya, Berikutnya. */
window.JO_LIVE_DEMO = true; window.JO_LIVE_DEMO_LAY = 1; window.JO_CONFIG = {{}};
window.JO_ASSETS = {{
{assets}
}};
</script>
<script>
{js}
</script>
</body>
</html>
"""
OUT.write_text(html)
print(OUT, round(OUT.stat().st_size / 1024), 'KB')
