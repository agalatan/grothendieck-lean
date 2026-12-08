#!/usr/bin/env python3
"""Exact arithmetic for RADIAL_VARIATION.md, #1101. Agent-ID: codex-15dd."""

from fractions import Fraction as Q
from math import comb, factorial, prod


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def rising(a, j):
    return prod((a + i for i in range(j)), start=Q(1))


def choose(a, j):
    return rising(a - j + 1, j) / factorial(j)


def check_laguerre(d, n, k):
    delta, a, p = Q(d, 2), Q(n, 2) + k, (d - k) // 2
    # Integrate the square from the monomial expansion under Gamma(a-delta).
    poly = [(-1)**i * choose(a + p - 1, p - i) / factorial(i)
            for i in range(p + 1)]
    moments = [rising(a - delta, i) for i in range(2 * p + 1)]
    direct = sum(x * y * moments[i + j] for i, x in enumerate(poly)
                 for j, y in enumerate(poly)) * factorial(p) / rising(a, p)
    weights = [comb(p, j) * rising(delta, j) * moments[p - j] / rising(a, p)
               for j in range(p + 1)]
    shifted = sum(w * rising(delta, j) / factorial(j) for j, w in enumerate(weights))
    terms = [choose(delta - 1, j) * comb(p, j) * rising(delta, j) / rising(a, j)
             for j in range(p + 1)]
    check(sum(weights) == 1 and direct == shifted == sum(terms)
          and min(terms) >= 0 and direct >= 1 + (delta - 1) * p * delta / a,
          (d, n, k))


def check_constants():
    # Machin's formula and the alternating series for arctan.
    def atan(x, terms):
        return sum((-1)**i * x**(2*i+1) / (2*i+1) for i in range(terms))

    lo = 16 * atan(Q(1, 5), 6) - 4 * atan(Q(1, 239), 3)
    hi = 16 * atan(Q(1, 5), 7) - 4 * atan(Q(1, 239), 2)
    check(Q(333, 106) < lo < hi < Q(22, 7), "pi")
    # log 2 = 2 atanh(1/3), with a geometric upper bound on the tail.
    x = Q(1, 3)
    check(2 * (sum(x**(2*i+1)/(2*i+1) for i in range(5))
               + x**11 / (11 * (1-x*x))) < Q(6932, 10000), "log 2")

    q, A = Q(".81"), Q(".5407")
    lam, eta, nu, mu = map(Q, (".3964", ".059965", ".0098", ".01538"))
    b = 1 - nu/q
    m0 = b - lam - eta + nu - mu
    check(2*q*q > 1 and lam >= 6*eta and min(b, b + 8*lam - 64*eta) > (2*q*q)**-6,
          "multiplier on [1,9]")
    X, Y, U = 1 - Q(1, 512), Q(1, 2) - Q(1, 512), A / q**2
    check(0 < m0 < A < q*q and X > Y*m0/q**2, "multiplier at zero")
    check(nu < mu and lam + mu + (nu - mu)*(1/q - 1) > 0,
          "multiplier below the target, including weighted chaos")
    even = X*(1 - A/m0)*Q(22, 14) + X*q*q/m0 - Y
    odd = X - Y*U
    log2 = Q(6932, 10000)
    check(even > 0 and even**2 > 2*log2*Q(89, 250), "even rotation bound")
    check(odd > 0 and odd**2 * Q(333, 106) > 4*log2*U*Q(237, 500),
          "odd rotation bound")
    check(even**2 > 2*log2*Q(".3564")
          and odd**2 * Q(333, 106) > 4*log2*U*Q(".4746"),
          "rotation margins, #1109")
    check(16*Q(89, 250) < Q(8, 3)**2 * Q(7, 11) * Q(4, 3),
          "finite small-ball denominator")
    for beta, C in ((Q(89, 250), Q(19, 100)), (Q(237, 500), Q(7, 25))):
        check(beta * sum((4*C)**(-j) / factorial(j)**2 for j in range(5)) > 1,
              ("five-term limit", C))


if __name__ == "__main__":
    check_constants()
    count = 0
    for d in range(3, 21):
        for n in sorted({*range(d + 1, d + 11), d*d, d**3}):
            for k in sorted({0, 1, d - 2}):
                check_laguerre(d, n, k)
                count += 1
    print(f"PASS: rotation constants, cubic thresholds, {count} Laguerre samples")
