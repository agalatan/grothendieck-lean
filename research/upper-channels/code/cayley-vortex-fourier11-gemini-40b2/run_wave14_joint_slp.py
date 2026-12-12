#!/usr/bin/env python3
"""Wave 14 Joint Optimizer & Certifier (Issue #1308 / #1333):
Joint co-optimization & certification of:
  1. 22-bit 4-sine sixth-order quartic disk Cayley cell amplitudes `s_int[4, 160, 160]` (`10 * sum |s_r| <= 2^22`),
  2. 15-bit 3-harmonic WideTiger phase corrections `ph_int[7, 112, 144]` (`|d0| + 2 * sum |h| <= 2^15`),
   3. Dual Pythagorean smoothing angles `(pyth1, pyth2)` at `K_cut = 402` (`403` head modes, odd degrees <= 805),
   4. High-degree bivariate `(p, q)` preprocessors via smooth-tail-gradient Perspective Toeplitz-SLP
      (`l1_cap = 1 - 2e-15`) and 64-degree WideTiger polynomials, in pure 0-base bivariate format
      (`len(w_ints) == len(certified_new)`),
followed by exact 1280-bit/1024-bit interval certification, Lean-kernel TM2 sub-arc contour synthesis,
and deterministic `data/upper-bivar/{cayley_tcell,wide_tiger,certificate}.json` + Lean emission.

Agent-ID: gemini-fc45
"""

from __future__ import annotations

import argparse
from fractions import Fraction
import hashlib
import json
import math
from math import prod
import multiprocessing as mp
from pathlib import Path
import re
import sys
import time
from typing import Any

import os

os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")

import numpy as np
from scipy.optimize import linprog

REPO_ROOT = Path(__file__).resolve().parents[4]
CODE_DIR = REPO_ROOT / "research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2"
sys.path.insert(0, str(REPO_ROOT / "tools"))
sys.path.insert(0, str(CODE_DIR))

import gen_upper_bivar as gub
import gen_upper_cell_data as gucd
import pr1277_joint_map_slp  # installs emit_sub140450_lean_cert stub
import pr1277_emit_joint_cert as p1277
import pr1000_wave2_joint_coopt as w2
import pr1000_wave3_emit_cert as w3
import pr1000_wave5_tighten as w5
import pr1252_slp_coopt as p1252
import pr1257_basis_slp_coopt as p1257
import pr1294_kcut340_slp as p1294

P_SCALE = 10**15
W_SCALE = 10**15
HB_SCALE = 10**15
D22 = 1 << 22
B15 = 1 << 15


def of_rat_lo128(q: Fraction) -> int:
    return (q.numerator << 128) // q.denominator


