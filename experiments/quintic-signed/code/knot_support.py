"""Joint raw and support-conditioned prices at a shared scaled radial knot."""

from fractions import Fraction as Q
from pathlib import Path
import json
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pooled_prices as p
from rational_scalar import cubic, certify_mean, MU_UP

SHAPE = (Q(".10"), Q(".12"))
SHARES = (Q(".451"), Q(".454"))
KNOT = Q(7, 30)
LAM = Q(".346")
PRICES = {
    Q(0): (Q(0), Q(2334351,10**12)),
    Q(".937724"): (Q(".11"), Q(2830025,10**12)),
    Q(".9377262"): (Q(".16"), Q(3109476,10**12)),
}


def incident_chords():
    """Both reference chord pairs serve the same knot, with σ in scaled units."""
    pairs = []
    for side in ("left", "right"):
        rows = []
        for i in (8, 9):
            ns, _ = p.knots(i, *SHAPE)
            adj = [
                (x, v, y, z)
                for (x, v), (y, z) in zip(ns, ns[1:])
                if (x < KNOT <= y if side == "left" else x <= KNOT < y)
            ]
            p.checked(len(adj) == 1, "missing incident chord")
            rows.append((i, *adj[0]))
        pairs.append(tuple(rows))
    p.checked(
        pairs[0][0] == pairs[1][0]
        and pairs[0][1][3] == KNOT == pairs[1][1][1]
        and pairs[0][1][4] == pairs[1][1][2],
        "row09 knot ordinate mismatch",
    )
    return tuple(pairs)


def knot_discounts(path=None):
    data = json.loads((Path(path) if path else HERE / "knot_duals.json").read_text())
    certify_mean()
    a, b, c, d = cubic(LAM, Q(1, 4), Q(1, 2), Q(5))
    p.checked(d > 0, "negative common sixth coefficient")
    delta = p.header(8)[0][2]
    p.checked(delta == p.header(9)[0][2] and delta > 0, "unequal scales")
    original = incident_chords()
    out = {}
    for Cstr, record in data.items():
        C = Q(Cstr)
        p.checked(C in PRICES and C not in out, "unexpected support gate")
        gamma, threshold = PRICES[C]
        minimum = None
        for w, duals in zip(SHARES, record, strict=True):
            ks = p.active(8, *SHAPE, KNOT, 1 - w) + p.active(9, *SHAPE, KNOT, w)
            # Each original weighted surface has exactly the same value at the anchor.
            old = sum(k[0] * k[3] for k in ks)
            for arms in original:
                raw = sum(
                    weight * ((hi - KNOT) * vl + (KNOT - lo) * vr) / (hi - lo)
                    for weight, (_, lo, vl, hi, vr) in zip((1 - w, w), arms)
                )
                p.checked(raw == old, "different original chord surface at anchor")
            upper = max(
                p.dual_upper(
                    ks,
                    e,
                    cert,
                    (
                        gamma * (MU_UP * (a + b + c * (2 + e) + d * (6 + 9 * e)) - C),
                        gamma * MU_UP * d,
                    ),
                )
                for e, cert in zip(SHAPE, duals, strict=True)
            )
            v = old - upper
            minimum = v if minimum is None else min(minimum, v)
        p.checked(minimum > threshold, "insufficient common-knot improvement")
        out[C] = minimum
    p.checked(out.keys() == PRICES.keys(), "missing common-knot price")
    return out


if __name__ == "__main__":
    for C, improvement in knot_discounts().items():
        print(C, int(improvement * 10**12))
