"""Negative controls for the phase-penalty certificate. Agent-ID: codex-c71e, #1315."""
from functools import cache
from importlib.util import module_from_spec, spec_from_file_location
import json
from pathlib import Path
import unittest
from unittest.mock import patch

HERE = Path(__file__).resolve().parent
spec = spec_from_file_location("phase_residual", HERE / "verify.py")
proof = module_from_spec(spec)
spec.loader.exec_module(proof)


class Checks(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        proof.support["check_planes"] = cache(proof.support["check_planes"])
        proof.middle(json.loads((HERE / "grid.json").read_bytes()))

    def setUp(self):
        self.grid = json.loads((HERE / "grid.json").read_bytes())

    def test_no_phase_penalty(self):
        for _, cells in self.grid:
            for cell in cells:
                if cell[-1] == 1:
                    cell[-1] = 0
        with self.assertRaisesRegex(AssertionError, "insufficient clearance"):
            proof.middle(self.grid)

    def test_no_norm_penalty(self):
        for _, cells in self.grid:
            for cell in cells:
                if cell[-1] == 2:
                    cell[-1] = 0
        with self.assertRaisesRegex(AssertionError, "insufficient clearance"):
            proof.middle(self.grid)

    def test_zero_remote_norm(self):
        self.grid[0][1][0][1] = 0
        with self.assertRaisesRegex(AssertionError, "positive remote norm"):
            proof.middle(self.grid)

    def test_incomplete_strip(self):
        self.grid[0][1][-1][0] -= 1
        with self.assertRaisesRegex(AssertionError, "incomplete strip"):
            proof.middle(self.grid)

    def test_excess_weight(self):
        self.grid[0][1][0][3] = 1000
        with self.assertRaisesRegex(AssertionError, "invalid weights"):
            proof.middle(self.grid)

    def test_insufficient_annulus_price(self):
        with patch.object(proof, "PRICE", proof.Q(".378")):
            with self.assertRaisesRegex(AssertionError, "annulus price"):
                proof.residual()

    def test_low_dilation(self):
        with patch.object(proof, "BANDS", proof.BANDS.replace("1.005759", "1.000000", 1)):
            with self.assertRaisesRegex(AssertionError, "insufficient dilation"):
                proof.high()

    def test_no_high_blend(self):
        with patch.object(proof, "BLEND", proof.Q(0)):
            with self.assertRaisesRegex(AssertionError, "upper band fails"):
                proof.high()

    def test_excess_norm_penalty(self):
        with patch.object(proof, "NORM", proof.Q(".0065")):
            with self.assertRaisesRegex(AssertionError, "norm penalty"):
                proof.residual()


if __name__ == "__main__":
    unittest.main()
