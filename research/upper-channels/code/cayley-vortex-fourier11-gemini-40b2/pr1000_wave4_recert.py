#!/usr/bin/env python3
"""PR #1000 Wave 4: re-certify the SAME polynomials with part-minimizing TM2 contours.

Heads are untouched (same p_ints/q_ints, same tables), so every candidate is a drop-in
replacement. Only (rho, reg_r, reg_steps, mean_k, mean_arcs, budget, energy_floor, tail_cap)
change. Channels with tiny LP weight can afford tail caps 10-1000x larger, which lets their
contours use a handful of coarse sub-arcs instead of thousands of 16-step chunks.

Outputs:
  * per-channel Pareto table (parts vs tail),
  * global Pareto table (total Part*.lean files vs exact bound),
  * wave4_cert_<parts>.json certificates for chosen trade-offs (exact D30 + w_ints polish).
"""
from __future__ import annotations

import os
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")

from fractions import Fraction
import json
import math
import multiprocessing as mp
import pickle
from pathlib import Path
import re
import sys
import time
from typing import Any

import numpy as np
from scipy.optimize import linprog

HERE = Path(__file__).resolve().parent
DATA_DIR = HERE / "data"
sys.path.insert(0, str(HERE))

import campaign_big_wave5_cert as w5  # noqa: E402
import gen_upper_bivar as gub  # noqa: E402
import pr1000_wave3_emit_cert as w3  # noqa: E402

D128 = 1 << 128
P_SCALE = 10**15
W_SCALE = 10**15
HB_SCALE = 10**15


def log(msg: str) -> None:
    print(msg, flush=True)


