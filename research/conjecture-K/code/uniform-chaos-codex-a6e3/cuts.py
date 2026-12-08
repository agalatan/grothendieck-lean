#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = []
# ///
"""Exact arithmetic for CUTS, SCHMIDT and WALSH. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from itertools import permutations
from math import comb


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def cuts():
    # Bound V from below using s^2/9 <= V(s-X^2).
    check(Q(9, 2) - Q(9, 2)**2/9 == Q(9, 4), "maximum of y-y^2/9")
    h = Q(6, 4**4 + 10*4**2 + 15)
    check(h == Q(6, 431) and h > Q(1, 72), "weighted Jensen")
    check(96**2-1 > 2*72 and Q(1, 72) == Q(4, 3*96), "middle cone")
    # G^6 = 3^9 5^5. Absorb the binomial mass at the largest index.
    check(3**9 * 5**5 < 20**6, "external growth")
    check(45**2 <= 3**7 and 4**7 * 20**5 < 34**7, "binomial tilt")
    check(3**4 * 2**7 > 3**7, "3^(-4/7) < 2/3")
    check(Q(9, 8)**3 <= Q(5, 4)**2, "central triple")
    check(9*Q(9, 4) == Q(81, 4) and Q(5, 4)*Q(3, 2)**3 == Q(135, 32),
          "cumulant coefficients")
    odd = Q(81, 4) + Q(81, 64*3)
    even = Q(81, 4) + 96*(Q(81, 64*4)*Q(27, 34)**4
                          + Q(135, 32)*Q(405, 34**2)**2)
    check(27 < 34 and 405 < 34**2, "decreasing powers")
    check(odd < 21 and 21*7 == 147 and even < 83 < Q(600, 7), "thresholds")
    print(f"PASS: odd coefficient <= {odd}, even <= {even}, slack {Q(600, 7)-even}")


def count_fourth():
    # Regression test of the two ways of counting the mixed fourth moment.
    # The all-degree identity in CUTS follows by Vandermonde.
    for d in range(2, 42, 2):
        r = d//2
        B = comb(d, r)
        S = sum(comb(d, j)**2 * comb(2*(d-j), d-j) for j in range(d+1))
        expanded = sum(comb(d, a)**2 * comb(d-a, b)**2
                       for a in range(d+1) for b in range(d-a+1))
        check(S == expanded and S + 6*B**2 <= 9**d, f"multinomial {d}")
        rest = sum(comb(d, j)**2*(1+comb(2*(d-j), d-j))
                   for j in range(1, d) if j != r)
        check(rest == S - 3 - B**2 - B**3, f"balanced coefficient {d}")
        check(rest + B**3 + 4*B**2 - 12*B <= 9**d, f"fourth moment {d}")
    print("PASS: mixed fourth-moment counts, even orders 2 through 40")


def quintic():
    # Count the raw columns. Each nonzero entry is in units 1/sqrt(5N).
    for n in (5, 17):
        terms = {p for j in range(2, n+2) for p in permutations((1, j, j, j, j))}
        check(len(terms) == 5*n, "quintic support")
        for k in (1, 2):
            cols = {}
            for p in terms:
                cols.setdefault(p[:k], set()).add(p[k:])
            for a, va in cols.items():
                for b, vb in cols.items():
                    same = sorted(a) == sorted(b)
                    check((va == vb) if same else va.isdisjoint(vb), "column supports")
            if k == 1:
                check(len(cols) == n+1 and len(cols[(1,)]) == n and
                      all(len(v) == 4 for a, v in cols.items() if a != (1,)), "one cut")
            else:
                check(len(cols) == 3*n and all(len(v) == (3 if a == b else 1)
                      for (a, b), v in cols.items()), "two cut")
        check(Q(4, 5*n) < Q(1, 5) and Q(3, 5*n) < Q(1, 5), "quintic separation")
    print("PASS: degree-five single-cut obstructions")


def walsh():
    check(Q(1, 16)*(2-Q(2, 3)) == Q(1, 12), "conditional fourth derivative")
    check(2*Q(1, 24) == Q(1, 12) and 3*Q(1, 24) == Q(1, 8), "smoothing")
    check(1+Q(1, 8)/Q(3, 8) == Q(4, 3), "optimized constant")
    check(4 < Q(7, 4)**7, "fourth derivative maximum")
    check(Q(9, 4) / Q(5, 4)**5 == 5*Q(48, 125)**2, "third derivative")
    check(comb(2, 1)*comb(1, 1)**2*comb(3, 2) == 6, "diagonal coefficient")
    check(Q(1, 6)**2 * 4 == Q(1, 9), "clique limit")
    for d in range(3, 10):
        for m in range(d+1, 2*d+2):
            diag = Q(comb(m-1, d-1), d*comb(m, d))
            off = Q(comb(m-2, d-1), d*comb(m, d))
            check(diag+(m-1)*off == Q(m-d+1, m), "cloned influence")
    print("PASS: Walsh transfer constants and audit examples")


if __name__ == "__main__":
    cuts()
    count_fourth()
    quintic()
    walsh()
