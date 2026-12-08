"""Verify the finite radial estimates. Agent-ID: codex-a6e3.

From the repository root run python3 -IB -O
research/conjecture-K/code/uniform-chaos-codex-a6e3/damped.py

All numerical operations below use integers and fractions. The underlying
uniform multiplier certificate is checked separately by uniform.py.
"""

from fractions import Fraction as Q
from math import factorial


C = Q(5407, 6561)
LOSS = Q("0.216")
WEIGHT = Q(5, 2)
MIN_D = 20


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def multiplier():
    q = Q("0.81")
    lam, eta = Q("0.3964"), Q("0.059965")
    nu, mu = Q("0.0098"), Q("0.01538")
    b = 1 - nu / q
    require(b > 0 and b * q**2 + nu * q == q**2 == Q("0.6561"), "M(1)")
    require(Q("0.5407") / q**2 == C, "uniform constant")
    x = (1 - q) / (1 + q)
    require(x == Q(19, 181), "logarithm argument")
    lo, hi = Q("0.210"), Q("0.211")
    two_terms = 2 * (x + x**3 / 3)
    require(lo < two_terms < two_terms + 2 * x**5 / (5 * (1 - x**2)) < hi,
            "logarithm enclosure")
    require(-2 * eta - 4 * lo * lam + 4 * hi**2 * b < 0, "concavity I")
    require(-2 * lo * mu + hi**2 * nu < 0, "concavity II")
    require(b - lam - eta + nu - mu > Q("0.8") * q**2 > (1 - LOSS) * q**2,
            "left endpoint")

    lower1, lower2 = Q("0.417"), -Q("0.056")
    require(lam + (mu + nu * lo) / q >= lower1, "linear LHS")
    require(-eta + mu * lo / q >= lower2, "quadratic LHS")
    upper1, upper2, upper3 = Q("0.206"), -Q("0.002"), -Q("0.0065")
    require(2 * hi - LOSS <= upper1, "linear RHS")
    require(hi < LOSS, "nonpositive series coefficients from degree two")
    for k, upper in [(2, upper2), (3, upper3)]:
        coeff = (2 * lo)**(k - 1) * (2 * hi / k - LOSS) / factorial(k - 1)
        require(coeff <= upper, f"RHS degree {k}")
    a, b1, c = lower1 - upper1, lower2 - upper2, -upper3
    require((a, b1, c) == (Q("0.211"), -Q("0.054"), Q("0.0065")), "minorant")
    require(c > 0 and b1**2 < 4 * a * c, "discriminant")
    print("PASS angular multiplier")


def moment_bounds():
    d = Q(MIN_D)
    # These upper bounds decrease for d >= 20 and n >= d^2.
    fourth = (Q(3, 2) + 3 / d) * (1 + 2 / d + 2 / d**2) + 8 / d**3
    require(fourth < 2, "fourth moment ratio")
    gain = 1 / (WEIGHT + 2)
    require(gain == Q(2, 9), "radial gain")
    require(2 / WEIGHT == Q(4, 5) and Q(1, 3) - gain == Q(1, 9),
            "radial correction")
    delta = LOSS * d / (d**2 - 2)
    require(1 - delta - LOSS > 0, "all angular weights positive")
    worst = (1 + Q(1, 9) / d + Q(4, 5) / d**2) / (1 - delta)
    require(2 * LOSS == Q("0.432"), "angular slope")
    require(worst < gain / LOSS == Q(250, 243), "angular loss absorbed")
    print("PASS radial moment constants")


def pi_bound():
    # Machin's formula. Two tangent doublings give tan(4 atan(1/5)).
    u, v = Q(1, 5), Q(1, 239)
    z = u
    for _ in range(2):
        require(0 < z < 1, "angle before doubling")
        z = 2 * z / (1 - z**2)
    require((z - v) / (1 + z * v) == 1, "Machin identity")

    def series(y, n):
        return sum((-1)**i * y**(2 * i + 1) / (2 * i + 1) for i in range(n + 1))

    upper = 16 * series(u, 4) - 4 * series(v, 1)
    require(upper < Q(355, 113) and 2 / Q(355, 113) == Q(226, 355), "pi bound")
    print("PASS Machin bound")


def rows():
    for d, ratio, ceiling, mass in [
        (20, "1.2", "0.63263", "1"),
        (25, "1.3", "0.63340", "1"),
        (40, "1.4", "0.63181", "1"),
        (54, "1.5", "0.63640", "1"),
        (100, "1.56", "0.63583", "1"),
        (175, "1.6", "0.63640", "1"),
        (1100, "1.64", "0.63660", "1"),
        (200000, "1.6474", "0.6366193", "1"),
        (20, "1", None, ".97"),
        (25, "1", None, ".95"),
        (30, "1", None, ".94"),
        (50, "1", None, ".92"),
        (75, "1", None, ".90"),
        (125, "1", None, ".89"),
        (300, "1", None, ".88"),
        (500, "1", None, ".875"),
        (50, "1.2", None, ".95"),
        (100, "1.2", None, ".93"),
        (200, "1.2", None, ".92"),
        (1000, "1.2", None, ".91"),
        (80, "1.5", None, ".99"),
        (200, "1.5", None, ".98"),
    ]:
        t = Q(ratio)
        s, w = t - Q(1, d**2), t - Q(3, d**2)
        require(d >= MIN_D and t >= 1 and 0 < w < s, "dimensions")
        u = 1 / (t + Q(4, 3 * d))
        exp_lower = sum(u**j / factorial(j) for j in range(13))
        eps_coeff = 1 / (3 * t**2) - Q(2, 9) + 2 / (WEIGHT * d * s)
        denom = 1 - LOSS / (d * w)
        require(denom > 0, "angular denominator")
        correction = (1 + max(Q(0), eps_coeff) / d) / denom
        base = 1 + (1 + 2 / s) / (WEIGHT * d)
        tilted = 1 + (1 + 2 / (d * s))**2 / (WEIGHT * d)
        result = C * correction * (base + tilted / exp_lower) / 2
        if ceiling is not None:
            require(result < Q(ceiling) < Q(226, 355), f"finite range {d}, {ratio}")
            print(f"PASS d >= {d}, n/d^2 <= {ratio}, squared bound < {ceiling}")
        else:
            require(sum(Q(1, factorial(j)) for j in range(5)) > Q(8, 3), "e lower")
            shift = 1/t + 4/(5*d*s)*(2 + Q(3, 2)*(t/2 + Q(1, d)))
            require(result*(1 + (1-Q(mass))*shift) < Q(226, 355), (d, ratio, mass))
            print(f"PASS d >= {d}, r/d^2 <= {ratio}, T >= {mass}")


if __name__ == "__main__":
    multiplier()
    moment_bounds()
    pi_bound()
    rows()
