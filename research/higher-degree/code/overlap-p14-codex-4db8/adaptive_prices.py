#!/usr/bin/env python3
"""Verify the prices of the scaled radial reduction. Agent-ID: codex-4db8 (#1289)."""
from fractions import Fraction as Q
import importlib.util
from pathlib import Path

HERE = Path(__file__).resolve().parent
src = HERE / "hermite_prices.py"
spec = importlib.util.spec_from_file_location("angular", src)
angular = importlib.util.module_from_spec(spec)
spec.loader.exec_module(angular)
need = angular.require


def pos(x, why):
    a, b, c = x
    need(a > 0 and a * c > b * b, why)


def verify(head, offsets):
    lo, hi, scale, K, m0, m1, m2, eo, ee = head
    K = Q(K, 100000)
    need(K > 0 and 0 <= lo < hi <= 355 and 995 <= scale <= 1015, "scale")
    e = Q(scale - 1000, 1000)
    p, P = Q(5, 4), Q(2500, 341)
    # Slope ratios for the six even modes.
    m = [Q(j, 100) for j in (460, 305, 275, 275, 265, 305)]
    a, c = P - m[0], p + P - m[2]
    h, j = Q(3, 5), Q(-29, 20)
    h0, h2 = (-j - c * h) / (a * c - 1), (-h - a * j) / (a * c - 1)
    alpha = Q(67, 100)
    m[2] += 2 * alpha - alpha**2 * (p + P - m[0])
    m[3] += Q(12, 5) * alpha - alpha**2 * (p + P - m[1])
    m[5] -= h * h0 + j * h2
    k = P - p * alpha**2
    slopes = [P, P, k, k, P, P - p * h2**2]
    need(min(m) > 0 and all(x + e * y >= K * x for x, y in zip(m, slopes)), "even price")
    G = [[412, -122], [128, 1], [15, 127]]
    d = [[2892, 2231], [2851, 2129]]
    new = [Q(t, 10**6) for t in (m0, m1, m2)]
    pos(new, "new price")
    U = Q(hi, 1000) ** 2
    pos0 = (1 + Q(423, 125)) * Q(33912, 1000000)
    costs = [
        max(0, pos0 + U * Q(13145, 10000) / Q(s, 100) - Q(cap, 1000))
        for s, cap in zip([48, 60], [425, 369])
    ]
    bound = []
    for (i, j), m in zip([(0, 0), (0, 1), (1, 1)], [1890, 1739, 2780]):
        D = p * (i == j) - sum(t * row[i] * row[j] for t, row in zip([1, P, P], G)) / 10**6
        bound.append(
            Q(m, 10000) + e * D - sum(t * row[i] * row[j] for t, row in zip(costs, d)) / 10**8
        )
    pos([x - y for x, y in zip(bound, new)], "clipped price")
    factor = 1 + 2 * max(0, U / Q(100489, 10**6) - 1)
    need(ee > 0 and K * ee**2 >= (260 * factor) ** 2, "even residual")
    need(eo > 0, "odd error sign")
    pos(
        [eo**2 * x - (1430 * factor) ** 2 * Q(y, 10000) for x, y in zip(new, [2033, 1744, 2947])],
        "odd residual",
    )
    for eta, loss, *s in offsets:
        need(len(s) == 9 and min(s[6:]) > 0 and eta > loss > 0, "offsets")
        for z in [U, Q(lo, 1000) ** 2]:
            errors = sum((abs(s[i] + z * s[i + 3]) + s[i + 6]) / 100000 for i in range(3))
            need(61 * factor + Q(91, 10) * errors < loss, "scalar error")


def integers(f):
    fields = next(f).split()
    # The C++ replay uses decimal int extraction with whitespace separators.
    values = list(map(int, fields))
    need(fields == list(map(str, values)), "noncanonical integer")
    need(all(abs(v) < 10**8 for v in values), "parameter size")
    return values


def main():
    with (HERE / "adaptive_bands.txt").open(encoding="ascii") as f, (
        HERE / "adaptive_lines.txt"
    ).open(encoding="ascii") as g:
        for i in range(11):
            head = integers(f)
            offsets = [integers(f) for _ in range(2)]
            verify(head, offsets)
            lo, hi, scale, *weights = integers(g)
            need([lo, hi, scale] == head[:3], "synchronization")
            table = []
            for _ in range(9):
                r, n, *row = integers(g)
                need(
                    2 <= n <= 18
                    and len(row) == 2 * n
                    and row[n - 1] == 0
                    and min(row[n:]) > 0
                    and row[-1] >= 1000,
                    "line data",
                )
                m, b = row[:n], row[n:]
                need(all(x > y for x, y in zip(m, m[1:])), "slopes")
                cross = [Q(v - w, j - k) for j, k, w, v in zip(m, m[1:], b, b[1:])]
                need(
                    cross[0] > 0
                    and cross[-1] < 2048
                    and all(x < y for x, y in zip(cross, cross[1:])),
                    "line order",
                )
                table.append((r, m, b))
            costs = angular.price(table, Q(hi, 1000), weights)
            need(max(costs) < Q(994, 1000), "angular budget")
            print("through", hi, "upper ppm", 1 + int(max(costs) * 10**6))
        need(not f.read().strip() and not g.read().strip(), "end of data")


if __name__ == "__main__":
    main()
