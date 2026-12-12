"""Light tests of the interaction replay. Agent-ID: codex-4db8 (#1289)."""

from fractions import Fraction
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import interact as h  # noqa: E402

R = h.R


class InteractionTests(unittest.TestCase):
    def test_equal_totals(self):
        p, q, *costs = h.data()
        self.assertEqual(len(costs), 16)
        f = [row[6] for row in h.X]
        g = [row[0]**2 for row in h.Y]
        a = p*(f[0]*g[0]+f[1]*g[1])+q*(f[2]*g[3]+f[3]*g[2])
        b = p*(f[0]*g[1]+f[1]*g[0])+q*(f[2]*g[2]+f[3]*g[3])
        self.assertTrue(abs(a-b) < R(1)/10**25)
        self.assertTrue(abs(p+q-1) < R(1)/10**30)
        self.assertFalse(h.q.overlaps(h.p.q))

    def test_all_residuals(self):
        gamma = [v for v, _ in h.interactions()]
        rem = {(i, j): v for (i, j, _), (v, _) in zip(h.RESIDUALS, h.residuals())}
        self.assertEqual(list(rem), [(1, 2), (2, 2), (3, 1), (3, 2), (3, 3)])
        for i, x in enumerate(h.X):
            for j, y in enumerate(h.Y):
                for k in range(16):
                    diff = ((k//4 == i)-(k//4 == 0))*((k%4 == j)-(k%4 == 0))
                    correction = sum(
                        c[k]*Fraction((x[6+r//2]-h.X[0][6+r//2])*y[r%2]**2, 10**12)
                        for r, c in enumerate(gamma)
                    )
                    self.assertEqual(diff-correction, rem.get((i, j), [0]*16)[k])

    def test_degenerate_basis(self):
        with self.assertRaisesRegex(ArithmeticError, "coordinates"):
            h.coordinates([(1, 1), (2, 2)], 0, 1)

    def test_polynomials(self):
        co = list(h.coefficients())
        self.assertEqual(len(co), 24*121)
        for x, y in [(R(-41)/100, R(0)), (R(3)/7, R(-2)/5), (R(-6), R(6))]:
            fields = h.fields(x, y)
            for k, f in enumerate(fields):
                for j, target in enumerate((f.real, f.imag, abs(f)**2)):
                    start = 121*(3*k+j)
                    t = sum(a*x**(i//11)*y**(i%11)
                            for i, a in enumerate(co[start:start+121]))
                    self.assertTrue(abs(t-target) < R(1)/10**7)

    def test_gaussian_moments(self):
        for horizontal, expected in [(True, 4120), (False, 2096)]:
            bins = list(h.bins(horizontal))
            self.assertEqual(len(bins), expected)
            factor = 1 if horizontal else 2
            target = R(1)
            for k in range(0, 11, 2):
                value = factor*sum(row[k]*row[11] for row in bins)
                self.assertTrue(abs(value-target) < R(1)/10**7)
                target *= R(k+1)/2

    def test_endpoints(self):
        for x in (R(0), R(-3)/7, R("1.2 +/- 0.1"), R(1)/10**500):
            a, b = map(float.fromhex, h.cell(x).split())
            self.assertTrue(R(a) <= x and x <= R(b))


if __name__ == "__main__":
    unittest.main()
