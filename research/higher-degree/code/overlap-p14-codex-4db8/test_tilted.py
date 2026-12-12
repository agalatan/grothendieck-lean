#!/usr/bin/env python3
"""Regression checks for the tilted comparison. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
from fractions import Fraction as Q
from pathlib import Path
import unittest

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("replay", HERE / "tilted_replay.py")
replay = importlib.util.module_from_spec(spec)
spec.loader.exec_module(replay)
t = replay.tilt


class TiltedTests(unittest.TestCase):
    def test_tangent(self):
        cost = t.penalty()
        self.assertTrue(cost.overlaps(t.R(2943717) / 10**9))
        # The same tangent cannot be charged at the unscaled price.
        saved = t.LAM
        try:
            t.LAM = Q(1)
            with self.assertRaisesRegex(ArithmeticError, "slope payment"):
                t.penalty()
        finally:
            t.LAM = saved

    def test_bands(self):
        with (HERE / "tilted_bands.txt").open() as f:
            last = 0
            for _ in range(t.BANDS):
                head = t.d.pr.integers(f)
                ends = [t.d.pr.integers(f) for _ in range(2)]
                self.assertEqual(last, head[0])
                t.verify(head, ends)
                last = head[1]
                high = head[:]
                high[4] += 1000
                with self.assertRaisesRegex(ArithmeticError, "clipped charge"):
                    t.verify(high, ends)
                for index in (7, 8):
                    small = head[:]
                    small[index] = 1
                    with self.assertRaisesRegex(ArithmeticError, "residual"):
                        t.verify(small, ends)
            self.assertEqual(last, 490)
            self.assertFalse(f.read().strip())

    def test_node_correction(self):
        x, y = Q(".485"), Q(".490")
        s = Q(11, 19)
        a = (1 - s) * x + s * y
        cost = (1 - s) * (x * x - a * a) + s * (y * y - a * a)
        self.assertEqual(cost, s * (1 - s) * (y - x) ** 2)
        self.assertGreater(cost, 0)
        self.assertLessEqual(cost, (y - x) ** 2 / 4)

    def test_profile_columns(self):
        src = replay.profiles()
        self.assertIn('RowSpec{"0.6000",6000,635202,64727,-42775,-25520,4240,2048,500000}', src)
        self.assertIn("Z[0]+rat(207)*Z[2]+rat(104)*Z[3]+rat(8)*Z[4]", src)
        self.assertIn("Z[1]+rat(44)*Z[2]+rat(5)*Z[3]+rat(106)*Z[4]", src)
        self.assertIn("for(int j=0;j<16;j++){", src)
        self.assertIn("for(int k=0;k<15;k++){", src)


if __name__ == "__main__":
    unittest.main()
