"""A direct fifth-sector floor at high amplitude from one visible Wick moment.

The angular Gram bound majorizes the fifth energy of k by 2μ (2(μ-t)-H),
where H=E[R|h-ph Z|²]. This is its λ→0 continuous limit, dropping two
nonnegative projection energies on the left. For a=1-E[Re(ph Z bar h)|R],
we have 0≤a≤2, E[Ra]=μ-t, H≥E[Ra²]. The squared fifth projection of h
is at least x²/12 with x=E[R(R⁴-6R²+6)(1-a)]. With any v>0, z<0,
complete x²/12≥2vx−12v², then maximize A a−2μ a² on [0,2].
All pair data are shared between the two projection bounds.

Agent-ID: codex-a7c4
"""
from fractions import Fraction as Q
from functools import cache
from gaussian_quadrature_rice import MU_UP, MU_LO, require
from positive_visible_deficit import exp_down_upper

V,Z=Q('.05359426'),Q('-2.11891529')

def support(A):
    j=2*MU_LO
    a=min(Q(2),max(Q(0),A/(2*j)))
    return A*a-j*a*a

@cache
def intercept():
    def poly(y): return 2*V*(y*y-6*y+6)+Z
    cutoff,n=5,1600
    surplus=Q(0)
    for i in range(cutoff*n):
        l,r=Q(i,n),Q(i+1,n)
        A=max(poly(l*l),poly(r*r))
        if A>0:
            surplus+=2*r*r*exp_down_upper(l*l)*support(A)/n
    # 0≤sup(Aa−2μa²)≤2|A|. Exact even-order tail recurrence.
    e=exp_down_upper(Q(cutoff**2)); I={0:e/(2*cutoff)}
    for j in (2,4,6): I[j]=(e*cutoff**(j-1)+(j-1)*I[j-2])/2
    surplus+=4*(abs(12*V+Z)*I[2]+12*V*I[4]+2*V*I[6])
    return 3*V*MU_LO/2-12*V**2-surplus

def floor(t):
    return intercept()-(4*MU_UP-Z)*(MU_UP-t)

if __name__=='__main__':
    from high_fifth_floor import unshifted_floor
    t=Q('.885773796727308');f=floor(t)
    require(t<=MU_LO and f>Q('.0334900') and f-unshifted_floor(t)>Q('.00119'),'high fifth margin')
    print('Direct fifth floor',f.numerator*10**12//f.denominator,'/10^12; old',float(unshifted_floor(t)))
