#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = []
# ///
"""Exact finite checks for the weighted matching proof. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from functools import lru_cache
from itertools import combinations
from math import comb, factorial


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def matchings(vertices):
    if not vertices:
        yield ()
        return
    a, *others = vertices
    for b in others:
        for rest in matchings([v for v in others if v != b]):
            yield ((a, b),) + rest


@lru_cache(maxsize=None)
def external(a, b, c):
    """External multiplicity sum with one required missing edge."""
    e = a+b-c
    if not 0 <= e <= 2*min(a, b):
        return Q(0)
    count = 0
    for z in range(min(e, a, b)+1):
        chosen = comb(a, z)*comb(a, e-z)
        first = comb(b, z)*factorial(z)
        rest = comb(2*b-z, e-z)*factorial(e-z)
        count += chosen*first*rest
    return Q(count*factorial(2*c), factorial(a)*factorial(b)*factorial(c))


def finite_orders():
    for a, b, count in [(1, 2, 6), (1, 3, 30), (2, 3, 12)]:
        check(external(a, b, b-a) == count, "saturated external edge count")
    # A+B sqrt(D) < sqrt(L) by two exact squared comparisons.
    for d in range(5, 53):
        limit = (3**9 * 5**5)**d
        total = Q(0)
        for a in range(1, d):
            for b in range(a, d):
                # Both endpoints are feasible, including e=2a for a<b.
                indices = range(max(1, b-a), min(a+b+1, d))
                expected = [c for c in range(1, d) if 0 <= a+b-c <= 2*min(a, b)]
                check(list(indices) == expected, f"external range {d}, {a}, {b}")
                for c in indices:
                    if (3**(a+b)*5**c)**6 > limit:
                        break
                    total += (1 if a == b else 2)*external(a, b, c)**2
        low = Q(27*9**d, 64*d)
        high_sq = Q(27, 16)**2 * total
        cap = max(Q(36, 484**d), Q(11, 395**d))
        margin = 1/(49*cap) - low**2 - high_sq
        check(margin > 0 and margin**2 > 4*low**2*high_sq, f"finite order {d}")
    check(484**53 > 1296*36*395**53, "infinite range")
    print("PASS: 5..52 by exact external counts, then all d >= 53 by comparison")


def main():
    edges = list(combinations(range(6), 2))
    match = list(matchings(range(6)))
    check(len(match) == 15 and len(edges) == 15, "pair counts")
    missing = [(0, 1), (2, 3), (4, 5)]
    for count, size in enumerate((12, 10, 8), 1):
        allowed = [m for m in match if not set(m).intersection(missing[:count])]
        check(len(allowed) == size, "supported matching count")
        for a, b in edges:
            if (a, b) in missing[:count]:
                continue
            if count == 1:
                expected = 3 if a < 2 else 2
            else:
                expected = 3 if count == 2 and b < 4 else 2
            check(sum((a, b) in m for m in allowed) == expected, "edge incidence")
    check(3 < 5 and 5**2 < 3**3 and Q(7, 9) > Q(1, 2)+Q(3, 2)/6, "weight")
    check(15*12 == 4*15*3, "averaging")
    w = [6, 4, 6, 4, 4, 4]
    sums = [sum(w[u] for u in range(6) if u//2 != v//2 and {u, v} != {0, 2})
            for v in range(6)]
    ratios = [Q(s, a) for s, a in zip(sums, w)]
    check([ratios[i]*ratios[i+1] for i in (0, 2, 4)] == [9, 9, 25], "row gains")
    for a, b in [(0, 3), (1, 2), (2, 1), (3, 0), (4, 0), (5, 2)]:
        p = Q(w[b], sums[a])
        check(Q(22, 7)/(4*p*(1-p)) < Q(97, 50)**2, "binomial mass")
    check(5**3 * 50**6 < 3**25 * 3**6, "small K at d=5")
    check(Q(6, 5)**3 < 3**5, "small K induction")
    check(Q(3, 2)*(Q(97, 50)+Q(3, 50)) == 3, "summation")
    check(81*Q(3, 5)**3*Q(2, 5)**2 < Q(27, 16)**2, "contraction maximum")
    check(Q(1, 9)/(1-Q(1, 9))**2 == Q(9, 64), "fourth norm")
    check(18**6 < 3**9 * 5**5 < 395**3, "exponential base")
    slack = Q(36, 7)-Q(81, 16)-Q(27, 64*5*2**5)
    check(slack > 0 and 36**2 == 1296, "threshold")
    print("PASS: weighted matching bound, coefficient slack =", slack)


if __name__ == "__main__":
    main()
    finite_orders()
