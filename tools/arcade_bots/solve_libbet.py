# Libbet and the Magic Floor: reads each floor's shades from the video memory, plans a way over the tiles that finds
# every arrow, and presses the buttons. The count is at 0x4ED of the system memory, the goal at 0x4EC.
from host import *
import json,random
from collections import deque
c=Core(CORE,GAMES+'libbet.gb'); c.want=False
c.run(800); c.run(6,START); c.run(90)
S=0x4ed; ims=[]; random.seed(5)
D=[(0,-1,UP),(0,1,DOWN),(-1,0,LEFT),(1,0,RIGHT)]
rec=[]
def press(f,b): c.run(f,b); rec.append([f,b])
def board():
    v=c.mem(3); T=[[v[0x1800+y*32+x] for x in range(20)] for y in range(18)]
    sh={}; tr=set()
    xs=[(x,y) for y in range(15) for x in range(20) if T[y][x]<0x40 and T[y][x]&3==0 and x+1<20 and T[y+1][x]&0x3==1]
    x0=min(x for x,y in xs); y0=min(y for x,y in xs)
    for x,y in xs:
        k=((x-x0)//2,(y-y0)//2); q=[T[y][x],T[y][x+1],T[y+1][x],T[y+1][x+1]]
        sh[k]=(T[y][x]>>2)&3
        if any(t&0x30 for t in q): tr.add(k)
    door=None
    for y in range(y0):
        for x in range(20):
            if T[y][x] in(0x78,0x7c): door=(x-x0)//2
    return x0,y0,sh,tr,door
def pos(x0,y0): m=c.mem(); return ((m[0x594]-x0*8)//16,(m[0x596]-4-y0*8)//16)
def nexts(sh,p):
    for dx,dy,b in D:
        for k,extra in ((1,0),(2,A)):
            q=(p[0]+dx*k,p[1]+dy*k)
            if q in sh and (sh[q]-sh[p])%4 in(0,1): yield q,b|extra,(sh[q]-sh[p])%4==1
def route(sh,tr,p,goal,rng):
    # nearest goal: goal(q,scores) ; random among equals
    seen={p:None}; d=deque([p])
    while d:
        a=d.popleft(); l=list(nexts(sh,a)); rng.shuffle(l)
        for q,b,s in l:
            if goal(q,s):
                r=[(q,b)]
                while seen[a]: r.append((a,seen[a][1])); a=seen[a][0]
                return r[::-1]
            if q not in seen: seen[q]=(a,b); d.append(q)
    return None
def edges(sh): return {(p,b&0xf0) for p in sh for q,b,s in nexts(sh,p) if s}
def eroute(sh,T,p,rng):
    seen={p:None}; d=deque([p])
    while d:
        a=d.popleft(); l=list(nexts(sh,a)); rng.shuffle(l)
        for q,b,s in l:
            if s and (a,b&0xf0) not in T:
                r=[(q,b)]
                while seen[a]: r.append((a,seen[a][1])); a=seen[a][0]
                return r[::-1]
            if q not in seen: seen[q]=(a,b); d.append(q)
    return None
def plan(sh,T0,p):
    E=edges(sh); best=None
    for t in range(9000):
        T=set(T0); P=p; r=[]; hits=[]
        while len(T)<len(E):
            w=eroute(sh,T,P,random)
            if w is None: break
            for q,b in w:
                n0=len(T)
                if (sh[q]-sh[P])%4==1: T.add((P,b&0xf0))
                hits.append(len(T)>n0); P=q
            r+=w
        k=(-len(T),len(r)+4*(8-sum(hits[-8:])))
        if best is None or k<best[0]: best=(k,r)
    return best
def go(q,b,x0,y0):
    press(4,b); n=0; same=0; old=None
    while n<60:
        press(1,0); n+=1
        m=c.mem(); k=(m[0x594],m[0x596]); same=same+1 if k==old else 0; old=k
        if pos(x0,y0)==q and same>=2: break
        if same>12: break
    press(3,0); return pos(x0,y0)==q
floors=[]
for f in range(4):
    x0,y0,sh,tr,door=board(); p=pos(x0,y0); st=c.save(); at=len(rec); moves=[]; T=set(); print(' ways',len(edges(sh)),'goal',c.mem()[S-1])
    print('floor',f,'size',max(x for x,y in sh)+1,max(y for x,y in sh)+1,'at',p,'door',door,flush=True)
    if f==1:
        v=c.mem(3); print('MAP'); [print('no',' '.join('%02x'%v[0x1800+y*32+x] for x in range(20))) for y in range(18)]; print('no',c.mem()[S-5:S+1].hex(),[c.mem()[0x590+i] for i in range(4)])
    c.want=True; c.run(1); rec.append([1,0]); ims.append(c.img()); c.want=False
    for attempt in range(8):
        k,r=plan(sh,T,p)
        if attempt==0: print(' plan',k)
        ok=True
        for q,b in r:
            P0=pos(x0,y0)
            if not go(q,b,x0,y0): ok=False; print(' lost at',q,pos(x0,y0),sh[q],hex(b)); break
            if (sh[q]-sh[P0])%4==1: T.add((P0,b&0xf0))
            moves.append(c.mem()[S])
            if c.mem()[S]>=c.mem()[S-1]: break
        p=pos(x0,y0); x0,y0,sh,tr,door=board()
        if c.mem()[S]>=c.mem()[S-1]: break
    print(' tiles',len(tr),len(sh)); m=c.mem(); print(' score',m[S],'of',m[S-1],'moves',len(moves),'frames',sum(x[0] for x in rec[at:]),moves,flush=True)
    c.want=True; c.run(1); rec.append([1,0]); ims.append(c.img()); c.want=False
    floors.append(at)
    json.dump({'rec':rec,'floors':floors},open('libbet_solved.json','w'))
    if m[S]<m[S-1]: break
    w=[] if p==(door,0) else route(sh,tr,p,lambda q,s:q==(door,0),random)
    if w is None: print('no way to the door'); break
    for q,b in w: go(q,b,x0,y0)
    press(4,UP); press(150,0)
    if c.mem()[S]: print('not through the door',c.mem()[S-5:S+1]); break
sheet(ims,6,'s1.png')
