#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Order-six matching, no star reduction. Agent-ID: codex-a6e3 · #1065."""

from fractions import Fraction as Q
from functools import lru_cache
from pathlib import Path
from runpy import run_path

from flint import arb as A

path = Path(__file__).with_name("linear_matching.py")
base = run_path(str(path))
bins, require, root_bound = (base[k] for k in ("bins", "require", "root_bound"))
c2 = 2/A.pi()
c = c2.sqrt()
grid = [(A(j)/12).exp() for j in range(-75, 96)]
zw = [(a*b, (1/a-1/b)/A.pi().sqrt()) for a, b in zip(grid, grid[1:])]
tail = (grid[0]+1/grid[-1])/A.pi().sqrt()
rows = [(20, 157), (21, 149), (22, 143), (23, 138), (24, 134)]


def incidence():
    # A hypothetical 56-edge intersecting family with maximum degree at most 12.
    require(2*6 > 5 and all(k*(11-k) > 5*(k-1) for k in range(1, 6)),
            "low degrees excluded")
    require(29*28 < 15*56 and 6*(12*37-6*56) > 56*(67-56), "vertex range")
    require(all(v*(73-v)-672 > 56*(67-56) for v in range(30, 37)),
            "intersecting family")
    n = 158
    t = n-55+5-5*19
    budget = n*(6*19+50-n)
    require(t == 13 and budget == 948, "degree slack")
    require(t*(19*54-6*n) > budget and 24*n-53*52 > budget, "vertex count")
    for d, m in rows:
        require(d+55*d//(d-12) == m, ("star counting", d, m))
    print("PASS: incidence bounds", flush=True)


@lru_cache(None)
def laplace(k, n):
    mass = 16*c2/25 if k == 5 else A(9)/25
    return [sum(p*(-z*mass*u/n).exp() for p, u in bins(k))**n for z, _ in zw]


def compare_star(d, m):
    target = c*(4+3*A(2).sqrt())/(5*A(3).sqrt())
    for n1, n2 in [(d, m-d+1), (d-2, m-d+4), (d-5, m)]:
        upper = tail+sum(w*(1-l*r) for (_, w), l, r in zip(zw, laplace(5, n1), laplace(6, n2)))
        require(upper+A(47)/100000 < target, ("star cap", n1, n2, upper, target))
        print("PASS: star groups", n1, n2, "gap", target-upper, flush=True)


def spectral():
    s = (A(100)/81).log()
    q = A(81)/100
    ell = A(3964)/10000 + (A(1538)/100000+s*A(98)/10000)/q
    a = 2*s-ell
    b, r = A(16)/100, A(56)/1000
    require(A(59965)/10**6-s*A(1538)/100000/q < r, "quadratic loss")
    require(A(98)/10000-A(1538)/400000 > 0 and a*a < 4*b, "positive factors")
    c_2 = b+a*ell-r-(2*s)**2/2
    c_3 = b*ell-a*r-(2*s)**3/6
    c_4 = -b*r-(2*s)**4/24
    require(c_2 > A(16)/1000 and 0 < c_3 < A(55)/1000 and -A(11)/1000 < c_4 < 0,
            "Taylor coefficients")
    require(1-ell/4-r/16 > 0 and 1+5*ell-25*r > 0, "positive concave factor")
    require((10*s).exp() < (1+5*a+25*b)*(1+5*ell-25*r), "reciprocal endpoint")
    require(Q(16, 1000) > Q(55, 1000)/4+Q(11, 1000)/16, "negative side")
    require(7*A(4).log() > 9, "tail")
    h = A(53)/100
    upper = (A(5407)/6561*(1+b*(128*h/45+h**2)/(6+h)**2)).sqrt()+A(2)**(-14)
    lower = c*(h/4).exp()
    require(upper+A(19)/10**6 < lower, ("spectral comparison", upper, lower))
    require(Q(8, 100)*(Q(128, 45)+4)/36 < Q(1, 4), "monotonicity")
    print("PASS: spectral gap", lower-upper, flush=True)


def layer(n):
    b0 = A(17)/20
    value, slope_b, slope_y = tail, A(0), A(0)
    for z, w in zw:
        l, m = A(0), A(0)
        for p, u in bins(5):
            item = p*(-z*b0*u/n).exp()
            l += item
            m += item*u
        value += w*(1-l**n)
        slope_b += w*z*l**(n-1)*m
        slope_y += w*z*l**(n-1)*(l-m)
    require(slope_b < 1 and 2*slope_y < 1-slope_b, ("layer derivatives", n))
    alpha = (value-b0*slope_b)/(1-slope_b)
    t = A(3)/2-alpha
    kappa = A(57)/55
    require(kappa/2 < t < 1, ("layer threshold", n, t))
    return t-(t-kappa/2)**2/kappa


def contradiction(d, m):
    p, h, s = A(1)/3, A(53)/100, A(3)/4
    endpoint = Q(1, 3)
    require((1+2*endpoint)*(6+8*endpoint+3*endpoint**2) == 15, "entropy derivative")
    f = 1+(1-s)*p+s**2/12*((d-2)*p*p/(1+p)+2*h)
    require(f < 2 and 1-s > 2*p/8, "monotone quotient")
    upper = h*f/(1+p**2/16)
    lower = layer(m-2)
    require(upper+A(1)/1000 < lower, ("intersection comparison", d, upper, lower))
    print("PASS: degree, count, upper, lower", d, m, upper, lower, flush=True)


if __name__ == "__main__":
    incidence()
    require(root_bound(24, 5)**2 < A(3)/5, "crude star cap")
    spectral()
    for degree, count in rows:
        compare_star(degree, count)
        contradiction(degree, count)
