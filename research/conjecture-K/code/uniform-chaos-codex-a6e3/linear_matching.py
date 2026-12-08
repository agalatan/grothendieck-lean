#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Interval checks for LINEAR_MATCHING.md. Agent-ID: codex-a6e3."""

from flint import arb, arb_poly, ctx
from functools import lru_cache


ctx.prec = 160
one = arb(1)
pi = arb.pi()


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def half_normal():
    # The first and last cells include the tails.
    mass, moment = [arb(0)], [arb(0)]
    for j in range(-120, 33):
        x = (arb(j)/16).exp()
        p = (x/arb(2).sqrt()).erf()
        mass.append(p)
        moment.append(p - (2/pi).sqrt()*x*(-x*x/2).exp())
    mass.append(one)
    moment.append(one)
    return [arb_poly([b-a for a, b in zip(row, row[1:])]) for row in (mass, moment)]


P, H = half_normal()


@lru_cache(None)
def bins(k):
    # Group k independent cells by the sum of their indices.
    p, h = P**k, H**k
    return [(x, y/x) for x, y in zip(p.coeffs(), h.coeffs())
            if x > 0 and y > 0 and x > arb("1e-32")]


def root_bound(n, k):
    cells = bins(k)
    total = arb(0)
    # x = sqrt(t), integrate against dx/x^2. The mean t is a*b on [a,b].
    grid = [(arb(j)/12).exp() for j in range(-75, 96)]
    for a, b in zip(grid, grid[1:]):
        z = -a*b/n
        lower = sum(p*(z*u).exp() for p, u in cells)
        total += (1/a-1/b)*(1-lower**n)
    return (grid[0]+total+1/grid[-1])/pi.sqrt()


def gap(k, n):
    # Lower bound for 2f(w)/w^2, simultaneously for 0 < w <= 1/n.
    return sum(p*((u-1)/(1+(1+(u-1)/n).sqrt()))**2 if u > 1
               else p*(u-1)**2/4 if u < 1 else arb(0) for p, u in bins(k))


def verify():
    c2 = 2/pi
    require(1-c2 > arb(5)/14, "star mass")
    require(gap(4, 13) > arb(13)/4, "four-factor gap")
    require(gap(3, 29) > arb(16)/5, "three-factor gap")
    require(arb(8)/5 > 3/(1+(1-arb(3)/29).sqrt()), "disjoint pair")
    print("PASS: star and disjoint-pair gaps", flush=True)
    for d, last in [(5, 5), (6, 6), (7, 8), (9, 10), (11, 13)]:
        n = 3*last*(last-1)//2
        bound = root_bound(n, d)
        require(bound < c2.sqrt(), (d, n, bound))
        print(f"PASS: orders {d} to {last}, at most {n} edges: {bound}", flush=True)
    require(273*c2**13 < 1 and 15*c2 < 13, "all orders from 14")
    print("PASS: all larger orders")


if __name__ == "__main__":
    verify()
