"""Global cubic comparison and Lean band checks. Agent-ID: codex-4db8, #1241, #1245, #1260, #1262.

Run with python3 -IB verify_global.py. This checks the paper argument up
to .789, then the eight Lean bands using the three-sample peak bounds.
For the alternative shoulder proof in Appendix A also run check.py,
extended.py and verify_grid.py.
"""
from fractions import Fraction as Q
from pathlib import Path
import hashlib
import re
import sys

if not __debug__:
    raise RuntimeError("Run with assertions enabled.")

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "exterior-94-125-gemini-9a4e"))
sys.path.insert(0, str(HERE.parent / "radial-response-weights-codex-a7c4"))
import verify_exterior as exterior
import verify as weights
import verify_central_94_125 as rice

EPS = Q(94, 125)
CAP = Q(891453589, 1250000000)
PI4 = weights.PI_HI / 4
R = Q(".3")
Z = R**2
J, I, I0, IA, IB, INU = weights.checked_row(R, weights.RADII[R])


def check_gram():
    _, ((m0l, m0h), (m1l, m1h), (m2l, m2h), _) = weights.smooth_moments(R)
    # This diagonal rounds to the printed limit at six decimals.
    assert m2h / 2 + Q(395740, 10**12) < IB == Q(".646448")
    h0l, h0h = (1 + 2*Z)*m0l - 2*R, (1 + 2*Z)*m0h - 2*R
    h1l, h1h = m1l - Z*h0h, m1h - Z*h0l
    h2l, h2h = m2l - Z*h1h, m2h - Z*h1l
    # Extra terms in the remote Gram reduction.
    m3l, m3h = 2/R - 2*m0h, 2/R - 2*m0l
    m5l = Q(2, 3) * (1/R**3 - m3h)
    n5l, n5h = Q(2, 3) * (m3l - h0h), Q(2, 3) * (m3h - h0l)
    n7l = Q(2, 5) * (m5l - n5h)
    assert Z*n5l/2 >= Q(".09") and Z**2*n7l/2 >= Q(".03")
    # At every t >= .72, alpha >= .4. Check the even matrix is <= I Id.
    a = Q(".4")
    assert Q(".72")**2 / (Q(".72")**2 + I**2) >= a
    aa = I - IA + a*(h2l - 2*h1h + h0l)/2
    bb = I - IB + a*h2l/4
    cross = max(abs(h2h - h1l), abs(h2l - h1h))
    assert aa > 0 and bb > 0 and 8*aa*bb > a**2*cross**2 and INU <= I


def energy(lo):
    """Return A, B for the uniform bound A - B*t²."""
    if lo < Q(".72"):
        return (PI4, Q(0)) if lo < Q(".54") else (Q(1), Q(1))
    a = lo**2 / (lo**2 + I**2)
    remote = (1-a*(1+2*Z)/2)*I0 + a*R - Q(".09")*a**2 - Q(".03")*a**3
    assert 0 < a < 1 and (1+2*Z)/2 < 1 and remote > I
    extra = 1 - I/remote
    return I*J + extra*PI4, 1 + extra


def read_bands():
    source = HERE.parents[3] / "Grothe/LowerAnalytic/HalfTiltGlobal.lean"
    body = source.read_text().split("def bands : List Band := [", 1)[1].split("]", 1)[0]
    profiles = re.findall(r"⟨([-0-9/, ]+)⟩", body)
    assert len(profiles) == 8
    rows = {}
    left = Q(".789")
    for line in profiles:
        lo, hi, c, b, a = map(Q, line.split(", "))
        assert 0 <= left == lo < hi and a >= 0
        assert max(c + b*t + a*t*t for t in (lo, hi)) < CAP
        rows[lo, hi] = c, b, a
        left = hi
    assert left == Q(".887")
    return rows


def check_switch(bands):
    """Locate the peak of the piecewise quadratic certificate exactly."""
    join = Q(".85054671")
    c, b, a = bands[Q(".84944093"), join]
    d, e, f = bands[join, Q(".8520237")]
    assert a == f == 1 and b > e
    crossing = (d - c) / (b - e)
    assert join == Q(round(crossing * 10**8), 10**8)
    peak = max(c + b*join, d + e*join) + join**2
    assert 0 < CAP - peak < Q(1, 10**10)
    assert peak == max(
        c + b*t + a*t*t
        for (lo, hi), (c, b, a) in bands.items() for t in (lo, hi)
    )
    print("Band switch", join, "maximum", peak, flush=True)


