"""Finite pairwise cut in janson-chaos/PAIRWISE_CUT.md, #1149.

Agent-ID: codex-4db8. All computations use standard-library rationals.
"""

from collections import defaultdict
from fractions import Fraction as Q
from math import factorial


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def expand():
    """Collect (2) by horizontal and vertical squared lattice distances."""
    coeff = defaultdict(Q)

    def product(scale, left, right):
        for (i, j), a in left.items():
            for (k, l), b in right.items():
                coeff[(i - k)**2, (j - l)**2] += scale * a * b

    def square(scale, row):
        product(scale, row, row)

    center = {i: {(i, 0): Q(1)} for i in (-1, 0, 1)}
    product(1, center[-1], center[0])
    product(1, center[0], center[1])
    product(-1, center[-1], center[1])
    check(dict(coeff) == {(1, 0): 2, (4, 0): -1}, "horizontal triangle")
    triangle = coeff.copy()

    avg_diff = {}
    for i, weight in [(-1, -Q(1, 2)), (0, Q(1)), (1, -Q(1, 2))]:
        diff = {(i, -1): -Q(1, 2), (i, 1): Q(1, 2)}
        if i == 0:
            square(Q(1, 3), diff)
        avg_diff.update({point: weight * a for point, a in diff.items()})
        lap = {(i, -1): 1, (i, 0): -2, (i, 1): 1}
        square(-abs(weight) / 4, lap)
    square(-1, avg_diff)
    check(coeff[0, 0] == -Q(43, 12), "diagonal cost")

    for key, a in triangle.items():
        coeff[key] -= a
    # Compare against (3) as a polynomial in x and y.
    expected = defaultdict(Q)
    for i, a in [(0, Q(1, 3) - Q(3, 2)), (1, Q(2)), (4, -Q(1, 2))]:
        expected[i, 0] += a / 2
        expected[i, 4] -= a / 2
    for j, a in [(0, -3), (1, 4), (4, -1)]:
        expected[0, j] += a
    check(coeff == expected, "Gaussian kernel expansion")
    return coeff


def main():
    coeff = expand()
    x_lo, x_hi = Q(79370052, 10**8), Q(79370053, 10**8)
    check(x_lo**3 < Q(1, 2) < x_hi**3, "cube root")
    series = [(-Q(1, 32))**k / factorial(k) for k in range(9)]
    y_lo, y_hi = sum(series[:8]), sum(series)
    check(0 < y_lo < y_hi < 1, "negative exponential")
    p_lo = sum(a * (x_lo**i * y_lo**j if a > 0 else x_hi**i * y_hi**j)
               for (i, j), a in coeff.items())
    gain, cap = Q(74, 10000), Q(6, 5)
    check(p_lo > gain and 2*x_hi - x_lo**4 < cap, "scale one")

    # The horizontal bracket subtracted from 1/3 is at most 3/2.
    # The discrete second difference has kernel value at most 6.
    check(Q(1, 2) * (Q(1, 3) - Q(3, 2)) - 3 >= -5, "uniform lower bound")
    n, v, alpha = 256, Q(1, 250), Q(1, 2**1203)
    b = -coeff[0, 0] / n
    jitter, pair = Q(1, 20)**2, Q(1, 4000)
    cutoff = 3600
    check(cutoff % 3 == 0 and Q(1, 2**(cutoff // 3)) > 5*alpha, "small scales")
    check((jitter - pair)*cutoff >= 8 and v * Q(5, 2)**8 > 5, "large scales")
    check(sum(Q(1, factorial(k)) for k in range(4)) > Q(5, 2), "exp(1)")
    margin = (1 - jitter)*gain - cap*jitter - (cap - 1 + jitter)*(b + v)
    check(margin > Q(7, 10000), "strict improvement")
    print(f"PASS: {9*n + 3 + 2} points, diagonal cost {b}, "
          f"(M(1) - H_* B)/alpha > {margin}")


if __name__ == "__main__":
    main()
