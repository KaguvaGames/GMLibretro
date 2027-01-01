# seek_new.py panda <level> <seed> | nib <seed> | paint <seed> | train <seed> | tobu <level> <seed>: buttons for the arcade's bots.
# TIC-80 has no saved states, so the process itself is copied (fork): each copy tries a plan, the best plan is played.
import sys,os,random,struct,json,ctypes as C,time
# Works on macOS and Linux, and makes files in this folder. The cores: LR_TIC80=<file>, LR_CORE=<SameBoy's file>
W=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,W)
from host_two import *
kind=sys.argv[1]; arg=[int(a) for a in sys.argv[2:]]; seed=arg[-1]; random.seed(seed*7919+len(kind))
ADD={'panda':'''
local T0=TIC function TIC() T0() pmem(240,Game.m) pmem(241,Game.t) if Plr and Plr.x then pmem(242,Plr.x//1) pmem(243,(Plr.y//1)&0xffff) pmem(244,Plr.score or 0) pmem(245,Plr.lives or 0) end end
''','nib':'''
local T0=TIC function TIC() T0() pmem(240,GAME.state or 0) pmem(241,GAME.life) pmem(242,GAME.score) if GAME.pl then local p=GAME.pl.pos+Camera.trs pmem(243,(p.x//1)&0xffff) pmem(244,(p.y//1)&0xffff) end end
''','paint':'','tobu':'','train':'''
local T0=TIC function TIC() T0() pmem(240,body[1][1]) pmem(241,body[1][2]) pmem(242,lx) pmem(243,ly) end
'''}[kind]
src={'panda':'panda','nib':'nibiruman','paint':'paint_duel','train':'night_train','tobu':'paint_duel'}[kind]
d=open(f'{GAMES}{src}.tic','rb').read(); o=b''; i=0; code=b''
while i+4<=len(d):
    t=d[i]&31; n=d[i+1]|d[i+2]<<8
    if t==5 and n==0: n=65536
    if t==5: code=d[i+4:i+4+n]+code
    elif t==16: import zlib; code=zlib.decompress(d[i+4:i+4+n]) if n<6 or d[i+4]==0x78 else code
    else: o+=d[i:i+4+n]
    i+=4+n
print('code',len(code)); code+=ADD.encode(); n=len(code); first=code[:65536] if n<65536 else None
# more than one part: the later bank comes first in the text
if n<65536: o+=bytes([5,n&255,n>>8,0])+code
else: o+=bytes([5|(1<<5),0,0,0])+code[:65536]+bytes([5,(n-65536)&255,(n-65536)>>8,0])+code[65536:]
R=f'{W}/seek_{kind}_{"_".join(map(str,arg))}.tic'; open(R,'wb').write(o)
c=Core(CORE,GAMES+'tobudx.gb') if kind=='tobu' else Core(os.environ.get('LR_TIC80','tic80_libretro.dylib'),R,{'tic80_pointer_device':'touchscreen','tic80_crop_border':'enabled'})
c.want=False; rec=[]
ram=c.l.retro_get_memory_data(2)
def pm(k,signed=False):
    v=C.cast(ram+0x14004+4*k,C.POINTER(C.c_uint32))[0]
    if signed: v&=0xffff; v=v-65536 if v>32767 else v
    return v
def play(n,b,b2=0,at=None,keep=True):
    if at: c.ptr=[int(at[0]),int(at[1]),0]
    c.btn2=b2; c.run(n,b)
    if keep: rec.append([n,b,b2,c.ptr[0],c.ptr[1]])
def best(plans,judge,horizon):
    out=[]; at=0; most=8
    while at<len(plans):
        kids=[]
        for p in plans[at:at+most]:
            r,w=os.pipe(); pid=os.fork()
            if pid==0:
                try: s=judge(p,horizon)
                except BaseException: s=-1e9
                os.write(w,struct.pack('d',s)); os._exit(0)
            os.close(w); kids.append((pid,r,p))
        for pid,r,p in kids:
            x=os.read(r,8); os.close(r); os.waitpid(pid,0); out.append((struct.unpack('d',x)[0] if len(x)==8 else -1e9,p))
        at+=most
    return max(out,key=lambda t:t[0])
