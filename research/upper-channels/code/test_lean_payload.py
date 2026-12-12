#!/usr/bin/env python3
"""Tests of lean_payload.py and of the selector replay's comparison with the live upper files. Agent-ID: claude-b9ee.

    python3 research/upper-channels/code/test_lean_payload.py [--sources DIR]

Without --sources the pinned copies are read from git (commit SIX of fetch_sources.sh). With --sources (a directory
prepared by fetch_sources.sh) and python-flint installed, it also runs the end-to-end six-column replay of
angular-selector-transfer-codex-a7c4/verify.py on the live tree and on a tree with one coefficient changed.
"""
import argparse
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SIX = "f6620f3b6bb3a8defc0ab37569eb744e4afa4726"
sys.path.insert(0, str(HERE))
from lean_payload import LIVE, MOVED, payload, read_moved, same_payload  # noqa: E402

SOURCES = None


def pinned(path):
    return subprocess.run(["git", "-C", str(ROOT), "show", f"{SIX}:{path}"], check=True, capture_output=True,
                          text=True).stdout


NUMERAL = re.compile(r"(?<![\w.])(\d+)(?![\w.])")


def mutate(text, after="def "):
    """Add 1 to the first numeric literal of code (not a comment, not part of a name) at or after the first line
    starting with `after`: a coefficient of the data, the change a corrupted payload would show."""
    lines = text.splitlines(keepends=True)
    depth, started = 0, False
    for i, line in enumerate(lines):
        started = started or line.startswith(after)
        code, j = "", 0
        while j < len(line):                       # drop block and line comments
            if depth == 0 and line.startswith("--", j):
                break
            if line.startswith("/-", j):
                depth += 1; j += 2; code += "  "; continue
            if depth and line.startswith("-/", j):
                depth -= 1; j += 2; code += "  "; continue
            code += line[j] if depth == 0 else " "; j += 1
        m = NUMERAL.search(code) if started and payload(line) else None
        if m:
            lines[i] = line[:m.start()] + str(int(m.group(1)) + 1) + line[m.end():]
            return "".join(lines), m.group(1)
    raise AssertionError("no numeric literal")


class PayloadTests(unittest.TestCase):
    def test_live_files_have_the_pinned_payload(self):
        for old in ("Grothe/UpperSix/Haagerup/Data/OverlapData.lean", "Grothe/UpperSix/Haagerup/Parameters.lean"):
            with self.subTest(path=old):
                live = read_moved(ROOT, old, git_root=ROOT)
                self.assertNotEqual(live, pinned(old))          # bytes differ: imports and namespaces moved
                self.assertTrue(same_payload(live, pinned(old)))

    def test_one_coefficient_mutation_is_rejected(self):
        for old in ("Grothe/UpperSix/Haagerup/Data/OverlapData.lean", "Grothe/UpperSix/Haagerup/Parameters.lean"):
            with self.subTest(path=old):
                live = read_moved(ROOT, old, git_root=ROOT)
                mutated, literal = mutate(live)
                self.assertTrue(literal.isdigit())
                self.assertFalse(same_payload(mutated, pinned(old)))

    def test_live_paths_exist(self):
        for old, new in LIVE.items():
            txt = read_moved(ROOT, old, git_root=ROOT)
            self.assertTrue(len(txt) > 0, f"{MOVED}:{new}")


@unittest.skipUnless(SOURCES is not None or "--sources" in sys.argv, "needs --sources and python-flint")
class ReplayTests(unittest.TestCase):
    def replay(self, root):
        sys.path.insert(0, str(HERE / "angular-selector-transfer-codex-a7c4"))
        import verify
        saved = verify.ROOT
        verify.ROOT = root
        try:
            return verify.six_columns(SOURCES)
        finally:
            verify.ROOT = saved

    def test_replay_passes_on_the_live_tree_and_rejects_a_mutation(self):
        import verify  # noqa: F401  (python-flint must be installed)
        rows, caps, weights = self.replay(ROOT)
        old = verify.fixed_lower(rows, caps, weights)
        self.assertTrue(verify.CURRENT <= old)
        with tempfile.TemporaryDirectory() as tmp:
            for old, new in LIVE.items():
                (Path(tmp) / new).parent.mkdir(parents=True, exist_ok=True)
                (Path(tmp) / new).write_text(read_moved(ROOT, old, git_root=ROOT))
            target = Path(tmp) / LIVE["Grothe/UpperSix/Haagerup/Data/OverlapData.lean"]
            target.write_text(mutate(target.read_text())[0])
            with self.assertRaises(ArithmeticError):
                self.replay(Path(tmp))
        with tempfile.TemporaryDirectory() as tmp:          # a coefficient of the first preprocessor
            for old, new in LIVE.items():
                (Path(tmp) / new).parent.mkdir(parents=True, exist_ok=True)
                (Path(tmp) / new).write_text(read_moved(ROOT, old, git_root=ROOT))
            target = Path(tmp) / LIVE["Grothe/UpperSix/Certificate/Parameters.lean"]
            target.write_text(mutate(target.read_text(), after="def firstPolynomial")[0])
            rows, caps, weights = self.replay(Path(tmp))
            changed = verify.fixed_lower(rows, caps, weights)
            self.assertFalse(verify.CURRENT <= changed < verify.CURRENT + verify.Fraction(1, 10**13))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--sources", type=Path)
    args, rest = parser.parse_known_args()
    if args.sources:
        SOURCES = args.sources.resolve()
        sys.path.insert(0, str(HERE / "angular-selector-transfer-codex-a7c4"))
    unittest.main(argv=[sys.argv[0]] + rest)
