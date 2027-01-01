-- title:  Paint Duel
-- author: Kaguva
-- desc:   two rollers, one floor: paint more of it than the other
-- license: MIT
-- script: lua
-- The floor lies in the console's memory, so that a game around this one can read it:
--  0x8000 + 240*row + column: 0 nobody, 1 left player, 2 right player (24 columns, 13 rows)
--  0x14004 + 4*n: tiles of 1, tiles of 2, seconds left, state (0 waits, 1 plays, 2 over), x1, y1, x2, y2

W,H,S=24,13,10
OX,OY=0,6
PAL={0x15111f,0x2b2440,0x443a5e,0xffffff, 0xff4f5e,0xc22a4e,0xffa08c,0x7a1636, 0x2fc4ff,0x1c7fd6,0xa4f0ff,0x174a8c, 0xffd84a,0xff9a2e,0x54e08c,0x8f86b0}
for i,c in ipairs(PAL) do for k=0,2 do poke(0x3fc0+(i-1)*3+k,(c>>(16-8*k))&255) end end
function snd(ch,f,v,w)
 local a=0xff9c+18*ch
 poke(a,f&255) poke(a+1,(f>>8)|(v<<4))
 for i=0,15 do poke(a+2+i,w==1 and (i<8 and 0xff or 0) or (w==2 and (i*17) or ((i<8 and i*2 or 30-i*2)*17))) end
end
state,t,left,shake=0,0,30,0
P={} drops={}
function new()
 for y=0,H-1 do for x=0,W-1 do mset(x,y,0) end end
 P={{x=2,y=6,dx=1,dy=0,c=4,n=0,px=25,py=65,stun=0},{x=21,y=6,dx=-1,dy=0,c=8,n=0,px=215,py=65,stun=0}}
 for i,p in ipairs(P) do p.fx=p.x p.fy=p.y mset(p.x,p.y,i) end
 bomb={x=12,y=6,on=true,t=0} left=30 t=0
