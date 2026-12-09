#!/usr/bin/env python3
"""Issue #1252: monotonic Perspective Toeplitz-SLP preprocessor co-optimization and TM2 contour
certification on the committed 128-bit overlap tables (`CayleySmoothedTable.lean`,
`CayleySmoothedTable2.lean`, `WideTigerOverlap.lean`, `OverlapData.lean`).

Runs 4 rounds of monotonic SLP co-optimization (with exact 321-mode phase folding) starting from
a seed bivariate `certificate.json`, quantizes the active `(p(t), q(t))` and `(-r(t), r(t))`
polynomials at scale `10^15`, certifies degree-2 Taylor-model sub-arc contours (`TM2`), polishes
integer mixture weights on the exact 128-bit head, and writes `data/upper-bivar/certificate.json`
(`exact_D30 = 712001378723155619425487648057`, `K_G^C <= 1.4044916624`, 213 contour shards).

Usage (from repository root):
  python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1252_slp_coopt.py \
      --seed-cert <pr1088_certificate.json> --out data/upper-bivar/certificate.json

Agent-ID: gemini-fc45
"""
from __future__ import annotations

import argparse
from fractions import Fraction
import json
import multiprocessing as mp
import os
from pathlib import Path
import re
import sys
import time
import types

os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")

import numpy as np
from scipy.optimize import linprog

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[3]
sys.path.insert(0, str(REPO_ROOT / "tools"))
sys.path.insert(0, str(HERE))
for _stub_name in ("emit_sub140450_lean_cert", "campaign_closed_form_and_tcell", "campaign_big_wave1"):
    if _stub_name not in sys.modules:
        _m = types.ModuleType(_stub_name)
        _m.SmoothMapEngine = None
        _m.dual_bivar_row_weights = None
        sys.modules[_stub_name] = _m

import campaign_big_wave5_cert as w5  # noqa: E402
import pr1000_wave2_joint_coopt as w2  # noqa: E402
import pr1000_wave3_emit_cert as w3  # noqa: E402

D128 = 1 << 128
P_SCALE = 10**15
W_SCALE = 10**15
HB_SCALE = 10**15
PYTH1 = (924825, 288008, 968633, 145435, 78012, 165037)
PYTH2 = (23187, 7084, 24245, 87841, 43920, 98209)
FINE_J_TC = [Fraction(k, 100) for k in (47, 43, 40, 36, 33, 29, 26, 22, 18, 15, 12, 9, 6, 4)]
FINE_J_1D = [Fraction(k, 1000) for k in (485, 440, 400, 360, 335, 290, 250, 200, 150, 110, 77, 45)]

_G: dict = {}


def parse_row_table(path: Path, prefix: str) -> list[tuple[int, list[tuple[int, tuple[int, int]]]]]:
    txt = path.read_text(encoding="utf-8")
    rows_map: dict[int, list[tuple[int, tuple[int, int]]]] = {}
    pat_flat = re.compile(
        rf"private def {prefix}_(\d+) : RowI :=\s*\(\d+,\s*\(\[(.*?)\] : List \(List \(Nat × Ival\)\)\)\.flatten\)",
        re.S,
    )
    for m in pat_flat.finditer(txt):
        d2 = int(m.group(1))
        ents = [
            (int(ns), (int(lo), int(hi)))
            for ns, lo, hi in re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", m.group(2))
        ]
        rows_map[d2] = ents
    pat_simple = re.compile(rf"private def {prefix}_(\d+) : RowI :=\s*\(\d+,\s*\[(.*?)\]\)", re.S)
    for m in pat_simple.finditer(txt):
        d2 = int(m.group(1))
        if d2 not in rows_map:
            ents = [
                (int(ns), (int(lo), int(hi)))
                for ns, lo, hi in re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", m.group(2))
            ]
            rows_map[d2] = ents
    rows = sorted(rows_map.items())
    assert len(rows) == 168
    return rows


