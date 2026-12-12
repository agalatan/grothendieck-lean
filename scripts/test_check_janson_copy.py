#!/usr/bin/env python3
"""Regressions of check_janson_copy.py on small synthetic trees; no Lean invocation is needed."""
import contextlib
import importlib.util
import io
from pathlib import Path
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("check_janson_copy.py")
SPEC = importlib.util.spec_from_file_location("check_janson_copy", SCRIPT)
CHECKER = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(CHECKER)

ORIGINAL_A = """import Chaos.Core.B

/-!
# Module A

Body of the doc.
-/

namespace Chaos.Core.Entropy

theorem a : True := trivial

end Chaos.Core.Entropy
"""

COPY_A = """import Grothe.RealOpaque
import Grothe.Janson.B

/-!
# Module A

Copied from `janson-chaos/Chaos/Core/A.lean` (namespace `Chaos.Core` renamed
`Grothe.Janson`) so that the main proof uses no separate package; the package `janson-chaos/`
stays the reference for the article.

Body of the doc.
-/

namespace Grothe.Janson.Entropy

theorem a : True := trivial

end Grothe.Janson.Entropy
"""

ORIGINAL_B = """import Mathlib

open MeasureTheory

namespace Chaos.Core

end Chaos.Core
"""

COPY_B = """import Mathlib

/-!
# Module B

Copied from `janson-chaos/Chaos/Core/B.lean` (namespace `Chaos.Core` renamed
`Grothe.Janson`) so that the main proof uses no separate package; the package `janson-chaos/`
stays the reference for the article.
-/

open MeasureTheory

namespace Grothe.Janson

end Grothe.Janson
"""


class CheckJansonCopyTests(unittest.TestCase):
    def tree(self, root, copies):
        for name, text in copies.items():
            (root / CHECKER.COPY).mkdir(parents=True, exist_ok=True)
            (root / CHECKER.COPY / name).write_text(text, encoding="utf-8")
        (root / CHECKER.ORIGINAL).mkdir(parents=True, exist_ok=True)
        (root / CHECKER.ORIGINAL / "A.lean").write_text(ORIGINAL_A, encoding="utf-8")
        (root / CHECKER.ORIGINAL / "B.lean").write_text(ORIGINAL_B, encoding="utf-8")

    def run_main(self, root):
        stdout, stderr = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
            code = CHECKER.main(["--root", str(root)])
        return code, stdout.getvalue()

    def test_faithful_copies_pass(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.tree(root, {"A.lean": COPY_A, "B.lean": COPY_B})
            code, out = self.run_main(root)
            self.assertEqual(code, 0, out)
            self.assertIn("OK: the 2 modules", out)

    def test_drifted_copy_fails_with_diff(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            drifted = COPY_A.replace("theorem a : True := trivial", "theorem a : True := by trivial")
            self.tree(root, {"A.lean": drifted, "B.lean": COPY_B})
            code, out = self.run_main(root)
            self.assertEqual(code, 1)
            self.assertIn("MISMATCH A.lean", out)
            self.assertIn("-theorem a : True := trivial", out)
            self.assertIn("+theorem a : True := by trivial", out)
            self.assertNotIn("MISMATCH B.lean", out)

    def test_copy_without_original_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.tree(root, {"A.lean": COPY_A, "C.lean": "import Mathlib\n"})
            code, out = self.run_main(root)
            self.assertEqual(code, 1)
            self.assertIn("MISMATCH C.lean", out)

    def test_other_renames_are_not_normalised(self):
        # Only import/namespace/end lines are renamed: a reference in a proof body must match exactly.
        text = COPY_B.replace("open MeasureTheory", "open MeasureTheory Grothe.Janson")
        self.assertIn("Grothe.Janson", CHECKER.normalise(text, "B.lean"))

    def test_repository_copy_matches(self):
        root = SCRIPT.parent.parent
        if not (root / CHECKER.COPY).is_dir():
            self.skipTest("no Grothe/Janson in this checkout")
        self.assertEqual(CHECKER.check(root), [])


if __name__ == "__main__":
    unittest.main()
