#!/usr/bin/env python3
"""Regression checks for the five-direction comparison. Agent-ID: codex-4db8 (#1289)."""
from fractions import Fraction as Q
import importlib.util
import itertools
from pathlib import Path
import unittest

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("signs", HERE / "signs.py")
signs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(signs)


def rows():
    return [[Q(127, 128)*int(i == j) for i in range(34)] for j in [0, 1, 8, 16, 25]]


class SignTests(unittest.TestCase):
    def test_map(self):
        signs.check_map(rows())
        for i, j, val in [(0, 0, 1), (0, 0, 0), (1, 0, Q(1, 5)), (4, 8, Q(1, 4096))]:
            bad = rows()
            bad[i][j] = val
            with self.assertRaises(ArithmeticError):
                signs.check_map(bad)

    def test_slabs(self):
        lines = []
        edges = [*range(0, 38, 2), *range(38, 46), *range(46, 61, 2)]
        for lo, hi in zip(edges, edges[1:]):
            lines.append(f"FIVE {lo} {hi}")
            lines.extend(" ".join(float(t).hex() for t in row) for row in rows())
        signs.check(lines)
        for bad in (lines[6:], lines[:-1], lines+lines, ["FIVE 0 1", *lines[1:]],
                    [*lines[:6], *lines[:6], *lines[12:]]):
            with self.assertRaises(ArithmeticError):
                signs.check(bad)

    def test_positive_part(self):
        # Check each of the four characters with different weights.
        t = [Q(1, 7), Q(1, 5), Q(1, 4)]
        T = sum(t)
        f = [x/(1+x) for x in t]
        m = T/(1-T)
        for a, b, c, d in itertools.product(range(-2, 3), repeat=4):
            actual = sum(max(0, a+s*b+u*c+s*u*d)**2
                         for s, u in itertools.product((-1, 1), repeat=2))
            self.assertGreaterEqual(Q(actual, 4), f[0]*b*b+f[1]*c*c+f[2]*d*d-m*a*a)
        # Equality for the negative part concentrated on one sign image.
        a = -(1-T)
        b, c, d = (-(1+x) for x in t)
        actual = sum(max(0, a+s*b+u*c+s*u*d)**2
                     for s, u in itertools.product((-1, 1), repeat=2))
        self.assertEqual(actual/4, f[0]*b*b+f[1]*c*c+f[2]*d*d-m*a*a)

    def test_bin(self):
        # Compare both upper bounds with an exact one-dimensional Gram.
        for b, q, d in itertools.product(range(-3, 4), [0, Q(1, 2)], [Q(1, 5), 2]):
            c = Q(5)
            a = b*b/c+Q(1, 8)
            m = Q(2, 3)
            shifted = a-2*d*q*b+(d*q)**2*c
            direct = shifted+m*(b-d*q*c)**2/c
            self.assertEqual(direct, a+m*b*b/c+(1+m)*((d*q)**2*c-2*d*q*b))
            self.assertLessEqual(direct, (1+m)*shifted)
            f = Q(1, 4)
            x = Q(3, 7)
            self.assertLessEqual(a-f*b*b/c, a+f*(x*x*c-2*x*b))


if __name__ == "__main__":
    unittest.main()
