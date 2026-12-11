"""Lembar penilaian cadangan Artistik (bila sistem mati di hari lomba).
Jalankan dari akar repo dengan server lokal di :8765:  python3 tools/judging-pdf/build.py OUTDIR
Hasil (internal, jangan dipublikasikan di situs):
  OUTDIR/Penjurian-{Putri|Putra}-Sesi-N.pdf  : satu lembar per alat per grup (urut alur > alat > rotasi)
  OUTDIR/Rekap-Kategori-Artistik.pdf         : rekap per kategori (nilai alat, AA, Achievement, peringkat, medali)
"""
import asyncio, json, html, re, os, sys, datetime
from playwright.async_api import async_playwright
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'startlist-pdf'))
OUT = sys.argv[1] if len(sys.argv) > 1 else '/tmp/penjurian'
CFG = open(os.path.join(ROOT, 'assets', 'js', 'config.js')).read()
URL = re.search(r"supabaseUrl:\s*'([^']+)'", CFG).group(1)
KEY = re.search(r"supabase(?:Anon)?Key:\s*'([^']+)'", CFG).group(1)
E = html.escape
CATS = {c['id']: c for c in json.load(open(os.path.join(HERE, 'cats.json')))}
DAYS = {'2026-12-13': 'Minggu, 13 Des 2026', '2026-12-14': 'Senin, 14 Des 2026', '2026-12-15': 'Selasa, 15 Des 2026'}
APPS = {'WAG': ['VT', 'UB', 'BB', 'FX'], 'MAG': ['FX', 'PH', 'SR', 'VT', 'PB', 'HB']}
APPN = {'VT': 'Meja Lompat', 'UB': 'Palang Bertingkat', 'BB': 'Balok Keseimbangan', 'FX': 'Lantai', 'PH': 'Kuda Pelana', 'SR': 'Gelang-gelang', 'PB': 'Palang Sejajar', 'HB': 'Palang Tunggal'}
DN = {'WAG': 'Artistik Putri', 'MAG': 'Artistik Putra'}
FEST = re.compile(r'^(WAG-L[123]|MAG-L[12])-')
FIG = {'WAG-PJ', 'WAG-JR', 'MAG-JR'}
SPARE = 3

def rotation(d, groups):
    if d == 'WAG':
        mk = lambda g: [[g[0], g[1], g[2], g[3]], [g[3], g[0], g[1], g[2]], [g[2], g[3], g[0], g[1]], [g[1], g[2], g[3], g[0]]]
        out = []
        if any(g in 'ABCD' for g in groups): out.append((1, mk('ABCD')))
        if any(g in 'EFGH' for g in groups): out.append((2, mk('EFGH')))
        return out
    if 'K' in groups: return [(0, [['I', 'J', 'K', '', '', ''], ['K', 'I', 'J', '', '', ''], ['J', 'K', 'I', '', '', ''], ['', '', '', 'I', 'J', 'K'], ['', '', '', 'K', 'I', 'J'], ['', '', '', 'J', 'K', 'I']])]
    return [(0, [['I', 'J', '', '', '', ''], ['J', 'I', '', '', '', ''], ['', '', 'I', 'J', '', ''], ['', '', 'J', 'I', '', ''], ['', '', '', '', 'I', 'J'], ['', '', '', '', 'J', 'I']])]

def hm(t): return t[:5].replace(':', '.') if t else ''
def cat_short(n): return re.sub(r' \(([^)]*)\)$', r' · \1', re.sub(r'^Level (\d)', r'L\1', re.sub(r'^Artistik Putr[ai] ', '', n)))
def kind(e):
    code = CATS.get(e['category_id'], {}).get('code', '')
    return 'fest' if FEST.match(code) else 'score', code
def name(e): return ' / '.join(a['name'] for a in e['athletes'])
def ano(e): return ' / '.join(a['athlete_no'] or '' for a in e['athletes'])

