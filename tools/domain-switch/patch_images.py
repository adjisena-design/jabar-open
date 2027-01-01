#!/usr/bin/env python3
"""Ganti alamat lama yang tercetak DI DALAM gambar situs (bukan teks halaman).

    python3 tools/domain-switch/patch_images.py

Hanya berkas yang sidiknya sama dengan gambar asli yang diubah, jadi aman diulang;
gambar yang sudah diganti atau dirancang ulang dilewati dan dilaporkan.
Butuh Pillow dan numpy. Jalankan lagi setelah beranda baru digabung (2 gambar di gi/kartu).
"""
import hashlib
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

R = Path(__file__).resolve().parents[2] / 'assets/img'
SANS = str(Path(__file__).with_name('HankenGrotesk.ttf'))
MONO = '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf'
O, N = 'gimnastikjabaropen2026.com', 'gimnastikjabar.or.id'
NAVY, PUTIH = (19, 40, 74), (255, 255, 255)
SS = 6


def j(x0, y0, x1, y1, h, old, new, w, color, align='l', font=SANS, blur=0, line=0, tail=None):
    """Garis tengah teks lama (x0,y0)-(x1,y1), setengah tinggi h; tail = batas kanan sisa baris yang ikut digeser."""
    return dict(x0=x0, y0=y0, x1=x1, y1=y1, h=h, old=old, new=new, w=w, color=color, align=align, font=font, blur=blur, line=line, tail=tail)


def kartu(color):
    return [j(34, 896, 246, 896, 13, O, N, 700, color)]


T, TN = O + '/terima-kasih', N + '/terima-kasih'
L = 'https://%s/live.html?k=MCJSYG663BG22'
TV = [(283, 320, ''), (425, 461, '&d=WAG'), (511, 549, '&d=MAG'), (597, 635, '&d=ART'), (685, 723, '&d=RG'), (771, 809, '&d=AER')]
COK = (66, 40, 40)
URL = (L % N) + 'ZZK&tv=1'
JOBS = {
    'gi/kartu/contoh-kartu-bara.webp': kartu(PUTIH),
    'gi/kartu/contoh-kartu-terang.webp': kartu(NAVY),
    'hasil/contoh-kartu.webp': kartu(PUTIH),
    'hasil/contoh-grid.webp': [j(26, 901, 238, 901, 13, O, N, 700, PUTIH)],
    'terima-kasih/slide_01_cover-full.webp': [j(325, 1296, 755, 1296, 16, T, TN, 600, NAVY, 'c')],
    'terima-kasih/slide_01_cover.webp': [j(163, 648, 378, 648, 9, T, TN, 600, NAVY, 'c')],
    'hero/terima-kasih.webp': [j(579, 857, 815, 880, 10, T, TN, 600, NAVY, 'c', blur=.35)],
    'hero/terima-kasih-640.webp': [j(340, 503, 479, 517, 6, T, TN, 600, NAVY, 'c', blur=.45)],
    'hero/atlet-kartu.webp': [j(801, 721.5, 887, 719, 5, O, N, 700, (228, 232, 242), blur=.5)],
    'hero/atlet-kartu-640.webp': [j(470.5, 423.7, 521, 422.3, 4, O, N, 700, (228, 232, 242), blur=.6)],
    'tutorial/flow/kode-1.webp': [j(35, 565, 920, 565, 16, f'Masuk di https://{O}/juri/ lewat kotak disiplin ini.', f'Masuk di https://{N}/juri/ lewat kotak disiplin ini.', 400, (91, 107, 136))],
    'tutorial/flow/layar-0.webp': [j(252, 246, 829, 246, 17, f'https://{O}/live.html', f'https://{N}/live.html', 400, (217, 79, 51), line=2, tail=1580)],
}
JOBS['tutorial/flow/layar-1.webp'] = [
    d for a, b, t in TV for d in (
        j(450, a, 1352, a, 16, L % O, (URL + t)[:60], 400, COK, font=MONO),
        j(450, b, 450 + 15 * len('ZZK&tv=1' + t), b, 16, 'ZZK&tv=1' + t, (URL + t)[60:], 400, COK, font=MONO))]


def font(path, size, w):
    f = ImageFont.truetype(path, size)
    if path == SANS:
        f.set_variation_by_axes([w])
    return f


def render(size_wh, d, text, px, x, y, ang, anchor='ls'):
    """Alpha teks pada skala 1, digambar 6x lalu dikecilkan."""
    W, H = size_wh
    im = Image.new('L', (W * SS, H * SS))
    f = font(d['font'], px * SS, d['w'])
    dr = ImageDraw.Draw(im)
    dr.text((x * SS, y * SS), text, 255, font=f, anchor=anchor)
    if d['line']:
        w = f.getlength(text)
        dr.rectangle((x * SS, (y + px * .11) * SS, x * SS + w, (y + px * .11 + d['line']) * SS - 1), fill=255)
    if ang:
        im = im.rotate(ang, Image.BICUBIC, center=(x * SS, y * SS))
    im = im.resize((W, H), Image.BOX)
    if d['blur']:
        im = im.filter(ImageFilter.GaussianBlur(d['blur']))
    return np.asarray(im, float) / 255


