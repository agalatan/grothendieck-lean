#!/usr/bin/env python3
"""Exact finite tests for the Janson rank reduction. Agent-ID: codex-15dd, #1088, #1094.

From the repository root run
python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/check.py

These are checks of identities on finite examples, not bounds on all inputs.
"""

from collections import Counter
from fractions import Fraction as Q
from functools import cache
from itertools import permutations, product
from math import comb, factorial, perm, prod


def check(actual, expected, label):
    if actual != expected:
        raise ArithmeticError(f"{label}: got {actual}, expected {expected}")


WEIGHTS = (1, 1, 2, 3)
D = 6


def degree(a):
    return sum(i * w for i, w in zip(a, WEIGHTS))


def add(a, b):
    return tuple(i + j for i, j in zip(a, b))


def sub(a, b):
    return tuple(i - j for i, j in zip(a, b))


@cache
def choose(a, r):
    return prod(comb(i, j) for i, j in zip(a, r))


@cache
def parts(a):
    return tuple(product(*(range(i + 1) for i in a)))


@cache
def basis(j):
    if j < 0:
        return ()
    return tuple(a for a in parts(tuple(j // w for w in WEIGHTS)) if degree(a) == j)


# Conjugate every grade matrix and kernel by diag(sqrt(a!)), with a! the
# product of coordinate factorials. The spectator factor becomes C(p,r)
# and the four-binomial composition factor becomes C(p,r) C(s+c,c).
# A label (a,b,h) is a formal variable for the kernel at shift h.
@cache
def lift(p, q, h, inverse=False):
    terms = {}
    common = tuple(min(i, j) for i, j in zip(p, q))
    for r in parts(common):
        sign = (-1) ** sum(r) if inverse else 1
        terms[sub(p, r), sub(q, r), h + sum(r)] = sign * choose(p, r)
    return terms


@cache
def compose(p, q, h):
    coefficients = Counter()
    for r, s in product(parts(p), parts(q)):
        for c in basis(degree(p) - degree(r) - degree(s)):
            left = sub(p, r), add(s, c), h + sum(r)
            right = add(r, c), sub(q, s), h + sum(s)
            coefficients[left, right] += choose(p, r) * choose(add(s, c), c)
    return coefficients


def spectators():
    # Compare every coefficient for two independent, nonsymmetric inputs.
    entries = 0
    for j in range(D + 1):
        for h, p, q in product(range(D - j + 1), basis(j), basis(j)):
            for inverse in (False, True):
                result = Counter()
                for key, x in lift(p, q, h, inverse).items():
                    for label, y in lift(*key, not inverse).items():
                        result[label] += x * y
                check(dict((k, v) for k, v in result.items() if v),
                      {(p, q, h): 1}, ("inversion", p, q, h, inverse))

            direct = Counter()
            for middle in basis(j):
                for left, x in lift(p, middle, h).items():
                    for right, y in lift(middle, q, h).items():
                        direct[left, right] += x * y
            expanded = Counter()
            for key, x in lift(p, q, h).items():
                for label, y in compose(*key).items():
                    expanded[label] += x * y
            check(expanded, direct, ("composition", p, q, h))
            entries += 1
    print(f"PASS composition and both inverses: {entries} entries, "
          f"weights {WEIGHTS}, grade + shift <= {D}")


def solve(block, h, operator, residual):
    """Solve D_{j,h} X = residual by exact row reduction at a positive shift."""
    n = len(block)
    rows = [[data[p, q, h] for data in (operator, residual) for q in block] for p in block]
    for i in range(n):
        pivot = rows[i][i]  # Positive principal minors by diagonal similarity.
        if pivot <= 0:
            raise ArithmeticError(("nonpositive pivot", h, i, pivot))
        rows[i] = [x / pivot for x in rows[i]]
        for k in range(n):
            if k != i:
                factor = rows[k][i]
                rows[k] = [x - factor * y for x, y in zip(rows[k], rows[i])]
    return {(p, q, h): rows[i][n + j] for i, p in enumerate(block)
            for j, q in enumerate(block)}


def elimination(xi):
    # A signed conjugate of a connected graph Laplacian, multiplied on the
    # left by diag(p!), is singular and symmetric before factorial rescaling.
    # Test all shifts up to D-j, including the last allowed boundary.
    operator, residual, left = {}, {}, {}
    for j in range(D):
        block = basis(j)
        for i, p in enumerate(block):
            fac = prod(map(factorial, p))
            left[p] = Q((-1) ** i, fac)
            edges = [0 if i == k else 1 + (i + k + i * k) % 7 for k in range(len(block))]
            for k, q in enumerate(block):
                entry = fac * (sum(edges) if i == k else -edges[k] * (-1) ** (i + k))
                for h in range(D - j + 1):
                    operator[p, q, h] = entry + xi * h * (i == k)
                    residual[p, q, h] = Q(i == k)
        for q in block:
            check(sum(left[p] * operator[p, q, 0] for p in block), 0, ("null", j, q))

    for ell in range(D - 1):
        correction = {}
        for h in range(1, D - ell + 1):
            correction.update(solve(basis(ell), h, operator, residual))
        lifted = {key: sum(c * correction.get(label, 0) for label, c in lift(*key).items())
                  for key in residual}
        for p, q, h in residual:
            j = degree(p)
            residual[p, q, h] -= sum(operator[p, a, h] * lifted[a, q, h] for a in basis(j))
            if h and j <= ell:
                check(residual[p, q, h], 0, ("cancellation", xi, ell, p, q, h))

    for j in range(D):
        for p, q in product(basis(j), repeat=2):
            kernel = sum(c * residual[key] for key, c in lift(p, q, 0, True).items())
            check(kernel, residual[p, q, 0], ("unshifted kernel", j, p, q))
        for q in basis(j):
            check(sum(left[p] * residual[p, q, 0] for p in basis(j)), left[q],
                  ("left null vector", j, q))
    print(f"PASS shifted elimination, kernel recovery and left null vectors: xi={xi}, "
          f"grade < {D}, grade + shift <= {D}")


def gaussian_pair(a, b):
    """E[a(Y)b(Y)] using monomial coefficients and independent standard normals."""
    total = 0
    for p, x in a.items():
        for q, y in b.items():
            exponents = add(p, q)
            if all(e % 2 == 0 for e in exponents):
                total += x * y * prod(prod(range(1, e, 2)) for e in exponents)
    return total


def distinct(c, k):
    """Ordered distinct-index sum before division by sqrt(k! N^k)."""
    result = Counter()
    for indices in permutations(range(len(c)), k):
        a = tuple(int(i in indices) for i in range(len(c)))
        result[a] += prod(c[i] for i in indices)
    return result


def conditional_moments(c):
    # T_k = ||c||^k He_k(c.Y / ||c||), so no square roots are needed.
    n = len(c)
    norm_sq = sum(x * x for x in c)
    hermites = [{(0,) * n: 1}]
    for k in range(n):
        poly = Counter()
        for a, x in hermites[k].items():
            for i, y in enumerate(c):
                b = a[:i] + (a[i] + 1,) + a[i + 1:]
                poly[b] += x * y
        if k:
            for a, x in hermites[k - 1].items():
                poly[a] -= k * norm_sq * x
        hermites.append(poly)

    sums = [distinct(c, k) for k in range(n + 1)]
    for k, ell in product(range(n + 1), repeat=2):
        expected = 0
        if k == ell:
            expected = factorial(k) * sum(
                prod(c[i] ** 2 for i in indices) for indices in permutations(range(n), k))
        check(gaussian_pair(sums[k], sums[ell]), expected, ("norm", c, k, ell))
        check(gaussian_pair(sums[k], hermites[ell]), expected, ("overlap", c, k, ell))


def coupling():
    for c in [(1, 2), (-2, 0, 3), (3, -1, 2, 5), (1, 2, -3, 4, -5)]:
        conditional_moments(c)

    # C_i is a normalized determinant. Integrate the ordered sum
    # S_k = N^(-k) sum_distinct prod C_i^2, and S_k (V-1) for V=mean C_i^2.
    for n, w in product(range(2, 7), range(1, 5)):
        fourth = prod(Q(j + 2, j) for j in range(1, w))
        check(fourth, w * (w + 1) // 2, ("determinant", w))
        for k in range(n + 1):
            tuples = list(permutations(range(n), k))
            tilted = sum((fourth if i in indices else 1)
                         for indices in tuples for i in range(n))
            a = Q(perm(n, k), n ** k)
            check(Q(len(tuples), n ** k), a, ("mass", n, w, k))
            check(Q(tilted, n ** (k + 1)) - a, a * k * (fourth - 1) / n,
                  ("tilted moment", n, w, k))

    # Check the final L² estimate from the joint tangent minorant on
    # multiindices with repeated coordinates and nontrivial product weights.
    for d, n in product(range(1, D + 1), (6, 32, 4096, 10**6)):
        for a in basis(d):
            mass = prod(Q(perm(n, k), n ** k) for k in a)
            correction = sum(k * k * (w * (w + 1) // 2 - 1) for k, w in zip(a, WEIGHTS))
            lower = mass * (1 - Q(correction, 2 * n))
            check(1 + mass - 2 * lower <= Q(d * d, n), True,
                  ("L2 bound", a, n))
            # For the regression estimate the weight-one variables stay unchanged.
            replaced = prod(Q(perm(n, k), n ** k) for k, w in zip(a, WEIGHTS) if w > 1)
            overlap = replaced * (1 - Q(correction, 2 * n))
            check(1 - overlap <= Q(d * d, 2 * n), True, ("regression bound", a, n))
    print("PASS distinct-index norms, conditional overlaps, tilted moments, regression and L2")


if __name__ == "__main__":
    spectators()
    for shift in (Q(2, 7), Q(3, 5)):
        elimination(shift)
    coupling()
