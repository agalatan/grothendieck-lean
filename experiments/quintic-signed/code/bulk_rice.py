"""Generate short rational price sheets for the public pair of rows; each sheet keeps a fixed gamma."""

from fractions import Fraction as Q
from itertools import product
from math import floor
from pathlib import Path
import json, sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rice_atlas as ra
import pool_atlas as a

P = 10**12
GS = tuple(map(Q, ("0", ".005", ".0125", ".025", ".05", ".1")))


def slope(srange):
    # This proposal may be chosen arbitrarily. All supporting rows are checked independently.
    u = sum(srange) / (2 * a.p.header(8)[0][2])
    x = u / ra.cert_mu()
    return Q(round(1000 * x * (1 + x * x / 2)), 1000)


def sheets(r, bases):
    old = a.tile(r, bases)
    s = tuple(map(Q, r["scaled_sigma"]))
    w = tuple(map(Q, r["row09_share"]))
    t = Q(r["t_interval"][0])
    shape = tuple(map(Q, r["shape"]))
    lam = slope(s)
    out = []
    for g in GS[1:]:
        values = [
            floor(ra.signed_corner(shape, z, y, t, lam, g, bases) * P)
            for y, z in product(w, s)
        ]
        out.append((str(g), values))
    # Only a t-invariant Pareto deletion: a greater slope AND all higher ordinates dominate.
    non = []
    for i, (g, v) in enumerate(out):
        if not any(
            j != i and Q(h) >= Q(g) and all(xx >= yy for xx, yy in zip(x, v))
            for j, (h, x) in enumerate(out)
        ):
            non.append((g, v))
    return dict(slope=str(lam), old=[floor(y * P) for y in old], add=non)


if __name__ == "__main__":
    records = json.loads(Path(sys.argv[1]).read_text())
    bs = a.load_bases()
    out = []
    for i, r in enumerate(records):
        out.append(sheets(r, bs))
        if i % 15 == 14:
            print(i + 1, "of", len(records), flush=True)
    Path(sys.argv[2]).write_text(json.dumps(out, separators=(",", ":")) + "\n")
    changes = [
        max([0] + [min(y - x for x, y in zip(a["old"], b)) for g, b in a["add"]])
        for a in out
    ]
    print(
        "whole-tile gains over all four old vertices:",
        sum(z > 0 for z in changes),
        "of",
        len(changes),
        "best",
        max(changes),
        flush=True,
    )
