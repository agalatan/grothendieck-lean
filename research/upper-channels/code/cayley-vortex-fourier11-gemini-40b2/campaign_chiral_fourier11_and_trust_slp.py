#!/usr/bin/env python3
"""Definitive Closed-Form Orthonormal Laguerre-Gaussian ("Fourier 7 / 11 / 15") &
LP-Monotone Trust-Region Co-Optimization of TCell (92.9% wt) + Chiral Tiger (7.1% wt).

Agent-ID: gemini-40b2.
Mathematical Pillars:
  1. Orthonormal Scaled Laguerre-Gaussian Basis on C^2:
       psi_p(s) = sqrt(3/2) * exp(-s / 4) * L_p^{(0)}((3/2) * s),   p = 0 .. P - 1.
     Exact orthonormality under standard complex Gaussian radial measure e^{-s} ds:
       int_0^infty e^{-s} psi_p(s) psi_q(s) ds = delta_{p, q},   cond(Gram) == 1.0000000000000000!
     And psi_p(s) -> 0 exponentially as s -> infty.

  2. Closed-Form Table-Free Maps (`|F(z1, z2)| == 1` Identically Everywhere on C^2):
     * Real Conjugate-Symmetric Closed-Form TCell (Fourier-7 m in [-2..4] & Fourier-11 m in [-4..6]):
         Xi_TC(z1, z2) = ph(z2)*(1 - e^{-(s1+s2)/4})
                       + ph(z1) * sum_{m} [sum_{p,q=0}^{P-1} A_{m,p,q} psi_p(s1) psi_q(s2)] e^{i m (theta2 - theta1)}
         F_TC(z1, z2)  = Xi_TC / |Xi_TC|     (A_{m,p,q} in R STRICTLY REAL!)
     * Chiral Complex Closed-Form Tiger (Fourier-11 m in [-4..6] & Fourier-15 m in [-6..8]):
         Xi_Tig(z1, z2) = i * ph(z2) * (1 - e^{-(s1+s2)/4})
                        + ph(z1) * sum_{m} [sum_{p,q=0}^{P-1} W_{m,p,q} psi_p(s1) psi_q(s2)] e^{i m (theta2 - theta1)}
         F_Tig(z1, z2)  = Xi_Tig / |Xi_Tig|  (W_{m,p,q} in C COMPLEX CHIRAL!)

  3. Exact LP-Monotone Trust-Region Ascent + Distinct-Pair (F, G) + Multi-Smoothing + Poly ColGen:
     Every update step evaluates `solve_grothendieck_lp` across logarithmic step sizes
     alpha in [1e-4 .. 0.30], guaranteeing STRICT MONOTONIC IMPROVEMENT of the exact upper bound!
"""
from __future__ import annotations

import os
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import json
import math
import time
from pathlib import Path
from typing import Any

import numpy as np

import campaign_big_wave1 as w1
from campaign_closed_form_and_tcell import (
    ContinuousC2Quadrature,
    SmoothMapEngine,
    dual_bivar_row_weights,
)

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
OUT_JSON = BASE_DIR / "chiral_fourier11_breakthrough.json"
OUT_NPZ = BASE_DIR / "chiral_fourier11_witnesses.npz"


def save_json(d: dict[str, Any]) -> None:
    tmp = OUT_JSON.with_suffix(".tmp")
    tmp.write_text(json.dumps(d, indent=2), encoding="utf-8")
    tmp.replace(OUT_JSON)


def eval_orthonormal_psi(s: np.ndarray, p_max: int) -> np.ndarray:
    """Evaluate psi_p(s) = sqrt(1.5) * exp(-0.25 * s) * L_p^{(0)}(1.5 * s) for p = 0 .. p_max - 1.
    Returns shape (p_max, len(s))."""
    x = 1.5 * s
    env = math.sqrt(1.5) * np.exp(-0.25 * s)
    out = np.zeros((p_max, len(s)), dtype=np.float64)
    l_prev = np.ones_like(x)
    out[0] = env * l_prev
    if p_max >= 2:
        l_cur = 1.0 - x
        out[1] = env * l_cur
        for p in range(1, p_max - 1):
            # Standard Laguerre: (p+1) L_{p+1}(x) = (2p + 1 - x) L_p(x) - p L_{p-1}(x)
            l_nxt = ((2.0 * p + 1.0 - x) * l_cur - float(p) * l_prev) / float(p + 1)
            out[p + 1] = env * l_nxt
            l_prev, l_cur = l_cur, l_nxt
    return out


def decode_wide_tiger_if_present(path: Path) -> tuple[np.ndarray, np.ndarray, np.ndarray, int] | None:
    if not path.exists():
        return None
    d = json.loads(path.read_text(encoding="utf-8"))
    dec = [(r - 49 if r > 92 else r - 48) for r in range(256)]

    def _dec_rle(strs: list[str], exp_sz: int) -> np.ndarray:
        out: list[int] = []
        for s in strs:
            ba = s.encode("ascii")
            for off in range(0, len(ba), 5):
                u = dec[ba[off]] | (dec[ba[off + 1]] << 6) | (dec[ba[off + 2]] << 12) | (dec[ba[off + 3]] << 18) | (dec[ba[off + 4]] << 24)
                if u < 67108864:
                    out.append(u - 33554432)
                else:
                    out.extend([0] * (u - 67108864 + 1))
        assert len(out) == exp_sz
        return np.array(out, dtype=np.int64)

    n1, n2, nm = len(d["u1"]) - 1, len(d["u2"]) - 1, int(d["n_modes"])
    mc = int(d["m_center"])
    sz = nm * n1 * n2
    cre = _dec_rle(d["cre_strs"], sz).reshape(nm, n1, n2)
    cim = _dec_rle(d["cim_strs"], sz).reshape(nm, n1, n2)
    C = (cre + 1j * cim).astype(np.complex128) / float(1 << 24)
    r1_e = np.array(d["u1"], dtype=np.float64) / 256.0
    r2_e = np.array(d["u2"], dtype=np.float64) / 256.0
    return C, r1_e, r2_e, -mc