CSS = """
@page{size:A4 landscape;margin:10mm 10mm 12mm 10mm}
*{box-sizing:border-box}
body{font-family:'Hanken Grotesk',system-ui,sans-serif;color:#111;font-size:9.6pt;margin:0}
.sheet{break-after:page}
.sheet:last-child{break-after:auto}
.hd{display:flex;align-items:center;gap:12px;border-bottom:2px solid #13284a;padding-bottom:6px;margin-bottom:8px}
.hd img{height:38px}
.hd .t{flex:1}.hd .t b{font-size:12.5pt;color:#13284a;display:block}.hd .t span{color:#444;font-size:9pt}
.app{border:2px solid #13284a;border-radius:6px;padding:4px 12px;text-align:center;min-width:220px}
.app small{display:block;font-size:8pt;color:#444;letter-spacing:.06em;text-transform:uppercase}
.app b{font-size:17pt;color:#13284a;line-height:1.1}
.meta{display:flex;gap:8px;margin:0 0 8px}
.meta div{border:1px solid #9aa3b2;border-radius:5px;padding:3px 10px;font-size:9.5pt}
.meta div b{font-size:12pt}
h3{font-size:10.5pt;margin:8px 0 3px;color:#13284a}
table{width:100%;border-collapse:collapse;margin:0 0 3px;table-layout:fixed}
th{background:#13284a;color:#fff;font-size:8.4pt;padding:4px 4px;border:1px solid #13284a;text-align:center}
th.l{text-align:left}
td{border:1px solid #6b7280;padding:1px 5px;height:var(--rh,9.2mm);vertical-align:middle}
td.no{text-align:center;font-weight:800;font-size:11pt}
td.nm{font-weight:700;font-size:9.6pt;line-height:1.15}
td.sm{font-size:8.4pt;color:#333;line-height:1.15}
td.w{background:#fff}
td.fx{text-align:center;color:#333;background:#eef1f6;font-weight:700}
td.tot{background:#fff8e1}
td.lp{text-align:center;font-size:8pt;color:#333;background:#f3f4f6}
tr.spare td{height:var(--rh,8mm)}
.rule{font-size:8.3pt;color:#222;border-left:3px solid #13284a;padding:2px 8px;margin:2px 0 6px;background:#f5f7fa}
.sig{display:flex;gap:10px;margin-top:8px}
.sig div{flex:1;border:1px solid #6b7280;border-radius:4px;height:21mm;padding:3px 6px;font-size:8.2pt;color:#333;display:flex;flex-direction:column;justify-content:space-between}
.sig div span{border-top:1px dotted #6b7280;padding-top:2px}
.rk td{height:8.6mm}
.rk th{font-size:7.8pt;padding:3px 2px}
.rk td.sm{font-size:8pt}
thead{display:table-header-group}tr{break-inside:avoid}
.gr{background:#eef1f6;text-align:center;font-weight:700}
"""

def logo(): return '<img src="http://localhost:8765/assets/img/logo-jabar-open.png">'

