"""A compact finite collection of reusable, rational common-Gram dual bases."""
from fractions import Fraction as Q
from functools import cache
from itertools import product
from pathlib import Path
import json,sys
HERE=Path(__file__).resolve().parent;sys.path.insert(0,str(HERE))
import pooled_prices as p
Z=(Q(0),)*6
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def unit(i,sign=1):return tuple(Q(sign*(k==i)) for k in range(6))
@cache
def constraint(kind, s):
    t=Q(s)
    if kind in ('bn','yz','h0','m','c1','c2+','c2-'):
        return ((*[-Q(x) for x in p.cone(kind,t)],Q(0)),Q(0))
    if kind in ('a','b'):
        return ((*[-Q(x) for x in p.sixth(kind,t)],Q(1)),Q(0))
    if kind in ('lower','upper'):
        i=int(t)
        p.checked(i==t and 0<=i<6,'invalid box constraint')
        return (unit(i,-1),Q(0)) if kind=='lower' else (unit(i),(*p.BAND,p.sparse.C6)[i])
    raise ValueError('bad constraint')
def inverse(rows):
    n=6
    a=[list(map(Q,r))+list(unit(i)) for i,r in enumerate(rows)]
    for i in range(n):
        orig=next((j for j in range(i,n) if a[j][i]!=0),None)
        if orig is None:raise ValueError('dependent dual basis')
        a[i],a[orig]=a[orig],a[i];pivot=a[i][i];a[i]=[v/pivot for v in a[i]]
        for k in range(n):
            if k!=i and a[k][i]:
                t=a[k][i];a[k]=[x-t*y for x,y in zip(a[k],a[i])]
    return tuple(tuple(r[n:]) for r in a)
@cache
def basis(keys):
    cons=[constraint(*k) for k in keys];mat=((*p.S,0),*(a for a,b in cons))
    # Columns of this inverse send objectives into the basis coordinates.
    tr=tuple(zip(*inverse(mat)));b=(1,*(v for _,v in cons))
    lo=(1,*(sum(min(0,v)*m for v,m in zip(a,(*p.BAND,p.sparse.C6))) for a,_ in cons))
    return tr,b,lo
@cache
def raw(i,l,h,s):
    return tuple((c[0],c[1],c[2],c[3],c[4]) for c in p.active(i,l,h,s,Q(1)))
def costs(shape,s,w,e):
    l,h=shape
    ks=[(q*qw,i,x,u,ref) for i,qw in ((8,1-w),(9,w)) for q,i,x,u,ref in raw(i,l,h,s)]
    const=Q(0);obj=list(Z);old=sum(q*up for q,_,_,up,_ in ks);r=p.sparse.sqrt_upper(e)
    for q,i,x,up,ref in ks:
        if q==0:continue
        c,dd,m=p.summary(i,x,up,ref,e)
        const+=q*c
        for k in range(5):obj[k]+=q*dd[k]
        obj[5]+=q*m*r
    return old,const,tuple(obj)
def dual(obj,key):
    cols,hi,lo=basis(key)
    co=[dot(v,obj) for v in cols]
    return sum(t*(b if i==0 or t>=0 else l) for i,(t,b,l) in enumerate(zip(co,hi,lo)))
def load_bases(path=None):
    raw=json.loads((Path(path) if path else HERE/'basis.json').read_text())
    return tuple(tuple(tuple(a) for a in row) for row in raw)
@cache
def corner(shape,s,w,bases):
    result=None
    for e in shape:
        old,c,obj=costs(shape,s,w,e)
        val=c+e*min(dual(obj,b) for b in bases) if e else c
        gain=old-val
        result=gain if result is None else min(gain,result)
    return max(Q(0),result)
def cell(shape,wrange,srange,bases):
    # Choose either valid original incident chord at a common endpoint. At an
    # exact knot, the zero-weight entry is ignored and the original value agrees.
    for i in (8,9):
        pts,_=p.knots(i,*shape);lo,hi=srange
        p.checked(any(a<=lo<=hi<=b for (a,_),(b,_) in zip(pts,pts[1:])),'tile crosses an original chord')
    return min(corner(shape,s,w,bases) for w,s in product(wrange,srange))

def tile(r,bases):
    shape=tuple(map(Q,r["shape"]))
    wrange=tuple(map(Q,r["row09_share"]))
    srange=tuple(map(Q,r["scaled_sigma"]))
    decl=[tuple(map(Q,t)) for t in r["source_chords"]]
    for i,(a,b) in zip((8,9),decl,strict=True):
        nodes,_=p.knots(i,*shape)
        p.checked((a,b) in {(x[0],y[0]) for x,y in zip(nodes,nodes[1:])},
                  "wrong source chord")
        p.checked(a<=srange[0]<=srange[1]<=b,"source interval escapes chord")
    p.checked(0<=min(wrange)<=max(wrange)<=1 and 0<=shape[0]<shape[1],"bad share/shape")
    return tuple(corner(shape,s,w,bases) for w,s in product(wrange,srange))

if __name__=="__main__":
    records=json.loads(Path(sys.argv[1]).read_text())
    prices=load_bases()
    out=[]
    for i,r in enumerate(records):
        out.append([int(x*10**12) for x in tile(r,prices)])
        if i%30==29:print(i+1,"tiles",flush=True)
    if len(sys.argv)>2:Path(sys.argv[2]).write_text(json.dumps(out)+'\n')
    print(len(prices),"rational bases",len(out),"tiles;",
          sum(min(x)>0 for x in out),"positive on entire tile;",
          "floor range",min(map(min,out)),max(map(min,out)),
          "corner peak",max(map(max,out)),flush=True)
