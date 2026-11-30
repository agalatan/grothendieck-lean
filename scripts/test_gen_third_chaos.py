#!/usr/bin/env python3
"""Unit tests for `tools/gen_third_chaos.py`."""
from __future__ import annotations

import importlib.util
from pathlib import Path
import shutil
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location("gen_third_chaos", ROOT / "tools" / "gen_third_chaos.py")
assert SPEC is not None and SPEC.loader is not None
GEN = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(GEN)


class TestGenThirdChaos(unittest.TestCase):
    def test_repo_check_passes(self) -> None:
        self.assertEqual(GEN.run(ROOT, check=True), 0)

    def test_roundtrip_and_tamper_detection(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            troot = Path(tmp)
            shutil.copytree(ROOT / "data" / "third-chaos", troot / "data" / "third-chaos")
            self.assertEqual(GEN.run(troot, check=False), 0)
            self.assertEqual(GEN.run(troot, check=True), 0)

            # Corrupting a generated file makes --check fail
            row0 = troot / "Grothe" / "Chaos" / "Third" / "Rows" / "Row00.lean"
            row0.write_text(row0.read_text(encoding="utf-8") + "\n-- drift\n", encoding="utf-8")
            self.assertEqual(GEN.run(troot, check=True), 1)

            # Re-running without --check restores byte-for-byte match
            self.assertEqual(GEN.run(troot, check=False), 0)
            self.assertEqual(GEN.run(troot, check=True), 0)

            # Extra unexpected row file makes --check fail
            extra = troot / "Grothe" / "Chaos" / "Third" / "Rows" / "Row99.lean"
            extra.write_text("-- extra\n", encoding="utf-8")
            self.assertEqual(GEN.run(troot, check=True), 1)
            self.assertEqual(GEN.run(troot, check=False), 0)
            self.assertFalse(extra.exists())

            # Corrupting SHA256SUMS makes --check fail
            sha = troot / "data" / "third-chaos" / "SHA256SUMS"
            sha.write_text("0" * 64 + "  near_gauss.json\n", encoding="utf-8")
            self.assertEqual(GEN.run(troot, check=True), 1)


if __name__ == "__main__":
    unittest.main()
