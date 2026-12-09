#!/usr/bin/env python3
"""Issue #1272: 2D Krawtchouk-OU Pythagorean smoothing-angle optimization
(`PYTH_OPT = (756711, 234080, 792089, 65780, 32451, 73349)`), single-table collapse
(eliminating `CayleySmoothedTable2.lean` and `cayley_tcell_rows2_ok`), multi-round
machine-precision (`10^6`-rescaled) Perspective Toeplitz-SLP co-optimization (`deg_p <= 78,
deg_q <= 58` on `tcell_cayley`, `deg_p <= 48` on `tig_wide32`, `deg_p <= 76` on 880-mode
`phase`), and part-minimizing `TM2` contour certification (`K_G^C <= 1.4044894874`,
`exact_D30 = 712002481332305277678368585551`).

Usage (from repository root):
  python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1272_pyth_slp_coopt.py \
      --seed-cert <pr1266_certificate.json> --out data/upper-bivar/certificate.json

Agent-ID: gemini-fc45
"""
from __future__ import annotations

import argparse
from fractions import Fraction
import json
import math
import multiprocessing as mp
import os
from pathlib import Path
import sys
import time
import types
from typing import Any

os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")

import numpy as np

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[3]
sys.path.insert(0, str(REPO_ROOT / "tools"))
sys.path.insert(0, str(HERE))
for _stub_name in ("audit_and_parity_closed_form", "verify_cayley11_and_sos32"):
    if _stub_name not in sys.modules:
        _st = types.ModuleType(_stub_name)
        _st.exact_hardy_tail_from_budget = None
        _st.quantize_cepstral_sos_scale32 = None
        sys.modules[_stub_name] = _st

import campaign_big_wave5_cert as w5  # noqa: E402
import gen_upper_bivar as gub  # noqa: E402
import pr1000_wave2_joint_coopt as w2  # noqa: E402
import pr1000_wave3_emit_cert as w3  # noqa: E402
import pr1252_slp_coopt as p1252  # noqa: E402
import pr1257_basis_slp_coopt as p1257  # noqa: E402

PYTH_OPT = (756711, 234080, 792089, 65780, 32451, 73349)
P_SCALE = 10**15
W_SCALE = 10**15
HB_SCALE = 10**15
D128 = 1 << 128

MAX_DP_MAIN, MAX_DQ_MAIN = 78, 58
MAX_DP_SUB, MAX_DQ_SUB = 68, 50
MAX_DP_TIG = 48
MAX_DP_PH = 76


def best_pyth_pair(angle: float, mode: str = "cos_sin", max_den: int = 900) -> tuple[tuple[int, int, int], float]:
    """Rationalize `angle` via Euclid's Pythagorean parameterization of `tan(angle / 2) ~ n / d`."""
    t = math.tan(0.5 * angle)
    best_err = 1e9
    best_tup = (1, 0, 1)
    for d in range(2, max_den + 1):
        n = int(round(t * d))
        if n <= 0 or n >= d or math.gcd(n, d) != 1:
            continue
        a = d * d - n * n
        b = 2 * d * n
        c = d * d + n * n
        g = math.gcd(math.gcd(a, b), c)
        a, b, c = a // g, b // g, c // g
        err = abs(math.atan2(b, a) - angle)
        if err < best_err:
            best_err = err
            best_tup = (a, b, c) if mode == "cos_sin" else (b, a, c)
    return best_tup, best_err


def trunc_l1(arr: list[float], max_deg: int, cap: float = 1.0 - 1e-8) -> list[float]:
    out = list(arr[: max_deg + 1])
    s = sum(abs(x) for x in out)
    if s > cap:
        out = [x * (cap / s) for x in out]
    return out


