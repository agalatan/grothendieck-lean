"""Reprice original raw pointwise Stein polynomials on a neighboring excess interval."""
from fractions import Fraction as Q
from functools import cache
from itertools import product
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
import pool_atlas as a
p=a.p

def candidates(i,s):
    bank=p.bank(i,False);eligible={}
    for sl in bank["cells"]:
        trained=Q(sl['s_lo']),Q(sl['s_hi'])
        try:
            ks=p.active(i,*trained,s,Q(1))
        except (ValueError,AssertionError):continue
        if all(q==0 or ref[0]=='plain' or ref[1]["kind"]=='anti' for q,_,x,u,ref in ks):
            key=tuple((str(x),repr(ref)) for q,_,x,u,ref in ks if q)
            eligible[key]=trained
    return list(eligible.values())
def rawcost(c8,c9,s,w,e):
    cs=p.active(8,*c8,s,1-w)+p.active(9,*c9,s,w)
    f=0;d=[Q(0)]*6
    for q,i,x,val,ref in cs:
        if not q:continue
        p.checked(ref[0]=='plain' or ref[1]['kind']=='anti','missing global source')
        C,dd,m=p.summary(i,x,val,ref,e)
        p.checked(q>=0 and m>=0,'invalid convex weights')
        f+=q*C
        for j in range(5):d[j]+=q*dd[j]
        d[5]+=q*m*p.sparse.sqrt_upper(e)
    return f,tuple(d)
def seam_corner(original,target,c8,c9,s,w,bs):
    p.checked(0<=w<=1 and original[0]<=target[0]<=target[1]<=original[1],"incompatible shape/weight")
    old=a.costs(original,s,w,target[0])[0]
    bound=[]
    for e in target:
        c,d=rawcost(c8,c9,s,w,e)
        bound.append(c if not e else c+e*min(a.dual(d,b) for b in bs))
    return old-max(bound)
if __name__=='__main__':
    s=Q('.2708135712937255')*p.header(8)[0][2];w=Q(21749004997213,35156250000000);bs=a.load_bases()
    for i in (8,9):print(i,candidates(i,s),flush=True)
    for original,target in [((Q('.75'),Q('1.2')),(Q('.75'),Q('.76'))),((Q('.75'),Q('1.2')),(Q('.75'),Q('.8')))]:
        out=[]
        for c8,c9 in product(candidates(8,s),candidates(9,s)):
            val=seam_corner(original,target,c8,c9,s,w,bs)
            out.append((val,c8,c9))
        for v,c8,c9 in sorted(out,reverse=True)[:3]:print(target, [float(x) for x in c8], [float(x) for x in c9],int(v*10**12),flush=True)
