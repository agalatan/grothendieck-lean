"""Regression tests for the half-tilt certificate renderer. Agent-ID: codex-4db8."""
import contextlib
import io
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import gen_half_tilt as gen


class HalfTiltTests(unittest.TestCase):
    def test_round_trip_and_read_only_failures(self):
        with tempfile.TemporaryDirectory() as work, contextlib.redirect_stdout(io.StringIO()):
            target = Path(work)
            gen.check_or_write(False, target)
            gen.check_or_write(True, target)
            proof = target / "HalfTiltSectorPanelSixProof00.lean"
            old = proof.read_bytes()
            proof.write_bytes(old + b"\n")
            with self.assertRaisesRegex(SystemExit, proof.name):
                gen.check_or_write(True, target)
            self.assertEqual(proof.read_bytes(), old + b"\n")
            proof.write_bytes(old)
            extra = target / "HalfTiltSectorPanelPeakProof09.lean"
            extra.write_bytes(b"")
            with self.assertRaisesRegex(SystemExit, extra.name):
                gen.check_or_write(True, target)
            extra.unlink()
            radial = target / "HalfTiltRadialData.lean"
            radial.unlink()
            with self.assertRaisesRegex(SystemExit, radial.name):
                gen.check_or_write(True, target)
            self.assertFalse(radial.exists())

    def test_stein_input(self):
        # codex-c71e, #1309. Reject unusable witnesses before generating Lean.
        raw = (gen.DATA / "stein.json").read_bytes()
        with tempfile.TemporaryDirectory() as work, patch.object(gen, "DATA", Path(work)):
            for field, index, value in [("poly", -1, 0), ("knots", 1, 0),
                                        ("values", 0, 0.1), ("cell", 0, 1)]:
                with self.subTest(field=field), self.assertRaises(ValueError):
                    groups = json.loads(raw)
                    groups[0]["tests"][0][field][index] = value
                    (gen.DATA / "stein.json").write_text(json.dumps(groups))
                    gen.render_stein()
            groups = json.loads(raw)
            groups[0]["tests"].pop()
            (gen.DATA / "stein.json").write_text(json.dumps(groups))
            with self.assertRaisesRegex(ValueError, "incomplete Stein cover"):
                gen.render_stein()

    def test_numeric_fields(self):
        for bad in ["2/4", "1 + 1", "3/-4", 1.0]:
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                gen.rational(bad)
        for bad in [True, "2", 1.0]:
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                gen.integer(bad)
        with self.assertRaises(ValueError):
            gen.natural(-1)


if __name__ == "__main__":
    unittest.main()
