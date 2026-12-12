#!/usr/bin/env python3
"""Multi-Wave Joint 40-Direction Multi-Kink Subspace Trust-Region SLP Campaign:
Co-optimizes:
  1. `CayleyTCellData` (`W_cur` in `7 x pMax x pMax`, `pMax` up to 64, 18 smooth l1-normalized kink-dual directions),
  2. `WideTigerData` (`C_tig` in `64 x 112 x 144`, 20 Schur-ball convex-hull PBTA directions),
  3. Krawtchouk-OU smoothing angles `(theta, eta)` (2 exact finite-diff directions, rationalized via Euclid),
  4. All candidate channel preprocessors (`(P, Q)` up to `(92, 68)`, `R_tig` up to `60`, `P_phase` via `p1257` SLP),
followed by exact `harm16` (`harmBoundOK <= 65536`, with optional Gaussian-weighted Chebyshev LSB floor-bias
elimination) + `SOS-32` (`sosAllOKWide32 <= 2^64`) quantization and final polynomial SLP lock-on!

Reproducing PR #1278 (`1.4044894874 -> 1.4044848235`) from the 8-channel PR #1275 seed revision:
  1. Check out the starting PR #1275 tree (`fbbfd0391d7bde123c5b83e665ca3e794ae0db0c`, or `4aa4dc81e`):
       git worktree add --detach /tmp/grothe-seed-1275 fbbfd0391d7bde123c5b83e665ca3e794ae0db0c
  2. Run Wave 1 (12 rounds, `pMax=24`, reaching quantized LP `1.4044865534`):
       python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
         --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --rounds 12
  3. Run Wave 2 (8 resumed rounds from `/tmp/pr1277_opt/final_quantized_joint.npz`, 20 rounds total,
     reaching quantized LP `1.4044848149`):
       python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
         --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --rounds 8

Reproducing Issue #1290 (`1.4044848235 -> 1.4044816169`, `pMax: 24 -> 40` + live Schur tails + LSB bias fix):
  Starting from Wave 2's output (or directly from PR #1278 `1d24e74bdd0de94ac1fdb893c4466f88fa5492f6`):
  - Wave 3 (`pMax=28`, 10 rounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --p-max 28 --rounds 10 \\
        --max-den 5000 --tau-c 2e-8 --tau-q 1.5e-8 --ckpt-prefix wave3
  - Wave 4 (`pMax=32`, `deg=(92,68)/60`, uniform LSB offset, 10 rounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --p-max 32 --rounds 10 --rng-base 4026 \\
        --resume-ckpt /tmp/pr1277_opt/wave3_ckpt_joint.npz --resume-specs /tmp/pr1277_opt/wave3_ckpt_specs.json \\
        --strip-phase --deg-p-cayley 92 --deg-q-cayley 68 --deg-p-tiger 60 \\
        --max-den 2200 --tau-c 1.5e-8 --tau-q 1e-8 --lsb-polish uniform --ckpt-prefix wave4
  - Wave 5 (`pMax=36`, per-harmonic LSB polish, 8 rounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --p-max 36 --rounds 8 --rng-base 5026 \\
        --resume-ckpt /tmp/pr1277_opt/wave4_ckpt_joint.npz --resume-specs /tmp/pr1277_opt/wave4_ckpt_specs.json \\
        --strip-phase --deg-p-cayley 92 --deg-q-cayley 68 --deg-p-tiger 60 \\
        --max-den 2200 --tau-c 1.5e-8 --tau-q 1e-8 --lsb-polish per-harmonic --ckpt-prefix wave5
  - Wave 6 (`pMax=36`, `--tr-profile wide`, 8 rounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --p-max 36 --rounds 8 --rng-base 6026 \\
        --resume-ckpt /tmp/pr1277_opt/wave5_ckpt_joint.npz --resume-specs /tmp/pr1277_opt/wave5_ckpt_specs.json \\
        --strip-phase --deg-p-cayley 92 --deg-q-cayley 68 --deg-p-tiger 60 --tr-profile wide \\
        --max-den 2200 --tau-c 1.5e-8 --tau-q 1e-8 --lsb-polish per-harmonic --ckpt-prefix wave6
  - Wave 7 (`pMax=40`, `--tr-profile wide`, 8 rounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --p-max 40 --rounds 8 --rng-base 7026 \\
        --resume-ckpt /tmp/pr1277_opt/wave6_ckpt_joint.npz --resume-specs /tmp/pr1277_opt/wave6_ckpt_specs.json \\
        --strip-phase --deg-p-cayley 92 --deg-q-cayley 68 --deg-p-tiger 60 --tr-profile wide \\
        --max-den 2200 --tau-c 1.5e-8 --tau-q 1e-8 --lsb-polish per-harmonic --ckpt-prefix wave7
  - Wave 8 (`pMax=40`, `--tr-profile glide` unthrottled `eta`, 10 rounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --p-max 40 --rounds 10 --rng-base 8026 \\
        --resume-ckpt /tmp/pr1277_opt/wave7_ckpt_joint.npz --resume-specs /tmp/pr1277_opt/wave7_ckpt_specs.json \\
        --strip-phase --deg-p-cayley 92 --deg-q-cayley 68 --deg-p-tiger 60 --tr-profile glide \\
        --max-den 2200 --tau-c 1.5e-8 --tau-q 1e-8 --lsb-polish per-harmonic --ckpt-prefix wave8
  - Wave 9 (`pMax=40`, `--live-schur-tails` unlocking live `(92, 68)` / `60` preprocessors + exact angle-tail gradient, 10 rounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1275 --out-dir /tmp/pr1277_opt --p-max 40 --rounds 10 --rng-base 9026 \\
        --resume-ckpt /tmp/pr1277_opt/wave8_ckpt_joint.npz --resume-specs /tmp/pr1277_opt/wave8_ckpt_specs.json \\
        --strip-phase --deg-p-cayley 92 --deg-q-cayley 68 --deg-p-tiger 60 --tr-profile glide \\
        --live-schur-tails --max-den 2200 --tau-c 1.5e-8 --tau-q 1e-8 --lsb-polish per-harmonic --ckpt-prefix wave9
  - Emit Lean data files and `data/upper-bivar/certificate.json` (using `deg=(78, 58)` on `tcell_cayley`
    and `deg=52` on `tig_wide32` to stay well inside 64-bit `TM2` complex Horner rounding bounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_emit_joint_cert.py \\
        --joint-npz /tmp/pr1277_opt/wave9_quantized_joint.npz \\
        --specs-json /tmp/pr1277_opt/wave9_quantized_specs.json \\
        --deg-p-cayley 78 --deg-q-cayley 58 --deg-p-tiger 52 --repo <target-worktree>

Reproducing Issue #1292 (`1.4044816169 -> 1.4044804872`, `pMax: 40 -> 64` + staged POCS-600 `SOS-32` + fine secondary `TM2`):
  Starting directly from PR #1291 (`349823177a3be5d1f0a74df0b454409d35193e71`, or continuing from `wave9_ckpt_joint.npz`):
  - Wave 10 (`pMax=52`, `n_ang=1024`, 64-bit `TM2`-safe `(78, 58)` / `52` degrees, 12 rounds):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1291 --out-dir /tmp/pr1292_opt --p-max 52 --rounds 12 --rng-base 10026 \\
        --deg-p-cayley 78 --deg-q-cayley 58 --deg-p-tiger 52 --n-ang 1024 --tr-profile glide \\
        --live-schur-tails --pocs-sos32 --max-den 3500 --tau-c 1e-8 --tau-q 5e-9 \\
        --lsb-polish per-harmonic --ckpt-prefix wave10
  - Wave 11 (`pMax=64`, `n_ang=1024`, unthrottled `eta` glide + staged 600-step over-relaxed POCS `SOS-32`, 14 rounds,
    reaching continuous LP `1.4044803292` and quantized LP `1.4044803437`):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_joint_map_slp.py \\
        --seed-repo /tmp/grothe-seed-1291 --out-dir /tmp/pr1292_opt --p-max 64 --rounds 14 --rng-base 11026 \\
        --resume-ckpt /tmp/pr1292_opt/wave10_ckpt_joint.npz --resume-specs /tmp/pr1292_opt/wave10_ckpt_specs.json \\
        --deg-p-cayley 78 --deg-q-cayley 58 --deg-p-tiger 52 --n-ang 1024 --tr-profile glide --eta-max 1.56 \\
        --live-schur-tails --pocs-sos32 --n-sos 16384 --max-den 4500 --tau-c 2e-9 --tau-q 1e-9 \\
        --lsb-polish per-harmonic --ckpt-prefix wave11b
  - Emit Lean data files and `data/upper-bivar/certificate.json` (`K_G^C <= 1.4044804872`, 347 shards):
      python3 research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2/pr1277_emit_joint_cert.py \\
        --joint-npz /tmp/pr1292_opt/wave11b_quantized_joint.npz \\
        --specs-json /tmp/pr1292_opt/wave11b_quantized_specs.json \\
        --deg-p-cayley 78 --deg-q-cayley 58 --deg-p-tiger 52 --max-shards 360 --repo <target-worktree>

For Issue #1294 (`K_cut: 250 -> 340` + `pMax: 64 -> 72`, breaking `< 1.40448000`), see `pr1294_kcut340_slp.py`.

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
REPO_MAIN = CODE_DIR.parents[3]
sys.path.insert(0, str(REPO_MAIN / "tools"))
sys.path.insert(0, str(CODE_DIR))

import gen_upper_bivar as gub  # noqa: E402
import campaign_big_wave1 as w1  # noqa: E402
import campaign_big_wave5_cert as w5  # noqa: E402
from campaign_closed_form_and_tcell import SmoothMapEngine, dual_bivar_row_weights  # noqa: E402
import pr1257_basis_slp_coopt as p1257  # noqa: E402


def exact_lag_orth_from_dyad256(u_arr: list[int], a_max: int) -> tuple[np.ndarray, np.ndarray]:
    mids = gub._lag_mids_dyad256(u_arr, a_max)
    n_bins = len(u_arr) - 1
    L_orth = np.zeros((a_max + 1, 251, n_bins), dtype=np.float64)
    sqrt_rf = np.zeros((a_max + 1, 251), dtype=np.float64)
    for a in range(a_max + 1):
        for n in range(251):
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


def eval_phi32_int(u_arr: list[int], p_max: int) -> np.ndarray:
    sh32 = 1 << 32
    c36 = 36 * (512**4)
    n_bins = len(u_arr) - 1
    phi32 = np.zeros((p_max, n_bins), dtype=np.int64)
    for i in range(n_bins):
        m = int(u_arr[i] + u_arr[i + 1])
        num_u = 5 * m - 3072
        den_u = 5 * m + 3072
        den_env = c36 + (m * m) * (m * m)
        t_arr = [sh32, (sh32 * num_u) // den_u]
        for _ in range(p_max - 2):
            t_nxt = (2 * num_u * t_arr[-1]) // den_u - t_arr[-2]
            t_arr.append(t_nxt)
        for p in range(p_max):
            phi32[p, i] = (t_arr[p] * c36) // den_env
    return phi32


def eval_harm16_int(phi32: np.ndarray, w_mat32_obj: np.ndarray) -> np.ndarray:
    p_max, n_bins = phi32.shape
    sh32 = 1 << 32
    sh48 = 1 << 48
    phi_obj = phi32.astype(object)
    harm16 = np.zeros((7, n_bins, n_bins), dtype=np.int64)
    for h in range(7):
        m_tmp = (w_mat32_obj[h] @ phi_obj) // sh32
        h_mat = (phi_obj.T @ m_tmp) // sh48
        harm16[h] = h_mat.astype(np.int64)
    return harm16


class ExactCayleyAdjoint:
    def __init__(self, u_arr: list[int], p_max: int):
        self.u_arr = list(u_arr)
        self.p_max = p_max
        self.n_bins = len(u_arr) - 1
        self.phi32 = eval_phi32_int(self.u_arr, p_max)
        self.phi_f = self.phi32.astype(np.float64) / float(1 << 32)
        self.L_orth, self.sqrt_rf = exact_lag_orth_from_dyad256(self.u_arr, 18)
        self.sm36 = SmoothMapEngine(m_modes=36, m_min=-17, k_max=250)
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
            nr = 250 - (a + b - 1) // 2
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
            nr = 250 - (a + b - 1) // 2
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

    def rows_cont(self, W_norm: np.ndarray, B1: np.ndarray, B2: np.ndarray) -> tuple[dict[int, dict[int, float]], list[np.ndarray], np.ndarray]:
        harm = self.harm_from_W(W_norm)
        C25, P_th = self.expand_k1(harm)
        ov = self.ov_from_C25(C25)
        rows, _ = self.sm36.eval_rows_and_grad_ov(ov, B1, B2)
        return rows, ov, P_th

    def rows_quantized(self, W_norm: np.ndarray, B1: np.ndarray, B2: np.ndarray) -> tuple[dict[int, dict[int, float]], np.ndarray]:
        s32 = float(1 << 32)
        wm_obj = np.array(
            [[[int(round(float(val) * s32)) for val in row] for row in mat] for mat in W_norm],
            dtype=object,
        )
        h16 = eval_harm16_int(self.phi32, wm_obj)
        l1 = np.abs(h16[0]) + 2 * np.sum(np.abs(h16[1:]), axis=0)
        assert int(np.max(l1)) <= 65536, f"harmBoundOK exceeded: {int(np.max(l1))}"
        C25, _ = self.expand_k1(h16.astype(np.float64) / 65536.0)
        ov = self.ov_from_C25(C25)
        rows, _ = self.sm36.eval_rows_and_grad_ov(ov, B1, B2)
        return rows, wm_obj


def schur_2x2_smoothed_tail_fast(
    h_head: np.ndarray,
    ct: float,
    st: float,
    se: float,
    p: list[float],
    q: list[float],
    n_circ: int = 512,
    rho_max: float = 1.080,
) -> tuple[float, float]:
    """Binary-searched + local fine-grid 2x2 smoothed Schur tail estimator (avoids 46-point rho staircase)."""
    m00 = ct * ct + se * st * st
    m01 = ct * st * (1.0 - se)
    m11 = st * st + se * ct * ct
    c00, c01sq, c0001, c0111, c11 = m00 * m00, m01 * m01, m00 * m01, m01 * m11, m11 * m11
    th = 2.0 * np.pi * np.arange(n_circ) / n_circ
    ei = np.exp(1j * th)
    k_cut = len(h_head) - 1
    k_idx = np.arange(k_cut + 1, dtype=np.float64)
    eye2 = np.eye(2, dtype=np.complex128)[None, :, :]
    p_rev = np.array(list(reversed(p)), dtype=np.float64)
    q_rev = np.array(list(reversed(q)), dtype=np.float64)

    def eval_pq(cs_rev: np.ndarray, z: np.ndarray) -> np.ndarray:
        if len(cs_rev) == 0:
            return np.zeros_like(z)
        return np.polyval(cs_rev, z * z) * z

    def is_feas(rho: float) -> bool:
        zr = (rho + 4e-4) * ei
        pvr, qvr = eval_pq(p_rev, zr), eval_pq(q_rev, zr)
        ra = (c00 * pvr + c01sq * qvr).real
        rb = (c0001 * pvr + c0111 * qvr).real
        rc = (c01sq * pvr + c11 * qvr).real
        if np.any(1.0 - ra <= 2e-4) or np.any((1.0 - ra) * (1.0 - rc) - rb * rb <= 2e-4):
            return False
        if np.any(1.0 + ra <= 2e-4) or np.any((1.0 + ra) * (1.0 + rc) - rb * rb <= 2e-4):
            return False
        return True

    if not is_feas(1.010):
        return 1e9, 1.0
    lo, hi = 1.010, rho_max
    if is_feas(hi):
        rho_hi = hi
    else:
        for _ in range(13):
            mid = 0.5 * (lo + hi)
            if is_feas(mid):
                lo = mid
            else:
                hi = mid
        rho_hi = lo

    rhos = np.unique(
        np.concatenate(
            [
                np.linspace(1.010, rho_hi, 8),
                np.linspace(max(1.010, rho_hi - 0.005), rho_hi, 12),
            ]
        )
    )
    best_tail, best_rho = 1e9, 1.0
    for rho in rhos:
        rf = float(rho)
        z = rf * ei
        pv, qv = eval_pq(p_rev, z), eval_pq(q_rev, z)
        R_mat = np.zeros((n_circ, 2, 2), dtype=np.complex128)
        R_mat[:, 0, 0] = c00 * pv + c01sq * qv
        R_mat[:, 0, 1] = c0001 * pv + c0111 * qv
        R_mat[:, 1, 0] = R_mat[:, 0, 1]
        R_mat[:, 1, 1] = c01sq * pv + c11 * qv
        im_r2 = eye2 - (R_mat @ R_mat)
        det_im_sq = np.abs(np.linalg.det(im_r2)) ** 2
        A = np.linalg.inv(im_r2)
        C = R_mat @ A
        reA, Cr, Ci = A.real, C.real, C.imag
        best_den = np.zeros(n_circ, dtype=np.float64)
        for beta in (0.12, 0.20, 0.30, 0.40, 0.46):
            Z = reA - beta * eye2.real
            eigZ = np.linalg.eigvalsh(Z)
            okZ = eigZ[:, 0] > 1e-7
            if not np.any(okZ):
                continue
            Zs = np.where(okZ[:, None, None], Z, eye2.real)
            Zi = np.linalg.inv(Zs)
            Kr = Cr @ Zi @ Cr
            Ki = Ci @ Zi @ Ci
            T = Zs - Kr
            eigT = np.linalg.eigvalsh(T)
            ok = okZ & (eigT[:, 0] > 1e-7)
            if not np.any(ok):
                continue
            det_all = (
                16.0
                * (beta * beta)
                * det_im_sq
                * np.linalg.det(Zs)
                * np.linalg.det(T + beta * eye2.real)
                * np.linalg.det(T + Kr + Ki + beta * eye2.real)
            )
            best_den = np.maximum(best_den, np.where(ok, det_all, 0.0))
        if np.any(best_den <= 1e-10):
            continue
        bud = float(np.mean(1.0 / best_den)) * 1.003
        ef = float(np.sum((h_head**2) * ((rf * rf) ** (2.0 * k_idx + 1.0)))) * 0.999999
        rem = max(bud - ef, 1e-22)
        tl = math.sqrt(rem / ((rf ** (4 * k_cut + 6)) * (1.0 - rf**-4)))
        if tl < best_tail:
            best_tail, best_rho = tl, rf
    return best_tail, best_rho


def refresh_specs_tails(
    work_specs: list[dict[str, Any]],
    rows_cay: dict[int, dict[int, float]],
    mu_tig: np.ndarray,
    ct_f: float,
    st_f: float,
    se_f: float,
) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for sp in work_specs:
        kind = sp["kind"]
        if kind == "tcell_cayley":
            hv = w1.bivar_head_fft(rows_cay, sp["p"], sp["q"], 251)
            tl, _ = p1257.w2.schur_2x2_smoothed_tail(hv, ct_f, st_f, se_f, sp["p"], sp["q"])
            out.append({**sp, "tail_base": tl})
        elif kind == "tig_wide32":
            hv = w1.oned_head_fft(mu_tig, sp["p"], 251)
            tl, _ = p1257.w2.schur_1d_tig_tail(hv, sp["p"])
            out.append({**sp, "tail_base": tl})
        else:
            out.append(dict(sp))
    return out


def build_work_chans(
    work_specs: list[dict[str, Any]],
    rows_cay: dict[int, dict[int, float]],
    mu_tig: np.ndarray,
    ph_mu_881: np.ndarray,
) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for sp in work_specs:
        kind = sp["kind"]
        tc = sp["tail_base"]
        if kind == "tcell_cayley":
            hv = w1.bivar_head_fft(rows_cay, sp["p"], sp["q"], 251)
            out.append({**sp, "h": hv, "tail": tc})
        elif kind == "tig_wide32":
            hv = w1.oned_head_fft(mu_tig, sp["p"], 251)
            out.append({**sp, "h": hv, "tail": tc})
        elif kind == "phase":
            h881 = w1.oned_head_fft(ph_mu_881, sp["p"], k_out=881, n_fft=4096)
            kc = sp["k_cut"]
            rem = float(np.sum(np.abs(h881[kc + 1 :])))
            out.append({**sp, "h": h881[: kc + 1], "tail": tc + rem})
    return out

S_NL = 1.0e6
HIGHS_OPTS = {"primal_feasibility_tolerance": 1e-10, "dual_feasibility_tolerance": 1e-10}


def best_pyth_pair(angle: float, mode: str = "cos_sin", max_den: int = 950) -> tuple[int, int, int]:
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
    return best_tup


def quantize_sparse_sos32_exact(
    C_modes: np.ndarray,
    mask: np.ndarray,
    tau_c: float = 8.0e-8,
    tau_q: float = 5.0e-8,
    n_sos: int = 8192,
) -> dict[str, Any]:
    M, N1, N2 = C_modes.shape
    K = N1 * N2
    S = float(1 << 32)
    cap = 1 << 64
    rmax = math.sqrt(1.0 - 3.5e-7)

    Cf = (C_modes * mask).reshape(M, K).copy()
    mf = mask.reshape(M, K)
    n_pocs = 512
    for c0 in range(0, K, 1024):
        c1 = min(K, c0 + 1024)
        sub = Cf[:, c0:c1]
        msub = mf[:, c0:c1]
        pad = np.zeros((n_pocs, c1 - c0), dtype=np.complex128)
        for _ in range(18):
            pad[:M] = sub * msub
            pad[M:] = 0.0
            v = np.fft.ifft(pad, axis=0) * n_pocs
            ab = np.abs(v)
            ov = ab > rmax
            if not np.any(ov):
                sub = sub * msub
                break
            v[ov] *= rmax / ab[ov]
            sub = (np.fft.fft(v, axis=0) / n_pocs)[:M] * msub
        Cf[:, c0:c1] = sub

    Cre = np.zeros((M, K), dtype=np.int64)
    Cim = np.zeros((M, K), dtype=np.int64)
    Qre = np.zeros((M, K), dtype=np.int64)
    Qim = np.zeros((M, K), dtype=np.int64)

    def calc_sos_py(cr: np.ndarray, ci: np.ndarray, qr: np.ndarray, qi: np.ndarray) -> np.ndarray:
        cro, cio, qro, qio = cr.astype(object), ci.astype(object), qr.astype(object), qi.astype(object)
        e0 = np.sum(cro * cro + cio * cio + qro * qro + qio * qio, axis=0)
        tl = np.zeros(cr.shape[1], dtype=object)
        for m in range(1, M):
            re_m = np.sum(cro[m:] * cro[:-m] + cio[m:] * cio[:-m] + qro[m:] * qro[:-m] + qio[m:] * qio[:-m], axis=0)
            im_m = np.sum(cio[m:] * cro[:-m] - cro[m:] * cio[:-m] + qio[m:] * qro[:-m] - qro[m:] * qio[:-m], axis=0)
            tl += 2 * (np.abs(re_m) + np.abs(im_m))
        return e0 + tl

    thr_c = int(round(tau_c * S))
    thr_q = int(round(tau_q * S))
    max_ratio = 0.0
    for c0 in range(0, K, 512):
        c1 = min(K, c0 + 512)
        sub = Cf[:, c0:c1]
        cr = np.rint(sub.real * S).astype(np.int64)
        ci = np.rint(sub.imag * S).astype(np.int64)
        small_c = (np.abs(cr) <= thr_c) & (np.abs(ci) <= thr_c)
        cr[small_c] = 0
        ci[small_c] = 0

        qr = np.zeros_like(cr)
        qi = np.zeros_like(ci)
        nz = (cr != 0) | (ci != 0)
        act_cols = np.where(np.any(nz, axis=0))[0]
        if len(act_cols) > 0:
            na = len(act_cols)
            k_lo = np.argmax(nz[:, act_cols], axis=0)
            k_hi = (M - 1) - np.argmax(nz[::-1, act_cols], axis=0)
            B_span = k_hi - k_lo + 1
            pad_q = np.zeros((n_sos, na), dtype=np.complex128)
            for j_l, col_i in enumerate(act_cols):
                kl, bs = int(k_lo[j_l]), int(B_span[j_l])
                pad_q[:bs, j_l] = (cr[kl : kl + bs, col_i] + 1j * ci[kl : kl + bs, col_i]) / S
            cq_val = np.fft.ifft(pad_q, axis=0) * n_sos
            rem_sq = 1.0 - (cq_val.real ** 2 + cq_val.imag ** 2)
            bad = np.min(rem_sq, axis=0) < 1.5e-7
            if np.any(bad):
                idx_b = np.where(bad)[0]
                cur_max = 1.0 - np.min(rem_sq[:, idx_b], axis=0)
                f_fix = np.sqrt((1.0 - 4.0e-7) / np.maximum(cur_max, 1.0))
                for jb, fv in zip(idx_b, f_fix):
                    ci_col = act_cols[jb]
                    cr[:, ci_col] = np.rint(cr[:, ci_col] * fv).astype(np.int64)
                    ci[:, ci_col] = np.rint(ci[:, ci_col] * fv).astype(np.int64)
                    kl, bs = int(k_lo[jb]), int(B_span[jb])
                    pad_q[:, jb] = 0.0
                    pad_q[:bs, jb] = (cr[kl : kl + bs, ci_col] + 1j * ci[kl : kl + bs, ci_col]) / S
                cq_val[:, idx_b] = np.fft.ifft(pad_q[:, idx_b], axis=0) * n_sos
                rem_sq[:, idx_b] = 1.0 - (cq_val[:, idx_b].real ** 2 + cq_val[:, idx_b].imag ** 2)

            rem_t = np.maximum(rem_sq - 8.0e-8, 1.0e-14)
            cep = np.fft.fft(0.5 * np.log(rem_t), axis=0) / n_sos
            cep_p = np.zeros_like(cep)
            cep_p[0] = cep[0]
            cep_p[1 : n_sos // 2] = 2.0 * cep[1 : n_sos // 2]
            cep_p[n_sos // 2] = cep[n_sos // 2]
            q_val = np.exp(np.fft.ifft(cep_p, axis=0) * n_sos)
            q_c = (np.fft.fft(q_val, axis=0) / n_sos)[:M, :]
            for j_l, col_i in enumerate(act_cols):
                bs = int(B_span[j_l])
                qr[:bs, col_i] = np.rint(q_c[:bs, j_l].real * S).astype(np.int64)
                qi[:bs, col_i] = np.rint(q_c[:bs, j_l].imag * S).astype(np.int64)
            small_q = (np.abs(qr) <= thr_q) & (np.abs(qi) <= thr_q)
            qr[small_q] = 0
            qi[small_q] = 0

        tot = calc_sos_py(cr, ci, qr, qi)
        for _ in range(10):
            ov = [idx_o for idx_o, tv in enumerate(tot) if int(tv) > cap]
            if not ov:
                break
            ov_arr = np.array(ov, dtype=np.int64)
            rat = np.array([math.sqrt((cap * (1.0 - 1.0e-7)) / float(tot[i])) for i in ov], dtype=np.float64)
            cr[:, ov_arr] = np.rint(cr[:, ov_arr] * rat[None, :]).astype(np.int64)
            ci[:, ov_arr] = np.rint(ci[:, ov_arr] * rat[None, :]).astype(np.int64)
            qr[:, ov_arr] = np.rint(qr[:, ov_arr] * rat[None, :]).astype(np.int64)
            qi[:, ov_arr] = np.rint(qi[:, ov_arr] * rat[None, :]).astype(np.int64)
            tot[ov_arr] = calc_sos_py(cr[:, ov_arr], ci[:, ov_arr], qr[:, ov_arr], qi[:, ov_arr])

        for tv in tot:
            assert int(tv) <= cap, f"SOS32 cap exceeded: {tv} > {cap}"
            max_ratio = max(max_ratio, float(tv) / float(cap))
        Cre[:, c0:c1] = cr
        Cim[:, c0:c1] = ci
        Qre[:, c0:c1] = qr
        Qim[:, c0:c1] = qi

    return {
        "Cre": Cre.reshape(M, N1, N2),
        "Cim": Cim.reshape(M, N1, N2),
        "Qre": Qre.reshape(M, N1, N2),
        "Qim": Qim.reshape(M, N1, N2),
        "max_sos_ratio": max_ratio,
        "zero_frac_C": float(np.mean((Cre == 0) & (Cim == 0))),
        "zero_frac_Q": float(np.mean((Qre == 0) & (Qim == 0))),
    }


def quantize_sos32_exact_pocs(
    C_modes: np.ndarray,
    mask: np.ndarray,
    tau_c: float = 2.0e-9,
    tau_q: float = 1.0e-9,
    n_sos: int = 16384,
) -> dict[str, Any]:
    """Staged 600-step over-relaxed POCS (`(260, 0.75) -> (220, 0.35) -> (120, 0.0)` on `n_pocs = 4096`)
    + high-resolution cepstral spectral factorization (`n_sos = 16384`) for `WideTigerData`.
    Eliminates inter-grid Gibbs spikes locally without uniform radial cell shrinkage, cutting
    `SOS-32` quantization loss ~10x (`+141.7e-9 -> +14.5e-9`)."""
    M, N1, N2 = C_modes.shape
    K = N1 * N2
    S = float(1 << 32)
    cap = 1 << 64
    rmax = math.sqrt(1.0 - 4.5e-7)

    Cf = (C_modes * mask).reshape(M, K).copy()
    mf = mask.reshape(M, K)
    n_pocs = 4096

    pad_chk = np.zeros((8192, K), dtype=np.complex128)
    pad_chk[:M] = Cf
    mx = np.max(np.abs(np.fft.ifft(pad_chk, axis=0) * 8192), axis=0)
    bad = np.where(mx > rmax)[0]
    for n_it, relax in ((260, 0.75), (220, 0.35), (120, 0.0)):
        if len(bad) == 0:
            break
        sub = Cf[:, bad]
        msub = mf[:, bad]
        pad = np.zeros((n_pocs, len(bad)), dtype=np.complex128)
        for _ in range(n_it):
            pad[:M] = sub * msub
            pad[M:] = 0.0
            v = np.fft.ifft(pad, axis=0) * n_pocs
            ab = np.abs(v)
            ov = ab > rmax
            if not np.any(ov):
                break
            v[ov] *= np.maximum(0.0, rmax - relax * (ab[ov] - rmax)) / ab[ov]
            sub = (np.fft.fft(v, axis=0) / n_pocs)[:M] * msub
        Cf[:, bad] = sub
        pad_chk[:, bad] = 0.0
        pad_chk[:M, bad] = sub
        mx_sub = np.max(np.abs(np.fft.ifft(pad_chk[:, bad], axis=0) * 8192), axis=0)
        bad = bad[mx_sub > math.sqrt(1.0 - 2.2e-7)]

    Cre = np.zeros((M, K), dtype=np.int64)
    Cim = np.zeros((M, K), dtype=np.int64)
    Qre = np.zeros((M, K), dtype=np.int64)
    Qim = np.zeros((M, K), dtype=np.int64)

    def calc_sos_py(cr: np.ndarray, ci: np.ndarray, qr: np.ndarray, qi: np.ndarray) -> np.ndarray:
        cro, cio, qro, qio = cr.astype(object), ci.astype(object), qr.astype(object), qi.astype(object)
        e0 = np.sum(cro * cro + cio * cio + qro * qro + qio * qio, axis=0)
        tl = np.zeros(cr.shape[1], dtype=object)
        for m in range(1, M):
            re_m = np.sum(cro[m:] * cro[:-m] + cio[m:] * cio[:-m] + qro[m:] * qro[:-m] + qio[m:] * qio[:-m], axis=0)
            im_m = np.sum(cio[m:] * cro[:-m] - cro[m:] * cio[:-m] + qio[m:] * qro[:-m] - qro[m:] * qio[:-m], axis=0)
            tl += 2 * (np.abs(re_m) + np.abs(im_m))
        return e0 + tl

    thr_c = int(round(tau_c * S))
    thr_q = int(round(tau_q * S))
    max_ratio = 0.0
    for c0 in range(0, K, 256):
        c1 = min(K, c0 + 256)
        sub = Cf[:, c0:c1]
        cr = np.rint(sub.real * S).astype(np.int64)
        ci = np.rint(sub.imag * S).astype(np.int64)
        small_c = (np.abs(cr) <= thr_c) & (np.abs(ci) <= thr_c)
        cr[small_c] = 0
        ci[small_c] = 0

        qr = np.zeros_like(cr)
        qi = np.zeros_like(ci)
        nz = (cr != 0) | (ci != 0)
        act_cols = np.where(np.any(nz, axis=0))[0]
        if len(act_cols) > 0:
            na = len(act_cols)
            k_lo = np.argmax(nz[:, act_cols], axis=0)
            k_hi = (M - 1) - np.argmax(nz[::-1, act_cols], axis=0)
            B_span = k_hi - k_lo + 1
            pad_q = np.zeros((n_sos, na), dtype=np.complex128)
            for j_l, col_i in enumerate(act_cols):
                kl, bs = int(k_lo[j_l]), int(B_span[j_l])
                pad_q[:bs, j_l] = (cr[kl : kl + bs, col_i] + 1j * ci[kl : kl + bs, col_i]) / S
            cq_val = np.fft.ifft(pad_q, axis=0) * n_sos
            rem_sq = 1.0 - (cq_val.real**2 + cq_val.imag**2)
            bad_b = np.min(rem_sq, axis=0) < 1.2e-7
            if np.any(bad_b):
                idx_b = np.where(bad_b)[0]
                cur_max = 1.0 - np.min(rem_sq[:, idx_b], axis=0)
                f_fix = np.sqrt((1.0 - 2.4e-7) / np.maximum(cur_max, 1.0))
                for jb, fv in zip(idx_b, f_fix):
                    ci_col = act_cols[jb]
                    cr[:, ci_col] = np.rint(cr[:, ci_col] * fv).astype(np.int64)
                    ci[:, ci_col] = np.rint(ci[:, ci_col] * fv).astype(np.int64)
                    kl, bs = int(k_lo[jb]), int(B_span[jb])
                    pad_q[:, jb] = 0.0
                    pad_q[:bs, jb] = (cr[kl : kl + bs, ci_col] + 1j * ci[kl : kl + bs, ci_col]) / S
                cq_val[:, idx_b] = np.fft.ifft(pad_q[:, idx_b], axis=0) * n_sos
                rem_sq[:, idx_b] = 1.0 - (cq_val[:, idx_b].real**2 + cq_val[:, idx_b].imag**2)

            rem_t = np.maximum(rem_sq - 5.0e-8, 1.0e-14)
            cep = np.fft.fft(0.5 * np.log(rem_t), axis=0) / n_sos
            cep_p = np.zeros_like(cep)
            cep_p[0] = cep[0]
            cep_p[1 : n_sos // 2] = 2.0 * cep[1 : n_sos // 2]
            cep_p[n_sos // 2] = cep[n_sos // 2]
            q_val = np.exp(np.fft.ifft(cep_p, axis=0) * n_sos)
            q_c = (np.fft.fft(q_val, axis=0) / n_sos)[:M, :]
            for j_l, col_i in enumerate(act_cols):
                bs = int(B_span[j_l])
                qr[:bs, col_i] = np.rint(q_c[:bs, j_l].real * S).astype(np.int64)
                qi[:bs, col_i] = np.rint(q_c[:bs, j_l].imag * S).astype(np.int64)
            small_q = (np.abs(qr) <= thr_q) & (np.abs(qi) <= thr_q)
            qr[small_q] = 0
            qi[small_q] = 0

        tot = calc_sos_py(cr, ci, qr, qi)
        for _ in range(10):
            ov = [idx_o for idx_o, tv in enumerate(tot) if int(tv) > cap]
            if not ov:
                break
            ov_arr = np.array(ov, dtype=np.int64)
            rat = np.array([math.sqrt((cap * (1.0 - 6.0e-8)) / float(tot[i])) for i in ov], dtype=np.float64)
            cr[:, ov_arr] = np.rint(cr[:, ov_arr] * rat[None, :]).astype(np.int64)
            ci[:, ov_arr] = np.rint(ci[:, ov_arr] * rat[None, :]).astype(np.int64)
            qr[:, ov_arr] = np.rint(qr[:, ov_arr] * rat[None, :]).astype(np.int64)
            qi[:, ov_arr] = np.rint(qi[:, ov_arr] * rat[None, :]).astype(np.int64)
            tot[ov_arr] = calc_sos_py(cr[:, ov_arr], ci[:, ov_arr], qr[:, ov_arr], qi[:, ov_arr])

        for tv in tot:
            assert int(tv) <= cap, f"SOS32 cap exceeded: {tv} > {cap}"
            max_ratio = max(max_ratio, float(tv) / float(cap))
        Cre[:, c0:c1], Cim[:, c0:c1], Qre[:, c0:c1], Qim[:, c0:c1] = cr, ci, qr, qi

    return {
        "Cre": Cre.reshape(M, N1, N2),
        "Cim": Cim.reshape(M, N1, N2),
        "Qre": Qre.reshape(M, N1, N2),
        "Qim": Qim.reshape(M, N1, N2),
        "max_sos_ratio": max_ratio,
        "zero_frac_C": float(np.mean((Cre == 0) & (Cim == 0))),
        "zero_frac_Q": float(np.mean((Qre == 0) & (Qim == 0))),
    }


def solve_joint_40dir_trust_lp(
    chans: list[dict[str, Any]],
    J_cay: np.ndarray,
    J_tig: np.ndarray,
    J_ang: np.ndarray,
    rad_cay_l1: float,
    rad_tig_sum: float,
    rad_ang: float,
    k_lp: int = 321,
) -> tuple[np.ndarray, np.ndarray, np.ndarray, float]:
    """Solve joint LP over:
      - `w[0..m-1]` (`sum w = 1, w >= 0`),
      - `a_pos[0..nc-1], a_neg[0..nc-1] >= 0` (`alpha = a_pos - a_neg`, `sum(a_pos + a_neg) <= rad_cay_l1`),
      - `lam[0..nt-1] >= 0` (`sum(lam) <= rad_tig_sum`),
      - `dang[0..1]` in `[-rad_ang, +rad_ang]`,
      - `t_nl[0..n_nl-1] >= 0`."""
    m = len(chans)
    nc = J_cay.shape[1]
    nt = J_tig.shape[1]
    na = J_ang.shape[1]
    n_nl = k_lp - 1

    H = np.zeros((k_lp, m), dtype=np.float64)
    tails = np.array([float(ch["tail"]) for ch in chans], dtype=np.float64)
    for j, ch in enumerate(chans):
        hj = ch["h"]
        H[: min(len(hj), k_lp), j] = hj[:k_lp]

    # Vars: [w (m), a_pos (nc), a_neg (nc), lam (nt), dang (na), t_nl (n_nl)]
    n_tot = m + 2 * nc + nt + na + n_nl
    c = np.zeros(n_tot, dtype=np.float64)
    c[:m] = -(H[0] - tails)
    c[m : m + nc] = -J_cay[0]
    c[m + nc : m + 2 * nc] = +J_cay[0]
    c[m + 2 * nc : m + 2 * nc + nt] = -J_tig[0]
    c[m + 2 * nc + nt : m + 2 * nc + nt + na] = -J_ang[0]
    c[m + 2 * nc + nt + na :] = 1.0 / S_NL

    SH1 = S_NL * H[1:k_lp]
    SJc = S_NL * J_cay[1:k_lp]
    SJt = S_NL * J_tig[1:k_lp]
    SJa = S_NL * J_ang[1:k_lp]
    I_nl = np.eye(n_nl, dtype=np.float64)

    M_lin = np.hstack([SH1, SJc, -SJc, SJt, SJa])
    top = np.hstack([M_lin, -I_nl])
    bot = np.hstack([-M_lin, -I_nl])

    # L1 budget on Cayley `sum(a_pos + a_neg) <= rad_cay_l1` + simplex budget on Tiger `sum(lam) <= rad_tig_sum`
    extra_rows = np.zeros((2, n_tot), dtype=np.float64)
    extra_rows[0, m : m + 2 * nc] = 1.0
    extra_rows[1, m + 2 * nc : m + 2 * nc + nt] = 1.0
    A_ub = np.vstack([top, bot, extra_rows])
    b_ub = np.zeros(2 * n_nl + 2, dtype=np.float64)
    b_ub[-2] = rad_cay_l1
    b_ub[-1] = rad_tig_sum

    A_eq = np.zeros((1, n_tot), dtype=np.float64)
    A_eq[0, :m] = 1.0
    bounds = (
        [(0.0, 1.0)] * m
        + [(0.0, rad_cay_l1)] * (2 * nc)
        + [(0.0, rad_tig_sum)] * nt
        + [(-rad_ang, rad_ang)] * na
        + [(0.0, None)] * n_nl
    )
    res = linprog(c, A_ub=A_ub, b_ub=b_ub, A_eq=A_eq, b_eq=np.array([1.0]), bounds=bounds, method="highs", options=HIGHS_OPTS)
    assert res.success, f"Joint Trust LP failed: {res.message}"
    x = res.x
    w = x[:m]
    alpha = x[m : m + nc] - x[m + nc : m + 2 * nc]
    lam = x[m + 2 * nc : m + 2 * nc + nt]
    dang = x[m + 2 * nc + nt : m + 2 * nc + nt + na]
    H_pred = H @ w + J_cay @ alpha + J_tig @ lam + J_ang @ dang
    D_pred = float(H_pred[0] - np.sum(np.abs(H_pred[1:])) - np.dot(w, tails))
    return alpha, lam, dang, D_pred


def trunc_l1(arr: list[float], max_deg: int, cap: float = 1.0 - 1e-8) -> list[float]:
    out = list(arr[: max_deg + 1])
    s = sum(abs(x) for x in out)
    if s > cap:
        out = [x * (cap / s) for x in out]
    return out


def polish_all_polys(
    work_specs: list[dict[str, Any]],
    rows_cay: dict[int, dict[int, float]],
    mu_tig: np.ndarray,
    ph_mu_881: np.ndarray,
    ct_f: float,
    st_f: float,
    se_f: float,
    rounds: int = 2,
    deg_p_cayley: int = 78,
    deg_q_cayley: int = 58,
    deg_p_tiger: int = 48,
) -> list[dict[str, Any]]:
    specs = [dict(s) for s in work_specs]
    dp_lo = 76 if deg_p_cayley >= 78 else max(50, deg_p_cayley - 10)
    dq_lo = 56 if deg_q_cayley >= 58 else max(40, deg_q_cayley - 8)
    tig_steps = 12 if deg_p_tiger >= 60 else 10
    for _ in range(rounds):
        cur_chans = build_work_chans(specs, rows_cay, mu_tig, ph_mu_881)
        cur_lp = p1257.solve_lp_exact(cur_chans, 321)
        cur_D = cur_lp["D"]
        for j, sp in enumerate(specs):
            if cur_lp["w"][j] < 1e-9:
                continue
            kind = sp["kind"]
            oth = [cur_chans[k] for k in range(len(cur_chans)) if k != j]
            if kind == "tcell_cayley":
                dp = deg_p_cayley if cur_lp["w"][j] > 0.005 else dp_lo
                dq = deg_q_cayley if cur_lp["w"][j] > 0.005 else dq_lo
                p_in = trunc_l1(sp["p"], dp)
                q_in = [0.0] + trunc_l1(sp["q"][1:], dq - 1)
                res = p1257.polish_pq_scaled(rows_cay, ct_f, st_f, se_f, p_in, q_in, oth, deg_p=dp, deg_q=dq, steps=10)
                cand_sp = {**sp, "p": res["p"], "q": res["q"], "tail_base": res["tail"]}
            elif kind == "tig_wide32":
                p_in = trunc_l1(sp["p"], deg_p_tiger)
                res = p1257.polish_1d_scaled(mu_tig, "tig", p_in, oth, deg_p=deg_p_tiger, k_cut=250, steps=tig_steps)
                cand_sp = {**sp, "p": res["p"], "tail_base": res["tail"]}
            else:
                p_in = trunc_l1(sp["p"], 76)
                res = p1257.polish_1d_scaled(ph_mu_881, "phase", p_in, oth, deg_p=76, k_cut=sp["k_cut"], steps=10)
                cand_sp = {**sp, "p": res["p"], "tail_base": sp["tail_base"]}
            try_specs = list(specs)
            try_specs[j] = cand_sp
            lp_try = p1257.solve_lp_exact(build_work_chans(try_specs, rows_cay, mu_tig, ph_mu_881), 321)
            if lp_try["D"] > cur_D + 1e-14:
                specs = try_specs
                cur_chans = build_work_chans(specs, rows_cay, mu_tig, ph_mu_881)
                cur_lp = lp_try
                cur_D = lp_try["D"]
    return specs


def main() -> None:
    ap = argparse.ArgumentParser(description="Joint 40-direction multi-kink subspace Trust-Region SLP campaign")
    ap.add_argument(
        "--seed-repo",
        type=Path,
        default=REPO_MAIN,
        help="Checkout of seed revision (PR #1275 fbbfd0391d7bde123c5b83e665ca3e794ae0db0c or PR #1278 1d24e74bdd)",
    )
    ap.add_argument(
        "--out-dir",
        type=Path,
        default=REPO_MAIN / "handoff/pr1277_joint_map_opt",
        help="Working directory for checkpoints and quantized outputs",
    )
    ap.add_argument(
        "--rounds",
        type=int,
        default=8,
        help="Number of joint map + polynomial SLP rounds",
    )
    ap.add_argument("--p-max", type=int, default=24, help="Target Cayley Chebyshev degree cayleyTCellPMax (24..64)")
    ap.add_argument("--deg-p-cayley", type=int, default=78, help="Max degree of P(X) for active tcell_cayley channels")
    ap.add_argument("--deg-q-cayley", type=int, default=58, help="Max degree of Q(X) for active tcell_cayley channels")
    ap.add_argument("--deg-p-tiger", type=int, default=48, help="Max degree of P(X) for tig_wide32 channel")
    ap.add_argument("--rng-base", type=int, default=2026, help="Base RNG seed for kink-dual perturbations")
    ap.add_argument(
        "--tr-profile",
        choices=("default", "wide", "glide"),
        default="default",
        help="Trust-region line-search schedule ('default', 'wide' up to 0.65, or 'glide' unthrottled eta)",
    )
    ap.add_argument("--resume-ckpt", type=Path, default=None, help="Optional .npz checkpoint (continuous or quantized)")
    ap.add_argument("--resume-specs", type=Path, default=None, help="Optional .json channel specs matching --resume-ckpt")
    ap.add_argument("--strip-phase", action="store_true", help="Drop kind=='phase' channels when loading/resuming")
    ap.add_argument("--max-den", type=int, default=950, help="Max Euclid denominator for Pythagorean angle triples")
    ap.add_argument("--tau-c", type=float, default=8.0e-8, help="WideTiger C zeroing threshold in SOS-32 quantization")
    ap.add_argument("--tau-q", type=float, default=5.0e-8, help="WideTiger Q zeroing threshold in SOS-32 quantization")
    ap.add_argument(
        "--lsb-polish",
        choices=("none", "uniform", "per-harmonic"),
        default="none",
        help="Eliminate Lean evalHarm16 downward-floor truncation bias via Chebyshev M_one offset",
    )
    ap.add_argument(
        "--ckpt-prefix",
        type=str,
        default="",
        help="Optional prefix for output files (<prefix>_ckpt_joint.npz, <prefix>_quantized_joint.npz)",
    )
    ap.add_argument(
        "--live-schur-tails",
        action="store_true",
        help="Use binary-searched Schur tails and refresh tail_base dynamically across angle/map updates",
    )
    ap.add_argument("--n-ang", type=int, default=512, help="Angular FFT grid size for WideTiger PBTA/POCS steps")
    ap.add_argument("--eta-max", type=float, default=None, help="Optional upper clamp on smoothing angle eta")
    ap.add_argument(
        "--pocs-sos32",
        action="store_true",
        help="Use staged 600-step over-relaxed POCS + high-res cepstral SOS-32 quantization",
    )
    ap.add_argument("--n-sos", type=int, default=16384, help="Cepstral FFT size for --pocs-sos32")
    args = ap.parse_args()
    if args.live_schur_tails:
        p1257.w2.schur_2x2_smoothed_tail = schur_2x2_smoothed_tail_fast
    WT_1275 = args.seed_repo.resolve()
    OUT_DIR = args.out_dir.resolve()
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    t0 = time.time()
    cert = json.loads((WT_1275 / "data/upper-bivar/certificate.json").read_text(encoding="utf-8"))
    p_scale = int(cert["p_scale"])
    cert_chans = cert["certified_new"]
    pyth_init = tuple(int(x) for x in cert_chans[0]["cell_params"])
    cn, sn, chyp, se, _ce, ehyp = pyth_init
    theta_cur = math.atan2(sn, cn)
    eta_cur = math.asin(se / float(ehyp))

    # Parse Cayley
    txt = (WT_1275 / "Grothe/Upper/Rounding/Data/CayleyTCellData.lean").read_text(encoding="utf-8")
    p_max0 = int(re.search(r"def cayleyTCellPMax\s*:\s*Nat\s*:=\s*(\d+)", txt).group(1))
    u_tc = [int(x) for x in re.findall(r"\d+", re.search(r"def cayleyTCellU\s*:\s*Array Nat\s*:=\s*#\[(.*?)\]", txt, re.S).group(1))]
    w_ints = [int(x) for x in re.findall(r"-?\d+", re.search(r"def cayleyWMat32\s*:\s*Array \(Array \(Array Int\)\)\s*:=\s*#\[(.*?)\n\]\s*(?=def |theorem )", txt, re.S).group(1))]
    W_norm0 = np.array(w_ints, dtype=np.float64).reshape(7, p_max0, p_max0) / float(1 << 32)

    p_max_hi = args.p_max
    assert p_max_hi >= p_max0, f"--p-max ({p_max_hi}) must be >= seed pMax ({p_max0})"
    cay_hi = ExactCayleyAdjoint(u_tc, p_max_hi)
    W_cur = np.zeros((7, p_max_hi, p_max_hi), dtype=np.float64)
    W_cur[:, :p_max0, :p_max0] = W_norm0

    # Smooth Hilbert-space metric `G_phi` with uniform outer ridge + diagonal ridge so directions are smooth everywhere!
    r_mid_tc = 0.5 * (np.array(u_tc[:-1]) + np.array(u_tc[1:])) / 256.0
    dr_tc = (np.array(u_tc[1:]) - np.array(u_tc[:-1])) / 256.0
    if p_max_hi >= 60:
        ridge_outer, ridge_diag = 0.012, 5.0e-4
    elif p_max_hi >= 48:
        ridge_outer, ridge_diag = 0.016, 7.5e-4
    elif p_max_hi >= 32:
        ridge_outer, ridge_diag = 0.025, 1.2e-3
    else:
        ridge_outer, ridge_diag = 0.04, 2.0e-3
    w_reg_tc = 2.0 * r_mid_tc * np.exp(-r_mid_tc**2) * dr_tc + ridge_outer / len(r_mid_tc)
    G_phi = (cay_hi.phi_f * w_reg_tc[None, :]) @ cay_hi.phi_f.T + ridge_diag * np.eye(p_max_hi)
    G_inv = np.linalg.inv(G_phi)

    # Parse WideTiger
    wt_d = gub._parse_wide_tiger_data(WT_1275 / "Grothe/Upper/Rounding/Data/WideTigerData.lean")
    u1_wt, u2_wt = wt_d["u1"], wt_d["u2"]
    n1_wt, n2_wt = len(u1_wt) - 1, len(u2_wt) - 1
    m_modes_wt, m_center_wt, a_max_wt = wt_d["n_modes"], wt_d["m_center"], wt_d["a_max"]
    m_min_wt = -m_center_wt
    C_tig_cur = (
        np.array(wt_d["cre"], dtype=np.float64).reshape(m_modes_wt, n1_wt, n2_wt)
        + 1j * np.array(wt_d["cim"], dtype=np.float64).reshape(m_modes_wt, n1_wt, n2_wt)
    ) / float(1 << 32)
    L_wt1, _ = exact_lag_orth_from_dyad256(u1_wt, a_max_wt)
    L_wt2, _ = exact_lag_orth_from_dyad256(u2_wt, a_max_wt)
    ones_rf_wt = np.ones((a_max_wt + 2, 251), dtype=np.float64)
    mu_tig_cur, _ = w1.eval_tig_mu_and_grad(C_tig_cur, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250)

    r_tg1 = np.array(u1_wt, dtype=np.float64) / 256.0
    r_tg2 = np.array(u2_wt, dtype=np.float64) / 256.0
    nz_exist = np.abs(C_tig_cur) > 0
    mask_bool = (w5.build_smart_mask(m_modes_wt, m_min_wt, r_tg1, r_tg2, r_zero=4.20, r2_crit=2.15, r1_crit=3.60, m_keep_outer=30) > 0.5) | nz_exist
    r_max_pbta = math.sqrt(1.0 - 4.0e-7)
    n_ang = int(args.n_ang)
    K_wt = n1_wt * n2_wt

    ph_mu_881 = np.zeros(881, dtype=np.float64)
    ph_mu_881[0] = math.pi / 4.0
    for kk in range(1, 881):
        ph_mu_881[kk] = ph_mu_881[kk - 1] * ((2.0 * kk - 1.0) ** 2) / (4.0 * kk * (kk + 1.0))

    work_specs: list[dict[str, Any]] = []
    for i, ch in enumerate(cert_chans):
        kind = ch["kind"]
        tc = ch["tail_cap"][0] / float(ch["tail_cap"][1])
        sp: dict[str, Any] = {"name": f"{kind}_{i}", "kind": kind, "tail_base": tc, "k_cut": int(ch["K_cut"])}
        sp["p"] = [x / float(p_scale) for x in ch["p_ints"]]
        if kind == "tcell_cayley":
            sp["q"] = [x / float(p_scale) for x in ch["q_ints"]]
        work_specs.append(sp)

    def b_mats(th_v: float, et_v: float) -> tuple[np.ndarray, np.ndarray]:
        return cay_hi.sm36.build_b_matrices(math.cos(th_v), math.sin(th_v), math.sin(et_v), k_max=250)

    B1_cur, B2_cur = b_mats(theta_cur, eta_cur)
    rows_q0, _ = cay_hi.rows_quantized(W_cur, B1_cur, B2_cur)
    lp_q0 = p1257.solve_lp_exact(build_work_chans(work_specs, rows_q0, mu_tig_cur, ph_mu_881), 321)
    print(f"[Baseline PR #1275] Quantized LP = {lp_q0['bound']:.12f} (theta={theta_cur:.6f}, eta={eta_cur:.6f})", flush=True)

    # Resume from explicit `--resume-ckpt` / `--resume-specs`, or default Wave 1 checkpoint if present!
    prev_npz = args.resume_ckpt.resolve() if args.resume_ckpt is not None else (OUT_DIR / "final_quantized_joint.npz")
    prev_sp = args.resume_specs.resolve() if args.resume_specs is not None else (OUT_DIR / "final_quantized_specs.json")
    if args.resume_ckpt is not None or args.resume_specs is not None:
        assert prev_npz.is_file() and prev_sp.is_file(), f"Missing resume checkpoint: {prev_npz} / {prev_sp}"
    if prev_npz.is_file() and prev_sp.is_file():
        if args.resume_ckpt is None and not args.ckpt_prefix:
            import shutil
            shutil.copy2(prev_npz, OUT_DIR / "wave1_backup_joint.npz")
            shutil.copy2(prev_sp, OUT_DIR / "wave1_backup_specs.json")
        d_prev = np.load(prev_npz)
        W_prev = d_prev["W_cur"]
        pm_prev = W_prev.shape[1]
        assert p_max_hi >= pm_prev, f"--p-max ({p_max_hi}) must be >= checkpoint pMax ({pm_prev})"
        W_cur = np.zeros((7, p_max_hi, p_max_hi), dtype=np.float64)
        W_cur[:, :pm_prev, :pm_prev] = W_prev
        if "C_tig_cur" in d_prev:
            C_tig_cur = d_prev["C_tig_cur"].copy()
            theta_cur = float(d_prev["theta_cur"])
            eta_cur = float(d_prev["eta_cur"])
        else:
            C_tig_cur = (d_prev["Cre"].astype(np.float64) + 1j * d_prev["Cim"].astype(np.float64)) / float(1 << 32)
            pf = [int(x) for x in d_prev["pyth_final"]]
            theta_cur = math.atan2(pf[1], pf[0])
            eta_cur = math.asin(pf[3] / float(pf[5]))
        mu_tig_cur, _ = w1.eval_tig_mu_and_grad(C_tig_cur, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250)
        work_specs = json.loads(prev_sp.read_text(encoding="utf-8"))
        B1_cur, B2_cur = b_mats(theta_cur, eta_cur)
        rc_prev, _, _ = cay_hi.rows_cont(W_cur, B1_cur, B2_cur)
        lp_prev = p1257.solve_lp_exact(build_work_chans(work_specs, rc_prev, mu_tig_cur, ph_mu_881), 321)
        print(f"[Resumed from {prev_npz.name}] Continuous LP = {lp_prev['bound']:.12f} (theta={theta_cur:.6f}, eta={eta_cur:.6f})", flush=True)

    if args.strip_phase:
        work_specs = [s for s in work_specs if s["kind"] != "phase"]

    # Lock continuous `(P, Q)` onto continuous `W_cur` so continuous & quantized start aligned!
    rows_c_init, _, _ = cay_hi.rows_cont(W_cur, B1_cur, B2_cur)
    if args.live_schur_tails:
        work_specs = refresh_specs_tails(
            work_specs, rows_c_init, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur)
        )
    work_specs = polish_all_polys(
        work_specs, rows_c_init, mu_tig_cur, ph_mu_881,
        math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur),
        rounds=2 if args.live_schur_tails else 1,
        deg_p_cayley=args.deg_p_cayley, deg_q_cayley=args.deg_q_cayley, deg_p_tiger=args.deg_p_tiger,
    )
    lp_c_init = p1257.solve_lp_exact(build_work_chans(work_specs, rows_c_init, mu_tig_cur, ph_mu_881), 321)
    print(f"[Aligned Continuous Start] Continuous LP = {lp_c_init['bound']:.12f}", flush=True)

    if args.tr_profile == "glide":
        tr_scales: tuple[float, ...] = (
            (0.003, 0.01, 0.03, 0.09, 0.25, 0.55, 1.00) if p_max_hi >= 60 else (0.003, 0.01, 0.03, 0.08, 0.22, 0.50, 0.90)
        )
        rt_mult = 0.38
        ra_mult = 0.032 if p_max_hi >= 60 else 0.024
        eta_max = 1.56 if p_max_hi >= 60 else 1.50
    elif args.tr_profile == "wide":
        tr_scales = (0.002, 0.006, 0.018, 0.05, 0.14, 0.35, 0.65)
        rt_mult, ra_mult, eta_max = 0.35, 0.008, 1.40
    else:
        tr_scales = (0.002, 0.006, 0.018, 0.05, 0.14, 0.35)
        rt_mult, ra_mult, eta_max = 0.35, 0.008, 1.40
    if args.eta_max is not None:
        eta_max = float(args.eta_max)

    ckpt_npz_name = f"{args.ckpt_prefix}_ckpt_joint.npz" if args.ckpt_prefix else "ckpt_joint.npz"
    ckpt_sp_name = f"{args.ckpt_prefix}_ckpt_specs.json" if args.ckpt_prefix else "ckpt_specs.json"
    quant_npz_name = f"{args.ckpt_prefix}_quantized_joint.npz" if args.ckpt_prefix else "final_quantized_joint.npz"
    quant_sp_name = f"{args.ckpt_prefix}_quantized_specs.json" if args.ckpt_prefix else "final_quantized_specs.json"

    # ==========================================================================
    # JOINT 40-DIRECTION MULTI-KINK SUBSPACE SLP + EVERY-ROUND POLY POLISH!
    # ==========================================================================
    for rd in range(1, args.rounds + 1):
        t_rd = time.time()
        B1_cur, B2_cur = b_mats(theta_cur, eta_cur)
        rows_c, ov_c, P_th_c = cay_hi.rows_cont(W_cur, B1_cur, B2_cur)
        if args.live_schur_tails:
            work_specs = refresh_specs_tails(
                work_specs, rows_c, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur)
            )
        chans_cur = build_work_chans(work_specs, rows_c, mu_tig_cur, ph_mu_881)
        lp_cur = p1257.solve_lp_exact(chans_cur, 321)

        rng = np.random.default_rng(args.rng_base + rd)
        Hw = np.sum([lp_cur["w"][j] * chans_cur[j]["h"][:251] for j in range(len(chans_cur))], axis=0)
        kink_ks = [k for k in range(1, 80) if abs(Hw[k]) < 3.0e-6][:16]

        dual_list: list[np.ndarray] = [lp_cur["dual_h"][:251].copy()]
        for kk in kink_ks[:8]:
            for sgn in (1.0, -1.0):
                dp = lp_cur["dual_h"][:251].copy()
                dp[kk] = sgn
                dual_list.append(dp)
        while len(dual_list) < 20:
            dp = lp_cur["dual_h"][:251].copy()
            for kk in kink_ks:
                dp[kk] = rng.uniform(-1.0, 1.0)
            dual_list.append(dp)

        # 1. Build 18 smooth l1-normalized Cayley directions `dir_W_list` & Jacobian `J_cay (321 x 18)`!
        cay_js = [j for j, ch in enumerate(chans_cur) if ch["kind"] == "tcell_cayley" and lp_cur["w"][j] > 1e-9]
        chan_specs_cay = [(float(lp_cur["w"][j]), chans_cur[j]["p"], chans_cur[j]["q"]) for j in cay_js]
        n_cay_dirs = 18
        dir_W_list: list[np.ndarray] = []
        J_cay = np.zeros((321, n_cay_dirs), dtype=np.float64)
        eps_c = 1.0e-4
        for s_idx in range(n_cay_dirs):
            rw_s = dual_bivar_row_weights(dual_list[s_idx], chan_specs_cay, k_max=250)
            _, grad_ov_s = cay_hi.sm36.eval_rows_and_grad_ov(ov_c, B1_cur, B2_cur, row_weights=rw_s)
            gW_s = cay_hi.backprop_grad_ov_to_W(grad_ov_s, P_th_c)
            # Mix smooth Hilbert gradient (even s_idx) and mild ridge gradient (odd s_idx)
            if s_idx % 3 == 2:
                dW_raw = gW_s
            else:
                dW_raw = np.einsum("ab,hbc,cd->had", G_inv, gW_s, G_inv, optimize=True)
            mx_l1 = float(np.max(cay_hi.l1_per_cell(cay_hi.harm_from_W(dW_raw))))
            dW_norm = dW_raw / max(mx_l1, 1e-30)
            dir_W_list.append(dW_norm)
            r_eps, _, _ = cay_hi.rows_cont(W_cur + eps_c * dW_norm, B1_cur, B2_cur)
            for j in cay_js:
                wt = float(lp_cur["w"][j])
                dh_j = (w1.bivar_head_fft(r_eps, chans_cur[j]["p"], chans_cur[j]["q"], 251) - chans_cur[j]["h"]) / eps_c
                J_cay[:251, s_idx] += wt * dh_j

        # 2. Build 20 Schur-ball convex-hull PBTA directions `D_tig_list` & Jacobian `J_tig (321 x 20)`!
        tig_js = [j for j, ch in enumerate(chans_cur) if ch["kind"] == "tig_wide32" and lp_cur["w"][j] > 1e-9]
        n_tig_dirs = 20
        D_tig_list: list[np.ndarray] = []
        J_tig = np.zeros((321, n_tig_dirs), dtype=np.float64)
        Cf = C_tig_cur.reshape(m_modes_wt, K_wt)
        eps_t = 1.0e-4
        for s_idx in range(n_tig_dirs):
            w_mu = np.zeros(251, dtype=np.float64)
            tot_w = 0.0
            for j in tig_js:
                wt = float(lp_cur["w"][j])
                w_mu += wt * w1.dual_mu_weights(dual_list[s_idx], chans_cur[j]["p"], k_mu=250)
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

        # 3. Build 2 smoothing-angle directions `(d/dtheta, d/deta)` `J_ang (321 x 2)`!
        J_ang = np.zeros((321, 2), dtype=np.float64)
        eps_a = 1.0e-5
        for a_idx, (th_p, et_p) in enumerate(((theta_cur + eps_a, eta_cur), (theta_cur, eta_cur + eps_a))):
            B1_p, B2_p = b_mats(th_p, et_p)
            r_p, _ = cay_hi.sm36.eval_rows_and_grad_ov(ov_c, B1_p, B2_p)
            ct_p, st_p, se_p = math.cos(th_p), math.sin(th_p), math.sin(et_p)
            for j in cay_js:
                wt = float(lp_cur["w"][j])
                hv_p = w1.bivar_head_fft(r_p, chans_cur[j]["p"], chans_cur[j]["q"], 251)
                dh_j = (hv_p - chans_cur[j]["h"]) / eps_a
                J_ang[:251, a_idx] += wt * dh_j
                if args.live_schur_tails:
                    tl_p, _ = p1257.w2.schur_2x2_smoothed_tail(
                        hv_p, ct_p, st_p, se_p, chans_cur[j]["p"], chans_cur[j]["q"]
                    )
                    J_ang[0, a_idx] -= wt * (tl_p - float(chans_cur[j]["tail"])) / eps_a

        # 4. Joint 40-direction Trust-Region LP line search!
        best_b = lp_cur["bound"]
        best_state = None
        cur_max_l1 = float(np.max(cay_hi.l1_per_cell(cay_hi.harm_from_W(W_cur))))
        safe_cay_budget = max(0.01, min(0.18, 0.96 - cur_max_l1))
        for scale_tr in tr_scales:
            rc = safe_cay_budget * scale_tr
            rt = rt_mult * scale_tr
            ra = ra_mult * scale_tr
            alpha, lam, dang, d_pred = solve_joint_40dir_trust_lp(chans_cur, J_cay, J_tig, J_ang, rc, rt, ra, k_lp=321)
            dW_tot = np.zeros_like(W_cur)
            for s_idx, av in enumerate(alpha):
                if abs(av) > 1e-13:
                    dW_tot += float(av) * dir_W_list[s_idx]
            W_try = W_cur + dW_tot
            if float(np.max(cay_hi.l1_per_cell(cay_hi.harm_from_W(W_try)))) > 0.985:
                continue
            s_lam = float(np.sum(lam))
            C_try = (1.0 - s_lam) * C_tig_cur
            for s_idx, lv in enumerate(lam):
                if lv > 1e-13:
                    C_try = C_try + float(lv) * D_tig_list[s_idx]
            th_try = theta_cur + float(dang[0])
            et_try = min(max(eta_cur + float(dang[1]), 0.80), eta_max)

            B1_t, B2_t = b_mats(th_try, et_try)
            r_try, _, _ = cay_hi.rows_cont(W_try, B1_t, B2_t)
            mu_try, _ = w1.eval_tig_mu_and_grad(C_try, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250)
            specs_try = (
                refresh_specs_tails(work_specs, r_try, mu_try, math.cos(th_try), math.sin(th_try), math.sin(et_try))
                if args.live_schur_tails
                else work_specs
            )
            b_try = p1257.solve_lp_exact(build_work_chans(specs_try, r_try, mu_try, ph_mu_881), 321)["bound"]
            if b_try < best_b - 1e-13:
                best_b = b_try
                best_state = (W_try, C_try, mu_try, th_try, et_try, r_try, float(np.sum(np.abs(alpha))), s_lam, dang)

        if best_state is None:
            print(f"  [Round {rd:2d}] Joint map step converged at {lp_cur['bound']:.12f}", flush=True)
            break

        W_cur, C_tig_cur, mu_tig_cur, theta_cur, eta_cur, rows_c_new, l1_a, s_l, da = best_state
        if args.live_schur_tails:
            work_specs = refresh_specs_tails(
                work_specs, rows_c_new, mu_tig_cur, math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur)
            )
        # Re-polish all candidate channel polynomials AFTER EVERY ROUND so polynomials lock onto the moved maps!
        work_specs = polish_all_polys(
            work_specs, rows_c_new, mu_tig_cur, ph_mu_881,
            math.cos(theta_cur), math.sin(theta_cur), math.sin(eta_cur),
            rounds=1, deg_p_cayley=args.deg_p_cayley, deg_q_cayley=args.deg_q_cayley, deg_p_tiger=args.deg_p_tiger,
        )
        best_b = p1257.solve_lp_exact(build_work_chans(work_specs, rows_c_new, mu_tig_cur, ph_mu_881), 321)["bound"]

        mx_l1_now = float(np.max(cay_hi.l1_per_cell(cay_hi.harm_from_W(W_cur))))
        print(
            f"  [Round {rd:2d} in {time.time()-t_rd:.1f}s] cont LP = {best_b:.12f} "
            f"(delta vs seed = {(best_b - lp_q0['bound'])*1e6:+.4f}e-6 | |a|_1={l1_a:.4f}, sum_lam={s_l:.4f}, "
            f"th={theta_cur:.5f}, et={eta_cur:.5f}, max_harm_l1={mx_l1_now:.3f})",
            flush=True,
        )
        np.savez(OUT_DIR / ckpt_npz_name, W_cur=W_cur, C_tig_cur=C_tig_cur, theta_cur=theta_cur, eta_cur=eta_cur)
        (OUT_DIR / ckpt_sp_name).write_text(json.dumps(work_specs, indent=2), encoding="utf-8")

    # ==========================================================================
    # FINAL EXACT QUANTIZATION (`PYTH` + `harm16` + `SOS-32`) + SLP LOCK-ON!
    # ==========================================================================
    print("\n=== FINAL EXACT QUANTIZATION (`PYTH` + `harm16 <= 65536` + `SOS-32 <= 2^64`) ===", flush=True)
    p_th = best_pyth_pair(theta_cur, mode="cos_sin", max_den=args.max_den)
    p_et = best_pyth_pair(eta_cur, mode="sin_cos", max_den=args.max_den)
    pyth_final = (*p_th, *p_et)
    cn_f, sn_f, chyp_f, se_f_i, ce_f_i, ehyp_f = pyth_final
    assert cn_f**2 + sn_f**2 == chyp_f**2 and se_f_i**2 + ce_f_i**2 == ehyp_f**2
    ct_q, st_q, se_q = cn_f / float(chyp_f), sn_f / float(chyp_f), se_f_i / float(ehyp_f)
    print(f"  Rationalized PYTH_FINAL = {pyth_final} (cos={ct_q:.7f}, sin_th={st_q:.7f}, sin_et={se_q:.7f})", flush=True)

    q32 = (
        quantize_sos32_exact_pocs(C_tig_cur, mask_bool, tau_c=args.tau_c, tau_q=args.tau_q, n_sos=args.n_sos)
        if args.pocs_sos32
        else quantize_sparse_sos32_exact(C_tig_cur, mask_bool, tau_c=args.tau_c, tau_q=args.tau_q)
    )
    C_tig_q = (q32["Cre"].astype(np.float64) + 1j * q32["Cim"].astype(np.float64)) / float(1 << 32)
    mu_tig_q, _ = w1.eval_tig_mu_and_grad(C_tig_q, m_min_wt, L_wt1, L_wt2, ones_rf_wt, k_mu=250)
    print(f"  SOS-32 verified: max_sos={q32['max_sos_ratio']:.8f} <= 1.0, zeroC={q32['zero_frac_C']*100:.1f}%, zeroQ={q32['zero_frac_Q']*100:.1f}%", flush=True)

    B1_q, B2_q = cay_hi.sm36.build_b_matrices(ct_q, st_q, se_q, k_max=250)
    if args.lsb_polish != "none":
        # Gaussian-weighted Chebyshev representation of uniform 1.0 to eliminate Lean evalHarm16 floor bias!
        w_g_ls = np.sqrt(2.0 * r_mid_tc * np.exp(-r_mid_tc**2) * dr_tc + 1.0e-4)
        v_one, *_ = np.linalg.lstsq(cay_hi.phi_f.T * w_g_ls[:, None], np.ones_like(r_mid_tc) * w_g_ls, rcond=1.0e-4)
        M_one = np.outer(v_one, v_one)[None, :, :]
        best_q_b = 1e9
        best_W_q = W_cur.copy()
        best_rows_q = None
        lsb_grid = (0.46, 0.49, 0.50, 0.51, 0.54) if args.pocs_sos32 else (0.44, 0.48, 0.50, 0.52, 0.56)
        for beta_lsb in lsb_grid:
            W_cand = W_cur + (beta_lsb / 65536.0) * M_one
            rq_cand, wm_cand = cay_hi.rows_quantized(W_cand, B1_q, B2_q)
            h16_chk = eval_harm16_int(cay_hi.phi32, wm_cand)
            l1_chk = np.abs(h16_chk[0]) + 2 * np.sum(np.abs(h16_chk[1:]), axis=0)
            if int(np.max(l1_chk)) > 65536:
                continue
            sp_q = refresh_specs_tails(work_specs, rq_cand, mu_tig_q, ct_q, st_q, se_q) if args.live_schur_tails else work_specs
            b_cand = p1257.solve_lp_exact(build_work_chans(sp_q, rq_cand, mu_tig_q, ph_mu_881), 321)["bound"]
            print(f"    [Uniform LSB beta={beta_lsb:.2f}] pre-polish quantized LP = {b_cand:.12f}", flush=True)
            if b_cand < best_q_b:
                best_q_b = b_cand
                best_W_q = W_cand
                best_rows_q = rq_cand
        if args.lsb_polish == "per-harmonic":
            M_one_2d = M_one[0]
            for h_idx in range(7):
                for d_beta in (-0.06, -0.03, +0.03, +0.06):
                    W_cand = best_W_q.copy()
                    W_cand[h_idx] += (d_beta / 65536.0) * M_one_2d
                    rq_cand, wm_cand = cay_hi.rows_quantized(W_cand, B1_q, B2_q)
                    h16_chk = eval_harm16_int(cay_hi.phi32, wm_cand)
                    l1_chk = np.abs(h16_chk[0]) + 2 * np.sum(np.abs(h16_chk[1:]), axis=0)
                    if int(np.max(l1_chk)) > 65536:
                        continue
                    sp_q = refresh_specs_tails(work_specs, rq_cand, mu_tig_q, ct_q, st_q, se_q) if args.live_schur_tails else work_specs
                    b_cand = p1257.solve_lp_exact(build_work_chans(sp_q, rq_cand, mu_tig_q, ph_mu_881), 321)["bound"]
                    if b_cand < best_q_b - 1e-13:
                        best_q_b = b_cand
                        best_W_q = W_cand
                        best_rows_q = rq_cand
                        print(f"    [Harmonic {h_idx} d_beta={d_beta:+.2f}] improved pre-polish quantized LP = {best_q_b:.12f}", flush=True)
        assert best_rows_q is not None
        W_cur = best_W_q
        rows_cay_q = best_rows_q
        final_polish_rounds = 5
    else:
        rows_cay_q, _ = cay_hi.rows_quantized(W_cur, B1_q, B2_q)
        final_polish_rounds = 4

    if args.live_schur_tails:
        work_specs = refresh_specs_tails(work_specs, rows_cay_q, mu_tig_q, ct_q, st_q, se_q)
    work_specs = polish_all_polys(
        work_specs, rows_cay_q, mu_tig_q, ph_mu_881, ct_q, st_q, se_q,
        rounds=final_polish_rounds,
        deg_p_cayley=args.deg_p_cayley, deg_q_cayley=args.deg_q_cayley, deg_p_tiger=args.deg_p_tiger,
    )
    lp_final_q = p1257.solve_lp_exact(build_work_chans(work_specs, rows_cay_q, mu_tig_q, ph_mu_881), 321)
    print(
        f"\n[FINAL QUANTIZED BOUND in {time.time()-t0:.1f}s] {lp_final_q['bound']:.12f} "
        f"(gain vs seed {lp_q0['bound']:.12f}: {(lp_final_q['bound'] - lp_q0['bound'])*1e6:+.4f}e-6)!",
        flush=True,
    )
    np.savez(
        OUT_DIR / quant_npz_name,
        W_cur=W_cur,
        Cre=q32["Cre"],
        Cim=q32["Cim"],
        Qre=q32["Qre"],
        Qim=q32["Qim"],
        pyth_final=np.array(pyth_final, dtype=np.int64),
    )
    (OUT_DIR / quant_sp_name).write_text(json.dumps(work_specs, indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
