"""Light tests of the radial certificate. Agent-ID: codex-4db8 (#1289)."""

from math import comb
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import phase as ph  # noqa: E402

R = ph.R
C = ph.h.C


class PhaseTests(unittest.TestCase):
    def close(self, a, b, places=18):
        self.assertTrue(abs(a-b) < R(1)/10**places, (a, b))

    def test_field(self):
        for r in [R(1)/3, R(4)/5, R(2)]:
            v = C(R(3)/5, R(4)/5)
            z = r*v
            t = r*r
            w = C(1, 2), C(-2, 1)
            u = C(-1, -3)
            a, e, f = [(i*w[0]+j*w[1])/1000 for i, j in [(207,44), (104,5), (8,106)]]
            b = w[0]*(t-1)+w[1].conjugate()*z**2/ph.p.sq2+a
            b += e*(t*t-4*t+2)/2 + f.conjugate()*z**2*(t-3)/ph.p.sq6
            val = (z*(ph.p.profile(t)+u)+b)*v.conjugate()
            cs = ph.coeffs(R(1), R(0))+ph.coeffs(R(0), R(1))[3:]
            W, _, B, x, y, d, h = [sum(a*r**k for k,a in enumerate(col)) for col in cs]
            m, n = [z0*v.conjugate() for z0 in w]
            self.close(val, W+r*u+C(x*m.real+d*n.real, y*m.imag+h*n.imag))
            self.close(B, r*(1+(t-2)/(20*ph.p.sq2)))

    def test_bernstein_and_moments(self):
        for l,u in [(ph.cut, R(1)/128), (R(3)/4, R(7)/8), (R(23)/4, R(6))]:
            w = ph.weights(l, u)
            m = ph.moments(l, u)
            for k in range(6):
                col = [R(int(j==k)) for j in range(6)]
                controls = ph.bernstein(col, l, u)
                self.close(sum(a*b for a,b in zip(w,controls)), m[k], 24)
                for t in (R(0), R(1)/3, R(1)):
                    result = sum(a*comb(5,i)*t**i*(1-t)**(5-i) for i,a in enumerate(controls))
                    self.close(result, (l+(u-l)*t)**k)

    def test_radial_bounds(self):
        self.close(ph.radial_bounds(), ph.p.profile(R(0)))
        self.close(ph.gram([1,0,-1], [1,0,-1], [1,1,2]), 1)
        with self.assertRaisesRegex(ArithmeticError, "odd product"):
            ph.gram([1], [0,1], [1,1])
        with patch.object(ph.p, "be", R(0)):
            with self.assertRaisesRegex(ArithmeticError, "radial profile"):
                ph.radial_bounds()
        with patch.object(ph.p, "n3", R(1)/10):
            with self.assertRaisesRegex(ArithmeticError, "perturbation norms"):
                ph.radial_bounds()

    def test_gaussian_columns(self):
        # Recover I + GᵀG and the squared minus norm from the actual columns.
        m = [1,1,2,6,24,120]
        for x,y in [(1,0), (0,1), (1,1)]:
            _, _, B, c, d = ph.coeffs(R(x), R(y))
            self.close(ph.gram(B,B,m), 1+R(1)/400)
            expected = x*x + y*y + sum((a*x+b*y)**2 for a,b in
                                        [(207,44), (104,5), (8,106)])*R(1)/10**6
            self.close((ph.gram(c,c,m)+ph.gram(d,d,m))/2, expected)

    def test_partition(self):
        bins = list(ph.radial())
        self.assertEqual(len(bins), 240)
        self.assertTrue(all(b[0]>0 and b[10]>0 for b in bins))
        self.close(sum(b[0] for b in bins), (-ph.cut**2).exp()-R(-36).exp())
        ph.exterior(bins)
        with self.assertRaisesRegex(ArithmeticError, "angular"):
            ph.exterior([row[:8]+[R(4), R(0), row[10]] for row in bins])

    def test_price(self):
        self.assertEqual(len(ph.knots), 14)
        self.assertEqual(ph.knots[0], R(0))
        self.assertEqual(ph.knots[-1], R(9)/16)
        for p in ph.knots:
            self.close(ph.minus(p), ph.p.minus([p.sqrt()]+[R(0)]*8)[0])
        x, y = R(2)/3, R(-4)/5
        a, b = ph.cost(R(1), R(0)), ph.cost(R(0), R(1))
        c = ph.cost(R(1), R(1))-a-b
        self.close(ph.cost(x, y), a*x*x+b*y*y+c*x*y)

    def test_obstruction(self):
        ph.obstruction()


if __name__ == "__main__":
    unittest.main()
