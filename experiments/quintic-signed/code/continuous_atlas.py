"""Replay an unrestricted dilation of the registered plain bank on each target vertex."""

from pathlib import Path
from fractions import Fraction as Q
from functools import cache
from itertools import product
import json, sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import continuous_plain as c

a = c.a
p = c.p


def read_method(x):
    p.checked(len(x) == 3, "invalid method")
    if x[0] == "plain":
        p.checked(
            isinstance(x[1], int) and isinstance(x[2], int), "bad registered index"
        )
        return tuple(x)
    p.checked(x[0] == "source", "unknown source family")
    return (x[0], Q(x[1]), Q(x[2]))


def replay(r, ticket, methods, bases):
    old = a.tile(r, bases)
    shape = tuple(map(Q, r["shape"]))
    corners = product(map(Q, r["row09_share"]), map(Q, r["scaled_sigma"]))
    return tuple(
        max(v, c.price(shape, s, w, methods[i], methods[j], bases))
        for (w, s), v, (i, j) in zip(corners, old, ticket, strict=True)
    )


def main():
    records = json.loads(Path(sys.argv[1]).read_text())
    file = json.loads((HERE / "continuous-ticket.json").read_text())
    methods = [read_method(x) for x in file["methods"]]
    bs = a.load_bases()
    out = []
    for j, (r, t) in enumerate(zip(records, file["vertices"], strict=True)):
        out.append([int(v * 10**12) for v in replay(r, t, methods, bs)])
        if (j + 1) % 30 == 0:
            print(j + 1, "replayed", flush=True)
    if len(sys.argv) > 2:
        Path(sys.argv[2]).write_text(json.dumps(out, separators=(",", ":")) + "\n")
    print(
        "methods",
        len(methods),
        "global floor",
        min(map(min, out)),
        "highest floor",
        max(map(min, out)),
        flush=True,
    )


if __name__ == "__main__":
    main()
