#!/usr/bin/env python3
"""Exact tests for SIGN_BAND.md. Agent-ID: codex-15dd, #1116."""

from fractions import Fraction as Q
from math import comb, factorial, prod


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def derivative(p):
    return [i * v for i, v in enumerate(p) if i]


def raise_order(p):
    # Gaussian adjoint x - d/dx, in ascending powers.
    return [a - b for a, b in zip([0] + p, derivative(p) + [0, 0])]


def mul(p, q):
    out = [0] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            out[i+j] += a*b
    return out


def mean(p):
    return sum(c * prod(range(1, k, 2)) for k, c in enumerate(p) if not k % 2)


def divergence(d, j):
    lhs = raise_order(mul(he[d], derivative(he[j])))
    rhs = [0] * len(lhs)
    norm = Q(0)
    for r in range(j):
        a = (j-r) * factorial(r) * comb(d, r) * comb(j, r)
        for i, b in enumerate(he[d+j-2*r]):
            rhs[i] += a*b
        norm += Q(j-r, j)**2 * comb(d, r) * comb(j, r) * comb(d+j-2*r, d-r)
    check(lhs == rhs, ("divergence", d, j))
    check(mean(mul(lhs, lhs)) == j*j*factorial(d)*factorial(j)*norm,
          ("sharp norm", d, j))
    if j == 2:
        check(norm == comb(d+2, 2) + Q(d*d, 2), ("two levels", d))


def weight(d, h, k):
    return Q(comb(h, k), comb(d, k))


def modes(d):
    # All univariate contractions have squared norm one at unit variance.
    a = [comb(d, k)**2 * comb(2*k, k) for k in range(d+1)]
    sq = mul(he[d], he[d])
    s = Q(mean(mul(sq, sq)), factorial(d)**2) - 3
    check(s == 3*sum(Q(d-k, d)*a[k] for k in range(1, d)), ("cumulant", d))
    h = d // 2
    B = sum(weight(d, h, k)*a[k] for k in range(1, h+1))
    C = max(comb(2*d-2*k, d-k)/weight(d, h, k) for k in range(1, h+1))
    check(B >= sum(comb(h, k)*comb(d, k) for k in range(1, h+1)) and s <= 3*C*B,
          ("paired modes", d))
    for l in {h, (d-1)//2}:
        for k in range(1, l+1):
            check(weight(d, l, k)*9**k <= Q(9**d, 8**(d-l)*comb(d, l)),
                  ("binomial bound", d, l, k))


if __name__ == "__main__":
    he = [[1]]
    for _ in range(48):
        he.append(raise_order(he[-1]))
    count = 0
    for d in range(2, 25):
        modes(d)
        for j in range(2, d+1, 2):
            divergence(d, j)
            count += 1
    print(f"PASS: {count} divergence and sharp norm tests, cumulants and weights d=2..24")
