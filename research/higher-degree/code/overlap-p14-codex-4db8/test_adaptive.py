"""Cross-check the varying-scale cover and its failure controls. Agent-ID: codex-4db8 (#1289)."""

from contextlib import redirect_stdout
from fractions import Fraction as Q
import importlib.util
import io
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

HERE = Path(__file__).resolve().parent


def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / (name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


prices = load("adaptive_prices")
driver = load("adaptive_replay")
angular = prices.angular


class AdaptiveTests(unittest.TestCase):
    def test_radius_moments(self):
        for l, h in [(Q(0), Q(1)), (Q(9, 10), Q(1)), (Q(0), Q(1, 2))]:
            rows = angular.rows(l, h)
            for j in range(4):
                exact = (h * h - l * l) * (1 + j * (1 + (h * h + l * l) / 2))
                self.assertLessEqual(exact, sum(z[j] for z in rows))
        with self.assertRaises(ArithmeticError):
            angular.rows(Q(1), Q(0))

    def test_price(self):
        with redirect_stdout(io.StringIO()):
            angular.intermediate(HERE / "prices82.txt")
            prices.main()

    def test_reject_bad_envelopes(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lines = (HERE / "adaptive_lines.txt").read_text().splitlines()
            bands = (HERE / "adaptive_bands.txt").read_text().splitlines()

            def reject(i, row, field, value, why):
                tables = [bands.copy(), lines.copy()]
                data = tables[i][row].split()
                data[field] = str(value)
                tables[i][row] = " ".join(data)
                for name, table in zip(["adaptive_bands", "adaptive_lines"], tables):
                    (root / (name + ".txt")).write_text("\n".join(table))
                with patch.object(prices, "HERE", root), self.assertRaisesRegex(
                    ArithmeticError, why
                ):
                    prices.main()

            reject(0, 0, 2, 994, "scale")
            reject(0, 0, 3, 200000, "even price")
            reject(0, 0, 4, 300000, "clipped price")
            reject(0, 0, 7, 0, "odd error sign")
            reject(0, 0, 8, 1, "even residual")
            reject(0, 1, 1, 1, "scalar error")
            reject(1, 0, 1, 201, "synchronization")
            reject(1, 1, 2, 36000, "slopes")
            reject(1, 1, -1, 1, "line data")
            reject(1, 9, 0, 999, "angular domain")

    def test_degenerate_trial(self):
        # A constant bound integrates to itself to within outward rounding.
        table = [(1000, [0], [1350])]
        costs = angular.price(table, Q(3, 10), [1, 0, 0, 0])
        self.assertTrue(all(Q(135, 100) <= x < Q(1350001, 1000000) for x in costs))

    def test_program(self):
        self.assertIn("rat_i(995,1000)", driver.support())
        self.assertNotIn("rat_i(1015,1000)", driver.support())
        self.assertIn("R(995)/1000", driver.exterior())
        cpp = driver.profiles()
        self.assertEqual(cpp.count("verify_transforms();"), 1)
        self.assertIn("line==n-1?2048", cpp)
        self.assertIn("rat_i(100489,1000000)", cpp)
        self.assertNotIn("I err=rat_i(143,100000)", cpp)


if __name__ == "__main__":
    unittest.main()
