#!/usr/bin/env python3
"""Exact scalar checks for TRACE_TILT.md. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import comb, factorial
from pathlib import Path
from runpy import run_path

lib = run_path(str(Path(__file__).with_name("uniform.py")))
add, mul, positive, require, atan = (
    lib[k] for k in ("add", "mul", "positive_on_unit", "require", "atan_sum")
)
C, target = Q(5407, 6561), Q(226, 355)


def taylor(x, n):
    return [x**j / factorial(j) for j in range(n + 1)]


def upper(x, n=20):
    require(0 <= x < n + 2, "geometric tail")
    return sum(taylor(x, n)) + x**(n+1) / factorial(n+1) / (1 - x/(n+2))


def multiplier():
    q = Q(81, 100)
    lam, mu, nu, eta = map(Q, ("0.3964", "0.01538", "0.0098", "0.059965"))
    x = Q(19, 181)
    lo = 2*sum(x**(2*i+1)/(2*i+1) for i in range(12))
    hi = lo + 2*x**25/(25*(1-x*x))
    require(2*hi < Q(4, 5), "positive exponent")
    p = add([1-nu/q, lam, -eta], mul([nu/q, mu/q], taylor(lo, 20)))
    # Prove p>0 before multiplying by a second exponential lower bound.
    for poly, name in [(p, "bracket"), (add(mul(p, taylor(Q(4, 5)-2*hi, 20)), [-1]), "product")]:
        if name == "product":
            require(poly[0] == 0, "contact at zero")
            poly = poly[1:]
        positive([c*16**i for i, c in enumerate(poly)], name)
        require(all(sum(c*comb(i, j)*16**(i-j) for i, c in enumerate(poly) if i >= j) > 0
                    for j in range(len(poly))), name + " on [16,infinity)")
    print("PASS: exponential minorant for all levels above the target")


def matrix():
    q2 = Q(69, 50)
    require(upper(Q(8, 25)) < q2, "tilt range")
    rows = [(Q(".44"), Q(".22"), Q("1.36"), Q(".07"), Q(".01")),
            (Q(8, 15), Q(".15"), Q("1.49"), Q(".1"), Q(1, 80))]
    for beta, op, hs2, w, budget in rows:
        cap = beta*op
        require(cap < Q(1, 10) and (q2-1)/(1-2*cap) < Q(1, 2)-cap/6, "attenuation")
        require(q2*beta**2/4 < w and beta**2/2 <= Q(32, 225), "costs")
        price = beta**2*hs2/(2*(1-2*cap-(q2-1)*cap**2))
        require(C*upper(price)*(1/sum(taylor(beta, 12))+budget) < target, "matrix test")
    a = Q(".21")
    require(q2*22*a*a < Q("1.36") and a*(5*16+4*5)/21 == 1, "example")
    require(Q(32, 225)*(5*a-1)*(1-4*a)+Q(".07")*a*a*56/36 < Q(".01"), "example cost")
    print("PASS: anisotropic tests, all d >= 5")


def capped():
    delta, slope = Q(".00301"), Q(".432")
    require(Q(".216")*40/(Q("1.8")*40**2-3) < delta, "angular loss")
    cost = 1/sum(taylor(Q(20, 73), 7)) + upper(Q(50, 9), 28)/(5*6**6)
    require(cost < Q(".7615") and upper(Q(5, 9)) < Q("1.744"), "cap cost")
    require(Q(".216")/72 < delta and 5*Q(5, 9)+10*Q(5, 18) == Q(50, 9), "several blocks")
    for p in range(11):
        s = sum(comb(p, j)*Q(5, 18)**j/factorial(j) for j in range(p+1))
        h = 1-delta-slope*p/40
        require(min(5, s)/h < Q("1.0031")+Q(".51")*p, ("full", p))
        for b in (0, 1):
            numerator = (1+Q(".744")*b)*s if p <= 5 else 5
            require(numerator/h < Q("1.0031")+Q(".75")*(p+b), ("block", p, b))
    require(5/(1-delta-slope/2) < Q("1.0031")+min(Q(".51")*11, Q(".75")*8), "tail")
    for extra in (Q(".51")*Q(".022"), Q(".75")*Q(".015")):
        require(C*Q(".7615")*(Q("1.0031")+extra) < target, "first trace")
    print("PASS: capped block and full-space tests, all d >= 40")


if __name__ == "__main__":
    require(16*atan(5, 5)-4*atan(239, 2) < Q(355, 113), "Machin upper bound")
    multiplier()
    matrix()
    capped()
