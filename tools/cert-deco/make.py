"""Gambar hiasan sertifikat Jabar Open (assets/img/cert-deco.png).
Pakai: python3 tools/cert-deco/make.py S keluaran.png   (S0.6 = halus, yang dipakai 2 Jan 2027; S = sedikit lebih jelas; A, B, C = percobaan yang lebih ramai)
Ukuran halaman A4 mendatar 297 x 210 mm; gambar ini menutup bidang putih 279 x 189,5 mm mulai (9; 11,5).
Semua hiasan berada di luar daerah isi (logo, teks, tanda tangan, QR)."""
import sys, random, math
from pathlib import Path
from PIL import Image, ImageDraw
PX = 6                      # piksel per mm
W, H = 1674, 1137
IMG = Path(__file__).resolve().parents[2] / 'assets' / 'img' / 'deco'
NAVY, GOLD, RED = (19, 40, 74), (228, 200, 125), (255, 84, 56)
KEEP = [(20, 15, 82, 39), (224, 15, 277, 39), (120, 17, 177, 37), (50, 45, 247, 138), (50, 147, 247, 191), (19, 155, 53, 193)]

def load(name):
    im = Image.open(IMG / name).convert('RGBA'); return im.crop(im.getbbox())
A = {k: load(k + '.webp') for k in ['star-gold', 'star-red', 'star-navy', 'star-white', 'string-navy', 'string-red']}
def tint(im, rgb):
    r = Image.new('RGBA', im.size, rgb + (0,)); r.putalpha(im.getchannel('A')); return r
A['star-navyc'] = tint(A['star-gold'], NAVY); A['string-gold'] = tint(A['string-navy'], GOLD); A['string-white'] = tint(A['string-navy'], (255, 255, 255))

def px(x, y): return ((x - 9) * PX, (y - 11.5) * PX)
def put(cv, key, cx, cy, w_mm, rot=0, op=1.0):
    im = A[key]; w = int(w_mm * PX); h = max(1, int(w * im.height / im.width))
    im = im.resize((w, h), Image.LANCZOS)
    if rot: im = im.rotate(rot, expand=True, resample=Image.BICUBIC)
    if op < 1: im.putalpha(im.getchannel('A').point(lambda a: int(a * op)))
    x, y = px(cx, cy); layer = Image.new('RGBA', cv.size, (0, 0, 0, 0)); layer.paste(im, (int(x - im.width / 2), int(y - im.height / 2)))
    cv.alpha_composite(layer)
def dots(cv, x0, y0, x1, y1, rgb, step=3.2, r=0.45, op=0.5, focus=None):
    d = ImageDraw.Draw(cv, 'RGBA'); fx, fy = focus or ((x0 + x1) / 2, (y0 + y1) / 2); far = math.hypot(x1 - x0, y1 - y0) / 2
    y = y0
    while y <= y1:
        x = x0
        while x <= x1:
            k = max(0, 1 - math.hypot(x - fx, y - fy) / far)
            if k > 0.05:
                a, b = px(x, y); rr = r * PX; d.ellipse((a - rr, b - rr, a + rr, b + rr), fill=rgb + (int(255 * op * k),))
            x += step
        y += step
def clear(cx, cy, half):
    return all(cx + half < a or cx - half > c or cy + half < b or cy - half > d for a, b, c, d in KEEP)

def variant_a(cv):      # Bintang sudut: tenang, dua bintang besar di tepi
    dots(cv, 244, 60, 287, 150, GOLD, op=0.75, focus=(288, 105))
    dots(cv, 10, 96, 47, 152, NAVY, op=0.22, focus=(9, 124))
    put(cv, 'star-gold', 286, 198, 70, rot=22.5, op=0.9)
    put(cv, 'star-gold', 11, 74, 44, rot=22.5, op=0.6)
    put(cv, 'star-red', 267, 58, 15)
    put(cv, 'string-red', 267, 126, 32, rot=12)
    put(cv, 'string-navy', 30, 136, 30, rot=-8, op=0.85)
    put(cv, 'star-navyc', 40, 110, 7, op=0.55)
    put(cv, 'star-red', 262, 147, 6, op=0.8)
