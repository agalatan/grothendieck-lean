#!/usr/bin/env python3
"""Replay the row-06 Stein reserve and the retuned scalar schedule.

Run python3 -IB -O tools/check_row06_retuning.py from the repository root.
The original search JSON supplies the price banks. Lean checks the laws and
these prices separately.

Agent-ID: codex-a6e3, #1251.
"""
from fractions import Fraction as Q
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "research/identity-tail/code"))
from first_chaos_profile import Segment, peak, physical_scales
from coupled_stein_profile import EPS, TestWeightedTightGate, affine_pieces, checked, header
from sparse_stein_dilation import outer, outer_discount, gate_minimum

PI_HI = Q(314159265358979323847, 10**20)
CUT = Q(2133, 2560)
REFINEMENT = json.loads((ROOT / "data/coupled-rows/scalar_refinement.json").read_text())
SWITCHES = {Q(k): Q(v) for k, v in REFINEMENT["switches"].items()}
LEAN = (ROOT / "Grothe/Lower/Cert/FirstChaos.lean").read_text()
WEIGHT = Q(re.search(r"^def weight : ℚ := ([0-9/]+)$", LEAN, re.MULTILINE).group(1))
CAP = Q(re.search(r"^def cap : ℚ := ([0-9/]+)$", LEAN, re.MULTILINE).group(1))
NUM, DEN = map(int, re.search(r"rounded_lt : \((\d+) : ℚ\)/(\d+) < endpoint", LEAN).groups())
BOUND = Q(NUM, DEN)


def stein_reserve():
    """Reprice the chords without changing either endpoint or its majorant."""
    start, intercept, price = Q(".225"), Q("1.308946"), Q("1.0825")
    delta, kappa, _, cap = header(6)[0][2:6]
    checked(Q("1.306702479") + (Q("1.126") - price)*start**2 <= intercept,
            "small scale quadratic")

    def ordinate(node, l, h):
        t, polynomial, _ = node.split(":")
        p0, p1, p2, p4, p6 = map(Q, polynomial.split(","))

        def value(x):
            return (p0 + Q(".973612157")*p1 + p2 + p4*(2+x*x)
                    + p6*(6+9*x*x+Q("40.45313")*x**3))

        return Q(t), max(value(l), value(h))

    data = (ROOT / "Grothe/Lower/RowData06.lean").read_text()
    cells = re.findall(r'"([^"]+\|[^"]+)"', data)
    margins = []
    end = Q(0)
    for cell in cells:
        l, h, rects, _, nodes = cell.split("|")
        l, h = Q(l), Q(h)
        checked(l == end and l < h, "shape interval gap")
        end = h
        for rect in filter(None, rects.split(";")):
            checked(Q(rect.split(":")[1]) < start, "unpriced rectangle")
        points = [ordinate(n, l, h) for n in nodes.split(";") if n]
        checked(points[0][0] <= start and points[-1][0] >= delta*Q(".973612157"),
                "missing chord coverage")
        for (u, y), (v, z) in zip(points, points[1:]):
            checked(u < v, "chord ordering")
            if v < start:
                continue
            slope = (z-y)/(v-u)
            t = min(v, max(start, u, slope/(2*price)))
            margins.append(intercept + price*t*t - (y + slope*(t-u)))
    checked(end == Q(31, 4) and len(cells) == 18 and len(margins) == 122
            and min(margins) > Q(".000002"), "restricted chord check")
    print(f"Stein reserve: {len(margins)} chords, minimum margin {min(margins)}")
    return cap-intercept, (price-kappa)*delta**2


def quadratic(rows, cell, i, j, lo, hi, left, right, dl, dh):
    """The affine mixture and the chord of the two prices give an exact quadratic."""
    checked(lo < hi and 0 <= left <= 1 and 0 <= right <= 1, "invalid segment")
    el, bl, cl = rows[i]
    er, br, cr = rows[j]
    penalty = 2 * (bl - br)**2 / EPS

    def value(x):
        t = lo + x * (hi - lo)
        w = left + x * (right - left)
        return (t*t - 2*((1-w)*el + w*er)*t + (1-w)*cl + w*cr
                - penalty*w*(1-w) - (1-x)*dl - x*dh)

    a, b, c = map(value, (Q(0), Q(1, 2), Q(1)))
    d = 2*(a + c - 2*b)
    return Segment(cell, lo, hi, (d, c - a - d, a))


def outer_price(w, reserve):
    old = outer_discount(w)
    if reserve is None:
        return old
    (a, _, _), (b, _, _) = outer
    h, k = reserve
    g = gate_minimum([(1-w)*x + w*y for x, y in zip(a, b)])
    checked(h > 0 and k > 0 and g >= 0, "invalid reserve or Schur gain")
    return max(old, min((1-w)*h, g*h/k))


def outer_knots():
    text = (ROOT / "Grothe/Lower/SparseSteinEnvelope.lean").read_text()
    block = text.split("private def outerKnots : List (ℚ × ℚ) := [", 1)[1].split("]", 1)[0]
    return [(Q(t), Q(w)) for t, w in re.findall(r"\(([0-9/]+), ([0-9/]+)\)", block)]