DIR=[0,UP,DOWN,LEFT,RIGHT,UP|LEFT,UP|RIGHT,DOWN|LEFT,DOWN|RIGHT]
boot=0
if kind=='panda':
    play(20,0)
    if arg[0]>1:
        C.cast(c.l.retro_get_memory_data(0),C.POINTER(C.c_uint32))[0]=arg[0]
    play(20,0); play(4,B); play(20,0); play(4,B); play(60,0)
    for k in range(300):
        if pm(240)==4: break
        play(1,0)
    play(30,0)
    def road(p,h):
        for x in p: play(14,x,keep=False)
        play(4,B,keep=False); play(8,0,keep=False)
        return (100 if pm(240) in (2,5,6) else 0)-len(p)
    for k in range(8):
        v,p=best([[random.choice([UP,DOWN,LEFT,RIGHT]) for _ in range(random.randrange(0,7))] for _ in range(240)],road,0)
        if v>0: break
    print('road',v,p)
    for x in p: play(14,x)
    play(4,B); play(8,0)
    if pm(240)==2: play(160,0); play(4,B); play(8,0)
    for k in range(200):
        if pm(240)==6: break
        play(1,0)
    print('playing',pm(240),pm(242),pm(243)); boot=len(rec); x0=pm(242); lives=pm(245)
    A1=[(12,RIGHT),(24,RIGHT),(8,RIGHT|B),(16,RIGHT|B),(4,RIGHT|A),(10,0),(4,B),(12,LEFT),(8,LEFT|B),(4,A)]
    def plan():
        return [random.choices(A1,[6,8,8,6,4,1,1,1,1,1])[0] for _ in range(9)]
    def go(p,keep):
        for n,b in p:
            play(min(n,3),b,keep=keep); 
            if n>3: play(n-3,b&~A,keep=keep)
            play(1,b&~(A|B),keep=keep)
    def judge(p,h):
        s0=pm(244); go(p,False)
        m=pm(240)
        if m==8: return 1e5
        if m!=6 or pm(245)<lives: return -1e5+pm(242)
        # it must not be falling into a hole either
        play(26,0,keep=False)
        if pm(240) not in (6,8): return -5e4+pm(242)
        return pm(242)+(pm(244)-s0)*0.12
    stuck=0; last=0
    for s in range(130):
        n=32 if stuck<3 else 80
        v,p=best([plan() for _ in range(n)],judge,0)
        if v<-1000:
            for tries in range(4):
                v,p=best([plan()[:random.choice([3,5,9])] for _ in range(240)],judge,0)
                if v>-1000: break
            else: print('no way on at',s,pm(242)); break
        go(p[:3] if v<9e4 else p,True)
        if pm(242)<=last+4: stuck+=1
        else: stuck=0; last=pm(242)
        if s%10==0: print(s,pm(240),pm(242),pm(244),pm(245),round(v),flush=True)
        if pm(240)!=6: print('mode',pm(240)); break
        if stuck>14: print('stuck'); break
    if pm(240)==8: play(140,0)
    print('until',pm(242),'mode',pm(240))
if kind=='nib':
    play(40,0); play(4,B); play(150,0); boot=len(rec); now=[16000,0]
    def aim(a,r=20000): return [r*__import__('math').cos(a),r*__import__('math').sin(a)]
    import math; ang=0.0; life=pm(241)
    def judge(p,h):
        m,a,k=p; s0=pm(242)
        sx,sy=pm(243,1),pm(244,1); 
        for q in range(4): play(6,DIR[m]|B,at=target(a),keep=False)
        for q in range(4): play(6,DIR[k]|B,at=target(a),keep=False)
        if pm(241)<life or pm(240)==2: return -1e6
        px,py=pm(243,1),pm(244,1)
        return (pm(242)-s0)-abs(math.remainder(a-ang,2*math.pi))*25-(math.hypot(px-120,py-64)*0.4)+random.random()*8
    def target(a):
        x=pm(243,1)+math.cos(a)*50; y=pm(244,1)+math.sin(a)*50
        return [max(-32000,min(32000,(x/240*2-1)*32767)),max(-32000,min(32000,(y/136*2-1)*32767))]
    t0=time.time()
    for s in range(170):
        plans=[(random.randrange(9),ang+random.uniform(-2.6,2.6) if random.random()<.8 else ang,random.randrange(9)) for _ in range(40)]
        v,p=best(plans,judge,0)
        if v<-1e5: v,p=best([(random.randrange(9),random.uniform(0,6.28),random.randrange(9)) for _ in range(160)],judge,0)
        for q in range(2): play(6,DIR[p[0]]|B,at=target(p[1]))
        ang=p[1]
        if s%10==0: print(s,pm(241),pm(242),round(v),round(time.time()-t0),flush=True)
        if pm(241)<life: life=pm(241); print('hit',s)
        if pm(240)==2: print('over'); break