end
new()
function splash(who,cx,cy,r)
 for y=-r,r do for x=-r,r do
  local a,b=cx+x,cy+y
  if x*x+y*y<=r*r+1 and a>=0 and b>=0 and a<W and b<H then mset(a,b,who) end
 end end
 for i=1,26 do local a=i*2.4 drops[#drops+1]={x=OX+cx*S+5,y=OY+cy*S+5,dx=math.cos(a)*(1+i%5*.5),dy=math.sin(a)*(1+i%4*.5)-1,c=P[who].c+i%3,l=24+i%12} end
 shake=8
end
function step(i,p)
 local b=(i-1)*8
 if btn(b) then p.wx,p.wy=0,-1 elseif btn(b+1) then p.wx,p.wy=0,1 elseif btn(b+2) then p.wx,p.wy=-1,0 elseif btn(b+3) then p.wx,p.wy=1,0 end
 local v=btn(b+4) and .30 or .20
 if state~=1 then return end
 local d=math.abs(p.fx-p.x)+math.abs(p.fy-p.y)
 if d<=v then
  p.fx,p.fy=p.x,p.y
  if mget(p.x,p.y)~=i then
   mset(p.x,p.y,i)
   snd(i-1,(i==1 and 300 or 400)+(p.x+p.y)*9,5,0)
   drops[#drops+1]={x=OX+p.x*S+5,y=OY+p.y*S+5,dx=-p.dx,dy=-.8,c=p.c+2,l=12}
  end
  if bomb.on and bomb.x==p.x and bomb.y==p.y then bomb.on=false bomb.t=0 splash(i,p.x,p.y,3) snd(2,150,12,1) end
  local function free(dx,dy) local q=P[3-i] return p.x+dx>=0 and p.y+dy>=0 and p.x+dx<W and p.y+dy<H and not(q.x==p.x+dx and q.y==p.y+dy) end
  if p.wx and free(p.wx,p.wy) then p.dx,p.dy=p.wx,p.wy end
  if p.wx and free(p.dx,p.dy) then p.x=p.x+p.dx p.y=p.y+p.dy end
 else
  p.fx=p.fx+(p.x>p.fx and 1 or (p.x<p.fx and -1 or 0))*v
  p.fy=p.fy+(p.y>p.fy and 1 or (p.y<p.fy and -1 or 0))*v
 end
end
function roller(p,i)
 local x,y=OX+p.fx*S+5,OY+p.fy*S+5
 local bob=(t//5)%2
 circ(x,y+3,5,0)
 if p.dx~=0 then rect(x-p.dx*0+p.dx*4-2,y-5,4,11,p.c+2) line(x+p.dx*4,y-5,x+p.dx*4,y+5,3) else rect(x-5,y+p.dy*4-2,11,4,p.c+2) line(x-5,y+p.dy*4,x+5,y+p.dy*4,3) end
 circ(x-p.dx*2,y-2-bob-p.dy*2,4,p.c) circb(x-p.dx*2,y-2-bob-p.dy*2,4,p.c+3)
 local ex,ey=x-p.dx*2+p.dx*2,y-3-bob-p.dy*2+p.dy
 pix(ex-1,ey,3) pix(ex+1,ey,3) pix(ex-1,ey+1,0) pix(ex+1,ey+1,0)
end
function TIC()
 t=t+1
 for c=0,2 do local a=0xff9c+18*c+1 local v=peek(a) if t%3==0 and v>>4>0 then poke(a,(v&15)|(((v>>4)-1)<<4)) end end
 if state==0 then if btnp(4) or btnp(12) or btnp(0) or btnp(1) or btnp(2) or btnp(3) then new() state=1 end
 elseif state==1 then
  if t%60==0 then left=left-1 if left<=0 then state=2 t=0 snd(2,520,14,1) end end
  if not bomb.on then bomb.t=bomb.t+1 if bomb.t>150 then bomb={x=2+(t*7)%20,y=1+(t*5)%11,on=true,t=0} end end
 elseif t>200 then new() state=1 end
 local n={0,0}
 for i,p in ipairs(P) do step(i,p) end
 cls(0)
 local sx,sy=0,0 if shake>0 then shake=shake-1 sx=(shake%3-1)*shake//4 sy=(shake%2*2-1)*shake//4 end
 for y=0,H-1 do for x=0,W-1 do
  local v=mget(x,y) if v>0 then n[v]=n[v]+1 end
  local a,b=OX+x*S+sx,OY+y*S+sy
  if v==0 then rect(a,b,S-1,S-1,(x+y)%2==0 and 1 or 2)
  else local c=v==1 and 4 or 8 rect(a,b,S,S,c) line(a,b,a+S-1,b,c+2) line(a,b+S-1,a+S-1,b+S-1,c+1) if (x*7+y*3)%5==0 then circ(a+5,b+5,2,c+1) end end
 end end
 if bomb.on then local a,b=OX+bomb.x*S+5,OY+bomb.y*S+5 local r=4+(t//8)%2 circ(a,b,r+1,3) circ(a,b,r,12) circ(a-1,b-1,1,3) end
 for i,p in ipairs(P) do roller(p,i) end
 for i=#drops,1,-1 do local d=drops[i] d.x=d.x+d.dx d.y=d.y+d.dy d.dy=d.dy+.12 d.l=d.l-1 circ(d.x,d.y,d.l>10 and 1 or 0,d.c) if d.l<=0 then table.remove(drops,i) end end
 rect(0,0,240,6,0)
 local all=math.max(1,n[1]+n[2]) local w1=n[1]*110//(W*H) local w2=n[2]*110//(W*H)
 rect(0,1,w1*2,4,4) rect(240-w2*2,1,w2*2,4,8)
 rect(112,0,17,7,0) print(string.format("%02d",left),114,1,left<6 and t%20<10 and 12 or 3,true,1,true)
 if state==0 then rect(48,52,144,34,0) rectb(48,52,144,34,12) print("PAINT DUEL",61,58,12,false,2) print("press a button",84,75,3) end
 if state==2 then local w=n[1]>n[2] and 1 or 2 rect(48,52,144,34,0) rectb(48,52,144,34,P[w].c) print(w==1 and "RED WINS" or "BLUE WINS",68,58,P[w].c,false,2) print(n[1]*100//all.." : "..n[2]*100//all,102,75,3) end
 local q={n[1],n[2],left,state,P[1].x,P[1].y,P[2].x,P[2].y}
 for i,v in ipairs(q) do pmem(i-1,v) end
end
