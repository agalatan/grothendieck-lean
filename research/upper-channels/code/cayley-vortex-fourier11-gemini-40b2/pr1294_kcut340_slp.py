#!/usr/bin/env python3
"""Issue #1294: Unlocked `K_cut = 340` (`1280`-bit `dLag1280`) + `pMax = 72` joint 40-direction
Multi-Kink Subspace Trust-Region SLP campaign (`pr1294_kcut340_slp.py`).

Removes all hardcoded `250`, `251`, `167`, `n_fft = 1024` cutoffs across:
  1. `exact_lag_orth_from_dyad256_k` (`n <= k_max`, `1280`-bit Laguerre cell table via `tools/gen_upper_bivar.py`),
  2. `SmoothMapEngineK` (`max_b = (2 * k_max + 1) // 3`, `k <= k_max`),
  3. `build_chans_k` (exact truncated-product head evaluation via `w2.bivar_head_exact_f`, avoiding
     `n_fft = 2048` wrap-around when high-degree `(p, q)` compositions exceed degree 2047),
  4. `dual_bivar_row_weights_k` (`max_d2 = (2 * k_max + 1) // 3`, `n_fft = 2048` search-gradient
     approximation; candidate acceptance always compares exact truncated products),
  5. `polish_pq_scaled_k` (`k_out = k_cut + 1`, `k_lp >= k_cut + 1`, live `schur_2x2_smoothed_tail_fast`).

Reproducing Issue #1294 (`1.4044804872 -> < 1.40448000`, `K_cut: 250 -> 340` + `pMax: 64 -> 72`):
  Starting directly from PR #1293 (`f2afdf23de636a3f7a5091c71a3c285dbc254d2e`):
  1. Check out the PR #1293 seed revision:
       git worktree add --detach /tmp/grothe-seed-1293 f2afdf23de636a3f7a5091c71a3c285dbc254d2e
  2. Run Wave 12 (`K_cut = 340`, `pMax = 64`, 12 joint 40-direction SLP rounds):
       python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1294_kcut340_slp.py \
         --seed-repo /tmp/grothe-seed-1293 --out-dir /tmp/pr1294_opt \
         --k-cut 340 --p-max 64 --rounds 12 --prefix wave12_kcut340
  3. Run Wave 13 (`K_cut = 340`, `pMax = 72`, 10 joint 40-direction SLP rounds + POCS-600 `SOS-32` + LSB lock-on):
       python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1294_kcut340_slp.py \
         --seed-repo /tmp/grothe-seed-1293 --out-dir /tmp/pr1294_opt \
         --k-cut 340 --p-max 72 --rounds 10 \
         --ckpt /tmp/pr1294_opt/wave12_kcut340_ckpt_joint.npz \
         --specs /tmp/pr1294_opt/wave12_kcut340_ckpt_specs.json \
         --prefix wave13_kcut340_p72
  4. Emit `CayleyTCellData.lean` (`pMax = 72`), `WideTigerData.lean`, and `data/upper-bivar/certificate.json`:
       python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_emit_joint_cert.py \
         --joint-npz /tmp/pr1294_opt/wave13_kcut340_p72_quantized_joint.npz \
         --specs-json /tmp/pr1294_opt/wave13_kcut340_p72_quantized_specs.json \
         --k-cut-cayley 340 --deg-p-cayley 78 --deg-q-cayley 58 --deg-p-tiger 52 \
         --max-shards 360 --repo <target-worktree>

Agent-ID: gemini-fc45
"""
from __future__ import annotations

import os
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import argparse
import json
import math
from pathlib import Path
import re
import sys
import time
from typing import Any

import numpy as np
from scipy.optimize import linprog

CODE_DIR = Path(__file__).resolve().parent
REPO_ROOT = CODE_DIR.parents[3]
sys.path.insert(0, str(REPO_ROOT / "tools"))
sys.path.insert(0, str(CODE_DIR))

import gen_upper_bivar as gub  # noqa: E402
import pr1277_joint_map_slp as p1277  # noqa: E402
import pr1277_emit_joint_cert as emit_mod  # noqa: E402
import campaign_big_wave1 as w1  # noqa: E402
import campaign_big_wave5_cert as w5  # noqa: E402
import pr1000_wave2_joint_coopt as w2  # noqa: E402
import pr1252_slp_coopt as p1252  # noqa: E402
import pr1257_basis_slp_coopt as p1257  # noqa: E402

S_NL = 1.0e6
HIGHS_OPTS = {"primal_feasibility_tolerance": 1e-10, "dual_feasibility_tolerance": 1e-10}


def exact_lag_orth_from_dyad256_k(u_arr: list[int], a_max: int, k_max: int) -> tuple[np.ndarray, np.ndarray]:
    """Compute exact 1280-bit (`bLag = 192`, `sh_lag_bits = 1088`) Laguerre cell integrals up to `k_max`."""
    mids = gub._lag_mids_dyad256(u_arr, a_max, sh_lag_bits=1088, k_max=k_max, d_bits=1280)
    n_bins = len(u_arr) - 1
    L_orth = np.zeros((a_max + 1, k_max + 1, n_bins), dtype=np.float64)
    sqrt_rf = np.zeros((a_max + 1, k_max + 1), dtype=np.float64)
    for a in range(a_max + 1):
        for n in range(k_max + 1):
            log_srf = 0.5 * (math.lgamma(n + a + 1.0) - math.lgamma(n + 1.0))
            if a <= 18:
                sqrt_rf[a, n] = math.exp(log_srf)
            row_ints = mids[a][n][0]
            out_row = np.empty(n_bins, dtype=np.float64)
            for i, mv in enumerate(row_ints):
                if mv == 0:
                    out_row[i] = 0.0
                else:
                    bl = mv.bit_length()
                    sh = max(0, bl - 53)
                    mant = float(mv >> sh) if sh > 0 else float(mv)
                    out_row[i] = math.exp(math.log(abs(mant)) + (sh - 192) * math.log(2.0) - log_srf) * (
                        1.0 if mv > 0 else -1.0
                    )
            L_orth[a, n] = out_row
    return L_orth, sqrt_rf


