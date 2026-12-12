#!/usr/bin/env python3
"""Check the affine ball test. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
import itertools
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("affine", HERE / "affine.py")
affine = importlib.util.module_from_spec(spec)
spec.loader.exec_module(affine)


class AffineTests(unittest.TestCase):
    def test_partition(self):
        rows = [f"BALL {j} {j+1}" for j in range(8)] + ["BALL 8 10", "BALL 10 12"]
        affine.check(rows)
        for bad in (rows[1:], rows[:-1], rows[::-1], rows + rows,
                    [*rows[:-2], "BALL 9 10", rows[-1]]):
            with self.assertRaises(ArithmeticError):
                affine.check(bad)

    def test_sign_characters(self):
        signs = [(1, s, t, s*t) for s, t in itertools.product((-1, 1), repeat=2)]
        for i, j, l in itertools.product(range(4), range(4), range(8)):
            actual = sum(x[i]*x[j]*x[l//2] for x in signs)
            self.assertEqual(actual, 4 if i ^ j == l//2 else 0)

    def test_schur(self):
        # Test the actual interval loop, including the leading q row
        # induced by earlier pivots. On the first two coordinates take
        # F = [[1,h],[h,1]]. With only T_i[1,1] = a_i, at radius 1/2,
        # positivity is equivalent to sum a_i² < 4(1-h²)² and |h|<1.
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp) / "row"
            affine.prepare(work)
            src = (work / "affine.cpp").read_text().split("// A trial row")[0]
            src += r"""
}
int main() {
  using namespace support;
  enforce_fe_upward();
  int h, a, b;
  while (std::scanf("%d%d%d", &h, &a, &b)==3) {
    Tri f{};
    for (int i=0; i<D; ++i) f[pairno(i,i)]=I(1);
    f[pairno(1,0)]=I(h/8.);
    Slope t{};
    t[0][pairno(1,1)]=I(a/8.);
    t[7][pairno(1,1)]=I(b/8.);
    std::printf("%d\n", int(matrix_ball(f,t,I(.5))));
  }
}
"""
            data, expected = [], []
            for h, a, b in itertools.product([0, 4, 6, 8, 9], [0, 4, 8, 12, 16], [0, -6, 12]):
                data.append(f"{h} {a} {b}\n")
                ok = abs(h) < 8 and 16*(a*a + b*b) < (64-h*h)**2
                expected.append(str(int(ok)))
            subprocess.run([os.environ.get("CXX", "c++"), "-std=c++17", "-O2",
                            "-ffp-contract=off", "-frounding-math", "-pthread",
                            "-x", "c++", "-", "-o", "test"], cwd=work, input=src,
                           text=True, check=True)
            out = subprocess.check_output([work / "test"], cwd=work,
                                          input="".join(data), text=True)
        self.assertEqual(out.splitlines(), expected)


if __name__ == "__main__":
    unittest.main()
