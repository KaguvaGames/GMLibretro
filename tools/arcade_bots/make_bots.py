# Joins what the two searches found into datafiles/games/bots.json. Run it in this folder
import json,os,glob
def rle(l):
    o=[]
    for f,b in l:
        if o and o[-1][1]==b: o[-1][0]+=f
        else: o.append([f,b])
    return o
out={'tobu':[], 'libbet':[]}
for i in (1,2,3):
    d=json.load(open(f'tobu_{i}.json')); out['tobu'].append({'wait':d['boot'],'keys':rle([(d['frames'],k) for k in d['keys']])})
d=json.load(open('libbet_solved.json')); R=d['rec']; F=d['floors']
for k in (2,3,1,2):
    out['libbet'].append({'pre':rle([(800,0),(6,8),(90,0)]+[tuple(x) for x in R[:F[k]]]),'wait':0,'keys':rle([tuple(x) for x in R[F[k]:]]+[(60,0)])})
json.dump(out,open('../../source/GMLibretro_gml/datafiles/games/bots.json','w'),separators=(',',':'))
print({k:len(v) for k,v in out.items()})
