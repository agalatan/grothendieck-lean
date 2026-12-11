"""Cross-check the row 0.8200 inputs. Agent-ID: codex-4db8 (#1289)."""
import ast
from contextlib import redirect_stdout
import importlib.util
import io
import json
from pathlib import Path
import unittest
from unittest.mock import patch

HERE = Path(__file__).resolve().parent


def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / (name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


angular = load("angular82")
driver = load("intermediate_replay")
prices = load("projected_prices")


class CertificateTests(unittest.TestCase):
    def test_bands_agree(self):
        syntax = ast.parse((HERE / "intermediate.py").read_text())
        [bands] = [ast.literal_eval(node.value) for node in syntax.body
                   if isinstance(node, ast.Assign) and len(node.targets) == 1
                   and getattr(node.targets[0], "id", None) == "BANDS"]
        inc = (HERE / "intermediate_profiles.inc").read_text()
        literal = inc.split("const int bands[6][4]=")[1].split(";")[0]
        self.assertEqual(json.loads(literal.replace("{", "[").replace("}", "]")),
                         [list(band) for band in bands])
        self.assertEqual([band[1] for band in bands], angular.ENDPOINTS)
        self.assertEqual([band[0] for band in bands], [0] + angular.ENDPOINTS[:-1])
        self.assertEqual(angular.ENDPOINTS[-1], 317)

    def test_transforms(self):
        rows = (HERE / "t82.txt").read_text().splitlines()
        self.assertEqual(len(rows), 33)
        for row in rows:
            values = list(map(int, row.split()))
            self.assertEqual(len(values), 22)
            self.assertGreater(values[0], 0)
            self.assertTrue(all(abs(v) < 2**63 for v in values))

    def test_prices(self):
        with redirect_stdout(io.StringIO()):
            angular.check()
            prices.main()
        with self.assertRaises(ArithmeticError):
            prices.exp_negative(prices.Q(26))

    def test_reject_bad_envelopes(self):
        rows = (HERE / "prices82.txt").read_text().splitlines()

        def reject(table, error):
            with self.assertRaisesRegex(ArithmeticError, error), redirect_stdout(io.StringIO()):
                with patch.object(Path, "open", return_value=io.StringIO("\n".join(table))):
                    angular.check()

        for index, value, error in [(0, "0", "radial"), (2, "7", "format"),
                                    (3, "19000", "slopes"), (10, "1", "line data"),
                                    (12, "240", "crossings")]:
            with self.subTest(index=index):
                first = rows[0].split()
                first[index] = value
                reject([" ".join(first)] + rows[1:], error)
        # Shift all eight intercepts equally, preserving every crossing.
        first = rows[0].split()
        first[11:] = [str(int(x) + 10000) for x in first[11:]]
        reject([" ".join(first)] + rows[1:], "budget")
        reject(rows[:-1], "missing")
        reject(rows + rows[:1], "extra")

    def test_require_unique_patch(self):
        for text in ("", "aa"):
            with self.assertRaises(ValueError):
                driver.replace(text, [("a", "b")])
        self.assertEqual(driver.replace("ab", [("a", "z")]), "zb")


if __name__ == "__main__":
    unittest.main()