def score_table(rows, fig_vt):
    if fig_vt:
        cols = '<col style="width:4%"><col style="width:20%"><col style="width:7%"><col style="width:15%"><col style="width:11%"><col style="width:6%"><col style="width:6.5%"><col style="width:6.5%"><col style="width:6.5%"><col style="width:6.5%"><col style="width:6%"><col style="width:7%"><col style="width:8%">'
        h = f'<table><colgroup>{cols}</colgroup><thead><tr><th>No</th><th class="l">Nama</th><th>No. atlet</th><th class="l">Klub</th><th class="l">Kategori</th><th>Lomp.</th><th>D</th><th>E1</th><th>E2</th><th>Rerata E</th><th>Penalti</th><th>Nilai</th><th>Nilai Lompat<br>(rata-rata)</th></tr></thead><tbody>'
        for e in rows + [None] * 2:
            for r in (1, 2):
                h += '<tr class="spare">' if e is None else '<tr>'
                if r == 1:
                    h += (f'<td class="no" rowspan=2>{e["start_order"]}</td><td class="nm" rowspan=2>{E(name(e))}</td><td class="sm" rowspan=2>{E(ano(e))}</td><td class="sm" rowspan=2>{E(e["club"])}</td><td class="sm" rowspan=2>{E(cat_short(e["category_id_name"]))}</td>'
                          if e else '<td rowspan=2></td><td rowspan=2></td><td rowspan=2></td><td rowspan=2></td><td rowspan=2></td>')
                h += f'<td class="lp">{r}</td>' + '<td class="w"></td>' * 6
                if r == 1: h += '<td class="tot" rowspan=2></td>'
                h += '</tr>'
        return h + '</tbody></table>'
    cols = '<col style="width:4%"><col style="width:22%"><col style="width:7%"><col style="width:16%"><col style="width:12%"><col style="width:6.5%"><col style="width:6.5%"><col style="width:6.5%"><col style="width:6.5%"><col style="width:5.5%"><col style="width:7%">'
    h = f'<table><colgroup>{cols}</colgroup><thead><tr><th>No</th><th class="l">Nama</th><th>No. atlet</th><th class="l">Klub</th><th class="l">Kategori</th><th>D</th><th>E1</th><th>E2</th><th>Rerata E</th><th>Penalti</th><th>Nilai Akhir</th></tr></thead><tbody>'
    for e in rows:
        h += f'<tr><td class="no">{e["start_order"]}</td><td class="nm">{E(name(e))}</td><td class="sm">{E(ano(e))}</td><td class="sm">{E(e["club"])}</td><td class="sm">{E(cat_short(e["category_id_name"]))}</td>' + '<td class="w"></td>' * 5 + '<td class="tot"></td></tr>'
    h += ('<tr class="spare">' + '<td></td>' * 10 + '<td class="tot"></td></tr>') * SPARE
    return h + '</tbody></table>'

def fest_table(rows):
    cols = '<col style="width:4%"><col style="width:25%"><col style="width:7%"><col style="width:18%"><col style="width:13%"><col style="width:7%"><col style="width:9%"><col style="width:8%"><col style="width:9%">'
    h = f'<table><colgroup>{cols}</colgroup><thead><tr><th>No</th><th class="l">Nama</th><th>No. atlet</th><th class="l">Klub</th><th class="l">Kategori</th><th>D</th><th>E (pengurangan)</th><th>Penalti</th><th>Nilai Akhir</th></tr></thead><tbody>'
    for e in rows:
        h += f'<tr><td class="no">{e["start_order"]}</td><td class="nm">{E(name(e))}</td><td class="sm">{E(ano(e))}</td><td class="sm">{E(e["club"])}</td><td class="sm">{E(cat_short(e["category_id_name"]))}</td><td class="fx">10,000</td><td class="w"></td><td class="w"></td><td class="tot"></td></tr>'
    h += ('<tr class="spare"><td></td><td></td><td></td><td></td><td></td><td class="fx">10,000</td><td></td><td></td><td class="tot"></td></tr>') * SPARE
    return h + '</tbody></table>'

R_FEST = 'Festival (WAG L1–L3, MAG L1–L2): D = 10 otomatis. Nilai Akhir = 10 − E (pengurangan) − Penalti. Hasil dipotong 3 desimal, tidak dibulatkan.'
R_SCORE = 'Nilai Akhir = D + Rerata E − Penalti, dengan Rerata E = (E1 + E2) ÷ 2. E1 dan E2 diisi sebagai nilai (10 − pengurangan). Hasil dipotong 3 desimal, tidak dibulatkan.'
R_VT_LVL = 'Lompat kategori Level: 1 lompatan.'
R_VT_FIG = 'Lompat kategori FIG (WAG Pre Junior, WAG Junior, MAG Junior): 2 lompatan. Nilai Lompat = rata-rata 2 lompatan (dipotong 3 desimal); nilai serba bisa memakai Lompatan 1. Seri pada Lompat: E lebih tinggi, lalu D.'

