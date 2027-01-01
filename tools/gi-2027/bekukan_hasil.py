#!/usr/bin/env python3
"""Membekukan hasil final Jabar Open 2026 menjadi satu berkas tetap untuk halaman Hasil.

Hasil sudah final, jadi halaman Hasil tidak perlu lagi bertanya ke basis data setiap dibuka.
Berkas yang ditulis: assets/data/hasil-2026.json, berisi persis apa yang sudah ditampilkan
halaman Hasil kepada publik (hasil per kategori, hasil beregu, nama alat per disiplin).

Bila suatu hasil pernah dikoreksi, cukup jalankan lagi dari akar repo:

    python3 tools/gi-2027/bekukan_hasil.py

Perintah ini mengambil data dari API publik (kunci publik di assets/js/config.js), menulis
ulang berkasnya, lalu memperbarui penanda versi di assets/js/hasil.js dan hasil.html supaya
peramban pengunjung mengambil berkas yang baru. Setelah itu commit dan terbitkan seperti biasa.

Tanpa internet, data bisa diberikan dari berkas simpanan berbentuk {"r": ..., "t": ..., "c": ...}:

    python3 tools/gi-2027/bekukan_hasil.py --dari simpanan.json

Untuk hanya memeriksa apakah berkas beku masih sama dengan basis data (tidak menulis apa pun):

    python3 tools/gi-2027/bekukan_hasil.py --periksa
"""
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

AKAR = Path(__file__).resolve().parents[2]
BERKAS = AKAR / 'assets' / 'data' / 'hasil-2026.json'
HASIL_JS = AKAR / 'assets' / 'js' / 'hasil.js'
HASIL_HTML = AKAR / 'hasil.html'


def _config():
    s = (AKAR / 'assets' / 'js' / 'config.js').read_text(encoding='utf-8')
    url = re.search(r"supabaseUrl:\s*'([^']+)'", s).group(1)
    key = re.search(r"supabaseKey:\s*'([^']+)'", s).group(1)
    return url, key


def _rpc(nama, isi):
    url, key = _config()
    req = urllib.request.Request(f'{url}/rest/v1/rpc/{nama}', data=json.dumps(isi).encode(),
                                 headers={'apikey': key, 'Authorization': f'Bearer {key}', 'Content-Type': 'application/json'})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.loads(r.read().decode('utf-8'))


def ambil():
    return {'r': _rpc('public_results', {'p_discipline': None}),
            't': _rpc('public_team_results', {'p_discipline': None}),
            'c': _rpc('public_config', {})}


def rapikan(d):
    """Hanya yang dipakai halaman Hasil: hasil, hasil beregu, jumlah nilai beregu, dan nama alat per disiplin."""
    c = d.get('c') or {}
    return {
        'r': d['r'],
        't': d.get('t') or [],
        'c': {
            'registration': {'team_counting': (c.get('registration') or {}).get('team_counting') or 4},
            'disciplines': [{k: x.get(k) for k in ('code', 'name_id', 'name_en', 'apparatus')} for x in c.get('disciplines') or []],
        },
    }


def teks(d):
    return json.dumps(d, ensure_ascii=False, separators=(',', ':'), sort_keys=True)


def ringkas(d):
    baris = sum(len(k.get('results') or []) for k in d['r'])
    return f"{len(d['r'])} kategori, {baris} baris hasil, {len(d['t'])} tim"


def main():
    arg = sys.argv[1:]
    if '--dari' in arg:
        mentah = json.loads(Path(arg[arg.index('--dari') + 1]).read_text(encoding='utf-8'))
    else:
        mentah = ambil()
    baru = teks(rapikan(mentah))
    sidik = hashlib.sha1(baru.encode('utf-8')).hexdigest()[:10]
    if '--periksa' in arg:
        lama = BERKAS.read_text(encoding='utf-8') if BERKAS.exists() else ''
        sama = lama == baru
        print(('SAMA' if sama else 'BERBEDA') + f': basis data {ringkas(json.loads(baru))}, sidik {sidik}')
        sys.exit(0 if sama else 1)
    BERKAS.parent.mkdir(parents=True, exist_ok=True)
    BERKAS.write_text(baru, encoding='utf-8')
    # penanda versi: peramban mengambil berkas baru hanya bila isinya berubah
    for p, pola in ((HASIL_JS, r"(hasil-2026\.json\?v=)[0-9a-f]+"), (HASIL_HTML, r"(hasil-2026\.json\?v=)[0-9a-f]+")):
        s = p.read_text(encoding='utf-8')
        s2, n = re.subn(pola, r'\g<1>' + sidik, s)
        if n == 0:
            print(f'PERINGATAN: penanda versi tidak ditemukan di {p.name}')
        p.write_text(s2, encoding='utf-8')
    print(f'ditulis: {BERKAS.relative_to(AKAR)} ({len(baru.encode("utf-8")):,} bita), {ringkas(json.loads(baru))}, sidik {sidik}')


if __name__ == '__main__':
    main()
