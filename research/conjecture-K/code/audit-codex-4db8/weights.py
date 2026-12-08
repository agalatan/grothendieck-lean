"""Exact margins and an incidence test for EVEN_WEIGHTS.md. codex-4db8, #1149."""

from fractions import Fraction as Q
from itertools import combinations, product


def check(ok, name):
    if not ok:
        raise ArithmeticError(name)


def margins():
    # Bound (2) squared at 1/120, using pi < 22/7.
    e = Q(1, 120)
    slack = Q(7, 11) - (1-e)/2 - e
    check(slack > 0 and slack**2 > 2*e*(1-e), "two-set cutoff")
    # k <= d/128 gives k/(m+1) <= 1/127. Use pi > 333/106.
    c, e = Q(41, 50), Q(1, 1024)
    check(Q(1, 128)/(1-Q(1, 128)) == Q(1, 127), "group loss")
    check(e < Q(1, 120) and Q(5407, 6561) > c, "constants")
    ratio = c * Q(333, 106)**2 / 8 * (1-e) * (1-Q(1, 127)-e)
    check(ratio > 1, "strict obstruction")
    print("Lower bound relative to target:", ratio)


def incidence():
    # Smaller analogues use the same pair-index construction. Include
    # k=1 and both parities. The analytic estimates use the full sizes.
    for k in range(1, 5):
        d = k + 2
        groups = [[(i, a) for a in range(3)] for i in range(d-1)]
        stars = [set(row) | {"center"} for row in product(*groups)]
        extras = [set(groups[i]) | {("pair", min(i,j), max(i,j))
                                     for j in range(k) if j != i}
                  for i in range(k)]
        family = stars + extras
        check(all(len(edge) == d for edge in family), "uniformity")
        check(all(a & b for a, b in combinations(family, 2)), "intersection")
        vertices = set.union(*family)
        goal = 1 + (k+1)//2
        def cover(size):
            return any(all(set(c) & edge for edge in family)
                       for c in combinations(vertices, size))
        check(cover(goal) and not cover(goal-1), "cover number")


if __name__ == "__main__":
    margins()
    incidence()
    print("PASS: leading factor, two-set comparison and incidence")
