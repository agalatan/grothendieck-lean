#!/usr/bin/env python3
"""Regression checks for the adaptive cover. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
import itertools
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("lift", HERE / "lift.py")
lift = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lift)


class LiftTests(unittest.TestCase):
    def test_partition(self):
        rows = ["CERT 0 3840 750 1 1", "CERT 3840 4096 400 2 1"]
        self.assertEqual(lift.check(rows), 5)
        for bad in (rows[:1], rows[1:], rows[::-1], rows + rows,
                    ["CERT 0 4096 750 1 1"], ["CERT 0 3841 750 1 1", *rows[1:]],
                    ["CERT 0 3839 750 1 1", *rows[1:]],
                    ["CERT 0 3840 750 2 1", *rows[1:]],
                    ["CERT 0 3840 400 1 1", *rows[1:]],
                    [rows[0], "CERT 3840 4096 400 2 0"]):
            with self.assertRaises(ArithmeticError):
                lift.check(bad)

    def test_quadratic_charge(self):
        p = lift.price()
        self.assertIn("if (exterior && lower==0)", p)
        self.assertIn("pay=rat_i(3,20);", p)
        self.assertIn("a[0]=a[0]+pay*sq(rat_i(6,5));", p)
        self.assertIn("for (int j=1; j<D; ++j) a[pairno(j,j)]=a[pairno(j,j)]-pay;", p)

    def test_interval_checks_unchanged(self):
        new, old = lift.solver(), lift.axes.solver()
        self.assertEqual(new[:new.index("struct Direction")], old[:old.index("struct Direction")])
        self.assertEqual(new[new.index(" bool boxes("):], old[old.index(" bool boxes("):])

    def test_fold(self):
        # Exercise the actual sign selector against an independent enumeration
        # of the Klein four group. A mixed row has no prescribed character.
        src = (HERE / "lift.cpp").read_text()
        body = src[src.index("bool flips("):src.index("bool cover(")]
        code = "#include <cstdio>\nstruct Solver { int sym[5]; };\n" + body + r"""
int main() {
  Solver s{};
  while (std::scanf("%d%d%d%d", &s.sym[1], &s.sym[2], &s.sym[3], &s.sym[4]) == 4)
    std::printf("%d\n", int(may_fold(s, 4)));
}
"""
        data = []
        expected = []
        for a, b, c, t in itertools.product(range(-1, 4), repeat=4):
            data.append(f"{a} {b} {c} {t}\n")
            signs = [(1, x, y, x*y) for x, y in itertools.product((-1, 1), repeat=2)]
            ok = min(a, b, c, t) >= 0 and any(
                s[a] == s[b] == s[c] == 1 and s[t] == -1 for s in signs)
            expected.append(str(int(ok)))
        with tempfile.TemporaryDirectory() as tmp:
            exe = Path(tmp) / "signs"
            subprocess.run([os.environ.get("CXX", "c++"), "-std=c++17", "-x", "c++",
                            "-", "-o", exe], input=code, text=True, check=True)
            out = subprocess.check_output([exe], input="".join(data), text=True)
        self.assertEqual(out.splitlines(), expected)


if __name__ == "__main__":
    unittest.main()
