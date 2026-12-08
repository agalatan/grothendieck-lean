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
        require(4 * p - 3 * p**2 > Q(7, 10) * (1 + p), "concave endpoints")
    require(Q(3, 2) < Q(5, 4)**2, "derivative at one")
    g1, g3, gp = lower_g(Q(1)), lower_g(Q(1, 3)), lower_g(Q(4, 5))
    slope = log_bounds(Q(5, 4))[0]
    require(gp + g3 + Q(2, 3) * slope > Q(7, 20), "tangent at A=1")
    require(g1 + 3 * g3 > Q(7, 20), "tangent at A=3")
    require(g1 > Q(".2616"), "g(1)")
    p = Q(4, 5)
    require(2 * gp - p**2 / (1 + 2 * p) > Q(".12"), "improved U")
    require(2 * Q(7, 20) - Q(".12") == Q(".58"), "U endpoint")
    require(2**4 * Q(1, 3**3) == Q(16, 27) < Q(226, 355), "full block")
    print("PASS overlap lower bounds and block endpoint")


def numerical_margin():
    b, u = Q(27, 250), Q(".58")
    a, slope, k = Q(".90781"), Q(".24093"), Q(".90937")
    require(Q(5407, 6561) < a**2 and 2 * u > 1, "intercept and denominator")
    require(b**2 * (u**2 + 8 * u) < slope**2, "line slope")
    x = Q(1, 6)
    require(k * (Q(1, 4) + x / 16) < slope, "difference decreasing")
    require(k * (1 + x / 4 + x**2 / 32) > a + slope * x, "positive endpoint")
    exp_lower = sum(Q(".2616")**j / factorial(j) for j in range(7))
    require(k**2 < Q(226, 355) * exp_lower, "exponential margin")
    print("PASS sharp comparison for every d >= 5")


if __name__ == "__main__":
    combinatorial()
    numerical_margin()
