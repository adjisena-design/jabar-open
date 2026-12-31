#!/usr/bin/env python3
"""Buat situs pengalihan untuk domain lama (repo GitHub Pages terpisah).

    python3 tools/domain-switch/build_redirect.py /tmp/alihan

Setiap halaman yang ada sekarang mendapat berkas sendiri (status 200); alamat lain
ditangani 404.html. Path, ?query, dan #anchor diteruskan utuh, jadi QR
verifikasi.html?c=KODE dan tautan status.html?k=..&t=.. tetap sampai.
Logo email disalin karena 645 email yang sudah terkirim memuatnya dari domain lama.
"""
import shutil
import subprocess
import sys
from pathlib import Path

R = Path(__file__).resolve().parents[2]
OLD, NEW = 'gimnastikjabaropen2026.com', 'https://gimnastikjabar.or.id'
ASSETS = ['assets/img/brand/jabar-open-white.png', 'assets/img/brand/gi-jabar-white.png', 'assets/img/og.jpg']

PAGE = '''<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="referrer" content="no-referrer">
<title>Gimnastik Indonesia (GI) Jawa Barat</title>
<link rel="canonical" href="{url}">
<meta property="og:title" content="Gimnastik Indonesia (GI) Jawa Barat">
<meta property="og:image" content="{new}/assets/img/og.jpg">
<script>location.replace('{new}' + location.pathname + location.search + location.hash);</script>
<noscript><meta http-equiv="refresh" content="3; url={url}"></noscript>
</head>
<body style="font-family:sans-serif;background:#fff;color:#13284a;display:grid;place-items:center;min-height:100vh;margin:0;text-align:center">
<p>Situs ini pindah ke<br><a id="a" style="color:#b3301e;font-weight:700" href="{url}">gimnastikjabar.or.id</a></p>
<script>document.getElementById('a').href = '{new}' + location.pathname + location.search + location.hash;</script>
</body>
</html>
'''


def main(out):
    out = Path(out)
    if out.exists() and any(out.iterdir()):
        sys.exit(f'{out} tidak kosong')
    pages = subprocess.check_output(['git', 'ls-files', '*.html'], cwd=R, text=True).split()
    pages = [p for p in pages if not p.startswith(('tools/', 'docs/', 'supabase/'))]
    for p in pages + ['404.html']:
        path = '' if p in ('index.html', '404.html') else p.removesuffix('index.html')
        f = out / p
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(PAGE.format(new=NEW, url=f'{NEW}/{path}'), encoding='utf-8')
    for a in ASSETS:
        (out / a).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(R / a, out / a)
    (out / 'CNAME').write_text(OLD + '\n')
    (out / '.nojekyll').write_text('')
    print(len(pages), 'halaman +', '404.html')


if __name__ == '__main__':
    main(sys.argv[1]) if len(sys.argv) > 1 else sys.exit(__doc__)
