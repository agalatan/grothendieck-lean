#!/usr/bin/env python3
"""Exact checks for research/quantum-reading/sources/unitary-correlations/NOTE.md.

Standard library only; replay with
    python3 research/quantum-reading/code/unitary-correlations/check_gap.py

1. In the field Q(sqrt2, i), with exact rational coordinates: the frame
   g1 = e1, g2 = e2, g3 = (e1+e2)/sqrt2, g4 = (e1+i e2)/sqrt2 consists of unit
   vectors, its Gram matrix G is the one printed in the note, and the four
   coefficient vectors used in the proof annihilate the frame and its conjugate.
2. For delta = 1/20000 and delta = 1/12000:
       h(delta) = (1+sqrt2)^2 sqrt(delta+e) + (1+sqrt2) e,   e = sqrt(2 delta),
   satisfies h < 1/sqrt2.  Every square root is replaced by a rational upper
   bound (integer square roots at 40 digits), so the printed inequality is
   proved, not estimated.
"""
from fractions import Fraction as Fr
from math import isqrt


class K:
    """a + b*sqrt2 + c*i + d*sqrt2*i with rational a, b, c, d."""

    def __init__(self, a=0, b=0, c=0, d=0):
        self.v = (Fr(a), Fr(b), Fr(c), Fr(d))

    def __add__(self, o):
        return K(*[x + y for x, y in zip(self.v, o.v)])

    def __sub__(self, o):
        return K(*[x - y for x, y in zip(self.v, o.v)])

    def __mul__(self, o):
        a, b, c, d = self.v
        p, q, r, s = o.v
        return K(a*p + 2*b*q - c*r - 2*d*s,
                 a*q + b*p - c*s - d*r,
                 a*r + c*p + 2*b*s + 2*d*q,
                 a*s + d*p + b*r + c*q)

    def conj(self):
        a, b, c, d = self.v
        return K(a, b, -c, -d)

    def __eq__(self, o):
        return self.v == o.v

    def __repr__(self):
        return "K%s" % (tuple(str(x) for x in self.v),)


ZERO, ONE, I = K(0), K(1), K(0, 0, 1)
RH = K(0, Fr(1, 2))            # 1/sqrt2 = sqrt2/2
assert RH * RH == K(Fr(1, 2)) and I * I == K(-1)


def inner(u, v):
    """Linear in the second slot."""
    s = ZERO
    for x, y in zip(u, v):
        s = s + x.conj() * y
    return s


g = [(ONE, ZERO), (ZERO, ONE), (RH, RH), (RH, RH * I)]
gbar = [tuple(x.conj() for x in u) for u in g]
G = [[inner(u, v) for v in g] for u in g]
HALF = K(Fr(1, 2))
EXPECT = [[ONE, ZERO, RH, RH],
          [ZERO, ONE, RH, RH * I],
          [RH, RH, ONE, HALF + HALF * I],
          [RH, RH * I.conj(), HALF - HALF * I, ONE]]
assert G == EXPECT, "Gram matrix"
assert [[inner(u, v) for v in gbar] for u in gbar] == [[x.conj() for x in r] for r in G]


def comb(c, vecs):
    out = [ZERO, ZERO]
    for ci, u in zip(c, vecs):
        out = [out[0] + ci * u[0], out[1] + ci * u[1]]
    return out


M = K(0) - RH
# D psi and D* psi for (alpha, k) = (1, 3) and (i, 4): coefficients on U_i psi
# and on U_i^* psi respectively.
relations = [
    ("D psi,  alpha=1, k=3", (M, M, ONE, ZERO), g),
    ("D*psi,  alpha=1, k=3", (M, M, ONE, ZERO), gbar),
    ("D psi,  alpha=i, k=4", (M, M * I, ZERO, ONE), g),
    ("D*psi,  alpha=i, k=4", (M, M * I.conj(), ZERO, ONE), gbar),
]
for name, c, vecs in relations:
    assert comb(c, vecs) == [ZERO, ZERO], name
    # in each case sum |c_i| = 1/sqrt2 + 1/sqrt2 + 1 = 1 + sqrt2
print("frame: unit vectors, Gram matrix and the four linear relations: exact OK")

P = 10**40


def sqrt_up(x):
    """Rational upper bound for sqrt(x), x a nonnegative Fraction."""
    n = isqrt((x.numerator * P * P) // x.denominator) + 1
    return Fr(n, P)


def sqrt_down(x):
    return Fr(isqrt((x.numerator * P * P) // x.denominator), P)


S2_UP = sqrt_up(Fr(2))
for delta in (Fr(1, 20000), Fr(1, 12000)):
    e = sqrt_up(2 * delta)
    h = (1 + S2_UP) ** 2 * sqrt_up(delta + e) + (1 + S2_UP) * e
    target = sqrt_down(Fr(1, 2))
    assert h < target
    print("delta = %s: h <= %.6f < 1/sqrt2 >= %.6f  OK" % (delta, float(h), float(target)))
assert Fr(609, 1000) > (1 + S2_UP) ** 2 * sqrt_up(Fr(1, 20000) + sqrt_up(Fr(1, 10000))) + (1 + S2_UP) * sqrt_up(Fr(1, 10000))
print("all checks passed")
