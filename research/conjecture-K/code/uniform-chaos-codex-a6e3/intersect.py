"""Checks for pairwise intersecting hypergraphs in the Gaussian tilt proof.

Agent-ID: codex-a6e3. From the repository root run python3 -IB -O
research/conjecture-K/code/uniform-chaos-codex-a6e3/intersect.py
The preceding overlap.py checks the base cutoff and 226/355 < 2/pi.
"""

from fractions import Fraction as Q
from math import factorial


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def log_bounds(x):
    # log(x) = 2 atanh(z), with the omitted geometric majorant.
    require(1 <= x <= 3, "log argument")
    z = (x - 1) / (x + 1)
    n = 12
    value = sum(2 * z**(2 * j + 1) / (2 * j + 1) for j in range(n))
    tail = 2 * z**(2 * n + 1) / ((2 * n + 1) * (1 - z**2))
    return value, value + tail


def lower_g(x):
    return ((x + Q(1, 2)) * log_bounds(1 + 2 * x)[0]
            - (1 + x) * log_bounds(1 + x)[1])


def combinatorial():
    require(4**2 < 4 * 5, "5p^2 - 4p + 1")
    for p in (Q(1, 2), Q(4, 5)):
        require(4 * p - 3 * p**2 >= Q(32, 45) * (1 + p), "concave endpoints")
    require(Q(3, 2) < Q(5, 4)**2, "derivative at one")
    g1, g3, gp = lower_g(Q(1)), lower_g(Q(1, 3)), lower_g(Q(4, 5))
    slope = log_bounds(Q(5, 4))[0]
    require(gp + g3 + Q(2, 3) * slope > Q(16, 45), "tangent at A=1")
    require(g1 + 3 * g3 > Q(16, 45), "tangent at A=3")
    p = Q(4, 5)
    require(2 * gp - p**2 / (1 + 2 * p) > Q(".12"), "improved U")
    require(2 * Q(16, 45) - Q(".12") < Q(16, 27), "U endpoint")
    require(2**4 * Q(1, 3**3) == Q(16, 27) < Q(226, 355), "full block")
    print("PASS overlap lower bounds and block endpoint")


def upper_g(x):
    return ((x + Q(1, 2)) * log_bounds(1 + 2 * x)[1]
            - (1 + x) * log_bounds(1 + x)[0])


def numerical_margin():
    b, C, target = Q(27, 250), Q(5407, 6561), Q(".796")
    require(max(Q(2, 3) * C, Q(16, 27)) < target**2, "common vertex or block")
    upper = Q(".7965")
    require(target**4 < 16*C**2/27 < upper**4, "exact threshold")
    require((upper + Q(1, 750))**2 < Q(226, 355), "uniform gap")
    h = Q(16, 45)
    # Large entropy. Both sides are positive before each squaring.
    y = b**2 * (4*h**2 + 16*h) / (5 + 4*h)**2
    gap = target**2 * sum(h**j / factorial(j) for j in range(7)) - C - y
    require(gap > 0 and gap**2 > 4*C*y, "H >= 16/45, d >= 5")
    require(upper_g(Q(1)) + 5*upper_g(Q(1, 5)) < h, "near-star entropy")
    # Small entropy. Average the variance under the minimizing law.
    p = Q(4, 5)
    require(p*p/(1 + 2*p) == Q(16, 65), "U lower bound")
    require(max(1 - Q(16, 65), 3*Q(16, 27) - 1) == Q(7, 9), "shifted mean")
    variance = Q(32, 3) * h
    require(variance == Q(512, 135), "mean variance")
    require(b**2 * (variance + Q(49, 81)) < C/16, "averaged slope")
    require(1-16*b**2*(variance+Q(49, 81))/C == Q(1756799, 422421875),
            "relative squared slope margin")
    print("PASS E|F| < sqrt(4C/(3 sqrt(3))) < sqrt(2/pi) - 1/750 for intersecting d >= 5")


if __name__ == "__main__":
    combinatorial()
    numerical_margin()
