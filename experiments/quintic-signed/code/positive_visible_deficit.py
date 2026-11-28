"""One shared nonnegative visible phase deficit prices the cubic, fifth and angular error.

Every coefficient and every integral enclosure uses rational bounds.
Agent-ID: codex-a7c4
"""
from fractions import Fraction as Q
from functools import cache
from math import ceil
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from gaussian_quadrature_rice import MU_LO,MU_UP,require

LAMBDA=Q(83,100);U=Q(-92,1000);V=Q(335,10000);Z=Q(-486,1000)
C=1+1/(1+LAMBDA)
JLO=(1-LAMBDA)*C*MU_LO

def exp_down_upper(x):
    """Upper bound for exp(-x), 0≤x≤25, from exp(x/64)'s positive Taylor sum."""
    require(0<=x<=25,'exponential range')
    term=total=Q(1)
    for i in range(1,13):
        term*=x/(64*i)
        total+=term
    k=10**16
    y=Q(ceil(k/total),k)
    for _ in range(6):y=Q(ceil(k*y*y),k)
    return y

def response(a):
    if a<=0:return Q(0)
    if a>=4*JLO:return 2*a-4*JLO
    return a*a/(4*JLO)

def poly(t):
    return 2*U*(t-2)+2*V*(t*t-6*t+6)+Z

@cache
def h_moment():
    require(JLO>0 and U<0<V,'dual signs')
    radius=5;grid=800;price=Q(0)
    for i in range(radius*grid):
        l,h=Q(i,grid),Q(i+1,grid)
        # The quadratic poly is convex. response is nondecreasing.
        a=max(poly(l*l),poly(h*h))
        if a>0:
            price+=2*h*h*exp_down_upper(l*l)*response(a)/grid
    # On the tail, max_{a in [0,2]} A*a - J*a^2 ≤ 2(|A0|+|A1|r²+|A2|r⁴).
    # I_m = integral_R^infty r^m exp(-r²) dr; I_0≤exp(-R²)/(2R).
    e=exp_down_upper(Q(radius**2));mom={0:e/(2*radius)}
    for m in (2,4,6):mom[m]=(e*radius**(m-1)+(m-1)*mom[m-2])/2
    prices=[abs(-4*U+12*V+Z),abs(2*U-12*V),2*V]
    price+=4*sum(x*mom[i] for x,i in zip(prices,(2,4,6),strict=True))
    return (-U+3*V/2)*MU_LO-4*U*U-12*V*V-price

@cache
def physical_plane():
    """Lower bound H0 − cost*(μ−t) on JH + visible fifth and half cubic −2Cμ(μ−t)."""
    return h_moment(),2*C*MU_UP-Z

if __name__=='__main__':
    a,b=physical_plane()
    t=Q('.8388384011804375')
    require(a-b*(MU_UP-t)>Q('-.0791'),'visible angular envelope')
    print('Uniform visible floor =',Q(int(10**14*a),10**14),'-',b,'(mu_up-t).')
    print('At actual t, full h-side bound =',float(a-b*(MU_UP-t)))
