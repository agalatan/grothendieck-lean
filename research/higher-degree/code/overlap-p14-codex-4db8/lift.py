#!/usr/bin/env python3
"""Replay the adaptive tilted support proof. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("axes", HERE / "axes.py")
axes = importlib.util.module_from_spec(spec)
spec.loader.exec_module(axes)
chords = axes.chords


def price():
    # The upper chord uses the original price even on exterior slabs.
    return chords.base.replace(axes.price(), [
        ("  return a;", """  if (exterior && lower==0) {
    I pay=rat_i(3,20);
    a[0]=a[0]+pay*sq(rat_i(6,5));
    for (int j=1; j<D; ++j) a[pairno(j,j)]=a[pairno(j,j)]-pay;
  }
  return a;"""),
    ])


def solver():
    """Only modify the numerical fitting. Preserve the directed box test."""
    src = axes.solver()
    a, b = src.index("  int j=4;"), src.index("  m=0;")
    src = src[:a] + "  swap(dirs[1],dirs[3]);\n" + src[b:]
    a, b = src.index(" bool endorse("), src.index(" // Only these interval tests")
    src = src[:a] + """ bool endorse(const Mat& z, const Box& b, double inc) const {
  return screen(z,b,inc);
 }
""" + src[b:]
    return chords.base.replace(src, [
        (" Row proj[D]{};", ' Row proj[D]{};\n#include "lift_basis.inc"'),
        ("tag[i]=v.tag;", "tag[i]=v.tag;original[i]=proj[i];"),
        ("forward(Y);Z=dual(lam,1);gradient(Z,Y,grad);",
         "rotate_trial(Y,true);forward(Y);Z=dual(lam,1);gradient(Z,Y,grad);"
         "rotate_trial(grad,false);rotate_trial(Y,false);"),
    ])


def check(lines):
    last = 0
    count = 0
    for line in lines:
        label, a, b, knot, low, high = line.split()
        lo, hi, k, n, m = map(int, (a, b, knot, low, high))
        if label != "CERT" or lo != last or not last < hi <= 4096 or min(n, m) < 1:
            raise ArithmeticError(f"invalid certificate after {last}: {line}")
        if lo < 3840:
            if hi > 3840 or (k, n, m) != (750, 1, 1):
                raise ArithmeticError("invalid exterior slab")
        elif k != 400:
            raise ArithmeticError("wrong interior knot")
        count += n + m
        last = hi
    if last != 4096:
        raise ArithmeticError("incomplete cover")
    return count


def main():
    chords.check_tail()
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        work = root / "row"
        work.mkdir()
        h8 = "h8-general-g80-gemini-41f5"
        (root / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
        for name, src in [("gram", chords.gram()), ("price", price()), ("solver", solver())]:
            (work / f"lift_{name}.inc").write_text(src)
        for name in ("lift.cpp", "lift_basis.inc"):
            (work / name).write_bytes((HERE / name).read_bytes())
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-ffp-contract=off",
            "-frounding-math", "-pthread", "-Wall", "-Wextra", "-Werror",
            "lift.cpp", "-o", "lift",
        ], cwd=work, check=True)
        with subprocess.Popen([work / "lift"], cwd=work, stdout=subprocess.PIPE, text=True) as proc:
            lines = []
            for line in proc.stdout:
                print(line, end="", flush=True)
                lines.append(line)
            if proc.wait():
                raise ArithmeticError("matrix check failed")
    print(f"Tilted support reduction: {len(lines)} intervals, {check(lines)} boxes")


if __name__ == "__main__":
    main()
