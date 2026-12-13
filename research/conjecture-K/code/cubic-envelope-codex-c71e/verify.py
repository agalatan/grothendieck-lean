"""Replay the cubic certificate from the repository root with python3 -IB.

Agent-ID: codex-c71e, #1296. Low-envelope calculation adapted from
codex-4db8's verify_grid.py. Lean proves the analytic bounds used here,
including the quadrature error, Stein inequalities and inherited node caps.
"""
from fractions import Fraction as Q
import json
from math import ceil
from pathlib import Path
import re

ARCHIVE = Path(__file__).with_name("tables_07523.txt")
EPS = Q("0.7523")
CAP = Q("0.7131586962")
PI4 = Q(314159265358979323847, 4*10**20)
GROTHE = Path(__file__).resolve().parents[4] / "Grothe"
LOWER = GROTHE / "Lower"
ANALYTIC = GROTHE / "LowerAnalytic"
EHAT = Q(25, 31)
C = Q(94, 1953)
BASE = Q(".752")
PAD = Q(1, 10**11)
SIX = Q(".8129036"), Q(".1346442")
SEVEN = Q(".8305981"), Q(".1395547")
PEAK = Q(".8456"), Q(".1432")
D = 300000000
T = 20*2**52
S = D*T**2


def axis(n):
    source = (ANALYTIC / "HalfTiltMoments.lean").read_text()
    nodes, weights = [list(map(int, s.split(","))) for s in re.findall(r"#\[([^\]]+)\]", source)]
    assert len(nodes) == len(weights) == 15 and sum(weights) == 2**52
    return [(((60//n)*((2*i+1)*2**52 + x))**2, w)
            for i in range(n) for x, w in zip(nodes, weights)]


XS, YS = axis(20), axis(10)


def rice_estimate(linear, beta, variance):
    """Integer quadrature from HalfTiltInteger, before normalization."""
    assert Q("0.5") <= linear - 2*beta <= Q("0.6")
    assert 0 <= beta <= Q("0.15") and 0 < variance <= Q("0.1")
    params = [(linear - 2*beta)*D, beta*D, variance*D]
    assert all(x.denominator == 1 for x in params)
    a, b, v = map(int, params)
    d = (D*S)**2
    den = T*T*d
    w = v*D*S**2
    total = 0
    for y, wy in YS:
        for x, wx in XS:
            u = a*S + b*(D*y + 4*v*x)
            p = y*d + 4*x*(w + u*u)
            if p >= 40*den:
                continue
            f = 2**128 - (2**60*p // den)
            for _ in range(68):
                f = (f*f) >> 128
            total += wx*wy*2*(w + (u+b*S)*(u+8*b*v*x))*f
    return Q(total, 200*(2**52)**2*d*2**128)


def rice(linear, beta, variance):
    """Retain the original additive error for the archived tables."""
    est = rice_estimate(linear, beta, variance)
    return (Q("81.243300030876")*est - Q(7, 10**10),
            Q("81.243300030877")*est + Q(7, 10**10))


def check_low():
    source = (LOWER / "EnvelopeTight.lean").read_text()
    table = source.split("def envRowsTight : List EnvRow := [", 1)[1].split("]", 1)[0]
    mass = (LOWER / "MassNodes.lean").read_text().split("def massS : ℚ := ", 1)[1]
    mass = Q(mass.splitlines()[0].replace(" ", ""))
    rows = [(Q(1, 8), Q(0), Q(1, 2) + mass + Q(1, 32))]
    rows += [tuple(map(Q, line.replace(" ", "").split(",")))
             for line in re.findall(r"⟨([-0-9/, ]+)⟩", table)]
    source = ARCHIVE.read_text()
    cells = source.split("private def cells : List Cell :=", 1)[1].split("]", 1)[0]
    left = Q(0)
    ratio = EPS / EHAT
    maximum = Q(0)
    items = re.findall(r"⟨([-0-9/, ]+)⟩", cells)
    assert len(items) == 5
    for line in items:
        lo, hi, index = line.split(", ")
        lo, hi = Q(lo), Q(hi)
        assert left == lo < hi
        ell, beta, c = rows[int(index)]
        a = 1 - ratio*C
        b = -2*ratio*ell
        d = ratio*(c + C - 2*beta**2*C/(EHAT*(EHAT+C)))
        assert a > 0
        maximum = max(maximum, *(d + t*(b+a*t) for t in (lo, hi)))
        left = hi
    assert left == Q(".757") and maximum < CAP
    print("Low envelope, 5 cells, maximum", maximum)


def row(number):
    source = (LOWER / f"RowData{number:02d}.lean").read_text().split(": Row :=")[1]
    data = [Q(int(a), int(b)) for a, b in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", source)]
    assert len(data) == 15
    cells = re.findall(r'"([^"]*\|[^"]*)"', source)
    return data, cells


def node_price(node, lo, hi, cut, radius, discount):
    sigma, poly, _ = node.split(":")
    sigma = Q(sigma)
    if sigma < radius:
        return None
    a, j, k, f, g = map(Q, poly.split(","))

    def cost(x):
        return a + Q(".973612157")*j + k + f*(2+x*x) + g*(6+9*x*x+Q("40.45313")*x**3)

    return max(cost(lo), cost(hi)) + discount*sigma**2 - 2*cut*(sigma-radius)


def check_planes():
    """Verify positive definiteness and compute the worst cell's best node."""
    planes = {}
    source = ARCHIVE.read_text()
    for name, number in (("third", 3), ("low", 4), ("high", 4)):
        def field(key):
            cases = source.split(f"def {key} : TiltPrice → ℚ", 1)[1].split("\n\n")[0]
            line, = [s for s in cases.splitlines() if "."+name in s]
            return Q(line.split("=>")[1].replace(" ", ""))

        cut, radius, d, price = map(field, ("cut", "radius", "discount", "intercept"))
        assert d > 0 and radius >= 0 and cut > 0
        data, cells = row(number)
        x, y, z = data[12:]
        m, p, q, n, r, k = (u-v/d for u, v in zip(data[6:12], (x*x,x*y,x*z,y*y,y*z,z*z)))
        assert m > 0 and m*n > p*p
        assert (m*n-p*p)*(m*k-q*q) >= (m*r-p*q)**2
        previous = Q(0)
        costs = []
        for cell in cells:
            lo, hi, _, _, nodes = cell.split("|")
            lo, hi = Q(lo), Q(hi)
            assert previous == lo < hi
            values = [node_price(node, lo, hi, cut, radius, d)
                      for node in nodes.split(";") if node]
            costs.append(min(v for v in values if v is not None))
            previous = hi
        assert previous == Q(31, 4) and max(costs) <= price
        print(name, len(cells), "cells, price", price, "slack", price-max(costs))
        planes[name] = (data[0], data[1], cut, price, -2*radius, EHAT)
    data, _ = row(4)
    planes["none"] = (data[0], data[1], 0, data[5], 0, 0)
    return planes


def check_grid():
    planes = check_planes()
    source = ARCHIVE.read_text()
    literal = source.split("private def grid : List Strip := ")[1].split("\n]\n")[0] + "\n]"
    literal = re.sub(r"(?:some \.)?(\w+)(?=, ⟨)", r'"\1"', literal)
    grid = json.loads(literal.replace("⟨", "[").replace("⟩", "]"), parse_float=Q)
    previous = Q(0)
    minimum = CAP
    prices = {}
    count = 0
    for lo, hi, last, cells in grid:
        assert lo == previous < hi
        assert last >= Q(".789") or last**2 + lo**2 >= PI4
        previous = hi
        end = Q(".757")
        for a, b, name, (w, bound), y in cells:
            ell, beta, cut, r0, r1, r2 = planes[name]
            assert end == a < b and lo >= cut
            assert 0 <= y <= Q(".994")
            assert prices.setdefault(w, bound) == bound
            count += 1
            end = b
            A = (EPS - y*BASE) / EHAT
            assert 0 <= A <= 1-y
            # A common square completion leaves two convex quadratics.
            assert 1-A*C >= 0 and A*r2 + y*BASE >= 0
            for t in (a, b):
                for tau in (lo, hi):
                    raw = r0 + r1*tau + r2*tau**2
                    value = (
                        (1 - A*C)*t**2 - 2*(A*ell + y*SIX[0])*t
                        + A*(raw + PAD + C) + y*(bound - 2*w*tau + BASE*tau**2)
                        + 2*(A*beta + y*SIX[1])**2 / (EPS + A*C)
                    )
                    minimum = min(minimum, CAP-value)
        assert end == last
    assert previous**2 + Q(".757")**2 > PI4
    assert len(grid) == 24 and count == 42 and len(prices) == 14
    assert minimum > Q(8, 10**7)
    print("Grid,", count, "rectangles, minimum slack", minimum, flush=True)
    for w, bound in sorted(prices.items()):
        assert w > 0 and w*w <= Q(".098")
        assert rice(*SIX, w*w)[1] <= bound, w
    print(len(prices), "sphere prices checked", flush=True)


def check_bands():
    source = ARCHIVE.read_text()
    table = source.split("def bands : List Band := [", 1)[1].split("]", 1)[0]
    bands = re.findall(r"⟨([-0-9., ]+)⟩", table)
    assert len(bands) == 10
    previous = Q(".789")
    maxima = []
    for line in bands:
        lo, hi, c, b, a, x, h, price = map(Q, line.split(", "))
        assert previous == lo < hi and a == 1
        previous = hi
        ell, beta = SIX if lo < Q(".83") else SEVEN if lo < Q(".84") else PEAK
        base = BASE if lo < Q(".84") else Q(".7564")
        limit = Q(".098") if lo < Q(".83") else Q(".064")
        m = -b/(2*ell)
        assert m > 0 and m/EPS >= 1/base + Q(".315")*max(0, m-1)
        assert EPS**2*(PI4-lo**2) <= m**2*limit
        assert 0 < h < x

        def priced(v):
            return [r-m/EPS*v for r in rice(ell, beta, v)]

        left, mid, right = map(priced, (x-h, x, x+h))
        assert max(left[1], right[1]) <= mid[0]
        peak = 2*mid[1] - min(left[0], right[0])
        assert price == Q(ceil(peak*10**9), 10**9)
        assert c == Q(ceil((m*price + 2*(m*beta)**2/EPS)*10**12), 10**12)
        maxima.extend((c+b*t+t*t, t) for t in (lo, hi))
    assert previous == Q(".887") and previous**2 > PI4
    worst, switch = max(maxima)
    assert worst == Q(".7131586961418321") and switch == Q(".84980769")
    assert CAP == Q(ceil(worst*10**10), 10**10) and worst < CAP
    print(len(bands), "bands, maximum", worst, "at", switch, "slack", CAP-worst)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled.")
    check_low()
    check_grid()
    check_bands()
    old = Q(1250000000, 891453589)
    assert 1/CAP == Q(5000000000, 3565793481)
    assert Q("1.4022124463") < 1/CAP < Q("1.4022124464")
    assert 1/CAP-old > Q(8, 10**6)
    print("New lower endpoint", 1/CAP, "increase", 1/CAP-old)
