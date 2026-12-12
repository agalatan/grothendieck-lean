# research/conjecture-K/code/cubic-support-codex-c71e/verify.py
"""Replay #1309 (codex-c71e) or pass --current for #1367 (codex-6832).

Uses the integer Rice evaluation from #1296. Reads the actual Lean constants
and majorants, and checks the latter with rational Bernstein coefficients.
The analytic inputs, including the quadrature error, are proved in Lean.
"""
from bisect import bisect_right
from fractions import Fraction as Q
import json
from math import ceil, comb
from pathlib import Path
import re
import runpy
import sys

HERE = Path(__file__).resolve().parent
BASELINE = runpy.run_path(str(HERE.parent / "cubic-envelope-codex-c71e/verify.py"))
rice = BASELINE["rice"]
LOWER = BASELINE["LOWER"]
ANALYTIC = BASELINE["ANALYTIC"]
PI4 = BASELINE["PI4"]
SIX, SEVEN, PEAK = (BASELINE[k] for k in ("SIX", "SEVEN", "PEAK"))
ARCHIVE = HERE / "tables_07543.txt"
CURRENT = __name__ == "__main__" and sys.argv[1:] == ["--current"]
EPS = Q("0.75475" if CURRENT else "0.7543")
CAP = Q("0.71313892" if CURRENT else "0.71314123")
START, STOP, RADIUS = map(Q, (".742", ".797", ".485") if CURRENT else (".746", ".795", ".479"))
C, H, DISCOUNT = Q(94, 1953), Q(25, 31), Q(".12678")
MEAN = Q(".886226926")
BASE = Q(".752")
PAD = Q(1, 10**11)


def positive(p, left, right, depth=9):
    """Expand (1+y)^n p((left + right*y)/(1+y)), or p(left+y) on the tail."""
    n = len(p) - 1
    t = [sum(comb(j, k)*p[j]*left**(j-k) for j in range(k, n+1)) for k in range(n+1)]
    if right is None:
        assert min(t) >= 0
        return
    assert left < right
    t = [a*(right-left)**k for k, a in enumerate(t)]
    if all(sum(comb(n-k, j-k)*t[k] for k in range(j+1)) >= 0 for j in range(n+1)):
        return
    assert depth > 0
    mid = (left+right)/2
    positive(p, left, mid, depth-1)
    positive(p, mid, right, depth-1)


def numbers(s):
    return [Q(v) for v in s.split(",")] if s else []


def check_cell(line, sigma, X, Y, lip):
    lo, hi, poly, mesh, z, weight = line.split("|")
    lo, hi, weight = map(Q, (lo, hi, weight))
    a0, a1, a2, a4, a6 = numbers(poly)
    assert a1 >= 0 and a6 >= 0 and weight >= 0 and 0 <= lo < hi
    knots = [Q(0)] + numbers(mesh)
    assert all(x < y for x, y in zip(knots, knots[1:]))
    v = numbers(z)
    if not v:
        assert weight == 0
        v = [Q(0), Q(0)]
    assert len(v) == len(knots)+1
    beta, alpha = v[-2:]
    vals = v[:-2]+[Q(0)]
    # On a knot interval phi(u)=a+b*u and its primitive is f+a*u+b*u²/2.
    integral = Q(0)
    pieces = []
    for i, t in enumerate(knots):
        u = t*t
        if i+1 == len(knots):
            pieces.append((Q(0), Q(0), integral))
            break
        du = knots[i+1]**2-u
        b = (vals[i+1]-vals[i])/du
        a = vals[i]-b*u
        pieces.append((a, b, integral-a*u-b*u*u/2))
        integral += du*(vals[i]+vals[i+1])/2
    xs = sorted(set(knots + [r/sigma for r in X]))
    for left, right in zip(xs, xs[1:]+[None]):
        j = bisect_right(X, sigma*left)-1
        slope = (Y[j+1]-Y[j])/(X[j+1]-X[j]) if j+1 < len(X) else lip
        a, b, f = pieces[bisect_right(knots, left)-1]
        g0 = (a+beta)**2-2*b*f+2*alpha*(f-a)-2*alpha**2/3
        g2 = 2*(a+beta)*b+2*alpha*(a-b)
        g4 = 3*b*b/2+alpha*b+alpha**2/3
        # Multiply the excess over the chord and weighted cut by v^4.
        p = [-2*weight*f*f, 0, 0, 0, a0-Y[j]+slope*X[j]-weight*g0,
             a1-slope*sigma, a2-weight*g2, 0, a4-weight*g4, 0, a6]
        if left == 0:
            assert f == 0
            p = p[4:]
        positive(p, left, right)

    def cost(x):
        return a0+MEAN*a1+a2+(2+x*x)*a4+(6+9*x*x+Q("40.45313")*x**3)*a6

    return lo, hi, max(cost(lo), cost(hi))+DISCOUNT*sigma*sigma


