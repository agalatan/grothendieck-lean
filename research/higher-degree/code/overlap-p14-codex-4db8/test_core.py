#!/usr/bin/env python3
"""Check the rank and sign conventions in CORE.md. Agent-ID: codex-4db8 (#1289)."""
from fractions import Fraction as F
import importlib.util
import itertools
from pathlib import Path
import re
import unittest

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("core", HERE / "core.py")
core = importlib.util.module_from_spec(spec)
spec.loader.exec_module(core)


class CoreTests(unittest.TestCase):
    def test_slabs(self):
        rows = ["RANK 8", "CERT local 0 1"] + [
            f"CERT global {j} {j+2}" for j in range(0, 30, 2)]
        core.check(rows)
        for bad in (rows[1:], rows[2:], rows[:-1], rows[::-1], rows + rows,
                    [rows[0], "CERT local 0 2", *rows[2:]],
                    [*rows[:2], "CERT global 1 2", *rows[3:]]):
            with self.assertRaises(ArithmeticError):
                core.check(bad)

    def test_price(self):
        p = core.price()
        self.assertIn("a[0] = tau;", p)
        self.assertIn("a[pairno(7+i,0)] = h[i]/I(2);", p)
        self.assertIn("sqrti(sq(b)+sq(capOmega))", p)
        self.assertIn("sq_j(phi).c[2].abs_hi()", p)
        for old in ("ferr", "sqt", "t*h[i]"):
            self.assertNotIn(old, p)
        core.chords.check_tail()

    def test_spectrum(self):
        # Independent exact check of the four 2-by-2 Gram blocks.
        raw = (HERE / "core.cpp").read_text().split("WE[8][9]={")[1].split("};")[0]
        rows = [[F(int(x), 256) for x in line.split(",")]
                for line in re.findall(r"\{([0-9,-]+)\}", raw)]
        self.assertEqual(list(map(len, rows)), [8]*4 + [9]*4)
        for x, y in zip(rows[::2], rows[1::2]):
            a, b = sum(t*t for t in x), sum(t*t for t in y)
            c = sum(v*w for v, w in zip(x, y))
            self.assertGreater(min(a, b) - abs(c), F(97, 100))
            self.assertLess(max(a, b) + abs(c), 1)

    def test_pullback(self):
        # Exact scalar feature in each of four characters, with a nonzero
        # cross term and a genuine Gram error on the leading entry.
        feature = [F(3, 5), F(-7, 9), F(1, 2), F(-2, 5)]
        m = [F(-1, 7), F(2, 3), F(5, 6), F(-3, 4)]
        v = [F(2, 7), F(-1, 9), F(1, 20), F(4, 17)]
        w, err = F(7, 8), F(1, 100)
        folded = 4*sum(x*x*((a-w*t)**2 + err*(1+t*t))
                       for x, a, t in zip(v, feature, m))
        total = 0
        for s, t in itertools.product((-1, 1), repeat=2):
            z = [a*b for a, b in zip(v, [1, s, t, s*t])]
            d = sum(x*r for x, r in zip(z, m))
            u = sum(x*r for x, r in zip(z, feature))
            total += (u-d*w)**2 + err*(d*d + sum(x*x for x in z))
        self.assertEqual(folded, total)


if __name__ == "__main__":
    unittest.main()
