#!/usr/bin/env python3
"""Issue #1257: machine-precision (`10^6`-rescaled) multi-family Perspective Toeplitz-SLP
co-optimization and TM2 contour certification across `tools/gen_upper_bivar.py` channel families
(`tcell_cayley` on `CayleySmoothedTable` and `CayleySmoothedTable2`, `tcell` on
`OverlapData.tcellRow`, `tig_wide32` on `WideTigerOverlap`, `tig` on `OverlapData.tigMuList`, and
880-mode `phase`) with zero changes to any committed 128-bit overlap table.

Usage (from repository root):
  python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1257_basis_slp_coopt.py \
      --seed-cert <pr1255_certificate.json> --out data/upper-bivar/certificate.json

Agent-ID: gemini-fc45
"""
from __future__ import annotations

import argparse
from fractions import Fraction
import json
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
import pr1252_slp_coopt as p1252  # noqa: E402

D128 = 1 << 128
P_SCALE = 10**15
W_SCALE = 10**15
HB_SCALE = 10**15
S_NL = 1e6
HIGHS_OPTS = {"primal_feasibility_tolerance": 1e-10, "dual_feasibility_tolerance": 1e-10}
PYTH1 = p1252.PYTH1
PYTH2 = p1252.PYTH2
FINE_J_TC = [
    Fraction(k, 100)
    for k in (48, 45, 42, 39, 36, 33, 30, 27, 24, 21, 18, 15, 12, 10, 8, 6, 4)
]
FINE_J_1D = [
    Fraction(k, 1000)
    for k in (485, 440, 400, 360, 335, 290, 250, 200, 150, 110, 77, 45)
]

_G: dict = {}


def solve_lp_exact(chans: list[dict[str, Any]], k_lp: int = 321) -> dict[str, Any]:
    """Rescaled (`10^6`) HiGHS LP solver enforcing `10^-16` feasibility on `|H_k|` and exact normalized `D`."""
    k_lp = max([k_lp] + [len(ch["h"]) for ch in chans])
    m = len(chans)
    n_nl = k_lp - 1
    c = np.zeros(m + n_nl, dtype=np.float64)
    H = np.zeros((k_lp, m), dtype=np.float64)
    tails = np.array([float(ch["tail"]) for ch in chans], dtype=np.float64)
    for j, ch in enumerate(chans):
        hj = ch["h"]
        H[: min(len(hj), k_lp), j] = hj[:k_lp]
        c[j] = -(H[0, j] - tails[j])
    c[m:] = 1.0 / S_NL
    I_nl = np.eye(n_nl, dtype=np.float64)
    SH1 = S_NL * H[1:]
    A_ub = np.vstack([np.hstack([SH1, -I_nl]), np.hstack([-SH1, -I_nl])])
    A_eq = np.zeros((1, m + n_nl), dtype=np.float64)
    A_eq[0, :m] = 1.0
    if not np.all(np.isfinite(tails)) or not np.all(np.isfinite(H)):
        return {"D": -1e9, "bound": 1e9, "w": np.zeros(m), "dual_h": np.zeros(k_lp)}
    res = linprog(
        c,
        A_ub=A_ub,
        b_ub=np.zeros(2 * n_nl, dtype=np.float64),
        A_eq=A_eq,
        b_eq=np.array([1.0]),
        bounds=[(0.0, 1.0)] * m + [(0.0, None)] * n_nl,
        method="highs",
        options=HIGHS_OPTS,
    )
    if not res.success:
        res = linprog(
            c,
            A_ub=A_ub,
            b_ub=np.zeros(2 * n_nl, dtype=np.float64),
            A_eq=A_eq,
            b_eq=np.array([1.0]),
            bounds=[(0.0, 1.0)] * m + [(0.0, None)] * n_nl,
            method="highs",
        )
    if not res.success:
        return {"D": -1e9, "bound": 1e9, "w": np.zeros(m), "dual_h": np.zeros(k_lp)}
    w = np.maximum(res.x[:m], 0.0)
    w /= np.sum(w)
    Hw = H @ w
    D_true = float(Hw[0] - np.sum(np.abs(Hw[1:])) - float(np.dot(w, tails)))
    dual_h = np.zeros(k_lp, dtype=np.float64)
    dual_h[0] = 1.0
    dual_h[1:] = S_NL * ((-res.ineqlin.marginals[n_nl:]) - (-res.ineqlin.marginals[:n_nl]))
    return {"D": D_true, "bound": 1.0 / D_true, "w": w, "dual_h": dual_h}


