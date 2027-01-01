# host.py with a second player, a pointer and core options, for TIC-80's games: finds addresses in a game's memory and buttons for the arcade's bots.
# It loads the demo's own cores and games: see seek_new.py
import ctypes as C, struct, zlib, os
ENV=C.CFUNCTYPE(C.c_bool,C.c_uint,C.c_void_p); VID=C.CFUNCTYPE(None,C.c_void_p,C.c_uint,C.c_uint,C.c_size_t)
AS=C.CFUNCTYPE(None,C.c_int16,C.c_int16); AB=C.CFUNCTYPE(C.c_size_t,C.c_void_p,C.c_size_t); IP=C.CFUNCTYPE(None); IS=C.CFUNCTYPE(C.c_int16,C.c_uint,C.c_uint,C.c_uint,C.c_uint)
class GI(C.Structure): _fields_=[('path',C.c_char_p),('data',C.c_void_p),('size',C.c_size_t),('meta',C.c_char_p)]
class Var(C.Structure): _fields_=[('k',C.c_char_p),('v',C.c_char_p)]
B,Y,SEL,START,UP,DOWN,LEFT,RIGHT,A,X=[1<<i for i in range(10)]
class Core:
    def __init__(s,dll,rom,opts={}):
        s.l=C.CDLL(dll); s.fmt=0; s.btn=0; s.btn2=0; s.ptr=[0,0,0]; s.pic=None; s.want=True; s.opts=opts; s.keys={}
        s.cb=[ENV(s.env),VID(s.vid),AS(lambda a,b:None),AB(lambda p,n:n),IP(lambda:None),IS(s.inp)]
        for n,c in zip(['environment','video_refresh','audio_sample','audio_sample_batch','input_poll','input_state'],s.cb): getattr(s.l,'retro_set_'+n)(c)
        s.l.retro_init(); s.rom=open(rom,'rb').read(); s.path=rom.encode()
        s.l.retro_load_game.restype=C.c_bool; s.buf=C.create_string_buffer(s.rom,len(s.rom))
        g=GI(s.path,C.cast(s.buf,C.c_void_p),len(s.rom),None); assert s.l.retro_load_game(C.byref(g))
        s.l.retro_get_memory_data.restype=C.c_void_p; s.l.retro_get_memory_size.restype=C.c_size_t; s.l.retro_serialize_size.restype=C.c_size_t
        s.l.retro_serialize.argtypes=[C.c_void_p,C.c_size_t]; s.l.retro_unserialize.argtypes=[C.c_void_p,C.c_size_t]
    def env(s,cmd,d):
        cmd&=0xffff
        if cmd==10: s.fmt=C.cast(d,C.POINTER(C.c_uint))[0]; return True
        if cmd in(9,31): C.cast(d,C.POINTER(C.c_char_p))[0]=b'.'; return True
        if cmd==15:
            v=C.cast(d,C.POINTER(Var))[0]; o=s.opts.get((v.k or b'').decode())
            if o: s.keys[o]=o.encode(); C.cast(d,C.POINTER(Var))[0].v=s.keys[o]; return True
            return False
        if cmd==17: C.cast(d,C.POINTER(C.c_bool))[0]=False; return True
        if cmd==16 : 
            p=C.cast(d,C.POINTER(Var)); i=0
            while p[i].k: s.keys.setdefault('list',[]).append((p[i].k,p[i].v)); i+=1
            return True
        return False
    def vid(s,p,w,h,pitch):
        s.w,s.h=w,h
        if not p or not s.want: return
        s.raw=(C.string_at(p,pitch*h),pitch,w,h)
    def rgb(s):
        d,pitch,w,h=s.raw; o=bytearray(w*h*3); k=0
        if s.fmt==1:
            for y in range(h):
                r=d[y*pitch:y*pitch+w*4]; q=y*w*3
                o[q:q+w*3:3]=r[2::4]; o[q+1:q+w*3:3]=r[1::4]; o[q+2:q+w*3:3]=r[0::4]
        else:
            for y in range(h):
                for v in struct.unpack_from('<%dH'%w,d,y*pitch):
                    if s.fmt==2: o[k]=(v>>11)*255//31; o[k+1]=((v>>5)&63)*255//63
                    else: o[k]=((v>>10)&31)*255//31; o[k+1]=((v>>5)&31)*255//31
                    o[k+2]=(v&31)*255//31; k+=3
        return bytes(o),w,h
    def inp(s,port,dev,i,id):
        if (dev&255)==6 and not port: return s.ptr[id] if id<3 else 0
        if port: return ((s.btn2>>id)&1 if id!=256 else s.btn2) if port==1 and (dev&255)==1 else 0
        if (dev&255)!=1: return 0
        return s.btn if id==256 else (s.btn>>id)&1
    def run(s,n=1,b=0):
        s.btn=b
        for _ in range(n): s.l.retro_run()
    def mem(s,k=2):
        n=s.l.retro_get_memory_size(k); p=s.l.retro_get_memory_data(k)
        return C.string_at(p,n) if p and n else b''
    def save(s):
        n=s.l.retro_serialize_size(); b=C.create_string_buffer(n); assert s.l.retro_serialize(b,n); return b
    def load(s,b): assert s.l.retro_unserialize(b,len(b))
    def img(s): return s.rgb()
def png(path,o,w,h):
    raw=b''.join(b'\0'+o[y*w*3:(y+1)*w*3] for y in range(h)); ch=lambda t,d: struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
    open(path,'wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+ch(b'IDAT',zlib.compress(raw,6))+ch(b'IEND',b''))
def sheet(ims,cols,path):
    w=max(i[1] for i in ims); h=max(i[2] for i in ims); r=(len(ims)+cols-1)//cols; W=w*cols; o=bytearray(W*h*r*3)
    for n,(d,iw,ih) in enumerate(ims):
        for y in range(ih):
            q=((n//cols*h+y)*W+n%cols*w)*3; o[q:q+iw*3]=d[y*iw*3:(y+1)*iw*3]
    png(path,bytes(o),W,h*r)
GAMES=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../source/GMLibretro_gml/datafiles/games/')
CORE=os.environ.get('LR_CORE','sameboy_libretro.so')
