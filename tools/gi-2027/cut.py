import cv2,numpy as np,subprocess,sys
MODE=sys.argv[1]; FPS=25
W,H=(1600,900) if MODE=='d' else (720,1280)
DET=cv2.FaceDetectorYN.create('yunet.onnx','',(1080,1920),.4,.3,800)
def halus(fr):
    B=[]
    for a in fr:
        r=DET.detect(a)[1]; B.append([] if r is None else [tuple(b[:4]) for b in r])
    for i,a in enumerate(fr):
        bx=[b for j in range(max(0,i-6),min(len(fr),i+7)) for b in B[j]]
        if not bx: continue
        m=np.zeros(a.shape[:2],np.uint8)
        for x,y,w,h in bx: cv2.ellipse(m,(int(x+w/2),int(y+h/2)),(int(w*.68)+2,int(h*.68)+2),0,0,360,255,-1)
        big=[b for b in B[i] if b[2]>55]; k=33 if big else 17
        m=cv2.GaussianBlur(m,(0,0),4)[...,None]/255.; s=cv2.resize(cv2.resize(a,None,fx=1/k*2,fy=1/k*2,interpolation=cv2.INTER_AREA),(a.shape[1],a.shape[0]),interpolation=cv2.INTER_CUBIC)
        fr[i]=(a*(1-m)+s*m).astype(np.uint8)
    return fr
def read(f,t0,n,step,rot=True,pp=0):
    if pp:
        h=read(f,t0,int(pp*50),1,rot); q=h+h[-2:0:-1]; return [q[i%len(q)].copy() for i in range(n)]
    c=cv2.VideoCapture(f); c.set(cv2.CAP_PROP_ORIENTATION_AUTO,0); fps=c.get(5); c.set(cv2.CAP_PROP_POS_FRAMES,int(t0*fps)); out=[]
    k=0
    while len(out)<n:
        ok,fr=c.read()
        if not ok: break
        if k%step==0: out.append(cv2.rotate(fr,cv2.ROTATE_90_COUNTERCLOCKWISE) if rot else fr)
        k+=1
    while len(out)<n: out.append(out[-1].copy())
    return halus(out) if rot and f!='C0042.mp4' else out
DK=np.array([92,54,32],np.float32); MD=np.array([190,158,136],np.float32); WH=np.array([255,254,253],np.float32) # BGR
def tone(im,gain=1.0,rib=False):
    g=cv2.cvtColor(im,cv2.COLOR_BGR2GRAY).astype(np.float32)/255*gain
    g=np.clip((g-.04)/.86,0,1); g=g*g*(3-2*g)*.35+g*.65
    g=g[...,None]; o=np.where(g<.5,DK+(MD-DK)*g*2,MD+(WH-MD)*(g-.5)*2)
    if rib:
        h=cv2.cvtColor(im,cv2.COLOR_BGR2HSV).astype(np.float32)
        m=((h[...,0]<17)|(h[...,0]>172))*np.clip((h[...,1]-165)/45,0,1)*np.clip((h[...,2]-95)/40,0,1)
        m=cv2.GaussianBlur(m.astype(np.float32),(0,0),1.1)[...,None]
        lit=np.array([54,84,255],np.float32)*(.80+.28*np.clip(h[...,2:3]/255,0,1)); o=o*(1-m)+np.clip(lit,0,255)*m
    return o
def crop(im,x,y,w,h,ow,oh): return cv2.resize(im[int(y):int(y+h),int(x):int(x+w)],(ow,oh),interpolation=cv2.INTER_AREA if w>ow else cv2.INTER_CUBIC)
S=lambda s:int(round(s*FPS))
def wide(f,t,d,y,step=2,gain=1.05,push=.05):
    n=S(d); fr=read(f,t,n,step); out=[]
    for i,a in enumerate(fr):
        z=1-push*i/n; w=1080*z; h=607.5*z; out.append(tone(crop(a,(1080-w)/2,y+(607.5-h)/2,w,h,W,H),gain))
    return out
