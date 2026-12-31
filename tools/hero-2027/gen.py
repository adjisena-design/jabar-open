import random,math
R='#FF5436';N='#13284A';P='#FFE3DB';G='#E9C46F';W='#FFFFFF'
OFF={R:'#D9DCE1',N:'#C8CCD3',P:'#F1F2F4',G:'#E3E5E9',W:'#FFFFFF'}
def star(cx,cy,r,skip=()):
    w=.245*r; return ''.join(f'<rect x="{cx-w/2:.2f}" y="{cy-r:.2f}" width="{w:.2f}" height="{.64*r:.2f}" transform="rotate({a*45} {cx:.2f} {cy:.2f})"/>' for a in range(8) if a not in skip)
def tile(k,x,y,s,f,b,rot):
    q={'bulat':f'<circle cx="50" cy="50" r="31"/>','lengkung':'<path d="M0 100A100 100 0 0 1 100 0V36A64 64 0 0 0 36 100Z"/>','seperempat':'<path d="M0 100V0A100 100 0 0 1 100 100Z"/>','setengah':'<path d="M0 100A50 50 0 0 1 100 100Z"/>','diagonal':'<path d="M0 74.6L74.6 0H100V25.4L25.4 100H0Z"/>','balok':'<rect y="32" width="100" height="36"/>','bintang':star(50,50,44)}[k]
    return f'<g transform="translate({x} {y}) scale({s/100})"><rect width="100.6" height="100.6" fill="{b}"/><g fill="{f}" transform="rotate({rot} 50 50)">{q}</g></g>'
def grid(c,r,seed,on,s=100):
    rnd=random.Random(seed); K=['bulat','lengkung','seperempat','setengah','diagonal','balok','bintang','lengkung','seperempat']; pairs=[(R,P),(N,P),(N,W),(W,R),(R,W),(N,G),(W,N),(P,R),(G,N),(R,N)]
    o=''; prev=None; up=[None]*c
    for j in range(r):
        for i in range(c):
            while True:
                k=rnd.choice(K); f,b=rnd.choice(pairs)
                if k!=prev and k!=up[i]: break
            prev=k; up[i]=k
            if not on: f,b=OFF[f],OFF[b]
            if f==b: b='#F1F2F4'
            o+=tile(k,i*s,j*s,s,f,b,rnd.choice([0,90,180,270]))
    return f'<svg viewBox="0 0 {c*s} {r*s}" preserveAspectRatio="xMidYMid slice" aria-hidden="true" focusable="false">{o}</svg>'
LOOP=__import__('json').load(open('/home/claude/loop.json'))
def pita(w,h,y,lx,sx,sy,r,cls):
    sw=.245*r; q=sw*1.4
    d=f'M-20 {y}H{lx}'+''.join(f'L{lx+a*sw:.1f} {y+b*sw:.1f}' for a,b in LOOP)+f'H{sx-q:.1f}A{q:.1f} {q:.1f} 0 0 0 {sx} {y-q:.1f}V{sy+.36*r:.1f}'
    return f'<svg class="pita {cls}" viewBox="0 0 {w} {h}" aria-hidden="true" focusable="false"><path pathLength="1" d="{d}" fill="none" stroke="{R}" stroke-width="{sw:.2f}" stroke-linejoin="round"/><g class="st" style="transform-origin:{sx}px {sy}px" fill="{R}">{star(sx,sy,r,(4,))}</g></svg>'
def ikon(paths,cx,cy): return f'<svg viewBox="0 0 4 4.1" aria-hidden="true" focusable="false"><g fill="none" stroke="{N}" stroke-width=".52">'+''.join(f'<path d="{p}"/>' for p in paths)+f'</g><circle class="kepala" cx="{cx}" cy="{cy}" r=".42" fill="{R}"/></svg>'
IK={'art':ikon(['M.75 .5L2 1.55L3.25 .5','M2 1.45V3.2','M2 2.45L3.7 2.05','M.2 3.46H3.8'],2,.62),
'rit':ikon(['M1.4 1.45V3.8','M1.4 1.95H2.3','M1.5 2.55L.2 3.7','M3.65 1.95A.68 .68 0 1 1 2.29 1.95A.68 .68 0 1 1 3.65 1.95Z'],1.4,.75),
'aer':ikon(['M.55 .65V1.6H3.45V.65','M2 1.6V2.6','M.75 3.85L2 2.45L3.35 2.75V3.85'],2,.75)}
star_s=f'<svg class="bt" viewBox="0 0 100 100" aria-hidden="true" focusable="false"><g fill="{R}">{star(50,50,48)}</g></svg>'
T=open('/home/claude/home.tpl.html').read()
for k,v in {'PITA_D':pita(1440,300,270,430,1270,112,104,'d'),'PITA_M':pita(390,120,106,90,330,44,40,'m'),'TILES_OFF':grid(24,1,7,False),'TILES_ON':grid(6,5,21,True),'TILES_FT':grid(24,1,12,False),'IK_ART':IK['art'],'IK_RIT':IK['rit'],'IK_AER':IK['aer'],'STAR':star_s}.items(): T=T.replace('{{'+k+'}}',v)
assert '{{' not in T
open('/home/claude/jabar-open/index.html','w').write(T); print(len(T))
