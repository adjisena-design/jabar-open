"""Start list artistik PDF dari data situs (public_startlist_sessions + podium training JSON).
Jalankan dari akar repo dengan server lokal di :8765:  python3 tools/startlist-pdf/build.py
Hasil: assets/files/startlist/*.pdf"""
import asyncio, json, html, re, os, datetime
from playwright.async_api import async_playwright
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
OUT = os.path.join(ROOT, 'assets', 'files', 'startlist')
CFG = open(os.path.join(ROOT, 'assets', 'js', 'config.js')).read()
URL = re.search(r"supabaseUrl:\s*'([^']+)'", CFG).group(1)
KEY = re.search(r"supabase(?:Anon)?Key:\s*'([^']+)'", CFG).group(1)
E = html.escape
DAYS = {'2026-12-12': 'Sabtu, 12 Desember 2026', '2026-12-13': 'Minggu, 13 Desember 2026', '2026-12-14': 'Senin, 14 Desember 2026', '2026-12-15': 'Selasa, 15 Desember 2026'}
# rincian waktu per sesi: (disiplin, sesi) -> warm up, march in, kompetisi, penghargaan (lembar Jadwal panitia)
PH = {('WAG', 1): ['07.30 – 08.00', '08.00 – 08.10', '08.10 – 09.30', '09.30 – 10.10'], ('WAG', 2): ['09.30 – 10.15', '10.15 – 10.25', '10.25 – 12.00', '12.30 – 13.30'],
      ('WAG', 3): ['13.00 – 13.45', '13.45 – 13.55', '13.55 – 15.30', '15.45 – 16.30'], ('MAG', 4): ['07.30 – 08.30', '08.30 – 08.40', '08.40 – 11.40', '11.45 – 12.25'],
      ('WAG', 4): ['08.00 – 08.30', '08.30 – 08.40', '08.40 – 10.00', '10.00 – 10.30'], ('WAG', 5): ['10.30 – 11.00', '11.00 – 11.10', '11.10 – 12.30', '12.30 – 13.10'],
      ('MAG', 6): ['13.00 – 13.30', '13.30 – 13.40', '13.40 – 15.00', '15.00 – 15.45'], ('WAG', 6): ['13.00 – 13.30', '13.30 – 13.40', '13.40 – 15.00', '15.00 – 15.45'],
      ('MAG', 7): ['08.00 – 08.30', '08.30 – 08.40', '08.40 – 10.00', '10.00 – 10.45'], ('WAG', 7): ['08.00 – 08.30', '08.30 – 08.40', '08.40 – 10.00', '10.00 – 10.45'],
      ('WAG', 8): ['10.30 – 11.00', '11.00 – 11.10', '11.10 – 12.00', '12.00 – 12.30'], ('WAG', 9): ['12.00 – 12.30', '12.30 – 12.40', '12.40 – 14.00', '14.00 – 14.40']}
PT = [('PT1', '09.00 – 10.30', 'WAG L4 – L5'), ('PT2', '10.30 – 12.00', 'WAG L4 · MAG Junior'), ('PT3', '12.30 – 14.00', 'WAG L4 – L5 · MAG L4'), ('PT4', '14.00 – 15.30', 'WAG L4 – L6 · Pre Junior · Junior')]
APPS = {'WAG': ['VT', 'UB', 'BB', 'FX'], 'MAG': ['FX', 'PH', 'SR', 'VT', 'PB', 'HB']}
APPN = {'VT': 'Meja Lompat', 'UB': 'Palang Bertingkat', 'BB': 'Balok Keseimbangan', 'FX': 'Lantai', 'PH': 'Kuda Pelana', 'SR': 'Gelang-gelang', 'PB': 'Palang Sejajar', 'HB': 'Palang Tunggal'}
DN = {'WAG': 'Artistik Putri', 'MAG': 'Artistik Putra'}
def hm(t): return t[:5].replace(':', '.') if t else ''
def cat_short(n): return re.sub(r' \(([^)]*)\)$', r' · \1', re.sub(r'^Level (\d)', r'L\1', re.sub(r'^Artistik Putr[ai] ', '', n)))
def rotation(d, groups):
    if d == 'WAG':
        mk = lambda g: [[g[0], g[1], g[2], g[3]], [g[3], g[0], g[1], g[2]], [g[2], g[3], g[0], g[1]], [g[1], g[2], g[3], g[0]]]
        out = []
        if any(g in 'ABCD' for g in groups): out.append((1, mk('ABCD')))
        if any(g in 'EFGH' for g in groups): out.append((2, mk('EFGH')))
        return out
    if 'K' in groups: return [(0, [['I', 'J', 'K', '', '', ''], ['K', 'I', 'J', '', '', ''], ['J', 'K', 'I', '', '', ''], ['', '', '', 'I', 'J', 'K'], ['', '', '', 'K', 'I', 'J'], ['', '', '', 'J', 'K', 'I']])]
    return [(0, [['I', 'J', '', '', '', ''], ['J', 'I', '', '', '', ''], ['', '', 'I', 'J', '', ''], ['', '', 'J', 'I', '', ''], ['', '', '', '', 'I', 'J'], ['', '', '', '', 'J', 'I']])]