def sig(labels): return '<div class="sig">' + ''.join(f'<div>{E(l)}<span>Nama &amp; tanda tangan</span></div>' for l in labels) + '</div>'

def sheet(s, ln, app, rot_i, g, rows, idx, total):
    d = s['discipline']
    fest = [e for e in rows if kind(e)[0] == 'fest']
    sc = [e for e in rows if kind(e)[0] == 'score']
    fig = [e for e in sc if kind(e)[1] in FIG] if app == 'VT' else []
    lvl = [e for e in sc if e not in fig]
    h = f'<div class="sheet"><div class="hd">{logo()}<div class="t"><b>Lembar Penilaian Cadangan · {DN[d]} · Jabar Open 2026</b><span>{E(s["name"])} · {DAYS[s["day"]]} · {hm(s["start_time"])} – {hm(s["end_time"])} · {E(s["title"] or "")} · lembar {idx}/{total}</span></div>'
    h += f'<div class="app"><small>Alat</small><b>{APPN[app]} ({app})</b></div></div>'
    h += f'<div class="meta">{f"<div>Alur <b>{ln}</b></div>" if ln else ""}<div>Rotasi <b>{rot_i}</b></div><div>Grup <b>{g}</b></div><div><b>{len(rows)}</b> atlet</div><div style="flex:1">Urutan tampil sesuai nomor start list. Atlet tidak tampil: tulis DNS di kolom Nilai Akhir.</div></div>'
    if fest:
        h += f'<h3>Festival · {len(fest)} atlet</h3>' + fest_table(fest) + f'<div class="rule">{R_FEST}{" " + R_VT_LVL if app == "VT" else ""}</div>'
    if lvl:
        h += f'<h3>{"Kategori Level & FIG" if not fig else "Kategori Level"} · {len(lvl)} atlet</h3>' + score_table(lvl, False) + f'<div class="rule">{R_SCORE}{" " + R_VT_LVL if app == "VT" and any(kind(e)[1] not in FIG for e in lvl) else ""}</div>'
    if fig:
        h += f'<h3>Lompat FIG · {len(fig)} atlet</h3>' + score_table(fig, True) + f'<div class="rule">{R_SCORE} {R_VT_FIG}</div>'
    nt = bool(fest) + bool(lvl) + bool(fig)
    nrows = (len(fest) + SPARE if fest else 0) + (len(lvl) + SPARE if lvl else 0) + (2 * (len(fig) + 2) if fig else 0)
    rh = max(5.4, min(9.2, (138 - 20 * nt) / max(nrows, 1)))
    h = h.replace('<div class="sheet">', f'<div class="sheet" style="--rh:{rh:.2f}mm">', 1)
    labs = ['Juri D', 'Juri E1'] + ([] if not sc else ['Juri E2']) + ['Ketua Panel / Ketua Juri']
    return h + sig(labs) + '</div>'

def session_doc(s):
    d = s['discipline']; es = sorted([e for e in s['entries'] if e['status'] != 'batal'], key=lambda e: e['start_order'] or 0)
    groups = sorted({e['group'] for e in es if e['group']})
    out = []
    for lane, rows in rotation(d, groups):
        for ai, app in enumerate(APPS[d]):
            for ri, r in enumerate(rows):
                g = r[ai]
                if not g: continue
                grp = [e for e in es if e['group'] == g and (not lane or (e['lane'] or 0) == lane)]
                if grp: out.append((lane, app, ri + 1, g, grp))
    return ''.join(sheet(s, *o, i + 1, len(out)) for i, o in enumerate(out)), len(out)

