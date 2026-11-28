"""Direct sparse phase-pair price retaining the high angular fifth debit."""
from fractions import Fraction as Q
from sixth_angular_profile import price as angular,MU,high,first,quadratic_maximum
from high_fifth_floor import unshifted_floor
def pair_low(p,w,d,stop):
    sc=first.physical_scales(w);a,b,c=p.transformed(sc)
    from high_visible_fifth import floor as visible_floor
    y=(min(p.high,stop)-p.low)/(p.high-p.low)
    def charged(floor):
        floorbase=floor(p.low)
        floorslope=floor(p.high)-floorbase
        return quadratic_maximum((a,b-d*floorslope,c-d*floorbase),Q(0),y,True)[0]
    return min(charged(unshifted_floor),charged(visible_floor))
def orthogonal_low(piece,w,d,stop):
    from orthogonal_visible import angular_planes,MU_UP
    from sixth_angular_profile import ALPHA,BETA,NU
    s=d/(2*BETA);span=piece.high-piece.low
    limits=(min(stop,piece.high)-piece.low)/span
    result=[]
    for intercept,z in angular_planes():
        sc=(ALPHA*(1-w-s),w+s*ALPHA,(1-w)*NU-d*(intercept+z*MU_UP))
        a,b,c=piece.transformed(sc)
        result.append(quadratic_maximum((a,b+d*z*span,c+d*z*piece.low),Q(0),limits,True)[0])
    return min(result)

def budget(pieces,w,d,stop,verbose=False):
    candidates=[(high(w,d,t,residual=Q('.149')),'high',t) for t in [stop,MU]]
    for p in pieces:
        if p.low>=stop:continue
        weaker=angular([p],w,d,stop)
        direct=pair_low(p,w,d,stop)
        candidates.append((min(weaker,direct,orthogonal_low(p,w,d,stop)),p.cell,p.low))
    if verbose:print('max candidates',[(float(e),i,float(t)) for e,i,t in sorted(candidates,reverse=True,key=lambda x:x[0])[:5]],flush=True)
    return max(v for v,*_ in candidates)
