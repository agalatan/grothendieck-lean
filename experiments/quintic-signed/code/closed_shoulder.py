"""Join registered scalar row 12 to row 13 within closed amplitude cell 31.

The first part of the cell retains its original price. On the second part
use row 12 up to the exact release point, then the convex combination
with the minimizing affine weight of row 13. All row premises are global.
"""
from fractions import Fraction as Q

import first_chaos_profile as first


def reprice(pieces):
    case=first.curved.sparse.base.TestWeightedTightGate
    case.setUpClass()
    rows=case().rows
    el,bl,cl=rows[12]
    er,br,cr=rows[13]
    slope=er-el
    k=2*(br-bl)**2/first.curved.EPS
    if not slope>0 or not k>0:
        raise ValueError('expected increasing row slopes and distinct beta')
    release=(cr-cl-k)/(2*slope)
    output=[]
    matches=0
    for p in pieces:
        if p.cell!=31 or p.high!=Q(279,320):
            output.append(p)
            continue
        if not p.low<release<p.high:
            raise ValueError('release outside second segment of cell 31')
        def affine_gain(t):
            return slope*(t-release)/k
        if not 0<affine_gain(p.high)<1:
            raise ValueError('row weights leave the convex simplex')
        for lo,hi,active in [(p.low,release,False),(release,p.high,True)]:
            width=hi-lo
            # The raw price is t²−2 ell₁₂ t+C₁₂+k q²−2 slope (t−release)q.
            # q=0 below release; above it, completing the square removes k q².
            a,b,c=width**2,2*(lo-el)*width,lo**2-2*el*lo+cl
            if active:
                a-=(slope*width)**2/k
            output.append(first.Segment(31,lo,hi,(a,b,c)))
        matches+=1
    if matches!=1:
        raise ValueError('expected exactly one closing segment of cell 31')
    return output
