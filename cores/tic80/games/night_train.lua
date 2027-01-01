-- title:  Night Train
-- author: Kaguva
-- desc:   a train at night: every lantern is one more wagon
-- license: MIT
-- script: lua
-- For a game around this one: pmem 0 wagons, 1 state (0 waits, 1 runs, 2 over), 2 best
PAL={0x0b1026,0x18234a,0x263a6e,0xffffff, 0xffd35a,0xff8a3c,0xe0405a,0x7c2350, 0x2e7d5b,0x1c5247,0x6cc96a,0x8a6a4a, 0x57d0e8,0x3a78c8,0xc9d6ee,0x5a6a9a}
for i,c in ipairs(PAL) do for k=0,2 do poke(0x3fc0+(i-1)*3+k,(c>>(16-8*k))&255) end end
S=8 W,H=30,17
function snd(ch,f,v)
 local a=0xff9c+18*ch poke(a,f&255) poke(a+1,(f>>8)|(v<<4))
 for i=0,15 do poke(a+2+i,(i<8 and i*2 or 30-i*2)*17) end
end
seed=77 function rnd(n) seed=(seed*1103515245+12345)&0x7fffffff return (seed>>8)%n end
stars={} for i=1,60 do stars[i]={rnd(240),rnd(136),rnd(60)} end
trees={}
function new()
 body={{8,8},{7,8},{6,8},{5,8}} dx,dy,nx,ny=1,0,1,0 f=0 t=0 smoke={} grow=0 score=4 trees={}
 for i=1,16 do local x,y=1+rnd(28),1+rnd(15) if y~=8 then trees[#trees+1]={x,y} end end
 lamp()
end
function hit(x,y,skip) if x<0 or y<0 or x>=W or y>=H then return true end
 for i=1,#body-(skip or 0) do if body[i][1]==x and body[i][2]==y then return true end end
 for _,q in ipairs(trees) do if q[1]==x and q[2]==y then return true end end end
function lamp() for i=1,200 do lx,ly=1+rnd(28),1+rnd(15) if not hit(lx,ly) then return end end end
state=0 best=0 new()
SP=7
function pos(i) local a=body[i] local b=body[i-1] local k=f/SP
 if i==1 then return (a[1]+dx*k)*S+4,(a[2]+dy*k)*S+4,dx,dy end
 return (a[1]+(b[1]-a[1])*k)*S+4,(a[2]+(b[2]-a[2])*k)*S+4,b[1]-a[1],b[2]-a[2] end
function TIC()
 t=t+1
 for c=0,2 do local a=0xff9c+18*c+1 local v=peek(a) if t%3==0 and v>>4>0 then poke(a,(v&15)|(((v>>4)-1)<<4)) end end
 if btn(0) and dy==0 then nx,ny=0,-1 elseif btn(1) and dy==0 then nx,ny=0,1 elseif btn(2) and dx==0 then nx,ny=-1,0 elseif btn(3) and dx==0 then nx,ny=1,0 end
 if state==0 and (btnp(4) or btn(0) or btn(1) or btn(3)) then state=1 end
 if state==2 and t>120 then new() state=1 end
 if state==1 then
  f=f+1
  if f>=SP then f=0
   local x,y=body[1][1]+dx,body[1][2]+dy
   table.insert(body,1,{x,y}) if grow>0 then grow=grow-1 else table.remove(body) end
   if x==lx and y==ly then grow=grow+1 score=score+1 best=math.max(best,score) lamp() snd(1,500+score*14,11) snd(2,750+score*14,8) flash=10 end
   dx,dy=nx,ny
   if hit(x+dx,y+dy,1) then state=2 t=0 snd(0,90,15) end
   if #body%2==0 then snd(0,(#smoke%2==0) and 110 or 95,5) end
  end
  if t%5==0 then local x,y=pos(1) smoke[#smoke+1]={x,y-5,0} end
 end
 cls(0)
 for i,s in ipairs(stars) do pix(s[1],s[2],(t+s[3])%60<6 and 14 or 2) end
 for y=0,H-1 do for x=0,W-1 do if (x+y)%2==0 then rect(x*S,y*S,S,S,1) end end end
 -- the light of the lantern and of the train
 local function glow(x,y,r) for a=-r,r,2 do for b=-r,r,2 do if a*a+b*b<r*r and ((a+b)//2)%2==0 then pix(x+a,y+b,2) end end end end
 local x,y,a,b=pos(1) glow(x+a*16,y+b*16,14) glow(lx*S+4,ly*S+4,13+(t//10)%2)
 -- rails
 for i=1,#body do local p=body[i] local X,Y=p[1]*S,p[2]*S rectb(X+1,Y+1,6,6,15) end
 for _,q in ipairs(trees) do local X,Y=q[1]*S+4,q[2]*S rect(X-1,Y+5,2,3,11) tri(X-5,Y+6,X+5,Y+6,X,Y-1,9) tri(X-4,Y+3,X+4,Y+3,X,Y-4,8) line(X-1,Y-2,X+2,Y+2,10) end
 local X,Y=lx*S+4,ly*S+4 circ(X,Y,3+(t//10)%2,5) circ(X,Y,2,4) pix(X,Y,3)
 for i=#body,1,-1 do local x,y,a,b=pos(i)
  if i>1 then local c=({6,12,4,10,13})[i%5+1] rect(x-3,y-3,7,7,c) rectb(x-3,y-3,7,7,0) rect(x-1,y-1,3,3,(t//20+i)%4==0 and 3 or 4)
  else rect(x-4,y-4,9,9,6) rectb(x-4,y-4,9,9,7) circ(x+a*3,y+b*3,2,4) pix(x+a*4,y+b*4,3) rect(x-1-a*2,y-1-b*2,3,3,3) end
 end
 for i=#smoke,1,-1 do local s=smoke[i] s[3]=s[3]+1 s[2]=s[2]-.25 circ(s[1]-s[3]*.12*dx,s[2],1+s[3]//9,s[3]<14 and 14 or 15) if s[3]>30 then table.remove(smoke,i) end end
 flash=math.max(0,(flash or 0)-1) if flash>0 then circb(x,y,24-flash*2,4) circb(x,y,26-flash*2,5) end
 print(score,4,4,3,false,2)
 if state==0 then rect(46,50,148,36,0) rectb(46,50,148,36,4) print("NIGHT TRAIN",56,57,4,false,2) print("press a button",84,75,14) end
 pmem(0,score) pmem(1,state) pmem(2,best)
end
