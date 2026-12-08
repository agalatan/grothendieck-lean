#!/usr/bin/env python3
"""Check CUBIC_SPECTRUM.md, #1169. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import comb, isqrt

ALPHA = Q(79, 200)
THETA = 3 * ALPHA - 1
BASE = Q(7, 2)
TAIL = 300


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def finite(d):
    partial = full = Q(0)
    scale = 10**6
    for h in range(int(THETA * d) + 1, (d - 1) // 2 + 1):
        w = (h - THETA * d) / (d + h)
        partial += w * sum(comb(2*m, m+h) * comb(d-2*h, m-h)
                           for m in range(h, d-h))
        upper = 0
        for a in range(h, d-h+1):
            v = min(a, d-a)
            rad = comb(d-2*h, a-h) * comb(v+h, h) * comb(v, h)
            upper += 1 + isqrt(rad * scale**2)
        full += w * Q(9, 4) * Q(h, d)**2 * Q(upper, scale)**2
    for label, cost in [('partial', partial), ('full', full)]:
        require((16 * cost)**2 * d**3 <= BASE**(2*d), (label, d))


def tail():
    t = Q(5, 3)
    a = (1 + t)**2 / t
    r = a / (t * (1+a)**2)
    require(0 < r < Q(1, 10), 'ratio')
    require((1+a)**THETA.denominator * r**THETA.numerator
            <= Q(17, 5)**THETA.denominator, 'partial base')
    require(Q(3, 2) * Q(7, 4) == Q(21, 8)
            and Q(3, 2) * 2 * Q(4, 3) == 4, 'binomial weights')
    require(Q(8, 21) < Q(2, 3)**2 and Q(21, 2) < Q(13, 4)**2,
            'full base')
    d = TAIL
    for power, factor, base in [(1, 16/(1-r)**2, Q(17, 5)),
                                (5, 16*Q(225, 32), Q(13, 4))]:
        ratio = (base / BASE)**2
        require(factor**2 * d**power * ratio**d < 1, ('start', power))
        require(Q(d+1, d)**power * ratio < 1, ('decrease', power))


def bootstrap():
    a, u, g, r = Q(643, 2000), Q(2, 15), Q(27, 130), Q(29, 100)
    e = Q(437, 1228500)
    f, j = Q(397, 1000), Q(664, 1000)
    require(4*(a-u-e)*u > 3*f*r**2 and 4*(a-u-e)*(g-u) > j*r**2,
            'affine Stein target')
    require(Q(797, 1000)**2 < 2/Q(22, 7) and
            Q(797, 1000)*e/27 > Q(1, 100000), 'absolute gap')
    eps = Q(1, 4000)
    require(5**3 / (10000 * BASE**10) <= eps**2
            and Q(6, 5)**3 < BASE**2, 'cutoff')
    x, y = Q(82, 100), Q(51, 100)
    require(x**2 > Q(2, 3) and f+j/6 < y, 'norm bounds')
    require(1/(6*ALPHA-1) - eps/9 > 0 and
            (1/(6*ALPHA-1) - eps/9)**2 > 4*y/6, 'skew error')
    require(ALPHA + ALPHA/400 + Q(1, 1200) < f, 'zero skew')
    require(ALPHA + ALPHA/400 + x/1200 + eps < f and 3-6*ALPHA < j,
            'strict comparison')


if __name__ == '__main__':
    bootstrap()
    tail()
    for order in range(5, TAIL):
        finite(order)
    print(f'PASS cubic spectrum: orders 5..{TAIL-1}, geometric tails, Stein cutoff')
