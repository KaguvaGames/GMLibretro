# Tobu Tobu Girl: a search with saved states. From each state every button is tried for 8 pictures; the best are kept.
# The climb is a byte at 0xC19E of the console's memory.   python3 climb_tobu.py <seed> <steps> <states kept>
from host import *
import random,sys,json
seed,steps,wide=map(int,sys.argv[1:4]); random.seed(seed)
c=Core(CORE,GAMES+'tobu.gb')
for i in range(34):
    c.run(30,0); c.run(4, START if i%4==3 else (A if i%4==1 and i>8 else 0))
c.want=False; c.run(40+seed*7); boot=40+seed*7
acts=[0,LEFT,RIGHT,B,B|LEFT,B|RIGHT,A|LEFT,A|RIGHT,A|UP]
P,PY=0xc19e-0xc000,0xc1a2-0xc000
beam=[(0,c.save(),None,0,0)]; F=8
for s in range(steps):
    new=[]
    for (fit,st,path,prog,stall) in beam:
        for a in acts:
            if random.random()<0.25: continue
            c.load(st); c.run(F,a); m=c.mem(); p=m[P]+256*0
            if p<prog-2 : continue
            stall2=0 if p>prog else stall+1
            f=p*100 - max(0,stall2-6)*12 + (128-m[PY])*0.35 + random.random()*30 + (m[0x1a5]*3)
            key=(m[P],m[PY]//4,m[0x1a3]//6,m[0x19d])
            new.append((f,c.save(),(a,path),p,stall2,key))
    new.sort(key=lambda t:-t[0]); seen=set(); beam=[]
    for t in new:
        if t[5] in seen: continue
        seen.add(t[5]); beam.append(t[:5])
        if len(beam)>=wide: break
    if not beam: print('all dead at',s); break
    if s%20==0: print(s,beam[0][3],round(beam[0][0]),flush=True)
    best=beam[0]
    if s%20==19 or s==steps-1:
        l=[];p=best[2]
        while p: l.append(p[0]); p=p[1]
        json.dump({'boot':boot,'frames':F,'keys':l[::-1],'progress':best[3]},open(f'tobu_{seed}.json','w'))
