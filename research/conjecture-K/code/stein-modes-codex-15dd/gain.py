#!/usr/bin/env python3
"""Exact scalar checks for the Stein mode gains in janson-chaos/STEIN.md.

Run with Python 3.10+ and the standard library. Agent-ID: codex-15dd, #1069.
"""

from fractions import Fraction as Q
from math import comb, factorial


def check(condition, message):
    if not condition:
        raise ArithmeticError(message)


def mul(p, q):
    out = [Q(0)] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            out[i + j] += a * b
    return out


def integral(p, lo):
    return sum(Q(a, j + 1) * (1 - lo ** (j + 1)) for j, a in enumerate(p))


def gain():
    # Low modes, t = sqrt(u). The high-mode substitution is t = u^q.
    weight = mul([Q(5, 6), 0, -Q(1, 2)], [1, 0, Q(1, 2), 0, Q(3, 8)])
    base = mul(weight, [1, 0, -2, 0, 1])
    i1 = Q(3, 4) * integral(mul(base, [0, 2]), Q(1, 3))
    # Multiplication by f_1 cancels one factor (1 - t^2) and the t in du.
    rem = mul(mul(weight, [1, 0, -1]), [1, 0, 0, -1])
    i0 = 2 * i1 - integral(rem, Q(1, 3))
    check((i1, i0) == (Q(124576, 885735), Q(2523749, 37200870)), "lower integrals")
    check(i1 > i0 > Q(1, 15) and i1 / 2 > Q(1, 15), "concave endpoints")
    for k in (2, 3):
        high = Q(3, 8) * sum((-1)**j * comb(4, j) * (Q(1, k*j+1) - Q(1, k*j+2))
                              for j in range(5))
        # q times the gain minus beta/15, with beta = 2 - 2q.
        a, b, c = Q(27, 65) - high, Q(2, 15) - 3 * high / 2, high - Q(2, 15)
        check(a > 0, "positive leading coefficient")
        if k == 3:
            check(high == Q(22599, 160160) and 4*a*c > b*b, "q <= 1/3")
        else:
            check(high == Q(193, 1680) and 2*a/3 + b > 0 and a/9 + b/3 + c > 0,
                  "increasing for q >= 1/3")
    middle = Q(27, 130)
    intercept = (Q(643, 2000) - Q(29, 100)**2 / (2 * middle) - middle / 2) / 3
    check(intercept == Q(1333, 263250) > middle / 42, "mixed cumulant cutoff")
    check(middle / 6 == Q(9, 260) and middle / 3 > Q(2, 45), "middle correction")
    check(Q(2, 45) / (middle / 6) == Q(104, 81), "sufficient test")
    print("PASS: spectral gains and cumulant test")


def cutoffs():
    a, r, g, e = Q(643, 2000), Q(29, 100), Q(27, 130), Q(437, 1228500)
    # k decreases from 1/30 to zero. The bracket in A_d - 1/7 is smallest at d=5.
    k = Q(2, 15 * (5 - 1))
    h = g - k
    check(2*(a-e) == 8*g/7 + r*r/g, "original threshold")
    check(h > 0 and Q(22, 7) > r*r/(g*h), "improvement at every order")
    check(Q(797, 1000)*e/27 > Q(1, 100000), "absolute margin")
    for d in range(5, 1001):
        k = Q(2, 15*(d-1))
        h = g - k
        general = 2*(a+k-e)/h - (r/h)**2 - 1
        zero = ((a+k-e)/r)**2 - 1
        check(general - Q(1, 7) == k/h * (Q(22, 7) - r*r/(g*h)), f"general gain, d={d}")
        check(zero - general == ((a+k-e)/r - r/h)**2, f"zero-skewness gain, d={d}")
        if d == 5:
            check(Q(1196, 100) < (7*zero)**2 < Q(1197, 100), "order-five cutoff")
        if d == 6:
            check(Q(374, 100) < (7*general)**2 < Q(375, 100), "order-six cutoff")
    print("PASS: cutoff identities for d=5..1000, order-five and order-six ratios")


def gaussian(p):
    # E[X^(2j)] = (2j)! / (2^j j!), with odd moments zero.
    return sum(c * Q(factorial(2*j), 2**j * factorial(j)) for j, c in enumerate(p[::2]))


def fifth():
    h4, h5 = [3, 0, -6, 0, 1], [0, 15, 0, -10, 0, 1]
    f2 = [Q(c, 120) for c in mul(h5, h5)]
    t = [Q(c, 24) for c in mul(h4, h4)]
    t[0] -= 1
    check(gaussian(f2) == 1 and gaussian(t) == gaussian(mul(h5, t)) == 0, "normalization")
    s = gaussian(mul(f2, f2)) - 3
    v = gaussian(mul(t, t))
    c = gaussian(mul(f2, mul(t, t))) - v
    check((s, v, c) == (4650, 638, 17915720), "fifth Hermite moments")
    copies = 20000
    r = c / (copies * v)
    check(r > Q(1, 7), "previous cutoff must fail")
    check(Q(643, 2000)**2 < Q(29, 100)**2 * (1 + r), "previous square-root test")
    gap = Q(1333, 263250) - Q(9, 260) * r + (s / (3*v) - 1) * Q(2, 45)
    check(gap > Q(19, 1000), "strict deficit for independent copies")
    print(f"PASS: {copies} fifth Hermites, C/V = {r}, relative deficit / V > {gap}")


if __name__ == "__main__":
    gain()
    cutoffs()
    fifth()