def parse_ival_list(path: Path, def_name: str, expected_len: int) -> list[tuple[int, int]]:
    txt = path.read_text(encoding="utf-8")
    m = re.search(rf"def {def_name} : List Ival :=\s*\(\[(.*?)\] : List \(List Ival\)\)\.flatten", txt, re.S)
    assert m is not None
    ivs = [(int(lo), int(hi)) for lo, hi in re.findall(r"⟨(-?\d+),\s*(-?\d+)⟩", m.group(1))]
    assert len(ivs) == expected_len
    return ivs


def rows_to_float(rows_iv) -> dict[int, dict[int, float]]:
    return {d2: {d1: (lo + hi) / (2.0 * D128) for d1, (lo, hi) in ents} for d2, ents in rows_iv}


def ivs_to_float(ivs) -> np.ndarray:
    return np.array([(lo + hi) / (2.0 * D128) for lo, hi in ivs], dtype=np.float64)


def fold_321(ch: dict) -> dict:
    h = ch["h"]
    if len(h) <= 321:
        return ch
    return {**ch, "h": h[:321], "tail": float(ch["tail"]) + float(np.sum(np.abs(h[321:])))}


def load_tables(root: Path):
    cay1_iv = parse_row_table(root / "Grothe/Upper/Bivariate/CayleySmoothedTable.lean", "cayleyTCellRow")
    cay2_iv = parse_row_table(root / "Grothe/Upper/Bivariate/CayleySmoothedTable2.lean", "cayleyTCell2Row")
    tcell_iv = parse_row_table(root / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tcellRow")
    tig_iv = parse_ival_list(root / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tigMuList", 251)
    wide_iv = parse_ival_list(root / "Grothe/Upper/Bivariate/WideTigerOverlap.lean", "wideTigMuList", 251)

    pi_iv = (w5.of_rat_lo(w5.PI_LO20_Q / 4), w5.of_rat_hi(w5.PI_HI20_Q / 4))
    ph_r = [Fraction(1)]
    for k in range(880):
        ph_r.append(ph_r[-1] * Fraction((2 * k + 1) ** 2, 4 * (k + 1) * (k + 2)))
    phase_ivs_881 = [w5.mul_i(pi_iv, w5.of_rat_i(ph_r[k])) for k in range(881)]

    d12 = 10**12
    q12 = lambda xs: [w5.of_rat_i(Fraction(x, d12)) for x in xs]
    q0 = [w5.of_rat_i(Fraction(0)), w5.of_rat_i(Fraction(-1))]
    oned_tig = [(0, [(2 * k + 1, tig_iv[k]) for k in range(251)])]
    oned_ph321 = [(0, [(2 * k + 1, phase_ivs_881[k]) for k in range(321)])]
    base_heads_iv = [
        w5.bivar_t_exact(
            251,
            tcell_iv,
            q12([990998086400, -8999423909, 0, 0, 0, 0, 0, 0, 0, 0, -103698, 0, 1399963, 0, 0, 892956, 0, 0, 0, 0, 93074]),
            q0,
            501,
            167,
        ),
        w5.bivar_t_exact(251, tcell_iv, [w5.of_rat_i(Fraction(99, 100)), w5.of_rat_i(Fraction(-1, 100))], q0, 501, 167),
        w5.bivar_t_exact(
            321,
            oned_ph321,
            q12([91987193366, -494518221970, 403975324766, -99055436, 0, 0, 0, -27080072, -217490491, -7730415, 0, -10946266, 0, 475570792, 8681386426]),
            [],
            643,
            0,
        ),
        w5.bivar_t_exact(251, oned_tig, q12([980543369477, -19456630523]), [], 503, 0),
        w5.bivar_t_exact(251, oned_tig, q12([930767036298, -69232963702]), [], 503, 0),
        w5.bivar_t_exact(
            251, tcell_iv, q12([963782504048, -7609745775, 0, -26371854429, 0, 0, 0, 0, 0, 0, 0, 0, 2235895748]), q0, 501, 167
        ),
    ]
    base_tails_q = [Fraction(x, 10**15) for x in [45093333, 44082953, 28458209, 88593460, 1, 53006658]]
    return cay1_iv, cay2_iv, wide_iv, phase_ivs_881, base_heads_iv, base_tails_q


def run_monotonic_slp(seed_cert: dict, tables) -> list[dict]:
    cay1_iv, cay2_iv, wide_iv, phase_ivs_881, base_heads_iv, base_tails_q = tables
    base_f = [
        {"name": f"Base{i}", "kind": "base", "h": ivs_to_float(h), "tail": float(t)}
        for i, (h, t) in enumerate(zip(base_heads_iv, base_tails_q))
    ]
    cay1_f = rows_to_float(cay1_iv)
    cay2_f = rows_to_float(cay2_iv)
    wide_f = ivs_to_float(wide_iv)
    ph_f = ivs_to_float(phase_ivs_881)
    ct1, st1, se1 = PYTH1[0] / PYTH1[2], PYTH1[1] / PYTH1[2], PYTH1[3] / PYTH1[5]
    ct2, st2, se2 = PYTH2[0] / PYTH2[2], PYTH2[1] / PYTH2[2], PYTH2[3] / PYTH2[5]

    work = []
    for c in seed_cert["certified_new"]:
        ps = float(c["p_scale"])
        p = [x / ps for x in c["p_ints"]]
        q = [x / ps for x in c["q_ints"]]
        kc = int(c.get("K_cut", 250))
        if c["kind"] == "tcell_cayley":
            pyth = tuple(c["cell_params"])
            rf = cay1_f if pyth == PYTH1 else cay2_f
            ct, st, se = (ct1, st1, se1) if pyth == PYTH1 else (ct2, st2, se2)
            hv, _, _ = w2.bivar_head_exact_f(rf, p, q, 251)
            tl, rh = w2.schur_2x2_smoothed_tail(hv, ct, st, se, p, q)
            work.append({"kind": "tcell_cayley", "pyth": pyth, "p": p, "q": q, "h": hv, "tail": tl, "rho": rh, "k_cut": 250})
        elif c["kind"] == "phase":
            hv, _ = w2.oned_head_exact_f(ph_f, p, kc + 1)
            tl, rh = w2.schur_1d_phase_tail(hv, p)
            work.append({"kind": "phase", "p": p, "q": [], "h": hv, "tail": tl, "rho": rh, "k_cut": kc})
        else:
            hv, _ = w2.oned_head_exact_f(wide_f, p, 251)
            tl, rh = w2.schur_1d_tig_tail(hv, p)
            work.append({"kind": "tig_wide32", "p": p, "q": [], "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    work.append({
        "kind": "tcell_cayley",
        "pyth": PYTH2,
        "p": [0.975, -0.025],
        "q": [0.0, -1.0],
        "h": w2.bivar_head_exact_f(cay2_f, [0.975, -0.025], [0.0, -1.0], 251)[0],
        "tail": 1e-10,
        "rho": 1.05,
        "k_cut": 250,
    })
    work.append({
        "kind": "tig_wide32",
        "p": [0.955, -0.045],
        "q": [],
        "h": w2.oned_head_exact_f(wide_f, [0.955, -0.045], 251)[0],
        "tail": 1e-12,
        "rho": 1.15,
        "k_cut": 250,
    })

    def eval_pool(pool):
        return w2.solve_lp(base_f + [fold_321(c) for c in pool], 321)

    cur_D = eval_pool(work)["D"]
    for rd in range(1, 5):
        for j in (3, 4, 5, 10, 0, 7, 8, 9, 11, 1, 2):
            cj = work[j]
            oth = base_f + [fold_321(work[k]) for k in range(len(work)) if k != j]
            if cj["kind"] == "tcell_cayley":
                pyth = cj["pyth"]
                rf = cay1_f if pyth == PYTH1 else cay2_f
                ct, st, se = (ct1, st1, se1) if pyth == PYTH1 else (ct2, st2, se2)
                dp = max(len(cj["p"]) - 1, 60 if j in (1, 2) else 26)
                dq = max(len(cj["q"]) - 1, 40 if j in (1, 2) else 16)
                l1c = min(max(sum(abs(x) for x in cj["p"]), sum(abs(x) for x in cj["q"]), 1.0 - 1e-6), 1.0 - 1e-8)
                res = w2.polish_pq_slp(
                    rf, ct, st, se, cj["p"], cj["q"], oth, deg_p=dp, deg_q=dq, steps=10, l1_cap=l1c, r_cap=1.0, sparsify_tol=1e-9
                )
                res["pyth"] = pyth
                res["k_cut"] = 250
            else:
                dp = max(len(cj["p"]) - 1, 14)
                l1c = min(max(sum(abs(x) for x in cj["p"]), 1.0 - 1e-6), 1.0 - 1e-8)
                res = w2.polish_1d_slp(wide_f, "tig_wide32", cj["p"], oth, deg_p=dp, k_cut=250, steps=10, l1_cap=l1c, r_cap=1.0)
                res["k_cut"] = 250
            cand = list(work)
            cand[j] = res
            lp_try = eval_pool(cand)
            if lp_try["D"] > cur_D + 1e-14:
                work[j] = res
                cur_D = lp_try["D"]
        print(f"  [SLP round {rd}] float LP bound = {eval_pool(work)['bound']:.15f}", flush=True)

    lp_881 = w2.solve_lp(base_f + work, 881)
    active = [c for i, c in enumerate(work) if lp_881["w"][6 + i] > 1e-9]
    return active


def _cert_worker(job):
    idx, spec, back, mk, rdivs, use_fine = job
    t0 = time.time()
    head_iv = _G["heads"][idx]
    w_est = spec["w_est"]
    w3.BACKS = (back,) if back is not None else None
    w3.MK_LIST = [mk] if mk is not None else None
    w3.R_DIV = rdivs
    w3.RK_MAX = 12 if w_est > 0.05 or len(spec["p_ints"]) > 40 else 11
    w3.EXTRA_POOL = (FINE_J_TC if spec["kind"] == "tcell_cayley" else FINE_J_1D) if use_fine else None
    w3.J_POOL_IDX = (-1,) if use_fine else None
    w3.COLLECT = []
    try:
        if spec["kind"] == "tcell_cayley":
            w3.certify_tcell_cayley_min_parts(
                tuple(spec["pyth"]), spec["p_ints"], spec["q_ints"], P_SCALE, head_iv, w_est=w_est
            )
        else:
            w3.certify_1d_min_parts(
                spec["kind"], spec["p_ints"], P_SCALE, head_iv, k_cut=spec["k_cut"], w_est=w_est
            )
    except AssertionError:
        pass
    cands = list(w3.COLLECT)
    w3.COLLECT = None
    return idx, cands, time.time() - t0


def pareto_front(cands: list[dict]) -> list[dict]:
    rows = sorted(cands, key=lambda c: (w3.count_parts(c), Fraction(*c["tail_cap"])))
    out = []
    best_tail = None
    for c in rows:
        t = Fraction(*c["tail_cap"])
        if best_tail is None or t < best_tail:
            out.append(c)
            best_tail = t
    return out


def certify_and_emit(active_slp: list[dict], seed_cert: dict, tables, workers: int) -> dict:
    cay1_iv, cay2_iv, wide_iv, phase_ivs_881, base_heads_iv, base_tails_q = tables
    oned_wide = [(0, [(2 * k + 1, wide_iv[k]) for k in range(251)])]
    orig_chs = seed_cert["certified_new"]

    specs = []
    heads = []
    seed_cands: dict[int, list[dict]] = {}
    for out_idx, ch in enumerate(active_slp):
        kind = ch["kind"]
        kc = int(ch["k_cut"])
        matched = None
        for oc in orig_chs:
            if oc["kind"] != kind:
                continue
            op = [x / P_SCALE for x in oc["p_ints"]]
            oq = [x / P_SCALE for x in oc["q_ints"]]
            if len(op) == len(ch["p"]) and len(oq) == len(ch["q"]):
                if max([abs(a - b) for a, b in zip(op, ch["p"])] + [0.0]) < 1e-15 and max(
                    [abs(a - b) for a, b in zip(oq, ch["q"])] + [0.0]
                ) < 1e-15:
                    matched = oc
                    break
        if matched is not None:
            p_ints = list(matched["p_ints"])
            q_ints = list(matched["q_ints"])
            seed_cands[out_idx] = [matched]
        else:
            p_ints = w3.quantize_poly_l1_safe(ch["p"], P_SCALE)
            if kind == "tcell_cayley":
                q_ints = [0] + w3.quantize_poly_l1_safe(ch["q"][1:], P_SCALE)
                if len(q_ints) < 2:
                    q_ints = [0, 0]
            else:
                q_ints = []
            seed_cands[out_idx] = []

        P_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in p_ints]
        if kind == "tcell_cayley":
            pyth = tuple(ch["pyth"])
            rows_iv = cay1_iv if pyth == PYTH1 else cay2_iv
            Q_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in q_ints]
            h_iv = w5.bivar_t_exact(251, rows_iv, P_iv, Q_iv, 501, 167)
        elif kind == "phase":
            pyth = None
            oned_ph = [(0, [(2 * k + 1, phase_ivs_881[k]) for k in range(kc + 1)])]
            h_iv = w5.bivar_t_exact(kc + 1, oned_ph, P_iv, [], 2 * kc + 3, 0)
        else:
            pyth = None
            h_iv = w5.bivar_t_exact(251, oned_wide, P_iv, [], 503, 0)

        w_est = 0.92 if out_idx == 0 else (0.077 if kind == "tig_wide32" and out_idx == 6 else 0.002)
        specs.append({
            "kind": kind,
            "pyth": pyth,
            "k_cut": kc,
            "p_ints": p_ints,
            "q_ints": q_ints,
            "w_est": w_est,
            "matched_orig": matched is not None,
        })
        heads.append(h_iv)

    _G["heads"] = heads
    jobs = []
    for idx, sp in enumerate(specs):
        if idx == 0:
            for back in (0.0005, 0.0009, 0.0014, 0.0022, 0.0035):
                for mk in (11, 12, 13):
                    jobs.append((idx, sp, back, mk, (400, 1500, 5000), True))
        elif sp["matched_orig"]:
            jobs.append((idx, sp, None, None, None, False))
        elif len(sp["p_ints"]) > 40:
            for back in (0.0010, 0.0025, 0.0050):
                for mk in (11, 12, 13):
                    jobs.append((idx, sp, back, mk, (20, 80, 250), True))
        else:
            jobs.append((idx, sp, None, None, None, False))
            for back in (0.0012, 0.0030):
                jobs.append((idx, sp, back, 10 if sp["kind"] == "tcell_cayley" else 8, (120, 500), True))

    all_cands = {i: list(seed_cands[i]) for i in range(len(specs))}
    with mp.get_context("fork").Pool(workers) as pool:
        for idx, cands, _ in pool.imap_unordered(_cert_worker, jobs):
            all_cands[idx] = pareto_front(all_cands[idx] + cands)

    base_f = [ivs_to_float(h) for h in base_heads_iv]
    head_f = [ivs_to_float(h) for h in heads]

    def lp_float(tails_q):
        hl = base_f + head_f
        tl = list(base_tails_q) + list(tails_q)
        K = len(hl)
        n = max(len(h) for h in hl)
        H = np.zeros((n, K))
        for j, h in enumerate(hl):
            H[: len(h), j] = h
        c = np.concatenate([-(H[0] - np.array([float(t) for t in tl])), np.ones(n - 1)])
        I = np.eye(n - 1)
        A_ub = np.vstack([np.hstack([H[1:], -I]), np.hstack([-H[1:], -I])])
        A_eq = np.zeros((1, K + n - 1))
        A_eq[0, :K] = 1.0
        r = linprog(
            c,
            A_ub=A_ub,
            b_ub=np.zeros(2 * (n - 1)),
            A_eq=A_eq,
            b_eq=[1.0],
            bounds=[(0, 1)] * K + [(0, None)] * (n - 1),
            method="highs",
        )
        assert r.success
        return -r.fun, r.x[:K]

    best_tails = [min(all_cands[i], key=lambda c: Fraction(*c["tail_cap"])) for i in range(len(specs))]
    _, w_ref = lp_float([Fraction(*c["tail_cap"]) for c in best_tails])
    chosen_pick = None
    for lam in (1e-11, 2e-11, 5e-11, 1e-10, 2e-10, 5e-10):
        pick = [
            min(all_cands[i], key=lambda c: float(w_ref[6 + i]) * float(Fraction(*c["tail_cap"])) + lam * w3.count_parts(c))
            for i in range(len(specs))
        ]
        _, wv = lp_float([Fraction(*c["tail_cap"]) for c in pick])
        if sum(w3.count_parts(c) for c in pick) <= 230 and chosen_pick is None:
            chosen_pick = (pick, wv)
    if chosen_pick is None:
        chosen_pick = (best_tails, w_ref)

    pick, wl = chosen_pick
    all_heads = list(base_heads_iv) + list(heads)
    all_tails = list(base_tails_q) + [Fraction(*c["tail_cap"]) for c in pick]
    wl = np.maximum(wl, 0.0)
    wl /= wl.sum()
    K = len(all_heads)
    w_ints = [int(round(x * W_SCALE)) for x in wl]
    w_ints[int(np.argmax(w_ints))] += W_SCALE - sum(w_ints)

    def ev_exact(wv):
        wq = [Fraction(w, W_SCALE) for w in wv]
        s_iv = []
        for i in reversed(range(K)):
            if wv[i] == 0:
                continue
            s_iv = w5.add_l([w5.mul_i(w5.of_rat_i(wq[i]), iv) for iv in all_heads[i]], s_iv)
        one = w5.of_rat_i(Fraction(1))
        a = w5.abs_sum(w5.add_l(s_iv, [(-one[1], -one[0])]))
        hb = (a * HB_SCALE) // D128 + 1
        while w5.of_rat_lo(Fraction(hb, HB_SCALE)) < a:
            hb += 1
        res = Fraction(hb, HB_SCALE) + sum(wq[i] * all_tails[i] for i in range(K))
        d30 = int((1 - res) * 10**30)
        assert Fraction(d30, 10**30) == 1 - res
        return d30, hb

    bd, bhb = ev_exact(w_ints)
    big = int(np.argmax(w_ints))
    act = [i for i in range(K) if w_ints[i] > 0 and i != big]
    for step in (10_000, 1_000, 100, 10, 1):
        for i in act:
            for dl in (-step, step):
                if w_ints[i] + dl < 0:
                    continue
                cw = list(w_ints)
                cw[i] += dl
                cw[big] -= dl
                d, hb = ev_exact(cw)
                if d > bd:
                    bd, bhb, w_ints = d, hb, cw

    new_chs = []
    new_w = list(w_ints[:6])
    for i, c in enumerate(pick):
        if w_ints[6 + i] > 0:
            new_chs.append(c)
            new_w.append(w_ints[6 + i])

    return {
        "p_scale": P_SCALE,
        "w_scale": W_SCALE,
        "hb_scale": HB_SCALE,
        "d_pow": 30,
        "hb_num": bhb,
        "exact_D30": bd,
        "w_ints": new_w,
        "certified_new": new_chs,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--seed-cert", type=Path, default=REPO_ROOT / "data/upper-bivar/certificate.json")
    ap.add_argument("--out", type=Path, default=REPO_ROOT / "data/upper-bivar/certificate.json")
    ap.add_argument("--workers", type=int, default=8)
    args = ap.parse_args()

    tables = load_tables(REPO_ROOT)
    seed_cert = json.loads(args.seed_cert.read_text(encoding="utf-8"))
    active_slp = run_monotonic_slp(seed_cert, tables)
    cert_out = certify_and_emit(active_slp, seed_cert, tables, args.workers)
    args.out.write_text(json.dumps(cert_out, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {args.out}: exact_D30={cert_out['exact_D30']}, hb_num={cert_out['hb_num']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
