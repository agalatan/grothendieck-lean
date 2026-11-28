"""Apply the shared row 5 and 6 Stein deduction on the closed low shoulder.

The cone t+lambda*tau <= sqrt(pi*(1+lambda^2)/4) provides one scale
cutoff throughout the interval. No parent-cell restriction is used by the
row certificates themselves. Agent-ID: codex-a7c4.
"""
from fractions import Fraction as Q
from math import ceil
from pathlib import Path
from functools import cache
from joint_outer_schedule import first, segment, header
from outer67_bank import plain_pair_prices
from central_shape_rice import PI_HI,sqrt_up

@cache
def bank():
    return plain_pair_prices(Path.cwd(),((5,'0.8'),(6,'0.82')))

def reprice(pieces,ids=(10,)):
    c=first.curved.sparse.base.TestWeightedTightGate
    c.setUpClass(); source=c()
    delta=header(5)[0][2];lam=Q('.4082');epsilon=first.curved.EPS
    if delta!=header(6)[0][2] or 6*lam**2>1:raise ValueError("invalid common Gaussian support")
    out=[]
    for p in pieces:
        if p.cell not in ids:
            out.append(p)
            continue
        cutoff=Q(ceil(10**4*delta*(sqrt_up(PI_HI*(1+lam**2)/4)-p.low)/lam),10**4)
        price=bank()
        left,right=source.rows[5],source.rows[6]
        penalty=2*(right[1]-left[1])**2/epsilon
        def weight(t):
            return min(Q(1),max(Q(0),(2*(right[0]-left[0])*t+left[2]-right[2]+penalty)/(2*penalty)))
        w,z=weight(p.low),weight(p.high)
        out.append(segment(source,p.cell,p.low,p.high,5,6,w,z,price(w,cutoff),price(z,cutoff)))
    return out
