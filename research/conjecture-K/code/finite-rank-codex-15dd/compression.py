#!/usr/bin/env python3
"""Exact finite samples for harmonic compression. Agent-ID: codex-15dd, #1094.

Run python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/compression.py
from the repository root. The logarithm estimates and the dimension-free
comparison are paper arguments. Here we test their rational arithmetic.
"""

from fractions import Fraction as Q
from math import comb, factorial, prod


def check(actual, expected, label):
    if actual != expected:
        raise ArithmeticError(f"{label}: got {actual}, expected {expected}")


def df(n):
    return prod(range(n, 0, -2))


def moment(m, j):
    # E chi_m^j, omitting sqrt(pi/2) for m even and j odd, sqrt(2/pi)
    # for m odd and j odd. The omitted factors cancel in all comparisons.
    return Q(df(m + j - 2), df(m - 2))


def radial(m, j):
    return moment(m, j) ** 2 / moment(m, 2 * j)


def radial_cost(m, d):
    # log(1+x) <= x for both factors of each inverse step.
    cost = Q(d % 2, 2 * m - 1)
    for j in range(d % 2, d, 2):
        a, b = Q(j, m + j), Q(j + 2, m + j)
        check(radial(m, j) / radial(m, j + 2), (1 + a) * (1 + b),
              ("radial step", m, j))
        cost += a + b
    check(cost <= Q(d * d, 2 * (m - 1)), True, ("radial cost", m, d))
    return cost


def real(m, d):
    tag = ("real", m, d)
    dim = comb(m + d - 1, d) - comb(m + d - 3, d - 2)
    trace = prod(Q(m - 1 + i, m + 2 * i) for i in range(d - 1))
    check(factorial(d) * dim / moment(m, 2 * d), trace, tag)
    cost = sum(Q(i + 1, m - 1 + i) for i in range(d - 1))
    loss = Q(d * (2 * d - 1), 4)
    check((radial_cost(m, d) + cost) / 2 <= loss / (m - 1), True, tag)
    if d == 2:
        alpha2 = radial(m, d) * trace
        check(alpha2, Q(m - 1, m + 2), tag)
        check(alpha2 - (1 - loss / m) ** 2, Q(15 * m - 18, 4 * m**2 * (m + 2)), tag)
        check(0 <= 1 - loss / m and (1 - loss / m) ** 2 < alpha2, True, tag)
    elif m > loss:
        # Jensen's lower bound on -log(1-x) is x/(1-x/2).
        x = loss / m
        check(loss / (m - 1) <= x / (1 - x / 2), True, tag)


def complex_case(m, p, q):
    d = p + q
    tag = ("complex", m, p, q)
    dim = comb(m + p - 1, p) * comb(m + q - 1, q)
    if p and q:
        dim -= comb(m + p - 2, p - 1) * comb(m + q - 2, q - 1)
    trace = prod(Q(m - 1 + i, m + q - 1 + i) for i in range(p))
    check(Q(factorial(p) * factorial(q) * dim, prod(range(m, m + d))), trace, tag)
    cost = sum(Q(q, m - 1 + i) for i in range(p))
    loss = Q(d * d, 8) + Q(p * q, 2)
    check((radial_cost(2 * m, d) + cost) / 2 <= loss / (m - 1), True, tag)
    if (p, q) == (2, 1):
        check(dim, m * (m - 1) * (m + 2) // 2, tag)
        check(trace, Q(m - 1, m + 1), tag)
        check(loss, Q(17, 8), tag)
        check(radial(2 * m, 3) * trace / moment(2 * m, 1)**2,
              Q((2 * m + 1)**2 * (m - 1), 8 * m * (m + 1)**2 * (m + 2)), tag)


def powers(m, degree):
    if m == 1:
        yield (degree,)
    else:
        for i in range(degree + 1):
            for rest in powers(m - 1, degree - i):
                yield (i,) + rest


def sphere(a):
    if any(i % 2 for i in a):
        return Q(0)
    return Q(prod(df(i - 1) for i in a), prod(range(len(a), len(a) + sum(a), 2)))


def pairing(poly):
    # Compare every coefficient in u of E_v H(v)(u.v)^k on the unit
    # sphere with the claimed multiple of H(u)|u|^(k-d).
    first = next(iter(poly))
    m, d = len(first), sum(first)
    lap = {}
    for a, c in poly.items():
        check((len(a), sum(a)), (m, d), ("homogeneity", a))
        for i, t in enumerate(a):
            if t >= 2:
                b = a[:i] + (t - 2,) + a[i + 1:]
                lap[b] = lap.get(b, 0) + c * t * (t - 1)
    check(bool(lap) and not any(lap.values()), True, ("harmonic", poly))

    count = 0
    for k in range(3 * d + 1):
        rhs = {}
        if k >= d and (k - d) % 2 == 0:
            r = (k - d) // 2
            factor = Q(factorial(k), 2**r * factorial(r)) / moment(m, 2 * d + 2 * r)
            for a, c in poly.items():
                for e in powers(m, r):
                    b = tuple(i + 2 * j for i, j in zip(a, e))
                    rhs[b] = rhs.get(b, 0) + factor * c * factorial(r) / prod(map(factorial, e))
        for b in powers(m, k):
            lhs = sum(c * sphere(tuple(i + j for i, j in zip(a, b))) for a, c in poly.items())
            lhs *= Q(factorial(k), prod(map(factorial, b)))
            check(lhs, rhs.get(b, 0), ("pairing", poly, k, b))
            count += 1
    return count


def main():
    for m in range(2, 65):
        ratio = (moment(m + 2, 1) / moment(m, 1))**2
        check(ratio, Q((m + 1)**2, m**2), ("chi step", m))
        check(ratio * Q(2 * m - 1, 2 * m + 3), 1 - Q(1, m**2 * (2 * m + 3)),
              ("normalized chi step", m))
        for d in range(2, 13):
            real(m, d)
            for p in range(d + 1):
                complex_case(m, p, d - p)
    print("PASS real and complex factors and loss arithmetic, m=2..64, d=2..12, all p+q=d")
    examples = [
        {(2, 0): 1, (0, 2): -1},
        {(3, 0, 0): 2, (1, 2, 0): -3, (1, 0, 2): -3},
        {(4, 0, 0): 1, (2, 2, 0): -6, (0, 4, 0): 1},
        {(3, 0, 1, 1): 1, (1, 2, 1, 1): -3},
    ]
    n = sum(map(pairing, examples))
    print(f"PASS {n} spherical pairing coefficients, harmonic degrees 2..5, k=0..3d")


if __name__ == "__main__":
    main()