def polish_pq_scaled(
    rows_tbl: dict[int, dict[int, float]],
    ct: float,
    st: float,
    se: float,
    p_init: list[float],
    q_init: list[float],
    other_chs: list[dict[str, Any]],
    deg_p: int = 76,
    deg_q: int = 52,
    steps: int = 12,
    l1_cap: float = 1.0 - 1e-8,
    sparsify_tol: float = 1e-11,
    k_cut: int = 250,
) -> dict[str, Any]:
    Mp, Mq = deg_p + 1, deg_q + 1
    k_out = k_cut + 1
    p = [p_init[i] if i < len(p_init) else 0.0 for i in range(Mp)]
    q = [q_init[i] if i < len(q_init) else 0.0 for i in range(Mq)]
    q[0] = 0.0

    def proj(arr: list[float]) -> None:
        s = sum(abs(x) for x in arr)
        if s > l1_cap:
            fac = l1_cap / s
            for i in range(len(arr)):
                arr[i] *= fac

    proj(p)
    proj(q)
    k_lp = max([321, k_out] + [len(ch["h"]) for ch in other_chs])
    n_nl = k_lp - 1
    h_cur, _, _ = w2.bivar_head_exact_f(rows_tbl, p, q, k_out)
    tl_cur, rho_cur = w2.schur_2x2_smoothed_tail(h_cur, ct, st, se, p, q)
    lp0 = solve_lp_exact(other_chs + [{"h": h_cur, "tail": tl_cur}], k_lp)
    best_D = lp0["D"]
    dual_h = lp0["dual_h"]
    delta = 0.005

    for _ in range(steps):
        h_cur, Sp, Sq = w2.bivar_head_exact_f(rows_tbl, p, q, k_out)
        Jp = np.zeros((k_lp, Mp), dtype=np.float64)
        Jq = np.zeros((k_lp, Mq), dtype=np.float64)
        for m in range(Mp):
            Jp[m:k_out, m] = Sp[: k_out - m]
        for m in range(1, Mq):
            Jq[m:k_out, m] = Sq[: k_out - m]
        J = np.hstack([Jp, Jq])
        n_u = Mp + Mq
        m_oth = len(other_chs)
        idx_wc = m_oth
        idx_u = m_oth + 1
        idx_v = idx_u + n_u
        idx_nl = idx_v + n_u
        n_tot = idx_nl + n_nl

        c_lp = np.zeros(n_tot, dtype=np.float64)
        H_oth = np.zeros((k_lp, m_oth), dtype=np.float64)
        for j, ch in enumerate(other_chs):
            hj = ch["h"]
            H_oth[: min(len(hj), k_lp), j] = hj[:k_lp]
            c_lp[j] = -(H_oth[0, j] - ch["tail"])
        h_pad = np.zeros(k_lp, dtype=np.float64)
        h_pad[:k_out] = h_cur
        c_lp[idx_wc] = -(h_pad[0] - tl_cur)
        c_lp[idx_u : idx_u + n_u] = -J[0, :]
        c_lp[idx_nl:] = 1.0 / S_NL

        I_nl = np.eye(n_nl, dtype=np.float64)
        tp = np.zeros((n_nl, n_tot), dtype=np.float64)
        tp[:, :m_oth] = S_NL * H_oth[1:]
        tp[:, idx_wc] = S_NL * h_pad[1:]
        tp[:, idx_u : idx_u + n_u] = S_NL * J[1:, :]
        tp[:, idx_nl:] = -I_nl
        tn = np.zeros((n_nl, n_tot), dtype=np.float64)
        tn[:, :m_oth] = -S_NL * H_oth[1:]
        tn[:, idx_wc] = -S_NL * h_pad[1:]
        tn[:, idx_u : idx_u + n_u] = -S_NL * J[1:, :]
        tn[:, idx_nl:] = -I_nl

        tr1 = np.zeros((n_u, n_tot), dtype=np.float64)
        tr1[:, idx_wc] = -delta
        tr1[:, idx_u : idx_u + n_u] = np.eye(n_u)
        tr2 = np.zeros((n_u, n_tot), dtype=np.float64)
        tr2[:, idx_wc] = -delta
        tr2[:, idx_u : idx_u + n_u] = -np.eye(n_u)

        pq_flat = np.array(p + q, dtype=np.float64)
        ab1 = np.zeros((n_u, n_tot), dtype=np.float64)
        ab1[:, idx_wc] = pq_flat
        ab1[:, idx_u : idx_u + n_u] = np.eye(n_u)
        ab1[:, idx_v : idx_v + n_u] = -np.eye(n_u)
        ab2 = np.zeros((n_u, n_tot), dtype=np.float64)
        ab2[:, idx_wc] = -pq_flat
        ab2[:, idx_u : idx_u + n_u] = -np.eye(n_u)
        ab2[:, idx_v : idx_v + n_u] = -np.eye(n_u)

        l1r = np.zeros((2, n_tot), dtype=np.float64)
        l1r[0, idx_wc] = -l1_cap
        l1r[0, idx_v : idx_v + Mp] = 1.0
        l1r[1, idx_wc] = -l1_cap
        l1r[1, idx_v + Mp : idx_v + n_u] = 1.0

        A_ub = np.vstack([tp, tn, tr1, tr2, ab1, ab2, l1r])
        A_eq = np.zeros((2, n_tot), dtype=np.float64)
        A_eq[0, : m_oth + 1] = 1.0
        A_eq[1, idx_u + Mp] = 1.0
        bounds = [(0.0, 1.0)] * (m_oth + 1) + [(None, None)] * n_u + [(0.0, None)] * (n_u + n_nl)

        res = linprog(
            c_lp,
            A_ub=A_ub,
            b_ub=np.zeros(A_ub.shape[0], dtype=np.float64),
            A_eq=A_eq,
            b_eq=np.array([1.0, 0.0]),
            bounds=bounds,
            method="highs",
            options=HIGHS_OPTS,
        )
        if not res.success:
            delta *= 0.5
            continue
        wc = float(res.x[idx_wc])
        dp_u = res.x[idx_u : idx_u + n_u] / wc if wc > 1e-8 else (np.sign(dual_h[:k_lp] @ J) * delta)
        dp_u[Mp] = 0.0

        ok_step = False
        for frac in (1.0, 0.5, 0.25, 0.1, 0.03, 0.01):
            pn = [p[m] + frac * float(dp_u[m]) for m in range(Mp)]
            qn = [0.0] + [q[m] + frac * float(dp_u[Mp + m]) for m in range(1, Mq)]
            proj(pn)
            proj(qn)
            ht, _, _ = w2.bivar_head_exact_f(rows_tbl, pn, qn, k_out)
            tlt, rhot = w2.schur_2x2_smoothed_tail(ht, ct, st, se, pn, qn)
            if not (tlt < 0.05):
                continue
            lpt = solve_lp_exact(other_chs + [{"h": ht, "tail": tlt}], k_lp)
            if lpt["D"] > best_D + 1e-14:
                best_D = lpt["D"]
                p, q, h_cur, tl_cur, rho_cur = pn, qn, ht, tlt, rhot
                dual_h = lpt["dual_h"]
                ok_step = True
                if frac == 1.0:
                    delta = min(delta * 1.25, 0.03)
                break
        if not ok_step:
            delta *= 0.45
            if delta < 1e-6:
                break

    p_sp = [x if abs(x) >= sparsify_tol else 0.0 for x in p]
    q_sp = [x if abs(x) >= sparsify_tol else 0.0 for x in q]
    while len(p_sp) > 1 and p_sp[-1] == 0.0:
        p_sp.pop()
    while len(q_sp) > 2 and q_sp[-1] == 0.0:
        q_sp.pop()
    hs, _, _ = w2.bivar_head_exact_f(rows_tbl, p_sp, q_sp, k_out)
    tls, rhos = w2.schur_2x2_smoothed_tail(hs, ct, st, se, p_sp, q_sp)
    if tls < 0.05 and solve_lp_exact(other_chs + [{"h": hs, "tail": tls}], k_lp)["D"] >= best_D - 1e-14:
        return {"h": hs, "tail": tls, "rho": rhos, "p": p_sp, "q": q_sp}
    p_tr = list(p)
    q_tr = list(q)
    while len(p_tr) > 1 and p_tr[-1] == 0.0:
        p_tr.pop()
    while len(q_tr) > 2 and q_tr[-1] == 0.0:
        q_tr.pop()
    return {"h": h_cur, "tail": tl_cur, "rho": rho_cur, "p": p_tr, "q": q_tr}