def patch(a, d):
    H, W = a.shape[:2]
    pad = 14
    ax0, ax1 = int(d['x0']) - pad, min(W, int(max(d['x1'], d['tail'] or 0)) + pad)
    ay0 = int(min(d['y0'], d['y1']) - d['h'] - 6)
    ay1 = min(H, int(max(d['y0'], d['y1']) + d['h'] + 8))
    ax0, ay0 = max(0, ax0), max(0, ay0)
    s = a[ay0:ay1, ax0:ax1].copy()
    h, w = s.shape[:2]
    # latar: tiap kolom disambung lurus dari atas ke bawah teks
    bg = s.copy()
    slope = (d['y1'] - d['y0']) / (d['x1'] - d['x0'])
    for x in range(w):
        gx = x + ax0
        if gx < d['x0'] - 4 or gx > (d['tail'] or d['x1']) + 4:
            continue
        c = d['y0'] + slope * (gx - d['x0']) - ay0
        t, b = max(0, round(c - d['h'])), min(h - 1, round(c + d['h']))
        k = np.linspace(0, 1, b - t + 1)[:, None]
        bg[t:b + 1, x] = s[t, x] * (1 - k) + s[b, x] * k
    col = np.array(d['color'], float)
    diff = col - bg
    ink = np.clip((s - bg).dot(np.ones(3)) / np.where(np.abs(diff.sum(2)) < 30, 1e9, diff.sum(2)), 0, 1)
    if d['tail']:
        ink[:, int(d['x1']) - ax0 + 3:] = 0
    # ukuran dan posisi dicocokkan dengan teks lama
    ang = -math.degrees(math.atan(slope))
    length = (d['x1'] - d['x0']) / math.cos(math.radians(ang))
    base = length / (font(d['font'], 200, d['w']).getlength(d['old']) / 200)
    best = None
    x, y, px = d['x0'] - ax0, d['y0'] - ay0 + base * .3, base
    step = max(1.0, base * .12)
    while step > .12:
        for dx in (-step, 0, step):
            for dy in (-step, 0, step):
                for dp in (-step * .04, 0, step * .04):
                    r = render((w, h), d, d['old'], px + dp, x + dx, y + dy, ang)
                    e = ((r - ink) ** 2).sum()
                    if best is None or e < best[0] - 1e-9:
                        best = (e, x + dx, y + dy, px + dp)
        if (best[1], best[2], best[3]) == (x, y, px):
            step /= 2
        x, y, px = best[1:]
    f = font(d['font'], 200, d['w'])
    delta = (f.getlength(d['old']) - f.getlength(d['new'])) / 200 * px
    nx, ny = x, y
    if d['align'] == 'c':
        nx += delta / 2 * math.cos(math.radians(ang))
        ny += delta / 2 * math.sin(-math.radians(ang))
    al = render((w, h), d, d['new'], px, nx, ny, ang)[:, :, None]
    out = bg * (1 - al) + col * al
    if d['tail']:
        cut, sh = int(d['x1']) - ax0 + 3, round(delta)
        out[:, cut - sh:w - sh - pad + 8] = s[:, cut:w - pad + 8]
    a[ay0:ay1, ax0:ax1] = out
    return best[0] / max(1, (ink ** 2).sum()), px


SIDIK = {}  # diisi di bawah


def main():
    for name, jobs in JOBS.items():
        p = R / name
        if not p.exists():
            print('belum ada  ', name)
            continue
        if hashlib.sha256(p.read_bytes()).hexdigest()[:16] != SIDIK.get(name):
            print('dilewati   ', name, '(sudah diganti atau dirancang ulang; periksa dengan mata)')
            continue
        im = Image.open(p)
        alpha = im.getchannel('A') if im.mode == 'RGBA' else None
        a = np.asarray(im.convert('RGB'), float).copy()
        res = [patch(a, d) for d in jobs]
        o = Image.fromarray(np.clip(a + .5, 0, 255).astype('uint8'))
        if alpha:
            o.putalpha(alpha)
        o.save(p, quality=90, method=6, exact=True)
        print('diganti    ', name, ' '.join(f'{e:.2f}@{s:.1f}px' for e, s in res))


SIDIK.update({
    'gi/kartu/contoh-kartu-bara.webp': 'ee123f4b7a4bd030',
    'gi/kartu/contoh-kartu-terang.webp': '6415cb39aa1e2e32',
    'hasil/contoh-kartu.webp': 'f2f27b8873e6b087',
    'hasil/contoh-grid.webp': '420e213d089e8b11',
    'terima-kasih/slide_01_cover-full.webp': 'a52642d57587e846',
    'terima-kasih/slide_01_cover.webp': '5087eba984c42cea',
    'hero/terima-kasih.webp': 'dd2a21c8580c4ef5',
    'hero/terima-kasih-640.webp': 'e872b6ff92919017',
    'hero/atlet-kartu.webp': '60292f9c4fbafc78',
    'hero/atlet-kartu-640.webp': '1b0fca149fb3f2a7',
    'tutorial/flow/kode-1.webp': 'd079e40c306a1e0e',
    'tutorial/flow/layar-0.webp': '35130b80b6bb837c',
    'tutorial/flow/layar-1.webp': '24b6a9dc10a7b3c9',
})

if __name__ == '__main__':
    main()
