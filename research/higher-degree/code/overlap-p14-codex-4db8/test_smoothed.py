#!/usr/bin/env python3
"""Regression tests for the joint support. Agent-ID: codex-4db8 (#1289)."""
from fractions import Fraction as Q
import importlib.util
from pathlib import Path
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "smoothed", Path(__file__).with_name("smoothed.py")
)
s = importlib.util.module_from_spec(spec)
spec.loader.exec_module(s)
M = s.M


class Joint(unittest.TestCase):
    def test_axes(self):
        for P, F in [(M, 2 * M), (M, M // 5)]:
            self.assertEqual(s.charge(0, M, P, F), M - min(P, F))
            self.assertEqual(s.charge(M, 0, P, F), M - s.eta - min(P, F))
            self.assertEqual(s.charge(2 * s.eta, 0, P, F), s.eta - min(P, F))
            self.assertEqual(s.charge(s.eta, 0, P, F), s.eta // 4 - min(P, F))

    def test_orientation(self):
        # Exhaust a small rational grid, checking the original square root
        # by squaring only after the sign check.
        for C, D in [(1, M), (M, 1), (M, 2 * M), (M // 2, M // 2)]:
            for P, F in [(0, 2 * M), (M // 4, M // 3), (2 * M, M)]:
                cost = s.charge(C, D, P, F)
                for q, e in [(0, 1), (Q(3, 5), Q(4, 5)), (Q(12, 13), Q(5, 13)), (1, 0)]:
                    for m in range(11):
                        v = Q(m, 10)
                        upper = cost + s.eta * q * q + (1 - v * v) * P + v * v * F
                        self.assertGreaterEqual(upper, 0)
                        self.assertGreaterEqual(
                            upper**2,
                            (C * q) ** 2 + (D * e) ** 2 + 2 * C * D * q * e * v,
                        )

    def test_bad_dual(self):
        for pair in [(0, M), (M, 0), (M, M - 1)]:
            with patch.object(s, "trial", return_value=pair), self.assertRaises(
                ArithmeticError
            ):
                s.charge(M, M, M, 2 * M)

    def test_polygon(self):
        pairs = list(s.both(0, list(s.edges()), s.p.normal_support(), [0, 100, 800]))
        # Circular perturbation at Z=0, Rayleigh mean d sqrt(pi/2).
        self.assertEqual(pairs[0][0], pairs[0][1])
        self.assertLess(s.R(pairs[0][0]) / M, s.rat(s.d) * (s.R.pi() / 2).sqrt())
        self.assertGreater(pairs[0][0], 17 * M // 100)
        for A, B in pairs:
            self.assertLess(abs(A - B), M // 1000)


if __name__ == "__main__":
    unittest.main()
