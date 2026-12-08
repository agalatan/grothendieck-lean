#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = []
# ///
"""Exact checks for the all-degree collar note. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import comb, factorial, isqrt


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def root_upper(x):
    """Round a nonnegative rational square root up to a multiple of 10^-12."""
    scale = 10**12
    a = isqrt(x.numerator * scale**2 // x.denominator)
    u = Q(a + 1, scale)
    check(u**2 > x, "square root enclosure")
    return u


def diagram_sum(d):
    return sum(
        (comb(2*a, a) * comb(2*b, b) * comb(2*c, c))**2
        for a in range(1, d) for b in range(1, d) for c in range(1, d)
        if 5*(a + b + c) <= 12*d
    )


def main():
    check(4**12 < 28**5, "matching growth")
    check(sum(Q(7, 5)**k / factorial(k) for k in range(6)) > 4, "log 4")
    check(Q(3, 20)*12 >= Q(3, 2), "geometric tail")
    for m in range(1, 6):
        check(sum(Q(1, i) for i in range(1, m))**2 <= m, "harmonic base")
    # For m >= 5, 1/m <= sqrt(m+1)-sqrt(m) iff 4*m^3 <= (m^2-1)^2.
    # After division by m^3 the right side increases for m >= 5.
    check(4*5**3 <= (5**2-1)**2, "harmonic induction")
    check(Q(1, 2)+Q(1, 3)+Q(5, 4) == Q(25, 12), "kernel upper")
    check(60*Q(1, 12)*3*2 > 9, "kernel lower")
    head = Q(1, 2)+Q(1, 3)*Q(1, 4)+Q(5, 4)*Q(1, 4)**3
    check(head**2 * Q(4, 3)**3 < 1, "head integral")
    check(Q(25, 12)**2 * 16**2 * 3 / 16 < 15**2, "centered tail")
    check(Q(1, 8)+Q(1, 2)*(Q(3, 5)*Q(3, 2)*Q(7, 5)+Q(3, 2)+Q(2, 5)) < 3,
          "low modes")
    check(1 + Q(2, 9) < Q(28, 9)**2, "decreasing low-mode term")
    check(Q(36, 784**5) < Q(1, 1000), "collar size")
    check(15 + Q(65, 3)*Q(1, 1000) + Q(240*216, 144*784**5) < 16, "sixth moment")
    check(Q(3*36, 64*5)*Q(3, 28)**10 < Q(1, 100)**2, "gradient L4")
    check(Q(7*16, 4**3) + Q(7, 100) < 4, "eighth moment bootstrap")
    worst = Q(0)
    for d in range(5, 13):
        if d < 12:
            ratio = Q(diagram_sum(d), 28**(2*d))
        else:
            ratio = Q(16, 15)*(Q(7, 5)**2 / (9*Q(9, 4)*12) + Q(1, 9*64))
        k = root_upper(Q(2, 3)**3 * ratio) / 16
        a = 3*root_upper(Q(3*(2*d-1))) / 64 * Q(9, 28)**d
        b = 3*root_upper(Q(3)) / 1024 * Q(27, 28)**d
        worst = max(worst, k+a+b)
        check(k+a+b < Q(1, 144), f"total at {d}")
        print(f"d={d if d < 12 else '12+'}: upper = {k+a+b}")
    print("PASS: minimum certified slack =", Q(1, 144) - worst)


if __name__ == "__main__":
    main()