def price_table():
    if CURRENT:
        return (ANALYTIC / "HalfTiltSteinData.lean").read_text()
    # The earlier proof and #1315 use eight prices, with a different last
    # scale. Recover their exact proposals by index, independently of the
    # current table. The same polynomial replay checks both sets of prices.
    root = LOWER.parents[1]
    path = root / "research/higher-degree/code/two-bounds-codex-0ee5/tests.json"
    old = {g["sigma"]: g["tests"] for g in json.loads(path.read_bytes()) if g["row"] == 4}
    groups = []
    for s, m, n, i, j in [
        (205, 661, 3942, 2, 6), (235, 459, 1673, 1, 4), (265, 441, 2044, 1, 4),
        (295, 602, 3405, 2, 6), (325, 484, 2673, 1, 5), (355, 525, 3068, 1, 6),
        (370, 224, 2115, 0, 2),
    ]:
        tests = [dict(old[s][k], cell=[lo, hi])
                 for k, lo, hi in [(i, 0, m), (j, m, n), (9, n, 7750)]]
        groups.append({"sigma": s, "tests": tests})
    render = runpy.run_path(str(root / "tools/gen_half_tilt.py"))["render_stein"]
    return render(groups, quadratic=(14,))


def check_planes():
    assert MEAN > 0 and MEAN**2 > PI4
    data, _ = BASELINE["row"](4)
    x, y, z = data[12:]
    m, p, q, n, r, k = (u-v/DISCOUNT for u, v in zip(data[6:12], (x*x,x*y,x*z,y*y,y*z,z*z)))
    assert m > 0 and m*n > p*p and (m*n-p*p)*(m*k-q*q) >= (m*r-p*q)**2
    source = (LOWER / "RowData04.lean").read_text().split(": Row :=")[1]
    X, Y = zip(*(tuple(map(Q, t.split(":"))) for t in source.split('"')[1].split(";")))
    assert X[0] == 0 and all(x < y for x, y in zip(X, X[1:]))
    table = price_table()

    def field(name):
        return numbers(table.split("def "+name+" ")[1].split("[")[1].split("]")[0])

    radii, prices = field("radius"), field("intercept")
    cells = json.loads(table.split("def records")[1].split("  (")[1].split(" : List")[0])
    assert len(radii) == len(prices) == len(cells) == (10 if CURRENT else 8)
    planes = {"none": (data[5], 0, 0)}
    for i, (s, price, group) in enumerate(zip(radii, prices, cells)):
        assert s > 0
        prev = Q(0)
        costs = []
        for record in group:
            lo, hi, cost = check_cell(record, s, X, Y, data[4])
            assert prev == lo
            prev = hi
            costs.append(cost)
        assert prev == Q(31, 4)
        assert price == Q(ceil(max(costs)*10**9), 10**9)
        planes[str(i)] = (price, -2*s, H)
    print("Verified", len(cells), "fixed prices using", sum(map(len, cells)), "moment cells", flush=True)
    return data[0], data[1], planes


