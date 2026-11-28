"""A radial Rice bound retaining the first, second, fourth, and sixth cubic moments.

All arithmetic in the verifier is rational. Agent-ID: codex-a7c4
"""
from fractions import Fraction as Q
from cubic_radius import RADIUS
from functools import cache
from math import ceil,comb
from pathlib import Path
import sys,json
sys.path.insert(0,str(Path(__file__).resolve().parent))
from full_fifth_planes import derivatives,add,scale
from gaussian_quadrature_rice import MU_LO,MU_UP,low_sqrt,require


def rice(y,lam):
    x=(lam*y)**2
    n=max(33,2*ceil(x)+41)
    ds=derivatives(x,(MU_LO,MU_UP),terms=n,precision=10**65)
    return add(scale(1+x,ds[0]),scale(x,ds[1]))[1]


def validate(lam,poly):
    c,b,d,e,f=poly;require(b>=0 and f>=0,'unsigned moment multiplier')
    ranges=[(0,2,2048),(2,4,2048),(4,8,512),(8,12,128),(12,16,16)]
    for l,h,n in ranges:
        # Rice's convexity as a function of y gives R''≥0; f'' therefore only
        # needs an upper bound on the second derivative of the majorant.
        M=max(Q(0),2*d)+12*max(e,0)*h*h+30*f*h**4
        need=M/(8*n*n)
        for i in range(l*n,h*n+1):
            y=Q(i,n)
            margin=c+b*y+y*y*(d+y*y*(e+f*y*y))-rice(y,lam)
            require(margin>=need,f'uncertified radial majorant at {y} on {l}..{h}, deficit {float(need-margin):.3g}')
    R=16;coeff=(c-MU_UP,b-lam,d,0,e,0,f)
    for j in range(7):require(sum(coeff[i]*comb(i,j)*R**(i-j) for i in range(j,7))>=0,'uncertified triangle-inequality tail')


@cache
def support_rows():
    data=json.loads(Path(__file__).with_name('mean_rice_rows.json').read_text());out=[]
    for l,sl,sh,vals in data:
        lam,lo,hi=map(Q,(l,sl,sh));p=tuple(map(Q,vals));validate(lam,p)
        def at(s):
            c,b,d,e,f=p
            return c+b*RADIUS+d+e*(2+s)+f*(6+9*s+Q('40.45313')*s*(low_sqrt(s,10**14)+Q(1,10**14)))
        out.append((lam,lo,hi,max(at(lo),at(hi))))
    return out

if __name__=='__main__':
    for l,lo,hi,u in support_rows():print(l,lo,hi,'upper',float(u),str(u),flush=True)
