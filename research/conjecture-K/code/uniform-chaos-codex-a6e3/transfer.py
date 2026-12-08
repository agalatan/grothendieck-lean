"""Exact scalar checks for STABILITY, DIRECTIONS and ROUNDS. Agent-ID: codex-a6e3.

Run python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/transfer.py
from the repository root. For the retired quartic source inventory also pass
--inventory with the root of an extracted archive at 10d8dde96. This compares
names and file counts only. See GUIDES.md for the exact command.

Archive replay update by codex-4db8, #1203.
"""

import argparse
from fractions import Fraction as Q
from math import comb, factorial
from pathlib import Path
import re


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def atan_bounds(n):
    # Alternating series at 1/n. Stop first after a negative term.
    lo = sum(Q((-1)**k, (2*k + 1) * n**(2*k + 1)) for k in range(14))
    return lo, lo + Q(1, 29 * n**29)


def gaussian():
    # Machin's identity follows by the tangent addition formula.
    a, b = atan_bounds(5)
    x, y = atan_bounds(239)
    lo, hi = 16*a - 4*y, 16*b - 4*x
    c0 = Q(7978845608, 10**10)
    require(3 < lo < hi < Q(22, 7), "pi")
    require(Q(797, 1000)**2 < c0**2 < 2/hi < 2/lo < Q(4, 5)**2, "c")
    return c0


def stability(c0):
    slope = (Q(1333, 263250) - Q(9, 1820)) / 9
    require(slope == Q(437, 33169500) and c0*slope > Q(1, 10**5), "all-order slope")
    caps = [sum(comb(d, j)**2 * comb(2*j, j) for j in range(d+1)) - 3
            for d in range(2, 6)]
    require(caps == [12, 90, 636, 4650], "rank-one fourth cumulants")
    require(Q(1, 2000) < Q(9, 400)**2 and 1730 < 2000, "cubic cut")
    slope = Q(797, 24000) - (Q(67, 300) + Q(29, 25)) * Q(9, 400)
    require(slope == Q(1, 480) > Q(1, 500), "cubic slope")
    cut = Q(3, 200000)
    require(cut < Q(1, 66500) and Q(2578, 10)**2 * cut < Q(99849, 100000)**2,
            "quartic overlap and remainder")
    require(Q(151, 100000) * Q(797, 72000) > Q(1, 60000), "quartic slope")
    require(c0 - Q(1595769, 2000000) >= Q(6, 10**8) >= Q(90, 10**12),
            "cubic floor")
    require(c0 - Q(79788456, 10**8) >= Q(8, 10**10) >= Q(636, 10**12),
            "quartic floor")
    require(4*(3 + 636*Q(16, 9)) < 12000*c0/2, "conditional bound")
    require((3**25 - 3) * Q(1, 10**12) > Q(4, 5), "zero-weight obstruction")


def directions(c0):
    t = Q(1, 2)
    require([1/(1-t*t), 1/((1-t*t)*(1+t)**2),
             (1+t*t/2)**2/((1-t*t)*(1+t)**4)] == [Q(4, 3), Q(16, 27), Q(1, 3)],
            "first three directional bounds squared")
    a2 = (5 + Q(5407, 6561))/6
    require(Q(1, 3) < (c0*c0*a2)**2 and a2 < Q(986, 1000)**2,
            "uniform hyperplane gap")
    require(Q(14, 1000)*c0 > Q(1, 100), "even perturbation")
    t = Q(5, 9)
    b3sq = (1 + 3*t*t/2)**2 / ((1+t)**6 * (1-t*t))
    require(b3sq == Q(19197, 10976)**2/14 < Q(175, 374)**2, "third Hermite")
    require(sum(Q(1, factorial(j)) for j in range(6)) + Q(7, 4320) < Q(68, 25),
            "e upper bound")
    require(4/(Q(22, 7)*Q(68, 25)) == Q(175, 374), "second Hermite")
    require(15 + Q(65, 75) + Q(1, 3) == Q(81, 5) > 16, "Round 8 correction")
    require(15 + Q(65, 3)*Q(9, 196) + Q(1, 3) < 17 and 7*17 < 3*Q(7, 2)**3,
            "eighth moment")


def inventory(root):
    chaos = root / "janson-chaos" / "Chaos"
    master = (chaos / "Fourth/SOSSlabs.lean").read_text()
    leaves = re.findall(r"\.leaf (box_\d+_\d+)\b", master)
    witnesses = re.findall(r"cert_of_valid (box_\d+_\d+)_valid\b", master)
    require(len(leaves) == len(set(leaves)) == 328 and sorted(leaves) == sorted(witnesses),
            "quartic leaf names and witness uses")
    require({int(name.split('_')[1]) for name in leaves} == set(range(22)),
            "quartic slab indices")
    require(len(list((chaos / "Fourth/Slabs").glob("Slab*.lean"))) == 73,
            "quartic files")
    print("Source inventory agrees on 22 quartic slabs, 328 leaf names and 73 files.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--inventory", type=Path, metavar="ARCHIVE_ROOT",
                        help="also check the old quartic sources in the specified archive")
    args = parser.parse_args()
    lower = gaussian()
    stability(lower)
    directions(lower)
    print("Exact scalar checks passed for stability, directional bounds and Round 8.")
    if args.inventory is not None:
        try:
            inventory(args.inventory)
        except OSError as exc:
            parser.error(f"cannot read the archived quartic sources: {exc}")
