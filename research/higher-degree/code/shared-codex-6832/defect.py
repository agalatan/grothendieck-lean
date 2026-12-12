# research/higher-degree/code/shared-codex-6832/defect.py
"""Weighted-chaos deficit of the smoothed elliptic lift. codex-6832, #1357."""

from flint import arb as R, ctx


def require(ok):
    if not ok:
        raise ArithmeticError("uncertified elliptic deficit")


def correction(*, both_coefficients=False):
    ctx.prec = max(120, ctx.prec)
    ell, a, d, lam, gamma = (R(n) / 1000 for n in (432, 889, 190, 953, 1631))
    v0 = ell**2 + 2 * d * d
    mu = R.pi().sqrt() / 2
    # Only cells near the tangent point need the weighted-chaos integral.
    n = 512
    grid = []
    for j in range(n):
        r = R(2 * j + 1, 1) / (2 * n)
        grid.append(
            (
                R(j) / n,
                1 + r**3,
                1 - r**3,
                (1 + r**4 + 2 * r**3) / 2,
                (1 + r**4 - 2 * r**3) / 2,
            )
        )
    floor = R(1)
    count = 0
    require(R.pi() / 4 < R(786) / 1000)
    for i in range(786):
        s = R(2 * i + 1, 1) / 2000
        v = s + v0
        base = gamma * lam / 2 * (v.sqrt() - mu / lam) ** 2
        if base > R(2) / 1000:
            continue
        t = ell**2 / v
        k = 2 * d * d / v
        # For both fresh variables use the Frobenius norm of the
        # coefficient pair. See law-codex-6832, section 3.
        h = t * (a**4 + (1 - a * a) ** 2).sqrt() if both_coefficients else t * a * a
        total = R(0)
        for left, p, m, g, b in grid:
            x = m + k * p
            y = p + k * m
            require(x > 0 and y > 0)
            exponent = (s / v) * (p / x + m / y) / 2
            denom = (1 + h * (g / x + b / y)) ** 2 * ((x + t * p) * (y + t * m)).sqrt()
            # Accumulate lower endpoints to keep a one-sided enclosure.
            total += (left * (-exponent).exp() / denom).lower()
        gain = base + gamma * mu * v.sqrt() * h * h * total / (3 * n)
        floor = floor.min(gain.lower())
        count += 1
    print("Elliptic saving", floor, "cells", count, flush=True)
    target = 1307 if both_coefficients else 1236
    require(floor > R(target) / 1000000)
    return target


if __name__ == "__main__":
    correction()
