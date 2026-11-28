from pathlib import Path
from fractions import Fraction as Q
from itertools import product
import sys,json
sys.path.insert(0,str(Path(__file__).resolve().parent))
import seam as a
p=a.p
TARGET=(Q('.75'),Q('1.2'))
row8=(Q('.32'),Q('.45'));row9=(Q(0),Q('.10'))
def probe(original,target,share,scope):
 b=a.a.load_bases()
 for i,sch in [(8,original),(9,original)]:
    xs,_=p.knots(i,*sch)
    for (l,lo),(h,hi) in zip(xs,xs[1:]):
        if l<=scope[0]<=scope[1]<=h:break
    else:raise ValueError(f'scope crosses {i} {sch}')
 return [a.seam_corner(original,target,row8,row9,s,w,b) for w,s in product(share,scope)]
if __name__=='__main__':
 b=a.a.load_bases()
 s=Q('.2708135712937255')*p.header(8)[0][2]
 for i,sch in [(8,TARGET),(9,TARGET),(8,row8),(9,row9)]:
  print(i,sch,[(x,ref[0],(ref[1]["kind"],ref[1].get("idx")) if isinstance(ref[1],dict) else ref[1]) for q,ii,x,v,ref in p.active(i,*sch,s,Q(1))])
 for sh in [(Q('.5'),Q('.75')),(Q('.75'),Q('1.2'))]:
  for ex in ([sh,(Q('.7'),Q('.75'))] if sh[0]<Q('.75') else [sh,(Q('.75'),Q('.8'))]):
   try:
    ss=(Q('.2178'),Q('.2190')); breaks=sorted({*ss,*(x for i in (8,9) for x,y in p.knots(i,*sh)[0] if ss[0]<x<ss[1])}); results=[z for u,v in zip(breaks,breaks[1:]) for z in probe(sh,ex,(Q('.5993'),Q('.6292')),(u,v))]
    print('price',sh,ex,[int(x*10**12) for x in results])
   except Exception as exc: print('scope break',sh,exc)
