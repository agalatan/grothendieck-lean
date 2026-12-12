"""Light tests of the common angular direction. Agent-ID: codex-4db8 (#1289)."""

from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import orbit as o  # noqa: E402

R = o.R


class OrbitTests(unittest.TestCase):
    def close(self, a, b):
        self.assertTrue(abs(a-b) < R(1)/10**18, (a, b))

    def test_budgets(self):
        matrix, rows = o.rows()
        self.assertEqual(len(rows), 240)
        k = len(o.knots)
        self.assertEqual(k, 22)
        tu, ty, ta, tb, tab = o.ph.tails()
        u, a, b, c = matrix
        self.close(u+tu+o.reserve, o.ph.L)
        self.close(a+b+2*c+tab+2*o.reserve, o.ph.cost(R(1), R(1)))
        for j, s in enumerate(o.knots):
            v = sum(row[0]*row[8+j] for row in rows) + s*(ty+o.reserve)
            spread = sum(row[0]*row[8+k+j] for row in rows)
            self.close(v, o.ph.minus(s))
            self.close(v-spread, s*(104*o.n1/100+R(1)/90))
            for x in (R(0), R(9)/25, R(1)):
                true = o.real_price*s*x + o.ph.minus(s*(1-x))
                self.assertTrue(true + R(1)/10**18 > v-x*spread)

    def test_orientation(self):
        for a, b, c, d in [(1, 2, 1, 8), (6, -2, 3, 5), (1, 1, 2, -3)]:
            for j in range(32):
                theta = 2*R.pi()*j/32
                e, f = theta.cos(), theta.sin()
                gain = d*e**2-c*(a*e+b*f)**2
                bound = min(max(d, 0), max(d-R(c)*a*a/2, R(c)*b*b))
                self.assertTrue(gain < bound + R(1)/10**18)

    def test_reject(self):
        with patch.object(o, "real_price", R(2)):
            with self.assertRaisesRegex(ArithmeticError, "scaling bounds"):
                o.rows()
        with patch.object(o, "reserve", R(10)):
            with self.assertRaisesRegex(ArithmeticError, "knot slack"):
                o.rows()
        with patch.object(o, "knots", o.knots[:-1]):
            with self.assertRaisesRegex(ArithmeticError, "knot domain"):
                o.rows()


if __name__ == "__main__":
    unittest.main()