if kind=='paint':
    play(30,0); play(4,B); play(4,0); boot=len(rec); four=[UP,DOWN,LEFT,RIGHT]
    def judge(p,h):
        a0,b0=pm(0),pm(1)
        for x,y in p: play(7,x,y,keep=False)
        return (pm(0)-a0)+(pm(1)-b0)+random.random()*0.9-0.25*abs(pm(0)-pm(1))
    for s in range(150):
        ps=[]
        for _ in range(28):
            x=random.choice(four); y=random.choice(four); q=[]
            for k in range(8):
                if random.random()<.3: x=random.choice(four)
                if random.random()<.3: y=random.choice(four)
                q.append((x|(B if random.random()<.0 else 0),y))
            ps.append(q)
        v,p=best(ps,judge,0)
        for x,y in p[:2]: play(7,x,y)
        if pm(3)==2: break
    print('painted',pm(0),pm(1),pm(2)); play(200,0)
if kind=='train':
    play(30,0); play(4,RIGHT); play(4,0); boot=len(rec); four=[UP,DOWN,LEFT,RIGHT]
    def judge(p,h):
        s0=pm(0); near=99; e=0
        for k,x in enumerate(p):
            play(7,x,keep=False)
            if pm(1)==2: return -1000+k
            if pm(0)>s0 and not e: e=60-k
            if not e: near=min(near,abs(pm(240)-pm(242))+abs(pm(241)-pm(243))+k*.2)
        return e*3-(0 if e else near)
    for s in range(520):
        ps=[]
        for _ in range(26):
            x=rec[-1][1] or RIGHT; q=[]
            for k in range(26):
                if random.random()<.22: x=random.choice(four)
                q.append(x)
            ps.append(q)
        gx,gy=pm(242)-pm(240),pm(243)-pm(241); H=[RIGHT if gx>0 else LEFT]; V=[DOWN if gy>0 else UP]
        for a in (0,1,2):
            for t in ([a and V[0]]*(a>0)+H*max(1,abs(gx))+V*abs(gy), [H[0]]*(a>0)+V*max(1,abs(gy))+H*abs(gx), [UP]*a+H*abs(gx)+[DOWN]*(gy+a), [DOWN]*a+H*abs(gx)+[UP]*(-gy+a),[LEFT]*a+V*abs(gy)+[RIGHT]*(gx+a),[RIGHT]*a+V*abs(gy)+[LEFT]*(-gx+a)):
                t=[x for x in t if x]; ps.append((t+[t[-1]]*3)[:44] if t else [RIGHT]*3)
        v,p=best(ps,judge,0); play(7,p[0])
        if s%40==0: print(s,pm(0),round(v),flush=True)
        if pm(1)==2: print('crash',s); break
if kind=='tobu':
    lev=arg[0]; G=lambda a: C.cast(ram+a-0xC000,C.POINTER(C.c_uint8))[0]
    def poke3():
        if lev>1: C.cast(ram+0xA8,C.POINTER(C.c_uint8))[0]=3
    for i in range(400):
        if G(0xC0A5)==3: break
        if i>45: poke3(); rec.append([-1,0xA8,3]) if lev>1 else 0
        play(10,0)
        if G(0xC0A5)!=3: play(4,[START,A][i%2])
    play(60,0)
    for i in range(lev-1): play(4,RIGHT); play(50,0)
    play(4,A)
    for i in range(300):
        if G(0xC0A5)==4: break
        play(4,0)
    play(100+seed*7,0); boot=len(rec); print('in game',G(0xC0A5),G(0xC0A7))
    acts=[0,LEFT,RIGHT,B,B|LEFT,B|RIGHT,A|LEFT,A|RIGHT,A|UP]; P=lambda: G(0xC233)
    def judge(p,h):
        q=P()
        for a in p:
            play(8,a,keep=False)
            if G(0xC0A5)!=4: return 1e6 if G(0xC0A5)==6 else -1e6
            n=P()
            if n<q or n>q+12: return -1e6
            q=n
        return q*100+(128-G(0xC0C3))*.4+random.random()*20
    t0=time.time(); top=0
    for s in range(260):
        ps=[]
        for _ in range(72):
            q=[]; a=random.choice(acts)
            for k in range(9):
                if random.random()<.6: a=random.choice(acts)
                q.append(a)
            ps.append(q)
        v,p=best(ps,judge,0)
        if v<-1e5: v,p=best([[random.choice(acts) for _ in range(random.choice([4,6,9]))] for _ in range(400)],judge,0)
        q=P()
        for a in (p if v>9e5 else p[:2]): play(8,a)
        if s%20==0: print(s,P(),round(v),round(time.time()-t0),flush=True)
        if P()<q: print('fell at',s); break
        if v>9e5: print('won',s); break
        top+=P()>=112
        if top>50: break
out=[]
for r in rec[boot:]:
    if out and out[-1][1:]==r[1:]: out[-1][0]+=r[0]
    else: out.append(list(r))
json.dump({'boot':rec[:boot],'keys':out},open(f'{W}/bot_{kind}_{"_".join(map(str,arg))}.json','w'),separators=(',',':'))
print('DONE',kind,arg,sum(r[0] for r in out),'pictures')
