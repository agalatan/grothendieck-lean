# research/upper-channels/code/orbit-codex-0ee5/sections.py
"""Bound the reflected tail by projecting in just the fast coordinate."""

import json
from pathlib import Path
import sys
from flint import arb, ctx, fmpq as Q, fmpz_mat

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "prism-codex-0ee5"))
import basis

DATA = json.loads((HERE / "map.json").read_text())
NREF = 2500
DEG = 800
FAST = Q(19, 20)
SLOW = Q(1, 2)


def weights(edges, rate):
    y = [(-arb(rate * Q(x * x, 65536))).exp() for x in edges]
    return [a - b for a, b in zip(y, y[1:])]


def residual():
    bits = DATA["bits"]
    u, v, re, im = basis.bridge.phase.phase_cells(HERE / "phase.txt", bits)
    den = 2 ** (33 + 3 * bits)
    ctx.prec = 160
    x, y = weights(u, FAST), weights(v, SLOW)
    h, w = len(x), len(y)
    assert h <= 160 and len(re) == len(im) == 82
    # Retain exact integer entries until the last sum over radial bins.
    original = [0] * (h * w)
    projected = [0] * w
    B = basis.B
    for m in range(42):
        n = (DEG - m) // 2 + 1
        table = basis.radial((m, u, n, FAST))
        left = fmpz_mat(n, h, [table[i * 160 + j] for i in range(n) for j in range(h)])
        for k in sorted({40 + m, 40 - m}):
            if k < 0:
                continue
            for row in [re[k], im[k]]:
                assert len(row) == h * w and max(map(abs, row)) <= den
                for i, z in enumerate(row):
                    original[i] += z * z
                for i, z in enumerate((left * fmpz_mat(h, w, row)).entries()):
                    # Each radial entry is within 1/B of the exact one.
                    projected[i % w] += max(0, abs(int(z)) - h * den) ** 2
    ctx.prec = 160
    full = (
        sum(x[i] * y[j] * original[i * w + j] for i in range(h) for j in range(w))
        / den**2
    )
    low = sum(b * z for b, z in zip(y, projected)) / (B * den) ** 2
    print("Weighted energy", full, "projection error at most", full - low, flush=True)
    return full - low


if __name__ == "__main__":
    if len(sys.argv) == 1:
        residual()
    else:
        with open(sys.argv[2], "wb") as stream:
            if sys.argv[1] == "main":
                basis.write(stream, DATA, HERE)
            elif sys.argv[1] == "radial":
                basis.reflected_radials(stream, NREF)
            else:
                assert sys.argv[1] == "cells"
                basis.reflected_cells(stream, DATA, HERE, NREF)