class SmoothMapEngineK:
    """Exact forward + adjoint evaluator for `smoothMap(ct, st, se, ce, F)` at arbitrary `k_max`."""

    def __init__(self, m_modes: int, m_min: int, k_max: int):
        self.m_modes = m_modes
        self.m_min = m_min
        self.k_max = k_max
        self.max_b = (2 * k_max + 1) // 3
        self.inv_den: list[np.ndarray] = []
        for idx_m in range(m_modes):
            ms = idx_m + m_min
            a, b = abs(ms), abs(1 - ms)
            k0 = (a + b - 1) // 2
            if k0 > k_max:
                self.inv_den.append(np.zeros((0, 0), dtype=np.float64))
                continue
            nr = k_max - k0
            mat = np.zeros((nr + 1, nr + 1), dtype=np.float64)
            for n1 in range(nr + 1):
                for n2 in range(nr + 1 - n1):
                    s = n1 + n2
                    log_den = (
                        math.lgamma(s + 1.0)
                        - math.lgamma(n1 + 1.0)
                        - math.lgamma(n2 + 1.0)
                        + math.lgamma(s + k0 + 1.0)
                        - math.lgamma(s + 1.0)
                    )
                    mat[n1, n2] = math.exp(-log_den)
            self.inv_den.append(mat)

        self.k_maps: list[tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]] = []
        for k in range(k_max + 1):
            j1_l, j2_l, im_l, n1_l, n2_l = [], [], [], [], []
            for j1 in range(k + 2):
                for j2 in range(k + 1):
                    ms = j1 - j2
                    im = ms - m_min
                    if 0 <= im < m_modes:
                        j1_l.append(j1)
                        j2_l.append(j2)
                        im_l.append(im)
                        n1_l.append(min(j1, j2))
                        n2_l.append(min(k + 1 - j1, k - j2))
            self.k_maps.append((
                np.array(j1_l, dtype=np.int64),
                np.array(j2_l, dtype=np.int64),
                np.array(im_l, dtype=np.int64),
                np.array(n1_l, dtype=np.int64),
                np.array(n2_l, dtype=np.int64),
            ))

    def build_b_matrices(self, ct: float, st: float, se: float) -> tuple[list[np.ndarray], list[np.ndarray]]:
        k_max = self.k_max
        max_b = self.max_b
        u0, u1 = ct, -se * st
        v0, v1 = st, se * ct
        b_tbl: list[list[np.ndarray]] = [[np.empty(0)] * (k_max + 2 - b) for b in range(max_b + 1)]
        cur_v = np.array([1.0], dtype=np.float64)
        for b in range(max_b + 1):
            cur_u = cur_v.copy()
            for a in range(k_max + 2 - b):
                b_tbl[b][a] = cur_u
                cur_u = np.convolve(cur_u, [u1, u0])
            cur_v = np.convolve(cur_v, [v1, v0])
        B1_list: list[np.ndarray] = []
        B2_list: list[np.ndarray] = []
        for k in range(k_max + 1):
            max_p2 = min(max_b, k + 1)
            B1_list.append(np.array([b_tbl[p2][k + 1 - p2] for p2 in range(max_p2 + 1)], dtype=np.float64))
            max_q2 = min(max_b, k_max - k, k)
            B2_list.append(np.array([b_tbl[q2][k - q2] for q2 in range(max_q2 + 1)], dtype=np.float64))
        return B1_list, B2_list

    def eval_rows_and_grad_ov(
        self,
        ov_list: list[np.ndarray],
        B1_list: list[np.ndarray],
        B2_list: list[np.ndarray],
        row_weights: dict[int, dict[int, float]] | None = None,
    ) -> tuple[dict[int, dict[int, float]], list[np.ndarray] | None]:
        k_max = self.k_max
        max_b = self.max_b
        rows: dict[int, dict[int, float]] = {d2: {} for d2 in range(max_b + 1)}
        g_scaled = [ov_list[im] * self.inv_den[im] if len(self.inv_den[im]) else ov_list[im] for im in range(self.m_modes)]
        grad_g = [np.zeros_like(g) for g in g_scaled] if row_weights is not None else None

        for k in range(k_max + 1):
            j1_a, j2_a, im_a, n1_a, n2_a = self.k_maps[k]
            G_k = np.zeros((k + 2, k + 1), dtype=np.complex128)
            if len(im_a) > 0:
                G_k[j1_a, j2_a] = [g_scaled[im][n1, n2] for im, n1, n2 in zip(im_a, n1_a, n2_a)]
            B1_k = B1_list[k]
            B2_k = B2_list[k]
            M_k = (B1_k @ G_k) @ B2_k.T
            M_sq = M_k.real * M_k.real + M_k.imag * M_k.imag

            max_d2 = min(max_b, k_max - k)
            max_p2 = B1_k.shape[0] - 1
            max_q2 = B2_k.shape[0] - 1
            inv_kp1 = 1.0 / (k + 1.0)
            W_M = np.zeros_like(M_k) if grad_g is not None else None

            for d2 in range(max_d2 + 1):
                d1 = 2 * k + 1 - d2
                if d1 < 0 or d1 + 3 * d2 > 2 * k_max + 1:
                    continue
                p2_lo = max(0, d2 - max_q2)
                p2_hi = min(d2, max_p2)
                val = 0.0
                w_entry = row_weights.get(d2, {}).get(d1, 0.0) if row_weights is not None else 0.0
                for p2 in range(p2_lo, p2_hi + 1):
                    q2 = d2 - p2
                    p1 = k + 1 - p2
                    q1 = k - q2
                    coef = float(math.comb(k + 1, p1) * math.comb(k, q1)) * inv_kp1
                    val += coef * M_sq[p2, q2]
                    if W_M is not None and w_entry != 0.0:
                        W_M[p2, q2] += (2.0 * w_entry * coef) * M_k[p2, q2]
                rows[d2][d1] = val

            if grad_g is not None and W_M is not None and np.any(W_M):
                grad_Gk = (B1_k.T @ W_M) @ B2_k
                for j1, j2, im, n1, n2 in zip(j1_a, j2_a, im_a, n1_a, n2_a):
                    grad_g[im][n1, n2] += grad_Gk[j1, j2]

        grad_ov = None
        if grad_g is not None:
            grad_ov = [grad_g[im] * self.inv_den[im] if len(self.inv_den[im]) else grad_g[im] for im in range(self.m_modes)]
        return rows, grad_ov


