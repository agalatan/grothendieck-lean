"""Standalone rational replay for arbitrary scales of the registered row08/09 witnesses."""

from fractions import Fraction as Q
from functools import cache
from itertools import product
from pathlib import Path
import json
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import anti_dilation as anti
import continuous_atlas as plain

a = anti.a
p = anti.p


def vertices(record):
    shape = tuple(map(Q, record["shape"]))
    return tuple(
        (shape, s, w)
        for w, s in product(map(Q, record["row09_share"]), map(Q, record["scaled_sigma"]))
    )


def checked_price(v, ticket, bases, with_anti):
    shape, s, w = v
    p.checked(len(ticket) == 2, "expected separate plain and anti node selections")
    methods = [plain.read_method(m) for m in ticket[0]]
    p.checked(len(methods) == 2, "expected one plain or source method per row")
    previous = anti.direct.price(shape, s, w, *methods, bases)
    if not with_anti:
        return previous
    ids = ticket[1]
    p.checked(len(ids) == 2, "expected one anti witness per row")
    for row, j in zip((8, 9), ids, strict=True):
        p.checked(type(j) is int and 0 <= j < len(p.bank(row, False)["bank"]), "unregistered anti witness")
    return max(previous, anti.price(shape, s, w, *ids, bases))


def read(path):
    return json.loads(Path(path).read_text())


def write(path, value):
    Path(path).write_text(json.dumps(value, separators=(",", ":")) + "\n")


def replay(records, tickets, out_prefix):
    bases = a.load_bases()
    memo = {}
    old_rows, new_rows = [], []
    for n, (record, selection) in enumerate(zip(records, tickets, strict=True), 1):
        baseline = a.tile(record, bases)
        old, new = [], []
        for key, trial, base in zip(vertices(record), selection, baseline, strict=True):
            ident = (key, json.dumps(trial, sort_keys=True))
            if ident not in memo:
                prior = checked_price(key, trial, bases, False)
                total = checked_price(key, trial, bases, True)
                memo[ident] = prior, total
            prior, total = memo[ident]
            old.append(int(max(prior, base) * 10**12))
            new.append(int(max(total, base) * 10**12))
        old_rows.append(old)
        new_rows.append(new)
        if n % 60 == 0:
            print("replayed", n, flush=True)
    if not records:
        raise ValueError("empty geometry")
    write(out_prefix + "-continuous.json", old_rows)
    write(out_prefix + "-anti.json", new_rows)
    for label, rows in (("plain", old_rows), ("anti", new_rows)):
        print(label, len(rows), "tile floor range", min(map(min, rows)), max(map(min, rows)), flush=True)
    print("strictly improved tile minima", sum(min(x)<min(y) for x,y in zip(old_rows,new_rows)), flush=True)


if __name__ == "__main__":
    replay(read(sys.argv[1]), read(sys.argv[2]), sys.argv[3])
