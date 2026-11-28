"""Interpolate prices of the same physical shape and scale before taking the supremum.

Agent-ID: codex-a7c4
"""
from fractions import Fraction as Q
from math import ceil,floor
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from central_shape_rice import checked,setup,segment
from central_shape_rice import CHOICES,PI_HI,sqrt_up
from joint_outer_schedule import header
from outer67_bank import plain_pair_prices


def upper_lines(lines):
    intercepts={}
    for a,b in lines:
        m=b-a
        intercepts[m]=max(intercepts.get(m,a),a)
    hull=[]
    for m,a in sorted(intercepts.items()):
        while hull:
            x,p,b=hull[-1];meet=(b-a)/(m-p)
            if x is None or meet>x:
                break
            hull.pop()
        else:
            meet=None
        hull.append((meet,m,a))
    for i,(start,m,a) in enumerate(hull):
        lo=max(Q(0),Q(0) if start is None else start)
        hi=min(Q(1),hull[i+1][0] if i+1<len(hull) else Q(1))
        if lo<hi:
            checked(all(a+m*x>=v+n*x for n,v in intercepts.items() for x in (lo,hi)),'invalid envelope line')
            yield lo,hi,a,m


def plain_shoulder(outer):
    source=setup()[0];lo,hi,i,j,_=source.cells[11]
    checked((i,j)==(5,6),'wrong plain shoulder')
    price=plain_pair_prices(Path.cwd(),((5,'0.8'),(6,'0.82')))
    delta=header(5)[0][2];lam=Q('.4082');checked(6*lam*lam<=1,'comparator range')
    ans=[p for p in outer if p.cell!=11]
    for s,(wl,wh) in enumerate(((617,748),(722,830))):
        l=lo+(hi-lo)*s/2;h=l+(hi-lo)/2
        cut=Q(ceil(10**4*delta*(sqrt_up(PI_HI*(1+lam*lam)/4)-l)/lam),10**4)
        w,z=Q(wl,1000),Q(wh,1000)
        ans.append(segment(source,11,l,h,5,6,w,z,price(w,cut),price(z,cut)))
    return ans