def start_app(rot, d, g):
    for _, rows in rot:
        if g in rows[0]: return APPS[d][rows[0].index(g)]
    return ''
CSS = """
@page{size:A4;margin:16mm 13mm 16mm 13mm}
*{box-sizing:border-box}
body{font-family:'Hanken Grotesk',system-ui,sans-serif;color:#1d2433;font-size:9.4pt;margin:0}
.brand{display:flex;align-items:center;gap:14px;border-bottom:2px solid #13284a;padding-bottom:10px;margin-bottom:14px}
.brand img{height:46px}
.brand h1{font-size:17pt;margin:0;color:#13284a;letter-spacing:-.02em}
.brand p{margin:2px 0 0;color:#5b6577;font-size:9pt}
h2{font-size:13pt;color:#13284a;margin:0 0 6px}
.meta{color:#5b6577;font-size:8.6pt;margin:0 0 10px}
table{width:100%;border-collapse:collapse;margin:0 0 10px}
th{background:#13284a;color:#fff;font-weight:700;font-size:8pt;text-align:left;padding:4px 6px;letter-spacing:.02em}
td{padding:3.2px 6px;border-bottom:1px solid #e1e6ef;vertical-align:top}
tr:nth-child(even) td{background:#f6f8fb}
.c{text-align:center}.r{text-align:right}.num{font-variant-numeric:tabular-nums}
.no{width:34px;text-align:center;font-weight:700}.ano{width:64px;color:#5b6577;font-size:8.4pt}
.nm{font-weight:700}
.sum td{font-size:8.6pt;white-space:nowrap}.sum td.lv{white-space:normal}
.at{table-layout:fixed}.at col.a{width:6%}.at col.b{width:30%}.at col.c{width:9%}.at col.d{width:35%}.at col.e{width:20%}.sum .day td{background:#e8eef7;font-weight:800;color:#13284a}
.pt td.ses{color:#7a5a00}
.ses-head{display:flex;justify-content:space-between;align-items:flex-end;gap:10px;border:1px solid #d6dde9;border-left:5px solid #13284a;border-radius:6px;padding:8px 12px;margin:0 0 10px}
.ses-head.mag{border-left-color:#1f6feb}
.ses-head b{font-size:14pt;color:#13284a}
.ses-head span{color:#5b6577;font-size:8.8pt}
.phase{display:flex;gap:6px;margin:0 0 10px}
.phase div{flex:1;border:1px solid #e1e6ef;border-radius:5px;padding:4px 6px;font-size:8pt;color:#5b6577}
.phase div b{display:block;color:#1d2433;font-size:9pt}
.rot{display:flex;gap:12px;margin:0 0 8px}
.rot table{width:auto}.rot th,.rot td{text-align:center;padding:3px 8px}
.rot small{display:block;color:#5b6577;font-size:7.6pt}
.lane{font-size:8.4pt;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:#5b6577;margin:10px 0 4px}
.grp{break-inside:auto}
.gh{display:flex;gap:10px;align-items:baseline;background:#e8eef7;padding:4px 8px;border-radius:5px 5px 0 0;margin-top:6px}
.gh b{color:#13284a;font-size:10pt}.gh span{color:#5b6577;font-size:8.4pt}.gh .sa{margin-left:auto;color:#13284a;font-weight:700}
.dns td{color:#9aa3b2;text-decoration:line-through}
.note{font-size:8.2pt;color:#5b6577;border-top:1px solid #e1e6ef;padding-top:6px;margin-top:8px}
.pb{break-before:page}
thead{display:table-header-group}tr{break-inside:avoid}
"""
def brand(sub):
    return f'<div class="brand"><img src="http://localhost:8765/assets/img/logo-jabar-open.png"><div><h1>Start List Artistik · Jabar Open 2026</h1><p>{E(sub)}</p></div></div>'
