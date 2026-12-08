#!/usr/bin/env python3
"""Exact samples for the harmonic deficit. Agent-ID: codex-15dd, #1116."""

from fractions import Fraction as Q
from itertools import combinations_with_replacement
from math import comb, factorial, prod


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def abs_integral(k):
    # E[|Z| He_{2k}(Z)] / E|Z| via monomials, E|Z|^{2r+1}/E|Z|=2^r r!.
    return sum((-1)**i * Q(factorial(2*k), 2**i * factorial(i) * factorial(2*k-2*i))
               * 2**(k-i) * factorial(k-i) for i in range(k+1))


def fourier():
    # Powers of eta=s^(1/4) for kappa_3, kappa_4,..., kappa_7.
    cost = {3: 2, 4: 4, 5: 5, 6: 6, 7: 7}
    terms = {}
    for length in range(1, 5):
        for js in combinations_with_replacement(cost, length):
            if sum(js) % 2 or sum(cost[j] for j in js) >= 8:
                continue
            k = sum(js) // 2
            integral = (-1)**k * prod(range(1, 2*k-2, 2))
            check(integral == -abs_integral(k), ("Fourier/Hermite", js))
            terms[js] = Q(integral, prod(factorial(j) for j in js)
                          * prod(factorial(js.count(j)) for j in set(js)))
    check(terms == {(4,): Q(1, 24), (3, 3): -Q(1, 24), (6,): -Q(1, 240),
                    (3, 5): Q(1, 48)}, terms)
    check(17*Q(1, 8) >= 2 and 2-7*Q(1, 8) >= 0, "tail and cutoff powers")
    print("PASS: all four Fourier terms through order below s^2")


def radial():
    count = 0
    for n in range(2, 65):
        for d in range(2, 21):
            p = [1]
            for j in range(2*d):
                p.append(p[-1] * (n + 2*j))
            # Independently integrate the derivative of R^(2d)/P_d.
            lower = 3 * (Q(p[2*d], p[d]**2)-1-Q(2*d*p[2*d-1], p[d]**2))
            check(lower == 3*(Q(p[2*d-1], p[d]*p[d-1])-1), ("radial", n, d))
            check(lower*n >= 6*d*(d-1), ("quadratic mode", n, d))
            dim = comb(n+d-1, d) - comb(n+d-3, d-2)
            average = 3*Q(dim, dim+2)*Q(p[2*d], p[d]**2)-3
            check(average >= lower, ("random harmonic", n, d))
            check(Q(p[2*d], p[d]**2) ==
                  prod(1 + Q(2*d, n+2*j) for j in range(d)), ("product", n, d))
            if d == 2:
                check(lower*n == 12, ("traceless quadratic", n))
            if (n, d) == (26, 3):
                check(n*lower == Q(270, 7), "Cartan")
            count += 1
    print(f"PASS: {count} harmonic radial bounds and random-vector comparisons")


if __name__ == "__main__":
    fourier()
    radial()
