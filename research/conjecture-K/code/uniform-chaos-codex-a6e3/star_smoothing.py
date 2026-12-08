#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Interval checks for STAR_SMOOTHING.md. Agent-ID: codex-a6e3, #1065."""

from pathlib import Path
from runpy import run_path

from flint import arb, ctx


# Use the same half-normal bins as LINEAR_MATCHING.md, even under python -I.
base = run_path(str(Path(__file__).with_name("linear_matching.py")))
bins = base["bins"]
require = base["require"]
require(ctx.prec == 160, "unexpected Arb precision")
pi = arb.pi()
c2 = 2 / pi
limit = arb(797) / 1000


def tangent(d, n, m, p_num, h_num):
    """Enclose the three vertex values of the tangent of the upper bound."""
    p = arb(p_num) / 10000
    h = arb(h_num) / 10000
    r = 1 - p - h
    require(p > 0 and h > 0 and r > 0, "simplex center")
    grid = [(arb(j) / 12).exp() for j in range(-75, 96)]
    # Uniform tail bound, independent of all three weights.
    total = grid[0] + 1 / grid[-1]
    grad = [arb(0) for _ in range(3)]
    groups = [(bins(d - 2), n, c2, h), (bins(d), m, arb(1), r)]
    for a, b in zip(grid, grid[1:]):
        z = a * b
        t = 1 + 2 * c2 * z * p
        laplace = 1 / t.sqrt()
        slopes = [c2 / t]
        for cells, count, factor, weight in groups:
            exponent = -z * factor * weight / count
            mass, moment = arb(0), arb(0)
            for q, u in cells:
                term = q * (exponent * u).exp()
                mass += term
                moment += term * u
            require(mass > 0, "positive lower Laplace sum")
            laplace *= mass**count
            slopes.append(factor * moment / mass)
        width = 1 / a - 1 / b
        total += width * (1 - laplace)
        for i in range(3):
            grad[i] += width * z * laplace * slopes[i]

    offset = total - sum(x * y for x, y in zip([p, h, r], grad))
    values = [(offset + g) / pi.sqrt() for g in grad]
    require(all(v < limit for v in values), (d, n, m, values))
    print(f"PASS: d={d}, n={n}, m={m}, tangent vertices below {limit.str(4)}",
          flush=True)


def verify():
    require(limit < c2.sqrt(), "comparison with the Gaussian constant")
    # Order seven. Compute the largest possible number of petals meeting
    # the residual vertices for every integer residual count in each range.
    first = 1
    for last, p, h in [(70, 1031, 5402), (78, 1106, 4844),
                       (85, 1194, 4285), (92, 1338, 3561)]:
        n = max((98 * m - m * (m - 1)) // 7 for m in range(first, last + 1))
        tangent(7, n, last, p, h)
        first = last + 1
    require(first == 2 * 7**2 - 7 + 2, "order seven coverage")

    # Shorten products to the first degree and pad counts to the last.
    first = 8
    for last, p, h in [(8, 1452, 5164), (11, 1449, 5449), (19, 2655, 5775)]:
        n, m = last**3 + last, 2 * last**2 - last + 1
        tangent(first, n, m, p, h)
        first = last + 1

    require(first == 20, "finite degree coverage")
    require(c2**2 + 2 * first**2 * c2**first < limit**2, "large degree base")
    require((first + 1)**2 * c2 < first**2, "large degree ratio")
    print("PASS: all degrees from 20")


if __name__ == "__main__":
    verify()
