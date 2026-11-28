"""An all-amplitude same-response fifth price from common second, fourth, sixth and Rice moments."""
from fractions import Fraction as Q
from functools import cache
from pathlib import Path
from math import ceil,comb
import json,sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from full_fifth_planes import derivatives,coefficient_bounds,square,add,scale,require
from gaussian_quadrature_rice import MU_LO,MU_UP,low_sqrt


def validate(row):
    c0,lam,eta=map(Q,(row['reference'],row['lambda'],row['eta']));m0,m1,m2,h=map(Q,row['centers']);c,b,d,e,f=map(Q,row['majorant'])
    balanced=row.get('balanced',False)
    if balanced:
        from shifted_polyanalytic import verify,RATE
        verify()
    factor=1/(1-eta**2) if balanced else Q(1)
    centers=(m0,m1,m2);rate=RATE/eta if balanced else Q(692821,10**5)*(1+1/eta)
    require(0<eta<1 and lam>0 and 0<h<1 and b>=0 and f>0 and Q(692821,10**5)**2>48,'invalid signs')
    @cache
    def gap(y):
        a=lam*y;x=a*a;ds=derivatives(x,(MU_LO,MU_UP),terms=max(41,2*ceil(x)+51),precision=10**75)
        def coeff(p,q):return coefficient_bounds(p,q,a,ds)
        uk=sum(square(coeff(i,j))[1] for i,j in [(0,2),(1,1),(2,0)])
        for (i,j),v in zip([(0,0),(2,2),(3,1)],centers):uk+=square(add(coeff(i,j),(-v*y,-v*y)))[1]
        lh=2*h*coeff(3,2)[0]-h*h;rice=add(scale(1+x,ds[0]),scale(x,ds[1]))[1]
        return c+b*y+y*y*(d+y*y*(e+f*y*y))-factor*((1+eta)*uk-(1-eta)*lh)-rate*(rice-c0)
    def certify(l,u,depth):
        lo,hi=gap(l),gap(u)
        require(min(lo,hi)>=0,f'invalid radial price at {l} or {u}: {float(min(lo,hi))}')
        d1,d2=4*lam,16*lam**2
        uk2=3*(2*d1**2+2*d2)+sum(2*(d1+v)**2+2*(1+u*v)*d2 for v in centers)
        lh2=2*h*d2
        # Rice is convex; -rate*Rice makes no positive contribution to this upper curvature.
        M=max(Q(0),*[2*d+12*e*y*y+30*f*y**4 for y in (l,u)])+factor*((1+eta)*uk2+(1-eta)*lh2)
        if min(lo,hi)>=M*(u-l)**2/8:return 1
        require(depth>0,'unresolved interpolation interval')
        mid=(l+u)/2
        return certify(l,mid,depth-1)+certify(mid,u,depth-1)
    extent=Q(16);num=certify(Q(0),extent,20)
    size=Q('0.36');require(sum(v*v for v in centers)<=size*size and min(centers)>=0,'center norm or sign')
    tail=(c-factor*((1+eta)+(1-eta)*(2*h+h*h))-rate*(MU_UP-c0),b-2*factor*(1+eta)*size-rate*lam,d-factor*(1+eta)*size*size,Q(0),e,Q(0),f)
    for j in range(7):require(sum(tail[i]*comb(i,j)*extent**(i-j) for i in range(j,7))>=0,'large-radius polynomial fails')
    return num,(lam,rate,c0,(c,b,d,e,f))


@cache
def prices():
    result=[]
    for row in json.loads(Path(__file__).with_name('reverse_joint_rows.json').read_text()):
        n,p=validate(row);result.append(p)
        if __name__=='__main__':print('Certified',p[0],p[1],n,'closed intervals.',flush=True)
    return result


from cubic_radius import RADIUS

def shape_price(p,lo,hi,*,rho=RADIUS,sixth=Q('40.45313')):
    c,b,d,e,f=p
    def at(s):return c+b*rho+d+e*(2+s)+f*(6+9*s+sixth*s*(low_sqrt(s,10**14)+Q(1,10**14)))
    return max(at(lo),at(hi))

if __name__=='__main__':
    for l,k,c0,p in prices():
        for t,r,lo,hi in [(Q('.836868770748255'),Q('.291400000361336'),Q('.18'),Q('.24')),(Q('.8376169358381577'),Q('.2893333336921067'),Q('.10'),Q('.12'))]:
            value=shape_price(p,lo,hi)+k*(c0-t-l*r)
            print('t',t,'tau',r,'upper price for -Delta:',float(value),flush=True)