def athlete_table(rows, pt=False):
    h = '<table class="at"><colgroup><col class=a><col class=b><col class=c><col class=d><col class=e></colgroup><thead><tr><th class="c">No</th><th>Nama</th><th>No. atlet</th><th>Klub</th><th>Kategori</th></tr></thead><tbody>'
    for r in rows:
        h += f'<tr class="{"dns" if r.get("dns") else ""}"><td class="no num">{r["no"]}</td><td class="nm">{E(r["name"])}</td><td class="ano num">{E(r["ano"])}</td><td>{E(r["club"])}</td><td>{E(r["cat"])}</td></tr>'
    return h + '</tbody></table>'
def summary(sessions, pt):
    h = '<h2>Jadwal sesi</h2><p class="meta">Gymnasium Arcamanik, Bandung. Warm up, march in, kompetisi, dan penghargaan sesuai jadwal resmi panitia.</p>'
    h += '<table class="sum"><thead><tr><th>Sesi</th><th>Disiplin</th><th>Jam</th><th>Level &amp; kategori</th><th class="r">Atlet</th><th>Warm up</th><th>March in</th><th>Kompetisi</th><th>Penghargaan</th></tr></thead><tbody>'
    h += f'<tr class="day"><td colspan="9">{DAYS["2026-12-12"]} · Podium training</td></tr>'
    for k, t, lab in pt:
        h += f'<tr class="pt"><td class="ses"><b>PT {k[2]}</b></td><td>Putra/Putri</td><td class="num">{t}</td><td class="lv">{E(lab)}</td><td class="r num">{len(PTD[k])}</td><td colspan="4"></td></tr>'
    day = None
    for s in sessions:
        if s['day'] != day:
            day = s['day']; h += f'<tr class="day"><td colspan="9">{DAYS[day]} · Kompetisi</td></tr>'
        n = int(re.sub(r'\D', '', s['name'])); ph = PH.get((s['discipline'], n), ['', '', '', ''])
        h += f'<tr><td><b>{E(s["name"])}</b></td><td>{DN[s["discipline"]].replace("Artistik ", "")}</td><td class="num">{hm(s["start_time"])} – {hm(s["end_time"])}</td><td class="lv">{E(s["title"] or "")}</td><td class="r num">{len(s["entries"])}</td>' + ''.join(f'<td class="num">{p}</td>' for p in ph) + '</tr>'
    tot = sum(len(s['entries']) for s in sessions)
    h += f'</tbody></table><p class="note">Total {tot} atlet kompetisi ({sum(len(s["entries"]) for s in sessions if s["discipline"]=="WAG")} putri, {sum(len(s["entries"]) for s in sessions if s["discipline"]=="MAG")} putra). Technical Meeting Artistik Putra &amp; Putri: Jumat, 11 Desember 2026, 16.00 WIB, via Zoom Meetings: https://zoom.us/j/97264852492?pwd=aLwgqZ2Z09DZoQXOuy0cPw0l9aWEAD.1 (Meeting ID 972 6485 2492, passcode 496490). Nomor sesi dipakai bersama putra dan putri. Versi terbaru selalu di gimnastikjabaropen2026.com/startlist.html.</p>'
    return h
def pt_section(k, t, lab, first):
    rows = [{'no': i + 1, 'name': r[1], 'ano': r[4], 'club': r[2], 'cat': cat_short(r[3]) + (' (Putra)' if 'Putra' in r[3] else '')} for i, r in enumerate(PTD[k])]
    return f'<div class="{"" if first else "pb"}"><div class="ses-head"><div><b>Podium Training Sesi {k[2]}</b><br><span>{E(lab)}</span></div><span>{DAYS["2026-12-12"]} · {t} · {len(rows)} atlet</span></div>{athlete_table(rows, True)}</div>'
def ses_section(s, first=False):
    d = s['discipline']; n = int(re.sub(r'\D', '', s['name']))
    es = s['entries']; groups = sorted({e['group'] for e in es if e['group']})
    rot = rotation(d, groups); ph = PH.get((d, n))
    h = f'<div class="{"" if first else "pb"}"><div class="ses-head {"mag" if d=="MAG" else ""}"><div><b>{E(s["name"])} · {DN[d]}</b><br><span>{E(s["title"] or "")}</span></div><span>{DAYS[s["day"]]} · {hm(s["start_time"])} – {hm(s["end_time"])} · {len(es)} atlet</span></div>'
    if ph: h += '<div class="phase">' + ''.join(f'<div>{lab}<b>{p}</b></div>' for lab, p in zip(['Warm up', 'March in', 'Kompetisi', 'Penghargaan'], ph)) + '</div>'
    h += '<div class="rot">' + ''.join(f'<div><table><thead><tr><th>Rotasi</th>' + ''.join(f'<th>{a}</th>' for a in APPS[d]) + '</tr></thead><tbody>' + ''.join(f'<tr><td>{i+1}</td>' + ''.join(f'<td><b>{g}</b></td>' for g in r) + '</tr>' for i, r in enumerate(rows)) + f'</tbody></table>{f"<small>Alur {lane}</small>" if lane else ""}</div>' for lane, rows in rot) + '</div>'
    lanes = sorted({e['lane'] or 0 for e in es})
    for ln in lanes:
        if ln: h += f'<div class="lane">Alur {ln}</div>'
        for g in groups:
            rows = [e for e in es if e['group'] == g and (e['lane'] or 0) == ln]
            if not rows: continue
            sa = start_app(rot, d, g)
            h += f'<div class="grp"><div class="gh"><b>Grup {g}</b><span>{len(rows)} atlet</span>{f"<span class=sa>Mulai di {APPN[sa]}</span>" if sa else ""}</div>'
            h += athlete_table([{'no': e['start_order'], 'name': ' / '.join(a['name'] for a in e['athletes']), 'ano': ' / '.join(a['athlete_no'] or '' for a in e['athletes']), 'club': e['club'], 'cat': cat_short(e['category_id_name']), 'dns': e['status'] == 'dns'} for e in rows]) + '</div>'
    return h + '</div>'