ease=lambda t:1-(1-np.clip(t,0,1))**4
def triple(specs,d):
    n=S(d); G=26; pw=(W-2*G)//3; cols=[]
    M=np.zeros((H,W),np.float32)
    for k in range(3):
        x=k*(pw+G); r=46; cv2.rectangle(M,(x+r,0),(x+pw-r,H),1,-1); cv2.rectangle(M,(x,r),(x+pw,H-r),1,-1)
        for cx,cy in ((x+r,r),(x+pw-r,r),(x+r,H-r),(x+pw-r,H-r)): cv2.circle(M,(cx,cy),r,1,-1,cv2.LINE_AA)
    M=cv2.GaussianBlur(M,(0,0),.8)[...,None]
    for f,t,step,(x,y,w),g in specs:
        h=w*H/pw; cols.append([tone(crop(a,x,min(y,1920-h),w,h,pw,H),g) for a in read(f,t,n,step,True,1.35 if f=='C0028.mp4' else 0)])
    out=[]
    for i in range(n):
        c=np.full((H,W,3),255,np.float32)
        for k in range(3):
            e=ease((i/FPS-k*.12)/.7); a=cols[k][i]; x=k*(pw+G)
            vis=int(H*e)
            if vis<2: continue
            if k==1: c[:vis,x:x+pw]=a[:vis]
            else: c[H-vis:,x:x+pw]=a[H-vis:]
        out.append(c*M+255*(1-M))
    return out
def ai(t,d,rib,x0=0,w=1920):
    n=S(d); fr=read('ai.mp4',t,n,1,False)
    if MODE=='d': return [tone(cv2.resize(a,(W,H),interpolation=cv2.INTER_AREA),1.12,rib) for a in fr]
    out=[]; bh=int(W*1080/w)
    ramp=np.clip(np.arange(bh)/170,0,1)[:,None,None]; ramp=ramp*ramp*(3-2*ramp); rb=ramp[::-1]
    for a in fr:
        p=tone(cv2.resize(a[:,x0:x0+w],(W,bh),interpolation=cv2.INTER_AREA),1.12,rib); m=ramp*rb
        c=np.full((H,W,3),255,np.float32); y=H-bh-70; c[y:y+bh]=p*m+255*(1-m); out.append(c)
    return out
def port(f,t,d,step=2,box=(0,0,1080),g=1.05):
    x,y,w=box; h=w*H/W; return [tone(crop(a,x,min(y,1920-h),w,h,W,H),g) for a in read(f,t,S(d),step,True,1.35 if f=='C0028.mp4' else 0)]
if MODE=='d':
    shots=[lambda:triple([('C0037.mp4',.95,1,(0,60,1040),.92),('C0028.mp4',0,1,(0,250,860),1.1),('C0029.mp4',2.0,1,(60,120,980),1.1)],4.6),
     lambda:ai(0,1.68,True), lambda:wide('C0005.mp4',2.85,3.8,620,1,1.15),
     lambda:triple([('C0040.mp4',0,1,(0,0,1080),.95),('C0029.mp4',4.2,1,(60,120,980),1.1),('C0062.mp4',1.0,2,(0,0,1080),1.2)],5.0),
     lambda:ai(2.04,1.5,False), lambda:wide('C0059.mp4',0,3.4,740,2,.95), lambda:wide('C0040.mp4',.75,2.6,900,1,.95),
     lambda:triple([('C0032.mp4',2.0,2,(0,0,1080),1.15),('C0037.mp4',3.3,1,(0,60,1040),.92),('C0005.mp4',1.6,1,(0,0,1080),1.12)],6.0)]
else:
    shots=[lambda:port('C0037.mp4',.95,3.6,1,(0,60,1040),.92), lambda:ai(0,1.68,True,330,1250), lambda:port('C0028.mp4',0,3.4,1,(0,250,860),1.1),
     lambda:port('C0005.mp4',2.85,3.4,1,(0,0,1080),1.15), lambda:ai(2.04,1.5,False,430,1080),
     lambda:port('C0029.mp4',2.0,4.4,1,(60,120,980),1.1), lambda:port('C0032.mp4',.2,2.4,2,(0,0,1080),1.15), lambda:port('C0037.mp4',3.3,3.2,1,(0,60,1040),.92), lambda:port('C0059.mp4',0,2.6,2,(0,0,1080),.95), lambda:port('C0040.mp4',0,3.0,1,(0,0,1080),.95)]
X=8; p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgr24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-an','-c:v','libx264','-preset','slow','-crf','14','-pix_fmt','yuv420p',f'master_{MODE}.mp4'],stdin=subprocess.PIPE)
put=lambda f:p.stdin.write(np.clip(f,0,255).astype(np.uint8).tobytes())
first=None; tail=None; N=0
for s in shots:
    fr=s()
    if tail is None: first=[f.copy() for f in fr[:X]]; fr=fr[X:]     # awal dipakai untuk sambungan putaran
    else:
        for i in range(X): a=(i+1)/(X+1); put(tail[i]*(1-a)+fr[i]*a); N+=1
        fr=fr[X:]
    tail=fr[-X:]
    for f in fr[:-X]: put(f); N+=1
for i in range(X): a=(i+1)/(X+1); put(tail[i]*(1-a)+first[i]*a); N+=1
p.stdin.close(); p.wait(); print(MODE,N,N/FPS)
