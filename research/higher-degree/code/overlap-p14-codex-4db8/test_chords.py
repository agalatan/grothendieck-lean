#!/usr/bin/env python3
"""Check the tilted support replay boundaries. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
from pathlib import Path
import unittest

HERE = Path(__file__).resolve().parent


def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / (name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


chords = load("chords")


class ChordTests(unittest.TestCase):
    def test_partition(self):
        # The three step sizes meet exactly, including the last 128-step slab.
        cuts = [*range(5120, 8320, 64), *range(8320, 9216, 128), *range(9216, 13569, 256)]
        rows = [f"CERT {a} {b} 1" for a, b in zip(cuts, cuts[1:])]
        self.assertEqual(chords.check_cover(rows), 74)
        for i in range(len(rows)):
            with self.assertRaises(ArithmeticError):
                chords.check_cover(rows[:i] + rows[i+1:])
            with self.assertRaises(ArithmeticError):
                chords.check_cover(rows[:i+1] + rows[i:])

    def test_refusals(self):
        for row in ("BAD 8192 13568 1", "CERT 8192 13568 0", "CERT 8192 13568 2",
                    "CERT 8192 13569 1", "CERT 8192 8192 1"):
            with self.assertRaises(ArithmeticError):
                chords.check_cover(["CERT 5120 8192 9", row])

    def test_parameters(self):
        tilted = load("tilted")
        gram = chords.gram()
        self.assertIn("6000," + ",".join(map(str, tilted.ROW)) + ",", gram)
        for row in tilted.G:
            self.assertIn("{" + ",".join(map(str, row)) + "}", gram)
        src = (HERE / "chords.cpp").read_text()
        for row in tilted.CLIP:
            self.assertIn("{" + ",".join(map(str, row)) + "}", src)
        self.assertIn("n.u[26]=-(Y*f0);n.v[26]=X*f0;", gram)
        chords.check_tail()

    def test_tilt_preserved(self):
        kernel = chords.solver()
        charge = kernel[kernel.index("Tri charge("):kernel.index("struct Direction")]
        self.assertIn("z=base", charge)
        self.assertIn("z[0]=z[0]-q;", charge)
        self.assertNotIn("z[0]=-q;", charge)
        self.assertIn("base=tilted_price(pf.q,lo,hi,k);", kernel)


if __name__ == "__main__":
    unittest.main()
