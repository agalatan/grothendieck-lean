"""Exact comparisons in the optimized Gaussian tilt for hypergraphs.

Agent-ID: codex-a6e3. From the repository root run python3 -IB -O
research/conjecture-K/code/uniform-chaos-codex-a6e3/overlap.py
The multiplier and its minorant are certified separately in uniform.py
and mixture.py. No third-party packages are used.
"""

from fractions import Fraction as Q
from math import factorial


C = Q(5407, 6561)
B = Q(27, 250)


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def exp_lower(x):
    return sum(x**i / factorial(i) for i in range(7))


def exp_upper(x):
    require(0 < x < 3, "geometric exponential tail")
    return 1 + x + x**2 / (2 * (1 - x / 3))


def pi_bounds():
    def atan(y, k):
        return sum((-1)**i * y**(2 * i + 1) / (2 * i + 1) for i in range(k + 1))

    x, y = Q(1, 5), Q(1, 239)
    z = x
    for _ in range(2):
        require(0 < z < 1, "angle before tangent doubling")
        z = 2 * z / (1 - z**2)
    require((z - y) / (1 + z * y) == 1, "Machin identity")
    lo = 16 * atan(x, 3) - 4 * atan(y, 2)
    hi = 16 * atan(x, 4) - 4 * atan(y, 1)
    require(lo < hi < Q(355, 113), "pi bounds")
    require(exp_upper(Q(1, 4)) < lo * C / 2 < hi * C / 2 < exp_lower(Q(1, 2)),
            "limiting cutoff sits between 1/4 and 1/2")


def constants():
    require(2 * 3 / (1 - Q(1, 2)**2) == 8, "variance factor")
    x = Q(1, 2)
    require((x + 4)**2 < 9 * (x**2 + 8 * x), "derivative ratio")
    require((3 * B / 5)**2 < C / 16, "weighted derivative")
    require(5 * (1 + 4) > 8, "positive derivative on [0,1]")
    require((1 - Q(1, 4))**(-1) == Q(4, 3) and (1 + Q(1, 2))**(-2) == Q(4, 9),
            "trial tilt powers")
    value = Q(4, 3) * (Q(3, 20) + Q(17, 20) * Q(4, 9))
    require(value == Q(19, 27) < 1 / exp_upper(Q(7, 20)), "trial tilt")
    print("PASS limiting cutoff, monotonicity and 17/20 test")


def table():
    for d, minimum in [(5, ".35"), (7, ".325"), (12, ".30"), (20, ".283"),
                       (50, ".269"), (100, ".264"), (200, ".261"),
                       (500, ".26"), (2500, ".2584")]:
        h = Q(minimum)
        require(d >= 5 and Q(1, 4) <= h <= Q(1, 2), "range")
        y = B**2 * (4 * h**2 + 16 * h) / (d + 4 * h)**2
        # (sqrt(C) + sqrt(y))^2 < (226/355) exp(h)
        gap = Q(226, 355) * exp_lower(h) - C - y
        require(gap > 0 and gap**2 > 4 * C * y, f"table {d}, {h}")
        print(f"PASS d >= {d}, H >= {minimum}")


if __name__ == "__main__":
    pi_bounds()
    constants()
    table()
