#!/usr/bin/env python3
"""Check the amplitude interpolation in original units. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
from pathlib import Path

HERE = Path(__file__).resolve().parent
src = HERE / "intermediate.py"
spec = importlib.util.spec_from_file_location("row", src)
row = importlib.util.module_from_spec(spec)
spec.loader.exec_module(row)
R, D, V, rt2 = row.R, row.D, row.V, row.rt2
need = D.need


def main():
    grid = [(z.exp() / rt2, a0, a2, a5, g, rt2 * w) for z, a0, a2, a5, g, w in V.visible_grid()]
    cache = {}
    points = set()
    floor = R(10**6)
    with (HERE / "adaptive_bands.txt").open() as f:
        for i in range(11):
            lo, hi, scale, K, m0, m1, m2, eo, ee = map(int, next(f).split())
            need(0 <= lo < hi <= 355 and (hi - lo) % 5 == 0 and 995 <= scale <= 1015, "range")
            lam = R(scale) / 1000
            for t in (765, 790):
                eta, loss, *rest = map(int, next(f).split())
                need(len(rest) == 9 and eta > loss > 0, "table")
                for n in range(lo, hi + 1, 5):
                    s = R(n) / 1000
                    if n not in cache:
                        cache[n] = D.gaussian(grid, s)
                    gap, y = row.saddle(cache[n], s, R(t) / 1000, lam, R(eta) / 10**6)
                    a = scale * n
                    margin = gap - V.kq * (R(51) / 10000) ** 2 * 250000
                    need(margin > 10, f"margin {n} {t} {margin}")
                    for j, (offset, unit) in enumerate(zip([-270, 82, 111], [86, 19, 20])):
                        shift = (10 * y[j] - offset) / unit
                        residual = 100000 * shift - rest[j] - s * s * rest[j + 3]
                        need(
                            abs(residual) < rest[j + 6],
                            f"offset {n} {t} {j} {residual} {rest[j+6]}",
                        )
                    points.add(a)
                    floor = floor.min(margin.lower())
        need(not f.read().strip(), "end of table")
    nodes = sorted(points)
    need(nodes[0] == 0 and max(y - x for x, y in zip(nodes, nodes[1:])) <= 5100, "spacing")
    need((R(765) / 1000) ** 2 + (R(5) * nodes[-1] / 4000000) ** 2 > V.pi / 4, "endpoint")
    print("amplitude nodes", len(nodes), "minimum margin in ppm", floor.str(8))


if __name__ == "__main__":
    main()