def doc(body, sub):
    return f'<!doctype html><html lang="id"><head><meta charset="utf-8"><link href="https://fonts.googleapis.com/css2?family=Hanken+Grotesk:wght@400..800&display=swap" rel="stylesheet"><style>{CSS}</style></head><body>{brand(sub)}{body}</body></html>'
async def main():
    global PTD
    os.makedirs(OUT, exist_ok=True)
    PTD = json.load(open(os.path.join(ROOT, 'assets', 'files', 'podium-training-artistik.json')))
    stamp = datetime.datetime.now(datetime.UTC).replace(tzinfo=None) + datetime.timedelta(hours=7)
    ver = f'Data per {stamp.day} Desember 2026, {stamp:%H.%M} WIB'
    async with async_playwright() as p:
        b = await p.chromium.launch(); pg = await b.new_page()
        await pg.goto('http://localhost:8765/startlist.html')
        data = await pg.evaluate("""async ([u,k]) => { const r = await fetch(u + '/rest/v1/rpc/public_startlist_sessions', {method:'POST', headers:{apikey:k, Authorization:'Bearer '+k, 'Content-Type':'application/json'}, body: JSON.stringify({p_discipline:null})}); return r.json(); }""", [URL, KEY])
        sessions = sorted([s for s in data if s['discipline'] in ('WAG', 'MAG')], key=lambda s: (s['day'], s['start_time'], s['discipline'] != 'MAG'))
        foot = '<div style="width:100%;font-size:7pt;color:#8a93a3;padding:0 13mm;display:flex;justify-content:space-between;font-family:sans-serif"><span>Jabar Open 2026 · Start list Artistik · ' + ver + '</span><span>Halaman <span class="pageNumber"></span> / <span class="totalPages"></span></span></div>'
        async def render(htmlstr, name):
            await pg.set_content(htmlstr, wait_until='networkidle')
            await pg.pdf(path=os.path.join(OUT, name), format='A4', print_background=True, display_header_footer=True, header_template='<span></span>', footer_template=foot, margin={'top': '14mm', 'bottom': '16mm', 'left': '13mm', 'right': '13mm'})
        full = summary(sessions, PT) + ''.join(pt_section(k, t, lab, False) for k, t, lab in PT) + ''.join(ses_section(s) for s in sessions)
        await render(doc(full, f'12–15 Desember 2026 · Gymnasium Arcamanik, Bandung · {ver}'), 'Start-List-Artistik-Jabar-Open-2026.pdf')
        ptb = ''.join(pt_section(k, t, lab, i == 0) for i, (k, t, lab) in enumerate(PT))
        await render(doc(ptb, f'Podium training · Sabtu, 12 Desember 2026 · {ver}'), 'Podium-Training-Artistik.pdf')
        files = []
        for s in sessions:
            n = re.sub(r'\D', '', s['name']); fn = f'Start-List-{"Putri" if s["discipline"]=="WAG" else "Putra"}-Sesi-{n}.pdf'
            await render(doc(ses_section(s, True), f'{DN[s["discipline"]]} · {ver}'), fn); files.append(fn)
        await b.close()
        json.dump({'version': ver, 'sessions': [{'discipline': s['discipline'], 'name': s['name'], 'file': f'Start-List-{"Putri" if s["discipline"]=="WAG" else "Putra"}-Sesi-{re.sub(r"[^0-9]", "", s["name"])}.pdf'} for s in sessions]}, open(os.path.join(OUT, 'index.json'), 'w'))
        print(ver, len(files), 'session files')
asyncio.run(main())
