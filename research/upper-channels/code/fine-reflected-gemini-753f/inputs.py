# research/upper-channels/code/fine-reflected-gemini-753f/inputs.py
"""Enclose radial Laguerre integrals by ball arithmetic and emit the fixed-point transform inputs."""

from array import array
import json
from math import isqrt, prod
from multiprocessing import get_context
import os
from pathlib import Path
import sys
from flint import arb, ctx, fmpq as Q

HERE = Path(__file__).resolve().parent
ORBIT = HERE.parent / "orbit-codex-0ee5"
sys.path.insert(0, str(HERE.parent / "bridge-codex-0ee5"))

DATA = json.loads((HERE / "map.json").read_text())
N_MAIN = 1920
NREF = 10000
R_DEN = 20000
B = 1 << 58


def require(ok, msg="failed input enclosure check"):
    if not ok:
        raise ArithmeticError(msg)


def workers():
    env = os.environ.get("OMP_NUM_THREADS")
    if env and env.isdigit():
        return max(1, min(12, int(env)))
    return max(1, min(6, os.cpu_count() or 1))


def radial(args):
    a, edges, count, rate = args
    require(a >= 0 and count > 0 and len(edges) - 1 <= 160)
    # Worst-case Arb triangle-inequality radius growth of the 3-term recurrence is log2(3) < 1.63 bits/step.
    ctx.prec = int(1.63 * count) + 192
    x = [arb(rate * Q(v * v, 65536)) for v in edges]
    r = arb(a + 2) / 2
    jm = [arb(0)] * len(x)
    j = [u**r * (-u).exp() for u in x]
    lo = [u.gamma_lower(r) for u in x]
    z = [v - u for u, v in zip(lo, lo[1:])]
    values = array("q")
    pad = [0] * (160 - len(z))
    half = arb(1) / 2
    scale = B / arb(prod(range(1, a + 1))).sqrt()
    for n in range(count):
        for v in z:
            u = v * scale
            k = int((u.mid() + half).floor().unique_fmpz())
            require(abs(k) <= B and abs(u - k) < 1, "Laguerre ball enclosure exceeded 1/B")
            values.append(k)
        values.extend(pad)
        if a > 0:
            scale = scale * (arb(n + 1) / arb(n + 1 + a)).sqrt()
        two_n2 = 2 * n + 2
        two_na = 2 * n + a
        n1 = n + 1
        na = n + a
        two_n1a = 2 * n + 1 + a
        z = [(-two_na * v - 2 * (hi - low)) / two_n2 for v, hi, low in zip(z, j[1:], j)]
        jm, j = j, [((t - two_n1a) * v - na * w) / n1 for t, v, w in zip(x, j, jm)]
    return values


def write_main(out, data=DATA):
    import bridge

    edges, coeff = bridge.coefficients(ORBIT / "sines.txt")
    c, s, h, nu, noise, den = data["cell_params"]
    require(c * c + s * s == h * h and nu * nu + noise * noise == den * den)
    require(min(c, s, h, nu, noise, den) > 0)
    require(all(not any(row) for row in (coeff[0], coeff[1], coeff[-1])))
    header = array("q", [N_MAIN, B * c // h, B * s // h, B * nu // den])
    require(header.itemsize == 8)
    header.tofile(out)
    for row in coeff[2:35]:
        require(len(row) == 160**2 and max(map(abs, row)) <= 2**88)
        array("q", (v // 2**30 for v in row)).tofile(out)
    for n in range(1, N_MAIN + 1):
        array("q", (isqrt((B * B * i) // n) for i in range(n + 1))).tofile(out)
    jobs = [(a, edges, N_MAIN, Q(1)) for a in range(18)]
    with get_context("fork").Pool(workers()) as pool:
        for i, block in enumerate(pool.imap(radial, jobs)):
            require(len(block) == N_MAIN * 160)
            block.tofile(out)
            if i % 6 == 0:
                print("Checked quartic Laguerre order", i, flush=True)


def write_reflected_radials(out):
    import bridge

    g = bridge.phase.g
    t = g._parse_wide_tiger_data(
        bridge.phase.ROOT / "Grothe/Upper/Rounding/Data/WideTigerData.lean"
    )
    jobs = [(a, t[col], NREF, Q(1)) for col in ("u1", "u2") for a in range(42)]
    with get_context("fork").Pool(workers()) as pool:
        for i, block in enumerate(pool.imap(radial, jobs)):
            require(len(block) == NREF * 160)
            block.tofile(out)
            if i % 14 == 0:
                print("Checked reflected radial block", i, flush=True)


def write_reflected_cells(out, data=DATA):
    import bridge

    bits = data["bits"]
    require(0 < data["first"] < R_DEN and all(0 < r < R_DEN for r in data["r"]))
    u, v, re, im = bridge.phase.phase_cells(ORBIT / "phase.txt", bits)
    h, w = len(u) - 1, len(v) - 1
    den = 2 ** (33 + 3 * bits)
    array("q", [NREF, data["first"], len(data["r"]), *data["r"]]).tofile(out)
    for pair in zip(re, im, strict=True):
        for row in pair:
            require(len(row) == h * w and max(map(abs, row)) <= den)
            block = array("q", [0]) * (160 * 160)
            for i, x in enumerate(row):
                block[160 * (i // w) + i % w] = B * x // den
            block.tofile(out)


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions for the archived cell parsers")
    require(len(sys.argv) == 3, "usage: inputs.py <main|radial|cells> <output>")
    mode = sys.argv[1]
    dispatch = {
        "main": write_main,
        "radial": write_reflected_radials,
        "cells": write_reflected_cells,
    }
    require(mode in dispatch, f"unknown mode {mode!r}")
    with open(sys.argv[2], "wb") as stream:
        dispatch[mode](stream)


if __name__ == "__main__":
    main()
