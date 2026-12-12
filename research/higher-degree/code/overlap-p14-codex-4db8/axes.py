#!/usr/bin/env python3
"""Replay the two-chord tilted test. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("chords", HERE / "chords.py")
chords = importlib.util.module_from_spec(spec)
spec.loader.exec_module(chords)


def price():
    """Only the omega coefficient and the constant differ from the one-chord test."""
    src = (HERE / "chords.cpp").read_text()
    i = src.index("Tri tilted_price(")
    j = src.index("  // Rationalize")
    k = src.index("  // Degree-three")
    end = src.index('#include "chords_solver.inc"')
    return chords.base.replace(src[i:j] + r"""
  // Knot bounds are in |omega|. The chord variable is omega squared.
  I l = sq(rat_i(lower,1000)), hiSq = sq(rat_i(upper,1000));
  I slope = rat_i(4,1000), intercept;
  for (auto atom : {pair<int,int>{683,88802},{789,129406}}) {
    I b = rat_i(atom.first,1000), v = rat_i(atom.second,100000);
    I x = sqrti(sq(b)+l), y = sqrti(sq(b)+hiSq);
    slope = slope+v/(x+y);
    intercept = intercept+v*l*hiSq/((x+b)*(y+b)*(x+y));
  }
  a[pairno(26,26)] = slope;

""" + src[k:end], [("a[0] = tau*sqt;", "a[0] = intercept+tau*sqt;")])


def solver():
    """Change proposed projections and stopping criteria. Keep all interval tests."""
    return chords.base.replace(chords.solver(), [
        ("while(j<D-1&&dirs[j].tag!=a)j++;", """while(j<D-1&&dirs[j].tag!=a)j++;
    for(int k=j+1;k<D-1;k++)if(dirs[k].tag==a&&dirs[k].val>dirs[j].val)j=k;"""),
        ("swap(dirs[1],dirs[3]);", """int j=4;
  while(j<D-1 && dirs[j].tag!=1)j++;
  require(j<D-1,"second imaginary plus projection");
  swap(dirs[1],dirs[j]);"""),
        ("if(dot(g,g)<1e-16*r2)break;", "if(dot(g,g)<1e-14*r2 || (it0>=17 && f<0))break;"),
        ("if(it0>=70 && endorse(Z,box,.00001))break;",
         "if(it0>=15 && endorse(Z,box,.0001))break;"),
        ("if(abs(f-fn1)<1e-13*r2)", "if(abs(f-fn1)<1e-15*r2)"),
    ])


def check(lines):
    last = 4096
    total = 0
    for line in lines:
        label, a, b, low, high = line.split()
        if (label != "CERT" or int(a) != last or not last < int(b) <= 5120
                or min(int(low), int(high)) <= 0):
            raise ArithmeticError(f"invalid certificate after {last}: {line}")
        last = int(b)
        total += int(low) + int(high)
    if last != 5120:
        raise ArithmeticError("incomplete cover")
    return total


def main():
    chords.check_tail()
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        work = root / "row"
        work.mkdir()
        h8 = "h8-general-g80-gemini-41f5"
        (root / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
        for name, src in [("gram", chords.gram()), ("price", price()), ("solver", solver())]:
            (work / f"axes_{name}.inc").write_text(src)
        (work / "axes.cpp").write_bytes((HERE / "axes.cpp").read_bytes())
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-ffp-contract=off",
            "-frounding-math", "-pthread", "-Wall", "-Wextra", "-Werror",
            "axes.cpp", "-o", "axes",
        ], cwd=work, check=True)
        with subprocess.Popen([work / "axes"], cwd=work, stdout=subprocess.PIPE, text=True) as proc:
            lines = []
            for line in proc.stdout:
                print(line, end="", flush=True)
                lines.append(line)
            if proc.wait():
                raise ArithmeticError("matrix check failed")
    print(f"Tilted support on [1, 5/4]: {len(lines)} intervals, {check(lines)} boxes")


if __name__ == "__main__":
    main()