def of_rat_hi128(q: Fraction) -> int:
    return -((-(q.numerator << 128)) // q.denominator)


def rationalize_angle_cos_sin(theta: float, max_den: int = 400000) -> tuple[int, int, int]:
    """Exact Pythagorean triple `(cn, sn, chyp)` with `cn/chyp ≈ cos(theta)`, `sn/chyp ≈ sin(theta)`."""
    f = Fraction(math.tan(0.5 * theta)).limit_denominator(max_den)
    n, m = int(f.numerator), int(f.denominator)
    cn, sn, chyp = m * m - n * n, 2 * m * n, m * m + n * n
    g = math.gcd(math.gcd(cn, sn), chyp)
    return cn // g, sn // g, chyp // g


def rationalize_pyth(theta: float, eta: float, max_den: int = 400000) -> tuple[int, int, int, int, int, int]:
    cn, sn, chyp = rationalize_angle_cos_sin(theta, max_den=max_den)
    ce, se, ehyp = rationalize_angle_cos_sin(eta, max_den=max_den)
    return (cn, sn, chyp, se, ce, ehyp)


def _bud_2x2_elem(
    pv: np.ndarray,
    qv: np.ndarray,
    c00: float,
    c01sq: float,
    c0001: float,
    c0111: float,
    c11: float,
) -> tuple[np.ndarray, np.ndarray]:
    """Closed-form elementwise 2x2 `smoothedLeafInv` Hardy circle budget over leading axes `(..., n_circ)`.
    Returns `(bud, ok_all)` of shape `pv.shape[:-1]`."""
    r00 = c00 * pv + c01sq * qv
    r01 = c0001 * pv + c0111 * qv
    r11 = c01sq * pv + c11 * qv

    s00 = r00 * r00 + r01 * r01
    s01 = r01 * (r00 + r11)
    s11 = r01 * r01 + r11 * r11

    m00 = 1.0 - s00
    m11 = 1.0 - s11
    det_m = m00 * m11 - s01 * s01
    det_im_sq = det_m.real * det_m.real + det_m.imag * det_m.imag
    inv_det = 1.0 / np.where(det_im_sq > 1e-30, det_m, 1.0 + 0.0j)

    a00 = m11 * inv_det
    a01 = s01 * inv_det
    a11 = m00 * inv_det

    C00 = r00 * a00 + r01 * a01
    C01 = r00 * a01 + r01 * a11
    C11 = r01 * a01 + r11 * a11

    re_a00, re_a01, re_a11 = a00.real, a01.real, a11.real
    cr00, cr01, cr11 = C00.real, C01.real, C11.real
    ci00, ci01, ci11 = C00.imag, C01.imag, C11.imag

    best_den = np.zeros(pv.shape, dtype=np.float64)
    for beta in (0.12, 0.20, 0.30, 0.40, 0.46):
        z00 = re_a00 - beta
        z01 = re_a01
        z11 = re_a11 - beta
        det_z = z00 * z11 - z01 * z01
        ok_z = (det_im_sq > 1e-12) & (z00 > 4e-3) & (det_z > 1.5e-4)
        inv_dz = 1.0 / np.where(ok_z, det_z, 1.0)
        zi00 = z11 * inv_dz
        zi01 = -z01 * inv_dz
        zi11 = z00 * inv_dz

        # K_r = C_r @ Z^{-1} @ C_r (symmetric 2x2)
        w00 = cr00 * zi00 + cr01 * zi01
        w01 = cr00 * zi01 + cr01 * zi11
        w10 = cr01 * zi00 + cr11 * zi01
        w11 = cr01 * zi01 + cr11 * zi11
        kr00 = w00 * cr00 + w01 * cr01
        kr01 = w00 * cr01 + w01 * cr11
        kr11 = w10 * cr01 + w11 * cr11

        # K_i = C_i @ Z^{-1} @ C_i (symmetric 2x2)
        u00 = ci00 * zi00 + ci01 * zi01
        u01 = ci00 * zi01 + ci01 * zi11
        u10 = ci01 * zi00 + ci11 * zi01
        u11 = ci01 * zi01 + ci11 * zi11
        ki00 = u00 * ci00 + u01 * ci01
        ki01 = u00 * ci01 + u01 * ci11
        ki11 = u10 * ci01 + u11 * ci11

        t00 = z00 - kr00
        t01 = z01 - kr01
        t11 = z11 - kr11
        det_t = t00 * t11 - t01 * t01
        ok = ok_z & (t00 > 4e-3) & (det_t > 1.5e-4)
        det_tb = (t00 + beta) * (t11 + beta) - t01 * t01
        s_00 = t00 + kr00 + ki00 + beta
        s_01 = t01 + kr01 + ki01
        s_11 = t11 + kr11 + ki11 + beta
        det_tkki = s_00 * s_11 - s_01 * s_01
        det_all = 16.0 * (beta * beta) * det_im_sq * det_z * det_tb * det_tkki
        best_den = np.maximum(best_den, np.where(ok, det_all, 0.0))

    ok_all = np.all(best_den > 5e-4, axis=-1)
    safe_den = np.where(best_den > 5e-4, best_den, 1.0)
    bud = np.mean(1.0 / safe_den, axis=-1) * 1.003
    return bud, ok_all


def schur_2x2_tail_smooth(
    h_head: np.ndarray,
    ct: float,
    st: float,
    se: float,
    p: list[float],
    q: list[float],
    n_circ: int = 2048,
    rho_max: float = 1.080,
) -> tuple[float, float]:
    """Exact 2x2 `smoothedLeafInv` Schur-Hardy tail evaluator via 24-step bisection +
    22-step golden-section search."""
    m00 = ct * ct + se * st * st
    m01 = ct * st * (1.0 - se)
    m11 = st * st + se * ct * ct
    c00, c01sq, c0001, c0111, c11 = m00 * m00, m01 * m01, m00 * m01, m01 * m11, m11 * m11
    th = 2.0 * np.pi * np.arange(n_circ) / n_circ
    ei = np.exp(1j * th)
    k_cut = len(h_head) - 1
    k_idx = np.arange(k_cut + 1, dtype=np.float64)
    h_sq = h_head * h_head
    p_rev = np.array(list(reversed(p)), dtype=np.float64)
    q_rev = np.array(list(reversed(q)), dtype=np.float64)

    def eval_pq(cs_rev: np.ndarray, z: np.ndarray) -> np.ndarray:
        if len(cs_rev) == 0:
            return np.zeros_like(z)
        return np.polyval(cs_rev, z * z) * z

    def is_feas(rho: float) -> bool:
        zr = (rho + 6e-4) * ei
        pvr, qvr = eval_pq(p_rev, zr), eval_pq(q_rev, zr)
        ra = (c00 * pvr + c01sq * qvr).real
        rb = (c0001 * pvr + c0111 * qvr).real
        rc = (c01sq * pvr + c11 * qvr).real
        if np.any(1.0 - ra <= 4e-4) or np.any((1.0 - ra) * (1.0 - rc) - rb * rb <= 4e-4):
            return False
        if np.any(1.0 + ra <= 4e-4) or np.any((1.0 + ra) * (1.0 + rc) - rb * rb <= 4e-4):
            return False
        _, ok = _bud_2x2_elem(eval_pq(p_rev, rho * ei), eval_pq(q_rev, rho * ei), c00, c01sq, c0001, c0111, c11)
        return bool(ok)

    if not is_feas(1.010):
        return 1e9, 1.0
    lo, hi = 1.010, rho_max
    if is_feas(hi):
        rho_hi = hi
    else:
        for _ in range(24):
            mid = 0.5 * (lo + hi)
            if is_feas(mid):
                lo = mid
            else:
                hi = mid
        rho_hi = lo

    def eval_at(rf: float) -> float:
        z = rf * ei
        pv, qv = eval_pq(p_rev, z), eval_pq(q_rev, z)
        bud_arr, ok = _bud_2x2_elem(pv, qv, c00, c01sq, c0001, c0111, c11)
        if not bool(ok):
            return 1e9
        bud = float(bud_arr)
        ef = float(np.sum(h_sq * ((rf * rf) ** (2.0 * k_idx + 1.0)))) * 0.999999
        rem = max(bud - ef, 1e-22)
        return math.sqrt(rem / ((rf ** (4 * k_cut + 6)) * (1.0 - rf**-4)))

    a = max(1.010, rho_hi - 0.008)
    b = rho_hi
    phi = 0.5 * (math.sqrt(5.0) - 1.0)
    x1 = b - phi * (b - a)
    x2 = a + phi * (b - a)
    f1, f2 = eval_at(x1), eval_at(x2)
    for _ in range(22):
        if f1 < f2:
            b, x2, f2 = x2, x1, f1
            x1 = b - phi * (b - a)
            f1 = eval_at(x1)
        else:
            a, x1, f1 = x1, x2, f2
            x2 = a + phi * (b - a)
            f2 = eval_at(x2)
    best_rho = x1 if f1 <= f2 else x2
    best_tail = min(f1, f2)
    f_hi = eval_at(rho_hi)
    if f_hi < best_tail:
        best_tail, best_rho = f_hi, rho_hi
    return best_tail, best_rho


def grad_tail_envelope_2x2(
    h_cur: np.ndarray,
    J_head: np.ndarray,
    rf: float,
    tl_cur: float,
    ct: float,
    st: float,
    se: float,
    p: list[float],
    q: list[float],
    n_circ: int = 1024,
) -> np.ndarray:
    """Vectorized Envelope-Theorem gradient `∂(tl)/∂(p, q)` at `rf = best_rho` (~1 ms for 150 vars!)."""
    Mp, Mq = len(p), len(q)
    n_u = Mp + Mq
    if tl_cur <= 1e-15 or tl_cur >= 0.05 or rf <= 1.001:
        return np.zeros(n_u, dtype=np.float64)
    m00 = ct * ct + se * st * st
    m01 = ct * st * (1.0 - se)
    m11 = st * st + se * ct * ct
    c00, c01sq, c0001, c0111, c11 = m00 * m00, m01 * m01, m00 * m01, m01 * m11, m11 * m11
    th = 2.0 * np.pi * np.arange(n_circ) / n_circ
    z = rf * np.exp(1j * th)  # (n_circ,)
    p_rev = np.array(list(reversed(p)), dtype=np.float64)
    q_rev = np.array(list(reversed(q)), dtype=np.float64)
    pv0 = np.polyval(p_rev, z * z) * z
    qv0 = np.polyval(q_rev, z * z) * z if len(q_rev) else np.zeros_like(z)

    max_m = max(Mp, Mq)
    odd_exps = (2 * np.arange(max_m) + 1)[:, None]
    z_odd = z[None, :] ** odd_exps  # (max_m, n_circ)

    eps_fd = 1e-5
    # Stack +eps and -eps perturbations for p_0..p_{Mp-1} and q_1..q_{Mq-1}:
    n_act = Mp + (Mq - 1)
    pv_all = np.broadcast_to(pv0, (2 * n_act, n_circ)).copy()
    qv_all = np.broadcast_to(qv0, (2 * n_act, n_circ)).copy()
    pv_all[:Mp] += eps_fd * z_odd[:Mp]
    pv_all[Mp : 2 * Mp] -= eps_fd * z_odd[:Mp]
    if Mq > 1:
        base_q = 2 * Mp
        n_q = Mq - 1
        qv_all[base_q : base_q + n_q] += eps_fd * z_odd[1:Mq]
        qv_all[base_q + n_q : base_q + 2 * n_q] -= eps_fd * z_odd[1:Mq]

    buds, oks = _bud_2x2_elem(pv_all, qv_all, c00, c01sq, c0001, c0111, c11)
    g_bud = np.zeros(n_u, dtype=np.float64)
    ok_p = oks[:Mp] & oks[Mp : 2 * Mp]
    g_bud[:Mp] = np.where(ok_p, (buds[:Mp] - buds[Mp : 2 * Mp]) / (2.0 * eps_fd), 0.0)
    if Mq > 1:
        base_q = 2 * Mp
        n_q = Mq - 1
        ok_q = oks[base_q : base_q + n_q] & oks[base_q + n_q : base_q + 2 * n_q]
        g_bud[Mp + 1 :] = np.where(
            ok_q, (buds[base_q : base_q + n_q] - buds[base_q + n_q : base_q + 2 * n_q]) / (2.0 * eps_fd), 0.0
        )

    k_cut = len(h_cur) - 1
    k_idx = np.arange(k_cut + 1, dtype=np.float64)
    w_ef = 2.0 * 0.999999 * h_cur * ((rf * rf) ** (2.0 * k_idx + 1.0))
    g_ef = w_ef @ J_head[: k_cut + 1, :]
    denom = 2.0 * tl_cur * (rf ** (4 * k_cut + 6)) * (1.0 - rf**-4)
    return (g_bud - g_ef) / denom


def polish_pq_tailgrad(
    rows_tbl: dict[int, dict[int, float]],
    ct: float,
    st: float,
    se: float,
    p_init: list[float],
    q_init: list[float],
    other_chs: list[dict[str, Any]],
    k_cut: int = 340,
    deg_p: int = 84,
    deg_q: int = 62,
    steps: int = 16,
    l1_cap: float = 1.0 - 2e-15,
    sparsify_tol: float = 1e-12,
) -> dict[str, Any]:
    """Tail-gradient-aware Perspective Toeplitz-SLP on bivariate `(p, q)`."""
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
    S_NL = p1257.S_NL
    h_cur, _, _ = w2.bivar_head_exact_f(rows_tbl, p, q, k_out)
    tl_cur, rho_cur = schur_2x2_tail_smooth(h_cur, ct, st, se, p, q)
    lp0 = p1257.solve_lp_exact(other_chs + [{"h": h_cur, "tail": tl_cur}], k_lp)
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

        # Vectorized Envelope-Theorem tail gradient wrt (p, q) (~1 ms!)
        gtl = grad_tail_envelope_2x2(h_cur, J, rho_cur, tl_cur, ct, st, se, p, q)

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
        c_lp[idx_u : idx_u + n_u] = -(J[0, :] - gtl)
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
            options=p1257.HIGHS_OPTS,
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
            tlt, rhot = schur_2x2_tail_smooth(ht, ct, st, se, pn, qn)
            if not (tlt < 0.05):
                continue
            lpt = p1257.solve_lp_exact(other_chs + [{"h": ht, "tail": tlt}], k_lp)
            if lpt["D"] > best_D + 1e-15:
                best_D = lpt["D"]
                p, q, h_cur, tl_cur, rho_cur = pn, qn, ht, tlt, rhot
                dual_h = lpt["dual_h"]
                ok_step = True
                if frac == 1.0:
                    delta = min(delta * 1.25, 0.03)
                break
        if not ok_step:
            delta *= 0.45
            if delta < 1e-7:
                break

    p_tr = list(p)
    q_tr = list(q)
    while len(p_tr) > 1 and abs(p_tr[-1]) < sparsify_tol:
        p_tr.pop()
    while len(q_tr) > 2 and abs(q_tr[-1]) < sparsify_tol:
        q_tr.pop()
    hs, _, _ = w2.bivar_head_exact_f(rows_tbl, p_tr, q_tr, k_out)
    tls, rhos = schur_2x2_tail_smooth(hs, ct, st, se, p_tr, q_tr)
    if tls < 0.05 and p1257.solve_lp_exact(other_chs + [{"h": hs, "tail": tls}], k_lp)["D"] >= best_D - 1e-15:
        return {"h": hs, "tail": tls, "rho": rhos, "p": p_tr, "q": q_tr}
    return {"h": h_cur, "tail": tl_cur, "rho": rho_cur, "p": p, "q": q}


class ExactSine4AdjointK:
    """Exact differentiable + integer-exact 22-bit 4-sine Cayley evaluator at `K_cut = k_max`."""

    def __init__(self, u_arr: list[int], k_max: int = 340):
        self.u_arr = list(u_arr)
        self.k_max = k_max
        self.n_bins = len(u_arr) - 1
        self.L_orth, self.sqrt_rf = p1294.exact_lag_orth_from_dyad256_k(self.u_arr, 18, k_max)
        self.sm36 = p1294.SmoothMapEngineK(m_modes=36, m_min=-17, k_max=k_max)
        self.n_th = 64
        th = 2.0 * np.pi * np.arange(self.n_th) / float(self.n_th)
        self.sin_r = np.array([np.sin((r + 1) * th) for r in range(4)], dtype=np.float64)  # (4, 64)
        self.fft_v_idx = (np.arange(33) - 16) % self.n_th

    def expand_sine4(self, s_int: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        """s_int: shape (4, 160, 160), integer at scale 2^22 (`10 * sum |s| <= 2^22`)."""
        s_norm = s_int.astype(np.float64) / float(D22)
        th_grid = 10.0 * np.tensordot(s_norm, self.sin_r, axes=([0], [0]))  # (160, 160, 64)
        t2 = th_grid * th_grid
        K_th = (1.0 - 2.0 * t2 + 0.4 * (t2 * t2)) + 1j * (2.0 * th_grid - 1.2 * (th_grid * t2))
        fft_k = np.fft.fft(K_th, axis=2) / float(self.n_th)
        C33 = np.transpose(fft_k[:, :, self.fft_v_idx].real, (2, 0, 1))  # purely real!
        return C33, th_grid

    def ov_from_C33(self, C33: np.ndarray) -> list[np.ndarray]:
        ov_list: list[np.ndarray] = []
        for idx_m in range(36):
            ms = idx_m - 17
            a, b = abs(ms), abs(1 - ms)
            nr = self.k_max - (a + b - 1) // 2
            if 2 <= idx_m <= 34:
                orth_ov = (self.L_orth[a, : nr + 1, :] @ C33[idx_m - 2]) @ self.L_orth[b, : nr + 1, :].T
                scale = self.sqrt_rf[a, : nr + 1, None] * self.sqrt_rf[b, None, : nr + 1]
                ov_list.append((orth_ov * scale).astype(np.complex128))
            else:
                ov_list.append(np.zeros((nr + 1, nr + 1), dtype=np.complex128))
        return ov_list

    def eval_ov_and_grad_s(
        self,
        s_int: np.ndarray,
        B1: list[np.ndarray],
        B2: list[np.ndarray],
        row_weights: dict[int, dict[int, float]] | None = None,
    ) -> tuple[dict[int, dict[int, float]], list[np.ndarray], np.ndarray | None]:
        C33, th_grid = self.expand_sine4(s_int)
        ov = self.ov_from_C33(C33)
        rows, grad_ov = self.sm36.eval_rows_and_grad_ov(ov, B1, B2, row_weights=row_weights)
        if grad_ov is None:
            return rows, ov, None
        grad_C33 = np.zeros((33, self.n_bins, self.n_bins), dtype=np.float64)
        for v in range(33):
            idx_m = v + 2
            ms = idx_m - 17
            a, b = abs(ms), abs(1 - ms)
            nr = self.k_max - (a + b - 1) // 2
            scale = self.sqrt_rf[a, : nr + 1, None] * self.sqrt_rf[b, None, : nr + 1]
            g_orth = grad_ov[idx_m].real * scale
            grad_C33[v] = (self.L_orth[a, : nr + 1, :].T @ g_orth) @ self.L_orth[b, : nr + 1, :]
        pad_G = np.zeros((self.n_bins, self.n_bins, self.n_th), dtype=np.complex128)
        pad_G[:, :, self.fft_v_idx] = np.transpose(grad_C33, (1, 2, 0))
        G_th = np.fft.ifft(pad_G, axis=2)  # (160, 160, 64)
        t2 = th_grid * th_grid
        dK_re = -4.0 * th_grid + 1.6 * (th_grid * t2)
        dK_im = 2.0 - 3.6 * t2
        grad_th = G_th.real * dK_re + G_th.imag * dK_im
        grad_s = 10.0 * np.tensordot(self.sin_r, grad_th, axes=([1], [2])) / float(D22)  # (4, 160, 160)
        return rows, ov, grad_s


def load_wide_tiger_base64(wt_path: Path | None = None) -> dict[str, Any]:
    """Load the 64-mode SOS base `(u1, u2, cre, cim, qre, qim)` from `wide_tiger.json` or `WideTigerData.lean`."""
    p = (wt_path if wt_path is not None else (REPO_ROOT / "data/upper-bivar/wide_tiger.json")).resolve()
    if p.suffix == ".json":
        spec = json.loads(p.read_text(encoding="utf-8"))
        u1 = [int(x) for x in spec["u1"]]
        u2 = [int(x) for x in spec["u2"]]
        n1, n2 = len(u1) - 1, len(u2) - 1
        n_modes = int(spec["n_modes"])
        m_center = int(spec["m_center"])
        a_max = int(spec["a_max"])
        cre_flat, cim_flat, qre_flat, qim_flat = gucd.unpack_base_sos_b85(
            spec["base_sos_b85"], n_modes, n1, n2
        )
    else:
        txt = p.read_text(encoding="utf-8")
        u1 = [int(x) for x in re.findall(r"\d+", re.search(r"def wideTigU1\s*:\s*Array Nat\s*:=\s*#\[(.*?)\]", txt, re.S).group(1))]
        u2 = [int(x) for x in re.findall(r"\d+", re.search(r"def wideTigU2\s*:\s*Array Nat\s*:=\s*#\[(.*?)\]", txt, re.S).group(1))]
        n1, n2 = len(u1) - 1, len(u2) - 1
        n_modes = int(re.search(r"def wideTigNModes\s*:\s*Nat\s*:=\s*(\d+)", txt).group(1))
        m_mc = re.search(r"def wideTigMCenter\s*:\s*Nat\s*:=\s*(\d+)", txt)
        m_am = re.search(r"def wideTigAMax\s*:\s*Nat\s*:=\s*(\d+)", txt)
        m_center = int(m_mc.group(1)) if m_mc is not None else 31
        a_max = int(m_am.group(1)) if m_am is not None else 33
        exp_sz = n_modes * n1 * n2
        m_cre = re.search(r"def wideTigCreStrs\s*:\s*List String\s*:=\s*\[(.*?)\n\]", txt, re.S)
        m_cim = re.search(r"def wideTigCimStrs\s*:\s*List String\s*:=\s*\[(.*?)\n\]", txt, re.S)
        m_qre = re.search(r"def wideTigQreStrs\s*:\s*List String\s*:=\s*\[(.*?)\n\]", txt, re.S)
        m_qim = re.search(r"def wideTigQimStrs\s*:\s*List String\s*:=\s*\[(.*?)\n\]", txt, re.S)
        assert m_cre is not None and m_cim is not None and m_qre is not None and m_qim is not None
        cre_flat = gucd.decode_rle32(exp_sz, re.findall(r'"([^"]*)"', m_cre.group(1)))
        cim_flat = gucd.decode_rle32(exp_sz, re.findall(r'"([^"]*)"', m_cim.group(1)))
        qre_flat = gucd.decode_rle32(exp_sz, re.findall(r'"([^"]*)"', m_qre.group(1)))
        qim_flat = gucd.decode_rle32(exp_sz, re.findall(r'"([^"]*)"', m_qim.group(1)))
    assert n_modes == 64 and n1 == 112 and n2 == 144
    n_cells = n1 * n2
    cre_2d = [cre_flat[m * n_cells : (m + 1) * n_cells] for m in range(64)]
    cim_2d = [cim_flat[m * n_cells : (m + 1) * n_cells] for m in range(64)]
    return {
        "u1": u1,
        "u2": u2,
        "n_modes": n_modes,
        "m_center": m_center,
        "a_max": a_max,
        "cre": cre_2d,
        "cim": cim_2d,
        "cre_flat": cre_flat,
        "cim_flat": cim_flat,
        "qre_flat": qre_flat,
        "qim_flat": qim_flat,
    }


EXACT_TABLES_CACHE_VERSION = "wave14-exact-tables-v1"


def compute_exact_tables_cache_key(
    edges: list[int],
    s_int: np.ndarray,
    wt_base: dict[str, Any],
    ph_int: np.ndarray,
    kc: int,
    used_pyths: list[tuple[int, ...]],
) -> str:
    """SHA-256 cache key over all evaluated grids, edges, SOS base, smoothing params, and evaluator version."""
    h = hashlib.sha256()
    meta = {
        "evaluator_version": EXACT_TABLES_CACHE_VERSION,
        "k_cut_cayley": int(kc),
        "used_pyths": [[int(x) for x in p] for p in used_pyths],
        "edges": [int(x) for x in edges],
        "wt_u1": [int(x) for x in wt_base["u1"]],
        "wt_u2": [int(x) for x in wt_base["u2"]],
        "wt_n_modes": int(wt_base["n_modes"]),
        "wt_m_center": int(wt_base["m_center"]),
        "wt_a_max": int(wt_base["a_max"]),
    }
    h.update(json.dumps(meta, sort_keys=True, separators=(",", ":")).encode("utf-8"))
    h.update(b"\x00s_int\x00")
    h.update(np.ascontiguousarray(s_int, dtype="<i8").tobytes())
    h.update(b"\x00ph_int\x00")
    h.update(np.ascontiguousarray(ph_int, dtype="<i8").tobytes())
    for key in ("cre_flat", "cim_flat", "qre_flat", "qim_flat"):
        h.update(f"\x00{key}\x00".encode("utf-8"))
        h.update(np.asarray(wt_base[key], dtype="<i8").tobytes())
    return h.hexdigest()


def load_or_compute_exact_tables(
    out_dir: Path,
    edges: list[int],
    s_int: np.ndarray,
    wt_src: Path,
    wt_base: dict[str, Any],
    ph_int: np.ndarray,
    kc: int,
    used_pyths: list[tuple[int, ...]],
    workers: int,
    compute_cayley_fn: Any = None,
    compute_wide_fn: Any = None,
) -> tuple[list[Any], list[tuple[int, int]], list[list[tuple[int, int]]], bool]:
    """Load persisted exact overlap tables only when the full input-content SHA-256 key matches."""
    cache_key = compute_exact_tables_cache_key(edges, s_int, wt_base, ph_int, kc, used_pyths)
    tables_cache = out_dir / f"exact_tables_k{kc}_{len(used_pyths)}.json"
    if tables_cache.is_file():
        cached_t = json.loads(tables_cache.read_text(encoding="utf-8"))
        if (
            cached_t.get("evaluator_version") == EXACT_TABLES_CACHE_VERSION
            and cached_t.get("cache_key") == cache_key
            and [tuple(p) for p in cached_t.get("used_pyths", [])] == list(used_pyths)
        ):
            print(f"  [cache] Loaded exact 1280-bit/1024-bit tables from {tables_cache}", flush=True)
            cay_ivs = [
                [(int(d2), [(int(d1), (int(lo), int(hi))) for d1, (lo, hi) in ents]) for d2, ents in tbl]
                for tbl in cached_t["cay_ivs"]
            ]
            wide_iv = [(int(lo), int(hi)) for lo, hi in cached_t["wide_iv"]]
            wide_shards = [
                [(int(lo), int(hi)) for lo, hi in sh] for sh in cached_t["wide_shards"]
            ]
            return cay_ivs, wide_iv, wide_shards, True

    if compute_cayley_fn is None:
        cre88 = compute_exact_sine4_cre88(s_int)
        cay_ivs = compute_exact_cayley_rows(edges, cre88, used_pyths, k_max=kc, workers=workers)
    else:
        cay_ivs = compute_cayley_fn(edges, s_int, used_pyths, kc, workers)
    if compute_wide_fn is None:
        wide_iv, wide_shards = compute_exact_wide78_mu_and_shards(wt_src, ph_int, workers=workers)
    else:
        wide_iv, wide_shards = compute_wide_fn(wt_src, ph_int, workers)
    tables_cache.write_text(
        json.dumps(
            {
                "evaluator_version": EXACT_TABLES_CACHE_VERSION,
                "cache_key": cache_key,
                "used_pyths": [list(p) for p in used_pyths],
                "cay_ivs": cay_ivs,
                "wide_iv": wide_iv,
                "wide_shards": wide_shards,
            }
        ),
        encoding="utf-8",
    )
    return cay_ivs, wide_iv, wide_shards, False


def build_evaluated_cell_specs(
    cay_spec: dict[str, Any],
    edges: list[int],
    s_int: np.ndarray,
    wt_spec: dict[str, Any],
    wt_base: dict[str, Any],
    wt_src: Path,
    wt_json_path: Path,
    ph_int: np.ndarray,
) -> tuple[dict[str, Any], dict[str, Any]]:
    """Build cayley_tcell.json and wide_tiger.json payloads matching the exact evaluated inputs."""
    new_cay_spec = dict(cay_spec)
    new_cay_spec["u"] = [int(x) for x in edges]
    new_cay_spec["sine4_rle32"] = gucd.encode_rle32(encode_cumsum_deltas(s_int).tolist(), chunk_tokens=15)

    new_wt_spec = dict(wt_spec)
    new_wt_spec["n_modes"] = int(wt_base["n_modes"])
    new_wt_spec["m_center"] = int(wt_base["m_center"])
    new_wt_spec["a_max"] = int(wt_base["a_max"])
    new_wt_spec["u1"] = [int(x) for x in wt_base["u1"]]
    new_wt_spec["u2"] = [int(x) for x in wt_base["u2"]]
    if wt_src.resolve() != wt_json_path.resolve():
        n1 = len(new_wt_spec["u1"]) - 1
        n2 = len(new_wt_spec["u2"]) - 1
        new_wt_spec["base_sos_format"] = "delta2d_zigzag_varint_xz_b85_v1"
        new_wt_spec["base_sos_b85"] = gucd.pack_base_sos_b85(
            (wt_base["cre_flat"], wt_base["cim_flat"], wt_base["qre_flat"], wt_base["qim_flat"]),
            new_wt_spec["n_modes"],
            n1,
            n2,
        )
    new_wt_spec["phase15_rle32"] = gucd.encode_rle32(encode_cumsum_deltas(ph_int).tolist(), chunk_tokens=15)
    return new_cay_spec, new_wt_spec


class ExactWidePhaseAdjoint:
    """Exact differentiable + integer-exact 15-bit 3-harmonic phase evaluator on 82-mode WideTiger."""

    def __init__(self, wt_lean_path: Path | None = None, k_max: int = 250):
        self.wt = load_wide_tiger_base64(wt_lean_path)
        self.u1, self.u2 = self.wt["u1"], self.wt["u2"]
        self.n1, self.n2 = 112, 144
        self.k_max = k_max
        self.a_max = 41
        self.L1, self.srf1 = p1294.exact_lag_orth_from_dyad256_k(self.u1, self.a_max, k_max)
        self.L2, self.srf2 = p1294.exact_lag_orth_from_dyad256_k(self.u2, self.a_max, k_max)
        # Note: `exact_lag_orth_from_dyad256_k` already divides by sqrt_rf so L_orth @ C @ L_orth^T
        # has exact unit Laguerre normalization: |ov|^2 / (rf_a * rf_b) == |orth_ov|^2!
        self.n_th = 128
        th = 2.0 * np.pi * np.arange(self.n_th) / float(self.n_th)
        self.cos_r = np.array([np.cos((r + 1) * th) for r in range(3)], dtype=np.float64)
        self.sin_r = np.array([np.sin((r + 1) * th) for r in range(3)], dtype=np.float64)
        self.fft_82_idx = (np.arange(82) - 40) % self.n_th

        cre = np.array(self.wt["cre"], dtype=np.float64).reshape(64, self.n1, self.n2) / float(1 << 24)
        cim = np.array(self.wt["cim"], dtype=np.float64).reshape(64, self.n1, self.n2) / float(1 << 24)
        z64 = (cre + 1j * cim) / 256.0  # scale 2^32!
        pad64 = np.zeros((self.n1, self.n2, self.n_th), dtype=np.complex128)
        idx64 = (np.arange(64) - 31) % self.n_th
        pad64[:, :, idx64] = np.transpose(z64, (1, 2, 0))
        self.F_base = np.fft.ifft(pad64, axis=2) * float(self.n_th)  # exact sum_{m=0}^{63} z64[m] e^{i(m-31)th}

    def eval_mu_and_grad_ph(
        self,
        ph_int: np.ndarray,
        mu_weights: np.ndarray | None = None,
    ) -> tuple[np.ndarray, np.ndarray | None]:
        """ph_int: shape (7, 112, 144), integer at scale 2^15."""
        ph_f = ph_int.astype(np.float64) / float(B15)
        th_grid = (
            ph_f[0][:, :, None]
            + 2.0 * np.tensordot(ph_f[1::2], self.cos_r, axes=([0], [0]))
            - 2.0 * np.tensordot(ph_f[2::2], self.sin_r, axes=([0], [0]))
        )
        t2 = th_grid * th_grid
        M_th = (1.0 - 0.5 * t2) * (1.0 + 1j * th_grid)
        F_tot = M_th * self.F_base
        fft_f = np.fft.fft(F_tot, axis=2) / float(self.n_th)
        C82 = np.transpose(fft_f[:, :, self.fft_82_idx], (2, 0, 1))  # (82, 112, 144)

        mu = np.zeros(self.k_max + 1, dtype=np.float64)
        grad_C82 = np.zeros_like(C82) if mu_weights is not None else None

        for idx_m in range(82):
            ms = idx_m - 40
            sgn = 1.0 if (ms % 2 == 0) else -1.0
            a, b = abs(ms), abs(1 - ms)
            k0 = (a + b - 1) // 2
            nr = self.k_max - k0
            L1a = self.L1[a, : nr + 1, :]
            L2b = self.L2[b, : nr + 1, :]
            O_m = (L1a @ C82[idx_m]) @ L2b.T  # (nr+1, nr+1) complex128
            sq = O_m.real * O_m.real + O_m.imag * O_m.imag
            W_O = np.zeros_like(O_m) if grad_C82 is not None else None
            for d_sum in range(nr + 1):
                kk = k0 + d_sum
                # Anti-diagonal sum n1 + n2 = d_sum
                n1_idx = np.arange(d_sum + 1)
                n2_idx = d_sum - n1_idx
                mu[kk] += sgn * float(np.sum(sq[n1_idx, n2_idx]))
                if W_O is not None and mu_weights is not None and mu_weights[kk] != 0.0:
                    W_O[n1_idx, n2_idx] += (2.0 * sgn * mu_weights[kk]) * O_m[n1_idx, n2_idx]
            if grad_C82 is not None and W_O is not None:
                grad_C82[idx_m] = (L1a.T @ W_O) @ L2b

        if grad_C82 is None:
            return mu, None
        pad_G = np.zeros((self.n1, self.n2, self.n_th), dtype=np.complex128)
        pad_G[:, :, self.fft_82_idx] = np.transpose(grad_C82, (1, 2, 0))
        G_F = np.fft.ifft(pad_G, axis=2)  # d(obj) / d(F_tot)
        # F_tot = M_th * F_base => d(Re <G_F, dF_tot>) => G_M = G_F * conj(F_base)?
        # Wait: Re(conj(G_F) * dF_tot) vs G_F.real * dF_re + G_F.imag * dF_im = Re(conj(G_F) * dF_tot)!
        # Let's check: in pad_G -> ifft(pad_G):
        # sum_m Re(conj(grad_C82[m]) * dC82[m]) = (1/N) sum_t Re(conj(sum_m grad_C82[m] e^{i m th_t}) * dF_tot[t])
        # Note numpy ifft(X)[t] = (1/N) sum_k X[k] e^{+i k th_t}!
        # So G_F[t] = ifft(pad_G)[t] ALREADY HAS +i k th_t, hence Re(conj(G_F[t]) * dF_tot[t]) =
        # G_F.real * dF_re + G_F.imag * dF_im!
        # With dF_tot = F_base * dM: Re(conj(G_F) * F_base * dM) = Re(conj(G_F * conj(F_base)) * dM)!
        G_M = G_F * np.conj(self.F_base)
        dM_re = -th_grid
        dM_im = 1.0 - 1.5 * t2
        grad_th = G_M.real * dM_re + G_M.imag * dM_im
        grad_ph = np.zeros((7, self.n1, self.n2), dtype=np.float64)
        grad_ph[0] = np.sum(grad_th, axis=2) / float(B15)
        for r in range(3):
            grad_ph[1 + 2 * r] = 2.0 * np.sum(grad_th * self.cos_r[r][None, None, :], axis=2) / float(B15)
            grad_ph[2 + 2 * r] = -2.0 * np.sum(grad_th * self.sin_r[r][None, None, :], axis=2) / float(B15)
        return mu, grad_ph


def step_l1_box_int(cur: np.ndarray, grad: np.ndarray, weights: list[int], cap: int, step: int) -> np.ndarray:
    """Exact cellwise integer trust-region LP step:
    maximize `sum_r grad[r] * x[r]` subject to `|x[r] - cur[r]| <= step` and `sum_r weights[r] * |x[r]| <= cap`."""
    d = cur.shape[0]
    flat_c = cur.reshape(d, -1).copy()
    flat_g = grad.reshape(d, -1)
    n = flat_c.shape[1]
    w = np.array(weights, dtype=np.int64)[:, None]  # (d, 1)

    # Unconstrained box optimum in [-step, +step]
    prop = flat_c + np.where(flat_g > 0.0, step, np.where(flat_g < 0.0, -step, 0))
    max_coord = cap // w
    prop = np.clip(prop, -max_coord, max_coord)

    # Pull back any cell exceeding sum_r w_r |x_r| <= cap in increasing order of |grad_r| / w_r
    for _ in range(d + 2):
        l1 = np.sum(w * np.abs(prop), axis=0)
        over = l1 - cap
        mask = over > 0
        if not np.any(mask):
            break
        idx = np.where(mask)[0]
        p_sub = prop[:, idx]
        g_sub = flat_g[:, idx]
        # Marginal objective loss per unit of |x_r| reduction:
        # reducing |x_r| by 1 changes x_r by -sign(x_r), changing objective by -sign(x_r)*g_r,
        # so loss per unit of w_r*|x_r| reduction is sign(x_r)*g_r / w_r (negative if sign(x_r)*g_r < 0!).
        sgn_x = np.sign(p_sub)
        cost = np.where(p_sub != 0, (sgn_x * g_sub) / w.astype(np.float64), np.inf)
        best_r = np.argmin(cost, axis=0)
        cols = np.arange(len(idx))
        wr = w[best_r, 0]
        cur_abs = np.abs(p_sub[best_r, cols])
        need_units = (over[idx] + wr - 1) // wr
        dec = np.minimum(cur_abs, np.maximum(1, need_units))
        p_sub[best_r, cols] -= sgn_x[best_r, cols] * dec
        prop[:, idx] = p_sub

    assert int(np.max(np.sum(w * np.abs(prop), axis=0))) <= cap
    return prop.reshape(cur.shape)


def write_cumsum_txt(txt_path: Path, arr: np.ndarray) -> None:
    d, n1, n2 = arr.shape
    lines: list[str] = []
    for b in range(d):
        prev_row = np.zeros(n2, dtype=np.int64)
        for i in range(n1):
            row = arr[b, i, :]
            col_diff = row - prev_row
            prev_row = row
            delta = np.empty(n2, dtype=np.int64)
            delta[0] = col_diff[0]
            delta[1:] = col_diff[1:] - col_diff[:-1]
            lines.append(" ".join(str(int(x)) for x in delta))
    txt_path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def parse_cumsum_txt(txt_path: Path, n_blocks: int, n1: int, n2: int) -> np.ndarray:
    lines = txt_path.read_text(encoding="utf-8").splitlines()
    assert len(lines) == n_blocks * n1
    out = np.zeros((n_blocks, n1, n2), dtype=np.int64)
    for b in range(n_blocks):
        col = np.zeros(n2, dtype=np.int64)
        for i in range(n1):
            delta = np.array([int(x) for x in lines[b * n1 + i].split()], dtype=np.int64)
            assert len(delta) == n2
            col = col + np.cumsum(delta)
            out[b, i, :] = col
    return out


def encode_cumsum_deltas(arr: np.ndarray) -> np.ndarray:
    """Inverse of `decodeCumsumBlocks`: returns flat int64 mixed first differences."""
    n_blocks, n1, n2 = arr.shape
    deltas = np.zeros_like(arr)
    for b in range(n_blocks):
        a = arr[b]
        rd = np.empty_like(a)
        rd[0] = a[0]
        rd[1:] = a[1:] - a[:-1]
        cd = np.empty_like(rd)
        cd[:, 0] = rd[:, 0]
        cd[:, 1:] = rd[:, 1:] - rd[:, :-1]
        # Verify exact round-trip!
        rec = np.cumsum(np.cumsum(cd, axis=1), axis=0)
        assert np.array_equal(rec, a), "cumsum round-trip failed"
        deltas[b] = cd
    return deltas.reshape(-1)


def emit_sine4_cayley_lean(edges: list[int], s_int: np.ndarray) -> str:
    lut = p1277.build_bin_lut_256(edges)
    flat_d = encode_cumsum_deltas(s_int)
    rle_strs = p1277.encode_wide_table32_rle(flat_d, chunk_tokens=15)
    # Round-trip decode check!
    dec = gub._decode_rle_wide32(len(flat_d), "\n".join(f'"{s}"' for s in rle_strs))
    assert dec == flat_d.tolist(), "RLE32 sine4 round-trip failed"

    def fmt_str_chunks(
        name: str, chunk_prefix: str, strs: list[str], chunk: int = 64
    ) -> list[str]:
        out: list[str] = []
        cnames: list[str] = []
        for ci in range(0, len(strs), chunk):
            cn = f"{chunk_prefix}_{ci // chunk}"
            cnames.append(cn)
            sub = strs[ci : ci + chunk]
            out.append(f"private def {cn} : List String := [")
            for si, s in enumerate(sub):
                out.append(f'  "{s}"{"," if si + 1 < len(sub) else ""}')
            out.append("]")
            out.append("")
        out.extend(
            [
                f"def {name} : List String :=",
                "  ([",
                *gub.wrap_list(cnames, indent="    ", width=96).splitlines(),
                "  ] : List (List String)).flatten",
            ]
        )
        return out

    def fmt_nat_arr(name: str, vals: list[int]) -> list[str]:
        return [
            f"def {name} : Array Nat := #[",
            gub.wrap_list([str(x) for x in vals], indent="  ", width=96),
            "]",
        ]

    lines = [
        "import Grothe.Upper.Kernel.CayleyCellKernel",
        "",
        "set_option warningAsError true",
        "",
        "/-!",
        "# Closed-form 22-bit 4-sine sixth-order quartic disk `CayleyTCellData`",
        "",
        "4 sine harmonic amplitudes `(s₁, s₂, s₃, s₄)` per cell on `160 × 160` dyadic bins",
        "(`10(|s₁| + |s₂| + |s₃| + |s₄|) ≤ 2²²`, RLE32 mixed first differences).",
        "Agent-ID: gemini-fc45",
        "-/",
        "",
        "namespace Grothe.Upper.Data",
        "",
        "open Grothe.Upper.Kernel.WideCell Grothe.Upper.Kernel.CayleyCell",
        "",
        *fmt_nat_arr("cayleyTCellU", edges),
        "",
        *fmt_nat_arr("cayleyTCellLut", lut),
        "",
        *fmt_str_chunks("cayleySine4DeltaStrings", "cayleySine4Chunk", rle_strs),
        "",
        "def cayleySine4Arr : Array (Array Int) :=",
        "  decodeCumsumBlocks 4 160 160 cayleySine4DeltaStrings",
        "",
        "private theorem and_left_of_true {a b : Bool} (h : (a && b) = true) : a = true := by",
        "  cases a <;> cases b <;> cases h <;> rfl",
        "",
        "private theorem and_right_of_true {a b : Bool} (h : (a && b) = true) : b = true := by",
        "  cases a <;> cases b <;> cases h <;> rfl",
        "",
        "set_option maxRecDepth 20000 in",
        "theorem cayley_harm_ok :",
        "    (dyadEdges256OK cayleyTCellU &&",
        "      binLUT256OK cayleyTCellU cayleyTCellLut &&",
        "      sine4BoundOK ((cayleyTCellU.size - 1) * (cayleyTCellU.size - 1))",
        "        cayleySine4Arr) = true := by",
        "  native_decide",
        "",
        "theorem cayley_u_ok : dyadEdges256OK cayleyTCellU = true :=",
        "  and_left_of_true (and_left_of_true cayley_harm_ok)",
        "",
        "theorem cayley_lut_ok : binLUT256OK cayleyTCellU cayleyTCellLut = true :=",
        "  and_right_of_true (and_left_of_true cayley_harm_ok)",
        "",
        "theorem cayley_harm_bound_ok :",
        "    sine4BoundOK ((cayleyTCellU.size - 1) * (cayleyTCellU.size - 1))",
        "      cayleySine4Arr = true :=",
        "  and_right_of_true cayley_harm_ok",
        "",
        "end Grothe.Upper.Data",
        "",
    ]
    return "\n".join(lines)


def emit_phase78_widetiger_lean(wt_base_lean: Path, ph_int: np.ndarray) -> str:
    base_txt = wt_base_lean.read_text(encoding="utf-8")
    base_txt = base_txt.replace(
        "64 modes (`m ∈ -31..32`, `mCenter = 31`)",
        "82 phase-corrected modes (`m ∈ -40..41`, base `64` modes `mCenter = 31` + 15-bit 3-harmonic phase)",
    )
    idx_end = base_txt.rfind("end Grothe.Upper.Data")
    assert idx_end != -1
    flat_d = encode_cumsum_deltas(ph_int)
    rle_strs = p1277.encode_wide_table32_rle(flat_d, chunk_tokens=15)
    dec = gub._decode_rle_wide32(len(flat_d), "\n".join(f'"{s}"' for s in rle_strs))
    assert dec == flat_d.tolist(), "RLE32 phase15 round-trip failed"
    chunk = 64
    cnames: list[str] = []
    str_lines: list[str] = []
    for ci in range(0, len(rle_strs), chunk):
        cn = f"wideTigPhaseChunk_{ci // chunk}"
        cnames.append(cn)
        sub = rle_strs[ci : ci + chunk]
        str_lines.append(f"private def {cn} : List String := [")
        for si, s in enumerate(sub):
            str_lines.append(f'  "{s}"{"," if si + 1 < len(sub) else ""}')
        str_lines.append("]")
        str_lines.append("")
    str_lines.extend(
        [
            "def wideTigPhaseDeltaStrings : List String :=",
            "  ([",
            *gub.wrap_list(cnames, indent="    ", width=96).splitlines(),
            "  ] : List (List String)).flatten",
        ]
    )
    extra = "\n".join(
        [
            *str_lines,
            "",
            "def wideTigPhase15Arr : Array (Array Int) :=",
            "  decodeCumsumBlocks 7 112 144 wideTigPhaseDeltaStrings",
            "",
            "end Grothe.Upper.Data",
            "",
        ]
    )
    return base_txt[:idx_end] + extra


def compute_exact_sine4_cre88(s_int: np.ndarray) -> list[list[int]]:
    s_flat = s_int.reshape(4, 25600)
    d44 = D22 * D22
    cre = [[0] * 25600 for _ in range(36)]
    for c in range(25600):
        s0, s1, s2, s3 = int(s_flat[0, c]), int(s_flat[1, c]), int(s_flat[2, c]), int(s_flat[3, c])
        assert 10 * (abs(s0) + abs(s1) + abs(s2) + abs(s3)) <= D22
        u = [-s3, -s2, -s1, -s0, 0, s0, s1, s2, s3]
        q = [0] * 17
        for j, x in enumerate(u):
            if x:
                for k, y in enumerate(u):
                    q[j + k] += x * y
        a = [15 * x for x in q]
        a[8] += d44
        for j, x in enumerate(u):
            a[4 + j] += 5 * D22 * x
        b1 = [5 * x for x in q]
        b2 = [5 * x for x in q]
        b2[8] -= d44
        for j in range(17):
            aj = a[j]
            if aj:
                for k in range(17):
                    cre[2 + j + k][c] += aj * a[k]
            b1j = b1[j]
            if b1j:
                for k in range(17):
                    cre[2 + j + k][c] += b1j * b2[k]
    return cre


def compute_exact_cayley_rows(
    edges: list[int],
    cre88: list[list[int]],
    pyths: list[tuple[int, int, int, int, int, int]],
    k_max: int = 340,
    workers: int = 10,
) -> list[list[tuple[int, list[tuple[int, tuple[int, int]]]]]]:
    binom: list[list[int]] = [[1]]
    cur = [1]
    for _ in range(k_max + 1):
        d = len(cur)
        cur = [1] + [cur[j - 1] + cur[j] for j in range(1, d)] + [1]
        binom.append(cur)
    m_rows = gub._lag_mids_dyad256(edges, 18, sh_lag_bits=616, k_max=k_max, d_bits=1280)
    gub._MP_STATE["cre"] = cre88
    gub._MP_STATE["cim"] = [[0] * 25600 for _ in range(36)]
    gub._MP_STATE["binom"] = binom
    gub._MP_STATE["m_rows"] = m_rows
    gub._MP_STATE["n_bins"] = 160
    gub._MP_STATE["sh_dot_bits"] = 728
    gub._MP_STATE["k_max"] = k_max
    g_mid: list[list[list[tuple[int, int]]]] = [[] for _ in range(36)]
    with mp.get_context("fork").Pool(processes=workers) as pool:
        for idx_m, gm_m in pool.imap_unordered(gub._gmid_worker, range(36)):
            g_mid[idx_m] = gm_m
    return [gub._compute_rows_from_gmid(py, binom, g_mid, k_max=k_max, d_bits=1280) for py in pyths]


def multiply_laurent(a: list[tuple[int, int]], b: list[tuple[int, int]]) -> list[tuple[int, int]]:
    re_o = [0] * (len(a) + len(b) - 1)
    im_o = [0] * (len(a) + len(b) - 1)
    for i, (x, y) in enumerate(a):
        if x or y:
            for j, (u, v) in enumerate(b):
                re_o[i + j] += x * u - y * v
                im_o[i + j] += x * v + y * u
    return list(zip(re_o, im_o))


def compute_exact_wide78_mu_and_shards(
    wt_base_lean: Path | None, ph_int: np.ndarray, workers: int = 10
) -> tuple[list[tuple[int, int]], list[list[tuple[int, int]]]]:
    wt = load_wide_tiger_base64(wt_base_lean)
    u, v = wt["u1"], wt["u2"]
    N, M = 112, 144
    ph_flat = ph_int.reshape(7, N * M)
    re78 = [[] for _ in range(82)]
    im78 = [[] for _ in range(82)]
    for c in range(N * M):
        row = [int(ph_flat[b, c]) for b in range(7)]
        assert abs(row[0]) + 2 * sum(abs(x) for x in row[1:]) <= B15
        U = [(0, 0)] * 7
        U[3] = (0, row[0])
        for k in range(1, 4):
            x, y = row[2 * k - 1], row[2 * k]
            U[3 + k] = (-y, x)
            U[3 - k] = (y, x)
        V = multiply_laurent(U, U)
        U[3] = (B15, row[0])
        V[6] = (2 * B15 * B15 + V[6][0], V[6][1])
        fac19 = multiply_laurent(U, V)
        z64 = [(wt["cre"][m][c], wt["cim"][m][c]) for m in range(64)]
        prod82 = multiply_laurent(fac19, z64)
        for m, (xr, xi) in enumerate(prod82):
            re78[m].append(xr)
            im78[m].append(xi)
    amax = 41
    gub._MP_STATE.update(
        wt_m_center=40,
        wt_n1=N,
        wt_n2=M,
        wt_cre=re78,
        wt_cim=im78,
        wt_mids1=gub._lag_mids_dyad256(u, amax),
        wt_mids2=gub._lag_mids_dyad256(v, amax),
        wt_rf=[[prod(range(n + 1, n + 1 + a)) for n in range(251)] for a in range(amax + 1)],
        wt_sh_dot=270,
    )
    with mp.get_context("fork").Pool(processes=workers) as pool:
        parts = pool.map(gub._widetig_mode_worker, range(82))
    shards: list[list[tuple[int, int]]] = []
    for m_lo, m_hi in gub.WIDETIG_MODE_SPLITS:
        shards.append([tuple(map(sum, zip(*col))) for col in zip(*parts[m_lo:m_hi])])
    full = [tuple(map(sum, zip(*col))) for col in zip(*parts)]
    return full, shards


def compute_exact_wide78_mu(wt_base_lean: Path | None, ph_int: np.ndarray, workers: int = 10) -> list[tuple[int, int]]:
    full, _ = compute_exact_wide78_mu_and_shards(wt_base_lean, ph_int, workers=workers)
    return full


def solve_joint_kkt_l1(
    chs: list[dict[str, Any]],
    r1_d: dict,
    r2_d: dict,
    mu_d: np.ndarray,
    th1: float,
    et1: float,
    th2: float,
    et2: float,
    kc: int,
    l1_cap: float = 1.0 - 2e-15,
    delta: float = 1e-5,
) -> tuple[float, np.ndarray, np.ndarray, list[np.ndarray]]:
    """Non-degenerate L1-constrained joint `(w, u_all)` KKT LP across all 4 channels simultaneously."""
    k_out = kc + 1
    M = len(chs)
    Js: list[np.ndarray] = []
    gtls: list[np.ndarray] = []
    u_lens: list[int] = []
    H = np.zeros((k_out, M), dtype=np.float64)
    tls = np.zeros(M, dtype=np.float64)
    for j, cj in enumerate(chs):
        H[: min(len(cj["h"]), k_out), j] = cj["h"][:k_out]
        tls[j] = cj["tail"]
        if cj["kind"] == "tcell_cayley":
            ism = cj["slot"] == 1
            rd = r1_d if ism else r2_d
            th, et = (th1, et1) if ism else (th2, et2)
            Mp, Mq = len(cj["p"]), len(cj["q"])
            hv, Sp, Sq = w2.bivar_head_exact_f(rd, cj["p"], cj["q"], k_out)
            Jp = np.zeros((k_out, Mp), dtype=np.float64)
            Jq = np.zeros((k_out, Mq), dtype=np.float64)
            for m in range(Mp):
                Jp[m:k_out, m] = Sp[: k_out - m]
            for m in range(1, Mq):
                Jq[m:k_out, m] = Sq[: k_out - m]
            J = np.hstack([Jp, Jq])
            gtl = grad_tail_envelope_2x2(
                hv, J, cj["rho"], cj["tail"], math.cos(th), math.sin(th), math.sin(et), cj["p"], cj["q"]
            )
        else:
            Mp = len(cj["p"])
            _, Sp = w2.oned_head_exact_f(mu_d, cj["p"], 251)
            J = np.zeros((k_out, Mp), dtype=np.float64)
            for m in range(Mp):
                J[m:251, m] = Sp[: 251 - m]
            gtl = np.zeros(Mp, dtype=np.float64)
        Js.append(J)
        gtls.append(gtl)
        u_lens.append(J.shape[1])

    n_u = sum(u_lens)
    n_nl = k_out - 1
    n_tot = M + 2 * n_u + n_nl
    idx_v = M + n_u
    idx_t = M + 2 * n_u

    S_NL = p1257.S_NL
    c_lp = np.zeros(n_tot, dtype=np.float64)
    c_lp[:M] = -(H[0] - tls)
    off = M
    u_offs: list[int] = []
    for j in range(M):
        u_offs.append(off)
        c_lp[off : off + u_lens[j]] = -(Js[j][0] - gtls[j])
        off += u_lens[j]
    c_lp[idx_t:] = 1.0 / S_NL

    tp = np.zeros((n_nl, n_tot), dtype=np.float64)
    tn = np.zeros((n_nl, n_tot), dtype=np.float64)
    tp[:, :M] = S_NL * H[1:]
    tn[:, :M] = -S_NL * H[1:]
    for j in range(M):
        uo, ul = u_offs[j], u_lens[j]
        tp[:, uo : uo + ul] = S_NL * Js[j][1:]
        tn[:, uo : uo + ul] = -S_NL * Js[j][1:]
    tp[:, idx_t:] = -np.eye(n_nl)
    tn[:, idx_t:] = -np.eye(n_nl)

    tr1 = np.zeros((n_u, n_tot), dtype=np.float64)
    tr2 = np.zeros((n_u, n_tot), dtype=np.float64)
    ab1 = np.zeros((n_u, n_tot), dtype=np.float64)
    ab2 = np.zeros((n_u, n_tot), dtype=np.float64)
    l1_rows: list[np.ndarray] = []
    row_i = 0
    for j, cj in enumerate(chs):
        uo, ul = u_offs[j], u_lens[j]
        vo = idx_v + row_i
        pq_flat = np.array(list(cj["p"]) + list(cj["q"]), dtype=np.float64)
        tr1[row_i : row_i + ul, j] = -delta
        tr1[row_i : row_i + ul, uo : uo + ul] = np.eye(ul)
        tr2[row_i : row_i + ul, j] = -delta
        tr2[row_i : row_i + ul, uo : uo + ul] = -np.eye(ul)
        ab1[row_i : row_i + ul, j] = pq_flat
        ab1[row_i : row_i + ul, uo : uo + ul] = np.eye(ul)
        ab1[row_i : row_i + ul, vo : vo + ul] = -np.eye(ul)
        ab2[row_i : row_i + ul, j] = -pq_flat
        ab2[row_i : row_i + ul, uo : uo + ul] = -np.eye(ul)
        ab2[row_i : row_i + ul, vo : vo + ul] = -np.eye(ul)
        Mp = len(cj["p"])
        r_p = np.zeros(n_tot, dtype=np.float64)
        r_p[j] = -l1_cap
        r_p[vo : vo + Mp] = 1.0
        l1_rows.append(r_p)
        if len(cj["q"]) > 0:
            r_q = np.zeros(n_tot, dtype=np.float64)
            r_q[j] = -l1_cap
            r_q[vo + Mp : vo + ul] = 1.0
            l1_rows.append(r_q)
        row_i += ul

    A_ub = np.vstack([tp, tn, tr1, tr2, ab1, ab2, np.array(l1_rows)])
    eq_rows = [np.zeros(n_tot, dtype=np.float64)]
    eq_rows[0][:M] = 1.0
    b_eq = [1.0]
    for j, cj in enumerate(chs):
        if len(cj["q"]) > 0:
            r_q0 = np.zeros(n_tot, dtype=np.float64)
            r_q0[u_offs[j] + len(cj["p"])] = 1.0
            eq_rows.append(r_q0)
            b_eq.append(0.0)
    bounds = [(0.0, 1.0)] * M + [(None, None)] * n_u + [(0.0, None)] * (n_u + n_nl)
    kkt_opts = {**p1257.HIGHS_OPTS, "time_limit": 4.0}
    res = linprog(
        c_lp,
        A_ub=A_ub,
        b_ub=np.zeros(A_ub.shape[0], dtype=np.float64),
        A_eq=np.array(eq_rows),
        b_eq=np.array(b_eq, dtype=np.float64),
        bounds=bounds,
        method="highs",
        options=kkt_opts,
    )
    if not res.success or res.ineqlin is None or res.ineqlin.marginals is None:
        lp_fb = p1257.solve_lp_exact(chs, k_out)
        return lp_fb["D"], lp_fb["w"], lp_fb["dual_h"][:k_out], [np.zeros(ul) for ul in u_lens]
    marg = res.ineqlin.marginals
    mp_pos = -S_NL * marg[:n_nl]
    mp_neg = -S_NL * marg[n_nl : 2 * n_nl]
    dual_h = np.zeros(k_out, dtype=np.float64)
    dual_h[0] = 1.0
    dual_h[1:] = mp_neg - mp_pos
    us = [res.x[u_offs[j] : u_offs[j] + u_lens[j]] for j in range(M)]
    return -float(res.fun), res.x[:M], dual_h, us


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", type=Path, required=True)
    ap.add_argument(
        "--wt-base-lean",
        type=Path,
        default=None,
        help="Optional WideTigerData.lean or wide_tiger.json path (defaults to data/upper-bivar/wide_tiger.json)",
    )
    ap.add_argument("--bridge-dir", type=Path, default=None)
    ap.add_argument("--cert-117", type=Path, default=None)
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--rounds", type=int, default=0)
    ap.add_argument("--k-cut-cayley", type=int, default=402)
    ap.add_argument("--max-shards", type=int, default=240)
    ap.add_argument(
        "--allow-two-cayley-tables",
        action="store_true",
        help="Allow two distinct Cayley Pythagorean tables (default: single Cayley table only)",
    )
    ap.add_argument(
        "--angle-polish",
        action="store_true",
        help="Run cached-overlap Pythagorean smoothing angle polish when rounds == 0",
    )
    ap.add_argument(
        "--apply-repo",
        action="store_true",
        help="Also update data/upper-bivar/*.json and regenerate Grothe/Upper/{Rounding/Data,Bivariate}/",
    )
    args = ap.parse_args()

    t0 = time.time()
    out_dir = args.out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)
    kc = int(args.k_cut_cayley)
    k_out = kc + 1

    cay_json_path = REPO_ROOT / "data/upper-bivar/cayley_tcell.json"
    wt_json_path = REPO_ROOT / "data/upper-bivar/wide_tiger.json"
    cay_spec = json.loads(cay_json_path.read_text(encoding="utf-8"))
    wt_spec = json.loads(wt_json_path.read_text(encoding="utf-8"))
    edges = [int(x) for x in cay_spec["u"]]
    seed_cert = json.loads((REPO_ROOT / "data/upper-bivar/certificate.json").read_text(encoding="utf-8"))
    cert_117 = json.loads(args.cert_117.read_text(encoding="utf-8")) if (args.cert_117 and args.cert_117.is_file()) else seed_cert

    print(f"[0/5] Initializing ExactSine4AdjointK (kc={kc}) & ExactWidePhaseAdjoint...", flush=True)
    if args.bridge_dir is not None:
        br_dir = args.bridge_dir.resolve()
        s_int = parse_cumsum_txt(br_dir / "sines.txt", 4, 160, 160)
        ph_int = parse_cumsum_txt(br_dir / "phase.txt", 7, 112, 144)
    else:
        s_int = np.array(
            gucd.decode_cumsum_blocks(4, 160, 160, gucd.decode_rle32(4 * 25600, cay_spec["sine4_rle32"])),
            dtype=np.int64,
        ).reshape(4, 160, 160)
        ph_int = np.array(
            gucd.decode_cumsum_blocks(7, 112, 144, gucd.decode_rle32(7 * 112 * 144, wt_spec["phase15_rle32"])),
            dtype=np.int64,
        ).reshape(7, 112, 144)
    s_orig = s_int.copy()
    ph_orig = ph_int.copy()
    assert int(np.max(10 * np.sum(np.abs(s_int), axis=0))) <= D22
    assert int(np.max(np.abs(ph_int[0]) + 2 * np.sum(np.abs(ph_int[1:]), axis=0))) <= B15
    wt_src = args.wt_base_lean.resolve() if args.wt_base_lean is not None else wt_json_path
    sine_eng = ExactSine4AdjointK(edges, k_max=kc)
    wide_eng = ExactWidePhaseAdjoint(wt_src, k_max=250)

    cay_chs_seed = [c for c in cert_117["certified_new"] if c["kind"] == "tcell_cayley"]
    tig_chs_seed = [c for c in cert_117["certified_new"] if c["kind"] == "tig_wide32"]
    assert len(cay_chs_seed) >= 1 and len(tig_chs_seed) >= 2
    main_cay_seed = cay_chs_seed[-1]
    aux_cay_seed = cay_chs_seed[0]
    pyth1 = tuple(int(x) for x in main_cay_seed["cell_params"])
    pyth2 = (
        tuple(int(x) for x in aux_cay_seed["cell_params"])
        if args.allow_two_cayley_tables
        else pyth1
    )
    theta1 = math.atan2(pyth1[1], pyth1[0])
    eta1 = math.atan2(pyth1[3], pyth1[4])
    theta2 = math.atan2(pyth2[1], pyth2[0])
    eta2 = math.atan2(pyth2[3], pyth2[4])

    B1_1, B2_1 = sine_eng.sm36.build_b_matrices(math.cos(theta1), math.sin(theta1), math.sin(eta1))
    rows1, _, _ = sine_eng.eval_ov_and_grad_s(s_int, B1_1, B2_1)
    if args.allow_two_cayley_tables and pyth2 != pyth1:
        B1_2, B2_2 = sine_eng.sm36.build_b_matrices(math.cos(theta2), math.sin(theta2), math.sin(eta2))
        rows2, _, _ = sine_eng.eval_ov_and_grad_s(s_int, B1_2, B2_2)
    else:
        B1_2, B2_2, rows2 = B1_1, B2_1, rows1
    mu_tig, _ = wide_eng.eval_mu_and_grad_ph(ph_int)

    cay_cache = out_dir / f"cay88_iv_k{kc}.json"
    wide_cache = out_dir / "wide78_iv_k250.json"
    if cay_cache.is_file() and wide_cache.is_file():
        c_ref = p1252.rows_to_float([(int(d2), [(int(d1), (int(lo), int(hi))) for d1, (lo, hi) in ents]) for d2, ents in json.loads(cay_cache.read_text())])
        w_ref = p1252.ivs_to_float([(int(lo), int(hi)) for lo, hi in json.loads(wide_cache.read_text())])
        max_dc = max(abs(rows1[d2][d1] - c_ref[d2][d1]) for d2 in rows1 for d1 in rows1[d2])
        max_dw = float(np.max(np.abs(mu_tig - w_ref)))
        print(f"[0/5] Float-vs-1280bit sanity check: max_dc={max_dc:.3e}, max_dw={max_dw:.3e}", flush=True)
        assert max_dc < 1e-12 and max_dw < 1e-12, f"Engine mismatch: {max_dc}, {max_dw}"

    # Verify central finite-difference gradient accuracy on high-mass interior cells!
    rw_test = {0: {1: 1.0, 3: -0.5}, 1: {2: 0.7}}
    _, _, gs_test = sine_eng.eval_ov_and_grad_s(s_int, B1_1, B2_1, row_weights=rw_test)
    s_p = s_int.copy()
    s_m = s_int.copy()
    s_p[0, 35, 35] += 64
    s_m[0, 35, 35] -= 64
    rp_s, _, _ = sine_eng.eval_ov_and_grad_s(s_p, B1_1, B2_1)
    rm_s, _, _ = sine_eng.eval_ov_and_grad_s(s_m, B1_1, B2_1)
    vp_s = sum(rw_test[d2][d1] * rp_s[d2][d1] for d2 in rw_test for d1 in rw_test[d2])
    vm_s = sum(rw_test[d2][d1] * rm_s[d2][d1] for d2 in rw_test for d1 in rw_test[d2])
    fd_s = (vp_s - vm_s) / 128.0
    an_s = float(gs_test[0, 35, 35])
    print(f"[0/5] Sine4 adjoint check: fd={fd_s:.8e} vs analytic={an_s:.8e}", flush=True)
    assert abs(fd_s - an_s) <= 1e-5 * abs(an_s) + 1e-13, f"Sine4 adjoint mismatch: {fd_s} vs {an_s}"

    mw_test = np.zeros(251)
    mw_test[0], mw_test[1], mw_test[2] = 1.0, -0.4, 0.25
    _, gp_test = wide_eng.eval_mu_and_grad_ph(ph_int, mu_weights=mw_test)
    ph_p = ph_int.copy()
    ph_m = ph_int.copy()
    ph_p[1, 35, 45] += 64
    ph_m[1, 35, 45] -= 64
    mp_w, _ = wide_eng.eval_mu_and_grad_ph(ph_p)
    mm_w, _ = wide_eng.eval_mu_and_grad_ph(ph_m)
    fd_w = float(mw_test @ (mp_w - mm_w)) / 128.0
    an_w = float(gp_test[1, 35, 45])
    print(f"[0/5] WidePhase adjoint check: fd={fd_w:.8e} vs analytic={an_w:.8e}", flush=True)
    assert abs(fd_w - an_w) <= 1e-4 * abs(an_w) + 1e-13, f"WidePhase adjoint mismatch: {fd_w} vs {an_w}"

    # Build initial zero-base workspace warm-started from cert_117!
    p0_seed = [x / P_SCALE for x in aux_cay_seed["p_ints"]]
    q0_seed = [x / P_SCALE for x in aux_cay_seed["q_ints"]]
    p1_seed = [x / P_SCALE for x in main_cay_seed["p_ints"]]
    q1_seed = [x / P_SCALE for x in main_cay_seed["q_ints"]]
    p_tigs = [
        [x / P_SCALE for x in tig_chs_seed[0]["p_ints"]],
        [x / P_SCALE for x in tig_chs_seed[1]["p_ints"]],
    ]

    l1_cap = 1.0 - 2e-15

    def make_cay_ch(rows_d: dict, th_v: float, et_v: float, p_v: list[float], q_v: list[float], slot: int) -> dict[str, Any]:
        ct_v, st_v, se_v = math.cos(th_v), math.sin(th_v), math.sin(et_v)
        hv, _, _ = w2.bivar_head_exact_f(rows_d, p_v, q_v, k_out)
        tl, rh = schur_2x2_tail_smooth(hv, ct_v, st_v, se_v, p_v, q_v)
        return {"kind": "tcell_cayley", "slot": slot, "p": p_v, "q": q_v, "k_cut": kc, "h": hv, "tail": tl, "rho": rh}

    def make_tig_ch(mu_v: np.ndarray, p_v: list[float]) -> dict[str, Any]:
        hv, _ = w2.oned_head_exact_f(mu_v, p_v, 251)
        tl, rh = w2.schur_1d_tig_tail(hv, p_v)
        return {"kind": "tig_wide32", "slot": -1, "p": p_v, "q": [], "k_cut": 250, "h": hv, "tail": tl, "rho": rh}

    aux_slot = 2 if args.allow_two_cayley_tables else 1
    work: list[dict[str, Any]] = [
        make_cay_ch(rows2 if aux_slot == 2 else rows1, theta2 if aux_slot == 2 else theta1, eta2 if aux_slot == 2 else eta1, p0_seed, q0_seed, aux_slot),
        make_cay_ch(rows1, theta1, eta1, p1_seed, q1_seed, 1),
        *[make_tig_ch(mu_tig, pt) for pt in p_tigs],
    ]

    def polish_all_polys(
        chs: list[dict[str, Any]],
        r1: dict,
        r2: dict,
        mu_v: np.ndarray,
        th1: float,
        et1: float,
        th2: float,
        et2: float,
        rounds: int = 2,
    ) -> list[dict[str, Any]]:
        cur = [dict(c) for c in chs]
        for _ in range(rounds):
            lp_c = p1257.solve_lp_exact(cur, k_out)
            cur_D = lp_c["D"]
            w_c = lp_c["w"]
            order = [i for i in range(len(cur)) if w_c[i] <= 0.20] + [
                i for i in range(len(cur)) if w_c[i] > 0.20
            ]
            for j in order:
                if w_c[j] < 1e-10 and j > 1:
                    continue
                oth = [cur[k] for k in range(len(cur)) if k != j]
                cj = cur[j]
                if cj["kind"] == "tcell_cayley":
                    use_slot1 = cj["slot"] == 1
                    is_main = float(w_c[j]) > 0.20
                    rd = r1 if use_slot1 else r2
                    th_j = th1 if use_slot1 else th2
                    et_j = et1 if use_slot1 else et2
                    dp = 86 if is_main else 78
                    dq = 64 if is_main else 58
                    res = polish_pq_tailgrad(
                        rd, math.cos(th_j), math.sin(th_j), math.sin(et_j),
                        cj["p"], cj["q"], oth, k_cut=kc, deg_p=dp, deg_q=dq,
                        steps=(1 if is_main else 8), l1_cap=l1_cap,
                    )
                    cand_j = {**cj, "p": res["p"], "q": res["q"], "h": res["h"], "tail": res["tail"], "rho": res["rho"]}
                else:
                    res = p1257.polish_1d_scaled(
                        mu_v, "tig", cj["p"], oth, deg_p=64, k_cut=250, steps=10, l1_cap=l1_cap,
                    )
                    cand_j = {**cj, "p": res["p"], "h": res["h"], "tail": res["tail"], "rho": res["rho"]}
                try_l = list(cur)
                try_l[j] = cand_j
                lp_t = p1257.solve_lp_exact(try_l, k_out)
                if lp_t["D"] > cur_D + 1e-15:
                    cur = try_l
                    cur_D = lp_t["D"]
        return cur

    lp_init = p1257.solve_lp_exact(work, k_out)
    print(f"[1/5] Initial 4-chan bound = {lp_init['bound']:.15f} (tl1={work[1]['tail']:.3e}, rho1={work[1]['rho']:.5f})", flush=True)
    work = polish_all_polys(work, rows1, rows2, mu_tig, theta1, eta1, theta2, eta2, rounds=2)
    cur_lp = p1257.solve_lp_exact(work, k_out)
    print(
        f"[1/5] After tail-grad poly SLP: bound = {cur_lp['bound']:.15f} "
        f"(tl1={work[1]['tail']:.3e}, rho1={work[1]['rho']:.5f}, w={[round(float(x), 6) for x in cur_lp['w']]})",
        flush=True,
    )

    step_s_schedule = [2048, 1024, 512, 256, 128, 64, 32, 16, 8, 4, 2, 1]
    step_ph_schedule = [256, 128, 64, 32, 16, 8, 4, 2, 1]
    step_ang_schedule = [1.5e-2, 6e-3, 2.5e-3, 1e-3, 4e-4, 1.5e-4, 6e-5, 2e-5]

    if args.angle_polish and args.rounds == 0:
        C33_0, _ = sine_eng.expand_sine4(s_int)
        ov_0 = sine_eng.ov_from_C33(C33_0)
        for _ in range(2):
            cur_lp = p1257.solve_lp_exact(work, k_out)
            cur_D = cur_lp["D"]
            dual_h = cur_lp["dual_h"]
            w_cur = cur_lp["w"]
            eps_a = 1e-5
            grad_ang = [0.0, 0.0]
            slot1_idxs = [idx for idx, c in enumerate(work) if c["kind"] == "tcell_cayley" and c["slot"] == 1 and w_cur[idx] > 1e-9]
            for a_idx in range(2):
                th_p = theta1 + (eps_a if a_idx == 0 else 0.0)
                et_p = eta1 + (eps_a if a_idx == 1 else 0.0)
                th_m = theta1 - (eps_a if a_idx == 0 else 0.0)
                et_m = eta1 - (eps_a if a_idx == 1 else 0.0)
                B1p, B2p = sine_eng.sm36.build_b_matrices(math.cos(th_p), math.sin(th_p), math.sin(et_p))
                B1m, B2m = sine_eng.sm36.build_b_matrices(math.cos(th_m), math.sin(th_m), math.sin(et_m))
                rp, _ = sine_eng.sm36.eval_rows_and_grad_ov(ov_0, B1p, B2p)
                rm, _ = sine_eng.sm36.eval_rows_and_grad_ov(ov_0, B1m, B2m)
                for idx in slot1_idxs:
                    cp = make_cay_ch(rp, th_p, et_p, work[idx]["p"], work[idx]["q"], 1)
                    cm = make_cay_ch(rm, th_m, et_m, work[idx]["p"], work[idx]["q"], 1)
                    vp = float(dual_h[:k_out] @ cp["h"]) - cp["tail"]
                    vm = float(dual_h[:k_out] @ cm["h"]) - cm["tail"]
                    grad_ang[a_idx] += w_cur[idx] * (vp - vm) / (2.0 * eps_a)
            gn_a = math.hypot(grad_ang[0], grad_ang[1])
            improved_ang = False
            if gn_a > 0:
                dir_th, dir_et = grad_ang[0] / gn_a, grad_ang[1] / gn_a
                for st_a in step_ang_schedule:
                    th_t = min(max(0.05, theta1 + st_a * dir_th), 1.45)
                    et_t = min(max(0.05, eta1 + st_a * dir_et), 1.45)
                    py_t = rationalize_pyth(th_t, et_t)
                    th_r = math.atan2(py_t[1], py_t[0])
                    et_r = math.atan2(py_t[3], py_t[4])
                    B1t, B2t = sine_eng.sm36.build_b_matrices(math.cos(th_r), math.sin(th_r), math.sin(et_r))
                    rt, _ = sine_eng.sm36.eval_rows_and_grad_ov(ov_0, B1t, B2t)
                    w_try = list(work)
                    for idx, c in enumerate(work):
                        if c["kind"] == "tcell_cayley" and c["slot"] == 1:
                            w_try[idx] = make_cay_ch(rt, th_r, et_r, c["p"], c["q"], 1)
                    lp_t = p1257.solve_lp_exact(w_try, k_out)
                    if lp_t["D"] > cur_D + 1e-15:
                        pyth1, theta1, eta1, B1_1, B2_1, rows1 = py_t, th_r, et_r, B1t, B2t, rt
                        if not args.allow_two_cayley_tables:
                            pyth2, theta2, eta2, B1_2, B2_2, rows2 = py_t, th_r, et_r, B1t, B2t, rt
                        work = w_try
                        improved_ang = True
                        break
            work = polish_all_polys(work, rows1, rows2, mu_tig, theta1, eta1, theta2, eta2, rounds=2)
            cur_lp = p1257.solve_lp_exact(work, k_out)
            print(
                f"[1b/5] After single-table angle+poly polish (improved_ang={improved_ang}): "
                f"bound = {cur_lp['bound']:.15f} (w={[round(float(x), 6) for x in cur_lp['w']]})",
                flush=True,
            )
            if not improved_ang:
                break

    for rd in range(1, args.rounds + 1):
        t_rd = time.time()
        cur_lp = p1257.solve_lp_exact(work, k_out)
        cur_D = cur_lp["D"]
        dual_h = cur_lp["dual_h"]
        w_cur = cur_lp["w"]

        # 2A. Optimize BOTH main (`slot=1`) and auxiliary (`slot=2`) Pythagorean smoothing angles
        #     reusing cached Laguerre overlap `ov_cur` so angle evaluations take <0.02s each!
        C33_cur, _ = sine_eng.expand_sine4(s_int)
        ov_cur = sine_eng.ov_from_C33(C33_cur)
        for ch_idx, slot_id in ((1, 1), (0, 2)):
            if w_cur[ch_idx] <= 1e-9:
                continue
            th_c = theta1 if slot_id == 1 else theta2
            et_c = eta1 if slot_id == 1 else eta2
            eps_a = 1e-5
            grad_ang = [0.0, 0.0]
            for a_idx in range(2):
                th_p = th_c + (eps_a if a_idx == 0 else 0.0)
                et_p = et_c + (eps_a if a_idx == 1 else 0.0)
                th_m = th_c - (eps_a if a_idx == 0 else 0.0)
                et_m = et_c - (eps_a if a_idx == 1 else 0.0)
                B1p, B2p = sine_eng.sm36.build_b_matrices(math.cos(th_p), math.sin(th_p), math.sin(et_p))
                B1m, B2m = sine_eng.sm36.build_b_matrices(math.cos(th_m), math.sin(th_m), math.sin(et_m))
                rp, _ = sine_eng.sm36.eval_rows_and_grad_ov(ov_cur, B1p, B2p)
                rm, _ = sine_eng.sm36.eval_rows_and_grad_ov(ov_cur, B1m, B2m)
                cp = make_cay_ch(rp, th_p, et_p, work[ch_idx]["p"], work[ch_idx]["q"], slot_id)
                cm = make_cay_ch(rm, th_m, et_m, work[ch_idx]["p"], work[ch_idx]["q"], slot_id)
                vp = float(dual_h[:k_out] @ cp["h"]) - cp["tail"]
                vm = float(dual_h[:k_out] @ cm["h"]) - cm["tail"]
                grad_ang[a_idx] = w_cur[ch_idx] * (vp - vm) / (2.0 * eps_a)
            gn_a = math.hypot(grad_ang[0], grad_ang[1])
            if gn_a > 0:
                dir_th, dir_et = grad_ang[0] / gn_a, grad_ang[1] / gn_a
                for st_a in step_ang_schedule:
                    th_t = min(max(0.05, th_c + st_a * dir_th), 1.45)
                    et_t = min(max(0.05, et_c + st_a * dir_et), 1.45)
                    py_t = rationalize_pyth(th_t, et_t)
                    th_r = math.atan2(py_t[1], py_t[0])
                    et_r = math.atan2(py_t[3], py_t[4])
                    B1t, B2t = sine_eng.sm36.build_b_matrices(math.cos(th_r), math.sin(th_r), math.sin(et_r))
                    rt, _ = sine_eng.sm36.eval_rows_and_grad_ov(ov_cur, B1t, B2t)
                    ct_ch = make_cay_ch(rt, th_r, et_r, work[ch_idx]["p"], work[ch_idx]["q"], slot_id)
                    w_try = list(work)
                    w_try[ch_idx] = ct_ch
                    lp_t = p1257.solve_lp_exact(w_try, k_out)
                    if lp_t["D"] > cur_D + 1e-15:
                        if slot_id == 1:
                            pyth1, theta1, eta1 = py_t, th_r, et_r
                            B1_1, B2_1, rows1 = B1t, B2t, rt
                        else:
                            pyth2, theta2, eta2 = py_t, th_r, et_r
                            B1_2, B2_2, rows2 = B1t, B2t, rt
                        work = w_try
                        cur_lp = lp_t
                        cur_D = lp_t["D"]
                        dual_h = cur_lp["dual_h"]
                        w_cur = cur_lp["w"]
                        break

        # 2B. Non-degenerate L1-constrained joint KKT dual + cellwise adjoint step on `s_int[4, 160, 160]`!
        _, w_kkt, dual_kkt, _ = solve_joint_kkt_l1(
            work, rows1, rows2, mu_tig, theta1, eta1, theta2, eta2, kc, l1_cap=l1_cap, delta=1e-5
        )
        acc_s = 0

        def _cay_dual_with_tail(db: np.ndarray, cj: dict[str, Any]) -> np.ndarray:
            dh = db.copy()
            rf, tl = cj["rho"], cj["tail"]
            if tl > 1e-15 and rf > 1.001:
                k_idx = np.arange(k_out, dtype=np.float64)
                denom_rf = (rf ** (4 * kc + 6)) * (1.0 - rf**-4)
                dh += 0.999999 * cj["h"][:k_out] * ((rf * rf) ** (2.0 * k_idx + 1.0)) / (tl * denom_rf)
            return dh

        dh1 = _cay_dual_with_tail(dual_kkt, work[1])
        rw1 = p1294.dual_bivar_row_weights_k(dh1, [(float(w_kkt[1]), work[1]["p"], work[1]["q"])], kc)
        _, _, gs1 = sine_eng.eval_ov_and_grad_s(s_int, B1_1, B2_1, row_weights=rw1)
        if w_kkt[0] > 1e-9:
            dh0 = _cay_dual_with_tail(dual_kkt, work[0])
            rw2 = p1294.dual_bivar_row_weights_k(dh0, [(float(w_kkt[0]), work[0]["p"], work[0]["q"])], kc)
            _, _, gs2 = sine_eng.eval_ov_and_grad_s(s_int, B1_2, B2_2, row_weights=rw2)
            gs_tot = gs1 + gs2
        else:
            gs_tot = gs1

        gmax_s = float(np.max(np.abs(gs_tot)))
        if gmax_s > 0.0:
            for st_s in (256, 64, 16, 4, 1):
                delta_s = np.round(st_s * (gs_tot / gmax_s)).astype(np.int64)
                if not np.any(delta_s):
                    continue
                s_try = s_int + delta_s
                cap_s = D22 // 10
                l1_s = np.sum(np.abs(s_try), axis=0)
                over_s = l1_s > cap_s
                if np.any(over_s):
                    s_try[:, over_s] = (s_try[:, over_s] * cap_s) // l1_s[None, over_s]
                if np.array_equal(s_try, s_int):
                    continue
                C33_t, _ = sine_eng.expand_sine4(s_try)
                ov_t = sine_eng.ov_from_C33(C33_t)
                r1_t, _ = sine_eng.sm36.eval_rows_and_grad_ov(ov_t, B1_1, B2_1)
                r2_t, _ = sine_eng.sm36.eval_rows_and_grad_ov(ov_t, B1_2, B2_2)
                w_try = list(work)
                w_try[0] = make_cay_ch(r2_t, theta2, eta2, work[0]["p"], work[0]["q"], 2)
                w_try[1] = make_cay_ch(r1_t, theta1, eta1, work[1]["p"], work[1]["q"], 1)
                lp_t = p1257.solve_lp_exact(w_try, k_out)
                if lp_t["D"] <= cur_D + 1e-15:
                    # 1-step joint KKT polynomial re-alignment at proposed cell grid!
                    _, w_tr, _, u_tr = solve_joint_kkt_l1(
                        w_try, r1_t, r2_t, mu_tig, theta1, eta1, theta2, eta2, kc, l1_cap=l1_cap, delta=8e-4
                    )
                    w_nl = []
                    for j, cj in enumerate(w_try):
                        if w_tr[j] > 1e-6:
                            du = u_tr[j] / w_tr[j]
                            if cj["kind"] == "tcell_cayley":
                                Mp = len(cj["p"])
                                pn = [cj["p"][m] + float(du[m]) for m in range(Mp)]
                                qn = [0.0] + [cj["q"][m] + float(du[Mp + m]) for m in range(1, len(cj["q"]))]
                                sp_l1 = sum(abs(x) for x in pn)
                                if sp_l1 > l1_cap:
                                    pn = [x * l1_cap / sp_l1 for x in pn]
                                sq_l1 = sum(abs(x) for x in qn)
                                if sq_l1 > l1_cap:
                                    qn = [x * l1_cap / sq_l1 for x in qn]
                                ism = cj["slot"] == 1
                                w_nl.append(
                                    make_cay_ch(
                                        r1_t if ism else r2_t,
                                        theta1 if ism else theta2,
                                        eta1 if ism else eta2,
                                        pn,
                                        qn,
                                        cj["slot"],
                                    )
                                )
                            else:
                                pn = [cj["p"][m] + float(du[m]) for m in range(len(cj["p"]))]
                                sp_l1 = sum(abs(x) for x in pn)
                                if sp_l1 > l1_cap:
                                    pn = [x * l1_cap / sp_l1 for x in pn]
                                w_nl.append(make_tig_ch(mu_tig, pn))
                        else:
                            w_nl.append(cj)
                    w_try = w_nl
                    lp_t = p1257.solve_lp_exact(w_try, k_out)
                if lp_t["D"] > cur_D + 1e-15:
                    s_int, rows1, rows2 = s_try, r1_t, r2_t
                    work = w_try
                    cur_lp = lp_t
                    cur_D = lp_t["D"]
                    dual_h = cur_lp["dual_h"]
                    w_cur = cur_lp["w"]
                    acc_s = st_s
                    break

        # 2C. Exact integer cellwise adjoint step on `ph_int[7, 112, 144]` using non-degenerate KKT dual!
        _, w_kkt, dual_kkt, _ = solve_joint_kkt_l1(
            work, rows1, rows2, mu_tig, theta1, eta1, theta2, eta2, kc, l1_cap=l1_cap, delta=1e-5
        )
        mu_w = np.zeros(251, dtype=np.float64)
        for j in range(2, len(work)):
            if w_kkt[j] <= 1e-11:
                continue
            pj = work[j]["p"]
            p_odd = np.zeros(502, dtype=np.float64)
            for l, c_val in enumerate(pj):
                if 2 * l + 1 < 502:
                    p_odd[2 * l + 1] = c_val
            p2 = np.convolve(p_odd, p_odd)[:502]
            pw = p_odd.copy()
            wj = float(w_kkt[j])
            dh_251 = dual_kkt[:251]
            odd_idx = 2 * np.arange(251) + 1
            for k in range(251):
                mu_w[k] += wj * float(dh_251 @ pw[odd_idx])
                if k < 250:
                    pw = np.convolve(pw, p2)[:502]

        _, g_ph = wide_eng.eval_mu_and_grad_ph(ph_int, mu_weights=mu_w)
        acc_ph = 0
        for st_ph in step_ph_schedule:
            ph_try = step_l1_box_int(ph_int, g_ph, [1, 2, 2, 2, 2, 2, 2], B15, st_ph)
            if np.array_equal(ph_try, ph_int):
                continue
            mu_t, _ = wide_eng.eval_mu_and_grad_ph(ph_try)
            w_try = list(work)
            for j in range(2, len(work)):
                w_try[j] = make_tig_ch(mu_t, work[j]["p"])
            lp_t = p1257.solve_lp_exact(w_try, k_out)
            if lp_t["D"] > cur_D + 1e-15:
                ph_int, mu_tig = ph_try, mu_t
                work = w_try
                cur_lp = lp_t
                cur_D = lp_t["D"]
                acc_ph = st_ph
                break

        # 2D. Polish all channel polynomials against updated maps!
        work = polish_all_polys(work, rows1, rows2, mu_tig, theta1, eta1, theta2, eta2, rounds=2)
        cur_lp = p1257.solve_lp_exact(work, k_out)
        print(
            f"  [Joint rd {rd:2d} in {time.time()-t_rd:4.1f}s] bound = {cur_lp['bound']:.15f} "
            f"(step_s={acc_s}, step_ph={acc_ph}, tl1={work[1]['tail']:.3e}, rho1={work[1]['rho']:.5f})",
            flush=True,
        )
        np.savez_compressed(
            out_dir / "wave14_ckpt.npz",
            s_int=s_int,
            ph_int=ph_int,
            pyth1=np.array(pyth1, dtype=np.int64),
            pyth2=np.array(pyth2, dtype=np.int64),
        )

    # Filter active channels and run exact 1280-bit / 1024-bit interval evaluation & TM2 certification!
    cur_lp = p1257.solve_lp_exact(work, k_out)
    for i, c in enumerate(work):
        c["pyth"] = (pyth1 if c["slot"] == 1 else pyth2) if c["kind"] == "tcell_cayley" else ()
    active = [{**c, "w_lp": float(cur_lp["w"][i])} for i, c in enumerate(work) if cur_lp["w"][i] > 1e-6]
    print(f"[3/5] Active channels = {len(active)} (LP bound = {cur_lp['bound']:.15f}), computing exact 1280-bit / 1024-bit tables...", flush=True)

    used_pyths: list[tuple[int, int, int, int, int, int]] = []
    for c in active:
        if c["kind"] == "tcell_cayley" and c["pyth"] not in used_pyths:
            used_pyths.append(c["pyth"])
    max_cayley_tables = 2 if args.allow_two_cayley_tables else 1
    assert 1 <= len(used_pyths) <= max_cayley_tables, (
        f"Expected at most {max_cayley_tables} Cayley table(s), got {len(used_pyths)}"
    )
    py_a = used_pyths[0]
    py_b = used_pyths[1] if len(used_pyths) == 2 else py_a

    cay_ivs, wide_iv, wide_shards, _ = load_or_compute_exact_tables(
        out_dir=out_dir,
        edges=edges,
        s_int=s_int,
        wt_src=wt_src,
        wt_base=wide_eng.wt,
        ph_int=ph_int,
        kc=kc,
        used_pyths=used_pyths,
        workers=args.workers,
    )
    cay_iv_a = cay_ivs[0]
    cay_iv_b = cay_ivs[1] if len(used_pyths) == 2 else cay_ivs[0]

    print("[4/5] Synthesizing Lean-kernel TM2 sub-arc contours (pure 0-base bivariate format)...", flush=True)
    p1257.PYTH1 = py_a
    p1257.PYTH2 = py_b
    cw5 = p1277.w5
    oned_wide = [(0, [(2 * k + 1, wide_iv[k]) for k in range(251)])]
    specs: list[dict[str, Any]] = []
    heads: list[list[tuple[int, int]]] = []
    for ch in active:
        kind = ch["kind"]
        kc_ch = int(ch["k_cut"])
        p_ints = w3.quantize_poly_l1_safe(ch["p"], P_SCALE)
        if kind == "tcell_cayley":
            q_ints = [0] + w3.quantize_poly_l1_safe(ch["q"][1:], P_SCALE)
            if len(q_ints) < 2:
                q_ints = [0, 0]
            pyth_ch = tuple(ch["pyth"])
            cay_tbl = cay_iv_a if pyth_ch == py_a else cay_iv_b
            P_iv = [cw5.of_rat_i(Fraction(x, P_SCALE)) for x in p_ints]
            Q_iv = [cw5.of_rat_i(Fraction(x, P_SCALE)) for x in q_ints]
            h_iv = cw5.bivar_t_exact(kc_ch + 1, cay_tbl, P_iv, Q_iv, 2 * kc_ch + 1, (2 * kc_ch + 1) // 3)
        else:
            assert kind == "tig_wide32", f"Unexpected kind: {kind}"
            q_ints, pyth_ch = [], None
            P_iv = [cw5.of_rat_i(Fraction(x, P_SCALE)) for x in p_ints]
            h_iv = cw5.bivar_t_exact(251, oned_wide, P_iv, [], 503, 0)
        specs.append({
            "kind": kind,
            "pyth": pyth_ch,
            "k_cut": kc_ch,
            "p_ints": p_ints,
            "q_ints": q_ints,
            "w_est": float(ch.get("w_lp", 0.01)),
            "matched_orig": False,
        })
        heads.append(h_iv)

    p1257._G["heads"] = heads
    jobs = []
    for idx, sp in enumerate(specs):
        w_est = sp["w_est"]
        kind = sp["kind"]
        if w_est > 0.20:
            for back in (0.00035, 0.00040, 0.00055, 0.00080, 0.00125):
                for mk in (12, 13):
                    jobs.append((idx, sp, back, mk, (600, 2200, 7500), 13, True))
        elif w_est > 0.02:
            for back in (0.0015, 0.0040, 0.0085, 0.0160, 0.0280, 0.0450):
                for mk in (7, 8, 9, 10):
                    jobs.append((idx, sp, back, mk, (64, 200, 800, 2500), 12, True))
        elif kind == "tcell_cayley":
            for back in (0.0165, 0.0185, 0.0205, 0.0230):
                for mk in (11, 12, 13):
                    jobs.append((idx, sp, back, mk, (240, 900, 3200), 14, True))
        else:
            for back in (0.0020, 0.0045, 0.0085, 0.0140):
                for mk in (8, 9, 10, 11):
                    jobs.append((idx, sp, back, mk, (16, 64, 240), 12, True))

    print(f"  Running {len(jobs)} TM2 contour certification jobs on {args.workers} cores...", flush=True)
    all_cands: dict[int, list[dict[str, Any]]] = {i: [] for i in range(len(specs))}
    with mp.get_context("fork").Pool(args.workers) as pool:
        for idx, cands, _ in pool.imap_unordered(p1257._cert_worker, jobs):
            all_cands[idx] = p1257.pareto_front(all_cands[idx] + cands)

    for i, sp in enumerate(specs):
        assert all_cands[i], f"No certified TM2 contour found for channel {i} ({sp['kind']})"
        bt = min(all_cands[i], key=lambda c: Fraction(*c["tail_cap"]))
        print(
            f"    ch[{i:2d}] {sp['kind']:12s} w~{sp['w_est']:.6f}: {len(all_cands[i]):2d} Pareto contours, "
            f"min_tail={float(Fraction(*bt['tail_cap'])):.3e} ({w3.count_parts(bt)} shards)",
            flush=True,
        )

    head_f = [p1252.ivs_to_float(h) for h in heads]
    k_lp_cert = max(321, kc + 1)

    def lp_exact_tails(tails_q: list[Fraction]) -> tuple[float, np.ndarray]:
        chans = [{"h": h, "tail": float(t)} for h, t in zip(head_f, tails_q)]
        res = p1257.solve_lp_exact(chans, k_lp_cert)
        return res["D"], res["w"]

    best_tails = [min(all_cands[i], key=lambda c: Fraction(*c["tail_cap"])) for i in range(len(specs))]
    _, w_ref = lp_exact_tails([Fraction(*c["tail_cap"]) for c in best_tails])
    chosen_pick = None
    fallback_pick = (best_tails, w_ref)
    for lam in (1e-12, 3e-12, 1e-11, 3e-11, 1e-10, 3e-10, 1e-9, 3e-9, 1e-8, 3e-8, 1e-7):
        pick_l = [
            min(
                all_cands[i],
                key=lambda c: float(w_ref[i]) * float(Fraction(*c["tail_cap"])) + lam * w3.count_parts(c),
            )
            for i in range(len(specs))
        ]
        d_val, wv = lp_exact_tails([Fraction(*c["tail_cap"]) for c in pick_l])
        active_shards = sum(w3.count_parts(c) for i, c in enumerate(pick_l) if wv[i] > 1e-12)
        print(f"    lam={lam:.1e}: 1/D={1.0 / d_val:.15f}, active_shards={active_shards}", flush=True)
        if lam == 3e-11:
            fallback_pick = (pick_l, wv)
        if active_shards <= args.max_shards and chosen_pick is None:
            chosen_pick = (pick_l, wv)
    if chosen_pick is None:
        chosen_pick = fallback_pick

    pick, wl = chosen_pick
    all_heads = list(heads)
    all_tails = [Fraction(*c["tail_cap"]) for c in pick]
    wl = np.maximum(wl, 0.0)
    wl /= wl.sum()
    K = len(all_heads)
    w_ints = [int(round(x * W_SCALE)) for x in wl]
    w_ints[int(np.argmax(w_ints))] += W_SCALE - sum(w_ints)

    def ev_exact(wv: list[int]) -> tuple[int, int]:
        wq = [Fraction(w, W_SCALE) for w in wv]
        s_iv: list[tuple[int, int]] = []
        for i in reversed(range(K)):
            if wv[i] == 0:
                continue
            s_iv = cw5.add_l([cw5.mul_i(cw5.of_rat_i(wq[i]), iv) for iv in all_heads[i]], s_iv)
        one = cw5.of_rat_i(Fraction(1))
        a = cw5.abs_sum(cw5.add_l(s_iv, [(-one[1], -one[0])]))
        hb = (a * HB_SCALE) // (1 << 128) + 1
        while of_rat_lo128(Fraction(hb, HB_SCALE)) < a:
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
    new_w = []
    for i, c in enumerate(pick):
        if w_ints[i] > 0:
            new_chs.append(c)
            new_w.append(w_ints[i])

    out_cert = {
        "p_scale": P_SCALE,
        "w_scale": W_SCALE,
        "hb_scale": HB_SCALE,
        "d_pow": 30,
        "hb_num": bhb,
        "exact_D30": bd,
        "w_ints": new_w,
        "certified_new": new_chs,
    }
    assert len(out_cert["w_ints"]) == len(out_cert["certified_new"])
    assert sum(out_cert["w_ints"]) == W_SCALE

    write_cumsum_txt(out_dir / "cayley_sine4.txt", s_int)
    write_cumsum_txt(out_dir / "wide_tiger_phase.txt", ph_int)
    new_cay_spec, new_wt_spec = build_evaluated_cell_specs(
        cay_spec=cay_spec,
        edges=edges,
        s_int=s_int,
        wt_spec=wt_spec,
        wt_base=wide_eng.wt,
        wt_src=wt_src,
        wt_json_path=wt_json_path,
        ph_int=ph_int,
    )
    cay_lean_txt = gucd.render_cayley_tcell_lean(new_cay_spec)
    wt_lean_txt = gucd.render_wide_tiger_lean(new_wt_spec)
    (out_dir / "cayley_tcell.json").write_text(json.dumps(new_cay_spec, indent=2) + "\n", encoding="utf-8")
    (out_dir / "wide_tiger.json").write_text(json.dumps(new_wt_spec, indent=2) + "\n", encoding="utf-8")
    (out_dir / "CayleyTCellData.lean").write_text(cay_lean_txt, encoding="utf-8")
    (out_dir / "WideTigerData.lean").write_text(wt_lean_txt, encoding="utf-8")
    cert_out = out_dir / "certificate_wave14.json"
    cert_out.write_text(json.dumps(out_cert, indent=2) + "\n", encoding="utf-8")
    (out_dir / "cay_ivs_final.json").write_text(json.dumps({"pyths": used_pyths, "tables": cay_ivs}), encoding="utf-8")
    (out_dir / "wide_iv_final.json").write_text(json.dumps(wide_iv), encoding="utf-8")

    if args.apply_repo:
        cay_lean_repo = (REPO_ROOT / "Grothe/Upper/Rounding/Data/CayleyTCellData.lean").resolve()
        wt_lean_repo = (REPO_ROOT / "Grothe/Upper/Rounding/Data/WideTigerData.lean").resolve()
        if new_cay_spec != cay_spec or not cay_lean_repo.is_file() or cay_lean_repo.read_text(encoding="utf-8") != cay_lean_txt:
            cay_json_path.write_text(json.dumps(new_cay_spec, indent=2) + "\n", encoding="utf-8")
            cay_lean_repo.write_text(cay_lean_txt, encoding="utf-8")
        if new_wt_spec != wt_spec or not wt_lean_repo.is_file() or wt_lean_repo.read_text(encoding="utf-8") != wt_lean_txt:
            wt_json_path.write_text(json.dumps(new_wt_spec, indent=2) + "\n", encoding="utf-8")
            wt_lean_repo.write_text(wt_lean_txt, encoding="utf-8")
        (REPO_ROOT / "data/upper-bivar/certificate.json").write_text(
            json.dumps(out_cert, indent=2) + "\n", encoding="utf-8"
        )
        gub._SMOOTH_CACHE[f"widetig_32_{wt_lean_repo}"] = wide_iv
        gub._SMOOTH_CACHE[f"widetig_32_shards_{wt_lean_repo}"] = wide_shards
        for py_u, tbl_u in zip(used_pyths, cay_ivs):
            gub._SMOOTH_CACHE[f"cayley_rows_{cay_lean_repo}_{py_u}_{kc}"] = tbl_u
        rc_biv = gub.main(["--root", str(REPO_ROOT)])
        assert rc_biv == 0, f"gen_upper_bivar.py failed with rc={rc_biv}"
        rc_cd = gucd.main(["--root", str(REPO_ROOT), "--check"])
        assert rc_cd == 0, f"gen_upper_cell_data.py --check failed with rc={rc_cd}"

    d30 = out_cert["exact_D30"]
    n_shards = sum(w3.count_parts(c) for c in out_cert["certified_new"])
    print(
        f"[5/5] SUCCESS in {time.time() - t0:.1f}s!\n"
        f"      exact_D30  = {d30}\n"
        f"      10^30/D30  = {10**30 / d30:.15f}\n"
        f"      w_ints     = {out_cert['w_ints']}\n"
        f"      channels   = {len(out_cert['certified_new'])}, est_shards = {n_shards}\n"
        f"      CayleyTCellData.lean size = {len(cay_lean_txt):,} bytes\n"
        f"      WideTigerData.lean size   = {len(wt_lean_txt):,} bytes",
        flush=True,
    )


if __name__ == "__main__":
    main()
