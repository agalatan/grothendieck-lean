"""Exact examples for DERIVATIVE_DEFECT.md, #1149, Agent-ID: codex-4db8.

Run from the root with python3 -IB -O research/conjecture-K/code/audit-codex-4db8/defect.py
Two independent calculations use monomial differentiation and Hermite projections.
All polynomial coefficients are rational. No external dependencies.
"""

from collections import defaultdict
from fractions import Fraction as Q
from functools import lru_cache
from math import comb, factorial as fac, prod


def check(ok, *data):
    if not ok:
        raise ArithmeticError(data)


# Sparse bivariate polynomials in the ordinary monomial basis.
def add(*polys):
    out = defaultdict(int)
    for poly in polys:
        for index, c in poly.items():
            out[index] += c
    return {i: c for i, c in out.items() if c}


def scale(c, poly):
    return {i: c * a for i, a in poly.items() if c * a}


def mul(p, q):
    out = defaultdict(int)
    for (i, j), a in p.items():
        for (u, v), b in q.items():
            out[i + u, j + v] += a * b
    return {i: c for i, c in out.items() if c}


def sq(p):
    return mul(p, p)


def diff(p, a, b):
    return {(i - a, j - b): c * comb(i, a) * fac(a) * comb(j, b) * fac(b)
            for (i, j), c in p.items() if i >= a and j >= b}


def grad(p):
    return diff(p, 1, 0), diff(p, 0, 1)


def at(p, x, y):
    return sum(c * x**i * y**j for (i, j), c in p.items())


@lru_cache(None)
def gaussian(n):
    return 0 if n % 2 else prod(range(1, n, 2))


def mean(p):
    return sum(c * gaussian(i) * gaussian(j) for (i, j), c in p.items())


def hermite(n):
    return {n - 2*i: (-1)**i * fac(n) // (2**i * fac(i) * fac(n - 2*i))
            for i in range(n // 2 + 1)}


def basis(i, j):
    return {(a, b): x * y for a, x in hermite(i).items() for b, y in hermite(j).items()}


def mode(p2, m, variance):
    # Squared L² norm of the order 2m projection of P² / E[P²].
    return sum(Q(mean(mul(p2, basis(i, 2*m - i)))**2, fac(i) * fac(2*m - i))
               for i in range(2*m + 1)) / variance**2


def energy(p, r, norm):
    # Repeated symmetric entries indexed by the number of x derivatives.
    rows = [diff(p, i, r - i) for i in range(r + 1)]
    weights = [comb(r, i) for i in range(r + 1)]
    val = add(*(scale(Q(w, norm), sq(row)) for w, row in zip(weights, rows)))
    return val, rows, weights


def minors(rows, weights, norm, k):
    # Sum Lagrange squares directly, including both derivative directions.
    pieces = []
    for dx, dy in [(1, 0), (0, 1)]:
        derivatives = [diff(row, dx, dy) for row in rows]
        for j, b in enumerate(rows):
            for i, a in enumerate(rows[:j]):
                det = add(mul(a, derivatives[j]), scale(-1, mul(b, derivatives[i])))
                pieces.append(scale(Q(weights[i] * weights[j], k * norm**2), sq(det)))
    return add(*pieces)


def directional(p, d, variance, tau, point):
    # v = grad P. Divide by the variance to use v = grad F.
    v = [at(f, *point) for f in grad(p)]
    t = [at(f, *point) for f in tau]
    g = [[at(f, *point) for f in grad(u)] for u in tau]
    for r in range(1, d):
        norm = variance * fac(d) // fac(d - r)
        a = [at(diff(p, i, r - i), *point) for i in range(r + 1)]
        av = sum(comb(r-1, i) * (v[0]*a[i+1] + v[1]*a[i])**2 for i in range(r))
        # Explicit symmetrization over the r+1 positions of v.
        padded = [0, *a, 0]
        sym = sum(comb(r+1, i) * Q(i * v[0] * padded[i] +
                                   (r+1-i) * v[1] * padded[i+1], r+1)**2
                  for i in range(r+2))
        check((r+1)*sym == sum(x*x for x in v)*norm*t[r] + r*av, r, point)
        lhs = Q(sum(x*y for x, y in zip(v, g[r]))**2, variance)
        improved = 4*(d-r)*t[r+1]*sym / (variance * norm)
        old = 4*d*(d-r)*t[1]*t[r]*t[r+1]
        check(lhs <= improved <= old, r, point, lhs, improved, old)
        if r == 2:
            gain = Q(8*d*(d-2), 3)*t[3]*(t[1]*t[2] - Q(sum(x*x for x in g[1]), 4*(d-1)))
            check(old - improved == gain, d, point)
            result = lhs, improved, old
    return result


def example(d, p, point, rank_one=False):
    p2 = sq(p)
    variance = mean(p2)
    check(variance > 0, d)
    modes = [mode(p2, m, variance) for m in range(d + 1)]
    norms = [variance * fac(d) // fac(d-r) for r in range(d + 1)]
    data = [energy(p, r, norm) for r, norm in enumerate(norms)]
    tau = [row[0] for row in data]
    check(tau[-1] == {(0, 0): 1}, d)
    for r, (u, rows, weights) in enumerate(data[:-1]):
        k = d-r
        v = tau[r+1]
        delta = minors(rows, weights, norms[r], k)
        check(delta == add(mul(u, v), scale(Q(-1, 4*k), add(*map(sq, grad(u))))), d, r)
        check((not delta) == (r == 0 or rank_one), d, r, "zero defect")
        adj = sum((1 - Q(3*m, 2*k)) * Q(comb(k, m), comb(d, m))**2 * modes[m]
                  for m in range(1, k+1))
        check(mean(delta) == 1 + adj, d, r, mean(delta), adj)
        power = {(0, 0): 1}
        for q in (2, 3, 4):
            mixed = mul(power, u)
            check(mean(mul(mixed, u)) == (2*q-1)*mean(mul(mixed, v))
                  - 2*(q-1)*mean(mul(power, delta)), d, r, q)
            power = mixed
    values = directional(p, d, variance, tau, point)
    print(f"d={d}, point={point}, squared derivative / improved / original:",
          *(str(x) for x in values))
    return values, modes


def main():
    cubic, _ = example(3, basis(1, 2), (1, 0))
    check(cubic[0] == cubic[1] > 0 and cubic[2] == 3*cubic[1], cubic)
    quartic, modes = example(4, add(basis(4, 0), basis(0, 4)), (2, 2))
    check(quartic == (192, 256, 384) and modes[1:3] == [16, 108], quartic, modes)
    check(1 + modes[1]/16 - modes[2]/72 == Q(1, 2), modes)
    example(5, add(basis(5, 0), scale(-2, basis(3, 2)), basis(1, 4)), (1, 2))
    example(6, basis(6, 0), (2, 1), rank_one=True)
    for d, expected in [(4, (72, Q(9, 2))), (5, (200, 8))]:
        c = 2*comb(d, 2)**2
        check((c, Q(c, d*d)) == expected, d, c)
    print("All exact checks passed.")


if __name__ == "__main__":
    main()
