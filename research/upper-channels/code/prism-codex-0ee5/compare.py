# research/upper-channels/code/prism-codex-0ee5/compare.py
"""Regression against the degree-501 transforms with the new input cells."""

from array import array
from pathlib import Path
import subprocess
import sys
from flint import arb, fmpq as Q

sys.path.insert(0, str(Path(__file__).resolve().parent))
from verify import bridge, DATA, HERE, N, B, ERR, main_head, read


def equal_rates(root):
    # The old signed transform projects both degrees onto their sum.
    cells = array("q")
    with (root / "cells").open("rb") as f:
        cells.frombytes(f.read())
    assert cells[0] == N and cells[2] == len(DATA["r"])
    cells[: 3 + cells[2]] = array("q", [N, 950, 1, 950])
    with (root / "equal").open("wb") as f:
        cells.tofile(f)
    subprocess.run(
        [root / name for name in ("rotate", "equal", "control", "radial")], check=True
    )
    rows = bridge.phase.reflected(path=HERE / "phase.txt", bits=DATA["bits"])
    before = bridge.head(rows, [950 * 10**12, -50 * 10**12], [])
    after = read(root / "control", N, True)
    delta = sum(abs(before[2 * i + 1] - arb(Q(next(after), 2**90))) for i in range(251))
    print("Equal-rate reflected l1 discrepancy", delta, flush=True)
    assert delta < arb(ERR)


def quartic(path):
    edges, cr = bridge.coefficients(HERE / "sines.txt")
    rows = bridge.transform(edges, cr, data=DATA)
    before = bridge.head(rows, DATA["p_ints"], DATA["q_ints"])
    counts = [min(2 * k + 2, N - k) for k in range(N)]
    weights = read(path, sum(counts), False)
    small = [[next(weights) for v in range(counts[k])] for k in range(251)]
    delta = arb(0)
    for v, row in rows:
        for u, (lo, hi) in row:
            target = arb(Q(lo + hi, 2**129), Q(hi - lo, 2**129))
            delta += abs(arb(Q(small[(u + v - 1) // 2][v], B * B)) - target)
    print("Quartic energy l1 discrepancy", delta, flush=True)
    assert delta < arb(ERR)
    after = main_head(path)
    next(after)
    next(after)
    delta = sum(abs(before[2 * i + 1] - arb(next(after))) for i in range(251))
    print("Quartic composition l1 discrepancy", delta, flush=True)
    assert delta < arb(ERR)


if __name__ == "__main__":
    root = Path(sys.argv[1])
    equal_rates(root)
    quartic(root / "price")
