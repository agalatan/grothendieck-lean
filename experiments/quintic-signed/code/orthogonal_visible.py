"""Exact angular Gram charge with the pointwise orthogonality of the phase pair."""
from fractions import Fraction as Q
from functools import cache
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from positive_visible_deficit import exp_down_upper
from gaussian_quadrature_rice import MU_LO, MU_UP, require

# Choose b = sqrt(lambda/(1+lambda)) directly so all clipping points are rational.
ROWS=(
    (Q('.660'), Q('-.10587'),Q('.047'),Q('-3.39893')),
    (Q('.640'), Q('-.09193'),Q('.03538'),Q('-3.08160')),
)

def clip(x,l,h):return min(h,max(l,x))

def support(A,b,c,lam):
    # Outer branches in the phase projection a are concave parabolas.
    # On each of [-b,0],[0,b] the support is convex so an endpoint suffices.
    cand=[A+c*(1+lam)]
    for l,h in ((-1,-b),(b,1)):
        a=clip(-A/(2*c),l,h)
        cand.append(A*(1-a)+c*(1-a*a))
    return max(cand)

@cache
def price(row):
    b,u,v,z=row
    lam=b*b/(1-b*b)
    c=(1+1/(1+lam))*MU_UP
    require(0<lam<1 and u<0<v and z<0,"invalid angular row")
    poly=lambda T:2*u*(T-2)+2*v*(T*T-6*T+6)+z
    R=5;N=1800;bound=Q(0)
    for i in range(R*N):
        l,h=Q(i,N),Q(i+1,N)
        A=max(poly(l*l),poly(h*h))
        co=support(A,b,c,lam)
        require(co>=0,'lost constant test')
        if co>0:bound+=2*h*h*exp_down_upper(l*l)*co/N
    tail=exp_down_upper(Q(R**2));mom={0:tail/(2*R)}
    for j in (2,4,6):mom[j]=(tail*R**(j-1)+(j-1)*mom[j-2])/2
    # 1-a ≤ 2 and the constrained k price never exceeds 1+lambda.
    ca=[2*abs(-4*u+12*v+z)+c*(1+lam),2*abs(2*u-12*v),4*v]
    bound+=2*sum(co*mom[j] for co,j in zip(ca,(2,4,6),strict=True))
    # Δ5 + (Qh²−Qk²)/2 − 3Pk²/8 ≥ intercept + z*(μ_up−t).
    return (-u+3*v/2)*MU_LO-4*u*u-12*v*v-bound,z

@cache
def angular_planes():
    return tuple(price(row) for row in ROWS)

if __name__=='__main__':
    for (a,z),t,minval in zip(angular_planes(),(Q(279,320),Q('.8388384011804375')),(Q('.0341'),Q('-.0725')),strict=True):
        v=a+z*(MU_UP-t)
        require(v>minval,'insufficient signed angular reserve')
        print('At t',t,'signed angular price exceeds',minval,'exact outward lower',int(v*10**12)/10**12,flush=True)
