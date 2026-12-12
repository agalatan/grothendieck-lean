# research/upper-channels/code/two-bounds-codex-0ee5/energies.py
"""Exact finite Laurent expansion and the repository's dyadic Hermite transform."""

import json
from math import comb
from multiprocessing import get_context
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[4]
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "tools"))
import gen_upper_bivar as g

if not __debug__:
    raise RuntimeError("Enable assertions for the dyadic transform")

BITS = 22
D = 1 << BITS
DATA = json.loads((HERE / "map.json").read_text())


def read_cells(path):
    s = (ROOT / "Grothe/Upper/Rounding/Data/CayleyTCellData.lean").read_text()
    edges = list(
        map(
            int,
            re.findall(
                r"\d+",
                re.search(
                    r"def cayleyTCellU\s*:\s*Array Nat\s*:=\s*#\[(.*?)\]", s, re.S
                )[1],
            ),
        )
    )
    assert len(edges) == 161 and edges[0] == 0 and edges[-1] == 1536
    assert all(x < y for x, y in zip(edges, edges[1:]))
    # Mixed first differences. Four blocks of 160 rows in increasing harmonic order.
    lines = path.read_text().splitlines()
    assert len(lines) == 640
    cells = [[] for _ in range(25600)]
    for k in range(4):
        col = [0] * 160
        for i in range(160):
            delta = list(map(int, lines[160 * k + i].split()))
            assert len(delta) == 160
            row = 0
            for j, x in enumerate(delta):
                row += x
                col[j] += row
                cells[i * 160 + j].append(col[j])
    return edges, cells


def coefficients():
    edges, cells = read_cells(HERE / "sines.txt")
    cre = [[0] * len(cells) for _ in range(36)]
    for i, sine in enumerate(cells):
        assert len(sine) == 4 and 2 * sum(map(abs, sine)) <= D
        u = [-x for x in reversed(sine)] + [0] + sine
        # (1+U)^2(1+U^2), U = i theta, x = exp(i(alpha-beta)).
        a = [0] * 17
        for j, x in enumerate(u):
            for k, y in enumerate(u):
                a[j + k] += x * y
        a[8] += D * D
        b = a.copy()
        for j, x in enumerate(u):
            b[4 + j] += 2 * D * x
        for j, x in enumerate(a):
            for k, y in enumerate(b):
                cre[2 + j + k][i] += x * y
    return edges, cre


def transform(edges, cre, *, data=DATA):
    binom = [[comb(i, k) for k in range(i + 1)] for i in range(252)]
    lag = g._lag_mids_dyad256(edges, 18, sh_lag_bits=416)
    # gamma midpoints are on 2^-512. The second division shifts another 48 bits.
    g._MP_STATE.update(
        cre=cre,
        cim=[[0] * 25600 for _ in range(36)],
        binom=binom,
        m_rows=lag,
        n_bins=160,
        sh_dot_bits=2 * 608 + 4 * BITS - 512 - 48,
    )
    with get_context("fork").Pool(5) as pool:
        gm = dict(pool.imap_unordered(g._gmid_worker, range(36)))
    print("Gamma widths checked", flush=True)
    return g._compute_rows_from_gmid(
        tuple(data["cell_params"]), binom, [gm[i] for i in range(36)]
    )