def polish_1d_scaled(
    mu: np.ndarray,
    tail_kind: str,
    p_init: list[float],
    other_chs: list[dict[str, Any]],
    deg_p: int = 44,
    k_cut: int = 250,
    steps: int = 12,
    l1_cap: float = 1.0 - 1e-8,
    sparsify_tol: float = 1e-11,
) -> dict[str, Any]:
    Mp = deg_p + 1
    p = [p_init[i] if i < len(p_init) else 0.0 for i in range(Mp)]

    def proj(arr: list[float]) -> None:
        s = sum(abs(x) for x in arr)
        if s > l1_cap:
            fac = l1_cap / s
            for i in range(len(arr)):
                arr[i] *= fac

    proj(p)
    tail_fn = w2.schur_1d_tig_tail if tail_kind == "tig" else w2.schur_1d_phase_tail
    k_lp = max([321, k_cut + 1] + [len(ch["h"]) for ch in other_chs])
    n_nl = k_lp - 1
    h_cur, _ = w2.oned_head_exact_f(mu, p, k_cut + 1)
    tl_cur, rho_cur = tail_fn(h_cur, p)
    lp0 = solve_lp_exact(other_chs + [{"h": h_cur, "tail": tl_cur}], k_lp)
    best_D = lp0["D"]
    dual_h = lp0["dual_h"]
    delta = 0.005

    for _ in range(steps):
        h_cur, Sp = w2.oned_head_exact_f(mu, p, k_cut + 1)
        J = np.zeros((k_lp, Mp), dtype=np.float64)
        for m in range(Mp):
            J[m : k_cut + 1, m] = Sp[: k_cut + 1 - m]
        m_oth = len(other_chs)
        idx_wc = m_oth
        idx_u = m_oth + 1
        idx_v = idx_u + Mp
        idx_nl = idx_v + Mp
        n_tot = idx_nl + n_nl

        c_lp = np.zeros(n_tot, dtype=np.float64)
        H_oth = np.zeros((k_lp, m_oth), dtype=np.float64)
        for j, ch in enumerate(other_chs):
            hj = ch["h"]
            H_oth[: min(len(hj), k_lp), j] = hj[:k_lp]
            c_lp[j] = -(H_oth[0, j] - ch["tail"])
        h_pad = np.zeros(k_lp, dtype=np.float64)
        h_pad[: k_cut + 1] = h_cur
        c_lp[idx_wc] = -(h_pad[0] - tl_cur)
        c_lp[idx_u : idx_u + Mp] = -J[0, :]
        c_lp[idx_nl:] = 1.0 / S_NL

        I_nl = np.eye(n_nl, dtype=np.float64)
        tp = np.zeros((n_nl, n_tot), dtype=np.float64)
        tp[:, :m_oth] = S_NL * H_oth[1:]
        tp[:, idx_wc] = S_NL * h_pad[1:]
        tp[:, idx_u : idx_u + Mp] = S_NL * J[1:, :]
        tp[:, idx_nl:] = -I_nl
        tn = np.zeros((n_nl, n_tot), dtype=np.float64)
        tn[:, :m_oth] = -S_NL * H_oth[1:]
        tn[:, idx_wc] = -S_NL * h_pad[1:]
        tn[:, idx_u : idx_u + Mp] = -S_NL * J[1:, :]
        tn[:, idx_nl:] = -I_nl

        tr1 = np.zeros((Mp, n_tot), dtype=np.float64)
        tr1[:, idx_wc] = -delta
        tr1[:, idx_u : idx_u + Mp] = np.eye(Mp)
        tr2 = np.zeros((Mp, n_tot), dtype=np.float64)
        tr2[:, idx_wc] = -delta
        tr2[:, idx_u : idx_u + Mp] = -np.eye(Mp)

        p_flat = np.array(p, dtype=np.float64)
        ab1 = np.zeros((Mp, n_tot), dtype=np.float64)
        ab1[:, idx_wc] = p_flat
        ab1[:, idx_u : idx_u + Mp] = np.eye(Mp)
        ab1[:, idx_v : idx_v + Mp] = -np.eye(Mp)
        ab2 = np.zeros((Mp, n_tot), dtype=np.float64)
        ab2[:, idx_wc] = -p_flat
        ab2[:, idx_u : idx_u + Mp] = -np.eye(Mp)
        ab2[:, idx_v : idx_v + Mp] = -np.eye(Mp)

        l1r = np.zeros((1, n_tot), dtype=np.float64)
        l1r[0, idx_wc] = -l1_cap
        l1r[0, idx_v : idx_v + Mp] = 1.0

        A_ub = np.vstack([tp, tn, tr1, tr2, ab1, ab2, l1r])
        A_eq = np.zeros((1, n_tot), dtype=np.float64)
        A_eq[0, : m_oth + 1] = 1.0
        bounds = [(0.0, 1.0)] * (m_oth + 1) + [(None, None)] * Mp + [(0.0, None)] * (Mp + n_nl)

        res = linprog(
            c_lp,
            A_ub=A_ub,
            b_ub=np.zeros(A_ub.shape[0], dtype=np.float64),
            A_eq=A_eq,
            b_eq=np.array([1.0]),
            bounds=bounds,
            method="highs",
            options=HIGHS_OPTS,
        )
        if not res.success:
            delta *= 0.5
            continue
        wc = float(res.x[idx_wc])
        dp_u = res.x[idx_u : idx_u + Mp] / wc if wc > 1e-8 else (np.sign(dual_h[:k_lp] @ J) * delta)

        ok_step = False
        for frac in (1.0, 0.5, 0.25, 0.1, 0.03, 0.01):
            pn = [p[m] + frac * float(dp_u[m]) for m in range(Mp)]
            proj(pn)
            ht, _ = w2.oned_head_exact_f(mu, pn, k_cut + 1)
            tlt, rhot = tail_fn(ht, pn)
            if not (tlt < 0.05):
                continue
            lpt = solve_lp_exact(other_chs + [{"h": ht, "tail": tlt}], k_lp)
            if lpt["D"] > best_D + 1e-14:
                best_D = lpt["D"]
                p, h_cur, tl_cur, rho_cur = pn, ht, tlt, rhot
                dual_h = lpt["dual_h"]
                ok_step = True
                if frac == 1.0:
                    delta = min(delta * 1.25, 0.03)
                break
        if not ok_step:
            delta *= 0.45
            if delta < 1e-6:
                break

    p_sp = [x if abs(x) >= sparsify_tol else 0.0 for x in p]
    while len(p_sp) > 1 and p_sp[-1] == 0.0:
        p_sp.pop()
    hs, _ = w2.oned_head_exact_f(mu, p_sp, k_cut + 1)
    tls, rhos = tail_fn(hs, p_sp)
    if tls < 0.05 and solve_lp_exact(other_chs + [{"h": hs, "tail": tls}], k_lp)["D"] >= best_D - 1e-14:
        return {"h": hs, "tail": tls, "rho": rhos, "p": p_sp, "q": [], "k_cut": k_cut}
    p_tr = list(p)
    while len(p_tr) > 1 and p_tr[-1] == 0.0:
        p_tr.pop()
    return {"h": h_cur, "tail": tl_cur, "rho": rho_cur, "p": p_tr, "q": [], "k_cut": k_cut}


