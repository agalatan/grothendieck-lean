#!/usr/bin/env python3
"""Replay both expectation bounds for row 06 in exact rationals.

The angular route uses the original cap nodes. The independent root route
uses the already certified Stein ordinates, restricted to scales ≥ 0.225.
The proofs of the nodal majorants themselves are checked by Lean.

Agent-ID: codex-a6e3, #1251.
"""
from fractions import Fraction as Q
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "research/identity-tail/code"))
from sparse_stein_dilation import hull, checked, header

# a + b r² − c (r−R)₊², then the expectation bound A + B σ².
a, b, c, R = map(Q, ("1.306662", "1.13162", ".11843", ".22446"))
M, J = Q(".67727"), Q(".26983")
A, B = Q("1.30828"), Q("1.0934")
CHAIN = (0, 1, 2, 4, 6, 10, 14, 18, 21, 24, 27, 29, 30,
         31, 32, 33, 34, 35, 36, 38, 41, 48, 56, 65, 76, 104)


def deficit(p, slope, stop, high):
    """Maximum of the affine bound minus one quadratic on [p.x,stop].

    The high quadratic is smaller than the low one even to the left of R,
    so using it over an entire crossing chord is conservative.
    """
    x, y = p
    k = c if high else Q(0)
    t = max(x, (slope - 2*k*R) / (2*(b-k)))
    if stop is not None:
        t = min(t, stop)
    return y + slope*(t-x) - a - b*t*t + k*(t-R)**2


def chord(p, q):
    x, y = p
    z, v = q
    checked(x < z, "non-increasing row-06 radii")
    return deficit(p, (v-y)/(z-x), z, z > R) <= 0


def ray(p, lip):
    # The final derivative already dominates the Lipschitz slope here.
    x, _ = p
    return (R <= x and lip <= 2*(b-c)*x + 2*c*R
            and deficit(p, lip, None, True) <= 0)


def shortest_chain(nodes, lip):
    """Shortest path from node zero to a valid terminal ray, in increasing order."""
    lengths = [1]
    for i, p in enumerate(nodes[1:], 1):
        lengths.append(1 + min((lengths[j] for j in range(i) if chord(nodes[j], p)),
                               default=len(nodes)))
    return min(d for d, p in zip(lengths, nodes) if ray(p, lip))


def angular_reserve():
    row, encoded = header(6)
    delta, kappa, lip, cap = row[2:6]
    nodes = [tuple(map(Q, xy.split(":"))) for xy in encoded.split(";")]
    checked(0 < c < b and R > 0 and nodes[0][0] == 0, "invalid quadratic or origin")
    checked(all(p[0] < q[0] for p, q in zip(nodes, nodes[1:])), "node ordering")
    selected = [nodes[i] for i in CHAIN]
    for name, points in (("hull", hull(nodes)), ("selected", selected)):
        checked(points[0] == nodes[0], f"missing {name} origin")
        for p, q in zip(points, points[1:]):
            checked(chord(p, q), f"{name} chord at {p[0]}")
        checked(ray(points[-1], lip), f"{name} Lipschitz ray")
    checked(len(CHAIN) == shortest_chain(nodes, lip), "nonminimal node count")

    # Divide pair_clip_bound by the positive angular second moment, using
    # the rational enclosures for the angular moments and gaussian_clip_le.
    checked(Q(".32102")*Q(".7822") / Q(".6089")**2 <= M
            and Q(".211") / Q(".78199") <= J, "angular rounding")
    # r² − (r−R)₊² = R² clip(r/R), with E r² = σ².
    checked(a + c*J*R**2 <= A and b - c*(1-M) <= B, "effective quadratic")
    H, K = cap-A, (B-kappa)*delta**2
    checked(H > 0 and K > 0, "nonpositive reserve")
    print(f"row 06: a={a}, b={b}, c={c}, R={R}, nodes={list(CHAIN)}")
    print(f"effective A={A}, B={B}, H={H}, K={K}")
    return H, K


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


if __name__ == "__main__":
    angular_reserve()
    stein_reserve()
