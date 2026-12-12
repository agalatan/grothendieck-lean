#!/usr/bin/env python3
"""Fast regression tests for the displaced saddle. Agent-ID: codex-4db8 (#1289)."""

from fractions import Fraction as Q
import importlib.util
from pathlib import Path
import unittest

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("displaced", HERE / "displaced.py")
d = importlib.util.module_from_spec(spec)
spec.loader.exec_module(d)


class DisplacedTests(unittest.TestCase):
    def setUp(self):
        with (HERE / "displaced_bands.txt").open() as f:
            self.head = d.pr.integers(f)
            self.rows = [d.pr.integers(f), d.pr.integers(f)]

    def test_stationary_line(self):
        # Compare (1) against a direct expansion at every displacement.
        for line in (HERE / "displaced_shifts.txt").read_text().splitlines():
            _, _, scale, i, j = map(int, line.split())
            ep = Q(scale - 1000, 1000) * d.p
            m = d.m[5] + Q(scale - 1000, 1000) * d.P
            a, b = Q(i, 10**8), Q(j, 10**8)
            price = m - d.b0 * d.h0 - d.b2 * d.h2
            c = ep * d.h2 * b / price
            curv = price - ep * d.h2**2
            self.assertGreater(curv, 0)

            def value(x):
                u, v, w = a + d.h0 * x, b + d.h2 * x, c + x
                return (
                    d.A * u * u
                    - 2 * u * v
                    + (d.C + ep) * v * v
                    + 2 * w * (d.b0 * u + d.b2 * v)
                    - m * w * w
                )

            for x in (-1, 1):
                self.assertEqual(value(x), value(0) - curv)
            for interval, q in zip(d.displacement(scale, i, j), (a, b, c, value(0))):
                self.assertTrue(interval.overlaps(d.R(q.numerator) / q.denominator))

    def test_bands(self):
        with (HERE / "displaced_bands.txt").open() as f:
            for _ in range(d.N_BANDS):
                d.verify(d.pr.integers(f), [d.pr.integers(f), d.pr.integers(f)])
            self.assertFalse(f.read().strip())

    def test_bad_prices(self):
        for index, value, problem in [
            (2, 1104, "domain"),
            (3, 200000, "even prices"),
            (4, 400000, "clipped charge"),
            (7, 1, "odd residual"),
            (8, 1, "even residual"),
        ]:
            with self.subTest(problem=problem), self.assertRaisesRegex(
                ArithmeticError, problem
            ):
                head = self.head.copy()
                head[index] = value
                d.verify(head, self.rows)

    def test_rank_one_reserve(self):
        # This matrix is below the clipped price but its retained fraction
        # leaves too little room to lower M on the interior support slabs.
        self.head[4:7] = [100000, 0, 100000]
        with self.assertRaisesRegex(ArithmeticError, "rank-one reserve"):
            d.verify(self.head, self.rows)

    def test_bad_error(self):
        self.rows[0][1] = 1
        with self.assertRaisesRegex(ArithmeticError, "scalar error"):
            d.verify(self.head, self.rows)

    def test_missing_offsets(self):
        self.rows[1].pop()
        with self.assertRaisesRegex(ArithmeticError, "offsets"):
            d.verify(self.head, self.rows)


if __name__ == "__main__":
    unittest.main()
