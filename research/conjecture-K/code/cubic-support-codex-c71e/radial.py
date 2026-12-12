"""Replay the numerical part of the radial cubic proof, #1373.

Agent-ID: codex-4db8. Run with python3 -IB radial.py. The inputs are the
Lean declarations. Given the slopes (a, b, c) in Forms.lean, regenerate
the dual variables by rational bisection. The default run independently
checks the rounded intercepts and the cover. With --emit, print the two
lists for comparison with Lean's schedule. No optimality is assumed.
The annular sum here uses alternating Taylor bounds at one step
and a geometric progression, independently of Lean's exponential enclosure.
"""

from fractions import Fraction as Q
import json
from math import ceil, factorial
from pathlib import Path
import re
import runpy
import sys

HERE = Path(__file__).resolve().parent
OLD = runpy.run_path(str(HERE / "verify.py"))
LOWER, ANALYTIC = OLD["LOWER"], OLD["ANALYTIC"]
SIX, SEVEN, PEAK = (OLD[k] for k in ("SIX", "SEVEN", "PEAK"))
C, H, PI4, PAD, BASE = (OLD[k] for k in ("C", "H", "PI4", "PAD", "BASE"))
rice = OLD["rice"]
E, CAP = Q(".7557"), Q(".713136025")
START, END = Q(".730"), Q(".799")


