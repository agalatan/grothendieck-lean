#!/usr/bin/env python3
"""Exact arithmetic for HARMONIC_ASCENT.md. Agent-ID: codex-15dd, #1109."""

from fractions import Fraction as Q
from math import comb, factorial, prod


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def rising(a, j):
    return prod((a + i for i in range(j)), start=Q(1))


def falling(a, j):
    return rising(a - j + 1, j)


def exp_minus_upper(x):
    return 1 / sum(x**j / factorial(j) for j in range(10))


def constants():
    # Machin's identity, with alternating series for both arctangents.
    pi_lower = Q(157, 50)
    check(pi_lower < 16*(Q(1, 5) - Q(1, 375)) - Q(4, 239), "pi")
    b = Q(2, 5) * (1 - exp_minus_upper(Q(5, 4)))**2
    for C, factor in ((Q(4, 5), 1), (Q(16, 15), pi_lower/2)):
        A = 1 / (4*C*C)
        # n <= C(d-1)(d-2), d >= 5. Check endpoints of the affine
        # inequalities for n+2d-3, n+2 and n+d, and the quadratic remainder.
        check(5*C/2 >= 2 and 3 >= 2*C and 3*C >= 2 and 2*C >= 1,
              ("dimension estimates", C))
        check(9**2 < 4*48 and 9*A <= 4, ("two terms", C))
        margin = Q("0.015") if factor == 1 else Q("0.0055")
        check((1 + margin)*exp_minus_upper(1/C) < factor*b*(1 + A/2)**2,
              ("cutoff margin", C))


def sample(d, n):
    N, delta, p = Q(n, 2), Q(d, 2), d // 2
    a = d - p - Q(1, 2)
    # Coefficients of T^j z^(d-2j), T=|x|^2/2.
    u = [(-1)**j * factorial(d) / (2**j * factorial(j) * rising(N, j)
                                    * factorial(d-2*j)) for j in range(p+1)]
    check(all(2*(j+1)*(N+j)*u[j+1] + (d-2*j)*(d-2*j-1)*u[j] == 0
              for j in range(p)), ("harmonicity", d, n))

    def integral(shape):
        # Integrate U^2 directly under independent gamma and Gaussian laws.
        v = [rising(shape, j) * prod(range(1, 2*(d-j), 2)) for j in range(d+1)]
        return sum(x*y*v[i+j] for i, x in enumerate(u) for j, y in enumerate(u))

    weights = [factorial(d) / (4**j * rising(N, j) * factorial(j)
                                * factorial(d-2*j)) for j in range(p+1)]
    total = sum(weights)
    check(total == rising(N+a, p)/rising(N, p), ("Vandermonde", d, n))
    norm = integral(N)
    check(norm == factorial(d)*total, ("norm", d, n))
    terms = []
    for k in range(p+1):
        moment = sum(comb(j, k)*w for j, w in enumerate(weights)) / total
        check(moment == comb(p, k)*falling(a, k)/falling(N+d-Q(3, 2), k),
              ("factorial moment", d, n, k))
        terms.append(moment*falling(delta-1, k)*rising(delta, k)
                     / (factorial(k)*rising(N, k)))
    check(sum(terms) == integral(N-delta)/norm and min(terms) >= 0,
          ("tilted norm", d, n))
    if d >= 5:
        check(terms[1] == Q(d*d*(d-1)*(d-2), 4*n*(n+2*d-3))
              and terms[2]/terms[1] == Q((d-2)*(d-3)*(d-4)*(d+2),
                                         16*(n+2)*(n+2*d-5)), ("first terms", d, n))


if __name__ == "__main__":
    constants()
    count = 0
    for d in range(2, 21):
        for n in sorted({*range(d+1, d+8), d*d, d**3}):
            sample(d, n)
            count += 1
    print(f"PASS: both cutoffs, {count} harmonic and tilted norm samples")
