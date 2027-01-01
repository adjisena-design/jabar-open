#!/usr/bin/env python3
"""Ganti alamat situs dan email lama di dalam PDF arsip 2026 (teks asli, bukan gambar).

    python3 tools/domain-switch/patch_pdfs.py      # butuh pymupdf dan fonttools

Aman diulang. Proposal GI Jawa Barat (proposal-kemitraan-gi-jawa-barat.pdf) tidak diubah di sini:
cetak ulang dari sumbernya (ganti EMAIL dan SITUS di buat.py), karena desainnya masih berubah.
"""
import re
import tempfile
from pathlib import Path

import pymupdf
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

R = Path(__file__).resolve().parents[2]
SWAP = [('gimnastikjabaropen2026.com', 'gimnastikjabar.or.id'), ('jabaropen2026@gmail.com', 'info@gimnastikjabar.or.id')]
OLD = re.compile('|'.join(re.escape(o) for o, _ in SWAP))
# (halaman, potongan teks) -> tebal; selain ini 400. Baris rata kanan disebut di KANAN.
TEBAL = {'Logo di situs': 600, 'jabaropen2026@gmail.com': 700, 'gimnastikjabaropen2026.com': 700}
KANAN = ('di bawah KONI',)
FILES = ['assets/doc/proposal-kemitraan-jabar-open-2026.pdf', 'assets/files/startlist/Start-List-Artistik-Jabar-Open-2026.pdf']
tmp = Path(tempfile.mkdtemp())


def font(w):
    p = tmp / f'h{w}.ttf'
    if not p.exists():
        instantiateVariableFont(TTFont(Path(__file__).with_name('HankenGrotesk.ttf')), {'wght': w}).save(p)
    return str(p)


for name in FILES:
    doc, n = pymupdf.open(R / name), 0
    for page in doc:
        todo = []
        for b in page.get_text('dict')['blocks']:
            for ln in b.get('lines', []):
                todo += [s for s in ln['spans'] if OLD.search(s['text'])]
        for s in todo:
            x0, y0, x1, y1 = s['bbox']
            m = (y1 - y0) * .2
            page.add_redact_annot(pymupdf.Rect(x0, y0 + m, x1, y1 - m), fill=False)
        if todo:
            page.apply_redactions(images=pymupdf.PDF_REDACT_IMAGE_NONE, graphics=pymupdf.PDF_REDACT_LINE_ART_NONE)
        for s in todo:
            new = s['text'].strip()
            w = next((v for k, v in TEBAL.items() if new.startswith(k)), 400)
            f = pymupdf.Font(fontfile=font(w))
            size = s['size'] * (s['bbox'][2] - s['bbox'][0]) / f.text_length(s['text'], s['size'])  # Type3: ukuran nominal bisa meleset
            size = size if abs(size / s['size'] - 1) < .08 else s['size']
            for o, v in SWAP:
                new = new.replace(o, v)
            x = s['bbox'][2] - f.text_length(new, size) if s['text'].startswith(KANAN) else s['origin'][0]
            c = s['color']
            page.insert_text((x, s['origin'][1]), new, fontsize=size, fontname=f'H{w}', fontfile=font(w),
                             color=[(c >> 16 & 255) / 255, (c >> 8 & 255) / 255, (c & 255) / 255], fill_opacity=s.get('alpha', 255) / 255)
            n += 1
            print(f'{name} hal {page.number + 1}: {new[-60:]} ({s["size"]:.1f} -> {size:.1f})')
        for l in page.get_links():
            u = l.get('uri') or ''
            if OLD.search(u):
                for o, v in SWAP:
                    u = u.replace(o, v)
                l['uri'] = u
                page.update_link(l)
                n += 1
    if n:
        doc.subset_fonts()
        data = doc.tobytes(garbage=3, deflate=True)
        doc.close()
        (R / name).write_bytes(data)
    print(name, n, 'diganti')
