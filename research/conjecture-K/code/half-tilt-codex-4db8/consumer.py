"""Exact response intervals for the joint half-tilt bound, issue #1237.

Agent-ID: codex-4db8. Run with python3 -I -B consumer.py.
The proof and its analytic inputs are in the companion CONSUMER.txt.
"""
from fractions import Fraction as Q
from math import isqrt
from pathlib import Path
import sys

if not __debug__:
    raise RuntimeError("Run without -O because the checks use assertions.")

# Recompute the two §8.13(ii) benchmarks with the original integer Rice verifier.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "exterior-94-125-gemini-9a4e"))
import verify_central_94_125 as rice

EPS = Q(94, 125)
PRICE = 1 / EPS
U = Q(8, 125)
PI_OVER_FOUR = Q(rice.PI.hi, 4 * rice.S)
CUT_VALUE = Q("1.324964581")
NO_CLIP = Q(".820")
SWITCH = Q(".831")
END = Q(".840")


def verify_profile(index, a, beta, ceiling):
    row = rice.ROWS_94_125[index - 1]
    ell = a + 2 * beta
    assert tuple(map(Q, row[2:4])) == (ell, beta)
    result = rice.certify_row(EPS, row, rice.SEGS_MED)
    # Only use the exact rational accepted bound. Ignore the decimal log fields.
    assert Q(result["S_upper_accepted"]) == ceiling
    return ell, beta, ceiling


def energy_limit(t):
    return EPS**2 * (PI_OVER_FOUR - t**2)


def visible_max(row, left, right):
    ell, beta, _ = row
    assert 0 < left <= right
    return max(t**2 - 2 * ell * t for t in (left, right)) + 2 * PRICE * beta**2


def clipped_upper(row, left, right):
    # The radius decreases in t. Round sqrt(u/U) upwards to a rational.
    ratio_sq = energy_limit(left) / U
    assert ratio_sq >= 1
    scale = 10**12
    ratio = Q(1 + isqrt(ratio_sq.numerator * scale**2 // ratio_sq.denominator), scale)
    assert ratio**2 >= ratio_sq
    return visible_max(row, left, right) + CUT_VALUE + PRICE * U * (ratio - 1)**2


def main():
    row6 = verify_profile(6, Q(".5436152"), Q(".1346442"), Q("1.325096"))
    row7 = verify_profile(7, Q(".5514887"), Q(".1395547"), Q("1.3510832"))
    ell, beta, s6 = row6
    value, _ = rice.calc_rice(EPS, ell, beta, U, rice.SEGS_MED)
    assert Q(value.hi, rice.S) < CUT_VALUE
    assert ell < NO_CLIP < SWITCH < END
    assert energy_limit(NO_CLIP) < U
    # The third column is a strict lower bound on the clearance, in billionths.
    for left, cap, reserve in [
        (Q(".80553"), Q(".713245"), 167),
        (Q(".8063"), Q(".71316"), 7531),
        (Q(".807"), Q(".71308"), 5027),
    ]:
        assert left < ell
        bounds = [
            visible_max(row6, left, SWITCH) + s6,
            clipped_upper(row6, left, ell),
            clipped_upper(row6, ell, NO_CLIP),
            visible_max(row7, SWITCH, END) + row7[2],
        ]
        margin = cap - max(bounds)
        assert margin > Q(reserve, 10**9)
        print(f"t in [{left}, {END}], cap {cap}, clearance > {reserve}/10^9")
    assert Q(".71308") < Q(".71316") < 1 / Q("1.4020548774") < Q(".713245")


if __name__ == "__main__":
    main()
