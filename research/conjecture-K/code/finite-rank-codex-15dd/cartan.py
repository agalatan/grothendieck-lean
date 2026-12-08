#!/usr/bin/env python3
"""Cartan's 26-variable cubic, CARTAN_CUBIC.md, #1116. Agent-ID: codex-15dd.

A monomial is a sorted tuple of variable indices. All polynomial
coefficients are integers, with 2P split into A + sqrt(3) B.
"""

from collections import Counter, defaultdict
from fractions import Fraction as Q
from math import prod


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def cubic():
    # e_i e_j = sign * e_k. The scalar part of (e_i e_j)e_l then
    # vanishes unless l = k, with an extra minus sign for k != 0.
    table = {}
    for i in range(8):
        table[0, i] = table[i, 0] = (1, i)
        if i:
            table[i, i] = (-1, 0)
    for i, j, k in ((1, 2, 3), (1, 4, 5), (1, 7, 6), (2, 4, 6),
                    (2, 5, 7), (3, 4, 7), (3, 6, 5)):
        for _ in range(3):
            table[i, j], table[j, i] = (1, k), (-1, k)
            i, j, k = j, k, i
    check(len(table) == 64, "complete octonion multiplication table")

    s, t = 24, 25
    a, b = {(t, t, t): 2, (s, s, t): -6}, {}
    for i in range(24):
        a[i, i, t] = 3 if i < 16 else -6
        if i < 16:
            b[i, i, s] = 3 if i < 8 else -3
    for (i, j), (sign, k) in table.items():
        b[i, 8+j, 16+k] = 6 * sign * (1 if k == 0 else -1)
    return a, b


def diff(p, i):
    return {m[:j] + m[j+1:]: c*m.count(i)
            for m, c in p.items() if i in m for j in [m.index(i)]}


def add(out, p, scale=1):
    for m, c in p.items():
        out[m] += scale*c


def mul(p, q):
    out = defaultdict(int)
    for m, c in p.items():
        for k, b in q.items():
            out[tuple(sorted(m + k))] += c*b
    return out


def norm2(p):
    # Direct Gaussian integral of p². Only pairs with matching
    # exponent parities contribute, and E X^(2k) = (2k-1)!!.
    groups = defaultdict(list)
    for m, c in p.items():
        if c:
            key = tuple(i for i, k in Counter(m).items() if k % 2)
            groups[key].append((m, c))
    return sum(c*b*prod(prod(range(1, j, 2)) for j in Counter(m+k).values())
               for group in groups.values() for m, c in group for k, b in group)


def main():
    a, b = cubic()
    n = 26
    lap_a, lap_b, real, cross = (defaultdict(int) for _ in range(4))
    for i in range(n):
        da, db = diff(a, i), diff(b, i)
        add(lap_a, diff(da, i))
        add(lap_b, diff(db, i))
        add(real, mul(da, da))
        add(real, mul(db, db), 3)
        add(cross, mul(da, db))
    r2 = {(i, i): 1 for i in range(n)}
    add(real, mul(r2, r2), -36)
    check(not any(lap_a.values()) and not any(lap_b.values()), "Laplacian")
    check(not any(real.values()) and not any(cross.values()), "gradient square")

    # A is odd in t and B is independent of t, so the odd cross terms vanish.
    second = Q(norm2(a) + 3*norm2(b), 4)
    fourth = Q(norm2(mul(a, a)) + 18*norm2(mul(a, b)) + 9*norm2(mul(b, b)), 16)
    check(second == 3*n*(n+2) == 2184, "second moment")
    check(fourth == 9*(n+6)*(n+8)*second, "fourth moment")
    unit = fourth / second**2
    check(unit == Q(408, 91) and n*(unit-3) == 36*Q(n+4, n+2) == Q(270, 7),
          "normalized fourth cumulant")
    print(f"PASS: Laplacian zero, gradient square 9|x|^4, E P²={second}, "
          f"E F⁴={unit}, n(E F⁴-3)={n*(unit-3)}")


if __name__ == "__main__":
    main()
