"""Light checks for pairing.py. Agent-ID: codex-4db8 (#1289)."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pairing as p  # noqa: E402

R, C = p.R, p.C


def reference(x, y):
    """Use complex arithmetic directly, without the Cartesian continuation."""
    z = C(x, y)
    T = x**2 + y**2
    l = (T - 2) / p.sq2
    l5 = (T**2 - 6 * T + 6) / p.sq12
    l2 = (T**2 - 4 * T + 2) / 2
    W = z * p.profile(T) + p.q * (1 - p.bA * (T - 1) - p.bB * z**2 / p.sq2)
    E = (z, z.conjugate(), z * l, z.conjugate() * l, z**3 / p.sq6, z * l5)
    F = [
        z * (1 + l / 20),
        z.conjugate() * (1 + 3 * l / 40) / p.n2.sqrt(),
        z * (l + R(9) / 20 + 7 * l5 / 100) / p.n3.sqrt(),
    ]
    F += [
        v / p.P.sqrt()
        for v in (1, z**2 / p.sq2, T - 1, z**2 * (T - 3) / p.sq6,
                  z.conjugate()**2 / p.sq2, l2)
    ]
    Y = C(0, 1) * sum(v * f for v, f in zip(p.coeff, F))
    result = []
    for row in (p.x0, p.x1):
        w, d = row[-2:]
        a, b, c = [(i * w + j * d) / 1000 for i, j in [(207, 44), (104, 5), (8, 106)]]
        X = sum(v * f for v, f in zip(row, E)) + w * (T - 1) + d * z**2 / p.sq2
        A = W + X + a + b * l2 + c * z**2 * (T - 3) / p.sq6
        for B in (C(0), Y):
            tangent = 2 * (W.conjugate() * A).real / abs(W)
            result.append((-T).exp() * (abs(A + B) + abs(A - B) - tangent) / R.pi())
    return result


class PairingTests(unittest.TestCase):
    def test_cartesian_forms(self):
        for x, y in [(R(0), R(0)), (R(3) / 5, R(-7) / 8), (R(-2) / 3, R(4) / 7)]:
            actual = p.evaluate(x, y)
            self.assertEqual(len(actual), 4)
            for u, v, w in zip(actual, reference(x, y), p.evaluate(x, -y)):
                self.assertTrue(abs(u - v) < R(1) / 10**20)
                self.assertTrue(abs(u - w) < R(1) / 10**20)

    def test_zero_of_base(self):
        self.assertIsNone(p.evaluate(C(-p.b0), C(0), check=True))

    def test_matching_threshold(self):
        gain = p.C0 + p.C1 + p.D2 + R(3) / 1000
        with self.assertRaisesRegex(ArithmeticError, "excess"):
            p.certify(gain, [R(0)] * 4, [R(0)] * 4)

    def test_fixed_margins_and_omissions(self):
        for i in range(4):
            omitted = [R(0)] * 4
            omitted[i] = R(1)
            with self.assertRaisesRegex(ArithmeticError, "fixed"):
                p.certify(R(1), [R(0)] * 4, omitted)

    def test_missing_data(self):
        for omitted in ([R(0)] * 3, [R(-1)] * 4):
            with self.assertRaisesRegex(ArithmeticError, "omissions"):
                p.certify(R(1), [R(0)] * 4, omitted)


if __name__ == "__main__":
    unittest.main()
