"""Exact replay of the pure cubic phase penalty. Agent-ID: codex-c71e, #1315.

Run with python3 -IB verify.py. Uses only Python's standard library and
the #1313 verifier for the same Stein majorants and integer Rice quadrature.
All numerical inputs are integers or rational strings.
"""
from fractions import Fraction as Q
from functools import cache
from math import factorial, isqrt
from pathlib import Path
import json
import re
import runpy

if not __debug__:
    raise RuntimeError("Run with assertions enabled.")

HERE = Path(__file__).resolve().parent
support = runpy.run_path(str(HERE.parent / "cubic-support-codex-c71e/verify.py"))
LOWER, PI4, rice = (support[k] for k in ("LOWER", "PI4", "rice"))
rice = cache(rice)
H, C, PAD, BASE = (support[k] for k in ("H", "C", "PAD", "BASE"))
E, CAP = Q(".7553"), Q(".713137")
START, END = Q(".725"), Q(".799")
T0, D0 = Q(".794"), Q(".315")
PRICE = Q(".379")
T1, D1 = Q(".835"), Q(".303")
NORM = Q(".0064")
PI_LO = Q("3.1415")


def root(x, up=False):
    """Lower or upper bound on the nonnegative square root."""
    assert x >= 0
    return Q(isqrt(int(10**12*x)) + int(up), 10**6)


def exp_sum(t, n):
    """Even order bounds exp(-t) above and odd order bounds it below."""
    assert t >= 0
    return sum((-t)**k/factorial(k) for k in range(n+1))


def amplitude(t, a, b):
    return root(t) * (a + b - b*t/2)


def price(s, p):
    # The positive part is essential when the trial amplitude exceeds one.
    coeff = (p*p + Q("1.274")*p/s + 1/s**2)/88
    return Q(".565") * max(0, root(1+p*p, True)-p*s) + coeff