def run_single_table_slp(
    seed_cert: dict[str, Any],
    cay_opt_iv: list,
    wide_iv: list,
    tig_iv: list,
    tcell_iv: list,
    phase_ivs_881: list,
    base_heads_iv: list,
    base_tails_q: list,
    rounds: int = 7,
) -> list[dict[str, Any]]:
    assert PYTH_OPT[0] ** 2 + PYTH_OPT[1] ** 2 == PYTH_OPT[2] ** 2
    assert PYTH_OPT[3] ** 2 + PYTH_OPT[4] ** 2 == PYTH_OPT[5] ** 2

    base_f = [
        {"name": f"Base{i}", "kind": "base", "h": p1252.ivs_to_float(h), "tail": float(t)}
        for i, (h, t) in enumerate(zip(base_heads_iv, base_tails_q))
    ]
    cayo_f = p1252.rows_to_float(cay_opt_iv)
    tcell_f = p1252.rows_to_float(tcell_iv)
    wide_f = p1252.ivs_to_float(wide_iv)
    tig_f = p1252.ivs_to_float(tig_iv)
    ph_f = p1252.ivs_to_float(phase_ivs_881)

    cto, sto, seo = PYTH_OPT[0] / PYTH_OPT[2], PYTH_OPT[1] / PYTH_OPT[2], PYTH_OPT[3] / PYTH_OPT[5]
    def_tc = gub.DEFAULT_TCELL_PARAMS
    ctd, std_v, sed = def_tc[0] / def_tc[2], def_tc[1] / def_tc[2], def_tc[3] / def_tc[5]

    work: list[dict[str, Any]] = []
    for c in seed_cert["certified_new"]:
        ps = float(c["p_scale"])
        p = [x / ps for x in c["p_ints"]]
        q = [x / ps for x in c.get("q_ints", [])]
        kc = int(c.get("K_cut", 250))
        if c["kind"] in ("tcell_cayley", "tcell"):
            p_t = trunc_l1(p, MAX_DP_MAIN)
            q_t = [0.0] + trunc_l1(q[1:], MAX_DQ_MAIN - 1) if len(q) > 1 else [0.0, 0.0]
            hvo, _, _ = w2.bivar_head_exact_f(cayo_f, p_t, q_t, 251)
            tlo, rho = w2.schur_2x2_smoothed_tail(hvo, cto, sto, seo, p_t, q_t)
            if tlo < 0.05:
                work.append({"kind": "tcell_cayley", "pyth": PYTH_OPT, "p": p_t, "q": q_t, "h": hvo, "tail": tlo, "rho": rho, "k_cut": 250})
        elif c["kind"] == "phase":
            p_t = trunc_l1(p, MAX_DP_PH)
            hv, _ = w2.oned_head_exact_f(ph_f, p_t, kc + 1)
            tl, rh = w2.schur_1d_phase_tail(hv, p_t)
            work.append({"kind": "phase", "pyth": (), "p": p_t, "q": [], "h": hv, "tail": tl, "rho": rh, "k_cut": kc})
        else:
            p_t = trunc_l1(p, MAX_DP_TIG)
            arr = wide_f if c["kind"] == "tig_wide32" else tig_f
            hv, _ = w2.oned_head_exact_f(arr, p_t, 251)
            tl, rh = w2.schur_1d_tig_tail(hv, p_t)
            work.append({"kind": c["kind"], "pyth": (), "p": p_t, "q": [], "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    for a0 in (0.992, 0.985, 0.960, 0.945):
        p_s, q_s = [a0, -(1.0 - a0)], [0.0, -1.0]
        hv, _, _ = w2.bivar_head_exact_f(cayo_f, p_s, q_s, 251)
        tl, rh = w2.schur_2x2_smoothed_tail(hv, cto, sto, seo, p_s, q_s)
        work.append({"kind": "tcell_cayley", "pyth": PYTH_OPT, "p": p_s, "q": q_s, "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    for p_seed in ([0.990, -0.010], [0.964, -0.008, 0.0, -0.026, 0.0, 0.002]):
        q_seed = [0.0, -1.0]
        hv, _, _ = w2.bivar_head_exact_f(tcell_f, p_seed, q_seed, 251)
        tl, rh = w2.schur_2x2_smoothed_tail(hv, ctd, std_v, sed, p_seed, q_seed)
        work.append({"kind": "tcell", "pyth": def_tc, "p": p_seed, "q": q_seed, "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    for kind, arr, a0 in (("tig", tig_f, 0.950), ("tig_wide32", wide_f, 0.910), ("tig_wide32", wide_f, 0.965)):
        p_s = [a0, -(1.0 - a0)]
        hv, _ = w2.oned_head_exact_f(arr, p_s, 251)
        tl, rh = w2.schur_1d_tig_tail(hv, p_s)
        work.append({"kind": kind, "pyth": (), "p": p_s, "q": [], "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    cur_lp = p1257.solve_lp_exact(base_f + work, 881)
    cur_D = cur_lp["D"]
    print(f"  [SLP start] 881-mode exact LP bound = {cur_lp['bound']:.15f}", flush=True)

    for rd in range(1, rounds + 1):
        w_cur = cur_lp["w"][6:]
        order = sorted(range(len(work)), key=lambda i: -w_cur[i])
        if rd >= 2:
            order = [i for i in order if w_cur[i] > 1e-11]
        for j in order:
            cj = work[j]
            kind = cj["kind"]
            if kind == "phase" and rd not in (2, 5, 7):
                continue
            if kind in ("tcell_cayley", "tcell"):
                oth = base_f + [p1252.fold_321(work[k]) for k in range(len(work)) if k != j]
                rf, (ct, st, se) = (tcell_f, (ctd, std_v, sed)) if kind == "tcell" else (cayo_f, (cto, sto, seo))
                dp = MAX_DP_MAIN if w_cur[j] > 0.005 else MAX_DP_SUB
                dq = MAX_DQ_MAIN if w_cur[j] > 0.005 else MAX_DQ_SUB
                p_in = trunc_l1(cj["p"], dp)
                q_in = [0.0] + trunc_l1(cj["q"][1:], dq - 1) if len(cj["q"]) > 1 else [0.0, 0.0]
                res = p1257.polish_pq_scaled(rf, ct, st, se, p_in, q_in, oth, deg_p=dp, deg_q=dq, steps=14)
                res["kind"], res["pyth"], res["k_cut"] = kind, cj["pyth"], 250
            elif kind in ("tig_wide32", "tig"):
                oth = base_f + [p1252.fold_321(work[k]) for k in range(len(work)) if k != j]
                arr = wide_f if kind == "tig_wide32" else tig_f
                p_in = trunc_l1(cj["p"], MAX_DP_TIG)
                res = p1257.polish_1d_scaled(arr, "tig", p_in, oth, deg_p=MAX_DP_TIG, k_cut=250, steps=14)
                res["kind"], res["pyth"], res["k_cut"] = kind, (), 250
            else:
                oth_full = base_f + [work[k] for k in range(len(work)) if k != j]
                p_in = trunc_l1(cj["p"], MAX_DP_PH)
                res = p1257.polish_1d_scaled(ph_f, "phase", p_in, oth_full, deg_p=MAX_DP_PH, k_cut=880, steps=14)
                res["kind"], res["pyth"], res["k_cut"] = "phase", (), 880
            cand = list(work)
            cand[j] = res
            lp_try = p1257.solve_lp_exact(base_f + cand, 881)
            if lp_try["D"] > cur_D + 1e-14:
                work[j] = res
                cur_D = lp_try["D"]
                cur_lp = lp_try
        print(f"  [SLP round {rd:2d}] 881-mode exact LP bound = {cur_lp['bound']:.15f}", flush=True)

    return [{**c, "w_lp": float(cur_lp["w"][6 + i])} for i, c in enumerate(work) if cur_lp["w"][6 + i] > 1e-7]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed-cert", type=Path, default=REPO_ROOT / "data/upper-bivar/certificate.json")
    ap.add_argument("--out", type=Path, default=REPO_ROOT / "data/upper-bivar/certificate.json")
    ap.add_argument("--rounds", type=int, default=7)
    ap.add_argument("--workers", type=int, default=max(1, (os.cpu_count() or 8) - 2))
    ap.add_argument("--max-shards", type=int, default=315)
    args = ap.parse_args()

    t0 = time.time()
    seed_cert = json.loads(args.seed_cert.read_text(encoding="utf-8"))
    cay_opt_iv = gub._compute_cayley_smoothed_rows(
        PYTH_OPT, REPO_ROOT / "Grothe/Upper/Rounding/Data/CayleyTCellData.lean"
    )
    wide_iv = p1252.parse_ival_list(REPO_ROOT / "Grothe/Upper/Bivariate/WideTigerOverlap.lean", "wideTigMuList", 251)
    tcell_iv = p1252.parse_row_table(REPO_ROOT / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tcellRow")
    tig_iv = p1252.parse_ival_list(REPO_ROOT / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tigMuList", 251)
    phase_ivs_881 = [w5.of_rat_i(gub._phase_mu_rat(k)) for k in range(881)]
    base_heads_iv, base_tails_q = p1252.load_base_channels(REPO_ROOT)

    active = run_single_table_slp(
        seed_cert, cay_opt_iv, wide_iv, tig_iv, tcell_iv, phase_ivs_881, base_heads_iv, base_tails_q, rounds=args.rounds
    )
    p1257.PYTH1 = PYTH_OPT
    p1257.PYTH2 = PYTH_OPT
    tables = (cay_opt_iv, cay_opt_iv, tcell_iv, wide_iv, tig_iv, phase_ivs_881, base_heads_iv, base_tails_q)
    out_cert = p1257.certify_and_emit(active, seed_cert, tables, workers=args.workers, max_shards=args.max_shards)
    args.out.write_text(json.dumps(out_cert, indent=2) + "\n", encoding="utf-8")
    d30 = out_cert["exact_D30"]
    print(f"Wrote {args.out} in {time.time() - t0:.1f}s: exact_D30={d30}, 10^30/D30={10**30 / d30:.15f}", flush=True)


if __name__ == "__main__":
    main()
