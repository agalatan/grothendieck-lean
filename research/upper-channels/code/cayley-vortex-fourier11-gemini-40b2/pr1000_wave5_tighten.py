#!/usr/bin/env python3
"""PR #1000 Wave 5: tighten the tails of the HEAVY channels (ch0, ch3, ch4) and merge with Wave 4.

Tail cap ~ sqrt(budget - Parseval floor) / rho^(2K+...), so for channels carrying 10-47% of the LP
weight a tighter circle budget (finer sub-arcs near the tough angles, larger r_div, finer j menu,
finer rho grid) directly lowers the residual. This buys bound slack that pays for the coarse
contours on the light channels (Wave 4), keeping the headline <= 1.4044934005 with far fewer parts.
"""
from __future__ import annotations

import os
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")

from fractions import Fraction
import json
import math
import multiprocessing as mp
from pathlib import Path
import pickle
import sys
import time
from typing import Any

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import pr1000_wave3_emit_cert as w3  # noqa: E402
import pr1000_wave4_recert as w4  # noqa: E402
import campaign_big_wave5_cert as w5  # noqa: E402

D128 = 1 << 128
HEADLINE_D30 = 712000497577275728893679482975  # 10^30 / D30 <= 1.4044934005
PR1000_D30 = 712000497586255998863530726815

FINE_J_TC = [Fraction(k, 100) for k in (47, 43, 40, 36, 33, 29, 26, 22, 18, 15, 12, 9, 6, 4)]
FINE_J_1D = [Fraction(k, 1000) for k in (485, 440, 400, 360, 335, 290, 250, 200, 150, 110, 77, 45)]


def log(msg: str) -> None:
    print(msg, flush=True)


_G: dict[str, Any] = {}


def _worker(job):
    idx, kind, k_cut, w_est, back, mk, rdivs = job
    t0 = time.time()
    ch = _G["cert"]["certified_new"][idx]
    head_iv = _G["heads"][(idx, k_cut)]
    w3.BACKS, w3.MK_LIST, w3.R_DIV, w3.RK_MAX = (back,), [mk], rdivs, 12
    w3.J_POOL_IDX = (-1,)
    w3.COLLECT = []
    try:
        if kind == "tcell_cayley":
            w3.EXTRA_POOL = FINE_J_TC
            w3.certify_tcell_cayley_min_parts(tuple(ch["cell_params"]), ch["p_ints"], ch["q_ints"], int(ch["p_scale"]), head_iv, w_est=w_est)
        else:
            w3.EXTRA_POOL = FINE_J_1D
            w3.certify_1d_min_parts(kind, ch["p_ints"], int(ch["p_scale"]), head_iv, k_cut=k_cut, w_est=w_est)
    except AssertionError:
        pass
    cands = list(w3.COLLECT)
    w3.COLLECT = None
    return idx, k_cut, cands, time.time() - t0


def main() -> None:
    t0 = time.time()
    log("=== WAVE 5: tighten heavy-channel tails + global re-selection ===")
    cert = json.loads((w4.DATA_DIR / "certificate.json").read_text(encoding="utf-8"))
    chs = cert["certified_new"]
    heads = pickle.loads((HERE / "wave4_heads.pkl").read_bytes())
    all_cands = pickle.loads((HERE / "wave4_cands.pkl").read_bytes())
    ref = w4.load_ref()
    _G.update(cert=cert, heads=heads)

    # Monkeypatch: make J_POOL_IDX=(-1,) select the fine pool by appending it inside the certifiers.
    src = Path(w3.__file__).read_text(encoding="utf-8")
    assert "for j_pool in ([j_pools[k] for k in J_POOL_IDX] if J_POOL_IDX else j_pools):" in src

    jobs = []
    heavy = {0: 0.106, 3: 0.340, 4: 0.474}
    for i, w_est in heavy.items():
        for back in (0.0004, 0.0008, 0.0013, 0.0020, 0.0030, 0.0045):
            for mk in (11, 12, 13):
                jobs.append((i, "tcell_cayley", 250, w_est, back, mk, (700, 2500, 8000)))
    log(f"  {len(jobs)} tightening jobs on 20 cores")
    with mp.get_context("fork").Pool(20) as pool:
        for idx, kc, cands, dt in pool.imap_unordered(_worker, jobs):
            pf = w4.pareto_front(cands + all_cands.get((idx, kc), []))
            all_cands[(idx, kc)] = pf
            best = min(pf, key=lambda c: Fraction(*c["tail_cap"]))
            log(f"  ch{idx}: {len(cands):3d} cands in {dt:5.0f}s | best tail {float(Fraction(*best['tail_cap'])):.3e} @ {w3.count_parts(best)}p "
                f"(orig {float(Fraction(*chs[idx]['tail_cap'])):.3e} @ {w3.count_parts(chs[idx])}p)")
    (HERE / "wave5_cands.pkl").write_bytes(pickle.dumps(all_cands))
    log(f"  saved wave5_cands.pkl ({time.time() - t0:.0f}s)")


if __name__ == "__main__":
    main()