def check_quadratic(lo, hi, c, b, a):
    assert 0 <= lo < hi and a >= 0
    value = max(c + b*t + a*t*t for t in (lo, hi))
    assert value < CAP, (lo, hi, value)
    print(hi, "clearance in trillionths, rounded down", (CAP-value)*10**12 // 1, flush=True)


def lower():
    """Replay the independent two-disk proof with the archived rows."""
    check_gram()
    manifest = HERE.parent / "exterior-codex-4d8a/inherited_rows.json"
    assert hashlib.sha256(manifest.read_bytes()).hexdigest() == (
        "9503bc50a3335eb611d46e858c9f26e46ee94b4fd15f27458a44b236b7ab3118"
    )
    rows = exterior.load_lean_rows(HERE.parents[3])
    assert exterior.E0 == Q(".745") and EPS > exterior.E0
    # Index of first old row and fraction of the next row.
    cover = [
        (3, 0, ".36"), (4, 0, ".40"), (5, 0, ".54"), (6, 0, ".635"),
        (7, 0, ".72"), (8, 0, ".759"), (9, 0, ".779"),
        (9, ".4", ".782"), (9, ".64", ".7835"), (9, ".73", ".7845"),
        (9, ".80", ".7855"), (9, ".84", ".7865"), (9, ".91", ".789"),
    ]
    lo = Q(".31")
    check_quadratic(Q(0), lo, EPS*PI4, Q(0), Q(1))
    for index, fraction, right in cover:
        theta, hi = Q(fraction), Q(right)
        assert 0 <= theta <= 1 and 0 <= lo < hi
        a, b = rows[index-1], rows[index]
        ell, beta, ceiling = [(1-theta)*x + theta*y for x, y in zip(a[1:], b[1:])]
        constant, slope = energy(lo)
        assert 1 - (EPS-exterior.E0)*slope > 0
        check_quadratic(lo, hi, 2*beta**2/EPS + ceiling + exterior.PAD
                   + (EPS-exterior.E0)*constant, -2*ell, 1-(EPS-exterior.E0)*slope)
        lo = hi
    assert lo == Q(".789")


ROW6 = (Q(".8129036"), Q(".1346442"), Q(".752"), Q(".098"))
ROW7 = (Q(".8305981"), Q(".1395547"), Q(".752"), Q(".064"))
PEAK = (Q(".8456"), Q(".1432"), Q(".7564"), Q(".064"))


# Keep each original price m/ε fixed. The first two dilations become one.
RESCALE = EPS / Q(".7519")

# Profile, dilation, sample centre, refinement, right endpoint.
TRIALS = [
    (ROW6, EPS / ROW6[2], ".05299929", 1, ".830"),
    (ROW7, EPS / ROW7[2], ".0445697", 1, ".840"),
    (PEAK, RESCALE * Q(".995"), ".03978856", 1, ".84713273"),
    (PEAK, RESCALE * Q("1.003"), ".03519390", 2, ".84944093"),
    (PEAK, RESCALE * Q("1.005"), ".03407097", 3, ".85054671"),
    (PEAK, RESCALE * Q("1.007"), ".03295817", 2, ".8520237"),
    (PEAK, RESCALE * Q("1.012"), ".03022005", 2, ".8585"),
    (PEAK, RESCALE * Q("1.033"), ".01938171", 1, ".887"),
]


def check_steps(bands):
    """Match the independent trial widths to Band.step at each Lean band."""
    source = (HERE.parents[3] / "Grothe/LowerAnalytic/HalfTiltThree.lean").read_text()
    body = source.split("def Band.step (b : Band) : ℚ :=", 1)[1].split("\n\n", 1)[0]
    steps = []
    for branch in body.split("else"):
        match = re.fullmatch(r"\s*(?:if b\.lo < ([0-9/]+) then )?([0-9/]+)\s*", branch)
        assert match, branch
        steps.append((Q(match[1]) if match[1] else None, Q(match[2])))
    for lo, _ in bands:
        step = next(h for cut, h in steps if cut is None or lo < cut)
        refinement = next(r for _, _, _, r, hi in TRIALS if lo < Q(hi))
        assert step == Q(1, 1000 * refinement), lo


def read_prices():
    """Read each branch of the Lean peak table."""
    source = (HERE.parents[3] / "Grothe/LowerAnalytic/HalfTiltPrices.lean").read_text()
    assert rice.S == 10**45
    assert "⟨x, value / 10^45⟩" in source
    body = source.split("def Band.peak (b : Band) : RicePeak :=", 1)[1].split("\n\n", 1)[0]
    prices = []
    for branch in body.split("\n  else"):
        match = re.fullmatch(
            r"\s*(?:if b\.lo < ([0-9/]+) then\s+)?"
            r"enclosure \(([0-9/]+)\) (\d+)\s*", branch
        )
        assert match, branch
        right = Q(match[1]) if match[1] else None
        prices.append((right, (Q(match[2]), int(match[3]))))
    return prices


def peak(profile, scale, at, refinement, expected):
    """Use the two opposite secants to bound the maximum, including both rays."""
    ell, beta, _, limit = profile
    x, upper = expected
    step = Q(1, 1000 * refinement)
    assert x == at and 0 < x - step < x + step < limit
    parts = [(a, b, 3 * refinement * n) for a, b, n in rice.SEGS_MED]
    left, mid, right = [
        rice.calc_rice(EPS/scale, ell, beta, v, parts)[0]
        for v in (x - step, x, x + step)
    ]
    assert max(left.hi, right.hi) <= mid.lo
    assert 2*mid.hi - min(left.lo, right.lo) <= upper
    return Q(upper, rice.S)


def upper(bands):
    check_steps(bands)
    prices = read_prices()
    assert len(prices) == len(TRIALS)
    lo = Q(".789")
    for i, (profile, scale, at, refinement, right) in enumerate(TRIALS):
        ell, beta, base, limit = profile
        hi = Q(right)
        # The final branch is unconditional.
        threshold, expected = prices[i]
        assert threshold == (hi if i + 1 < len(TRIALS) else None)
        assert 0 < lo < hi
        assert scale/EPS - 1/base >= Q(".315") * max(0, scale - 1)
        # The actual projected trial is within the certified ball on every band.
        assert (EPS/scale)**2 * (PI4 - lo**2) <= limit
        cost = scale * peak(profile, scale, Q(at), refinement, expected) + 2*(scale*beta)**2/EPS
        c, b, a = bands.pop((lo, hi))
        assert b == -2*scale*ell and a == 1
        assert c == Q(-(-cost * 10**12 // 1), 10**12)
        check_quadratic(lo, hi, c, b, a)
        lo = hi
    assert lo**2 > PI4 and Q("1.4022042374") < 1/CAP < Q("1.4022042375")
    print(f"HalfTiltPrices.lean matched {len(prices)} three-sample bounds.")


if __name__ == "__main__":
    bands = read_bands()
    check_switch(bands)
    lower()
    upper(bands)
    assert not bands
