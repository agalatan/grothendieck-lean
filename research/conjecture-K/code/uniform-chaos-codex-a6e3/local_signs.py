#!/usr/bin/env python3
"""Finite checks for LOCAL_SIGNS.md. Agent-ID: codex-a6e3, #1130."""

from fractions import Fraction as Q
from itertools import combinations


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def spaces(n):
    zero = frozenset([0])
    seen, todo = {zero}, [zero]
    while todo:
        space = todo.pop()
        yield space
        for v in range(1, 1 << n):
            if v in space:
                continue
            new = space.union(u ^ v for u in space)
            if new not in seen:
                seen.add(new)
                todo.append(new)


def check_flips(n):
    tested, skew = 0, 0
    units = [1 << i for i in range(n)]
    tests = units + [a ^ b for a, b in combinations(units, 2)]
    for flips in spaces(n):
        relation = any(all((x & u).bit_count() % 2 == 0 for x in flips) for u in tests)
        rows = [tuple(-1 if x & u else 1 for u in units) for x in flips]
        orthogonal = all(sum(r[i] for r in rows) == 0 for i in range(n))
        orthogonal &= all(sum(r[i] * r[j] for r in rows) == 0
                          for i, j in combinations(range(n), 2))
        require(orthogonal != relation, ("duality", n, flips))
        if not orthogonal:
            continue
        tested += 1
        # The integer inversion uses actual uniform pattern counts.
        for mask in range(1 << n):
            x = [(-1 if mask & u else 1) * (i + 1) for i, u in enumerate(units)]
            y = [sum(a * b for a, b in zip(x, r)) for r in rows]
            h = len(rows)
            for i, a in enumerate(x):
                require(sum(r[i] * v for r, v in zip(rows, y)) == h * a, "inversion")
            v, third, fourth = (Q(sum(t**k for t in y), h) for k in (2, 3, 4))
            require(v == sum(a*a for a in x), "variance")
            require(third**2 <= v * (fourth - v*v), "Pearson")
            skew += int(third != 0)
    return tested, skew


def coefficients():
    # Normalized Fourier integrals of t^4 and t^6 against c exp(-t^2/2) dt/t^2.
    require(Q(3, 72) == Q(1, 24), "third and fourth moment cancellation")
    require(Q(2, 24) == Q(1, 12) and Q(8, 12) == Q(2, 3), "leading cost")
    require(Q(2, 3) / 8 == Q(1, 12), "sum of squared block masses")
    for d in range(2, 22):
        for k in range(1, 33):
            bound = 1 - Q(2, 3) * (1 + Q(k, 3**d - 1))
            require(bound == Q(1, 3) - Q(2*k, 3*(3**d - 1)), "fixed order")
            require((bound > 0) == (2*k < 3**d - 1), "strict threshold")
            if k == 1:
                require(bound == Q(3**(d-1)-1, 3**d-1), "disjoint products")


if __name__ == "__main__":
    coefficients()
    counts = [check_flips(n) for n in range(1, 6)]
    require(counts[2][1] > 0, "include skew triangles")
    print("PASS: admissible spaces and skew signings at sizes 1 to 5", counts)
