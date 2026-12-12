#!/usr/bin/env python3
"""A radial price for the odd comparison, exact replay. Agent-ID: codex-4db8 (#1289)."""
from fractions import Fraction as Q
from functools import lru_cache
import argparse
from pathlib import Path


def require(test, name):
    if not test:
        raise ArithmeticError(name)


@lru_cache(None)
def tail(x):
    """Upper and lower bounds for the four tail moments with density exp(-x)."""
    if x is None:
        return [(Q(0), Q(0))] * 4
    require(0 <= x <= 20, "exponential argument")
    z = x / 32
    term = total = Q(1)
    for k in range(1, 23):
        term *= z / k
        total += term
    scale = 10**23
    low = scale // (total + term * z / 23 / (1 - z / 24))
    high = scale // total + 1
    for _ in range(5):
        low, high = low * low // scale, high * high // scale + 1
    b = 1
    ans = []
    for k in range(1, 5):
        b = k * b + x**k
        ans.append((low * b / scale, high * b / scale))
    return ans


@lru_cache(None)
def rows(left, right):
    """Integrated |H|² |He_j(H;r)|² / j! for each test radius slab."""
    require(0 <= left < right <= 1, "radial order")
    a, b = left**2, right**2
    r, s = (b + a) / 2, (b**2 + b * a + a**2) / 3
    grid = [Q(i, 20) for i in range(121)] + [Q(i, 4) for i in range(25, 49)] + [Q(16), Q(20), None]
    output = []
    for u, v in zip(grid, grid[1:]):
        l, h = zip(*[(p - t, q - s0) for (p, q), (s0, t) in zip(tail(u), tail(v))])
        z = (
            h[0],
            (1 + r / 2) * h[1],
            ((1 + 3 * r / 2) * h[2] - 3 * r * l[1] + r * h[0]) / 2,
            ((1 + 3 * r + 3 * s / 8) * h[3] - (12 * r + 3 * s) * l[2] + (9 * r + 9 * s / 2) * h[1])
            / 6,
        )
        require(min(z) >= 0, "upper integrals")
        output.append(tuple((b - a) * t for t in z))
    scale = b - a
    for j in range(4):
        goal = scale * (1 + j * (1 + r))
        require(goal <= sum(row[j] for row in output) < goal + Q(1, 10**13), "total moment")
    return output


def price(table, sigma, guess):
    """The guess chooses one valid line per cell. It is not a bound on the weights."""
    require(len(guess) == 4 and all(isinstance(j, int) and j >= 0 for j in guess), "guess")
    require(sum(guess) > 0 and isinstance(sigma, Q) and sigma >= 0, "scale")
    ans = [Q(0)] * 4
    lo = Q(0)
    for upper, slopes, intercepts in table:
        hi = Q(upper, 1000)
        lines = [(Q(m, 1000) * sigma**2 / 2, Q(b, 1000)) for m, b in zip(slopes, intercepts)]
        require(len(lines) > 0 and min(min(p) for p in lines) >= 0, "prices")
        total = sum(guess)
        for z in rows(lo, hi):
            x = sum(y * w for y, w in zip(z, guess)) / total
            y0 = z[0]
            k = min(range(len(lines)), key=lambda i: lines[i][0] * x + lines[i][1] * y0)
            m, b = lines[k]
            for j in range(4):
                ans[j] += b * z[0] + m * z[j]
        lo = hi
    require(lo == 1, "angular domain")
    return ans


def intermediate(path):
    # This proves the radial step only. The profile replay checks the lines.
    with path.open() as f:
        for sigma in [200, 250, 270, 285, 300, 317]:
            table = []
            for _ in range(7):
                rr, _, n, *row = map(int, next(f).split())
                require(n == 8 and len(row) == 2 * n, "table format")
                table.append((rr, row[:n], row[n:]))
            vals = price(table, Q(sigma, 1000), [0, 87, 0, 13])
            require(max(vals) < Q(951, 1000), "angular budget")
            print("through", sigma, "four costs below (ppm)", *(1 + int(v * 10**6) for v in vals))
        require(not f.read().strip(), "extra data")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "prices", type=Path, nargs="?", default=Path(__file__).with_name("prices82.txt")
    )
    intermediate(parser.parse_args().prices)