def recap(cat, entries, sessions_of):
    c = CATS[cat]; code = c['code']; apps = c['apps']; rule = c['rule']; d = 'MAG' if code.startswith('MAG') else 'WAG'
    ach = rule.get('achievement'); appmed = rule.get('apparatus_medals'); n = len(apps)
    nm = entries[0]['category_id_name']
    h = f'<div class="sheet rkp"><div class="hd">{logo()}<div class="t"><b>Rekap Kategori (cadangan) · {E(nm)}</b><span>{E(sessions_of)} · {len(entries)} atlet · {"Achievement + peringkat serba bisa" if ach else "Peringkat serba bisa" + (" + medali per alat" if appmed else "")}</span></div><div class="app"><small>Kategori</small><b>{E(code)}</b></div></div>'
    w_app = (40 if not appmed else 44) / n
    cols = '<col style="width:4%"><col style="width:17%"><col style="width:13%">'
    head2 = ''
    for a in apps:
        if appmed: cols += f'<col style="width:{w_app*0.7:.2f}%"><col style="width:{w_app*0.3:.2f}%">'
        else: cols += f'<col style="width:{w_app:.2f}%">'
    extra = [('Total AA', 8)] + ([('Score<br>(AA ÷ %d)' % n, 7), ('Medali<br>Achievement', 7)] if ach else []) + [('Per. AA', 5), ('Medali AA', 7)]
    for _, w in extra: cols += f'<col style="width:{w}%">'
    h += f'<table class="rk"><colgroup>{cols}</colgroup><thead><tr><th rowspan=2>No</th><th class="l" rowspan=2>Nama</th><th class="l" rowspan=2>Klub</th>'
    for a in apps:
        h += f'<th colspan={2 if appmed else 1}>{a}</th>'
        head2 += '<th>Nilai</th><th>Per.</th>' if appmed else ''
    h += ''.join(f'<th rowspan=2>{t}</th>' for t, _ in extra) + '</tr>'
    h += f'<tr>{head2}</tr>' if appmed else '<tr></tr>'
    h += '</thead><tbody>'
    ncols = 3 + n * (2 if appmed else 1) + len(extra)
    for e in entries:
        h += f'<tr><td class="no">{e["start_order"]}</td><td class="nm">{E(name(e))}</td><td class="sm">{E(e["club"])}</td>' + '<td></td>' * (n * (2 if appmed else 1)) + '<td class="tot"></td>' + '<td></td>' * (len(extra) - 1) + '</tr>'
    h += ('<tr class="spare">' + '<td></td>' * ncols + '</tr>') * SPARE
    h += '</tbody></table>'
    tie_aa = f'jumlah {"5, lalu 4, 3, 2, 1" if d == "MAG" else "3, lalu 2, lalu 1"} alat terbaik; lalu total E; lalu total D; bila masih sama, seri'
    rules = []
    if ach: rules.append(f'Achievement: Score = total AA ÷ {n} alat (alat yang tidak diikuti tetap dihitung {n}), dipotong 3 desimal tanpa pembulatan. Gold ≥ 9,000 · Silver 8,500–8,999 · Bronze di bawah 8,500 (selama ada nilai). Achievement tidak dihitung di klasemen medali.')
    rules.append('Serba bisa (AA): peringkat 1 Emas, 2 Perak, 3 Perunggu, 4–6 medali mini Emas/Perak/Perunggu. Seri AA dipisah: ' + tie_aa + '.')
    if appmed:
        rules.append('Medali per alat juara 1–3. Seri per alat: ' + ('E lebih tinggi, lalu D; Lompat = rata-rata 2 lompatan (seri: E, lalu D), serba bisa memakai Lompatan 1.' if code in FIG else 'nilai serba bisa lebih tinggi; Lompat 1 lompatan.'))
    if rule.get('club_cap'): rules.append(f'Maksimal {rule["club_cap"]} penerima medali per klub (serba bisa dan per alat); atlet berikutnya dari klub yang sama dilewati, peringkat bergeser ke klub lain.')
    h += ''.join(f'<div class="rule">{E(r)}</div>' for r in rules)
    return h + sig(['Ketua Juri / TD', 'Sekretaris Pertandingan', 'Saksi / Pengawas']) + '</div>'

