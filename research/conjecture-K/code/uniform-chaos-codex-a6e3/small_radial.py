#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Angular lift and radial intervals in SMALL_RADIAL.md. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import comb, factorial as fac

from flint import arb, ctx


# A row contains the dimension and positive coefficients for choosing the
# common weight. Their overall scale drops out. No optimality claim is used.
ROWS = {
    5: (30, [5911455, 3113522, 975023]),
    6: (46, [6102217, 3162815, 494768, 240200]),
    7: (66, [6260910, 3117696, 478120, 143274]),
    8: (90, [6380805, 3036343, 509805, 32941, 40107]),
    9: (116, [6427348, 3012699, 498564, 37152, 24237]),
    10: (146, [6477922, 2979962, 480584, 51923, 4078, 5532]),
    11: (178, [6493723, 2964684, 485870, 46797, 5970, 2957]),
    12: (214, [6518624, 2941978, 487665, 42458, 8518, 36, 721]),
    13: (254, [6548042, 2915851, 486664, 41071, 7860, 92, 420]),
}


def ball(x):
    return arb(x.numerator) / x.denominator


def multiplier(d, k):
    """M(k/d)/M(1)."""
    q = arb(81) / 100
    v = arb(k - d) / d
    t = (q.log() * v).exp()
    return (t*t*(1 - arb(98)/10000/q + arb(3964)/10000*v - arb(59965)/10**6*v*v)
            + t*(arb(98)/10000 + arb(1538)/100000*v)/q)


def angular(m, ell, mult):
    w = (m + arb(ell)/2).gamma()**2 / fac(m-1) / fac(m+ell-1)
    h = arb(0)
    for j in range(33):
        h += w * mult[ell+2*j]
        w *= arb((ell+2*j)**2) / (4*(j+1)*(m+ell+j))
    if not h > 0:
        raise ArithmeticError("angular lower bound")
    return h


def correction(M, p):
    """Tail = Q(M,x) + exp(-x) x^M B(x)/Gamma(M), B low to high."""
    lag = [Q((-1)**j * comb(p+M-1, p-j), fac(j)) for j in range(p+1)]
    b = [Q(0)] * (2*p+1)
    for j, a in enumerate(lag):
        for k, c in enumerate(lag):
            b[j+k] += a*c
    b = [a * Q(fac(p)*fac(M-1), fac(M+p-1)) for a in b]
    B = [Q(0)] * (2*p+1)
    for k in range(2*p, 0, -1):
        B[k-1] = (M+k)*B[k] + b[k]
    if M*B[0] != 1-b[0]:
        raise ArithmeticError("Laguerre normalization")
    return [ball(a) for a in reversed(B[:-1])]


def tails(m, d, x, corrections):
    """Return base and chain masses above a positive finite boundary."""
    tail = x.gamma_upper(m, regularized=1)
    density = (-x).exp() * x**m / fac(m-1)
    ans = [tail]
    for ell in range(d+1):
        if ell in corrections:
            value = arb(0)
            for coeff in corrections[ell]:
                value = value*x + coeff
            ans.append(tail + density*value)
        if ell < d:
            tail += density/(m+ell)
            density *= x/(m+ell)
    return ans[:1] + ans[:0:-1]  # increasing radial index


def verify(d):
    count = 1 + d//2
    if d in ROWS:
        n, seed = ROWS[d]
    else:
        n = 2*((3*d*d+3)//4)
        seed = [65362, 29224, 4841, 496, 68] if d < 17 else [64000, 30000, 5200, 600, 100]
        seed += [10]*(count-5)
    if n%2 or len(seed) != count or min(seed) <= 0 or 5*n < 6*d*d or (d >= 13 and 2*n < 3*d*d):
        raise ArithmeticError("dimension or seed")
    m = n//2
    mult = [multiplier(d, k) for k in range(d+65)]
    ell = [d-2*p for p in range(count)]
    h = [angular(m, l, mult) for l in ell]
    corrections = {l: correction(m+l, p) for p, l in enumerate(ell)}
    last = [arb(1)] * (count+1)
    costs = [arb(0)] * count
    inverse = arb(0)
    cuts = [m*12+j*d for j in range(-8*12, 16*12+1) if m*12+j*d > 0]
    for num in cuts + [None]:
        nxt = (tails(m, d, arb(num)/12, corrections) if num is not None
               else [arb(0)]*(count+1))
        y = last[0] - nxt[0]
        row = [(last[p+1] - nxt[p+1])/h[p] for p in range(count)]
        last = nxt
        avg = sum(a*t for a, t in zip(seed, row))/sum(seed)
        z = (y/avg).sqrt() if y > 0 and avg > 0 else arb(1)
        if not z > 0:
            raise ArithmeticError("radial weight")
        inverse += y/z
        for p in range(count):
            costs[p] += z*row[p]
    if not inverse > 0:
        raise ArithmeticError("inverse weight")
    bounds = [arb(5407)/6561*inverse*c for c in costs]
    if not all(b < arb(226)/355 for b in bounds):
        raise ArithmeticError((d, n, bounds))
    print(f"d={d} n={n} all {count} chains pass", flush=True)


if __name__ == "__main__":
    ctx.prec = 512
    if not arb(226)/355 < 2/arb.pi():
        raise ArithmeticError("pi bound")
    for degree in range(5, 54):
        verify(degree)
