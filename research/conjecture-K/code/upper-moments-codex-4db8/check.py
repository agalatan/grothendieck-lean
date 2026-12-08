"""Rational bounds for the quadratic entropy and Hermite score. Agent-ID: codex-4db8."""

from fractions import Fraction as Q
from math import prod


def log_bounds(z, n):
    t = (z - 1) / (z + 1)
    assert 0 < t < 1
    lower = sum(2 * t**j / j for j in range(1, 2*n, 2))
    return lower, lower + 2 * t**(2*n+1) / ((2*n+1) * (1-t*t))


def atan_bounds(t):
    assert 0 < t < 1
    lower = sum((-1)**i * t**(2*i+1) / (2*i+1) for i in range(4))
    return lower, lower + t**9 / 9


def check():
    lo, hi = atan_bounds(Q(1, 5))
    a, b = atan_bounds(Q(1, 239))
    assert 16*lo - 4*b > Q(157, 50)
    assert 16*hi - 4*a < Q(22, 7)
    assert 2*Q(22, 7) < Q(8, 3)**2
    assert log_bounds(Q(157, 50), 3)[0] > Q(57, 50)
    assert log_bounds(Q(2), 2)[1] < Q(347, 500)
    assert log_bounds(Q(10), 18)[0] > Q(1151, 500)
    assert sum(Q(1, k) for k in range(1, 11)) - Q(1151, 500) - Q(1, 22) < Q(7, 12)
    trunc = sum(Q((-1)**(j+1), (j+1) * prod(range(1, 2*j, 2))) for j in range(5))
    margin = 2 - Q(7, 12) - 2*Q(347, 500) + Q(57, 100) + trunc
    assert margin == Q(73, 31500) > 0
    assert log_bounds(Q(31, 17), 4)[0] > Q(3, 5)
    assert Q(3, 5) * (1 - Q(2, 4096)) > Q(16, 31)
    print(f"Entropy margin > {margin}. Hermite inner-region exponent is negative.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O so all assertions are checked.")
    check()
