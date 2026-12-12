#!/usr/bin/env python3
"""Regression checks for the two-chord proof. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location("axes", Path(__file__).with_name("axes.py"))
axes = importlib.util.module_from_spec(spec)
spec.loader.exec_module(axes)


class TwoChordTests(unittest.TestCase):
    def test_partition(self):
        rows = [f"CERT {a} {a+64} 2 1" for a in range(4096, 5120, 64)]
        self.assertEqual(axes.check(rows), 48)
        for bad in (rows[1:], rows[:-1], rows[:3] + rows[4:], rows[:5] + rows[4:]):
            with self.assertRaises(ArithmeticError):
                axes.check(bad)

    def test_both_chords_required(self):
        for counts in ("1 0", "0 1", "1 -1", "0 0"):
            with self.assertRaises(ArithmeticError):
                axes.check([f"CERT 4096 5120 {counts}"])

    def test_price(self):
        src = axes.price()
        self.assertIn("sq(rat_i(lower,1000))", src)
        self.assertIn("sq(rat_i(upper,1000))", src)
        self.assertIn("slope = slope+v/(x+y);", src)
        self.assertIn("intercept = intercept+v*l*hiSq/((x+b)*(y+b)*(x+y));", src)
        self.assertIn("a[0] = intercept+tau*sqt;", src)

    def test_same_interval_acceptance(self):
        for get in (lambda s: s[:s.index("struct Direction")],
                    lambda s: s[s.index(" bool boxes("):]):
            self.assertEqual(get(axes.solver()), get(axes.chords.solver()))


if __name__ == "__main__":
    unittest.main()