def load_ref() -> dict[str, Any]:
    """Exact base heads/tails + phaseMuList 881 (same as w5.load_exact_reference_tables, minus SmoothedTable)."""
    ov_txt = (DATA_DIR / "OverlapData.lean").read_text(encoding="utf-8")
    tcell_rows = []
    for m_m in re.finditer(
        r"private def tcellRow_(\d+) : RowI := \(\d+, \(\[(.*?)\] : List \(List \(Nat × Ival\)\)\)\.flatten\)", ov_txt, re.S
    ):
        ents = [(int(ns), (int(lo), int(hi))) for ns, lo, hi in re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", m_m.group(2))]
        tcell_rows.append((int(m_m.group(1)), ents))
    seen = {r[0] for r in tcell_rows}
    for m_s in re.finditer(r"private def tcellRow_(\d+) : RowI :=\s*\(\d+, \[(.*?)\]\)", ov_txt, re.S):
        d2 = int(m_s.group(1))
        if d2 not in seen:
            ents = [(int(ns), (int(lo), int(hi))) for ns, lo, hi in re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", m_s.group(2))]
            tcell_rows.append((d2, ents))
    tcell_rows.sort(key=lambda x: x[0])
    assert len(tcell_rows) == 168
    tig_m = re.search(r"def tigMuList : List Ival := \(\[(.*?)\] : List \(List Ival\)\)\.flatten", ov_txt, re.S)
    tig_ivs = [(int(lo), int(hi)) for lo, hi in re.findall(r"⟨(-?\d+),\s*(-?\d+)⟩", tig_m.group(1))]
    assert len(tig_ivs) == 251

    pi_iv = (w5.of_rat_lo(w5.PI_LO20_Q / 4), w5.of_rat_hi(w5.PI_HI20_Q / 4))
    ph_r = [Fraction(1)]
    for k in range(880):
        ph_r.append(ph_r[-1] * Fraction((2 * k + 1) ** 2, 4 * (k + 1) * (k + 2)))
    phase_ivs_881 = [w5.mul_i(pi_iv, w5.of_rat_i(ph_r[k])) for k in range(881)]

    d12 = 10**12
    q = lambda xs: [w5.of_rat_i(Fraction(x, d12)) for x in xs]  # noqa: E731
    q0 = [w5.of_rat_i(Fraction(0)), w5.of_rat_i(Fraction(-1))]
    oned_tig = [(0, [(2 * k + 1, tig_ivs[k]) for k in range(251)])]
    oned_ph321 = [(0, [(2 * k + 1, phase_ivs_881[k]) for k in range(321)])]
    base_heads = [
        w5.bivar_t_exact(251, tcell_rows, q([990998086400, -8999423909, 0, 0, 0, 0, 0, 0, 0, 0, -103698, 0, 1399963, 0, 0, 892956, 0, 0, 0, 0, 93074]), q0, 501, 167),
        w5.bivar_t_exact(251, tcell_rows, [w5.of_rat_i(Fraction(99, 100)), w5.of_rat_i(Fraction(-1, 100))], q0, 501, 167),
        w5.bivar_t_exact(321, oned_ph321, q([91987193366, -494518221970, 403975324766, -99055436, 0, 0, 0, -27080072, -217490491, -7730415, 0, -10946266, 0, 475570792, 8681386426]), [], 643, 0),
        w5.bivar_t_exact(251, oned_tig, q([980543369477, -19456630523]), [], 503, 0),
        w5.bivar_t_exact(251, oned_tig, q([930767036298, -69232963702]), [], 503, 0),
        w5.bivar_t_exact(251, tcell_rows, q([963782504048, -7609745775, 0, -26371854429, 0, 0, 0, 0, 0, 0, 0, 0, 2235895748]), q0, 501, 167),
    ]
    base_tails = [Fraction(x, 10**15) for x in [45093333, 44082953, 28458209, 88593460, 1, 53006658]]
    return {"phase_ivs_881": phase_ivs_881, "base_heads": base_heads, "base_tails": base_tails}


_G: dict[str, Any] = {}


def _worker(job: tuple) -> tuple[int, int, list[dict[str, Any]], float]:
    idx, kind, k_cut, w_est = job[:4]
    hard = job[4] if len(job) > 4 else None
    if hard is not None:
        back, mk = hard
        w3.BACKS, w3.MK_LIST, w3.R_DIV, w3.J_POOL_IDX, w3.RK_MAX = (back,), [mk], (12, 40, 150), (-1,), 13
    else:
        w3.BACKS = w3.MK_LIST = w3.R_DIV = w3.J_POOL_IDX = None
        w3.RK_MAX = 11
    t0 = time.time()
    ch = _G["cert"]["certified_new"][idx]
    head_iv = _G["heads"][(idx, k_cut)]
    w3.COLLECT = []
    try:
        if kind == "tcell_cayley":
            w3.certify_tcell_cayley_min_parts(
                tuple(ch["cell_params"]), ch["p_ints"], ch["q_ints"], int(ch["p_scale"]), head_iv, w_est=w_est
            )
        else:
            w3.certify_1d_min_parts(kind, ch["p_ints"], int(ch["p_scale"]), head_iv, k_cut=k_cut, w_est=w_est)
    except AssertionError as e:  # no feasible contour in this menu
        log(f"    [ch{idx} K={k_cut}] no candidate: {e}")
    cands = list(w3.COLLECT)
    w3.COLLECT = None
    return idx, k_cut, cands, time.time() - t0


def pareto_front(cands: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Keep only candidates not dominated in (parts, tail_cap)."""
    rows = sorted(cands, key=lambda c: (w3.count_parts(c), Fraction(*c["tail_cap"])))
    out: list[dict[str, Any]] = []
    best_tail = None
    for c in rows:
        t = Fraction(*c["tail_cap"])
        if best_tail is None or t < best_tail:
            out.append(c)
            best_tail = t
    return out


def main() -> None:
    t0 = time.time()
    log("=== WAVE 4: same polynomials, part-minimizing TM2 re-certification ===")
    cert = json.loads((DATA_DIR / "certificate.json").read_text(encoding="utf-8"))
    chs = cert["certified_new"]
    ref = load_ref()
    log(f"  [ref] base heads ready ({time.time() - t0:.1f}s)")

    # Exact channel heads (identical to gen_upper_bivar: same rows, same polynomials)
    cay_path = DATA_DIR / "CayleyTCellData.lean"
    rows_by_pyth = {}
    for ch in chs:
        if ch["kind"] == "tcell_cayley":
            key = tuple(ch["cell_params"])
            if key not in rows_by_pyth:
                rows_by_pyth[key] = gub._compute_cayley_smoothed_rows(key, cay_path)
    wide_ivs = gub._compute_wide_tig_mu(DATA_DIR / "WideTigerData.lean")
    oned_wide = [(0, [(2 * k + 1, wide_ivs[k]) for k in range(251)])]
    log(f"  [rows] {len(rows_by_pyth)} Cayley tables + wideTigMuList ready ({time.time() - t0:.1f}s)")

    heads: dict[tuple[int, int], list[tuple[int, int]]] = {}
    jobs: list[tuple[int, str, int]] = []
    head_cache = HERE / "wave4_heads.pkl"
    cached_heads = pickle.loads(head_cache.read_bytes()) if head_cache.is_file() else {}
    for i, ch in enumerate(chs):
        P = [w5.of_rat_i(Fraction(x, int(ch["p_scale"]))) for x in ch["p_ints"]]
        if ch["kind"] == "tcell_cayley":
            Q = [w5.of_rat_i(Fraction(x, int(ch["p_scale"]))) for x in ch["q_ints"]]
            heads[(i, 250)] = cached_heads.get((i, 250)) or w5.bivar_t_exact(251, rows_by_pyth[tuple(ch["cell_params"])], P, Q, 501, 167)
            jobs.append((i, "tcell_cayley", 250))
        elif ch["kind"] == "phase":
            for kc in sorted({int(ch["K_cut"]), 320}):
                oned_ph = [(0, [(2 * k + 1, ref["phase_ivs_881"][k]) for k in range(kc + 1)])]
                heads[(i, kc)] = cached_heads.get((i, kc)) or w5.bivar_t_exact(kc + 1, oned_ph, P, [], 2 * kc + 3, 0)
                jobs.append((i, "phase", kc))
        else:
            heads[(i, 250)] = cached_heads.get((i, 250)) or w5.bivar_t_exact(251, oned_wide, P, [], 503, 0)
            jobs.append((i, "tig_wide32", 250))
    head_cache.write_bytes(pickle.dumps(heads))
    log(f"  [heads] {len(heads)} exact channel heads ready ({time.time() - t0:.1f}s)")

    # Baseline LP weights (float) to steer the certifier's cost function
    def iv_f(h):
        return np.array([(lo + hi) / (2.0 * D128) for lo, hi in h], dtype=np.float64)

    def lp_float(heads_list, tails_list):
        K = len(heads_list)
        n = max(len(h) for h in heads_list)
        H = np.zeros((n, K))
        for j, h in enumerate(heads_list):
            H[: len(h), j] = iv_f(h)
        c = np.concatenate([-(H[0] - np.array([float(t) for t in tails_list])), np.ones(n - 1)])
        I = np.eye(n - 1)
        A_ub = np.vstack([np.hstack([H[1:], -I]), np.hstack([-H[1:], -I])])
        A_eq = np.zeros((1, K + n - 1))
        A_eq[0, :K] = 1.0
        r = linprog(c, A_ub=A_ub, b_ub=np.zeros(2 * (n - 1)), A_eq=A_eq, b_eq=[1.0],
                    bounds=[(0, 1)] * K + [(0, None)] * (n - 1), method="highs")
        assert r.success
        return -r.fun, r.x[:K]

    orig_tails = [Fraction(*c["tail_cap"]) for c in chs]
    orig_heads = [heads[(i, int(c["K_cut"]) if c["kind"] == "phase" else 250)] for i, c in enumerate(chs)]
    D0, w0 = lp_float(ref["base_heads"] + orig_heads, ref["base_tails"] + orig_tails)
    log(f"  [baseline] 6 free base + 10 PR#1000 channels: float bound = {1 / D0:.13f}, parts = {sum(w3.count_parts(c) for c in chs)}")
    for i, c in enumerate(chs):
        log(f"    ch{i} {c['kind']:12s} w={w0[6 + i] * 100:9.5f}%  parts={w3.count_parts(c):3d}  tail={float(orig_tails[i]):.2e}")

    _G["cert"] = cert
    _G["heads"] = heads
    job_args = [(i, kind, kc, max(float(w0[6 + i]), 1e-7)) for i, kind, kc in jobs]
    # Heaviest-cost jobs first (high degree)
    job_args.sort(key=lambda j: -len(chs[j[0]]["p_ints"]) - len(chs[j[0]]["q_ints"]))
    log(f"\n--- Re-certifying {len(job_args)} (channel, K_cut) jobs on {min(len(job_args), 22)} cores ---")
    cand_cache = HERE / "wave4_cands.pkl"
    all_cands: dict[tuple[int, int], list[dict[str, Any]]] = pickle.loads(cand_cache.read_bytes()) if cand_cache.is_file() else {}
    hard_keys = {k for k, v in all_cands.items() if not v}
    job_args = [j for j in job_args if (j[0], j[2]) not in all_cands]
    # Second pass: channels that failed the coarse menu get split into (back, mean_k) jobs with the wide j pool
    for (i_h, kc_h) in sorted(hard_keys):
        kind_h = chs[i_h]["kind"]
        backs_h = (0.0010, 0.0030, 0.0060) if kind_h == "tcell_cayley" else (0.0015, 0.0040, 0.0090)
        for b_h in backs_h:
            for mk_h in (11, 12, 13):
                job_args.append((i_h, kind_h, kc_h, max(float(w0[6 + i_h]), 1e-7), (b_h, mk_h)))
    log(f"  hard (failed) keys: {sorted(hard_keys)}")
    log(f"  ({len(job_args)} jobs still to run; {len(all_cands)} cached)")
    with mp.get_context("fork").Pool(max(1, min(len(job_args), 22))) as pool:
        for idx, kc, cands, dt in pool.imap_unordered(_worker, job_args):
            pf = pareto_front(cands + all_cands.get((idx, kc), []))
            all_cands[(idx, kc)] = pf
            cand_cache.write_bytes(pickle.dumps(all_cands))
            menu = ", ".join(f"{w3.count_parts(c)}p/{float(Fraction(*c['tail_cap'])):.1e}" for c in pf[:8])
            log(f"  ch{idx} K={kc}: {len(cands)} candidates -> Pareto {len(pf)} in {dt:.0f}s | {menu}")

    # Always keep the original contour as a candidate
    for i, c in enumerate(chs):
        key = (i, int(c["K_cut"]) if c["kind"] == "phase" else 250)
        all_cands.setdefault(key, []).append(c)
        all_cands[key] = pareto_front(all_cands[key])

    # Global trade-off: for each lambda choose per-channel candidate minimizing w_j*tail + lambda*parts
    log("\n--- Global Pareto: total Part*.lean files vs float bound ---")
    results = []
    for lam in [0.0, 1e-12, 3e-12, 1e-11, 3e-11, 1e-10, 3e-10, 1e-9, 3e-9, 1e-8]:
        pick = []
        for i, c in enumerate(chs):
            best = None
            for (j, kc), cl in all_cands.items():
                if j != i:
                    continue
                for cand in cl:
                    cost = float(w0[6 + i]) * float(Fraction(*cand["tail_cap"])) + lam * w3.count_parts(cand)
                    if best is None or cost < best[0]:
                        best = (cost, kc, cand)
            pick.append((best[1], best[2]))
        hl = [heads[(i, kc)] for i, (kc, _) in enumerate(pick)]
        tl = [Fraction(*cand["tail_cap"]) for _, cand in pick]
        Dl, wl = lp_float(ref["base_heads"] + hl, ref["base_tails"] + tl)
        parts = sum(w3.count_parts(cand) for _, cand in pick)
        results.append((parts, 1 / Dl, lam, pick))
        log(f"  lambda={lam:.0e}: parts={parts:4d}  bound={1 / Dl:.13f}  ({1 / Dl - 1 / D0:+.3e} vs baseline)")

    # Drop analysis on the cheapest frontier point
    parts_min, _, _, pick_min = min(results, key=lambda r: (r[0], r[1]))
    log("\n--- Drop analysis (from the smallest frontier point) ---")
    for i_d in range(len(chs)):
        keep = [i for i in range(len(chs)) if i != i_d]
        hl = [heads[(i, pick_min[i][0])] for i in keep]
        tl = [Fraction(*pick_min[i][1]["tail_cap"]) for i in keep]
        Dd, _ = lp_float(ref["base_heads"] + hl, ref["base_tails"] + tl)
        log(f"  drop ch{i_d}: parts={parts_min - w3.count_parts(pick_min[i_d][1]):4d}  bound={1 / Dd:.13f} ({1 / Dd - 1 / D0:+.3e} vs baseline)")

    # Exact D30 for the frontier points + certificates
    log("\n--- Exact 128-bit D30 + w_ints polish on frontier ---")
    seen_parts = set()
    for parts, bnd, lam, pick in sorted(results, key=lambda r: r[0]):
        if parts in seen_parts:
            continue
        seen_parts.add(parts)
        new_chs = [cand for _, cand in pick]
        hl = [heads[(i, kc)] for i, (kc, _) in enumerate(pick)]
        all_heads = ref["base_heads"] + hl
        all_tails = ref["base_tails"] + [Fraction(*c["tail_cap"]) for c in new_chs]
        _, wl = lp_float(all_heads, all_tails)
        wl = np.maximum(wl, 0)
        wl /= wl.sum()
        K = len(all_heads)
        w_ints = [int(round(x * W_SCALE)) for x in wl]
        w_ints[int(np.argmax(w_ints))] += W_SCALE - sum(w_ints)

        def eval_d30(wv):
            wq = [Fraction(w, W_SCALE) for w in wv]
            s_iv: list[tuple[int, int]] = []
            for i in reversed(range(K)):
                s_iv = w5.add_l([w5.mul_i(w5.of_rat_i(wq[i]), iv) for iv in all_heads[i]], s_iv)
            one = w5.of_rat_i(Fraction(1))
            s_c = w5.add_l(s_iv, [(-one[1], -one[0])])
            a = w5.abs_sum(s_c)
            hb = (a * HB_SCALE) // D128 + 1
            while w5.of_rat_lo(Fraction(hb, HB_SCALE)) < a:
                hb += 1
            res = Fraction(hb, HB_SCALE) + sum(wq[i] * all_tails[i] for i in range(K))
            d30 = int((1 - res) * 10**30)
            assert Fraction(d30, 10**30) == 1 - res
            return d30, hb

        best_d30, best_hb = eval_d30(w_ints)
        big = int(np.argmax(w_ints))
        active = [i for i in range(K) if w_ints[i] > 0 and i != big]
        for step in (100_000, 10_000, 1_000, 100, 10, 1):
            improved = True
            while improved:
                improved = False
                for i in active:
                    for dlt in (-step, step):
                        if w_ints[i] + dlt < 0 or w_ints[big] - dlt < 0:
                            continue
                        cw = list(w_ints)
                        cw[i] += dlt
                        cw[big] -= dlt
                        d, hb = eval_d30(cw)
                        if d > best_d30:
                            best_d30, best_hb, w_ints, improved = d, hb, cw, True
        out = {
            "p_scale": P_SCALE, "w_scale": W_SCALE, "hb_scale": HB_SCALE, "d_pow": 30,
            "hb_num": best_hb, "exact_D30": best_d30, "w_ints": w_ints, "certified_new": new_chs,
        }
        path = HERE / f"wave4_cert_{parts:03d}.json"
        path.write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
        exact_k = 10**30 / best_d30
        log(f"  parts={parts:4d}: exact_D30={best_d30}  K<= {exact_k:.13f}  ceil10={math.ceil(Fraction(10**40, best_d30)) / 1e10:.10f}  "
            f"({exact_k - 10**30 / int(cert['exact_D30']):+.3e} vs PR#1000)  n_max={max(len(h) for h in all_heads) - 1}  -> {path.name}")

    log(f"\n=== WAVE 4 COMPLETE in {time.time() - t0:.0f}s ===")


if __name__ == "__main__":
    main()
