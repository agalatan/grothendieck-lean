#!/usr/bin/env python3
"""Exact scalar bounds and finite Walsh identities for POSTERIOR.md. Agent-ID: codex-a6e3."""

from collections import defaultdict
from fractions import Fraction as Q
from itertools import combinations, product
from math import prod
from pathlib import Path
from runpy import run_path


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def scalars():
    atan = run_path(str(Path(__file__).with_name("uniform.py")))["atan_sum"]
    pi = 16*atan(5, 5)-4*atan(239, 2)
    require(pi < Q(355, 113), "Machin upper bound")
    require(Q(1, 2)**2 < 2/pi, "positive tangent gain")
    require(Q(77, 100)*Q(5407, 6561) < 2/pi, "critical mass")
    require(2**2*2 < 3**2, "conditional Stein constant")
    require(Q(3, 2)*3 < 3**2, "log radius density")
    require(4-2-Q(1, 2)-1 == Q(1, 2), "coordinate derivative")
    require(2*3*(4+4) == 48, "heat derivative")
    require(1+48 == 49, "regularization price")
    require(Q(-3, 4)+Q(1, 2)+Q(1, 8) == Q(-1, 8), "heat rate")
    require((1-Q(3, 4))/2 == Q(1, 8), "binomial rate")
    require(4**2 > 11 and 7**2 > 4*12, "short differences")
    eta = Q(1, 10**8)
    rho = 50*eta
    require(2/pi > Q(".78")**2, "tail saving")
    require(Q(1, 2) <= 1/Q(2) and 1/Q("1.5")**2+1/Q("1.5") < 2, "trigamma")
    require(8*17 == 136 and 136 < 300 and rho <= Q(1, 10**6), "tilt and hazard")
    h = 300*rho
    require(0 < h < Q(".5") and 32*h/(Q(".5")-h) < Q(".02"), "tail cost")
    require(50*100-50**2 == 2500 > 137 > 136, "entropy margin")
    pi_lo = 16*atan(5, 8)-4*atan(239, 3)
    # log(x) >= 2(x-1)/(x+1) for x >= 1.
    require(2*(pi_lo-2)/(pi_lo+2) > Q(".44")+274*eta**2, "sign concentration")
    require(137*eta**2 < Q(1, 2*10**9), "moment matching")
    print("PASS: scalar bounds and 77 percent sufficient mass threshold")


def walsh(n, d):
    edges = [frozenset(e) for e in combinations(range(n), d)]
    coeff = {e: (-1)**sum(e)*(j+1) for j, e in enumerate(edges)}
    v = sum(x*x for x in coeff.values())
    counts = defaultdict(int)
    fourier = defaultdict(int)
    for e, f in product(edges, repeat=2):
        if e != f and e & f:
            counts[e ^ f] += 1
            fourier[e ^ f] += len(e & f)*coeff[e]*coeff[f]
    costs = {e: max([1]+[counts[e ^ f] for f in edges if e != f and e & f]) for e in edges}
    jv = sum(costs[e]*len(e & f)*coeff[e]**2*coeff[f]**2
             for e, f in product(edges, repeat=2))
    variance, fourth = 0, 0
    for signs in product((-1, 1), repeat=n):
        terms = {e: a*prod(signs[i] for i in e) for e, a in coeff.items()}
        slices = [sum(a for e, a in terms.items() if i in e) for i in range(n)]
        variance += (sum(x*x for x in slices)-d*v)**2
        fourth += sum(x**4 for x in slices)
    require(variance == 2**n*sum(x*x for x in fourier.values()), "Parseval")
    require(variance <= 2**n*d*jv and fourth <= 2**n*2*jv, "weighted bounds")
    short = {e: max([1]+[counts[e ^ f] for f in edges if e != f and 3*len(e & f) >= d])
             for e in edges}
    short_jv = sum(short[e]*len(e & f)*coeff[e]**2*coeff[f]**2
                   for e, f in product(edges, repeat=2))
    require(variance <= 2**n*11*d*short_jv and fourth <= 2**n*12*short_jv,
            "short differences")
    print(f"PASS: Walsh identities on all {2**n} signs, n={n}, d={d}")


if __name__ == "__main__":
    scalars()
    for pair in [(5, 2), (6, 3), (7, 5), (8, 4)]:
        walsh(*pair)