def check_low():
    source = (LOWER / "EnvelopeTight.lean").read_text()
    table = source.split("def envRowsTight : List EnvRow := [", 1)[1].split("]", 1)[0]
    mass = (LOWER / "MassNodes.lean").read_text().split("def massS : ℚ := ", 1)[1]
    mass = Q(mass.splitlines()[0].replace(" ", ""))
    rows = [(Q(1, 8), Q(0), Q(1, 2) + mass + Q(1, 32))]
    rows += [tuple(map(Q, line.replace(" ", "").split(",")))
             for line in re.findall(r"⟨([-0-9/, ]+)⟩", table)]
    source = (ANALYTIC / "HalfTiltRetune.lean" if CURRENT else ARCHIVE).read_text()
    cells = source.split("private def cells : List Cell :=", 1)[1].split("]", 1)[0]
    left = Q(0)
    ratio = EPS / H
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
        d = ratio*(c + C - 2*beta**2*C/(H*(H+C)))
        assert a > 0
        maximum = max(maximum, *(d + t*(b+a*t) for t in (lo, hi)))
        left = hi
    assert left == START and maximum < CAP
    print("Low envelope, 5 cells, maximum", maximum)


def check_grid():
    ell, beta, planes = check_planes()
    source = (LOWER / "HalfTiltGrid.lean" if CURRENT else ARCHIVE).read_text()
    literal = source.split("private def grid : List Strip := ")[1].split("\n]\n")[0] + "\n]"
    literal = re.sub(r"(?:some )?(\w+)(?=, ⟨)", r'"\1"', literal)
    grid = json.loads(literal.replace("⟨", "[").replace("⟩", "]"), parse_float=Q)
    previous = Q(0)
    minimum = CAP
    prices = {}
    count = 0
    for lo, hi, last, cells in grid:
        assert lo == previous < hi
        assert last >= STOP or last**2 + lo**2 >= PI4
        previous = hi
        end = START
        for a, b, name, (w, bound), y in cells:
            r0, r1, r2 = planes[name]
            assert end == a < b and (name == "none" or lo > 0)
            assert 0 <= y <= Q(".949" if CURRENT else ".957")
            assert prices.setdefault(w, bound) == bound
            count += 1
            end = b
            A = (EPS - y*BASE) / H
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
    assert previous**2 + START**2 > PI4
    assert (len(grid), count, len(prices)) == ((26, 48, 10) if CURRENT else (25, 38, 13))
    assert minimum > Q(1, 10**7)
    print("Grid,", count, "rectangles, minimum slack", minimum, flush=True)
    for w, bound in sorted(prices.items()):
        assert w > 0 and w*w <= Q(".098")
        assert rice(*SIX, w*w)[1] <= bound, w
    print(len(prices), "sphere prices checked", flush=True)


def check_bands():
    source = (ANALYTIC / "HalfTiltGlobal.lean" if CURRENT else ARCHIVE).read_text()
    table = source.split("def bands : List Band := [", 1)[1].split("]", 1)[0]
    bands = re.findall(r"⟨([-0-9., ]+)⟩", table)
    assert len(bands) == (11 if CURRENT else 10)
    previous = STOP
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
    if CURRENT:
        assert worst == Q(".71313891244289") and switch == Q(".8465481")
    else:
        assert worst == Q(".7131412289613057") and switch == Q(".84704163")
    assert CAP == Q(ceil(worst*10**8), 10**8) and worst < CAP
    print(len(bands), "bands, maximum", worst, "at", switch, "slack", CAP-worst)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled.")
    if sys.argv[1:] and not CURRENT:
        raise SystemExit("usage: verify.py [--current]")
    check_low()
    check_grid()
    check_bands()
    if CURRENT:
        old = Q(100000000, 71314123)
        assert 1/CAP == Q(100000000, 71313892)
        assert Q("1.4022513313") < 1/CAP < Q("1.4022513314")
        assert 1/CAP-old > Q(4542, 10**9)
    else:
        old = Q(5000000000, 3565793481)
        assert 1/CAP == Q(100000000, 71314123)
        assert Q("1.4022467891") < 1/CAP < Q("1.4022467892")
        assert 1/CAP-old > Q(3434, 10**8)
    print("New lower endpoint", 1/CAP, "increase", 1/CAP-old)
