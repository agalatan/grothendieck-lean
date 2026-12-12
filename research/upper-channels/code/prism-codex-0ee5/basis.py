# research/upper-channels/code/prism-codex-0ee5/basis.py
"""Enclose radial integrals and write the fixed-point transform input."""

from array import array
import json
from math import isqrt, prod
from multiprocessing import get_context
from pathlib import Path
import sys
from flint import arb, ctx, fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "bridge-codex-0ee5"))
import bridge

DATA = json.loads((HERE / "map.json").read_text())
N = 1450
B = 1 << 58
if not __debug__:
    raise RuntimeError("Enable assertions")


def radial(args):
    a, edges, *opts = args
    count, rate = opts if opts else (N, Q(1))
    ctx.prec = 2 * count + 256
    x = [arb(rate * Q(v * v, 65536)) for v in edges]
    r = arb(a + 2) / 2
    jm = [arb(0)] * len(x)
    j = [u**r * (-u).exp() for u in x]
    lo = [u.gamma_lower(r) for u in x]
    z = [v - u for u, v in zip(lo, lo[1:])]
    values = array("q")
    for n in range(count):
        scale = B / arb(prod(range(n + 1, n + a + 1))).sqrt()
        for v in z:
            u = v * scale
            k = int((u.mid() + arb(1) / 2).floor().unique_fmpz())
            assert abs(k) <= B and abs(u - k) < 1
            values.append(k)
        values.extend([0] * (160 - len(z)))
        z = [
            (-(2 * n + a) * v - 2 * (hi - low)) / (2 * n + 2)
            for v, hi, low in zip(z, j[1:], j)
        ]
        jm, j = j, [
            ((t - (2 * n + 1 + a)) * v - (n + a) * w) / (n + 1)
            for t, v, w in zip(x, j, jm)
        ]
    return values


def reflected_radials(out, count=N):
    g = bridge.phase.g
    t = g._parse_wide_tiger_data(
        bridge.phase.ROOT / "Grothe/Upper/Rounding/Data/WideTigerData.lean"
    )
    jobs = [(a, t[col], count, Q(1)) for col in ("u1", "u2") for a in range(42)]
    with get_context("fork").Pool(6) as pool:
        for i, block in enumerate(pool.imap(radial, jobs)):
            assert len(block) == count * 160
            block.tofile(out)
            if i % 10 == 0:
                print("Reflected radial block", i, flush=True)


def reflected_cells(out, data=DATA, here=HERE, count=N):
    bits = data["bits"]
    u, v, re, im = bridge.phase.phase_cells(here / "phase.txt", bits)
    h, w = len(u) - 1, len(v) - 1
    den = 2 ** (33 + 3 * bits)
    array("q", [count, data["first"], len(data["r"]), *data["r"]]).tofile(out)
    for pair in zip(re, im, strict=True):
        for row in pair:
            assert len(row) == h * w and max(map(abs, row)) <= den
            block = array("q", [0]) * (160 * 160)
            for i, x in enumerate(row):
                block[160 * (i // w) + i % w] = B * x // den
            block.tofile(out)


def write(out, data=DATA, here=HERE):
    edges, coeff = bridge.coefficients(here / "sines.txt")
    c, s, h, nu, noise, den = data["cell_params"]
    assert c * c + s * s == h * h and nu * nu + noise * noise == den * den
    assert min(c, s, h, nu, noise, den) > 0
    assert all(not any(row) for row in (coeff[0], coeff[1], coeff[-1]))
    header = array("q", [N, B * c // h, B * s // h, B * nu // den])
    assert header.itemsize == 8
    header.tofile(out)
    for row in coeff[2:35]:
        assert len(row) == 160**2 and max(map(abs, row)) <= 2**88
        array("q", (v // 2**30 for v in row)).tofile(out)
    # First index of each rotation is the second coordinate's occupation.
    for n in range(1, N + 1):
        array("q", (isqrt((B * B * i) // n) for i in range(n + 1))).tofile(out)
    with get_context("fork").Pool(5) as pool:
        for i, block in enumerate(pool.imap(radial, [(a, edges) for a in range(18)])):
            assert len(block) == N * 160
            block.tofile(out)
            print("Checked Laguerre order", i, flush=True)


if __name__ == "__main__":
    with open(sys.argv[1], "wb") as stream:
        {"main": write, "radial": reflected_radials, "cells": reflected_cells}[
            sys.argv[2]
        ](stream)