class ExactCayleyAdjointK:
    def __init__(self, u_arr: list[int], p_max: int, k_max: int):
        self.u_arr = list(u_arr)
        self.p_max = p_max
        self.k_max = k_max
        self.n_bins = len(u_arr) - 1
        self.phi32 = p1277.eval_phi32_int(self.u_arr, p_max)
        self.phi_f = self.phi32.astype(np.float64) / float(1 << 32)
        self.L_orth, self.sqrt_rf = exact_lag_orth_from_dyad256_k(self.u_arr, 18, k_max)
        self.sm36 = SmoothMapEngineK(m_modes=36, m_min=-17, k_max=k_max)
        self.n_th = 32
        th = 2.0 * np.pi * np.arange(self.n_th) / float(self.n_th)
        self.cos_r = np.array([np.cos(r * th) for r in range(1, 4)], dtype=np.float64)
        self.sin_r = np.array([np.sin(r * th) for r in range(1, 4)], dtype=np.float64)
        self.fft_v_idx = (np.arange(25) - 12) % self.n_th

    def harm_from_W(self, W_norm: np.ndarray) -> np.ndarray:
        return np.einsum("pi,hpq,qj->hij", self.phi_f, W_norm, self.phi_f, optimize=True)

    def l1_per_cell(self, harm: np.ndarray) -> np.ndarray:
        return np.abs(harm[0]) + 2.0 * np.sum(np.abs(harm[1:]), axis=0)

    def expand_k1(self, harm: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        P_th = (
            harm[0][:, :, None]
            + 2.0 * np.tensordot(harm[1::2], self.cos_r, axes=([0], [0]))
            + 2.0 * np.tensordot(harm[2::2], self.sin_r, axes=([0], [0]))
        )
        P2 = P_th * P_th
        one_m_p2 = 1.0 - P2
        K_th = (one_m_p2 * one_m_p2) + 1j * (2.0 * P_th * one_m_p2)
        fft_k = np.fft.fft(K_th, axis=2) / float(self.n_th)
        C25 = np.transpose(fft_k[:, :, self.fft_v_idx], (2, 0, 1))
        return C25, P_th

    def ov_from_C25(self, C25: np.ndarray) -> list[np.ndarray]:
        ov_list: list[np.ndarray] = []
        for idx_m in range(36):
            ms = idx_m - 17
            a, b = abs(ms), abs(1 - ms)
            nr = self.k_max - (a + b - 1) // 2
            if 6 <= idx_m <= 30:
                orth_ov = (self.L_orth[a, : nr + 1, :] @ C25[idx_m - 6]) @ self.L_orth[b, : nr + 1, :].T
                scale = self.sqrt_rf[a, : nr + 1, None] * self.sqrt_rf[b, None, : nr + 1]
                ov_list.append(orth_ov * scale)
            else:
                ov_list.append(np.zeros((nr + 1, nr + 1), dtype=np.complex128))
        return ov_list

    def backprop_grad_ov_to_W(self, grad_ov: list[np.ndarray], P_th: np.ndarray) -> np.ndarray:
        P2 = P_th * P_th
        dK_dP = -4.0 * P_th * (1.0 - P2) + 1j * (2.0 * (1.0 - 3.0 * P2))
        grad_C25 = np.zeros((25, self.n_bins, self.n_bins), dtype=np.complex128)
        for v in range(25):
            idx_m = v + 6
            ms = idx_m - 17
            a, b = abs(ms), abs(1 - ms)
            nr = self.k_max - (a + b - 1) // 2
            scale = self.sqrt_rf[a, : nr + 1, None] * self.sqrt_rf[b, None, : nr + 1]
            g_orth = grad_ov[idx_m] * scale
            grad_C25[v] = (self.L_orth[a, : nr + 1, :].T @ g_orth) @ self.L_orth[b, : nr + 1, :]

        pad_G = np.zeros((self.n_bins, self.n_bins, self.n_th), dtype=np.complex128)
        pad_G[:, :, self.fft_v_idx] = np.transpose(grad_C25, (1, 2, 0))
        G_th = np.fft.ifft(pad_G, axis=2)
        grad_P = G_th.real * dK_dP.real + G_th.imag * dK_dP.imag

        grad_harm = np.zeros((7, self.n_bins, self.n_bins), dtype=np.float64)
        grad_harm[0] = np.sum(grad_P, axis=2)
        for r in range(3):
            grad_harm[1 + 2 * r] = 2.0 * np.sum(grad_P * self.cos_r[r][None, None, :], axis=2)
            grad_harm[2 + 2 * r] = 2.0 * np.sum(grad_P * self.sin_r[r][None, None, :], axis=2)
        return np.einsum("pi,hij,qj->hpq", self.phi_f, grad_harm, self.phi_f, optimize=True)

    def rows_cont(self, W_norm: np.ndarray, B1: list[np.ndarray], B2: list[np.ndarray]):
        harm = self.harm_from_W(W_norm)
        C25, P_th = self.expand_k1(harm)
        ov = self.ov_from_C25(C25)
        rows, _ = self.sm36.eval_rows_and_grad_ov(ov, B1, B2)
        return rows, ov, P_th

    def rows_quantized(self, W_norm: np.ndarray, B1: list[np.ndarray], B2: list[np.ndarray]):
        s32 = float(1 << 32)
        wm_obj = np.array(
            [[[int(round(float(val) * s32)) for val in row] for row in mat] for mat in W_norm],
            dtype=object,
        )
        h16 = p1277.eval_harm16_int(self.phi32, wm_obj)
        l1 = np.abs(h16[0]) + 2 * np.sum(np.abs(h16[1:]), axis=0)
        assert int(np.max(l1)) <= 65536, f"harmBoundOK exceeded: {int(np.max(l1))}"
        C25, _ = self.expand_k1(h16.astype(np.float64) / 65536.0)
        ov = self.ov_from_C25(C25)
        rows, _ = self.sm36.eval_rows_and_grad_ov(ov, B1, B2)
        return rows, wm_obj


def dual_bivar_row_weights_k(
    dual_h: np.ndarray,
    chan_specs: list[tuple[float, list[float], list[float]]],
    k_max: int,
    n_fft: int = 2048,
) -> dict[int, dict[int, float]]:
    """Fast `n_fft`-point FFT search-gradient approximation to `∂(dual_h · h) / ∂rows[d2][d1]`
    (composed powers above `n_fft - 1` wrap modulo `n_fft`; accepted candidates are verified with
    exact truncated Cauchy products in `build_chans_k` and `polish_pq_scaled_k`)."""
    theta = 2.0 * np.pi * np.arange(n_fft) / n_fft
    z = np.exp(1j * theta)
    k_lp = len(dual_h)
    D_conj = np.zeros(n_fft, dtype=np.complex128)
    for n in range(k_lp):
        if dual_h[n] != 0.0:
            D_conj += dual_h[n] * (z ** (-(2 * n + 1)))

    max_d1 = 2 * k_max + 1
    max_d2 = (2 * k_max + 1) // 3
    out: dict[int, dict[int, float]] = {d2: {} for d2 in range(max_d2 + 1)}

    for mult, p_coeffs, q_coeffs in chan_specs:
        if abs(mult) < 1e-15:
            continue
        pz = np.zeros(n_fft, dtype=np.complex128)
        for l, c in enumerate(p_coeffs):
            if c != 0.0:
                pz += c * (z ** (2 * l + 1))
        qz = np.zeros(n_fft, dtype=np.complex128)
        for l, c in enumerate(q_coeffs):
            if c != 0.0:
                qz += c * (z ** (2 * l + 1))

        p_pows = np.ones((max_d1 + 1, n_fft), dtype=np.complex128)
        for d1 in range(1, max_d1 + 1):
            p_pows[d1] = p_pows[d1 - 1] * pz
        q_pows = np.ones((max_d2 + 1, n_fft), dtype=np.complex128)
        for d2 in range(1, max_d2 + 1):
            q_pows[d2] = q_pows[d2 - 1] * qz

        for d2 in range(max_d2 + 1):
            qd_D = q_pows[d2] * D_conj
            start = 1 - (d2 % 2)
            hi_d1 = min(max_d1, 2 * k_max + 1 - 3 * d2)
            for d1 in range(start, hi_d1 + 1, 2):
                val = mult * float(np.mean((p_pows[d1] * qd_D).real))
                out[d2][d1] = out[d2].get(d1, 0.0) + val
    return out


def polish_pq_scaled_k(
    rows_tbl: dict[int, dict[int, float]],
    ct: float,
    st: float,
    se: float,
    p_init: list[float],
    q_init: list[float],
    other_chs: list[dict[str, Any]],
    k_cut: int = 340,
    deg_p: int = 78,
    deg_q: int = 58,
    steps: int = 12,
    l1_cap: float = 1.0 - 1e-8,
    sparsify_tol: float = 1e-11,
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
    tl_cur, rho_cur = p1277.schur_2x2_smoothed_tail_fast(h_cur, ct, st, se, p, q)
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
            tlt, rhot = p1277.schur_2x2_smoothed_tail_fast(ht, ct, st, se, pn, qn)
            if not (tlt < 0.05):
                continue
            lpt = p1257.solve_lp_exact(other_chs + [{"h": ht, "tail": tlt}], k_lp)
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
    tls, rhos = p1277.schur_2x2_smoothed_tail_fast(hs, ct, st, se, p_sp, q_sp)
    if tls < 0.05 and p1257.solve_lp_exact(other_chs + [{"h": hs, "tail": tls}], k_lp)["D"] >= best_D - 1e-14:
        return {"h": hs, "tail": tls, "rho": rhos, "p": p_sp, "q": q_sp}
    return {"h": h_cur, "tail": tl_cur, "rho": rho_cur, "p": list(p), "q": list(q)}


def _load_seed_from_repo(seed_repo: Path) -> tuple[np.ndarray, np.ndarray, float, float, list[dict[str, Any]]]:
    cert = json.loads((seed_repo / "data/upper-bivar/certificate.json").read_text(encoding="utf-8"))
    p_scale = int(cert["p_scale"])
    cert_chans = cert["certified_new"]
    pyth_init = tuple(int(x) for x in cert_chans[0]["cell_params"])
    cn, sn, _chyp, se, _ce, ehyp = pyth_init
    theta0 = math.atan2(sn, cn)
    eta0 = math.asin(se / float(ehyp))

    txt = (seed_repo / "Grothe/Upper/Rounding/Data/CayleyTCellData.lean").read_text(encoding="utf-8")
    p_max0 = int(re.search(r"def cayleyTCellPMax\s*:\s*Nat\s*:=\s*(\d+)", txt).group(1))
    w_ints = [
        int(x)
        for x in re.findall(
            r"-?\d+",
            re.search(r"def cayleyWMat32\s*:\s*Array \(Array \(Array Int\)\)\s*:=\s*#\[(.*?)\n\]\s*(?=def |theorem )", txt, re.S).group(1),
        )
    ]
    W0 = np.array(w_ints, dtype=np.float64).reshape(7, p_max0, p_max0) / float(1 << 32)

    wt_d = gub._parse_wide_tiger_data(seed_repo / "Grothe/Upper/Rounding/Data/WideTigerData.lean")
    m_modes_wt, n1_wt, n2_wt = wt_d["n_modes"], len(wt_d["u1"]) - 1, len(wt_d["u2"]) - 1
    C0 = (
        np.array(wt_d["cre"], dtype=np.float64).reshape(m_modes_wt, n1_wt, n2_wt)
        + 1j * np.array(wt_d["cim"], dtype=np.float64).reshape(m_modes_wt, n1_wt, n2_wt)
    ) / float(1 << 32)

    specs0: list[dict[str, Any]] = []
    for i, ch in enumerate(cert_chans):
        kind = ch["kind"]
        if kind == "phase":
            continue
        tc = ch["tail_cap"][0] / float(ch["tail_cap"][1])
        sp: dict[str, Any] = {"name": f"{kind}_{i}", "kind": kind, "tail_base": tc, "k_cut": int(ch["K_cut"])}
        sp["p"] = [x / float(p_scale) for x in ch["p_ints"]]
        if kind == "tcell_cayley":
            sp["q"] = [x / float(p_scale) for x in ch["q_ints"]]
        specs0.append(sp)
    return W0, C0, theta0, eta0, specs0


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed-repo", type=Path, default=REPO_ROOT)
    ap.add_argument("--k-cut", type=int, default=340)
    ap.add_argument("--rounds", type=int, default=12)
    ap.add_argument("--p-max", type=int, default=72)
    ap.add_argument("--rng-base", type=int, default=13000)
    ap.add_argument("--deg-p-cayley", type=int, default=78)
    ap.add_argument("--deg-q-cayley", type=int, default=58)
    ap.add_argument("--deg-p-tiger", type=int, default=52)
    ap.add_argument("--max-den", type=int, default=4500)
    ap.add_argument("--n-ang", type=int, default=1024)
    ap.add_argument("--ckpt", type=Path, default=None)
    ap.add_argument("--specs", type=Path, default=None)
    ap.add_argument("--out-dir", type=Path, required=True)
    ap.add_argument("--prefix", type=str, default="wave13_kcut340_p72")
    args = ap.parse_args()

    t0 = time.time()
    seed_repo = args.seed_repo.resolve()
    out_dir = args.out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)
    k_cut = int(args.k_cut)
    k_out = k_cut + 1
    k_lp = max(321, k_out)
    p1257.w2.schur_2x2_smoothed_tail = p1277.schur_2x2_smoothed_tail_fast

    txt = (seed_repo / "Grothe/Upper/Rounding/Data/CayleyTCellData.lean").read_text(encoding="utf-8")
    u_tc = [int(x) for x in re.findall(r"\d+", re.search(r"def cayleyTCellU\s*:\s*Array Nat\s*:=\s*#\[(.*?)\]", txt, re.S).group(1))]
    cay = ExactCayleyAdjointK(u_tc, args.p_max, k_cut)

    r_mid_tc = 0.5 * (np.array(u_tc[:-1]) + np.array(u_tc[1:])) / 256.0
    dr_tc = (np.array(u_tc[1:]) - np.array(u_tc[:-1])) / 256.0
    ridge_outer, ridge_diag = (0.010, 4.0e-4) if args.p_max >= 72 else (0.012, 5.0e-4)
    w_reg_tc = 2.0 * r_mid_tc * np.exp(-r_mid_tc**2) * dr_tc + ridge_outer / len(r_mid_tc)
    G_phi = (cay.phi_f * w_reg_tc[None, :]) @ cay.phi_f.T + ridge_diag * np.eye(args.p_max)
    G_inv = np.linalg.inv(G_phi)

    wt_d = gub._parse_wide_tiger_data(seed_repo / "Grothe/Upper/Rounding/Data/WideTigerData.lean")
    u1_wt, u2_wt = wt_d["u1"], wt_d["u2"]
    n1_wt, n2_wt = len(u1_wt) - 1, len(u2_wt) - 1
    m_modes_wt, m_center_wt, a_max_wt = wt_d["n_modes"], wt_d["m_center"], wt_d["a_max"]
    m_min_wt = -m_center_wt
    L_wt1, _ = p1277.exact_lag_orth_from_dyad256(u1_wt, a_max_wt)
    L_wt2, _ = p1277.exact_lag_orth_from_dyad256(u2_wt, a_max_wt)
    ones_rf_wt = np.ones((a_max_wt + 2, 251), dtype=np.float64)

    if args.ckpt is not None and args.specs is not None:
        d_prev = np.load(args.ckpt.resolve())
        W_prev = d_prev["W_cur"]
        C_tig_cur = d_prev["C_tig_cur"].copy()
        theta_cur = float(d_prev["theta_cur"])
        eta_cur = float(d_prev["eta_cur"])
        raw_specs = json.loads(args.specs.resolve().read_text(encoding="utf-8"))
    else:
        W_prev, C_tig_cur, theta_cur, eta_cur, raw_specs = _load_seed_from_repo(seed_repo)

    pm_prev = W_prev.shape[1]
    assert args.p_max >= pm_prev, f"--p-max ({args.p_max}) must be >= seed/ckpt pMax ({pm_prev})"
    W_cur = np.zeros((7, args.p_max, args.p_max), dtype=np.float64)
    W_cur[:, :pm_prev, :pm_prev] = W_prev
    mu_tig_cur, _ = w1.eval_tig_mu_and_grad(C_tig_cur, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250)

    r_tg1 = np.array(u1_wt, dtype=np.float64) / 256.0
    r_tg2 = np.array(u2_wt, dtype=np.float64) / 256.0
    nz_exist = np.abs(C_tig_cur) > 0
    mask_bool = (w5.build_smart_mask(m_modes_wt, m_min_wt, r_tg1, r_tg2, r_zero=4.20, r2_crit=2.15, r1_crit=3.60, m_keep_outer=30) > 0.5) | nz_exist
    r_max_pbta = math.sqrt(1.0 - 4.0e-7)
    n_ang = int(args.n_ang)
    K_wt = n1_wt * n2_wt

    base_heads_iv, base_tails_q = emit_mod.p1257_load_base_only(seed_repo)
    base_chans = [
        {"name": f"base_{b}", "kind": "base", "h": p1252.ivs_to_float(base_heads_iv[b]), "tail": float(base_tails_q[b])}
        for b in range(6)
    ]

    work_specs = [
        {**sp, "k_cut": (k_cut if sp["kind"] == "tcell_cayley" else 250)}
        for sp in raw_specs
        if sp["kind"] != "phase"
    ]

    def b_mats(th_v: float, et_v: float):
        return cay.sm36.build_b_matrices(math.cos(th_v), math.sin(th_v), math.sin(et_v))

    def build_chans_k(specs, rows_cay, mu_tig, ct_f, st_f, se_f, refresh_tails: bool = True):
        out = list(base_chans)
        upd_specs = []
        for sp in specs:
            kind = sp["kind"]
            if kind == "tcell_cayley":
                hv, _, _ = w2.bivar_head_exact_f(rows_cay, sp["p"], sp["q"], k_out)
                tl = p1277.schur_2x2_smoothed_tail_fast(hv, ct_f, st_f, se_f, sp["p"], sp["q"])[0] if refresh_tails else sp["tail_base"]
                ns = {**sp, "tail_base": tl, "k_cut": k_cut}
                upd_specs.append(ns)
                out.append({**ns, "h": hv, "tail": tl})
            elif kind == "tig_wide32":
                hv = w1.oned_head_fft(mu_tig, sp["p"], k_out=251, n_fft=1024)
                tl = w2.schur_1d_tig_tail(hv, sp["p"])[0] if refresh_tails else sp["tail_base"]
                ns = {**sp, "tail_base": tl, "k_cut": 250}
                upd_specs.append(ns)
                out.append({**ns, "h": hv, "tail": tl})
        return out, upd_specs

    def polish_polys_k(specs, rows_cay, mu_tig, ct_f, st_f, se_f, rounds: int = 2):
        sp_cur = [dict(s) for s in specs]
        for _ in range(rounds):
            chans, sp_cur = build_chans_k(sp_cur, rows_cay, mu_tig, ct_f, st_f, se_f, refresh_tails=True)
            cur_lp = p1257.solve_lp_exact(chans, k_lp)
            cur_D = cur_lp["D"]
            for j, sp in enumerate(sp_cur):
                wj = cur_lp["w"][6 + j]
                if wj < 1e-9:
                    continue
                oth = [chans[k] for k in range(len(chans)) if k != 6 + j]
                if sp["kind"] == "tcell_cayley":
                    dp = args.deg_p_cayley if wj > 0.005 else min(args.deg_p_cayley, 76)
                    dq = args.deg_q_cayley if wj > 0.005 else min(args.deg_q_cayley, 56)
                    res = polish_pq_scaled_k(
                        rows_cay, ct_f, st_f, se_f,
                        p1277.trunc_l1(sp["p"], dp), [0.0] + p1277.trunc_l1(sp["q"][1:], dq - 1),
                        oth, k_cut=k_cut, deg_p=dp, deg_q=dq, steps=12,
                    )
                    cand_sp = {**sp, "p": res["p"], "q": res["q"], "tail_base": res["tail"], "k_cut": k_cut}
                else:
                    res = p1257.polish_1d_scaled(
                        mu_tig, "tig", p1277.trunc_l1(sp["p"], args.deg_p_tiger),
                        oth, deg_p=args.deg_p_tiger, k_cut=250, steps=10,
                    )
                    cand_sp = {**sp, "p": res["p"], "tail_base": res["tail"], "k_cut": 250}
                try_specs = list(sp_cur)
                try_specs[j] = cand_sp
                ch_try, try_specs = build_chans_k(try_specs, rows_cay, mu_tig, ct_f, st_f, se_f, refresh_tails=False)
                lp_try = p1257.solve_lp_exact(ch_try, k_lp)
                if lp_try["D"] > cur_D + 1e-14:
                    sp_cur = try_specs
                    chans = ch_try
                    cur_lp = lp_try
                    cur_D = lp_try["D"]
        return sp_cur

    B1_cur, B2_cur = b_mats(theta_cur, eta_cur)
    rows_c0, _, _ = cay.rows_cont(W_cur, B1_cur, B2_cur)
    chans0, work_specs = build_chans_k(work_specs, rows_c0, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur))
    lp0 = p1257.solve_lp_exact(chans0, k_lp)
    print(
        f"[Zero-shot K_cut={k_cut} in {time.time()-t0:.1f}s] 10-chan Continuous LP = {lp0['bound']:.12f} "
        f"(ch1 tail = {work_specs[1]['tail_base']:.3e})",
        flush=True,
    )

    work_specs = polish_polys_k(work_specs, rows_c0, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur), rounds=3)
    chans0p, work_specs = build_chans_k(work_specs, rows_c0, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur), refresh_tails=False)
    lp0p = p1257.solve_lp_exact(chans0p, k_lp)
    print(f"[After unlocked K_cut={k_cut} poly SLP] Continuous LP = {lp0p['bound']:.12f} (ch1 tail = {work_specs[1]['tail_base']:.3e})", flush=True)

    tr_scales = (0.003, 0.01, 0.03, 0.09, 0.25, 0.55, 1.00)
    rt_mult, ra_mult, eta_max = 0.38, 0.032, 1.56

    for rd in range(1, args.rounds + 1):
        t_rd = time.time()
        B1_cur, B2_cur = b_mats(theta_cur, eta_cur)
        rows_c, ov_c, P_th_c = cay.rows_cont(W_cur, B1_cur, B2_cur)
        chans_cur, work_specs = build_chans_k(work_specs, rows_c, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur))
        lp_cur = p1257.solve_lp_exact(chans_cur, k_lp)

        rng = np.random.default_rng(args.rng_base + rd)
        Hw = np.zeros(k_lp, dtype=np.float64)
        for j, ch in enumerate(chans_cur):
            hj = ch["h"]
            Hw[: len(hj)] += lp_cur["w"][j] * hj
        kink_ks = [k for k in range(1, 96) if abs(Hw[k]) < 3.0e-6][:16]

        dual_list: list[np.ndarray] = [lp_cur["dual_h"][:k_lp].copy()]
        for kk in kink_ks[:8]:
            for sgn in (1.0, -1.0):
                dp = lp_cur["dual_h"][:k_lp].copy()
                dp[kk] = sgn
                dual_list.append(dp)
        while len(dual_list) < 20:
            dp = lp_cur["dual_h"][:k_lp].copy()
            for kk in kink_ks:
                dp[kk] = rng.uniform(-1.0, 1.0)
            dual_list.append(dp)

        cay_js = [j for j, ch in enumerate(chans_cur) if ch["kind"] == "tcell_cayley" and lp_cur["w"][j] > 1e-9]
        chan_specs_cay = [(float(lp_cur["w"][j]), chans_cur[j]["p"], chans_cur[j]["q"]) for j in cay_js]
        n_cay_dirs = 18
        dir_W_list: list[np.ndarray] = []
        J_cay = np.zeros((k_lp, n_cay_dirs), dtype=np.float64)
        eps_c = 1.0e-4
        for s_idx in range(n_cay_dirs):
            rw_s = dual_bivar_row_weights_k(dual_list[s_idx], chan_specs_cay, k_max=k_cut, n_fft=2048)
            _, grad_ov_s = cay.sm36.eval_rows_and_grad_ov(ov_c, B1_cur, B2_cur, row_weights=rw_s)
            gW_s = cay.backprop_grad_ov_to_W(grad_ov_s, P_th_c)
            dW_raw = gW_s if (s_idx % 3 == 2) else np.einsum("ab,hbc,cd->had", G_inv, gW_s, G_inv, optimize=True)
            mx_l1 = float(np.max(cay.l1_per_cell(cay.harm_from_W(dW_raw))))
            dW_norm = dW_raw / max(mx_l1, 1e-30)
            dir_W_list.append(dW_norm)
            r_eps, _, _ = cay.rows_cont(W_cur + eps_c * dW_norm, B1_cur, B2_cur)
            for j in cay_js:
                wt = float(lp_cur["w"][j])
                dh_j = (w1.bivar_head_fft(r_eps, chans_cur[j]["p"], chans_cur[j]["q"], k_out=k_out, n_fft=2048) - chans_cur[j]["h"]) / eps_c
                J_cay[:k_out, s_idx] += wt * dh_j

        tig_js = [j for j, ch in enumerate(chans_cur) if ch["kind"] == "tig_wide32" and lp_cur["w"][j] > 1e-9]
        n_tig_dirs = 20
        D_tig_list: list[np.ndarray] = []
        J_tig = np.zeros((k_lp, n_tig_dirs), dtype=np.float64)
        Cf = C_tig_cur.reshape(m_modes_wt, K_wt)
        eps_t = 1.0e-4
        for s_idx in range(n_tig_dirs):
            w_mu = np.zeros(251, dtype=np.float64)
            tot_w = 0.0
            for j in tig_js:
                wt = float(lp_cur["w"][j])
                w_mu += wt * w1.dual_mu_weights(dual_list[s_idx][:251], chans_cur[j]["p"], k_mu=250)
                tot_w += wt
            w_mu /= max(tot_w, 1e-12)
            _, grad_C = w1.eval_tig_mu_and_grad(C_tig_cur, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250, weights_mu=w_mu)
            Gf = (grad_C * mask_bool).reshape(m_modes_wt, K_wt)
            D_cand = np.zeros_like(Cf)
            alpha_ang = (0.22, 0.09, 0.04)[s_idx % 3]
            for c0 in range(0, K_wt, 1024):
                c1 = min(K_wt, c0 + 1024)
                kk = c1 - c0
                pad_c = np.zeros((n_ang, kk), dtype=np.complex128)
                pad_g = np.zeros((n_ang, kk), dtype=np.complex128)
                pad_c[:m_modes_wt] = Cf[:, c0:c1]
                pad_g[:m_modes_wt] = Gf[:, c0:c1]
                c_th = np.fft.ifft(pad_c, axis=0) * n_ang
                g_th = np.fft.ifft(pad_g, axis=0) * n_ang
                g_rms = np.sqrt(np.mean(np.abs(g_th) ** 2, axis=0, keepdims=True))
                target_th = c_th + alpha_ang * (g_th / np.maximum(g_rms, 1e-30))
                mag_t = np.abs(target_th)
                ph_t = np.where(mag_t > 1e-15, (r_max_pbta / np.maximum(mag_t, 1e-15)) * target_th, c_th)
                D_cand[:, c0:c1] = (np.fft.fft(ph_t, axis=0) / n_ang)[:m_modes_wt]
            D_proj = w5.pocs_project_chunked(D_cand.reshape(m_modes_wt, n1_wt, n2_wt), mask_bool, r_max=r_max_pbta, n_pocs=n_ang, iters=10)
            D_tig_list.append(D_proj)
            mu_eps, _ = w1.eval_tig_mu_and_grad((1.0 - eps_t) * C_tig_cur + eps_t * D_proj, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250)
            dmu = (mu_eps - mu_tig_cur) / eps_t
            for j in tig_js:
                J_tig[:251, s_idx] += float(lp_cur["w"][j]) * w1.oned_head_fft(dmu, chans_cur[j]["p"], 251)

        J_ang = np.zeros((k_lp, 2), dtype=np.float64)
        eps_a = 1.0e-5
        for a_idx, (th_p, et_p) in enumerate(((theta_cur + eps_a, eta_cur), (theta_cur, eta_cur + eps_a))):
            B1_p, B2_p = b_mats(th_p, et_p)
            r_p, _ = cay.sm36.eval_rows_and_grad_ov(ov_c, B1_p, B2_p)
            ct_p, st_p, se_p = math.cos(th_p), math.sin(th_p), math.sin(et_p)
            for j in cay_js:
                wt = float(lp_cur["w"][j])
                hv_p = w1.bivar_head_fft(r_p, chans_cur[j]["p"], chans_cur[j]["q"], k_out=k_out, n_fft=2048)
                dh_j = (hv_p - chans_cur[j]["h"]) / eps_a
                J_ang[:k_out, a_idx] += wt * dh_j
                tl_p, _ = p1277.schur_2x2_smoothed_tail_fast(hv_p, ct_p, st_p, se_p, chans_cur[j]["p"], chans_cur[j]["q"])
                J_ang[0, a_idx] -= wt * (tl_p - float(chans_cur[j]["tail"])) / eps_a

        best_b = lp_cur["bound"]
        best_state = None
        cur_max_l1 = float(np.max(cay.l1_per_cell(cay.harm_from_W(W_cur))))
        safe_cay_budget = max(0.01, min(0.18, 0.96 - cur_max_l1))
        for scale_tr in tr_scales:
            rc = safe_cay_budget * scale_tr
            rt = rt_mult * scale_tr
            ra = ra_mult * scale_tr
            alpha, lam, dang, _ = p1277.solve_joint_40dir_trust_lp(chans_cur, J_cay, J_tig, J_ang, rc, rt, ra, k_lp=k_lp)
            dW_tot = np.zeros_like(W_cur)
            for s_idx, av in enumerate(alpha):
                if abs(av) > 1e-13:
                    dW_tot += float(av) * dir_W_list[s_idx]
            W_try = W_cur + dW_tot
            if float(np.max(cay.l1_per_cell(cay.harm_from_W(W_try)))) > 0.985:
                continue
            s_lam = float(np.sum(lam))
            C_try = (1.0 - s_lam) * C_tig_cur
            for s_idx, lv in enumerate(lam):
                if lv > 1e-13:
                    C_try = C_try + float(lv) * D_tig_list[s_idx]
            th_try = theta_cur + float(dang[0])
            et_try = min(max(eta_cur + float(dang[1]), 0.80), eta_max)
            B1_t, B2_t = b_mats(th_try, et_try)
            r_try, _, _ = cay.rows_cont(W_try, B1_t, B2_t)
            mu_try, _ = w1.eval_tig_mu_and_grad(C_try, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250)
            ch_try, sp_try = build_chans_k(work_specs, r_try, mu_try, math.cos(th_try), math.sin(th_try), math.sin(et_try))
            b_try = p1257.solve_lp_exact(ch_try, k_lp)["bound"]
            if b_try < best_b - 1e-13:
                best_b = b_try
                best_state = (W_try, C_try, mu_try, th_try, et_try, r_try, sp_try, float(np.sum(np.abs(alpha))), s_lam)

        if best_state is None:
            print(f"  [Round {rd:2d}] Joint map step converged at {lp_cur['bound']:.12f}", flush=True)
            break

        W_cur, C_tig_cur, mu_tig_cur, theta_cur, eta_cur, rows_c_new, work_specs, l1_a, s_l = best_state
        work_specs = polish_polys_k(work_specs, rows_c_new, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur), rounds=1)
        ch_after, work_specs = build_chans_k(work_specs, rows_c_new, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur), refresh_tails=False)
        best_b = p1257.solve_lp_exact(ch_after, k_lp)["bound"]
        print(
            f"  [Round {rd:2d} in {time.time()-t_rd:.1f}s] cont LP = {best_b:.12f} "
            f"(|a|_1={l1_a:.4f}, sum_lam={s_l:.4f}, th={theta_cur:.5f}, et={eta_cur:.5f}, ch1_tail={work_specs[1]['tail_base']:.3e})",
            flush=True,
        )
        np.savez(out_dir / f"{args.prefix}_ckpt_joint.npz", W_cur=W_cur, C_tig_cur=C_tig_cur, theta_cur=theta_cur, eta_cur=eta_cur)
        (out_dir / f"{args.prefix}_ckpt_specs.json").write_text(json.dumps(work_specs, indent=2), encoding="utf-8")

    print("\n=== FINAL EXACT QUANTIZATION (PYTH + harm16 + POCS-600 SOS-32) ===", flush=True)
    p_th = p1277.best_pyth_pair(theta_cur, mode="cos_sin", max_den=args.max_den)
    p_et = p1277.best_pyth_pair(eta_cur, mode="sin_cos", max_den=args.max_den)
    pyth_final = (*p_th, *p_et)
    cn_f, sn_f, chyp_f, se_f_i, _ce_f_i, ehyp_f = pyth_final
    ct_q, st_q, se_q = cn_f / float(chyp_f), sn_f / float(chyp_f), se_f_i / float(ehyp_f)
    print(f"  PYTH_FINAL = {pyth_final}", flush=True)

    q32 = p1277.quantize_sos32_exact_pocs(C_tig_cur, mask_bool, tau_c=2.0e-9, tau_q=1.0e-9, n_sos=16384)
    C_tig_q = (q32["Cre"].astype(np.float64) + 1j * q32["Cim"].astype(np.float64)) / float(1 << 32)
    mu_tig_q, _ = w1.eval_tig_mu_and_grad(C_tig_q, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250)

    B1_q, B2_q = cay.sm36.build_b_matrices(ct_q, st_q, se_q)
    w_g_ls = np.sqrt(2.0 * r_mid_tc * np.exp(-r_mid_tc**2) * dr_tc + 1.0e-4)
    v_one, *_ = np.linalg.lstsq(cay.phi_f.T * w_g_ls[:, None], np.ones_like(r_mid_tc) * w_g_ls, rcond=1.0e-4)
    M_one = np.outer(v_one, v_one)[None, :, :]
    best_q_b = 1e9
    best_W_q = W_cur.copy()
    best_rows_q = None
    for beta_lsb in (0.46, 0.49, 0.50, 0.51, 0.54):
        W_cand = W_cur + (beta_lsb / 65536.0) * M_one
        rq_cand, wm_cand = cay.rows_quantized(W_cand, B1_q, B2_q)
        h16_chk = p1277.eval_harm16_int(cay.phi32, wm_cand)
        l1_chk = np.abs(h16_chk[0]) + 2 * np.sum(np.abs(h16_chk[1:]), axis=0)
        if int(np.max(l1_chk)) > 65536:
            continue
        ch_q, _ = build_chans_k(work_specs, rq_cand, mu_tig_q, ct_q, st_q, se_q)
        b_cand = p1257.solve_lp_exact(ch_q, k_lp)["bound"]
        print(f"    [Uniform LSB beta={beta_lsb:.2f}] quantized LP = {b_cand:.12f}", flush=True)
        if b_cand < best_q_b:
            best_q_b, best_W_q, best_rows_q = b_cand, W_cand, rq_cand

    M_one_2d = M_one[0]
    for h_idx in range(7):
        for d_beta in (-0.06, -0.03, +0.03, +0.06):
            W_cand = best_W_q.copy()
            W_cand[h_idx] += (d_beta / 65536.0) * M_one_2d
            rq_cand, wm_cand = cay.rows_quantized(W_cand, B1_q, B2_q)
            h16_chk = p1277.eval_harm16_int(cay.phi32, wm_cand)
            l1_chk = np.abs(h16_chk[0]) + 2 * np.sum(np.abs(h16_chk[1:]), axis=0)
            if int(np.max(l1_chk)) > 65536:
                continue
            ch_q, _ = build_chans_k(work_specs, rq_cand, mu_tig_q, ct_q, st_q, se_q)
            b_cand = p1257.solve_lp_exact(ch_q, k_lp)["bound"]
            if b_cand < best_q_b - 1e-13:
                best_q_b, best_W_q, best_rows_q = b_cand, W_cand, rq_cand
                print(f"    [Harmonic {h_idx} d_beta={d_beta:+.2f}] improved quantized LP = {best_q_b:.12f}", flush=True)

    assert best_rows_q is not None
    W_cur = best_W_q
    work_specs = polish_polys_k(work_specs, best_rows_q, mu_tig_q, ct_q, st_q, se_q, rounds=5)
    ch_fq, work_specs = build_chans_k(work_specs, best_rows_q, mu_tig_q, ct_q, st_q, se_q, refresh_tails=False)
    lp_fq = p1257.solve_lp_exact(ch_fq, k_lp)
    print(f"\n[FINAL QUANTIZED K_cut={k_cut} LP in {time.time()-t0:.1f}s] {lp_fq['bound']:.12f}!", flush=True)
    np.savez(
        out_dir / f"{args.prefix}_quantized_joint.npz",
        W_cur=W_cur,
        Cre=q32["Cre"],
        Cim=q32["Cim"],
        Qre=q32["Qre"],
        Qim=q32["Qim"],
        pyth_final=np.array(pyth_final, dtype=np.int64),
    )
    (out_dir / f"{args.prefix}_quantized_specs.json").write_text(json.dumps(work_specs, indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