def low(source, mass, refine, reserve=None):
    """Replay the rows below CUT, including every crossing of a clipped affine share."""
    knots = outer_knots()
    text = (ROOT / "Grothe/LowerAnalytic/SparseSteinWeights.lean").read_text()
    price = Q(re.search(r"def prices : List .*?\[\s*\(0, ([0-9/]+)\)", text).group(1))
    out = []
    rows = dict(source.rows)
    for n, (lo, hi, i, j, fallback) in enumerate(source.cells):
        if lo >= CUT:
            break
        checked(hi <= CUT and ((i == 0 or j == 0) == (n in (0, 1))), "mass schedule")
        mid = (lo + hi)/2
        rows[0] = mid/2, Q(0), Q(1, 2) + mass + mid*mid/2
        outer = {i, j} <= {6, 7}
        central = {i, j} <= {8, 9}
        if outer:
            i, j = 6, 7
        if central:
            i, j = 8, 9
        pieces = list(affine_pieces(rows, i, j, lo, hi, fallback))
        if n == 14 and refine:
            checked(outer and len(pieces) == 1 and (knots[0][0], knots[-1][0]) == (lo, hi),
                    "wrong refined parent interval")
            pieces = [(l, h, w, z) for (l, w), (h, z) in zip(knots, knots[1:])]
        for l, h, w, z in pieces:
            dl = dh = Q(0)
            if outer:
                dl, dh = outer_price(w, reserve), outer_price(z, reserve)
            if central:
                checked(n == 18 and w == z == 0, "unexpected central price or curvature")
                dl = dh = price
            out.append(quadratic(rows, n, i, j, l, h, w, z, dl, dh))
    return out


def high(source, cert, refine):
    """Use the Lean-checked prices at the same stop, share and Rice multiplier."""
    prices = {(int(k), Q(b["stop"]), Q(w), Q(m)): Q(d)
              for k, banks in cert["pairs"].items() for b in banks for w, m, d in b["prices"]}
    delta = header(8)[0][2]
    out = []
    for n, s in enumerate(cert["segments"]):
        pair = s["pair"]
        i, j = [(7, 9), (9, 13)][pair]
        lo, hi, left, right, u, stop, m = (Q(s[k]) for k in
            ("lo", "hi", "w_lo", "w_hi", "t0_rice", "stop", "mu_r"))
        if refine:
            if lo in SWITCHES:
                earliest = SWITCHES[lo]
                checked((PI_HI/4 - (earliest-Q(1, 10**10))**2)*delta**2 > stop**2,
                        f"an earlier 10-decimal switch is possible before segment {n}")
            lo, hi = SWITCHES.get(lo, lo), SWITCHES.get(hi, hi)
        checked(m >= 0 and stop >= 0 and (PI_HI/4 - lo*lo)*delta**2 <= stop**2,
                f"inadmissible scale on segment {n}")

        def price(t, w):
            return prices[pair, stop, w, m] - m*(PI_HI/4 + u*u - 2*u*t)

        out.append(quadratic(source.rows, n, i, j, lo, hi, left, right,
                             price(lo, left), price(hi, right)))
    return out


def check_chain(pieces, start, end, size):
    checked(len(pieces) == size and pieces[0].low == start and pieces[-1].high == end
            and all(a.high == b.low for a, b in zip(pieces, pieces[1:])), "broken cover")


def display(q):
    """Truncate a nonnegative rational downward at 15 decimal places."""
    n = q * 10**15
    a, b = divmod(n.numerator // n.denominator, 10**15)
    return f"{a}.{b:015d}"


def main():
    cert = json.loads((ROOT / "data/coupled-rows/coupled_07_09_13.json").read_text())
    checked([s["pair"] for s in cert["segments"]] == [0]*47 + [1]*77,
            "wrong coupled row allocation")
    TestWeightedTightGate.setUpClass()
    source = TestWeightedTightGate()
    for name, reserve in (("original", None), ("root", stein_reserve())):
        refine = reserve is not None
        pieces = low(source, source.mass, refine, reserve)
        upper = high(source, cert, refine)
        check_chain(pieces, Q(0), CUT, 28 if refine else 23)
        checked({s.cell for s in pieces} == set(range(19)), "missing low base interval")
        check_chain(upper, CUT, Q(cert["mu_hi"]), 124)
        scales = physical_scales(WEIGHT if refine else Q(cert["weight"]))
        limit = CAP if refine else Q(cert["cap"])
        print(name, "(decimals truncated down)")
        for label, group in (("low", pieces), ("07/09", upper[:47]), ("09/13", upper[47:])):
            v, cell, t = peak(group, scales)
            checked(v <= limit, f"invalid {label} peak")
            print(f"  {label} segment {cell} at {display(t)} gives {display(v)}")
        overall = peak(pieces + upper, scales)
        checked(overall[0] > limit - Q(1, 10**12), "unexpected rounding")

    # Test the original joint discount and the row-06 quadratic alone at the new weight.
    for reserve in (None, outer[0][1:]):
        v = peak(low(source, source.mass, True, reserve), scales)[0]
        checked(v > CAP, "old reserve suffices at this weight")
        print(f"refined schedule with earlier price gives {display(v)}")

    # At two fixed amplitudes the unrounded scalar bounds are affine in the
    # first-chaos weight. Their intersection bounds every retuning from below.
    def line(group, cell, t):
        s, = (s for s in group if s.cell == cell and s.low < t <= s.high)
        v = s.at(t, physical_scales(Q(0)))
        return v, t*t - v

    a, b = line(upper, 25, SWITCHES[Q(6707, 8000)])
    c, d = line(upper, 69, SWITCHES[Q(3399, 4000)])
    w = (a - c)/(d - b)
    floor = a + b*w
    checked(b < 0 < d and 0 < w < 1 and floor == c + d*w, "invalid affine lower bound")
    checked(DEN == 10**11 and BOUND < 1/CAP <= 1/floor < BOUND + Q(1, DEN),
            "incorrect eleventh decimal")
    print(f"fixed-schedule floor {display(floor)}, certified cap {CAP}, reciprocal {1/CAP}")


if __name__ == "__main__":
    main()
