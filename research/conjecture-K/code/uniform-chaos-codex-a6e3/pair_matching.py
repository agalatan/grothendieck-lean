#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Arb and rational checks for PAIR_MATCHING.md. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from pathlib import Path
from runpy import run_path

from flint import arb as A

# Use the same half-normal bins, 160-bit precision and explicit guards.
base = run_path(str(Path(__file__).with_name("linear_matching.py")))
bins, require, root_bound = (base[k] for k in ("bins", "require", "root_bound"))
c2 = 2/A.pi()
c = c2.sqrt()


def margin(label, smaller, larger, upper, lower, gap):
    """Check both outward bounds and their difference in millionths."""
    require(smaller*10**6 < upper and larger*10**6 > lower and lower-upper == gap > 0,
            (label, smaller, larger, upper, lower, gap))
    print("PASS:", label, "gap exceeds", Q(gap, 10**6), flush=True)


def star_test():
    # Equal second moments on the normalized star and its complement.
    total = A(0)
    grid = [(A(j)/12).exp() for j in range(-75, 96)]
    for a, b in zip(grid, grid[1:]):
        z = -a*b/2
        lower = A(1)
        for k, n, scale in [(6, 28, c2), (7, 226, A(1))]:
            lower *= sum(p*(z*u*scale/n).exp() for p, u in bins(k))**n
        total += (1/a-1/b)*(1-lower)
    upper = (grid[0]+total+1/grid[-1])/A.pi().sqrt()
    margin("star-test", upper, (c2/2).sqrt()*(1+A(3).sqrt())/2,
           768283, 770697, 2414)
    require(c2 < A(3)/4, "star cap")
    print("PASS: star test", upper, flush=True)


def tangent(k, n, slope, cost):
    # A lower affine bound on twice the one-product gap, tangent at 1/n.
    a, b = A(0), A(0)
    for p, u in bins(k):
        v = (1+(u-1)/n).sqrt()
        a += p*(u-1)*(1-1/v)
        b += p*(v-1)**2/v
    require(a > slope and b < cost, (k, n, a, b))
    print("PASS: slope and intercept cost", k, a, b, flush=True)


def incidence(d, n, low, high):
    require((n-1-d*(4*d-1), 1+d*(2*d-1)) == (low, high) and low > 4*d, "range")
    for b in range(low, high+1):
        left = b+d-1
        other = Q(b*(n-2*b), n-b)
        require(left >= other >= d, ("tangents", b))
        lower = b*left*(left-2*d)+(n-b)*other*(other-2*d)
        require(lower > 2*(d*d*b*b-b*left), ("incidence", b))
    print("PASS: incidence bound for every disjoint-neighbor count", low, "to", high)


def multiplier():
    s = (A(100)/81).log()
    q = A(81)/100
    ell = A(3964)/10000 + (A(1538)/100000+s*A(98)/10000)/q
    a = 2*s-ell
    b, r = A(16)/100, A(56)/1000
    require(A(59965)/10**6-s*A(1538)/100000/q < r, "quadratic loss")
    require(A(98)/10000-A(1538)/500000 > 0 and a*a < 4*b, "positive factors")
    c_2 = b+a*ell-r-(2*s)**2/2
    c_3 = b*ell-a*r-(2*s)**3/6
    c_4 = -b*r-(2*s)**4/24
    require(c_2 > A(16)/1000 and 0 < c_3 < A(55)/1000 and -A(11)/1000 < c_4 < 0,
            "Taylor coefficients")
    require(A(417)/1000 < ell < A(419)/1000 and
            1-ell/5-r/25 > 0 and 1+5*ell-25*r > 0, "positive concave factor")
    margin("multiplier endpoint", (10*s).exp(), (1+5*a+25*b)*(1+5*ell-25*r),
           8225264, 8478039, 252775)
    require(Q(16, 1000) > Q(55, 1000)/5+Q(11, 1000)/25, "negative side")
    require(A(3).log() > 1, "spectral tail")
    mass = A(534)/1000
    rhs = (A(5407)/6561*(1+b*(10*mass/3+mass**2)/49)).sqrt()
    rhs += (-A(35)/4*A(3).log()).exp()
    margin("sign projection", rhs, c*(mass/4).exp(), 910929, 911839, 910)
    require(Q(16, 100)*(Q(10, 3)/49+Q(1, 14))/2 < Q(1, 4), "monotonicity")
    print("PASS: reciprocal multiplier and sign projection", flush=True)


def degree_seven():
    star_test()
    multiplier()
    tangent(6, 250, A(2336)/10000, A(308)/10**6)
    p, q, scale = Q(1, 4), Q(534, 1000), Q(4, 5)
    upper = q*(1+(1-scale)*p+scale**2/16*(26*p*p/(1+p)+2*q))
    slope, cost = Q(2336, 10000), Q(308, 10**6)
    t = Q(1, 2)+(slope-226*cost)/(1+slope)
    lower = t-(t-Q(1, 2))**2
    require(Q(1, 2) < t < 1 and upper < Q(612, 1000) < Q(615, 1000) < lower,
            ("contradiction", upper, lower))
    margin("intersection window", upper, lower, 611281, 615265, 3984)
    print("PASS: incompatible intersection bounds", upper, lower, flush=True)


def verify():
    incidence(7, 227, 37, 92)
    incidence(8, 301, 52, 121)
    degree_seven()
    for d in range(8, 20):
        n = 300 if d == 8 else 8*d*d-2*d+2
        sparse = root_bound(n, d)
        require(sparse < c, ("orders", d, sparse))
        if d == 8:
            margin("order eight", sparse, c, 797741, 797884, 143)
        print("PASS: d, n, sparse bound", d, n, sparse, flush=True)
    require(8*20**2*c2**19 < 1 and A(21)**2/20**2*c2 < 1, "large orders")
    print("PASS: all orders from 20")


if __name__ == "__main__":
    verify()
