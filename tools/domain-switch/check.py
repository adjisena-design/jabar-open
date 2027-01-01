#!/usr/bin/env python3
"""Cari alamat situs atau email lama yang masih tersisa di berkas repositori (teks dan PDF).

Keluar dengan kode 1 bila ada sisa. Yang boleh tersisa: catatan sejarah SQL, alat pindah domain ini,
daftar asal yang diizinkan di guarded-submit, pengirim email sistem (Gmail lama tetap mengirim).
"""
import re
import subprocess
import sys
from pathlib import Path

import pymupdf

R = Path(__file__).resolve().parents[2]
OLD = re.compile(r'gimnastikjabaropen2026|jabaropen2026@|adjisena-design\.github\.io')
OK = ('tools/domain-switch/', 'supabase/', 'email/', 'docs/')
left, notes = [], []
for n in subprocess.check_output(['git', 'ls-files'], cwd=R, text=True).splitlines():
    p = R / n
    if n.endswith('.pdf'):
        d = pymupdf.open(p)
        s = '\n'.join(pg.get_text() + ' '.join(l.get('uri') or '' for l in pg.get_links()) for pg in d)
    elif n.endswith(('.webp', '.png', '.jpg', '.mp4', '.webm', '.woff2', '.ttf', '.mp3')):
        continue
    else:
        s = p.read_text(encoding='utf-8', errors='ignore')
    c = len(OLD.findall(s))
    if c:
        (notes if n.startswith(OK) else left).append(f'{c:4} {n}')
print('Boleh tersisa (catatan, alat, pengirim):', *notes, sep='\n')
print('\nMASIH LAMA:' if left else '\nBersih: tidak ada alamat lama di situs, skrip, atau PDF.', *left, sep='\n')
sys.exit(bool(left))