def residual():
    # Real.pi_gt_d4 and Real.pi_lt_d20 in Mathlib.Analysis.Real.Pi.Bounds.
    rho = Q(".887")
    assert PI4 == Q(314159265358979323847, 4*10**20) < rho**2
    assert 1 < Q(".565")**2*PI_LO and 4 < Q("1.274")*PI_LO
    for a, b in ((T0, D0), (T1, D1)):
        assert b > 0 and a + b - b*Q(11, 4) > 0
    total = rho*exp_sum(Q(11, 2), 40)
    norm = Q(0)
    for i in range(352):
        lo, hi = Q(i, 64), Q(i+1, 64)
        # Both amplitudes are nonnegative and concave on the interval.
        s = min(amplitude(t, T0, D0) for t in (lo, hi))
        best = min([rho] + [price(s, Q(j, 10)) for j in range(61) if s > 0])
        total += best*(exp_sum(lo, 40)-exp_sum(hi, 41))
        s1 = min(amplitude(t, T1, D1) for t in (lo, hi))
        norm += max(0, s1-1)**2 * (exp_sum(lo, 41)-exp_sum(hi, 40))
    assert total < PRICE, "annulus price"
    assert total <= Q(".378791668") and norm >= Q(".006428767")
    assert norm > NORM, "norm penalty"
    print("352 annuli and tail, phase price (ceil) and norm penalty (floor) in 1e-9",
          -((-total*10**9)//1), norm*10**9//1, flush=True)


def low():
    source = (LOWER / "EnvelopeTight.lean").read_text()
    table = source.split("def envRowsTight : List EnvRow := [", 1)[1].split("]", 1)[0]
    mass = (LOWER / "MassNodes.lean").read_text().split("def massS : ℚ := ", 1)[1]
    mass = Q(mass.splitlines()[0].replace(" ", ""))
    rows = [(Q(1, 8), Q(0), Q(1, 2) + mass + Q(1, 32))]
    rows += [tuple(map(Q, line.replace(" ", "").split(",")))
             for line in re.findall(r"⟨([-0-9/, ]+)⟩", table)]
    r = E/H
    assert 0 < r <= 1 and 1-r*C > 0
    ends = [Q(0), Q(".29"), Q(".5"), Q(".63"), START]
    prices = []
    for i, (a, b) in enumerate(zip(ends, ends[1:])):
        assert a < b
        ell, beta, c = rows[i]
        for t in (a, b):
            prices.append((1-r*C)*t*t - 2*r*ell*t + r*(c+C-2*beta**2*C/(H*(H+C))))
    assert max(prices) < Q(".712986") < CAP
    print("Four low intervals below 0.712986", flush=True)


def energy_ceiling(t, tau, mode):
    """For either residual estimate, d is bounded by the first entry plus b*z."""
    assert mode in (1, 2)
    if mode == 1:
        a, b, penalty = T0, D0, (tau-PRICE)/11
    else:
        a, b, penalty = T1, D1, NORM
    return 1+a*a+b*b/2-2*a*t-penalty, b


def sphere_floor(tau, radii):
    """Lower bound for F(w²)-2*w*tau over the full admissible radius interval."""
    ell, beta = support["SIX"]
    assert ell >= 2*beta >= 0 and tau >= 0
    points = sorted((w*w, pair[0]) for w, pair in radii.items())
    limit = Q(".098")
    assert points[-1][0] < limit
    points.append((limit, rice(ell, beta, limit)[0]))
    # For radii up to the first sample, use the triangle inequality and E|Z| <= 1.
    first = min(radii)
    assert first == Q(".034")
    costs = [radii[first][0] - 2*first*(1+tau)]
    for (lo, flo), (hi, fhi) in zip(points, points[1:]):
        # A chord of lower enclosures lies below the concave function of variance.
        assert 0 < lo < hi and flo < fhi
        slope = (fhi-flo)/(hi-lo)
        w = tau/slope
        if w*w < lo:
            costs.append(flo-2*tau*root(lo, True))
        elif w*w > hi:
            costs.append(fhi-2*tau*root(hi, True))
        else:
            costs.append(flo-slope*lo-tau*w)
    return min(costs) + BASE*tau*tau


def obstructions(ell, beta, planes, radii):
    """Omitting either penalty fails, even with arbitrary weights on these tests."""
    ell6, beta6 = support["SIX"]
    assert 0 < BASE < E < H
    for t, tau, z, retained, threshold in [
        (Q(".762"), Q(".4524"), Q("-.298"), 2, Q(".71326")),
        (Q(".775"), Q(".3598"), Q("-.3157"), 1, Q(".71318")),
    ]:
        assert START <= t <= END and t*t+tau*tau < PI_LO/4
        q = z*z/2
        d0, b = energy_ceiling(t, tau, retained)
        d = min(1-t*t-q, d0+b*z)
        raw = min(r0+r1*tau+r2*tau*tau for r0, r1, r2 in planes.values()) + PAD
        sphere = sphere_floor(tau, radii)
        # At this fixed z the relaxed expression is affine in the test weight.
        for y in (Q(0), (H-E)/(H-BASE)):
            A = (E-y*BASE)/H
            value = (t*t-E*q + A*(raw-2*ell*t-2*beta*z+C*d)
                     + y*(sphere-2*ell6*t-2*beta6*z))
            assert value > threshold > CAP
    print("Both omissions fail even with free weights and continuous radii", flush=True)


def middle(strips):
    ell, beta, planes = support["check_planes"]()
    # Take the zero remote trial directly in the integrated fourth row.
    source = (LOWER / "RowData04.lean").read_text().split(": Row :=")[1]
    x0, y0 = map(Q, source.split('"')[1].split(";")[0].split(":"))
    assert x0 == 0 and y0 == Q(610637245059, 500000000000) < Q("1.22130")
    planes = {**planes, "8": (Q("1.22130"), 0, H)}
    ell6, beta6 = support["SIX"]
    # Each row has an upper remote endpoint and a list of cells.
    # A cell specifies upper amplitude, support index (-1 for uniform, 8 for zero),
    # sphere radius, sphere weight and penalty (0 for none, 1 for phase, 2 for norm).
    left = Q(0)
    radii, prices = {}, []
    counts = [0, 0, 0]
    for end, cells in strips:
        assert type(end) is int and cells
        right = Q(end, 10**6)
        assert left < right
        a = START
        for line in cells:
            assert all(type(u) is int for u in line)
            top, index, radius, weight, mode = line
            b, w, y = Q(top, 10**6), Q(radius, 1000), Q(weight, 1000)
            assert a < b and mode in (0, 1, 2)
            assert index in (-1, 8) or left > 0, "positive remote norm required"
            assert w > 0 and w*w <= Q(".098")
            if w not in radii:
                radii[w] = rice(ell6, beta6, w*w)
            r0, r1, r2 = planes["none" if index == -1 else str(index)]
            A = (E-y*BASE)/H
            assert 0 <= y <= 1 and 0 <= A <= 1-y, "invalid weights"
            # Each variable occurs in its own convex quadratic.
            assert (mode != 0 or 1-A*C >= 0) and A*r2 + y*BASE >= 0
            counts[mode] += 1
            for t in (a, b):
                for tau in (left, right):
                    raw = r0 + r1*tau + r2*tau*tau + PAD
                    base = t*t + A*(raw-2*ell*t) + y*(
                        radii[w][1]-2*w*tau+BASE*tau*tau-2*ell6*t)
                    zcoef = A*beta+y*beta6
                    if mode:
                        d, beta0 = energy_ceiling(t, tau, mode)
                        value = base+A*C*d + 2*(zcoef-A*C*beta0/2)**2/E
                    else:
                        value = base+A*C*(1-t*t) + 2*zcoef**2/(E+A*C)
                    prices.append(value)
            a = b
        assert a >= END or a*a+left*left >= PI4, "incomplete strip"
        left = right
    assert left == Q(".512") and left*left + START*START > PI4
    assert len(strips) == 23 and len(prices) == 4*62 and len(radii) == 17
    obstructions(ell, beta, planes, radii)
    assert CAP-max(prices) > Q(1, 10**7), "insufficient clearance"
    assert counts == [4, 19, 39]
    print("62 rectangles (ordinary, phase, norm)", counts, "slack above 1e-7", flush=True)


# Undilated profile, right endpoint, dilation, central variance and step.
BANDS = """
SIX   .830000 1.005759 .05217758 .00040
SEVEN .842000 1.005759 .04377104 .00010
PEAK  .845214 0.998546 .04034466 .00010
PEAK  .845521 0.999500 .03978813 .00010
PEAK  .845671 0.999900 .03955549 .00009
PEAK  .845817 1.000160 .03940450 .00008
PEAK  .846042 1.000510 .03920152 .00009
PEAK  .846613 1.001150 .03883118 .00010
PEAK  .847941 1.003000 .03776662 .00015
PEAK  .851104 1.007000 .03549490 .00020
PEAK  .856912 1.017000 .02999182 .00040
PEAK  .887000 1.033000 .02169181 .00100
"""
BLEND = Q(1, 4)


def high_profile(name, left, m, x, step):
    """Price e*s3 - p1 by an affine function, retaining both t and z."""
    ell, beta = support[name]
    limit = Q(".098") if name == "SIX" else Q(".064")
    base = Q(".7564") if name == "PEAK" else BASE
    assert 0 < step < x and m > 0
    assert m/E >= 1/base + Q(".315")*max(m-1, 0), "insufficient dilation"
    assert E**2*(PI4-left**2) <= m**2*limit

    def priced(v):
        return [z-m/E*v for z in rice(ell, beta, v)]

    before, center, after = map(priced, (x-step, x, x+step))
    assert max(before[1], after[1]) <= center[0]
    peak = 2*center[1] - min(before[0], after[0])
    return (m*peak, m*ell, m*beta), m*center[0]


def high():
    # The profiles have only a lower endpoint restriction. The row 7 price
    # remains valid when we mix it with the first peak price on [.842,.8435].
    left, prices = END, []

    def certify(lo, hi, profile):
        assert lo < hi
        c, ell, beta = profile
        for t in (lo, hi):
            value = t*t - 2*ell*t + c + 2*beta**2/E
            assert value < CAP, "upper band fails"
            prices.append((value, t))

    previous = None
    for line in BANDS.strip().splitlines():
        name, *args = line.split()
        right, m, x, step = map(Q, args)
        profile, lower = high_profile(name, left, m, x, step)
        # At this amplitude even the best global J price, taken separately
        # on each profile, cannot close the square under the target.
        t = Q(".843")
        _, ell, beta = profile
        assert t*t-2*ell*t + lower + 2*beta**2/E > Q(".7131378") > CAP
        if left == Q(".842"):
            assert name == "PEAK" and previous is not None and 0 <= BLEND <= 1
            mixed = tuple(BLEND*a + (1-BLEND)*b for a, b in zip(previous, profile))
            certify(left, Q(".8435"), mixed)
            left = Q(".8435")
        certify(left, right, profile)
        previous = profile
        left = right
    assert len(prices) == 26 and left == Q(".887") and left**2 > PI4
    worst, switch = max(prices)
    assert switch == Q(".845817") and CAP-worst > Q(83, 10**9)
    print("Thirteen high intervals, largest endpoint at", switch,
          "slack in units of 1e-12 (floor)", (CAP-worst)*10**12//1)


if __name__ == "__main__":
    residual()
    low()
    middle(json.loads((HERE / "grid.json").read_bytes()))
    high()
    assert 1/CAP == Q(1000000, 713137)
    assert 1/CAP-Q(100000000, 71314123) > Q(8317, 10**9)
    assert Q("1.4022551066") < 1/CAP < Q("1.4022551067")
    print("Pure cubic lower endpoint", 1/CAP)
