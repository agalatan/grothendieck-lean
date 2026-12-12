#!/usr/bin/env python3
"""Agent-ID: codex-4db8. Refs #1289. Uniform support through two width penalties.
Run python3 -IB width.py alongside rice_variance.py.
"""
from fractions import Fraction as F
from importlib.util import module_from_spec, spec_from_file_location
from math import comb
from pathlib import Path

spec = spec_from_file_location("rice_variance", Path(__file__).with_name("rice_variance.py"))
rice = module_from_spec(spec)
spec.loader.exec_module(rice)
rho, bessel, root, require = rice.rho, rice.bessel, rice.root, rice.require
PI_LO = F(31415926, 10**7)
RHO_LO = F(88622, 10**5)
G, LQ, LB = F(29,1000), F(43,10000), F(265,10000)
CAP = F(91,10000)
# Upper endpoints / 100 and central difference coefficients / 10000.
BINS = [(20,-1800), (45,-600), (100,60), (125,140), (136,160), (150,172), (200,182)]


def constants():
    rice.analytic()
    def atan(q, m):
        return sum((-1)**j*q**(2*j+1)/(2*j+1) for j in range(m))
    require(4*RHO_LO**2 < PI_LO < 16*atan(F(1,5),10)-4*atan(F(1,239),5), "lower pi")
    require(0 < LQ < G < 1 and LB > 0, "width prices")
    require(rice.tail**2*2*rice.pi < 1, "W lower tail")


def negative():
    for right, value in BINS[:2]:
        x = F(right,100)
        e = F(value,10000)
        # For u <= 1/2, F(r) <= -1/2 + 3 r/2 and r <= x^2.
        f = -F(1,2)+F(3,2)*x*x
        require(f < 0 and RHO_LO*f/2 < e, "negative small shift")
        for a,b in [(F(1,2),F(5,8)), (F(5,8),F(4,5)), (F(4,5),F(1))]:
            # Lower bound B(x^2/(2(1-u)))/sqrt(1-u) from the two extreme values.
            lower = min(bessel(x*x/(2*(1-a)))[0]*root(1/(1-a)),
                        root(2*rice.tail**2)/x)
            upper = 1/root(1+a)
            require(RHO_LO*(upper-lower)/4 < e*b, "negative derivative")


def local_curvature():
    for right, value in BINS[2:]:
        if right == 200:
            u, f = F(35,100), F(391,10000)
        else:
            u = F(1,8)
            x = F(right,100)**2/(2*(1-u))
            require(x < F(145,100), "F increasing region")
            lo, _, dl, _ = bessel(x)
            f = max(0, -lo/2-x*dl)
        avg = (root(1+u)+root(1-u))/2
        require(4*rho*f*(1-avg) < F(value,10000)*u*u, "local curvature")


def large_shifts():
    # Refine the W grid of the Rice proof. The first four positive bins
    # start at u=1/8; only x>1.5 needs the final u=0.35 cutoff.
    grid = [150000]
    while grid[-1] < 16000000:
        grid.append(min(16000000, grid[-1]*101//100))
    xs = [F(i,10**6) for i in grid]
    w = [rice.W(x) for x in xs]
    bins = [(F(end,100)**2, (4*F(price,10000)/rho)**2) for end,price in BINS[2:]]
    require((rice.W(F(4))[1]-rice.tail)**2 < bins[-1][1]*F(35,100)**2*4,
            "right tail")
    count = 0
    for i, (l,h) in enumerate(zip(xs,xs[1:])):
        if l >= 4:
            break
        upper = w[i+1][1] if h <= F(78,100) else w[i][1] if l >= F(8,10) else rice.peak
        for j in range(i,len(xs)):
            lower = w[j+1][0] if j+1 < len(xs) else rice.tail
            if upper <= lower:
                continue
            x2 = 4*l*xs[j]/(l+xs[j])
            start = F(1,8) if x2 <= F(9,4) else F(35,100)
            if j+1 < len(xs) and (xs[j+1]-l)/(xs[j+1]+l) < start:
                continue
            rate2 = next((k for end,k in bins if x2 <= end), bins[-1][1])
            u = max(start, (xs[j]-h)/(xs[j]+h))
            require((upper-lower)**2 <= rate2*u*u*l*(1+u), f"W grid {i},{j}")
            count += 1
    print(len(xs)-1, "W intervals,", count, "nontrivial rectangles")


def m_bound(x):
    if x == 0:
        return rho
    _, h, _, dh = bessel(x*x/2)
    return rho*((1+2*x*x)*h+x*x*dh)


def positive(poly):
    n = len(poly)-1
    b = [sum(poly[k]*F(comb(j,k),comb(n,k)) for k in range(j+1)) for j in range(n+1)]
    def go(row, dep):
        if min(row) >= 0:
            return True
        if dep == 0 or row[0] < 0 or row[-1] < 0:
            return False
        left, right = [row[0]], [row[-1]]
        while len(row)>1:
            row = [(x+y)/2 for x,y in zip(row,row[1:])]
            left.append(row[0])
            right.append(row[-1])
        return go(left,dep-1) and go(right[::-1],dep-1)
    return go(b,16)


def polynomial(x,e,h,angular):
    c0 = CAP+(G-LQ)*PI_LO/4-LB/(2*PI_LO)
    c1 = 2*LQ*x-2*G*m_bound(x)
    c2 = G+(G-LQ)*(x*x-h*h/4)
    l = LB if angular else F(0)
    q = [c2-l,4*c1+4*l,16*c0+2*c2+2*l,4*c1-4*l,c2-l]
    p = [F(0)]*11
    for i,a in enumerate(q):
        for j,b in enumerate((1,3,3,1)):
            p[i+2*j] += a*b
    if angular:
        for i,a in enumerate((1,-2,1)):
            p[3+2*i] -= 64*e*a
    return p


def check_width():
    start = count = 0
    for end,y in BINS:
        for j in range(start,end+1):
            for angular in (True,False):
                P = polynomial(F(j,100), F(y,10000), F(1,100), angular)
                require(positive(P), f"width endpoint {j}, bin {end}, angular {angular}")
                count += 1
        start = end
    require(start == 200, "coverage")
    print(count, "polynomial checks, width cost <=", CAP)


if __name__ == "__main__":
    constants()
    negative()
    local_curvature()
    large_shifts()
    check_width()
