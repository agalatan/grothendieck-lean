"""Global source-shape extrapolation; selection can change by (w,σ) vertex."""

import sys, json
from pathlib import Path
from fractions import Fraction as Q
from functools import cache
from itertools import product

sys.path.insert(0, str(Path(__file__).resolve().parent))
import seam

a = seam.a
p = a.p
HERE = Path(__file__).resolve().parent


@cache
def bracket_cost(i, src, s, e):
    const = Q(0)
    d = [Q(0)] * 6
    for wt, j, x, val, ref in p.active(i, *src, s, Q(1)):
        if not wt:
            continue
        p.checked(
            wt >= 0
            and (ref[0] == "plain" or ref[0] == "base" and ref[1]["kind"] == "anti"),
            "not a global polynomial witness",
        )
        c, ds, k = p.summary(i, x, val, ref, e)
        p.checked(k >= 0, "negative sixth cost")
        const += wt * c
        for j in range(5):
            d[j] += wt * ds[j]
        d[5] += wt * k * p.sparse.sqrt_upper(e)
    return const, tuple(d)


@cache
def cost_sources(shape, s, w, src8, src9, bs):
    imp = []
    for e in shape:
        c, d = bracket_cost(8, src8, s, e)
        b, z = bracket_cost(9, src9, s, e)
        obj = tuple((1 - w) * x + w * y for x, y in zip(d, z))
        old = a.costs(shape, s, w, e)[0]
        val = (
            (1 - w) * c
            + w * b
            + (e * min(a.dual(obj, base) for base in bs) if e else Q(0))
        )
        imp.append(old - val)
    return min(imp)


def price_tile(record, source_pairs, bases):
    shape = tuple(map(Q, record["shape"]))
    srange = tuple(map(Q, record["scaled_sigma"]))
    wrange = tuple(map(Q, record["row09_share"]))
    # Validates both historical baseline chords, source and weights.
    first = a.tile(record, bases)
    gains = []
    for (w, s), old, (c8, c9) in zip(
        product(wrange, srange), first, source_pairs, strict=True
    ):
        x = tuple(map(Q, c8))
        y = tuple(map(Q, c9))
        gains.append(max(old, cost_sources(shape, s, w, x, y, bases)))
    return gains


def check(records, tickets):
    p.checked(len(records) == len(tickets), "wrong number of source tickets")
    bs = a.load_bases()
    out = []
    for j, (record, ticket) in enumerate(zip(records, tickets, strict=True)):
        out.append([int(g * 10**12) for g in price_tile(record, ticket, bs)])
        if (j + 1) % 30 == 0:
            print(j + 1, "replayed", flush=True)
    return out


if __name__ == "__main__":
    records = json.loads(Path(sys.argv[1]).read_text())
    tickets = json.loads((HERE / "source-ticket.json").read_text())
    pairs = [
        [[tickets["shapes"][a], tickets["shapes"][b]] for a, b in t]
        for t in tickets["vertices"]
    ]
    result = check(records, pairs)
    if len(sys.argv) > 2:
        Path(sys.argv[2]).write_text(json.dumps(result, separators=(",", ":")) + "\n")
    print(
        "shape donors:",
        len(tickets["shapes"]),
        "minimum original-chord deduction",
        min(map(min, result)),
        flush=True,
    )