def low():
    """Transport four identity-tail rows and mix the last two on a fifth interval."""
    source = (LOWER / "EnvelopeTight.lean").read_text()
    table = source.split("def envRowsTight : List EnvRow := [", 1)[1].split("]", 1)[0]
    mass = (LOWER / "MassNodes.lean").read_text().split("def massS : ℚ := ", 1)[1]
    mass = Q(mass.splitlines()[0].replace(" ", ""))
    rows = [(Q(1, 8), Q(0), Q(1, 2) + mass + Q(1, 32))]
    rows += [tuple(map(Q, line.replace(" ", "").split(",")))
             for line in re.findall(r"⟨([-0-9/, ]+)⟩", table)]
    # Combine two retained squares around the same v before transport.
    ell, beta, c = [(x+3*y)/4 for x, y in zip(rows[3], rows[4])]
    rows[4] = (ell, beta, c-3*(rows[3][1]-rows[4][1])**2/(8*H))
    text = (ANALYTIC / "HalfTiltRetune.lean").read_text()
    cells = text.split("private def cells : List Cell :=", 1)[1].split("]", 1)[0]
    previous, scale = Q(0), E / H
    assert 0 < scale <= 1 and 1 - scale*C > 0
    values = []
    for line in re.findall(r"⟨([-0-9/, ]+)⟩", cells):
        left, right, index = line.split(", ")
        left, right = Q(left), Q(right)
        assert previous == left < right
        ell, beta, c = rows[int(index)]
        for t in (left, right):
            values.append(t*t + scale*(c - 2*ell*t + C*(1 - t*t) - 2*beta**2*C/(H*(H+C))))
        previous = right
    assert previous == START and max(values) < CAP
    print(len(values)//2, "low intervals, maximum", max(values))


AXIS = Q(".56419")


def annular_trial(s, c, perpendicular=False):
    """Bisect the constant trial price derivative in exact rationals to propose a trial.

    With u = d + s/(1+d), the constant trial costs u - s + (c²/8)(1/d + 1/u).
    Round to the nearest 1/100000, then undo the +1 in Lean's trial.
    A derivative zero need not be optimal. We certify the rounded price.
    """
    left, right = Q(1, 10**6), Q(2)
    weight = c*c/8
    for _ in range(24):
        d = (left + right)/2
        u = d + s/(1+d)
        slope = (1 - s/(1+d)**2)*(1 - weight/u**2) - weight/d**2
        if perpendicular:
            slope = AXIS*(1-s-2*weight/d**2) + s*d
        if slope < 0:
            left = d
        else:
            right = d
    return int((left + right)*50000 + Q(1, 2)) - 1


def radial(emit=False):
    """Reconstruct the schedules and bound the signed annular charges."""
    folder = ANALYTIC / "RadialGame"
    forms = (folder / "Forms.lean").read_text()
    step = Q(1, 240)
    # Same lower bound on pi as Real.pi_gt_d20.
    assert AXIS**2 * Q(314159265358979323846, 10**20) >= 1
    scale = 10**30
    left = sum((-step)**j / factorial(j) for j in range(12))
    right = left + step**12 / factorial(12)
    planes = {}
    for name, line in re.findall(r"\| \.(\w+) => ⟨([-0-9., ]+)⟩", forms):
        D, a, b, c, r = planes[name] = tuple(map(Q, line.split(", ")))
        if name == "projection":
            assert (D, a, b, c, r) == (1, 0, 0, 0, 1)
            continue
        assert c > 0 and b >= 0 and r == 0 and a+b-7*b/2 >= 0
        lo, hi, total = Q(1), Q(1), Q(0)
        scaled = 0
        schedule = []
        for i in range(1680):
            s = min(t*(a+b-b*t/2)**2 for t in (i*step, (i+1)*step))

            def price(index):
                d = Q(index + 1, 100000)
                assert d > 0
                fixed = d - d*s/(1+d) + c*c/8 * (1/d + (1+d)/(d*(1+d)+s))
                if 0 < s <= 1:
                    other = AXIS*((1-s)*d + c*c/(4*d)) + (s*d*d + c*c/(4*s))/2
                    if other < fixed:
                        return other, True
                return fixed, False

            index = annular_trial(s, c)
            if 0 < s <= 1:
                second = annular_trial(s, c, perpendicular=True)
                if price(second)[0] < price(index)[0]:
                    index = second
            schedule.append(index)
            cost, chosen = price(index)
            scaled += chosen
            lo2 = Q((lo*left*scale)//1, scale)
            hi2 = Q(ceil(hi*right*scale), scale)
            total += cost * (hi-lo2 if cost >= 0 else lo-hi2)
            lo, hi = lo2, hi2
        total += c*hi
        assert len(schedule)*step == 7
        bound = 1 + a*a + b*b/2 + total
        units = ceil(bound*10**8)
        if emit:
            print(json.dumps(schedule))
            continue
        assert bound < D and D == Q(units, 10**8), (name, D, units)
        print(name, len(schedule), "annuli,", scaled, "scaled trials, D =", D)
    assert set(planes) == {"projection", "small", "middle"}
    return planes


def middle(energy):
    ell, beta, planes = OLD["check_planes"]()
    planes["base"] = planes["none"]
    row = (LOWER / "RowData04.lean").read_text().split(": Row :=")[1]
    first = row.split('"')[1].split(";")[0]
    x, y = map(Q, first.split(":"))
    assert x == 0 and y <= Q("1.2213")
    planes["origin"] = (Q("1.2213"), 0, H)
    source = (LOWER / "HalfTiltGrid.lean").read_text()
    literal = source.split("private def grid : List Strip := ")[1].split("\n]\n")[0] + "\n]"
    literal = re.sub(r"\.fixed \(some (\d+)\)", r'"\1"', literal)
    literal = literal.replace(".fixed none", '"origin"')
    literal = re.sub(r"\.([a-z]+)", r'"\1"', literal)
    grid = json.loads(literal.replace("⟨", "[").replace("⟩", "]"), parse_float=Q)
    prev, prices, values = Q(0), {}, []
    for lo, hi, last, cells in grid:
        assert prev == lo < hi and (last >= END or last >= 0 and last**2 + lo**2 >= PI4)
        end = START
        for a, b, name, (w, bound), y, method in cells:
            assert end == a < b and (name == "origin" or lo > 0)
            assert 0 <= y <= Q(".930") and prices.setdefault(w, bound) == bound
            end = b
            r0, r1, r2 = planes[name]
            D, u, v, c, r = energy[method]
            A = (E-y*BASE)/H
            L = A*C
            assert 0 <= A <= 1-y and 1-L*r >= 0 and A*r2 + y*BASE >= 0
            for t in (a, b):
                for tau in (lo, hi):
                    cost = A*(r0+r1*tau+r2*tau**2+PAD-2*ell*t)
                    cost += y*(bound-2*w*tau+BASE*tau**2-2*SIX[0]*t)
                    cost += L*(D-2*u*t-c*tau-r*t*t)
                    values.append(t*t+cost+2*(A*beta+y*SIX[1]-L*v/2)**2/(E+L*r))
        assert end == last
        prev = hi
    assert prev**2 + START**2 >= PI4 and max(values) < CAP
    for w, bound in prices.items():
        assert w > 0 and w*w <= Q(".098") and rice(*SIX, w*w)[1] <= bound
    print(len(grid), "strips,", len(values)//4, "rectangles,", len(prices), "Rice prices")


def high():
    source = (ANALYTIC / "HalfTiltGlobal.lean").read_text()
    table = source.split("def bands : List Band := [", 1)[1].split("]", 1)[0]
    for name in ("beforePeak", "firstPeak"):
        row = source.split("def " + name + " : Band :=", 1)[1].split("\n\n", 1)[0]
        table = table.replace(name, row)
    previous, values = END, []
    for line in re.findall(r"⟨([-0-9., ]+)⟩", table):
        lo, hi, c, b, a, x, h, price = map(Q, line.split(", "))
        assert previous == lo < hi and a == 1
        previous = hi
        ell, beta = SIX if lo < Q(".83") else SEVEN if lo < Q(".84") else PEAK
        base = BASE if lo < Q(".84") else Q(".7564")
        limit = Q(".098") if lo < Q(".83") else Q(".064")
        m = -b/(2*ell)
        assert m > 0 and m/E >= 1/base + Q(".315")*max(0, m-1)
        assert E**2*(PI4-lo**2) <= m**2*limit and 0 < h < x

        def priced(v):
            return [z-m/E*v for z in rice(ell, beta, v)]

        left, mid, right = map(priced, (x-h, x, x+h))
        assert max(left[1], right[1]) <= mid[0]
        assert 2*mid[1] - min(left[0], right[0]) <= price
        assert m*price + 2*(m*beta)**2/E <= c
        if lo == Q(".84352"):
            c0, b0, beta0 = prior
            w = Q(331, 400)
            cm = (1-w)*c0+w*c - 2*w*(1-w)*(beta0-m*beta)**2/E
            bm = (1-w)*b0+w*b
            values.extend((cm+bm*t+t*t, t) for t in (lo, Q(".84456")))
            lo = Q(".84456")
            assert lo < hi
        values.extend((c+b*t+t*t, t) for t in (lo, hi))
        prior = c, b, m*beta
    assert previous == Q(".887") and previous**2 > PI4 and len(values) == 20
    worst, switch = max(values)
    assert worst < CAP
    print(len(values)//2, "high intervals, maximum", worst, "at", switch, "slack", CAP-worst)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled.")
    if sys.argv[1:] == ["--emit"]:
        radial(emit=True)
        sys.exit(0)
    if sys.argv[1:]:
        sys.exit("Usage: python3 -IB radial.py [--emit]")
    low()
    middle(radial())
    high()
    print("Exact endpoint", 1/CAP, "strictly exceeds", (10**10//CAP), "/ 10^10")