def doc(body):
    return f'<!doctype html><html lang="id"><head><meta charset="utf-8"><link href="https://fonts.googleapis.com/css2?family=Hanken+Grotesk:wght@400..800&display=swap" rel="stylesheet"><style>{CSS}</style></head><body>{body}</body></html>'

async def main():
    os.makedirs(OUT, exist_ok=True)
    stamp = datetime.datetime.now(datetime.UTC).replace(tzinfo=None) + datetime.timedelta(hours=7)
    ver = f'Data per {stamp.day} Desember 2026, {stamp:%H.%M} WIB'
    async with async_playwright() as p:
        b = await p.chromium.launch(); pg = await b.new_page()
        await pg.goto('http://localhost:8765/startlist.html')
        data = await pg.evaluate("""async ([u,k]) => (await fetch(u + '/rest/v1/rpc/public_startlist_sessions', {method:'POST', headers:{apikey:k, Authorization:'Bearer '+k, 'Content-Type':'application/json'}, body: JSON.stringify({p_discipline:null})})).json()""", [URL, KEY])
        sessions = sorted([s for s in data if s['discipline'] in ('WAG', 'MAG')], key=lambda s: (s['day'], s['start_time'], s['discipline'] != 'MAG'))
        foot = '<div style="width:100%;font-size:7pt;color:#666;padding:0 10mm;display:flex;justify-content:space-between;font-family:sans-serif"><span>Jabar Open 2026 · Lembar penilaian cadangan (internal panitia) · ' + ver + '</span><span>Halaman <span class="pageNumber"></span> / <span class="totalPages"></span></span></div>'
        async def render(body, fn):
            await pg.set_content(doc(body), wait_until='networkidle')
            # lebar konten A4 landscape (297-20 mm) dan tinggi (210-22 mm); setiap lembar dikecilkan agar muat satu halaman
            await pg.set_viewport_size({'width': 1047, 'height': 800})
            await pg.evaluate('''() => { const H = 188 / 25.4 * 96 - 28; document.querySelectorAll('.sheet:not(.rkp)').forEach(s => { const h = s.scrollHeight; if (h > H) s.style.zoom = (H / h).toFixed(3); }); }''')
            await pg.pdf(path=os.path.join(OUT, fn), format='A4', landscape=True, print_background=True, display_header_footer=True, header_template='<span></span>', footer_template=foot, margin={'top': '10mm', 'bottom': '12mm', 'left': '10mm', 'right': '10mm'})
        report = []
        for s in sessions:
            body, n = session_doc(s)
            fn = f'Penjurian-{"Putri" if s["discipline"]=="WAG" else "Putra"}-{s["name"].replace(" ", "-")}.pdf'
            await render(body, fn); report.append((fn, n, len(s['entries'])))
        # rekap per kategori, urut sesi pertama tampil
        bycat = {}; sess_of = {}
        for s in sessions:
            for e in sorted(s['entries'], key=lambda e: e['start_order'] or 0):
                if e['status'] == 'batal': continue
                bycat.setdefault(e['category_id'], []).append(e)
                sess_of.setdefault(e['category_id'], [])
                lab = f'{s["name"]} ({DAYS[s["day"]].split(",")[0]})'
                if lab not in sess_of[e['category_id']]: sess_of[e['category_id']].append(lab)
        body = ''.join(recap(c, es, ' & '.join(sess_of[c])) for c, es in bycat.items())
        await render(body, 'Rekap-Kategori-Artistik.pdf')
        await b.close()
    print(ver)
    for r in report: print(*r)
    print('rekap kategori', len(bycat))

asyncio.run(main())
