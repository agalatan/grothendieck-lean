#!/usr/bin/env python3
"""Tests of tools/gen_upper_weighted.py: it writes and deletes only files it generated."""
import contextlib
import importlib.util
import io
from pathlib import Path
import shutil
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("gen_upper_weighted", ROOT / "tools/gen_upper_weighted.py")
GEN = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(GEN)


class OwnershipTest(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        shutil.copytree(ROOT / "data/upper-weighted", self.tmp / "data/upper-weighted")
        self.out = self.tmp / GEN.REL_OUT

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def run_gen(self, *args):
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()) as err:
            code = GEN.main(["--root", str(self.tmp), *args])
        return code, err.getvalue()

    def test_fresh_write_then_check(self):
        self.assertEqual(self.run_gen()[0], 0)
        self.assertEqual(self.run_gen("--check")[0], 0)
        self.assertEqual(len(list(self.out.glob("*.lean"))), 37)

    def test_handwritten_file_is_kept(self):
        self.run_gen()
        helper = self.out / "Handwritten.lean"
        helper.write_text("-- mine\n")
        code, err = self.run_gen()
        self.assertEqual(code, 1)
        self.assertIn("refusing to remove unowned", err)
        self.assertEqual(helper.read_text(), "-- mine\n")
        self.assertEqual(self.run_gen("--check")[0], 1)

    def test_unmarked_output_is_not_overwritten(self):
        self.run_gen()
        plan = self.out / "Plan.lean"
        plan.write_text("-- edited by hand\n")
        code, err = self.run_gen()
        self.assertEqual(code, 1)
        self.assertIn("refusing to overwrite unowned", err)
        self.assertEqual(plan.read_text(), "-- edited by hand\n")

    def test_stale_generated_file_is_removed(self):
        self.run_gen()
        stale = self.out / "QuarticHead99.lean"
        stale.write_text(f"/-! {GEN.MARKER} -/\n")
        self.assertEqual(self.run_gen("--check")[0], 1)
        self.assertEqual(self.run_gen()[0], 0)
        self.assertFalse(stale.exists())

    def test_symlinks_are_refused(self):
        self.run_gen()
        final = self.out / "Final.lean"
        target = self.tmp / "elsewhere.lean"
        target.write_text(final.read_text())
        final.unlink()
        final.symlink_to(target)
        self.assertEqual(self.run_gen()[0], 1)
        self.assertTrue(final.is_symlink())
        shutil.rmtree(self.out)
        real = self.tmp / "real-cert"
        real.mkdir()
        self.out.symlink_to(real)
        code, err = self.run_gen()
        self.assertEqual(code, 1)
        self.assertIn("refusing to write under", err)
        self.assertEqual(list(real.iterdir()), [])


if __name__ == "__main__":
    unittest.main()