def variant_b(cv):      # Pita bawah: pita merah-jingga berisi bintang dan tali putih
    d = ImageDraw.Draw(cv, 'RGBA'); x0, y0 = px(9, 193.2); x1, y1 = px(288, 201)
    for i in range(int(x0), int(x1)):
        t = (i - x0) / (x1 - x0); d.line([(i, y0), (i, y1)], fill=(255, int(84 + 40 * t), int(56 - 10 * t), 255))
    gx0, gy0 = px(9, 192.3); d.rectangle((gx0, gy0, x1, y0), fill=GOLD + (255,))
    k = 13; step = (281 - 16) / k
    for i in range(k + 1):
        put(cv, 'star-white', 16 + i * step, 197.1, 5.2, op=0.95)
        if i < k: put(cv, 'string-white', 16 + (i + 0.5) * step, 197.1, 11.5, op=0.9)
    dots(cv, 246, 58, 287, 140, GOLD, op=0.7, focus=(288, 98))
    put(cv, 'star-gold', 286, 98, 70, rot=22.5, op=0.85)
    put(cv, 'star-red', 30, 62, 14)
    put(cv, 'string-navy', 30, 128, 30, rot=-8, op=0.85)
    put(cv, 'star-gold', 38, 104, 8, op=0.9)
    put(cv, 'string-red', 266, 160, 28, rot=10)
    dots(cv, 10, 70, 46, 120, NAVY, op=0.2, focus=(9, 95))
def variant_c(cv):      # Meriah: taburan bintang di sekeliling, makin rapat ke tepi
    rnd = random.Random(2026)
    put(cv, 'star-gold', 286, 152, 62, rot=22.5, op=0.85); put(cv, 'star-red', 11, 96, 44, rot=22.5, op=0.8)
    put(cv, 'string-navy', 31, 140, 30, rot=-8, op=0.85); put(cv, 'string-red', 267, 70, 30, rot=14)
    put(cv, 'string-gold', 266, 108, 26, rot=-10); put(cv, 'string-red', 30, 60, 24, rot=8, op=0.9)
    placed = []; n = 0
    while n < 34:
        cx, cy = rnd.uniform(11, 286), rnd.uniform(13.5, 199); s = rnd.choice([3.5, 4.5, 5.5, 7, 9, 12])
        edge = min(cx - 9, 288 - cx, cy - 11.5, 201 - cy)
        if edge > 34 or cy < 41 or not clear(cx, cy, s / 2 + 2): continue
        if any(math.hypot(cx - a, cy - b) < (s + t) / 2 + 3 for a, b, t in placed): continue
        if math.hypot(cx - 288, cy - 152) < 34 or math.hypot(cx - 9, cy - 96) < 26: continue
        if abs(cx - 31) < 21 and abs(cy - 140) < 11 or abs(cx - 267) < 18 and abs(cy - 70) < 10 or abs(cx - 266) < 16 and abs(cy - 108) < 8 or abs(cx - 30) < 15 and abs(cy - 60) < 8: continue
        put(cv, rnd.choice(['star-gold', 'star-gold', 'star-red', 'star-navyc']), cx, cy, s, rot=rnd.choice([0, 0, 22]), op=rnd.uniform(0.55, 0.95))
        placed.append((cx, cy, s)); n += 1

def variant_s(cv, k=1.0):      # Halus: unsur Jabar Open 2026 lebih banyak daripada versi lama, tetapi samar; k = kekuatan
    dots(cv, 246, 62, 287, 146, GOLD, op=0.42 * k, focus=(288, 104))
    dots(cv, 10, 98, 46, 150, NAVY, op=0.10 * k, focus=(9, 124))
    put(cv, 'star-gold', 286, 198, 70, rot=22.5, op=0.38 * k)
    put(cv, 'star-gold', 11, 74, 44, rot=22.5, op=0.30 * k)
    put(cv, 'star-red', 267, 58, 13, op=0.34 * k)
    put(cv, 'string-red', 267, 126, 30, rot=12, op=0.30 * k)
    put(cv, 'string-navy', 30, 136, 28, rot=-8, op=0.22 * k)
    put(cv, 'star-navyc', 40, 110, 6.5, op=0.22 * k)
    put(cv, 'star-gold', 262, 147, 6, op=0.45 * k)
    put(cv, 'star-gold', 33, 48, 5, op=0.40 * k)

if __name__ == '__main__':
    cv = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    v = sys.argv[1]
    if v.startswith('S'): variant_s(cv, float(v[1:] or 1))
    else: {'A': variant_a, 'B': variant_b, 'C': variant_c}[v](cv)
    cv.save(sys.argv[2], optimize=True); print(sys.argv[1], Path(sys.argv[2]).stat().st_size // 1024, 'KB')