def load_all_tables(root: Path):
    cay1_iv, cay2_iv, wide_iv, phase_ivs_881, base_heads_iv, base_tails_q = p1252.load_tables(root)
    tcell_iv = p1252.parse_row_table(root / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tcellRow")
    tig_iv = p1252.parse_ival_list(root / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tigMuList", 251)
    return cay1_iv, cay2_iv, tcell_iv, wide_iv, tig_iv, phase_ivs_881, base_heads_iv, base_tails_q


def run_multi_family_slp(seed_cert: dict, tables, rounds: int = 6) -> list[dict]:
    cay1_iv, cay2_iv, tcell_iv, wide_iv, tig_iv, phase_ivs_881, base_heads_iv, base_tails_q = tables
    base_f = [
        {"name": f"Base{i}", "kind": "base", "h": p1252.ivs_to_float(h), "tail": float(t)}
        for i, (h, t) in enumerate(zip(base_heads_iv, base_tails_q))
    ]
    cay1_f = p1252.rows_to_float(cay1_iv)
    cay2_f = p1252.rows_to_float(cay2_iv)
    tcell_f = p1252.rows_to_float(tcell_iv)
    wide_f = p1252.ivs_to_float(wide_iv)
    tig_f = p1252.ivs_to_float(tig_iv)
    ph_f = p1252.ivs_to_float(phase_ivs_881)

    ct1, st1, se1 = PYTH1[0] / PYTH1[2], PYTH1[1] / PYTH1[2], PYTH1[3] / PYTH1[5]
    ct2, st2, se2 = PYTH2[0] / PYTH2[2], PYTH2[1] / PYTH2[2], PYTH2[3] / PYTH2[5]

    work: list[dict] = []
    for c in seed_cert["certified_new"]:
        ps = float(c["p_scale"])
        p = [x / ps for x in c["p_ints"]]
        q = [x / ps for x in c.get("q_ints", [])]
        kc = int(c.get("K_cut", 250))
        if c["kind"] in ("tcell_cayley", "tcell"):
            pyth = tuple(c.get("cell_params") or PYTH2)
            rf = tcell_f if c["kind"] == "tcell" else (cay1_f if pyth == PYTH1 else cay2_f)
            ct, st, se = (ct1, st1, se1) if (c["kind"] == "tcell_cayley" and pyth == PYTH1) else (ct2, st2, se2)
            hv, _, _ = w2.bivar_head_exact_f(rf, p, q, 251)
            tl, rh = w2.schur_2x2_smoothed_tail(hv, ct, st, se, p, q)
            work.append({"kind": c["kind"], "pyth": pyth, "p": p, "q": q, "h": hv, "tail": tl, "rho": rh, "k_cut": 250})
        elif c["kind"] == "phase":
            hv, _ = w2.oned_head_exact_f(ph_f, p, kc + 1)
            tl, rh = w2.schur_1d_phase_tail(hv, p)
            work.append({"kind": "phase", "pyth": (), "p": p, "q": [], "h": hv, "tail": tl, "rho": rh, "k_cut": kc})
        else:
            arr = wide_f if c["kind"] == "tig_wide32" else tig_f
            hv, _ = w2.oned_head_exact_f(arr, p, 251)
            tl, rh = w2.schur_1d_tig_tail(hv, p)
            work.append({"kind": c["kind"], "pyth": (), "p": p, "q": [], "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    for p_seed, q_seed in (
        ([0.990, -0.010], [0.0, -1.0]),
        ([0.964, -0.008, 0.0, -0.026, 0.0, 0.002], [0.0, -1.0]),
    ):
        hv, _, _ = w2.bivar_head_exact_f(tcell_f, p_seed, q_seed, 251)
        tl, rh = w2.schur_2x2_smoothed_tail(hv, ct2, st2, se2, p_seed, q_seed)
        work.append({"kind": "tcell", "pyth": PYTH2, "p": p_seed, "q": q_seed, "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    for pyth, rf, (ct, st, se), a0 in (
        (PYTH1, cay1_f, (ct1, st1, se1), 0.960),
        (PYTH2, cay2_f, (ct2, st2, se2), 0.950),
    ):
        p_s, q_s = [a0, -(1.0 - a0)], [0.0, -1.0]
        hv, _, _ = w2.bivar_head_exact_f(rf, p_s, q_s, 251)
        tl, rh = w2.schur_2x2_smoothed_tail(hv, ct, st, se, p_s, q_s)
        work.append({"kind": "tcell_cayley", "pyth": pyth, "p": p_s, "q": q_s, "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    for kind, arr, a0 in (("tig", tig_f, 0.950), ("tig_wide32", wide_f, 0.910)):
        p_s = [a0, -(1.0 - a0)]
        hv, _ = w2.oned_head_exact_f(arr, p_s, 251)
        tl, rh = w2.schur_1d_tig_tail(hv, p_s)
        work.append({"kind": kind, "pyth": (), "p": p_s, "q": [], "h": hv, "tail": tl, "rho": rh, "k_cut": 250})

    cur_lp = solve_lp_exact(base_f + work, 881)
    cur_D = cur_lp["D"]
    print(f"  [SLP start] 881-mode exact LP bound = {cur_lp['bound']:.15f} (D={cur_D:.15f})", flush=True)
    for rd in range(1, rounds + 1):
        w_cur = cur_lp["w"][6:]
        order = sorted(range(len(work)), key=lambda i: -w_cur[i])
        if rd >= 2:
            order = [i for i in order if w_cur[i] > 1e-11]
        for j in order:
            cj = work[j]
            kind = cj["kind"]
            if kind == "phase":
                continue
            if kind in ("tcell_cayley", "tcell"):
                oth = base_f + [p1252.fold_321(work[k]) for k in range(len(work)) if k != j]
                pyth = cj["pyth"]
                if kind == "tcell":
                    rf, (ct, st, se) = tcell_f, (ct2, st2, se2)
                elif pyth == PYTH1:
                    rf, (ct, st, se) = cay1_f, (ct1, st1, se1)
                else:
                    rf, (ct, st, se) = cay2_f, (ct2, st2, se2)
                dp = max(len(cj["p"]) - 1, 80 if w_cur[j] > 0.005 else 66)
                dq = max(len(cj["q"]) - 1, 56 if w_cur[j] > 0.005 else 44)
                res = polish_pq_scaled(rf, ct, st, se, cj["p"], cj["q"], oth, deg_p=dp, deg_q=dq, steps=12)
                res["kind"] = kind
                res["pyth"] = pyth
                res["k_cut"] = 250
            elif kind in ("tig_wide32", "tig"):
                oth = base_f + [p1252.fold_321(work[k]) for k in range(len(work)) if k != j]
                arr = wide_f if kind == "tig_wide32" else tig_f
                dp = max(len(cj["p"]) - 1, 46)
                res = polish_1d_scaled(arr, "tig", cj["p"], oth, deg_p=dp, k_cut=250, steps=12)
                res["kind"] = kind
                res["pyth"] = ()
                res["k_cut"] = 250
            else:
                oth_full = base_f + [work[k] for k in range(len(work)) if k != j]
                dp = max(len(cj["p"]) - 1, 78)
                res = polish_1d_scaled(ph_f, "phase", cj["p"], oth_full, deg_p=dp, k_cut=880, steps=12)
                res["kind"] = "phase"
                res["pyth"] = ()
                res["k_cut"] = 880
            cand = list(work)
            cand[j] = res
            lp_try = solve_lp_exact(base_f + cand, 881)
            if lp_try["D"] > cur_D + 1e-14:
                work[j] = res
                cur_D = lp_try["D"]
                cur_lp = lp_try
        act_n = sum(1 for x in cur_lp["w"][6:] if x > 1e-11)
        print(f"  [SLP round {rd}] 881-mode exact LP bound = {cur_lp['bound']:.15f} (active={act_n})", flush=True)

    active = []
    for i, c in enumerate(work):
        if cur_lp["w"][6 + i] > 1e-6:
            active.append({**c, "w_lp": float(cur_lp["w"][6 + i])})
    return active


def _cert_worker(job):
    idx, spec, back, mk, rdivs, rk_max, use_fine = job
    t0 = time.time()
    head_iv = _G["heads"][idx]
    w_est = spec["w_est"]
    kind = spec["kind"]
    w3.BACKS = (back,) if back is not None else None
    w3.MK_LIST = [mk] if mk is not None else None
    w3.R_DIV = rdivs
    w3.RK_MAX = rk_max
    is_2d = kind in ("tcell_cayley", "tcell")
    w3.EXTRA_POOL = (FINE_J_TC if is_2d else FINE_J_1D) if use_fine else None
    w3.J_POOL_IDX = (-1,) if use_fine else None
    w3.COLLECT = []
    try:
        if is_2d:
            w3.certify_tcell_cayley_min_parts(
                tuple(spec["pyth"]),
                spec["p_ints"],
                spec["q_ints"],
                P_SCALE,
                head_iv,
                w_est=w_est,
                k_cut=int(spec.get("k_cut", 250)),
            )
        else:
            proxy_kind = "tig_wide32" if kind in ("tig_wide32", "tig") else "phase"
            w3.certify_1d_min_parts(
                proxy_kind, spec["p_ints"], P_SCALE, head_iv, k_cut=spec["k_cut"], w_est=w_est
            )
    except AssertionError:
        pass
    cands = []
    for cand in list(w3.COLLECT):
        cand = dict(cand)
        cand["kind"] = kind
        if kind == "tcell":
            cand["cell_params"] = list(PYTH2)
        cands.append(cand)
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


def certify_and_emit(active_slp: list[dict], seed_cert: dict, tables, workers: int, max_shards: int = 230) -> dict:
    cay1_iv, cay2_iv, tcell_iv, wide_iv, tig_iv, phase_ivs_881, base_heads_iv, base_tails_q = tables
    oned_wide = [(0, [(2 * k + 1, wide_iv[k]) for k in range(251)])]
    oned_tig = [(0, [(2 * k + 1, tig_iv[k]) for k in range(251)])]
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
            if kind in ("tcell_cayley", "tcell") and tuple(oc.get("cell_params") or PYTH2) != tuple(ch.get("pyth") or PYTH2):
                continue
            op = [x / P_SCALE for x in oc["p_ints"]]
            oq = [x / P_SCALE for x in oc.get("q_ints", [])]
            if len(op) == len(ch["p"]) and len(oq) == len(ch["q"]):
                if max([abs(a - b) for a, b in zip(op, ch["p"])] + [0.0]) < 1e-15 and max(
                    [abs(a - b) for a, b in zip(oq, ch["q"])] + [0.0]
                ) < 1e-15:
                    matched = oc
                    break
        if matched is not None:
            p_ints = list(matched["p_ints"])
            q_ints = list(matched.get("q_ints", []))
            seed_cands[out_idx] = [matched]
        else:
            p_ints = w3.quantize_poly_l1_safe(ch["p"], P_SCALE)
            if kind in ("tcell_cayley", "tcell"):
                q_ints = [0] + w3.quantize_poly_l1_safe(ch["q"][1:], P_SCALE)
                if len(q_ints) < 2:
                    q_ints = [0, 0]
            else:
                q_ints = []
            seed_cands[out_idx] = []

        P_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in p_ints]
        if kind in ("tcell_cayley", "tcell"):
            pyth = tuple(ch["pyth"]) if ch.get("pyth") else PYTH2
            rows_iv = tcell_iv if kind == "tcell" else (cay1_iv if pyth == PYTH1 else cay2_iv)
            Q_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in q_ints]
            h_iv = w5.bivar_t_exact(251, rows_iv, P_iv, Q_iv, 501, 167)
        elif kind == "phase":
            pyth = None
            oned_ph = [(0, [(2 * k + 1, phase_ivs_881[k]) for k in range(kc + 1)])]
            h_iv = w5.bivar_t_exact(kc + 1, oned_ph, P_iv, [], 2 * kc + 3, 0)
        elif kind == "tig_wide32":
            pyth = None
            h_iv = w5.bivar_t_exact(251, oned_wide, P_iv, [], 503, 0)
        else:
            assert kind == "tig"
            pyth = None
            h_iv = w5.bivar_t_exact(251, oned_tig, P_iv, [], 503, 0)

        w_est = float(ch.get("w_lp", 0.01))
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
        w_est = sp["w_est"]
        kind = sp["kind"]
        is_2d = kind in ("tcell_cayley", "tcell")
        if w_est > 0.20:
            for back in (0.00040, 0.00075, 0.00125, 0.00200, 0.00320):
                for mk in (11, 12, 13, 14):
                    jobs.append((idx, sp, back, mk, (600, 2200, 7500), 13, True))
        elif sp["matched_orig"]:
            jobs.append((idx, sp, None, None, None, 11, False))
        elif kind == "phase":
            for back in (0.0020, 0.0045, 0.0085, 0.0140):
                for mk in (9, 10, 11, 12):
                    jobs.append((idx, sp, back, mk, (8, 25, 80), 12, False))
                    jobs.append((idx, sp, back, mk, (8, 25, 80), 12, True))
        elif w_est > 0.02:
            jobs.append((idx, sp, None, None, None, 12, False))
            for back in (0.0007, 0.0015, 0.0030):
                for mk in (8, 9, 10, 11, 12):
                    jobs.append((idx, sp, back, mk, (200, 800, 2500), 12, True))
        elif len(sp["p_ints"]) > 40:
            jobs.append((idx, sp, None, None, None, 11, False))
            for back in (0.0012, 0.0028, 0.0060, 0.0110):
                for mk in (6, 7, 8, 9, 10):
                    jobs.append((idx, sp, back, mk, (8, 25, 80, 240), 11, False))
                    jobs.append((idx, sp, back, mk, (8, 25, 80, 240), 11, True))
        else:
            jobs.append((idx, sp, None, None, None, 11, False))
            for back in (0.0012, 0.0030):
                jobs.append((idx, sp, back, 10 if is_2d else 9, (120, 500), 11, True))

    print(f"  Running {len(jobs)} TM2 contour certification jobs on {workers} cores...", flush=True)
    all_cands: dict[int, list[dict]] = {i: list(seed_cands[i]) for i in range(len(specs))}
    with mp.get_context("fork").Pool(workers) as pool:
        for idx, cands, _ in pool.imap_unordered(_cert_worker, jobs):
            all_cands[idx] = pareto_front(all_cands[idx] + cands)

    for i, sp in enumerate(specs):
        assert all_cands[i], f"No certified TM2 contour found for channel {i} ({sp['kind']}, lenP={len(sp['p_ints'])})"
        bt = min(all_cands[i], key=lambda c: Fraction(*c["tail_cap"]))
        print(
            f"    ch[{i:2d}] {sp['kind']:12s} w~{sp['w_est']:.6f}: {len(all_cands[i]):2d} Pareto contours, "
            f"min_tail={float(Fraction(*bt['tail_cap'])):.3e} ({w3.count_parts(bt)} shards)",
            flush=True,
        )

    base_f = [p1252.ivs_to_float(h) for h in base_heads_iv]
    head_f = [p1252.ivs_to_float(h) for h in heads]

    def lp_exact_tails(tails_q):
        chans = [{"h": h, "tail": float(t)} for h, t in zip(base_f + head_f, list(base_tails_q) + list(tails_q))]
        res = solve_lp_exact(chans, 881)
        return res["D"], res["w"]

    best_tails = [min(all_cands[i], key=lambda c: Fraction(*c["tail_cap"])) for i in range(len(specs))]
    _, w_ref = lp_exact_tails([Fraction(*c["tail_cap"]) for c in best_tails])
    chosen_pick = None
    fallback_pick = (best_tails, w_ref)
    for lam in (1e-12, 3e-12, 1e-11, 3e-11, 1e-10, 3e-10, 1e-9, 3e-9, 1e-8, 3e-8, 1e-7):
        pick = [
            min(
                all_cands[i],
                key=lambda c: float(w_ref[6 + i]) * float(Fraction(*c["tail_cap"])) + lam * w3.count_parts(c),
            )
            for i in range(len(specs))
        ]
        d_val, wv = lp_exact_tails([Fraction(*c["tail_cap"]) for c in pick])
        active_shards = sum(w3.count_parts(c) for i, c in enumerate(pick) if wv[6 + i] > 1e-12)
        print(f"    lam={lam:.1e}: 1/D={1.0 / d_val:.15f}, active_shards={active_shards}", flush=True)
        if lam == 3e-11:
            fallback_pick = (pick, wv)
        if active_shards <= max_shards and chosen_pick is None:
            chosen_pick = (pick, wv)
    if chosen_pick is None:
        chosen_pick = fallback_pick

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
                if w_ints[i] + dl < 0 or w_ints[big] - dl < 0:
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


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed-cert", type=Path, default=REPO_ROOT / "data/upper-bivar/certificate.json")
    ap.add_argument("--out", type=Path, default=REPO_ROOT / "data/upper-bivar/certificate.json")
    ap.add_argument("--rounds", type=int, default=6)
    ap.add_argument("--workers", type=int, default=max(1, (os.cpu_count() or 8) - 2))
    ap.add_argument("--max-shards", type=int, default=230)
    args = ap.parse_args()

    t0 = time.time()
    seed_cert = json.loads(args.seed_cert.read_text(encoding="utf-8"))
    tables = load_all_tables(REPO_ROOT)
    active = run_multi_family_slp(seed_cert, tables, rounds=args.rounds)
    out_cert = certify_and_emit(active, seed_cert, tables, workers=args.workers, max_shards=args.max_shards)
    args.out.write_text(json.dumps(out_cert, indent=2) + "\n", encoding="utf-8")
    d30 = out_cert["exact_D30"]
    n_shards = sum(w3.count_parts(c) for c in out_cert["certified_new"])
    print(
        f"Wrote {args.out} in {time.time() - t0:.1f}s: exact_D30={d30}, "
        f"10^30/D30={10**30 / d30:.15f}, channels={len(out_cert['certified_new'])}, shards={n_shards}",
        flush=True,
    )


if __name__ == "__main__":
    main()
