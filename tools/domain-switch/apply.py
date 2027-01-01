#!/usr/bin/env python3
"""Ganti domain lama -> baru dan email kontak publik di berkas situs.

    python3 tools/domain-switch/apply.py domain
    python3 tools/domain-switch/apply.py email
    python3 tools/domain-switch/patch_images.py    # alamat yang tercetak di dalam gambar
    python3 tools/domain-switch/patch_pdfs.py      # PDF arsip 2026
    python3 tools/domain-switch/check.py           # harus bersih sebelum digabung ke main

Aman diulang. Bila cabang beranda baru (gi-jabar-2027) digabung, jalankan lagi:
generator berandanya (tools/gi-2027) ikut diganti, lalu index.html dibuat ulang.
SQL lama yang bersifat catatan (setup.sql, seed, migrasi, patch) sengaja tidak diubah.
"""
import re
import subprocess
import sys
from pathlib import Path

R = Path(__file__).resolve().parents[2]
OLD, NEW = 'gimnastikjabaropen2026.com', 'gimnastikjabar.or.id'
OLD_MAIL, NEW_MAIL = 'jabaropen2026@gmail.com', 'info@gimnastikjabar.or.id'
VERSION = '0101dom'
DB = ['supabase/src/30_email.sql', 'supabase/kerangka-2027/kerangka.sql', 'supabase/kerangka-2027/isi_awal.sql']


def site_files():
    names = subprocess.check_output(['git', 'ls-files', '*.html', 'assets/js/*.js', 'tools/hero-2027/*', 'tools/gi-2027/*', 'tools/startlist-pdf/*', 'tools/live-demo-offline.py'], cwd=R, text=True).split('\n')
    return [R / n for n in names if n.endswith(('.html', '.js', '.py')) and '/vendor/' not in n and not n.startswith('baru/')]


def swap(paths, old, new):
    changed = []
    for p in paths:
        s = p.read_text(encoding='utf-8')
        if old in s:
            p.write_text(s.replace(old, new), encoding='utf-8')
            changed.append(p)
    return changed


def bump(changed):
    """Naikkan ?v= berkas JS yang berubah supaya browser tidak memakai salinan lama."""
    names = [p.name for p in changed if p.suffix == '.js']
    for p in site_files():
        if p.suffix == '.js':
            continue
        s = t = p.read_text(encoding='utf-8')
        for n in names:
            t = re.sub(r'(assets/js/' + re.escape(n) + r')(\?v=[\w.]+)?(?=["\'])', r'\1?v=' + VERSION, t)
        if t != s:
            p.write_text(t, encoding='utf-8')


def main(what):
    if what == 'domain':
        changed = swap(site_files() + [R / f for f in DB] + [R / 'CNAME'], OLD, NEW)
    elif what == 'email':
        changed = swap(site_files() + [R / 'supabase/kerangka-2027/isi_awal.sql'], OLD_MAIL, NEW_MAIL)
    else:
        sys.exit(__doc__)
    bump(changed)
    for gen in ('tools/gi-2027/build.py', 'tools/hero-2027/merge.py'):
        if (R / gen).exists():
            subprocess.check_call([sys.executable, gen], cwd=R)
            break
    for p in changed:
        print(p.relative_to(R))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else '')
