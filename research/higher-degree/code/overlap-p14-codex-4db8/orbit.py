"""Angular averaging with both coordinates of eta0. Agent-ID: codex-4db8 (#1289).

Replay with python3 -IB orbit.py. See ORBIT.md for the proof.
"""

import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import phase as ph  # noqa: E402

R = ph.R
N = 32
reserve = R(1)/100
n1 = ph.p.p - ph.p.P/400
real_price = 104*n1/100 + R(1)/90
knots = [R(j)/256 for j in (0, 1, 3, 6, 10, 15, 21, 28, 36, 46, 58, 72, 89,
                             109, 132, 159, 190, 225, 264, 309, 358, 384)]


def rows():
    if not 1 < n1 < R(5)/4:
        raise ArithmeticError("real normalization")
    if knots[0] != 0 or knots[-1] != R(3)/2:
        raise ArithmeticError("knot domain")
    # Price bounds used when scaling the primary coefficients in section 4.
    slope = R(88802)/136600 + R(129406)/157800 + R(1)/250
    mixed = R(104)/100*ph.p.p + R(2)/100*60/76
    if not (ph.L < R(274)/100 and 286*177 > 151**2 and mixed < R(132)/100
            and real_price < R(132)/100 and slope < R(3)/2
            and 2*R(1237)/10000*n1.sqrt() < R(234)/100
            and (R(6)/5*750/749)**2 < knots[-1]):
        raise ArithmeticError("scaling bounds")
    bins = [row[:8] for row in ph.radial()]
    tu, ty, ta, tb, tab = ph.tails()
    # The first eight columns are the degree-five Bernstein controls and mass.
    # Append V, then delta, both in knot order.
    mass = sum(m*B**2/W for m, W, r, B, *_ in bins)
    if not mass > 0:
        raise ArithmeticError("normalizing moment")
    for row in bins:
        _, W, _, B = row[:4]
        row += [2*((W**2+B**2*s).sqrt()-W) if k else R(0)
                for k, s in enumerate(knots)]
        row += [R(0)]*len(knots)
    for k, s in enumerate(knots[1:], 1):
        gap = (ph.minus(s)-s*(reserve+ty)-sum(row[0]*row[8+k] for row in bins))/mass
        spread = (ph.minus(s)-real_price*s)/mass
        if not gap > 0:
            raise ArithmeticError("knot slack")
        for row in bins:
            weight = row[3]**2/row[1]
            row[8+k] += gap*weight
            row[8+k+len(knots)] = spread*weight
    a = ph.cost(R(1), R(0))-ta
    b = ph.cost(R(0), R(1))-tb
    c = (ph.cost(R(1), R(1))-tab-a-b)/2
    return (ph.L-tu-reserve, a-reserve, b-reserve, c), bins


def generate(path):
    matrix, bins = rows()
    with path.open("w") as out:
        def line(*vs):
            print(" ".join(ph.h.cell(t) for t in vs), file=out)
        print(len(bins), len(knots), N, file=out)
        line(*matrix)
        line(*knots)
        scale = (R.pi()/N).cos()
        for j in range(N):
            t = 2*R.pi()*j/N
            line(t.cos()/scale, t.sin()/scale)
        for row in bins:
            line(*row)


def main():
    with tempfile.TemporaryDirectory() as td:
        file = Path(td)/"table"
        generate(file)
        exe = Path(td)/"check"
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-frounding-math",
            "-ffp-contract=off", str(HERE/"orbit.cpp"), "-o", str(exe)
        ], check=True)
        with file.open("r") as inp:
            subprocess.run([str(exe)], stdin=inp, check=True)


if __name__ == "__main__":
    main()