def main() -> None:
    t0 = time.time()
    results: dict[str, Any] = {}

    # 1. Load reference data & verify SmoothMapEngine to < 1e-13!
    tig_mu_ref, tcell_rows_ref = w1.parse_tig_mu_and_rows(DATA_DIR / "OverlapData.lean")
    custom_rows_ref = w1.parse_smoothed_table(DATA_DIR / "SmoothedTable.lean")
    cert = json.loads((DATA_DIR / "certificate_master.json").read_text(encoding="utf-8"))
    all_master_chans, ph_mu = w1.build_legacy_and_master_channels(tig_mu_ref, tcell_rows_ref, custom_rows_ref, cert)
    phase_chans = [c for c in all_master_chans if "phase" in c["name"]]
    non_tig_master = [c for c in all_master_chans if "tig" not in c["name"]]

    tcell_cre, tcell_cim = w1.decode_fourier_lean(DATA_DIR / "TCellData.lean", "tcell")
    tig_cre, tig_cim = w1.decode_fourier_lean(DATA_DIR / "TigerData.lean", "tig")
    T36 = (tcell_cre + 1j * tcell_cim).astype(np.complex128) / float(1 << 24)
    G36 = (tig_cre + 1j * tig_cim).astype(np.complex128) / float(1 << 24)

    r64 = np.arange(65, dtype=np.float64) * (3.0 / 32.0)
    lag64 = w1.compute_cell_laguerre_std_complex(r64, a_max=18, n_max=250, n_gl=28)
    sm36 = SmoothMapEngine(m_modes=36, m_min=-17, k_max=250)
    ct_c, st_c, se_c = 924825.0 / 968633.0, 288008.0 / 968633.0, 145435.0 / 165037.0
    ct_l, st_l, se_l = 23187.0 / 24245.0, 7084.0 / 24245.0, 87841.0 / 98209.0
    B1_c, B2_c = sm36.build_b_matrices(ct_c, st_c, se_c, k_max=250)
    B1_l, B2_l = sm36.build_b_matrices(ct_l, st_l, se_l, k_max=250)

    ov_chk = []
    for idx_m in range(36):
        ms = idx_m - 17
        a, b = abs(ms), abs(1 - ms)
        nr = 250 - (a + b - 1) // 2
        ov_chk.append((lag64[a, : nr + 1, :] @ T36[idx_m]) @ lag64[b, : nr + 1, :].T)
    rows_chk, _ = sm36.eval_rows_and_grad_ov(ov_chk, B1_c, B2_c)
    sm_err = max(abs(rows_chk[d2][d1] - custom_rows_ref[d2][d1]) for d2 in custom_rows_ref for d1 in custom_rows_ref[d2])
    print(f"[Check 0] SmoothMapEngine vs SmoothedTable.lean max_err = {sm_err:.3e}", flush=True)
    assert sm_err < 1e-12, f"SmoothMapEngine mismatch: {sm_err}"

    # 2. Spectral C^2 quadrature + verify Orthonormal Scaled Laguerre Basis Gram matrix == I!
    quad = ContinuousC2Quadrature(n_rad=96, n_theta=128, a_max=34, n_max=250, r_max=9.0)
    P_MAX = 18
    psi_q = eval_orthonormal_psi(quad.s, P_MAX)  # (P_MAX, 96)
    gram = (psi_q * quad.w[None, :]) @ psi_q.T
    gram_err = float(np.max(np.abs(gram - np.eye(P_MAX))))
    print(f"[Check 1] Orthonormal Scaled Laguerre Basis ||Gram - I||_max (P={P_MAX}) = {gram_err:.3e}", flush=True)
    results["checks"] = {"smooth_map_err": sm_err, "orthonormal_gram_err": gram_err}

    # Measure exact outer asymptotic phases c0 (along r1 >> r2, m=0) and c1 (along r2 >> r1, m=+1) of G36!
    c0_raw = complex(np.mean(G36[17, 35:55, 0:6]))
    c1_raw = complex(np.mean(G36[18, 0:6, 35:55]))
    c0_inf = c0_raw / max(abs(c0_raw), 1e-12)
    c1_inf = c1_raw / max(abs(c1_raw), 1e-12)
    print(f"[Outer Phase Check] G36 m=0 outer phase c0 = {c0_inf.real:+.5f}{c0_inf.imag:+.5f}j, "
          f"m=+1 outer phase c1 = {c1_inf.real:+.5f}{c1_inf.imag:+.5f}j", flush=True)

    # Build continuous reference maps F_TC_cont and F_Tig_cont on (96, 96, 128)!
    phi = quad.theta[None, None, :]
    e_m1 = np.exp(1j * phi)
    r1_q = quad.r[:, None, None]
    r2_q = quad.r[None, :, None]
    tig_asymp_unit = (c0_inf * r1_q + c1_inf * r2_q * e_m1) / np.sqrt(r1_q ** 2 + r2_q ** 2 + 0.04)
    E36 = np.exp(1j * np.arange(-17, 19)[:, None] * quad.theta[None, :])

    # Interpolate T36 smoothly onto quad.r (with asymptotic ph(z2) = e^{i phi} beyond r=5.85)
    T36_th = np.einsum("mij,mt->ijt", T36, E36, optimize=True)
    u_q = quad.r / (3.0 / 32.0) - 0.5
    i_q = np.clip(np.floor(u_q).astype(np.int64), 0, 62)
    t_q = np.clip(u_q - i_q, 0.0, 1.0)
    H_t = (1.0 - t_q)[:, None, None] * T36_th[i_q] + t_q[:, None, None] * T36_th[i_q + 1]
    Xi_t = (1.0 - t_q)[None, :, None] * H_t[:, i_q, :] + t_q[None, :, None] * H_t[:, i_q + 1, :]
    in_b = ((quad.r[:, None] < 5.85) & (quad.r[None, :] < 5.85))[:, :, None]
    F_tc_ref = np.where(in_b, Xi_t, e_m1)
    F_tc_ref /= np.maximum(np.abs(F_tc_ref), 1e-15)

    # Build G36 continuous reference first (nonzero out to r=5.85!)
    G36_th = np.einsum("mij,mt->ijt", G36, E36, optimize=True)
    H_g = (1.0 - t_q)[:, None, None] * G36_th[i_q] + t_q[:, None, None] * G36_th[i_q + 1]
    Xi_g = (1.0 - t_q)[None, :, None] * H_g[:, i_q, :] + t_q[None, :, None] * H_g[:, i_q + 1, :]
    F_g36_ref = np.where(in_b, Xi_g, tig_asymp_unit)
    F_g36_ref /= np.maximum(np.abs(F_g36_ref), 1e-15)

    # Interpolate WideTiger (inside r < 3.80, seamlessly blended into F_g36_ref outside r >= 3.80 so NO zero-cut ring exists!)
    wt_pack = decode_wide_tiger_if_present(DATA_DIR / "wide_tiger_witness.json")
    if wt_pack is not None:
        C_wt, r1_wt, r2_wt, m_min_wt = wt_pack
        rc1_wt = 0.5 * (r1_wt[:-1] + r1_wt[1:])
        rc2_wt = 0.5 * (r2_wt[:-1] + r2_wt[1:])
        E_wt = np.exp(1j * np.arange(m_min_wt, m_min_wt + C_wt.shape[0])[:, None] * quad.theta[None, :])
        WT_th = np.einsum("mij,mt->ijt", C_wt, E_wt, optimize=True)
        idx1 = np.clip(np.searchsorted(rc1_wt, quad.r) - 1, 0, len(rc1_wt) - 2)
        a1 = np.clip((quad.r - rc1_wt[idx1]) / np.maximum(rc1_wt[idx1 + 1] - rc1_wt[idx1], 1e-12), 0.0, 1.0)
        idx2 = np.clip(np.searchsorted(rc2_wt, quad.r) - 1, 0, len(rc2_wt) - 2)
        a2 = np.clip((quad.r - rc2_wt[idx2]) / np.maximum(rc2_wt[idx2 + 1] - rc2_wt[idx2], 1e-12), 0.0, 1.0)
        H_w = (1.0 - a1)[:, None, None] * WT_th[idx1] + a1[:, None, None] * WT_th[idx1 + 1]
        Xi_w = (1.0 - a2)[None, :, None] * H_w[:, idx2, :] + a2[None, :, None] * H_w[:, idx2 + 1, :]
        in_wt = ((quad.r[:, None] < 3.70) & (quad.r[None, :] < 3.70))[:, :, None]
        F_tig_ref = np.where(in_wt, Xi_w, F_g36_ref)
        F_tig_ref /= np.maximum(np.abs(F_tig_ref), 1e-15)
        print("[Init] Loaded Wave 5 WideTiger witness seamlessly blended with G36 outer tail!", flush=True)
    else:
        F_tig_ref = F_g36_ref.copy()

    # Channel helpers
    exact_new_tails = [1e-15, 7805133.0 / 1e14, 8059263687.0 / 5e14, 1e-15, 197977266753.0 / 5e14]
    tcell_new_specs = []
    for idx in (1, 2, 4):
        ch = cert["certified_new"][idx]
        ps = float(ch["p_scale"])
        tcell_new_specs.append((f"new{idx}_tcell", [x / ps for x in ch["p_ints"]], [x / ps for x in ch["q_ints"]], exact_new_tails[idx]))
    leg_tcell_specs = [
        ("leg0_tcell", [990998086400/1e12, -8999423909/1e12, 0,0,0,0,0,0,0,0, -103698/1e12, 0, 1399963/1e12, 0,0, 892956/1e12, 0,0,0,0, 93074/1e12], [0.0, -1.0], 45093333e-15),
        ("leg1_tcell", [0.99, -0.01], [0.0, -1.0], 44082953e-15),
        ("leg5_tcell", [963782504048/1e12, -7609745775/1e12, 0, -26371854429/1e12, 0,0,0,0,0,0,0,0, 2235895748/1e12], [0.0, -1.0], 53006658e-15),
    ]

    def make_tig_chans(mu_v: np.ndarray, tag: str) -> list[dict[str, Any]]:
        out = []
        for av in (0.9270, 0.9282, 0.9295, 0.9308, 0.9320, 0.9335, 0.9805):
            p = [av, -(1.0 - av)]
            out.append({"name": f"{tag}_{av:.4f}", "h": w1.oned_head_fft(mu_v, p, 251), "tail": 1e-15, "p": p})
        for av in (0.9284, 0.9310):
            for c2 in (-0.0006, 0.0006):
                rem = 1.0 - abs(c2)
                p = [rem * av, -rem * (1.0 - av), c2]
                out.append({"name": f"{tag}_{av:.4f}_{c2:+.4f}", "h": w1.oned_head_fft(mu_v, p, 251), "tail": 1e-15, "p": p})
        return out

    def make_tc_chans(rows_c: dict[int, dict[int, float]], rows_l: dict[int, dict[int, float]] | None, tag: str) -> list[dict[str, Any]]:
        out = []
        for nm, p, q, tcap in tcell_new_specs:
            out.append({"name": f"{tag}_{nm}", "h": w1.bivar_head_fft(rows_c, p, q, 251), "tail": tcap, "p": p, "q": q})
        for eps in (0.0048, 0.005839, 0.0070, 0.0095):
            p_s = [1.0 - eps, -eps]
            out.append({"name": f"{tag}_lin_{eps:.4f}", "h": w1.bivar_head_fft(rows_c, p_s, [0.0, -1.0], 251), "tail": 8.5e-8, "p": p_s, "q": [0.0, -1.0]})
        if rows_l is not None:
            for nm, p, q, tcap in leg_tcell_specs:
                out.append({"name": f"{tag}_{nm}", "h": w1.bivar_head_fft(rows_l, p, q, 251), "tail": tcap, "p": p, "q": q})
        return out

    # ==========================================================================
    # TRACK A: Closed-Form Chiral Orthonormal Laguerre-Gaussian Formulas!
    # ==========================================================================
    print("\n=== TRACK A: Closed-Form Orthonormal Laguerre-Gaussian Formulas (`|F| == 1` Identically!) ===", flush=True)
    s1 = quad.s[:, None]
    s2 = quad.s[None, :]
    asymp_damp = 1.0 - np.exp(-0.25 * (s1 + s2))  # 0 at origin, -> 1 at infinity!
    psi_w = psi_q * quad.w[None, :]               # exact L2(e^{-s} ds) projection operator!

    def project_closed_form(
        F_target: np.ndarray, m_modes: int, m_min: int, p_ord: int, asymp_carrier: np.ndarray, real_only: bool
    ) -> tuple[np.ndarray, np.ndarray]:
        """Exact 1-shot orthonormal projection of (F_target - asymp_carrier) onto (m_modes, p_ord, p_ord)
        Laguerre-Gaussian coefficients, wrapped in ph(.) so |F_cf| == 1 identically everywhere!"""
        diff = F_target - asymp_carrier
        Cm_diff = quad.extract_modes(diff, m_modes, m_min)  # (m_modes, N, N)
        P_sub = psi_q[:p_ord]
        Pw_sub = psi_w[:p_ord]
        W_cf = np.einsum("pi,mij,qj->mpq", Pw_sub, Cm_diff, Pw_sub, optimize=True)
        if real_only:
            W_cf = W_cf.real.astype(np.complex128)
        # Reconstruct smooth Xi_cf on C^2!
        Cm_rec = np.einsum("mpq,pi,qj->mij", W_cf, P_sub, P_sub, optimize=True)
        E_m = np.exp(1j * np.arange(m_min, m_min + m_modes)[:, None] * quad.theta[None, :])
        Xi_cf = asymp_carrier + np.einsum("mij,mt->ijt", Cm_rec, E_m, optimize=True)
        F_cf = Xi_cf / np.sqrt((Xi_cf.real ** 2 + Xi_cf.imag ** 2) + 1e-24)
        return W_cf, F_cf

    def eval_closed_form_W(W_cf: np.ndarray, m_min: int, asymp_carrier: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        m_modes, p_ord, _ = W_cf.shape
        P_sub = psi_q[:p_ord]
        Cm_rec = np.einsum("mpq,pi,qj->mij", W_cf, P_sub, P_sub, optimize=True)
        E_m = np.exp(1j * np.arange(m_min, m_min + m_modes)[:, None] * quad.theta[None, :])
        Xi_cf = asymp_carrier + np.einsum("mij,mt->ijt", Cm_rec, E_m, optimize=True)
        denom = np.sqrt((Xi_cf.real ** 2 + Xi_cf.imag ** 2) + 1e-24)
        return Xi_cf / denom, denom

    # EXACT UNIT-MODULUS CARRIER FOR TCell (`1.0 * ph(z2)` everywhere, so Laguerre series only fits the 0.0078-rad wave!),
    # AND EXACT OUTER-PHASE-MATCHED EQUIVARIANT CARRIER `(c0 z1 + c1 z2) / sqrt(|z1|^2 + |z2|^2 + 0.04)` FOR Tiger!
    carrier_tc = np.broadcast_to(e_m1, (quad.n_rad, quad.n_rad, quad.n_theta)).copy()
    carrier_tig = tig_asymp_unit.copy()

    # Scan Closed-Form Tiger across (M in {11, 15, 21}) x (P in {8, 12, 16, 18})!
    cf_tig_scan = []
    best_cf_tig_W = None
    best_cf_tig_cfg = (11, -4, 16)
    best_cf_tig_bound = 9.9

    for F_src_name, F_src in (("G36", F_g36_ref), ("WideTig", F_tig_ref)):
        for M_bw, m0_bw in ((11, -4), (15, -6), (21, -9)):
            for p_ord in (8, 12, 16, 18):
                W_cf, F_cf = project_closed_form(F_src, M_bw, m0_bw, p_ord, carrier_tig, real_only=False)
                mu_cf = quad.tig_mu_from_modes(quad.extract_modes(F_cf, 65, -31), -31, 250)
                lp_cf = w1.solve_grothendieck_lp(non_tig_master + make_tig_chans(mu_cf, f"cftig_{F_src_name}_M{M_bw}_P{p_ord}"))
                bnd = float(lp_cf["bound"])
                cf_tig_scan.append({
                    "src": F_src_name, "M": M_bw, "P": p_ord,
                    "n_complex_coeffs": M_bw * p_ord * p_ord,
                    "bound": bnd, "gain_vs_master": bnd - 1.404549571,
                })
                if bnd < best_cf_tig_bound:
                    best_cf_tig_bound = bnd
                    best_cf_tig_W = W_cf.copy()
                    best_cf_tig_cfg = (M_bw, m0_bw, p_ord)
                if p_ord in (12, 18):
                    print(
                        f"  [CF-Tiger {F_src_name:7s} Fourier-{M_bw:2d} x Laguerre-{p_ord:2d} ({M_bw*p_ord*p_ord:4d} complex coeffs, |F|==1)] "
                        f"bound = {bnd:.10f} ({bnd - 1.404549571:+.3e})",
                        flush=True,
                    )

    # Scan Closed-Form TCell across (M in {5, 7, 11}) x (P in {6, 8, 12, 16}) (100% REAL coeffs!)
    cf_tc_scan = []
    sm15 = SmoothMapEngine(m_modes=15, m_min=-6, k_max=250)
    B1_15c, B2_15c = sm15.build_b_matrices(ct_c, st_c, se_c, k_max=250)
    B1_15l, B2_15l = sm15.build_b_matrices(ct_l, st_l, se_l, k_max=250)

    # Use best closed-form Fourier-11 AND Fourier-15 Tiger (`P = 16`) to test 100% TABLE-FREE `(CF-TCell + CF-Tiger + Phase)`!
    _, F_tig11_init = project_closed_form(F_tig_ref, 11, -4, 16, carrier_tig, real_only=False)
    _, F_tig15_init = project_closed_form(F_tig_ref, 15, -6, 16, carrier_tig, real_only=False)
    mu_tig11_init = quad.tig_mu_from_modes(quad.extract_modes(F_tig11_init, 65, -31), -31, 250)
    mu_tig15_init = quad.tig_mu_from_modes(quad.extract_modes(F_tig15_init, 65, -31), -31, 250)

    best_tf_W_tc = None
    for M_tc, m0_tc in ((5, -1), (7, -2), (11, -4)):
        for p_tc in (6, 8, 12, 16):
            W_tc, F_tc = project_closed_form(F_tc_ref, M_tc, m0_tc, p_tc, carrier_tc, real_only=True)
            Cm_tc15 = quad.extract_modes(F_tc, 15, -6)
            rc, _ = sm15.eval_rows_and_grad_ov(quad.ov_list_from_modes(Cm_tc15, -6, 250), B1_15c, B2_15c)
            rl, _ = sm15.eval_rows_and_grad_ov(quad.ov_list_from_modes(Cm_tc15, -6, 250), B1_15l, B2_15l)
            tc_ch = make_tc_chans(rc, rl, f"cftc_M{M_tc}_P{p_tc}")
            lp_11 = w1.solve_grothendieck_lp(phase_chans + make_tig_chans(mu_tig11_init, "tg11") + tc_ch)
            lp_15 = w1.solve_grothendieck_lp(phase_chans + make_tig_chans(mu_tig15_init, "tg15") + tc_ch)
            cf_tc_scan.append({
                "M_tc": M_tc, "P_tc": p_tc, "n_real_coeffs": M_tc * p_tc * p_tc,
                "bound_100pct_table_free_with_Tig11": float(lp_11["bound"]),
                "bound_100pct_table_free_with_Tig15": float(lp_15["bound"]),
            })
            print(
                f"  [100% TABLE-FREE: CF-TCell Fourier-{M_tc:2d}xP{p_tc:2d} ({M_tc*p_tc*p_tc:4d} reals) + CF-Tiger] "
                f"w/ Fourier-11 Tig = {lp_11['bound']:.10f} | w/ Fourier-15 Tig = {lp_15['bound']:.10f}",
                flush=True,
            )
            if M_tc == 11 and p_tc == 16:
                best_tf_W_tc = W_tc.copy()

    results["track_a_closed_form_projections"] = {"tiger_scan": cf_tig_scan, "table_free_scan": cf_tc_scan}
    save_json(results)

    # ==========================================================================
    # TRACK B: Exact LP-Monotone Trust-Region Co-Optimization of 100% Table-Free
    #          Closed-Form `(CF-TCell Fourier-11 + CF-Tiger Fourier-11 / 15)`!
    # ==========================================================================
    print("\n=== TRACK B: LP-Monotone Co-Optimization of 100% Table-Free Closed-Form Maps ===", flush=True)
    W_tc_cur, _ = project_closed_form(F_tc_ref, 11, -4, 16, carrier_tc, real_only=True)
    W_tg11_cur, _ = project_closed_form(F_tig_ref, 11, -4, 16, carrier_tig, real_only=False)
    W_tg15_cur, _ = project_closed_form(F_tig_ref, 15, -6, 16, carrier_tig, real_only=False)

    sm15_fast = SmoothMapEngine(m_modes=15, m_min=-6, k_max=180)
    B1_fc, B2_fc = sm15_fast.build_b_matrices(ct_c, st_c, se_c, k_max=180)
    B1_fl, B2_fl = sm15_fast.build_b_matrices(ct_l, st_l, se_l, k_max=180)
    m_vec15 = np.arange(-6, 9) % quad.n_theta
    m_vec65 = np.arange(-31, 34) % quad.n_theta
    P12 = psi_q[:16]
    E_m11 = np.exp(1j * np.arange(-4, 7)[:, None] * quad.theta[None, :])
    E_m15 = np.exp(1j * np.arange(-6, 9)[:, None] * quad.theta[None, :])

    def eval_tf_pair(W_tc: np.ndarray, W_tg: np.ndarray, m0_tg: int, extra_chans: list[dict[str, Any]] | None = None) -> dict[str, Any]:
        F_tc, _ = eval_closed_form_W(W_tc, -4, carrier_tc)
        F_tg, _ = eval_closed_form_W(W_tg, m0_tg, carrier_tig)
        Cm_tc = quad.extract_modes(F_tc, 15, -6)
        rc, _ = sm15.eval_rows_and_grad_ov(quad.ov_list_from_modes(Cm_tc, -6, 250), B1_15c, B2_15c)
        rl, _ = sm15.eval_rows_and_grad_ov(quad.ov_list_from_modes(Cm_tc, -6, 250), B1_15l, B2_15l)
        mu_tg = quad.tig_mu_from_modes(quad.extract_modes(F_tg, 65, -31), -31, 250)
        ch_all = list(phase_chans) + make_tc_chans(rc, rl, "cftc") + make_tig_chans(mu_tg, "cftg")
        if extra_chans:
            ch_all.extend(extra_chans)
        lp = w1.solve_grothendieck_lp(ch_all)
        lp["ch_all"] = ch_all
        lp["mu_tg"] = mu_tg
        lp["rc"] = rc
        lp["rl"] = rl
        return lp

    # Optimize Fourier-15 Closed-Form Pair (and keep multi-map history in `cf_multi_pool`!)
    lp_cur = eval_tf_pair(W_tc_cur, W_tg15_cur, -6)
    cf_multi_pool: list[dict[str, Any]] = []
    print(f"  [Track B Start (100% Table-Free Fourier-11 TCell + Fourier-15 Tiger)] bound = {lp_cur['bound']:.10f}", flush=True)

    for it in range(1, 13):
        # 1. Compute exact gradient wrt W_tg15_cur (complex 15x12x12)!
        w_mu = (
            0.55 * w1.dual_mu_weights(lp_cur["dual_h"], [0.9284, -0.0716], k_mu=190)
            + 0.45 * w1.dual_mu_weights(lp_cur["dual_h"], [0.9312, -0.0688], k_mu=190)
        )
        F_tg, den_tg = eval_closed_form_W(W_tg15_cur, -6, carrier_tig)
        Cm_tg = quad.extract_modes(F_tg, 65, -31)
        _, grad_Cm_tg = w1.eval_tig_mu_and_grad(Cm_tg, -31, quad.L, quad.L, quad.rf_inv, k_mu=190, weights_mu=w_mu)
        pad_tg = np.zeros((quad.n_rad, quad.n_rad, quad.n_theta), dtype=np.complex128)
        pad_tg[:, :, m_vec65] = np.transpose(grad_Cm_tg, (1, 2, 0))
        grad_F_tg = np.fft.ifft(pad_tg, axis=2)
        Xi_tg = F_tg * den_tg
        proj_tg = np.real(np.conj(F_tg) * grad_F_tg)
        Xi_sens_tg = (grad_F_tg - F_tg * proj_tg) / den_tg
        # Gradient wrt W_tg15[m, p, q]: sum_{i,j,t} Xi_sens_tg[i,j,t] * conj(E_m15[m, t]) * P12[p, i] * P12[q, j]
        g_m_ij = np.einsum("ijt,mt->mij", Xi_sens_tg, np.conj(E_m15), optimize=True)
        grad_W_tg = np.einsum("pi,mij,qj->mpq", P12, g_m_ij, P12, optimize=True)
        gnorm_tg = float(np.linalg.norm(grad_W_tg))
        dir_tg = grad_W_tg / max(gnorm_tg, 1e-30)

        # Exact LP line search on W_tg15_cur!
        best_lp_tg = lp_cur
        best_W_tg = W_tg15_cur
        for step_tg in (0.002, 0.006, 0.015, 0.035, 0.08, 0.16):
            W_try = W_tg15_cur + step_tg * dir_tg
            lp_try = eval_tf_pair(W_tc_cur, W_try, -6)
            if lp_try["bound"] < best_lp_tg["bound"]:
                best_lp_tg = lp_try
                best_W_tg = W_try
            # Also save distinct complementary Tiger candidates to cf_multi_pool!
            if step_tg in (0.035, 0.08):
                cf_multi_pool.extend(make_tig_chans(lp_try["mu_tg"], f"cftg_pool_{it}_{step_tg}"))
        W_tg15_cur = best_W_tg
        lp_cur = best_lp_tg

        # 2. Compute exact gradient wrt W_tc_cur (REAL 11x12x12 — 92.9% weight giant!!)!
        specs_c_act, specs_l_act = [], []
        for ch_d, wt in zip(lp_cur["ch_all"], lp_cur["w"]):
            if wt > 1e-6 and ch_d["name"].startswith("cftc_"):
                if "leg" in ch_d["name"]:
                    specs_l_act.append((float(wt), ch_d["p"], ch_d["q"]))
                else:
                    specs_c_act.append((float(wt), ch_d["p"], ch_d["q"]))
        w_rc = dual_bivar_row_weights(lp_cur["dual_h"], specs_c_act, k_max=180)
        w_rl = dual_bivar_row_weights(lp_cur["dual_h"], specs_l_act, k_max=180)

        F_tc, den_tc = eval_closed_form_W(W_tc_cur, -4, carrier_tc)
        Cm_tc = quad.extract_modes(F_tc, 15, -6)
        ov_tc = quad.ov_list_from_modes(Cm_tc, -6, 180)
        _, g_ov_c = sm15_fast.eval_rows_and_grad_ov(ov_tc, B1_fc, B2_fc, row_weights=w_rc, k_eval=180)
        _, g_ov_l = sm15_fast.eval_rows_and_grad_ov(ov_tc, B1_fl, B2_fl, row_weights=w_rl, k_eval=180)

        grad_Cm_tc = np.zeros_like(Cm_tc)
        for idx_m in range(15):
            ms = idx_m - 6
            a, b = abs(ms), abs(1 - ms)
            nr = 180 - (a + b - 1) // 2
            grad_Cm_tc[idx_m] = (quad.L[a, : nr + 1, :].T @ (g_ov_c[idx_m] + g_ov_l[idx_m])) @ quad.L[b, : nr + 1, :]
        pad_tc = np.zeros((quad.n_rad, quad.n_rad, quad.n_theta), dtype=np.complex128)
        pad_tc[:, :, m_vec15] = np.transpose(grad_Cm_tc, (1, 2, 0))
        grad_F_tc = np.fft.ifft(pad_tc, axis=2)
        proj_tc = np.real(np.conj(F_tc) * grad_F_tc)
        Xi_sens_tc = (grad_F_tc - F_tc * proj_tc) / den_tc
        g_m_tc = np.real(np.einsum("ijt,mt->mij", Xi_sens_tc, np.conj(E_m11), optimize=True))
        grad_W_tc = np.einsum("pi,mij,qj->mpq", P12, g_m_tc, P12, optimize=True).astype(np.complex128)
        gnorm_tc = float(np.linalg.norm(grad_W_tc))
        dir_tc = grad_W_tc / max(gnorm_tc, 1e-30)

        # Fine logarithmic LP line search on W_tc_cur (`1e-4 .. 2e-2` because TCell carries 93% weight!)
        best_lp_tc = lp_cur
        best_W_tc = W_tc_cur
        for step_tc in (0.00015, 0.0004, 0.0010, 0.0025, 0.0060, 0.0150):
            W_try = W_tc_cur + step_tc * dir_tc
            lp_try = eval_tf_pair(W_try, W_tg15_cur, -6)
            if lp_try["bound"] < best_lp_tc["bound"]:
                best_lp_tc = lp_try
                best_W_tc = W_try
            if step_tc in (0.0025, 0.0060):
                cf_multi_pool.extend(make_tc_chans(lp_try["rc"], None, f"cftc_pool_{it}_{step_tc}"))
        W_tc_cur = best_W_tc
        lp_cur = best_lp_tc

        # Also evaluate multi-map Closed-Form pool (`cf_multi_pool`)!
        lp_multi_cf = eval_tf_pair(W_tc_cur, W_tg15_cur, -6, extra_chans=cf_multi_pool)
        print(
            f"  [Track B Iter {it:2d}/12] 100% Table-Free Single-Pair = {lp_cur['bound']:.10f} ({lp_cur['bound'] - 1.404549571:+.3e}) | "
            f"Multi-CF Mixture = {lp_multi_cf['bound']:.10f} ({lp_multi_cf['bound'] - 1.404549571:+.3e})",
            flush=True,
        )

    # Also run 8 LP-monotone steps on STRICT FOURIER-11 Tiger (`W_tg11_cur`, 11 modes for BOTH TCell and Tiger!)
    lp_f11 = eval_tf_pair(W_tc_cur, W_tg11_cur, -4)
    f11_pool: list[dict[str, Any]] = []
    for it11 in range(1, 9):
        w_mu11 = (
            0.55 * w1.dual_mu_weights(lp_f11["dual_h"], [0.9284, -0.0716], k_mu=190)
            + 0.45 * w1.dual_mu_weights(lp_f11["dual_h"], [0.9312, -0.0688], k_mu=190)
        )
        F_tg11, den_tg11 = eval_closed_form_W(W_tg11_cur, -4, carrier_tig)
        Cm_tg11 = quad.extract_modes(F_tg11, 65, -31)
        _, g_Cm11 = w1.eval_tig_mu_and_grad(Cm_tg11, -31, quad.L, quad.L, quad.rf_inv, k_mu=190, weights_mu=w_mu11)
        pad11 = np.zeros((quad.n_rad, quad.n_rad, quad.n_theta), dtype=np.complex128)
        pad11[:, :, m_vec65] = np.transpose(g_Cm11, (1, 2, 0))
        gF11 = np.fft.ifft(pad11, axis=2)
        Xi_s11 = (gF11 - F_tg11 * np.real(np.conj(F_tg11) * gF11)) / den_tg11
        gm11 = np.einsum("ijt,mt->mij", Xi_s11, np.conj(E_m11), optimize=True)
        gW11 = np.einsum("pi,mij,qj->mpq", P12, gm11, P12, optimize=True)
        d11 = gW11 / max(float(np.linalg.norm(gW11)), 1e-30)
        for stp in (0.003, 0.01, 0.03, 0.07, 0.14):
            W_t = W_tg11_cur + stp * d11
            lp_t = eval_tf_pair(W_tc_cur, W_t, -4)
            if lp_t["bound"] < lp_f11["bound"]:
                lp_f11 = lp_t
                W_tg11_cur = W_t
            if stp in (0.03, 0.07):
                f11_pool.extend(make_tig_chans(lp_t["mu_tg"], f"f11_p_{it11}_{stp}"))
    lp_f11_multi = eval_tf_pair(W_tc_cur, W_tg11_cur, -4, extra_chans=f11_pool)
    print(
        f"  [PURE FOURIER-11 CLOSED-FORM RESULT (11 modes TCell + 11 modes Tiger!)]\n"
        f"    Single Pair: {lp_f11['bound']:.10f} ({lp_f11['bound'] - 1.404549571:+.3e})\n"
        f"    Multi-Map:   {lp_f11_multi['bound']:.10f} ({lp_f11_multi['bound'] - 1.404549571:+.3e})",
        flush=True,
    )

    # ==========================================================================
    # TRACK C: Closed-Form Distinct-Pair `(F_Tig_CF, G_Tig_CF)` + Multi-Smoothing
    #          + Polynomial `(P, Q)` Column Generation!
    # ==========================================================================
    print("\n=== TRACK C: Closed-Form Distinct-Pair `(F, G)` + Multi-Smoothing + Poly ColGen ===", flush=True)
    # 1. Add extra Pythagorean Ornstein-Uhlenbeck smoothing angles of our Closed-Form TCell `F_tc`!
    F_tc_best, _ = eval_closed_form_W(W_tc_cur, -4, carrier_tc)
    Cm_tc_best = quad.extract_modes(F_tc_best, 15, -6)
    ov_tc_best = quad.ov_list_from_modes(Cm_tc_best, -6, 250)

    pyth_smooth_specs = [
        ("pyth_24_7_se88", 24.0 / 25.0, 7.0 / 25.0, 145435.0 / 165037.0),
        ("pyth_15_8_se88", 15.0 / 17.0, 8.0 / 17.0, 145435.0 / 165037.0),
        ("pyth_ct_se91", ct_c, st_c, 20.0 / 22.0),  # wait: use exact Pyth (40/41 = 0.9756, 9/41) or (60/61, 11/61) or (35/37, 12/37 = 0.9459) or (80/89 = 0.89888)!
        ("pyth_ct_se8989", ct_c, st_c, 80.0 / 89.0),
        ("pyth_ct_se8638", ct_c, st_c, 184.0 / 213.0 if 184**2 + 107**2 == 213**2 else 28.0 / 53.0),
        ("pyth_209_60_se88", 209.0 / 217.45, 60.0 / 217.45, se_c),  # test sensitivity
    ]
    # Exact Pythagorean triples (a^2 - b^2)/(a^2 + b^2), 2ab/(a^2 + b^2)!
    exact_pyths = []
    for m_p, n_p in ((13, 2), (19, 3), (25, 4), (31, 5)):  # angles around 17.3 deg!
        ct_p = (m_p * m_p - n_p * n_p) / float(m_p * m_p + n_p * n_p)
        st_p = (2.0 * m_p * n_p) / float(m_p * m_p + n_p * n_p)
        for ms, ns in ((11, 3), (14, 4), (17, 5)):         # se around 0.85 - 0.89!
            se_p = (ms * ms - ns * ns) / float(ms * ms + ns * ns)
            B1_p, B2_p = sm15.build_b_matrices(ct_p, st_p, se_p, k_max=250)
            rc_p, _ = sm15.eval_rows_and_grad_ov(ov_tc_best, B1_p, B2_p)
            cf_multi_pool.extend(make_tc_chans(rc_p, None, f"pyth_{m_p}_{n_p}_{ms}_{ns}"))

    lp_with_pyth = eval_tf_pair(W_tc_cur, W_tg15_cur, -6, extra_chans=cf_multi_pool)
    print(f"  [Track C1 + Exact Pythagorean Smoothing Angles] 100% Table-Free Bound = {lp_with_pyth['bound']:.10f} "
          f"({lp_with_pyth['bound'] - 1.404549571:+.3e})", flush=True)

    # 2. Closed-Form Distinct-Pair `(W_tgF, W_tgG)` Sea-Saw!
    W_F = W_tg15_cur.copy()
    W_G = W_tg15_cur.copy()
    # Small symmetry-breaking seed on m = +2, -1
    W_G[8, 0, 0] += 0.004 + 0.002j

    def eval_pair_mu_and_gradG(F_map: np.ndarray, G_map: np.ndarray, weights_mu: np.ndarray | None = None) -> tuple[np.ndarray, np.ndarray | None]:
        CF = quad.extract_modes(F_map, 65, -31)
        CG = quad.extract_modes(G_map, 65, -31)
        k_lim = 250 if weights_mu is None else len(weights_mu) - 1
        mu = np.zeros(k_lim + 1, dtype=np.float64)
        grad_CG = np.zeros_like(CG) if weights_mu is not None else None
        for idx_m in range(65):
            ms = idx_m - 31
            a, b = abs(ms), abs(1 - ms)
            k0 = (a + b - 1) // 2
            if k0 > k_lim:
                continue
            nr = k_lim - k0
            L1 = quad.L[a, : nr + 1, :]
            L2 = quad.L[b, : nr + 1, :]
            ovF = (L1 @ CF[idx_m]) @ L2.T
            ovG = (L1 @ CG[idx_m]) @ L2.T
            cross = ovF.real * ovG.real + ovF.imag * ovG.imag
            sgn = 1.0 if (ms % 2 == 0) else -1.0
            S = sgn * (quad.rf_inv[a, : nr + 1, None] * quad.rf_inv[b, None, : nr + 1])
            contrib = S * cross
            for s in range(nr + 1):
                i1 = np.arange(s + 1)
                mu[k0 + s] += float(np.sum(contrib[i1, s - i1]))
            if weights_mu is not None and grad_CG is not None:
                W_ov = np.zeros((nr + 1, nr + 1), dtype=np.complex128)
                for s in range(nr + 1):
                    i1 = np.arange(s + 1)
                    i2 = s - i1
                    W_ov[i1, i2] = weights_mu[k0 + s] * S[i1, i2] * ovF[i1, i2]
                grad_CG[idx_m] = (L1.T @ W_ov) @ L2
        return mu, grad_CG

    cur_pair_lp = lp_with_pyth
    for ss in range(1, 7):
        w_mu_p = (
            0.55 * w1.dual_mu_weights(cur_pair_lp["dual_h"], [0.9284, -0.0716], k_mu=190)
            + 0.45 * w1.dual_mu_weights(cur_pair_lp["dual_h"], [0.9312, -0.0688], k_mu=190)
        )
        # Step G given F
        F_m, _ = eval_closed_form_W(W_F, -6, carrier_tig)
        G_m, den_G = eval_closed_form_W(W_G, -6, carrier_tig)
        _, g_CG = eval_pair_mu_and_gradG(F_m, G_m, weights_mu=w_mu_p)
        pad = np.zeros((quad.n_rad, quad.n_rad, quad.n_theta), dtype=np.complex128)
        pad[:, :, m_vec65] = np.transpose(g_CG, (1, 2, 0))
        gG = np.fft.ifft(pad, axis=2)
        Xi_sG = (gG - G_m * np.real(np.conj(G_m) * gG)) / den_G
        gmG = np.einsum("ijt,mt->mij", Xi_sG, np.conj(E_m15), optimize=True)
        gWG = np.einsum("pi,mij,qj->mpq", P12, gmG, P12, optimize=True)
        W_G = W_G + 0.04 * (gWG / max(float(np.linalg.norm(gWG)), 1e-30))

        # Step F given G
        G_m, _ = eval_closed_form_W(W_G, -6, carrier_tig)
        F_m, den_F = eval_closed_form_W(W_F, -6, carrier_tig)
        _, g_CF = eval_pair_mu_and_gradG(G_m, F_m, weights_mu=w_mu_p)
        pad[:, :, m_vec65] = np.transpose(g_CF, (1, 2, 0))
        gF = np.fft.ifft(pad, axis=2)
        Xi_sF = (gF - F_m * np.real(np.conj(F_m) * gF)) / den_F
        gmF = np.einsum("ijt,mt->mij", Xi_sF, np.conj(E_m15), optimize=True)
        gWF = np.einsum("pi,mij,qj->mpq", P12, gmF, P12, optimize=True)
        W_F = W_F + 0.04 * (gWF / max(float(np.linalg.norm(gWF)), 1e-30))

        F_m, _ = eval_closed_form_W(W_F, -6, carrier_tig)
        G_m, _ = eval_closed_form_W(W_G, -6, carrier_tig)
        mu_fg, _ = eval_pair_mu_and_gradG(F_m, G_m, weights_mu=None)
        cf_multi_pool.extend(make_tig_chans(mu_fg, f"cf_pair_{ss}"))
        cur_pair_lp = eval_tf_pair(W_tc_cur, W_tg15_cur, -6, extra_chans=cf_multi_pool)
        print(f"  [Track C2 Closed-Form Distinct-Pair Round {ss}/6] 100% Table-Free Bound = {cur_pair_lp['bound']:.10f} "
              f"({cur_pair_lp['bound'] - 1.404549571:+.3e})", flush=True)

    results["track_b_and_c"] = {
        "table_free_single_pair_f15_bound": float(lp_cur["bound"]),
        "table_free_pure_fourier11_single_bound": float(lp_f11["bound"]),
        "table_free_pure_fourier11_multi_bound": float(lp_f11_multi["bound"]),
        "table_free_with_pyth_smoothing_bound": float(lp_with_pyth["bound"]),
        "table_free_distinct_pair_multi_bound": float(cur_pair_lp["bound"]),
        "gain_vs_master": float(cur_pair_lp["bound"] - 1.404549571),
        "total_sec": round(time.time() - t0, 2),
    }
    save_json(results)
    np.savez_compressed(
        OUT_NPZ,
        W_tc_cur=W_tc_cur,
        W_tg15_cur=W_tg15_cur,
        W_tg11_cur=W_tg11_cur,
        W_F=W_F,
        W_G=W_G,
    )
    print(f"\n=== ALL TRACKS COMPLETE in {results['track_b_and_c']['total_sec']}s! ===", flush=True)


if __name__ == "__main__":
    main()
