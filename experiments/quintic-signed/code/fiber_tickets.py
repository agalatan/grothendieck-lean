"""Pointwise lower envelopes when several validated Gram boxes share the same raw chords."""
from functools import cache
from fractions import Fraction as Q
from central_shape_rice import setup,checked
from pooled_prices import original_chords,joint_discounts

def tent(x, l, a, b, h):
    """At least this fraction of the price survives at x, including all four endpoints."""
    checked(l <= a <= b <= h and l <= x <= h, "outside original price range")
    if x < a:
        return (x - l) / (a - l)
    if b < x:
        return (h - x) / (h - b)
    return Q(1)


def cut_lines(tile, ticket, w):
    lo, hi, a, b, c, d = tile
    value = (1 - w) * a + w * c
    slope = (1 - w) * b + w * d
    if ticket is None:
        yield lo, hi, value, slope
        return
    l, h, left, right, share, gain = ticket
    checked(l <= lo <= hi <= h, "different underlying raw chord")
    if hi == lo:
        improvement = gain * tent(w, 0, *share, 1) * tent(lo, l, left, right, h)
        yield lo, hi, value - improvement, slope
        return
    amplitude = gain * tent(w, 0, *share, 1)
    knots = sorted({lo, hi, *[r for r in (left, right) if lo < r < hi]})
    for x, y in zip(knots, knots[1:]):
        gx, gy = tent(x, l, left, right, h), tent(y, l, left, right, h)
        deriv = amplitude * (gy - gx) / (y - x)
        yield x, y, value - amplitude * gx + deriv * x, slope - deriv


@cache
def bank():
    delta=setup()[2];out={}
    for (shape, share, radius), gain in joint_discounts().items():
        records=original_chords(shape,sum(radius)/2);l=max(r[1] for r in records);h=min(r[3] for r in records);a,b=[delta*x for x in radius]
        checked(l<=a<b<=h and gain>0,'invalid common chord')
        key=[]
        for _,u,v,x,y in records:
            m=(y-v)/(x-u);key.extend([v-u*m,m])
        out.setdefault((shape,tuple(key)),[]).append((l,h,a,b,share,gain))
    from knot_support import SHAPE,SHARES,KNOT,incident_chords,knot_discounts
    gain=knot_discounts()[Q(0)]
    for records in incident_chords():
        l=max(r[1] for r in records);h=min(r[3] for r in records)
        key=[]
        for _,u,v,x,y in records:
            m=(y-v)/(x-u);key.extend([v-u*m,m])
        checked(l<=KNOT<=h and gain>0,'invalid shared endpoint')
        out.setdefault((SHAPE,tuple(key)),[]).append((l,h,KNOT,KNOT,SHARES,gain))
    return out


def both(tile,tickets,w,z):
    if not tickets or len(tickets)==1:
        ticket=tickets[0] if tickets else None
        yield from zip(cut_lines(tile,ticket,w),cut_lines(tile,ticket,z),strict=True)
        return
    low,high=tile[:2]
    left=[p for t in tickets for p in cut_lines(tile,t,w)];right=[p for t in tickets for p in cut_lines(tile,t,z)]
    cuts={low,high}
    for rows in [left,right]:
        for j,(a,b,c,m) in enumerate(rows):
            cuts.update((a,b))
            for f,g,u,v in rows[:j]:
                if v!=m:
                    x=(u-c)/(m-v)
                    if max(a,f)<x<min(b,g):cuts.add(x)
    def active(rows,a,b):
        c,m=min([(c,m) for l,h,c,m in rows if l<=a<=b<=h],key=lambda p:2*p[0]+p[1]*(a+b))
        return a,b,c,m
    cuts=sorted(cuts)
    for a,b in (zip(cuts,cuts[1:]) if low<high else [(low,high)]):
        yield active(left,a,b),active(right,a,b)
