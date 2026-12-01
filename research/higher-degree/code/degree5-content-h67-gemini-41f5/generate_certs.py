#!/usr/bin/env python3
"""Offline dual LP/cutting-plane generator for Subtask 5 (Refs #623, #453):
Generates sharded gap-free 2D continuum (u, chi) certificates across all 26 covering pieces
P03..P28 ([3/5, 886227/10^6] supset [3/5, sqrt(pi)/2]) and 23 rational rows of g80 = (1, -4/5, 341/2500).

Workflow on droplet `big` (pinned to cores 0-7):
  1. ./certify_g80_h67 --dump-rows rows_in.txt rows_dump.json 8
  2. taskset -c 0-7 python3 generate_certs.py --spec g80_cover_spec.json --rows-dump rows_dump.json \
       --cpp-bin ./certify_g80_h67 --cpp-src certify_g80_h67.cpp --threads 8

Outputs:
  - certs_manifest.json (< 100 KB)
  - certs_shard_01.json .. certs_shard_NN.json (each strictly < 200 KB)
  - result.json (cryptographic C++17 outward-rounded verification receipt)
"""

import argparse
from bisect import bisect_left, bisect_right
import concurrent.futures
from fractions import Fraction
import json
import math
import os
import subprocess
import sys
import tempfile
import time

import numpy as np
from scipy.optimize import linprog

MAX_EXACT_I64 = (1 << 53) - 1
D_RICE = 1 << 40
D_MULT = 1_000_000_000_000  # 10^12 (< 2^40 << 2^53; |val|<=50 -> |num|<=5e13 < 2^46 << 2^53-1)
D_CAP = 1_000_000_000       # 10^9


# ==================== 1. EXACT RATIONAL KUMMER + CS RICE TANGENTS ====================
DYADIC_S = 1 << 192


def dyadic_lo(q: Fraction, S: int = DYADIC_S) -> Fraction:
    return Fraction((q.numerator * S) // q.denominator, S)


def dyadic_hi(q: Fraction, S: int = DYADIC_S) -> Fraction:
    return Fraction((q.numerator * S + q.denominator - 1) // q.denominator, S)


def atan_inv_int_bounds(q: int, terms: int = 28):
    q2 = q * q
    s = Fraction(0)
    pw = Fraction(1, q)
    for k in range(terms):
        term = pw / (2 * k + 1)
        s = s + term if (k % 2 == 0) else s - term
        pw /= q2
    rem = pw / (2 * terms + 1)
    return (s, s + rem) if (terms % 2 == 0) else (s - rem, s)


def compute_sqrt_pi_bounds():
    a5_lo, a5_hi = atan_inv_int_bounds(5, 28)
    a239_lo, a239_hi = atan_inv_int_bounds(239, 12)
    pi_lo = 16 * a5_lo - 4 * a239_hi
    pi_hi = 16 * a5_hi - 4 * a239_lo
    rt_pi_lo = Fraction(177245385090551602729816748, 10**26)
    rt_pi_hi = Fraction(177245385090551602729816749, 10**26)
    if not (rt_pi_lo * rt_pi_lo <= pi_lo and rt_pi_hi * rt_pi_hi >= pi_hi):
        raise RuntimeError("sqrt(pi) bounds check failed")
    return rt_pi_lo, rt_pi_hi


def exp_neg_rational_bounds(x_frac: Fraction):
    if x_frac == 0:
        return Fraction(1), Fraction(1)
    k = 0
    z = x_frac
    while z > Fraction(1, 2):
        z /= 2
        k += 1
    s = Fraction(1)
    t = Fraction(1)
    for m in range(1, 24):
        t = t * z / m
        s += t
    rem = 2 * (t * z / 24)
    lo_p, hi_p = dyadic_lo(s), dyadic_hi(s + rem)
    for _ in range(k):
        lo_p = dyadic_lo(lo_p * lo_p)
        hi_p = dyadic_hi(hi_p * hi_p)
    return dyadic_lo(Fraction(1) / hi_p), dyadic_hi(Fraction(1) / lo_p)


def kummer_rho_bounds(x_frac: Fraction, rt_pi_lo: Fraction, rt_pi_hi: Fraction):
    terms = max(85, int(4 * x_frac) + 45)
    inv_exp_lo, inv_exp_hi = exp_neg_rational_bounds(x_frac)
    s0_lo = s0_hi = s1_lo = s1_hi = t0_lo = t0_hi = Fraction(1)
    for m in range(1, terms):
        fac = Fraction(2 * m + 1, 2 * m * m) * x_frac
        t0_lo = dyadic_lo(t0_lo * fac)
        t0_hi = dyadic_hi(t0_hi * fac)
        s0_lo += t0_lo
        s0_hi += t0_hi
        s1_lo += dyadic_lo(t0_lo / (m + 1))
        s1_hi += dyadic_hi(t0_hi / (m + 1))
    next_t_hi = dyadic_hi(t0_hi * Fraction(2 * terms + 1, 2 * terms * terms) * x_frac)
    rem0 = dyadic_hi(Fraction(3, 2) * next_t_hi)
    rem1 = dyadic_hi(rem0 / (terms + 1))
    rho_lo = dyadic_lo((rt_pi_lo / 2) * inv_exp_lo * s0_lo)
    rho_hi = dyadic_hi((rt_pi_hi / 2) * inv_exp_hi * (s0_hi + rem0))
    rhop_lo = dyadic_lo((rt_pi_lo / 4) * inv_exp_lo * s1_lo)
    rhop_hi = dyadic_hi((rt_pi_hi / 4) * inv_exp_hi * (s1_hi + rem1))
    return rho_lo, rho_hi, rhop_lo, rhop_hi


def rat_pair(q: Fraction):
    if abs(q.numerator) > MAX_EXACT_I64 or q.denominator > MAX_EXACT_I64:
        raise ValueError(f"Rational {q} exceeds 2^53-1 exact binary64 limit")
    return [int(q.numerator), int(q.denominator)]


def quant_rat(val: float, denom: int = D_MULT, lo_clamp=None, hi_clamp=None) -> Fraction:
    n = int(round(val * denom))
    q = Fraction(n, denom)
    if lo_clamp is not None and q < lo_clamp:
        q = Fraction(lo_clamp)
    if hi_clamp is not None and q > hi_clamp:
        q = Fraction(hi_clamp)
    return q


def ceil_rat(val: float, denom: int = D_CAP) -> Fraction:
    n = int(math.ceil(val * denom - 1e-15))
    return Fraction(n, denom)


def floor_rat(val: float, denom: int = D_CAP) -> Fraction:
    n = int(math.floor(val * denom + 1e-15))
    return Fraction(n, denom)


def build_global_header():
    rt_pi_lo, rt_pi_hi = compute_sqrt_pi_bounds()
    x_tang_nd = [
        [0, 1], [1, 25], [1, 10], [1, 5], [7, 20], [1, 2], [7, 10], [1, 1],
        [13, 10], [17, 10], [11, 5], [14, 5], [7, 2], [9, 2], [11, 2], [7, 1],
        [9, 1], [11, 1], [14, 1], [18, 1], [23, 1], [29, 1], [36, 1], [45, 1], [58, 1],
    ]
    cs_m_tang = [12, 32, 100, 250]
    rho_a, rho_b = [], []
    for n, d in x_tang_nd:
        xk = Fraction(n, d)
        _, rho_hi, rhop_lo, rhop_hi = kummer_rho_bounds(xk, rt_pi_lo, rt_pi_hi)
        ak = dyadic_hi(rho_hi - rhop_lo * xk, D_RICE)
        bk = dyadic_hi(rhop_hi, D_RICE)
        rho_a.append(rat_pair(ak))
        rho_b.append(rat_pair(bk))
    for m in cs_m_tang:
        ak = Fraction(m * m + 1, 2 * m)
        bk = Fraction(1, 2 * m)
        rho_a.append(rat_pair(ak))
        rho_b.append(rat_pair(bk))

    t_knots = [
        [0, 1], [1, 8], [1, 4], [3, 8], [1, 2], [3, 4], [1, 1], [5, 4], [3, 2], [7, 4],
        [2, 1], [5, 2], [3, 1], [7, 2], [4, 1], [9, 2], [5, 1], [6, 1], [7, 1], [8, 1],
        [9, 1], [10, 1], [11, 1], [12, 1], [13, 1], [14, 1], [15, 1], [16, 1], [17, 1],
        [18, 1], [19, 1], [20, 1], [21, 1], [22, 1], [23, 1], [24, 1], [25, 1], [26, 1],
        [27, 1], [28, 1], [29, 1], [30, 1], [31, 1], [32, 1], [33, 1], [34, 1], [36, 1],
    ]
    c_rat = [
        [1, 4], [1, 2], [1, 1], [2, 1], [4, 1], [8, 1], [16, 1],
        [24, 1], [36, 1], [54, 1], [80, 1], [120, 1],
    ]
    s_gram = [
        [2, 1], [3, 1], [9, 2], [7, 1], [12, 1],
        [20, 1], [35, 1], [60, 1], [100, 1],
    ]
    lams_rice = [
        [1, 3], [2, 3], [1, 1], [3, 2], [2, 1], [3, 1], [9, 2],
        [6, 1], [8, 1], [11, 1], [15, 1], [20, 1], [28, 1], [40, 1],
    ]
    return {
        "U0_cut": [1024, 1],
        "eps_K": [1, 10000],
        "t_knots": t_knots,
        "c_rat": c_rat,
        "s_gram": s_gram,
        "x_tang_num_den": x_tang_nd,
        "cs_m_tang": cs_m_tang,
        "rho_a": rho_a,
        "rho_b": rho_b,
        "lams_rice": lams_rice,
    }


# ==================== 2. PYTHON REPLICA OF C++17 ROW ENCLOSURES & DUAL SOLVER ====================
class RowModel:
    """Fast vectorized evaluator replicating certify_g80_h67.cpp's outward-rounded panel bounds."""

    def __init__(self, rdump: dict, rspec: dict, hdr: dict):
        self.tag = rdump["tag"]
        self.rspec = rspec
        self.S5_lo = float(rdump["S5_lo"])
        self.psi0_lo = float(rdump["psi0_lo"])
        self.psi0_hi = float(rdump["psi0_hi"])
        self.Ls_hi = float(rdump["Ls_hi"])
        self.C_psi2_hi = float(rdump["C_psi2_hi"])
        self.kq_lo = float(rdump["kq_lo"])
        self.kq_hi = float(rdump["kq_hi"])
        self.nu5_sq_eta_lo = float(rdump["nu5_sq_eta_lo"])
        self.nu5_sq_eta_hi = float(rdump["nu5_sq_eta_hi"])
        self.M_hp_hi = [float(x) for x in rdump["M_hp_hi"]]
        self.H_max_hi = [float(x) for x in rdump["H_max_hi"]]
        self.A_max_hi = [float(x) for x in rdump["A_max_hi"]]
        self.B_max_hi = [float(x) for x in rdump["B_max_hi"]]
        self.P_inf_lo = [float(x) for x in rdump["P_inf_lo"]]
        self.P_inf_hi = [float(x) for x in rdump["P_inf_hi"]]
        self.w_edges = np.array(rdump["w_edges"], dtype=np.float64)
        self.NW = len(self.w_edges) - 1
        self.h_lo = [np.array(rdump[f"h{c}_lo"], dtype=np.float64) for c in range(3)]
        self.h_hi = [np.array(rdump[f"h{c}_hi"], dtype=np.float64) for c in range(3)]
        self.hp_lo = [np.array(rdump[f"hp{c}_lo"], dtype=np.float64) for c in range(3)]
        self.hp_hi = [np.array(rdump[f"hp{c}_hi"], dtype=np.float64) for c in range(3)]
        self.gpsi_lo = np.array(rdump["gpsi_lo"], dtype=np.float64)
        self.gpsi_hi = np.array(rdump["gpsi_hi"], dtype=np.float64)
        self.psi_s_nodes = np.array(rdump["psi_s_nodes"], dtype=np.float64)
        self.psi_vals_hi = np.array(rdump["psi_vals_hi"], dtype=np.float64)
        self.Gfy_lo = [np.array(rdump[f"Gfy{c}_lo"], dtype=np.float64) for c in range(3)]
        self.Gfy_hi = [np.array(rdump[f"Gfy{c}_hi"], dtype=np.float64) for c in range(3)]

        # Precompute FY T-panels on [0, 24]:
        j_idx = np.arange(240, dtype=np.float64)
        ta = 24.0 * (j_idx / 240.0)
        tb = 24.0 * ((j_idx + 1.0) / 240.0)
        self.fy_tb = tb
        self.fy_rt_hi = np.sqrt(tb) * (1.0 + 1e-14)
        self.fy_wt_hi = (np.exp(-ta) - np.exp(-tb)) * (1.0 + 1e-13)
        i_idx = np.arange(256, dtype=np.float64)
        self.fy_sa = 8.0 * (i_idx / 256.0)
        self.fy_sb = 8.0 * ((i_idx + 1.0) / 256.0)
        self.fy_s2_lo = (self.fy_sa ** 2) * (1.0 - 1e-14)

        # Precompute surgical piecewise-dense U-panels on [0, U0]:
        # 384 on [0, 3] (dU=1/128), 96 on [3, 6] (dU=1/32), 64 on [6, 20], 48 on [20, 128], 48 on [128, U0] (N_U = 640):
        self.U0 = float(hdr["U0_cut"][0]) / float(hdr["U0_cut"][1])
        self.eps_K = float(hdr["eps_K"][0]) / float(hdr["eps_K"][1])
        segs = [
            np.linspace(0.0, 3.0, 385)[:-1],
            np.linspace(3.0, 6.0, 97)[:-1],
            np.linspace(6.0, 20.0, 65)[:-1],
            np.linspace(20.0, 128.0, 49)[:-1],
            np.linspace(128.0, self.U0, 49),
        ]
        u_grid = np.concatenate(segs)
        self.Ua = u_grid[:-1]
        self.Ub = u_grid[1:]
        self.N_U = len(self.Ua)
        self.Um = 0.5 * (self.Ua + self.Ub)
        self.dU_rad = 0.5 * (self.Ub - self.Ua)

        self.c_rat = np.array([n / d for n, d in hdr["c_rat"]], dtype=np.float64)
        self.s_gram = np.array([n / d for n, d in hdr["s_gram"]], dtype=np.float64)
        self.rho_a = np.array([n / d for n, d in hdr["rho_a"]], dtype=np.float64)
        self.rho_b = np.array([n / d for n, d in hdr["rho_b"]], dtype=np.float64)
        self.lams_rice = np.array([n / d for n, d in hdr["lams_rice"]], dtype=np.float64)
        self.t_knots = np.array([n / d for n, d in hdr["t_knots"]], dtype=np.float64)

        # Precompute Stein panel bounds [N_U, K_rat]:
        # Exact rational Stein identity for f_m(U) = c_m/(c_m + U):
        #   st_base(U) = U f_m(U) - (f_m(U) + U f_m'(U)) = c_m - c_m^2/(c_m + U) - c_m^2/(c_m + U)^2
        #   (strictly increasing in U >= 0, with E_{Exp(1)}[st_base(U)] == 0 identically!)
        #   st_v(U) = -c_m^2/(c_m + U)^2,  st_r(U) = c_m U / (c_m + U)^2
        K_rat = len(self.c_rat)
        self.st_base_lo = np.zeros((self.N_U, K_rat))
        self.st_base_hi = np.zeros((self.N_U, K_rat))
        self.st_v_lo = np.zeros((self.N_U, K_rat))
        self.st_v_hi = np.zeros((self.N_U, K_rat))
        self.st_r_lo = np.zeros((self.N_U, K_rat))
        self.st_r_hi = np.zeros((self.N_U, K_rat))
        for m, cm in enumerate(self.c_rat):
            cp_lo = cm + self.Ua
            cp_hi = cm + self.Ub
            den_lo = cp_lo ** 2
            den_hi = cp_hi ** 2
            cm2 = cm * cm
            # Monotone increasing endpoint evaluation matching C++ eval_stein_base_panel:
            self.st_base_lo[:, m] = cm - cm2 / cp_lo - cm2 / den_lo - 1e-12
            self.st_base_hi[:, m] = cm - cm2 / cp_hi - cm2 / den_hi + 1e-12
            # -cm^2 / (cm + U)^2 in [-cm^2/den_lo, -cm^2/den_hi]:
            self.st_v_lo[:, m] = -cm2 / den_lo - 1e-13
            self.st_v_hi[:, m] = -cm2 / den_hi + 1e-13
            # cm * U / (cm + U)^2 in [cm*Ua/den_hi, cm*Ub/den_lo]:
            self.st_r_lo[:, m] = (cm * self.Ua) / den_hi - 1e-13
            self.st_r_hi[:, m] = (cm * self.Ub) / den_lo + 1e-13

    def eval_range_on_w(self, pan_lo: np.ndarray, pan_hi: np.ndarray, va: float, vb: float, inf_bnd: float):
        lo = 1e300
        hi = -1e300
        if va <= 256.0 and (va < 256.0 or vb <= 256.0):
            a = max(0.0, va)
            b = min(vb, 256.0)
            j0 = max(0, min(self.NW - 1, bisect_left(self.w_edges, a) - 1))
            j1 = max(j0, min(self.NW - 1, bisect_right(self.w_edges, b) - 1))
            lo = min(lo, float(np.min(pan_lo[j0 : j1 + 1])))
            hi = max(hi, float(np.max(pan_hi[j0 : j1 + 1])))
        if vb > 256.0:
            lo = min(lo, -inf_bnd)
            hi = max(hi, inf_bnd)
        return lo, hi

    def eval_gpsi_panels_hi(self, u_lo: float, u_hi: float) -> np.ndarray:
        out = np.zeros(self.N_U, dtype=np.float64)
        sn = self.psi_s_nodes
        p_hi = self.psi_vals_hi
        n_sn = len(sn)
        for i in range(self.N_U):
            va = u_lo * self.Ua[i]
            vb = u_hi * self.Ub[i]
            hi = -1e300
            if va <= 64.0 and (va < 64.0 or vb <= 64.0):
                sa = math.sqrt(max(0.0, va))
                sb = min(8.0, math.sqrt(min(64.0, vb)))
                m0 = max(0, min(n_sn - 2, bisect_left(sn, sa) - 1))
                for m in range(m0, n_sn - 1):
                    e0 = float(sn[m])
                    e1 = float(sn[m + 1])
                    if e0 > sb:
                        break
                    if e1 < sa:
                        continue
                    sub_lo = max(sa, e0)
                    sub_hi = min(sb, e1)
                    if sub_hi < sub_lo:
                        continue
                    # Exact concave quadratic on [sub_lo, sub_hi]:
                    # pm_hi + ((pp_hi - pm_hi)/(e1 - e0)) * (s - e0) - kq_lo * s^2
                    pm = float(p_hi[m])
                    pp = float(p_hi[m + 1])
                    slope = (pp - pm) / (e1 - e0)
                    c0_s = pm - slope * e0
                    s_vtx = slope / (2.0 * self.kq_lo)
                    cand = max(
                        c0_s + slope * sub_lo - self.kq_lo * (sub_lo ** 2),
                        c0_s + slope * sub_hi - self.kq_lo * (sub_hi ** 2),
                    )
                    if sub_lo <= s_vtx <= sub_hi:
                        cand = max(cand, c0_s + (slope ** 2) / (4.0 * self.kq_lo))
                    if cand > hi:
                        hi = cand
            if vb > 64.0:
                sub_lo = max(64.0, va)
                ds_hi = math.sqrt(vb) - 8.0
                psi8_hi = float(p_hi[-1])
                hi = max(hi, psi8_hi + self.Ls_hi * ds_hi - self.kq_lo * sub_lo)
            out[i] = hi + 2e-8
        return out

    def eval_fy_hi(self, base_ch: int, sig: float, lam: float, k_val: float, u_hi: float) -> float:
        G_lo = self.Gfy_lo[base_ch] + sig * self.Gfy_lo[2]
        G_hi = self.Gfy_hi[base_ch] + sig * self.Gfy_hi[2]
        ks_a = k_val * self.fy_sa
        ks_b = k_val * self.fy_sb
        ks_lo = np.minimum(ks_a, ks_b)
        ks_hi = np.maximum(ks_a, ks_b)
        d_hi = np.maximum(np.abs(G_lo - ks_hi), np.abs(G_hi - ks_lo))
        MG0 = 2.0 + abs(sig) * 2.0
        k_abs = abs(k_val)

        # Broadcast [NT_FY, NS_FY]:
        sup_grid = np.max(self.fy_rt_hi[:, None] * d_hi[None, :] - lam * self.fy_s2_lo[None, :], axis=1)
        sup_grid = np.maximum(0.0, sup_grid)
        s_star = np.maximum(8.0, (self.fy_rt_hi * k_abs) / (2.0 * lam))
        ext_bd = np.where(
            s_star <= 8.0000001,
            self.fy_rt_hi * (MG0 + 8.0 * k_abs) - 64.0 * lam,
            self.fy_rt_hi * MG0 + self.fy_tb * (k_abs ** 2) / (4.0 * lam),
        )
        sup_tot = np.maximum(sup_grid, ext_bd)
        integral_hi = float(np.sum(sup_tot * self.fy_wt_hi))
        tail24 = (6.25 * MG0 + 25.0 * (k_abs ** 2) / (4.0 * lam)) * math.exp(-24.0) * 1.0001
        return lam * u_hi + integral_hi + tail24

    def optimize_fy(self, base_ch: int, sig: float, u_hi: float):
        h0 = 0.5 * (float(self.h_lo[base_ch][0] + sig * self.h_lo[2][0]) +
                    float(self.h_hi[base_ch][0] + sig * self.h_hi[2][0]))
        best_val = 1e300
        best_lk = (1.0, 0.0)
        for k_fac in (0.0, 0.35, 0.65, 0.85, 1.0):
            kv = k_fac * h0
            for lam in (0.08, 0.14, 0.22, 0.35, 0.55, 0.85, 1.3, 2.0, 3.2, 5.0, 8.0, 13.0):
                val = self.eval_fy_hi(base_ch, sig, lam, kv, u_hi)
                if val < best_val:
                    best_val = val
                    best_lk = (lam, kv)
        # Local coordinate refinement:
        lam0, k0 = best_lk
        for step in (0.25, 0.08):
            for dlam in (-step, 0.0, step):
                lam_c = max(0.02, lam0 * (1.0 + dlam))
                for dk in (-step, 0.0, step):
                    k_c = k0 + dk * max(0.1, abs(h0))
                    val = self.eval_fy_hi(base_ch, sig, lam_c, k_c, u_hi)
                    if val < best_val:
                        best_val = val
                        lam0, k0 = lam_c, k_c
        lam_q = quant_rat(lam0, 10000, lo_clamp=Fraction(1, 500))
        k_q = quant_rat(k0, 10000)
        cfy_exact = self.eval_fy_hi(base_ch, sig, float(lam_q), float(k_q), u_hi)
        cap_q = ceil_rat(cfy_exact + 5e-7, D_CAP)
        return lam_q, k_q, cap_q

    def build_kp_nodes(self, base_ch: int, sig: float, u_lo: float, u_hi: float):
        hp_lo = self.hp_lo[base_ch] + sig * self.hp_lo[2]
        hp_hi = self.hp_hi[base_ch] + sig * self.hp_hi[2]
        pinf_lo = self.P_inf_lo[base_ch] + sig * self.P_inf_lo[2]
        pinf_hi = self.P_inf_hi[base_ch] + sig * self.P_inf_hi[2]
        pinf_abs = max(abs(pinf_lo), abs(pinf_hi))

        KP_lo = np.zeros(self.NW + 1, dtype=np.float64)
        KP_hi = np.zeros(self.NW + 1, dtype=np.float64)
        e40 = math.exp(-40.0)
        inv_rt3_lo = (256.0 + 40.0 * u_hi) ** (-1.5)
        cands = [pinf_lo * inv_rt3_lo, pinf_lo / 4096.0, pinf_hi * inv_rt3_lo, pinf_hi / 4096.0]
        tail40 = (pinf_abs / 4096.0) * e40 * 1.01
        KP_lo[self.NW] = min(cands) * (1.0 - e40) - tail40
        KP_hi[self.NW] = max(cands) * (1.0 - e40) + tail40

        dw = np.diff(self.w_edges)
        r_lo_arr = np.exp(-dw / max(1e-15, u_lo))
        r_hi_arr = np.exp(-dw / max(1e-15, u_hi))
        for j in range(self.NW - 1, -1, -1):
            r_lo = float(r_lo_arr[j])
            r_hi = float(r_hi_arr[j])
            hlo = float(hp_lo[j])
            hhi = float(hp_hi[j])
            Klo = float(KP_lo[j + 1])
            Khi = float(KP_hi[j + 1])
            KP_lo[j] = (hlo + r_lo * (Klo - hlo)) if Klo >= hlo else (Klo + (1.0 - r_hi) * (hlo - Klo))
            KP_hi[j] = (hhi + r_hi * (Khi - hhi)) if Khi >= hhi else (Khi + (1.0 - r_lo) * (hhi - Khi))
        return KP_lo, KP_hi, pinf_abs / 4096.0

    def build_sector_tools(self, base_ch: int, sig: float, u_lo: float, u_hi: float, chi_hi: float,
                           include_jm1: bool, include_om: bool, theta_val: float):
        """Precompute scalar offsets and [N_U] panel vectors for FY, B_X, F_Lam, JM1, Om."""
        h_lo = self.h_lo[base_ch] + sig * self.h_lo[2]
        h_hi = self.h_hi[base_ch] + sig * self.h_hi[2]
        hp_lo = self.hp_lo[base_ch] + sig * self.hp_lo[2]
        hp_hi = self.hp_hi[base_ch] + sig * self.hp_hi[2]
        Hmax = self.H_max_hi[base_ch] + abs(sig) * self.H_max_hi[2]
        Amax = self.A_max_hi[base_ch] + abs(sig) * self.A_max_hi[2]
        Bmax = self.B_max_hi[base_ch] + abs(sig) * self.B_max_hi[2]
        Mhp = self.M_hp_hi[base_ch] + abs(sig) * self.M_hp_hi[2]

        # 1. FY:
        lam_FY, k_FY, C_FY_cap = self.optimize_fy(base_ch, sig, u_hi)
        fy_off = float(C_FY_cap) ** 2
        fy_pan = np.zeros(self.N_U, dtype=np.float64)

        # 2. B_X: choose m_h at v_ref = 0.85 * u_mid
        u_mid = 0.5 * (u_lo + u_hi)
        j_ref = max(0, min(self.NW - 1, bisect_left(self.w_edges, 0.85 * u_mid) - 1))
        m_h_q = quant_rat(0.5 * float(h_lo[j_ref] + h_hi[j_ref]), 100000)
        m_h_f = float(m_h_q)
        bx_pan = np.zeros(self.N_U, dtype=np.float64)

        # 3. F_Lam: s_Lam = 1/2, m_a at v_ref
        s_Lam_q = Fraction(1, 2)
        v_ref = 0.5 * (self.w_edges[j_ref] + self.w_edges[j_ref + 1])
        a_ref = 0.5 * float(h_lo[j_ref] + h_hi[j_ref]) + v_ref * 0.5 * float(hp_lo[j_ref] + hp_hi[j_ref])
        m_a_q = quant_rat(a_ref, 100000)
        m_a_f = float(m_a_q)
        d1_hi = u_hi * min(2.0, math.sqrt(0.5 * chi_hi))
        d2_hi = u_hi * min(1.0, math.sqrt(0.5 * chi_hi))
        flam_pan = np.zeros(self.N_U, dtype=np.float64)

        hp_inf_b = max(abs(self.P_inf_lo[base_ch]), abs(self.P_inf_hi[base_ch])) / 4096.0
        hp_inf_2 = max(abs(self.P_inf_lo[2]), abs(self.P_inf_hi[2])) / 4096.0
        for i in range(self.N_U):
            va = u_lo * self.Ua[i]
            vb = u_hi * self.Ub[i]
            # Match C++ TiltedSector::eval_h / eval_hp exactly (channel interval union first, then + sig * ch2):
            hb_lo, hb_hi = self.eval_range_on_w(self.h_lo[base_ch], self.h_hi[base_ch], va, vb, self.H_max_hi[base_ch])
            h2_lo, h2_hi = self.eval_range_on_w(self.h_lo[2], self.h_hi[2], va, vb, self.H_max_hi[2])
            hlo_i = hb_lo + (sig * h2_lo if sig >= 0.0 else sig * h2_hi)
            hhi_i = hb_hi + (sig * h2_hi if sig >= 0.0 else sig * h2_lo)

            hpb_lo, hpb_hi = self.eval_range_on_w(self.hp_lo[base_ch], self.hp_hi[base_ch], va, vb, hp_inf_b)
            hp2_lo, hp2_hi = self.eval_range_on_w(self.hp_lo[2], self.hp_hi[2], va, vb, hp_inf_2)
            hplo_i = hpb_lo + (sig * hp2_lo if sig >= 0.0 else sig * hp2_hi)
            hphi_i = hpb_hi + (sig * hp2_hi if sig >= 0.0 else sig * hp2_lo)

            dh2 = max((hlo_i - m_h_f) ** 2, (hhi_i - m_h_f) ** 2)
            bx_pan[i] = u_hi * self.Ub[i] * dh2 + 5e-8

            vhp_cands = [va * hplo_i, va * hphi_i, vb * hplo_i, vb * hphi_i]
            vhp_lo, vhp_hi = min(vhp_cands), max(vhp_cands)
            da2 = max((hlo_i + vhp_lo - m_a_f) ** 2, (hhi_i + vhp_hi - m_a_f) ** 2)
            b2 = 4.0 * max(vhp_lo ** 2, vhp_hi ** 2)
            flam_pan[i] = (d1_hi * da2 / 0.5) + (d2_hi * b2 / 2.0) + 5e-8

        # 4. Optional KP_nodes for JM1 and/or Om:
        jm1_off = 0.0
        jm1_pan = np.zeros(self.N_U, dtype=np.float64)
        beta_J_q = Fraction(0)
        gamma_J_q = Fraction(1, 2)
        lamK_J_q = Fraction(0)
        xs_J_q = []

        om_off = 0.0
        om_pan = np.zeros(self.N_U, dtype=np.float64)
        c_Om_q = Fraction(0)

        if include_jm1 or include_om:
            KP_lo, KP_hi, kp_inf = self.build_kp_nodes(base_ch, sig, u_lo, u_hi)
            kp_pan_lo = np.zeros(self.N_U, dtype=np.float64)
            kp_pan_hi = np.zeros(self.N_U, dtype=np.float64)
            for i in range(self.N_U):
                va = u_lo * self.Ua[i]
                vb = u_hi * self.Ub[i]
                lo_i, hi_i = 1e300, -1e300
                if va <= 256.0 and (va < 256.0 or vb <= 256.0):
                    a = max(0.0, va)
                    b = min(vb, 256.0)
                    j0 = max(0, min(self.NW - 1, bisect_left(self.w_edges, a) - 1))
                    j1 = max(j0, min(self.NW - 1, bisect_right(self.w_edges, b) - 1))
                    lo_i = min(lo_i, float(np.min(KP_lo[j0 : j1 + 2])))
                    hi_i = max(hi_i, float(np.max(KP_hi[j0 : j1 + 2])))
                if vb > 256.0:
                    lo_i = min(lo_i, -kp_inf)
                    hi_i = max(hi_i, kp_inf)
                kp_pan_lo[i] = lo_i
                kp_pan_hi[i] = hi_i

            if include_om:
                kp_ref = 0.5 * float(KP_lo[j_ref] + KP_hi[j_ref])
                c_Om_q = quant_rat(2.0 * kp_ref, 100000)
                half_c = 0.5 * float(c_Om_q)
                u3_hi = u_hi ** 3
                om_off = theta_val * chi_hi * u3_hi * 0.375 * (float(c_Om_q) ** 2)
                sq_hi = np.maximum((kp_pan_lo - half_c) ** 2, (kp_pan_hi - half_c) ** 2)
                om_pan = (theta_val * chi_hi * u3_hi) * (1.5 * self.Ub * sq_hi) + 1e-9

            if include_jm1:
                # Choose Kantorovich JM1 parameters targeting conditional Jensen K_X(u) delta^{3/2}:
                # Note K'_j < 0 on g80, so beta_J = 0, lamK_J = 0, gamma_J = 1/1000 centers the square at 0
                # with c1_J = c2_J = 0 (zero linear/M_lambda overhead!) and A_q = 1.501.
                gamma_J_q = Fraction(1, 1000)
                beta_J_q = Fraction(0)
                bJ = float(beta_J_q)
                gJ = float(gamma_J_q)
                A_q = 1.5 + gJ
                kp0 = bJ / (2.0 * A_q)
                lamK_J_q = Fraction(0)
                lJ = float(lamK_J_q)

                # Evaluate H_top at t_knots to build nondecreasing xs_J:
                M_k = len(self.t_knots) - 1
                xs_raw = []
                cur_x = -1e300
                for m in range(M_k):
                    tm = float(self.t_knots[m + 1])
                    va = u_lo * float(self.t_knots[m])
                    vb = u_hi * tm
                    j0 = max(0, min(self.NW - 1, bisect_left(self.w_edges, min(255.9, va)) - 1))
                    j1 = max(j0, min(self.NW - 1, bisect_right(self.w_edges, min(256.0, vb)) - 1))
                    klo = float(np.min(KP_lo[j0 : j1 + 2]))
                    khi = float(np.max(KP_hi[j0 : j1 + 2]))
                    sq_m = max((klo - kp0) ** 2, (khi - kp0) ** 2)
                    q_hi = A_q * sq_m - ((bJ ** 2) / (4.0 * A_q) + lJ)
                    q_lo = -((bJ ** 2) / (4.0 * A_q) + lJ)
                    x_m = max(va * q_lo, va * q_hi, vb * q_lo, vb * q_hi)
                    cur_x = max(cur_x, x_m)
                    xs_raw.append(cur_x)
                xs_J_q = []
                prev_q = Fraction(-10**9, 1)
                for xv in xs_raw:
                    xq = quant_rat(xv + 1e-7, 10_000_000)
                    if xq < prev_q:
                        xq = prev_q
                    xs_J_q.append(xq)
                    prev_q = xq

                xs_f = np.array([float(x) for x in xs_J_q], dtype=np.float64)
                dt_k = np.diff(self.t_knots)
                K_pref = np.concatenate([[0.0], np.cumsum(dt_k * xs_f)])
                kant_int = float(np.sum(xs_f[:-1] * (np.exp(-self.t_knots[:-2]) - np.exp(-self.t_knots[1:-1]))))
                kant_int += float(xs_f[-1]) * math.exp(-float(self.t_knots[-2])) + math.exp(-float(self.t_knots[-1])) / self.eps_K

                c1_J = (bJ ** 2) / 3.0 + lJ
                c2_J = (bJ ** 2) / (4.0 * gJ) + lJ
                lin_u_hi = max(c1_J * u_lo, c1_J * u_hi)
                x1_m = max(0.0, c1_J)
                x2_m = max(0.0, c2_J)
                R_m = math.sqrt(0.5 * chi_hi * (u_hi ** 2))
                Mlam = min(2.0 * u_hi * x1_m + u_hi * x2_m, R_m * math.hypot(x1_m, x2_m)) if (x1_m > 0 or x2_m > 0) else 0.0
                del_hi = chi_hi * (u_hi ** 2)
                jm1_off = del_hi * (lin_u_hi + Mlam + kant_int) + 1e-8

                for i in range(self.N_U):
                    va = u_lo * self.Ua[i]
                    vb = u_hi * self.Ub[i]
                    klo, khi = kp_pan_lo[i], kp_pan_hi[i]
                    sq_max = max((klo - kp0) ** 2, (khi - kp0) ** 2)
                    sq_min = 0.0 if (klo <= kp0 <= khi) else min((klo - kp0) ** 2, (khi - kp0) ** 2)
                    q_hi = A_q * sq_max - ((bJ ** 2) / (4.0 * A_q) + lJ)
                    q_lo = A_q * sq_min - ((bJ ** 2) / (4.0 * A_q) + lJ)
                    x_top = max(va * q_lo, va * q_hi, vb * q_lo, vb * q_hi)
                    kant_pl = max(0.0, float(np.max(self.t_knots[1:] * x_top - K_pref[1:])))
                    dx_pos = max(0.0, x_top - float(xs_f[-1]))
                    phi_kant = kant_pl + 0.5 * self.eps_K * (dx_pos ** 2)
                    jm1_pan[i] = del_hi * phi_kant + 1e-8

        return {
            "lam_FY": lam_FY, "k_FY": k_FY, "C_FY_cap": C_FY_cap,
            "m_h": m_h_q, "s_Lam": s_Lam_q, "m_a": m_a_q,
            "beta_J": beta_J_q, "gamma_J": gamma_J_q, "lamK_J": lamK_J_q, "xs_J": xs_J_q,
            "c_Om": c_Om_q,
            "fy_off": fy_off, "fy_pan": fy_pan,
            "bx_pan": bx_pan, "flam_pan": flam_pan,
            "jm1_off": jm1_off, "jm1_pan": jm1_pan,
            "om_off": om_off, "om_pan": om_pan,
            "Hmax": Hmax, "Amax": Amax, "Bmax": Bmax, "Mhp": Mhp,
        }


def eval_psi_cone_K_exact(a: float, b: float, lamS: float, muS: float) -> float:
    if muS * (lamS - a) >= lamS * abs(b):
        return (a * a) / lamS + (b * b) / muS
    nb = max(0.0, lamS - a + abs(b))
    return 2.0 * a - lamS + (nb * nb) / (lamS + muS)


def eval_psi_cone_K_box_hi(A_lo: float, A_hi: float, B_lo: float, B_hi: float, lamS: float, muS: float) -> float:
    return max(
        eval_psi_cone_K_exact(A_lo, B_lo, lamS, muS),
        eval_psi_cone_K_exact(A_lo, B_hi, lamS, muS),
        eval_psi_cone_K_exact(A_hi, B_lo, lamS, muS),
        eval_psi_cone_K_exact(A_hi, B_hi, lamS, muS),
    )


def primal_vr_argmax(a: float, b: float, lamS: float, muS: float):
    """Exact maximizer (v*, r*) in [-1, inf) x [0, inf) of -2 a v - 2 b r - lamS v^2 - muS r^2."""
    # Note: Cone K has dual Psi_K: wait — check what primal cone K corresponds to C++ eval_psi_cone_K_hi!
    # Look at C++ lines 1867-1871:
    #   interior muS*(lamS - A) >= lamS*|B| -> A^2/lamS + B^2/muS (maximizer v = -A/lamS, r = -B/muS on {1 + v + |r|? No!})
    # Let's check! What constraint gives interior muS*(lamS - A) >= lamS*|B|?!
    # Maximize -2 A v - 2 B r - lamS v^2 - muS r^2 subject to 1 + v - |r| >= 0 (i.e. |r| <= 1 + v, v >= -1)!!
    # Check KKT on |r| <= 1 + v:
    #   Unconstrained: v* = -A/lamS, r* = -B/muS. Feasible iff |-B/muS| <= 1 - A/lamS <=> muS*(lamS - A) >= lamS*|B|!
    #   Boundary |r| = 1 + v (r = sgn(-B)*(1 + v), v >= -1):
    #     -2 A v + 2 |B| (1 + v) - lamS v^2 - muS (1 + v)^2
    #     Let w = 1 + v >= 0: -2 A (w - 1) + 2 |B| w - lamS (w - 1)^2 - muS w^2
    #     = 2 A - lamS + 2 (lamS - A + |B|) w - (lamS + muS) w^2
    #     Maximized over w >= 0 at w* = max(0, lamS - A + |B|) / (lamS + muS), value = 2 A - lamS + w*^2 * (lamS + muS)!!
    # EXACT 100% MATCH! Cone K is {(v, r) in R^2 : |r| <= 1 + v}!!
    if muS * (lamS - a) >= lamS * abs(b):
        return -a / lamS, -b / muS
    w = max(0.0, lamS - a + abs(b)) / (lamS + muS)
    v = w - 1.0
    r = w if (-b >= 0.0) else -w
    return v, r


def solve_dual_kelley(
    rm: RowModel,
    mode: str,  # "INFEAS_R1", "KAEP_DF", "H7_ALLOW"
    t_a_q: Fraction, u_lo_q: Fraction, u_hi_q: Fraction, chi_lo_q: Fraction, chi_hi_q: Fraction,
    eta_AB_q: Fraction, kap_AB_q: Fraction,
    w_blend_q: Fraction, tilt1: dict, tilt2: dict,
    include_jm1: bool = False, theta_q: Fraction = Fraction(0),
):
    """Solve the joint sector + law-class dual via 3-iteration Kelley cutting-plane HiGHS LP,
    returning (best_margin, quantized_cert_dict) or (margin > 0, None)."""
    t_a = float(t_a_q)
    u_lo = float(u_lo_q)
    u_hi = float(u_hi_q)
    chi_lo = float(chi_lo_q)
    chi_hi = float(chi_hi_q)
    eta_AB = float(eta_AB_q)
    kap_AB = float(kap_AB_q)
    w_bl = float(w_blend_q)

    c6 = 4045313.0 / 100000.0
    M3_hi = 6.0 + 9.0 * chi_hi + c6 * chi_hi * math.sqrt(chi_hi)
    rho_star_hi = 886227.0 / 1000000.0
    e1 = 0.8

    is_infeas = (mode == "INFEAS_R1")
    is_allow = (mode == "H7_ALLOW")
    theta_f = float(theta_q)

    sigA = (1.0 - w_bl) * 0.35 + w_bl * 0.40
    sigB = (1.0 - w_bl) * 0.125 + w_bl * 0.15

    mu0_1 = Fraction(tilt1["mu0"][0], tilt1["mu0"][1])
    mug_1 = Fraction(tilt1["mug"][0], tilt1["mug"][1])
    b_1 = Fraction(tilt1["b"][0], tilt1["b"][1])
    mu0_2 = Fraction(tilt2["mu0"][0], tilt2["mu0"][1])
    mug_2 = Fraction(tilt2["mug"][0], tilt2["mug"][1])
    b_2 = Fraction(tilt2["b"][0], tilt2["b"][1])

    mu0_w_q = (1 - w_blend_q) * mu0_1 + w_blend_q * mu0_2
    b_w_q = (1 - w_blend_q) * b_1 + w_blend_q * b_2
    mug_w_q = (1 - w_blend_q) * mug_1 + w_blend_q * mug_2

    if not is_infeas:
        stA = rm.build_sector_tools(0, sigA, u_lo, u_hi, chi_hi, include_jm1, is_allow, theta_f)
        stB = rm.build_sector_tools(1, sigB, u_lo, u_hi, chi_hi, include_jm1, is_allow, theta_f)
        if b_w_q > 0:
            c3_hi_q = Fraction(1329341, 1000000)
            c_sq = stA["C_FY_cap"] ** 2 + stB["C_FY_cap"] ** 2
            C_cap_sq_q = ceil_rat(float(c_sq) + 2e-6, D_CAP)
            if C_cap_sq_q < c_sq:
                C_cap_sq_q = c_sq
            target_x = float(c3_hi_q) * math.sqrt(float(C_cap_sq_q)) / float(mug_w_q)
            x_cap_q = ceil_rat(target_x + 5e-6, D_CAP)
            while (x_cap_q * mug_w_q) ** 2 < (c3_hi_q ** 2) * C_cap_sq_q:
                x_cap_q += Fraction(1, D_CAP)
            mu_eff_q = max(mu0_w_q - b_w_q * x_cap_q, mug_w_q)
        else:
            C_cap_sq_q = Fraction(0)
            x_cap_q = Fraction(0)
            mu_eff_q = mu0_w_q
        mu_eff = float(mu_eff_q)
        if mu_eff <= 0.0:
            return +1.0, None
        gpsi_pan_hi = rm.eval_gpsi_panels_hi(u_lo, u_hi)
        base_const_off = -4.0 * mu_eff * (kap_AB * (rm.S5_lo + rm.nu5_sq_eta_lo) + eta_AB)
        base_pan_vec = (4.0 * mu_eff * kap_AB) * gpsi_pan_hi
    else:
        stA = stB = None
        C_cap_sq_q = x_cap_q = Fraction(0)
        mu_eff_q = mu0_w_q
        mu_eff = float(mu_eff_q)
        base_const_off = 1.0
        base_pan_vec = np.zeros(rm.N_U, dtype=np.float64)

    # Variable layout for HiGHS LP:
    # Law multipliers (split free vars into pos - neg or use bounds (None, None)):
    #   0: tau (epigraph margin to minimize!)
    #   1: c0 (free)
    #   2: c1 (free)
    #   3: a2_hi (>= 0)
    #   4: a2_lo (>= 0)
    #   5: a3 (>= a3_min)
    #   6: a_sq (>= 0)
    #   7: beta_v (free)
    #   8: beta_st (free)
    #   9: nu1 (>= 0)
    #  10: nu2 (>= 0)
    #  11: lam_S0 (>= 0.01)
    #  12: mu_S (>= 0.01)
    #  13..17: lam_gram[0..4] (>= 0)
    #  18..24: eta_stein_pos[0..6] (>= 0)
    #  25..31: eta_stein_neg[0..6] (>= 0)  (eta_stein = pos - neg so |eta| = pos + neg is linear for tail!)
    #  32..45: gam_rice[0..13] (>= 0)
    #  46..50: secA weights w_FY, w_B, w_Lam, w_J, w_Om (>= 0, sum == 1 if !is_infeas)
    #  51..55: secB weights w_FY, w_B, w_Lam, w_J, w_Om (>= 0, sum == 1 if !is_infeas)
    K_gram = len(rm.s_gram)      # 5
    K_rat = len(rm.c_rat)        # 7
    K_rice = len(rm.lams_rice)   # 14
    idx_tau = 0
    idx_c0, idx_c1, idx_a2p, idx_a2m, idx_a3, idx_asq = 1, 2, 3, 4, 5, 6
    idx_bv, idx_bst, idx_nu1, idx_nu2, idx_lS0, idx_mS = 7, 8, 9, 10, 11, 12
    idx_gram = 13
    idx_stp = idx_gram + K_gram
    idx_stn = idx_stp + K_rat
    idx_rice = idx_stn + K_rat
    idx_wA = idx_rice + K_rice
    idx_wB = idx_wA + 5
    idx_ta0 = idx_wB + 5
    idx_ta1 = idx_ta0 + 1
    idx_tb0 = idx_ta0 + 2
    idx_tb1 = idx_ta0 + 3
    NVAR = idx_tb1 + 1

    a3_min = max(1e-9, min(1e-6, 2e-6 / max(100.0, M3_hi)))
    bounds = [(None, None)] * NVAR
    bounds[idx_tau] = (-5e-5, 5.0)
    bounds[idx_c0] = (-50.0, 50.0)
    bounds[idx_c1] = (-50.0, 50.0)
    bounds[idx_a2p] = (0.0, 50.0)
    bounds[idx_a2m] = (0.0, 50.0)
    bounds[idx_a3] = (a3_min, 2.0)
    bounds[idx_asq] = (0.0, 50.0)
    bounds[idx_bv] = (-20.0, 20.0)
    bounds[idx_bst] = (-20.0, 20.0)
    bounds[idx_nu1] = (0.0, 30.0)
    bounds[idx_nu2] = (0.0, 30.0)
    bounds[idx_lS0] = (1e-6, 30.0)
    bounds[idx_mS] = (1e-6, 30.0)
    bounds[idx_ta0] = (0.0, 500.0)
    bounds[idx_ta1] = (0.0, 500.0)
    bounds[idx_tb0] = (0.0, 500.0)
    bounds[idx_tb1] = (0.0, 500.0)
    for g in range(K_gram):
        bounds[idx_gram + g] = (0.0, 30.0)
    for m in range(K_rat):
        bounds[idx_stp + m] = (0.0, 20.0)
        bounds[idx_stn + m] = (0.0, 20.0)
    for k in range(K_rice):
        bounds[idx_rice + k] = (0.0, 50.0)

    for s_off in (idx_wA, idx_wB):
        if is_infeas:
            for j in range(5):
                bounds[s_off + j] = (0.0, 0.0)
        else:
            bounds[s_off + 0] = (0.0, 1.0)  # w_FY
            bounds[s_off + 1] = (0.0, 1.0)  # w_B
            bounds[s_off + 2] = (0.0, 1.0)  # w_Lam
            bounds[s_off + 3] = (0.0, 1.0 if include_jm1 else 0.0)  # w_J
            bounds[s_off + 4] = (0.0, 1.0 if is_allow else 0.0)     # w_Om

    # Equality constraints: sum(wA) == 1, sum(wB) == 1 when not is_infeas
    A_eq, b_eq = [], []
    if not is_infeas:
        for s_off in (idx_wA, idx_wB):
            row_eq = np.zeros(NVAR, dtype=np.float64)
            row_eq[s_off : s_off + 5] = 1.0
            A_eq.append(row_eq)
            b_eq.append(1.0)

    # Precompute constant scalar offset vector `off_vec` (dot(off_vec, x) + base_const_off == offset):
    off_vec = np.zeros(NVAR, dtype=np.float64)
    off_vec[idx_c0] = 1.0
    off_vec[idx_c1] = 1.0
    off_vec[idx_a2p] = 2.0 + chi_hi
    off_vec[idx_a2m] = -(2.0 + chi_lo)
    off_vec[idx_a3] = M3_hi
    off_vec[idx_asq] = rho_star_hi
    off_vec[idx_bst] = 2.0
    off_vec[idx_nu1] = -2.0 / 3.0
    for k in range(K_rice):
        off_vec[idx_rice + k] = -(t_a + (rm.lams_rice[k] * u_lo) / e1)
    if not is_infeas:
        off_vec[idx_wA + 0] = stA["fy_off"]
        off_vec[idx_wA + 3] = stA["jm1_off"]
        off_vec[idx_wA + 4] = stA["om_off"]
        off_vec[idx_wB + 0] = stB["fy_off"]
        off_vec[idx_wB + 3] = stB["jm1_off"]
        off_vec[idx_wB + 4] = stB["om_off"]

    # Precompute Rice upper tangent matrix [N_U, K_rice]:
    rice_mat = np.zeros((rm.N_U, K_rice), dtype=np.float64)
    for k in range(K_rice):
        x_hi = (rm.lams_rice[k] ** 2) * u_hi * rm.Ub
        # min_m (rho_a[m] + rho_b[m] * x_hi)
        rice_mat[:, k] = np.min(rm.rho_a[None, :] + rm.rho_b[None, :] * x_hi[:, None], axis=1) + 1e-12

    sg_v = (rm.s_gram + 5.0) / 9.0
    sg_r = (rm.s_gram + 0.5 - 3.0 / rm.s_gram) / 9.0
    sqrt_Ua = np.sqrt(rm.Ua)
    U0 = rm.U0

    # Precompute constant gradient building blocks for exact panel & convex-tail cuts:
    g_bv = np.zeros(NVAR, dtype=np.float64); g_bv[idx_bv] = 1.0
    g_a3 = np.zeros(NVAR, dtype=np.float64); g_a3[idx_a3] = 1.0
    g_lamS = np.zeros(NVAR, dtype=np.float64); g_lamS[idx_lS0] = 1.0; g_lamS[idx_gram : idx_gram + K_gram] = 1.0
    g_mS = np.zeros(NVAR, dtype=np.float64); g_mS[idx_mS] = 1.0
    g_eta_abs = np.zeros(NVAR, dtype=np.float64); g_eta_abs[idx_stp : idx_stn + K_rat] = 1.0
    g_cv_u = np.zeros(NVAR, dtype=np.float64)
    g_cv_u[idx_bst] = 2.0; g_cv_u[idx_lS0] = 2.0 / 3.0; g_cv_u[idx_gram : idx_gram + K_gram] = sg_v
    g_cr_u = np.zeros(NVAR, dtype=np.float64)
    g_cr_u[idx_bst] = 1.0; g_cr_u[idx_nu1] = -1.0; g_cr_u[idx_nu2] = 1.0; g_cr_u[idx_mS] = 2.0 / 3.0
    g_cr_u[idx_gram : idx_gram + K_gram] = -sg_r

    # Precompute affine (const, grad) parts of K0, K1, K2 (excluding Psi_K perspective terms):
    k0_c = 0.0; g_k0 = np.zeros(NVAR, dtype=np.float64)
    g_k0[idx_c0] = -1.0
    g_k0[idx_asq] = -math.sqrt(U0)
    g_k0[idx_rice : idx_rice + K_rice] = float(rm.rho_a[-1])
    g_k0[idx_stp : idx_stp + K_rat] = rm.c_rat
    g_k0[idx_stn : idx_stn + K_rat] = rm.c_rat

    k1_c = 0.0; g_k1 = np.zeros(NVAR, dtype=np.float64)
    g_k1[idx_c1] = -1.0
    g_k1[idx_rice : idx_rice + K_rice] = float(rm.rho_b[-1]) * (rm.lams_rice ** 2) * u_hi

    k2_c = 0.0; g_k2 = np.zeros(NVAR, dtype=np.float64)
    g_k2[idx_a2m] = 1.0; g_k2[idx_a2p] = -1.0; g_k2[idx_bst] = -1.0; g_k2[idx_nu1] = 1.0 / 3.0

    if not is_infeas:
        four_mk = 4.0 * mu_eff * kap_AB
        k0_c += four_mk * (rm.psi0_hi + 0.5 * rm.Ls_hi * math.sqrt(u_hi * U0)) + 2e-8
        g_sl_c = (rm.Ls_hi * math.sqrt(u_hi)) / (2.0 * math.sqrt(U0)) - rm.kq_lo * u_lo
        k1_c += four_mk * g_sl_c + 1e-8
        d1_h = u_hi * min(2.0, math.sqrt(0.5 * chi_hi))
        d2_h = u_hi * min(1.0, math.sqrt(0.5 * chi_hi))
        for s_off, st_sec in ((idx_wA, stA), (idx_wB, stB)):
            g_k1[s_off + 1] += u_hi * ((st_sec["Hmax"] + abs(float(st_sec["m_h"])) + 1e-7) ** 2)
            da_m = st_sec["Amax"] + abs(float(st_sec["m_a"])) + 1e-7
            bm = st_sec["Bmax"] + 1e-7
            g_k0[s_off + 2] += (d1_h * (da_m ** 2) / 0.5 + d2_h * (bm ** 2) / 2.0)
            if include_jm1:
                bJ = float(st_sec["beta_J"]); gJ = float(st_sec["gamma_J"]); lJ = float(st_sec["lamK_J"])
                h0 = 0.5 * bJ * (st_sec["Bmax"] + 1e-7)
                h1 = u_hi * ((1.5 + gJ) * ((st_sec["Mhp"] + 1e-7) ** 2) + max(0.0, -lJ))
                xs_f = np.array([float(x) for x in st_sec["xs_J"]], dtype=np.float64)
                K_pr = np.concatenate([[0.0], np.cumsum(np.diff(rm.t_knots) * xs_f)])
                min_K = float(np.min(K_pr))
                tM_hi = float(rm.t_knots[-1])
                dx0 = h0 + max(0.0, -float(xs_f[-1]))
                del_c = chi_hi * (u_hi ** 2)
                g_k0[s_off + 3] += del_c * (tM_hi * h0 + max(0.0, -min_K) + 0.5 * rm.eps_K * (dx0 ** 2))
                g_k1[s_off + 3] += del_c * (tM_hi * h1 + rm.eps_K * dx0 * h1)
                g_k2[s_off + 3] += del_c * (0.5 * rm.eps_K * (h1 ** 2))
            if is_allow:
                kp_c = st_sec["Mhp"] + 0.5 * abs(float(st_sec["c_Om"])) + 1e-7
                g_k1[s_off + 4] += (theta_f * chi_hi * (u_hi ** 3)) * 1.5 * (kp_c ** 2)

    def make_exact_box_cut(i: int, x_ref: np.ndarray, v_p: float, r_p: float):
        """Exact supporting hyperplane to tot_i(x) on panel [Ua[i], Ub[i]]."""
        Um_i = float(rm.Um[i])
        du_i = float(rm.dU_rad[i])
        Um2 = Um_i * Um_i
        Um3 = Um2 * Um_i
        du2 = du_i * du_i

        c_u2_r = x_ref[idx_a2m] - x_ref[idx_a2p] - x_ref[idx_bst] + x_ref[idx_nu1] / 3.0
        pc1_r = -x_ref[idx_c1] + 2.0 * c_u2_r * Um_i - 3.0 * x_ref[idx_a3] * Um2
        pc2_r = c_u2_r - 3.0 * x_ref[idx_a3] * Um_i
        s1 = du_i if pc1_r >= 0.0 else -du_i
        s2 = du2 if pc2_r > 0.0 else 0.0
        cu2_mult = Um2 + 2.0 * Um_i * s1 + s2

        row = off_vec.copy()
        row[idx_tau] = -1.0
        row[idx_c0] += -1.0
        row[idx_c1] += -Um_i - s1
        row[idx_a2m] += cu2_mult
        row[idx_a2p] += -cu2_mult
        row[idx_bst] += -cu2_mult
        row[idx_nu1] += cu2_mult / 3.0
        row[idx_a3] += -Um3 - 3.0 * Um2 * s1 - 3.0 * Um_i * s2 + du2 * du_i
        row[idx_asq] += -float(sqrt_Ua[i])

        cv_u_r = float(np.dot(g_cv_u, x_ref))
        cr_u_r = float(np.dot(g_cr_u, x_ref))
        U_v = float(rm.Ub[i] if (cv_u_r * v_p >= 0.0) else rm.Ua[i])
        U_r = float(rm.Ub[i] if (cr_u_r * r_p >= 0.0) else rm.Ua[i])

        row[idx_bv] += -v_p
        row += (U_v * v_p) * g_cv_u + (U_r * r_p) * g_cr_u
        row -= (v_p * v_p) * g_lamS + (r_p * r_p) * g_mS

        for m in range(K_rat):
            sb_hi = float(rm.st_base_hi[i, m])
            sb_lo = float(rm.st_base_lo[i, m])
            sv_v = float(rm.st_v_hi[i, m] * v_p if v_p >= 0.0 else rm.st_v_lo[i, m] * v_p)
            sv_v_neg = float((-rm.st_v_lo[i, m]) * v_p if v_p >= 0.0 else (-rm.st_v_hi[i, m]) * v_p)
            sr_r = float(rm.st_r_hi[i, m] * r_p if r_p >= 0.0 else rm.st_r_lo[i, m] * r_p)
            sr_r_neg = float((-rm.st_r_lo[i, m]) * r_p if r_p >= 0.0 else (-rm.st_r_hi[i, m]) * r_p)
            row[idx_stp + m] += sb_hi + sv_v + sr_r
            row[idx_stn + m] += -sb_lo + sv_v_neg + sr_r_neg
        row[idx_rice : idx_rice + K_rice] += rice_mat[i, :]
        if not is_infeas:
            row[idx_wA + 1] += float(stA["bx_pan"][i])
            row[idx_wA + 2] += float(stA["flam_pan"][i])
            row[idx_wA + 3] += float(stA["jm1_pan"][i])
            row[idx_wA + 4] += float(stA["om_pan"][i])
            row[idx_wB + 1] += float(stB["bx_pan"][i])
            row[idx_wB + 2] += float(stB["flam_pan"][i])
            row[idx_wB + 3] += float(stB["jm1_pan"][i])
            row[idx_wB + 4] += float(stB["om_pan"][i])
        rhs = -(base_const_off + float(base_pan_vec[i]))
        return row, rhs

    def make_exact_tail_cuts(x_ref_in: np.ndarray):
        """Exact globally valid supporting hyperplanes to d0(x) <= tau, d1_cvx(x) <= 0, d2(x) <= 0
        in the 4 scalar epigraph variables (ta0, ta1, tb0, tb1) with exact unclamped perspective slopes."""
        x_ref = x_ref_in.copy()
        eta_sum_r = float(np.dot(g_eta_abs, x_ref))
        x_ref[idx_ta0] = 0.5 * (abs(float(x_ref[idx_bv])) + eta_sum_r)
        x_ref[idx_ta1] = 0.5 * abs(float(np.dot(g_cv_u, x_ref)))
        x_ref[idx_tb0] = 0.125 * eta_sum_r
        x_ref[idx_tb1] = 0.5 * abs(float(np.dot(g_cr_u, x_ref)))

        def q2_over_s(g_t, g_s):
            t0 = max(0.0, float(np.dot(g_t, x_ref)))
            s0 = max(1e-7, float(np.dot(g_s, x_ref)))
            r = min(t0 / s0, 1e7)
            return 2.0 * r * g_t - (r * r) * g_s

        ga0 = np.zeros(NVAR, dtype=np.float64); ga0[idx_ta0] = 1.0
        ga1 = np.zeros(NVAR, dtype=np.float64); ga1[idx_ta1] = 1.0
        gb0 = np.zeros(NVAR, dtype=np.float64); gb0[idx_tb0] = 1.0
        gb1 = np.zeros(NVAR, dtype=np.float64); gb1[idx_tb1] = 1.0

        qa_d0 = q2_over_s(ga0 + U0 * ga1, g_lamS)
        qb_d0 = q2_over_s(gb0 + U0 * gb1, g_mS)
        qa_a1 = q2_over_s(ga1, g_lamS)
        qb_b1 = q2_over_s(gb1, g_mS)

        c_d0 = base_const_off + k0_c + U0 * k1_c + (U0 ** 2) * k2_c
        g_d0 = off_vec + g_k0 + U0 * g_k1 + (U0 ** 2) * g_k2 - (U0 ** 3) * g_a3 + qa_d0 + qb_d0
        r_d0 = g_d0.copy(); r_d0[idx_tau] = -1.0; b_d0 = -c_d0 - 2e-6

        c_d1 = k1_c + 2.0 * U0 * k2_c
        g_d1 = g_k1 + 2.0 * U0 * g_k2 - 3.0 * (U0 ** 2) * g_a3 + (qa_d0 + qb_d0) / U0 + U0 * (qa_a1 + qb_b1)
        b_d1 = -c_d1 - 1e-7

        c_d2 = k2_c
        g_d2 = g_k2 - 3.0 * U0 * g_a3 + qa_a1 + qb_b1
        b_d2 = -c_d2 - 1e-8

        return [(r_d0, b_d0), (g_d1, b_d1), (g_d2, b_d2)]

    # Seed reference x0 for initial cuts:
    x_seed = np.zeros(NVAR, dtype=np.float64)
    x_seed[idx_a3] = 1e-7
    x_seed[idx_lS0] = 0.05
    x_seed[idx_mS] = 0.05
    if not is_infeas:
        x_seed[idx_wA + 0] = 1.0
        x_seed[idx_wB + 0] = 1.0

    # Initial LP cuts on a ~32-panel subset with representative (v, r) points in Cone K (|r| <= 1 + v):
    init_vr = [
        (-1.0, 0.0), (-0.5, 0.5), (0.0, 0.0), (0.6, 0.4), (4.0, 0.0), (8.0, 6.0),
    ]
    A_ub = []
    b_ub = []
    # Exact scalar epigraph definitions for (ta0, ta1, tb0, tb1):
    g_ta0_v = np.zeros(NVAR, dtype=np.float64); g_ta0_v[idx_ta0] = 1.0
    g_ta1_v = np.zeros(NVAR, dtype=np.float64); g_ta1_v[idx_ta1] = 1.0
    g_tb0_v = np.zeros(NVAR, dtype=np.float64); g_tb0_v[idx_tb0] = 1.0
    g_tb1_v = np.zeros(NVAR, dtype=np.float64); g_tb1_v[idx_tb1] = 1.0
    for ep_row in (
        0.5 * g_bv + 0.5 * g_eta_abs - g_ta0_v,
        -0.5 * g_bv + 0.5 * g_eta_abs - g_ta0_v,
        0.5 * g_cv_u - g_ta1_v,
        -0.5 * g_cv_u - g_ta1_v,
        0.125 * g_eta_abs - g_tb0_v,
        0.5 * g_cr_u - g_tb1_v,
        -0.5 * g_cr_u - g_tb1_v,
    ):
        A_ub.append(ep_row); b_ub.append(0.0)

    step_i = max(1, rm.N_U // 32)
    for i in range(0, rm.N_U, step_i):
        for vr in init_vr:
            r0, b0 = make_exact_box_cut(i, x_seed, vr[0], vr[1])
            A_ub.append(r0); b_ub.append(b0)
    for i in (0, 1, rm.N_U - 1):
        for vr in init_vr:
            r1, b1 = make_exact_box_cut(i, x_seed, vr[0], vr[1])
            A_ub.append(r1); b_ub.append(b1)

    # Seed initial convex tail cuts across orders of magnitude in scalar (ta0, ta1):
    for bst_s, bv_s, l_s, a3_s in (
        (0.0, 0.0, 1e-6, 1e-8),
        (0.002, 0.002, 0.01, 1e-6),
        (0.05, 0.05, 0.1, 1e-4),
    ):
        xs = x_seed.copy()
        xs[idx_bst] = bst_s; xs[idx_bv] = bv_s; xs[idx_lS0] = l_s; xs[idx_mS] = l_s; xs[idx_a3] = a3_s
        for rt, bt in make_exact_tail_cuts(xs):
            A_ub.append(rt); b_ub.append(bt)

    c_obj = np.zeros(NVAR, dtype=np.float64)
    c_obj[idx_tau] = 1.0
    # L1 regularization keeps Stein/Gram multipliers identically zero whenever pure moment+Rice closes at tau=-5e-5:
    c_obj[idx_a2p] = 1e-9; c_obj[idx_a2m] = 1e-9; c_obj[idx_asq] = 1e-9
    c_obj[idx_nu1] = 2e-7; c_obj[idx_nu2] = 2e-7
    c_obj[idx_gram : idx_gram + K_gram] = 2e-7
    c_obj[idx_stp : idx_stn + K_rat] = 3e-7
    c_obj[idx_ta0 : idx_tb1 + 1] = 1e-7
    c_obj[idx_rice : idx_rice + K_rice] = 1e-9

    def evaluate_exact_cpp_margin(x_vec: np.ndarray, add_cuts: bool):
        c0 = x_vec[idx_c0]; c1 = x_vec[idx_c1]
        a2p = max(0.0, float(x_vec[idx_a2p])); a2m = max(0.0, float(x_vec[idx_a2m]))
        a3 = max(1e-10, float(x_vec[idx_a3])); asq = max(0.0, float(x_vec[idx_asq]))
        bv = x_vec[idx_bv]; bst = x_vec[idx_bst]
        nu1 = max(0.0, float(x_vec[idx_nu1])); nu2 = max(0.0, float(x_vec[idx_nu2]))
        lS0 = max(1e-7, float(x_vec[idx_lS0])); mS = max(1e-7, float(x_vec[idx_mS]))
        l_gram = np.maximum(0.0, x_vec[idx_gram : idx_gram + K_gram])
        pos_st = np.maximum(0.0, x_vec[idx_stp : idx_stp + K_rat])
        neg_st = np.maximum(0.0, x_vec[idx_stn : idx_stn + K_rat])
        eta_abs = pos_st + neg_st
        g_rice = np.maximum(0.0, x_vec[idx_rice : idx_rice + K_rice])
        wA = x_vec[idx_wA : idx_wA + 5]
        wB = x_vec[idx_wB : idx_wB + 5]

        lamS = lS0 + float(np.sum(l_gram))
        offset_hi = float(np.dot(off_vec, x_vec)) + base_const_off

        c_u2 = a2m - a2p - bst + nu1 / 3.0
        cv_u = 2.0 * bst + (2.0 / 3.0) * lS0 + float(np.dot(l_gram, sg_v))
        cr_u = bst - nu1 + nu2 + (2.0 / 3.0) * mS - float(np.dot(l_gram, sg_r))

        # Centered polynomial upper bound on all 256 panels:
        Um = rm.Um; du = rm.dU_rad
        poly_c0 = -c0 - c1 * Um + c_u2 * (Um ** 2) - a3 * (Um ** 3)
        poly_c1 = -c1 + 2.0 * c_u2 * Um - 3.0 * a3 * (Um ** 2)
        poly_c2 = c_u2 - 3.0 * a3 * Um
        poly_hi = poly_c0 + np.abs(poly_c1) * du + np.maximum(0.0, poly_c2) * (du ** 2) + a3 * (du ** 3) - asq * sqrt_Ua

        rice_hi = rice_mat @ g_rice
        st_b_hi = rm.st_base_hi @ pos_st - rm.st_base_lo @ neg_st
        st_v_lo = rm.st_v_lo @ pos_st - rm.st_v_hi @ neg_st
        st_v_hi = rm.st_v_hi @ pos_st - rm.st_v_lo @ neg_st
        st_r_lo = rm.st_r_lo @ pos_st - rm.st_r_hi @ neg_st
        st_r_hi = rm.st_r_hi @ pos_st - rm.st_r_lo @ neg_st

        cv_lo = -bv + np.minimum(cv_u * rm.Ua, cv_u * rm.Ub) + st_v_lo
        cv_hi = -bv + np.maximum(cv_u * rm.Ua, cv_u * rm.Ub) + st_v_hi
        cr_lo = np.minimum(cr_u * rm.Ua, cr_u * rm.Ub) + st_r_lo
        cr_hi = np.maximum(cr_u * rm.Ua, cr_u * rm.Ub) + st_r_hi

        A_lo = -0.5 * cv_hi; A_hi = -0.5 * cv_lo
        B_lo = -0.5 * cr_hi; B_hi = -0.5 * cr_lo

        sec_pan = base_pan_vec.copy()
        if not is_infeas:
            sec_pan += (wA[1] * stA["bx_pan"] + wA[2] * stA["flam_pan"] +
                        wA[3] * stA["jm1_pan"] + wA[4] * stA["om_pan"] +
                        wB[1] * stB["bx_pan"] + wB[2] * stB["flam_pan"] +
                        wB[3] * stB["jm1_pan"] + wB[4] * stB["om_pan"])

        worst_box = -1e300
        new_cuts = []
        base_arr = offset_hi + poly_hi + rice_hi + st_b_hi + sec_pan
        tot_arr = np.empty(rm.N_U, dtype=np.float64)
        for i in range(rm.N_U):
            psi_k = eval_psi_cone_K_box_hi(float(A_lo[i]), float(A_hi[i]), float(B_lo[i]), float(B_hi[i]), lamS, mS)
            tot_i = float(base_arr[i]) + psi_k
            tot_arr[i] = tot_i
            if tot_i > worst_box:
                worst_box = tot_i
        if add_cuts:
            thresh = min(-1e-7, x_vec[idx_tau] + 2e-7)
            # Pick ALL local maxima across the 640 panels (plus endpoints) so every peak gets cut simultaneously,
            # then top up with spaced worst violations up to 36 panels total:
            chosen_idx = []
            seen_i = set()
            for i in range(rm.N_U):
                ti = float(tot_arr[i])
                if ti <= thresh:
                    continue
                is_peak = (i == 0 or i == rm.N_U - 1 or (ti >= float(tot_arr[i - 1]) and ti >= float(tot_arr[i + 1])))
                if is_peak:
                    chosen_idx.append((ti, i))
                    seen_i.add(i)
            chosen_idx.sort(key=lambda t: t[0], reverse=True)
            chosen_idx = chosen_idx[:36]
            if len(chosen_idx) < 24:
                extra = [(float(tot_arr[i]), i) for i in range(rm.N_U) if float(tot_arr[i]) > thresh and i not in seen_i]
                extra.sort(key=lambda t: t[0], reverse=True)
                for ti, i in extra:
                    if len(chosen_idx) >= 32:
                        break
                    if all(abs(i - j) >= 4 for _, j in chosen_idx):
                        chosen_idx.append((ti, i))
                        seen_i.add(i)
            for tot_i, i in chosen_idx:
                base_i = float(base_arr[i])
                corners = []
                for aa in (float(A_lo[i]), float(A_hi[i])):
                    for bb in (float(B_lo[i]), float(B_hi[i])):
                        cv = eval_psi_cone_K_exact(aa, bb, lamS, mS)
                        if base_i + cv > thresh:
                            corners.append((cv, aa, bb))
                corners.sort(key=lambda t: t[0], reverse=True)
                if corners:
                    for _, aa, bb in corners[:2]:
                        vp, rp = primal_vr_argmax(aa, bb, lamS, mS)
                        new_cuts.append(make_exact_box_cut(i, x_vec, vp, rp))
                else:
                    vp, rp = primal_vr_argmax(float(A_lo[i]), float(B_lo[i]), lamS, mS)
                    new_cuts.append(make_exact_box_cut(i, x_vec, vp, rp))

        # Exact C++ tail_sup on U >= U0:
        K0 = k0_c + float(np.dot(g_k0, x_vec))
        K1 = k1_c + float(np.dot(g_k1, x_vec))
        K2 = k2_c + float(np.dot(g_k2, x_vec))
        st_v_m = float(np.sum(eta_abs))
        st_r_m = 0.25 * st_v_m
        a0_c = 0.5 * (abs(bv) + st_v_m); a1_c = 0.5 * abs(cv_u)
        b0_c = 0.5 * st_r_m; b1_c = 0.5 * abs(cr_u)
        K0 += (a0_c ** 2) / lamS + (b0_c ** 2) / mS
        K1 += (2.0 * a0_c * a1_c) / lamS + (2.0 * b0_c * b1_c) / mS
        K2 += (a1_c ** 2) / lamS + (b1_c ** 2) / mS

        d0 = offset_hi + K0 + K1 * U0 + K2 * (U0 ** 2) - a3 * (U0 ** 3)
        d1 = K1 + 2.0 * K2 * U0 - 3.0 * a3 * (U0 ** 2)
        d2 = K2 - 3.0 * a3 * U0
        d1_pos = max(0.0, d1)
        D2 = max(0.0, d2 + 0.5 * d1_pos)
        tail_sup = d0 + 0.5 * d1_pos + 4.0 * (D2 ** 3) / (27.0 * (a3 ** 2))
        if add_cuts and (tail_sup > min(-2e-6, x_vec[idx_tau] + 1.5e-6) or d1 > 0.0 or d2 > 0.0):
            new_cuts.extend(make_exact_tail_cuts(x_vec))
        return max(worst_box, tail_sup), tail_sup, new_cuts

    best_sol = None
    best_margin = +1.0
    max_it = 24
    for it in range(max_it):
        res = linprog(
            c_obj,
            A_ub=np.asarray(A_ub, dtype=np.float64),
            b_ub=np.asarray(b_ub, dtype=np.float64),
            A_eq=np.asarray(A_eq, dtype=np.float64) if A_eq else None,
            b_eq=np.asarray(b_eq, dtype=np.float64) if b_eq else None,
            bounds=bounds,
            method="highs",
            options={"primal_feasibility_tolerance": 1e-9, "dual_feasibility_tolerance": 1e-9},
        )
        if not res.success:
            break
        x_sol = res.x
        if x_sol[idx_tau] >= -3e-8:
            return float(x_sol[idx_tau]), None
        m_val, t_val, cuts = evaluate_exact_cpp_margin(x_sol, add_cuts=(it + 1 < max_it))
        if m_val < best_margin:
            best_margin = m_val
            best_sol = x_sol.copy()
        if not cuts and t_val <= -1e-7 and m_val <= -1e-7:
            break
        for r_c, b_c in cuts:
            A_ub.append(r_c); b_ub.append(b_c)

    if best_sol is None or best_margin > -6e-8:
        return best_margin, None

    # Quantize solution to exact rationals with denominator <= D_MULT = 10^10 and re-verify!
    def q_sec_weights(w_arr):
        if is_infeas:
            return [Fraction(0)] * 5
        qs = [quant_rat(max(0.0, float(v)), 1_000_000_000, lo_clamp=Fraction(0)) for v in w_arr]
        if not include_jm1:
            qs[3] = Fraction(0)
        if not is_allow:
            qs[4] = Fraction(0)
        tot = sum(qs)
        if tot == 0:
            qs[0] = Fraction(1)
        else:
            # Adjust largest positive entry so sum == 1 exactly:
            j_max = int(np.argmax([float(q) for q in qs]))
            qs[j_max] += (Fraction(1) - tot)
            if qs[j_max] < 0:
                qs = [Fraction(1), Fraction(0), Fraction(0), Fraction(0), Fraction(0)]
        return qs

    x = best_sol
    wA_q = q_sec_weights(x[idx_wA : idx_wA + 5])
    wB_q = q_sec_weights(x[idx_wB : idx_wB + 5])
    c0_q = quant_rat(x[idx_c0])
    c1_q = quant_rat(x[idx_c1])
    a2p_q = ceil_rat(max(0.0, float(x[idx_a2p])), D_MULT)
    a2m_q = quant_rat(x[idx_a2m], lo_clamp=Fraction(0))
    a3_q = ceil_rat(max(1e-11, float(x[idx_a3])), D_MULT)
    asq_q = quant_rat(x[idx_asq], lo_clamp=Fraction(0))
    bv_q = quant_rat(x[idx_bv])
    bst_q = quant_rat(x[idx_bst])
    nu1_q = quant_rat(x[idx_nu1], lo_clamp=Fraction(0))
    nu2_q = quant_rat(x[idx_nu2], lo_clamp=Fraction(0))
    lS0_q = quant_rat(x[idx_lS0], lo_clamp=Fraction(1, 10_000_000))
    mS_q = quant_rat(x[idx_mS], lo_clamp=Fraction(1, 10_000_000))
    lg_q = [quant_rat(x[idx_gram + g], lo_clamp=Fraction(0)) for g in range(K_gram)]
    est_q = [quant_rat(x[idx_stp + m] - x[idx_stn + m]) for m in range(K_rat)]
    gr_q = [quant_rat(x[idx_rice + k], lo_clamp=Fraction(0)) for k in range(K_rice)]

    # Reconstruct quantized x_q vector to verify quantized margin <= -5e-6:
    xq_vec = np.zeros(NVAR, dtype=np.float64)
    xq_vec[idx_c0] = float(c0_q); xq_vec[idx_c1] = float(c1_q)
    xq_vec[idx_a2p] = float(a2p_q); xq_vec[idx_a2m] = float(a2m_q)
    xq_vec[idx_a3] = float(a3_q); xq_vec[idx_asq] = float(asq_q)
    xq_vec[idx_bv] = float(bv_q); xq_vec[idx_bst] = float(bst_q)
    xq_vec[idx_nu1] = float(nu1_q); xq_vec[idx_nu2] = float(nu2_q)
    xq_vec[idx_lS0] = float(lS0_q); xq_vec[idx_mS] = float(mS_q)
    for g in range(K_gram): xq_vec[idx_gram + g] = float(lg_q[g])
    for m in range(K_rat):
        ev = float(est_q[m])
        xq_vec[idx_stp + m] = max(0.0, ev)
        xq_vec[idx_stn + m] = max(0.0, -ev)
    for k in range(K_rice): xq_vec[idx_rice + k] = float(gr_q[k])
    for j in range(5):
        xq_vec[idx_wA + j] = float(wA_q[j])
        xq_vec[idx_wB + j] = float(wB_q[j])

    q_margin, q_tail, _ = evaluate_exact_cpp_margin(xq_vec, add_cuts=False)
    if q_margin > -5e-8 or q_tail > -5e-8:
        return q_margin, None

    def pack_sec(wq, st):
        if is_infeas:
            return {
                "w_FY": [0, 1], "w_B": [0, 1], "w_Lam": [0, 1], "w_J": [0, 1], "w_Om": [0, 1],
                "lam_FY": [1, 1], "k_FY": [0, 1], "C_FY_cap": [0, 1],
                "m_h": [0, 1], "s_Lam": [1, 2], "m_a": [0, 1],
                "beta_J": [0, 1], "gamma_J": [1, 2], "lamK_J": [0, 1], "xs_J": [],
                "c_Om": [0, 1],
            }
        has_J = (wq[3] > 0)
        return {
            "w_FY": rat_pair(wq[0]), "w_B": rat_pair(wq[1]), "w_Lam": rat_pair(wq[2]),
            "w_J": rat_pair(wq[3]), "w_Om": rat_pair(wq[4]),
            "lam_FY": rat_pair(st["lam_FY"]), "k_FY": rat_pair(st["k_FY"]), "C_FY_cap": rat_pair(st["C_FY_cap"]),
            "m_h": rat_pair(st["m_h"]), "s_Lam": rat_pair(st["s_Lam"]), "m_a": rat_pair(st["m_a"]),
            "beta_J": rat_pair(st["beta_J"] if has_J else Fraction(0)),
            "gamma_J": rat_pair(st["gamma_J"] if has_J else Fraction(1, 2)),
            "lamK_J": rat_pair(st["lamK_J"] if has_J else Fraction(0)),
            "xs_J": [rat_pair(v) for v in st["xs_J"]] if has_J else [],
            "c_Om": rat_pair(st["c_Om"] if wq[4] > 0 else Fraction(0)),
        }

    cert = {
        "kind": mode,
        "t_a": rat_pair(t_a_q),
        "u_lo": rat_pair(u_lo_q), "u_hi": rat_pair(u_hi_q),
        "chi_lo": rat_pair(chi_lo_q), "chi_hi": rat_pair(chi_hi_q),
        "eta_AB": rat_pair(eta_AB_q), "kappa_AB": rat_pair(kap_AB_q),
        "w_blend": rat_pair(w_blend_q),
        "mu0_w": rat_pair(mu0_w_q), "b_w": rat_pair(b_w_q), "mug_w": rat_pair(mug_w_q),
        "x_cap": rat_pair(x_cap_q), "C_cap_sq": rat_pair(C_cap_sq_q), "mu_eff": rat_pair(mu_eff_q),
        "theta_cert": rat_pair(theta_q if is_allow else Fraction(0)),
        "secA": pack_sec(wA_q, stA),
        "secB": pack_sec(wB_q, stB),
        "c0": rat_pair(c0_q), "c1": rat_pair(c1_q),
        "a2_hi": rat_pair(a2p_q), "a2_lo": rat_pair(a2m_q),
        "a3": rat_pair(a3_q), "a_sq": rat_pair(asq_q),
        "beta_v": rat_pair(bv_q), "beta_st": rat_pair(bst_q),
        "nu1": rat_pair(nu1_q), "nu2": rat_pair(nu2_q),
        "lam_S0": rat_pair(lS0_q), "mu_S": rat_pair(mS_q),
        "lam_gram": [rat_pair(v) for v in lg_q],
        "eta_stein": [rat_pair(v) for v in est_q],
        "gam_rice": [rat_pair(v) for v in gr_q],
    }
    return q_margin, cert


# ==================== 3. PER-PIECE ADAPTIVE 2D CONTINUUM PARTITIONER ====================
def make_low_u_df_cert(rm: RowModel, piece: dict, tilt1: dict):
    t_a_q = Fraction(piece["a_num"], 1_000_000)
    eta_AB_q = Fraction(piece["eta_AB"][0], piece["eta_AB"][1])
    kap_AB_q = Fraction(piece["kappa_AB"][0], piece["kappa_AB"][1])
    mu0_1 = Fraction(tilt1["mu0"][0], tilt1["mu0"][1])

    c6 = 4045313.0 / 100000.0
    M3_42 = 6.0 + 9.0 * 42.0 + c6 * 42.0 * math.sqrt(42.0)
    mhpA = rm.M_hp_hi[0] + 0.35 * rm.M_hp_hi[2] + 1e-7
    mhpB = rm.M_hp_hi[1] + 0.125 * rm.M_hp_hi[2] + 1e-7
    mhp2 = mhpA ** 2 + mhpB ** 2
    slope_loss = max(0.0, rm.C_psi2_hi - rm.kq_lo + 1e-7)

    chosen_u1 = None
    for den in (250, 400, 625, 1000, 2000, 4000, 8000, 10_000, 20_000, 50_000, 100_000, 200_000, 500_000, 1_000_000):
        u1_q = Fraction(1, den)
        u1 = float(u1_q)
        bud_lo = float(kap_AB_q) * (-slope_loss * u1) + float(eta_AB_q)
        if bud_lo <= 1e-6:
            continue
        B_sum_hi = mhp2 * (u1 ** 3) * M3_42
        if B_sum_hi - 4.0 * float(mu0_1) * bud_lo <= -2e-6:
            chosen_u1 = u1_q
            break
    if chosen_u1 is None:
        raise RuntimeError(f"LOW_U_DF failed on {piece['piece_id']}")

    zero_sec = {
        "w_FY": [0, 1], "w_B": [0, 1], "w_Lam": [0, 1], "w_J": [0, 1], "w_Om": [0, 1],
        "lam_FY": [1, 1], "k_FY": [0, 1], "C_FY_cap": [0, 1],
        "m_h": [0, 1], "s_Lam": [1, 2], "m_a": [0, 1],
        "beta_J": [0, 1], "gamma_J": [1, 2], "lamK_J": [0, 1], "xs_J": [], "c_Om": [0, 1],
    }
    cert = {
        "kind": "LOW_U_DF",
        "t_a": rat_pair(t_a_q),
        "u_lo": [0, 1], "u_hi": rat_pair(chosen_u1),
        "chi_lo": [0, 1], "chi_hi": [42, 1],
        "eta_AB": rat_pair(eta_AB_q), "kappa_AB": rat_pair(kap_AB_q),
        "w_blend": [0, 1],
        "mu0_w": rat_pair(mu0_1), "b_w": [0, 1], "mug_w": rat_pair(mu0_1),
        "x_cap": [0, 1], "C_cap_sq": [0, 1], "mu_eff": rat_pair(mu0_1),
        "theta_cert": [0, 1],
        "secA": zero_sec, "secB": zero_sec,
        "c0": [0, 1], "c1": [0, 1], "a2_hi": [0, 1], "a2_lo": [0, 1],
        "a3": [1, 1000], "a_sq": [0, 1],
        "beta_v": [0, 1], "beta_st": [0, 1], "nu1": [0, 1], "nu2": [0, 1],
        "lam_S0": [1, 10], "mu_S": [1, 10],
        "lam_gram": [[0, 1]] * len(rm.s_gram),
        "eta_stein": [[0, 1]] * len(rm.c_rat),
        "gam_rice": [[0, 1]] * len(rm.lams_rice),
    }
    return chosen_u1, cert


def solve_piece_worker(args):
    t0_piece = time.time()
    piece, rspec, rdump, hdr, cache_dir = args
    pidx = int(piece["piece_idx"])
    pid = piece["piece_id"]
    rtag = piece["row_tag"]
    cache_path = os.path.join(cache_dir, f"{pid}.json") if cache_dir else None
    if cache_path and os.path.isfile(cache_path):
        cached = json.load(open(cache_path, "r", encoding="utf-8"))
        n_sg = len(hdr["s_gram"])
        n_cr = len(hdr["c_rat"])
        for cc in cached["certs"]:
            while len(cc["lam_gram"]) < n_sg:
                cc["lam_gram"].append([0, 1])
            while len(cc["eta_stein"]) < n_cr:
                cc["eta_stein"].append([0, 1])
        return pidx, cached["certs"], cached["summary"], f"[{pid} row={rtag} CACHED] certs={len(cached['certs'])}"
    rm = RowModel(rdump, rspec, hdr)
    tilt1 = rspec["tilt1"]
    tilt2 = rspec["tilt2"]

    t_a_q = Fraction(piece["a_num"], 1_000_000)
    eta_AB_q = Fraction(piece["eta_AB"][0], piece["eta_AB"][1])
    kap_AB_q = Fraction(piece["kappa_AB"][0], piece["kappa_AB"][1])
    ucap_q = Fraction(piece["u_cap_hi"][0], piece["u_cap_hi"][1])

    u1_q, low_cert = make_low_u_df_cert(rm, piece, tilt1)
    certs_out = [low_cert]

    # Build initial coarse rational grid on [u1_q, ucap_q] x [0, 42]:
    u_edges = [u1_q]
    cur = u1_q
    while cur * 3 < Fraction(4, 1000) and cur * 3 < ucap_q:
        cur = Fraction(int(round(float(cur * Fraction(5, 2)) * 100_000_000)), 100_000_000)
        if cur > u_edges[-1]:
            u_edges.append(cur)
    if pidx >= 24:
        du_step = Fraction(5, 1000)
    elif 15 <= pidx <= 23:
        du_step = Fraction(12, 1000)
    else:
        du_step = Fraction(22, 1000)
    u_nxt = (int(float(u_edges[-1]) / float(du_step)) + 1) * du_step
    while u_nxt + Fraction(2, 1000) < ucap_q:
        if u_nxt > u_edges[-1]:
            u_edges.append(u_nxt)
        u_nxt += du_step
    u_edges.append(ucap_q)

    if 15 <= pidx <= 23:
        chi_edges = [
            Fraction(0), Fraction(1, 16), Fraction(1, 4), Fraction(1), Fraction(3),
            Fraction(8), Fraction(17), Fraction(28), Fraction(42),
        ]
    else:
        chi_edges = [
            Fraction(0), Fraction(1, 2), Fraction(2), Fraction(5), Fraction(10),
            Fraction(17), Fraction(27), Fraction(42),
        ]

    # T1 = (7/20, 1/8) has b=0 globally and +0.008 higher mu0 across all 23 rows:
    w_cands = [Fraction(0)]

    def try_df_or_infeas(ua: Fraction, ub: Fraction, ca: Fraction, cb: Fraction, allow_jm1: bool):
        # 1. Try INFEAS_R1 only at very high u and high chi where Rice + moment can exclude (u, chi):
        if ub >= Fraction(1, 10) and cb >= Fraction(27):
            _, c_inf = solve_dual_kelley(
                rm, "INFEAS_R1", t_a_q, ua, ub, ca, cb, eta_AB_q, kap_AB_q, Fraction(0), tilt1, tilt2
            )
            if c_inf is not None:
                return c_inf
        # 2. Try KAEP_DF across w_cands (without JM1 first):
        for wb in w_cands:
            _, c_df = solve_dual_kelley(
                rm, "KAEP_DF", t_a_q, ua, ub, ca, cb, eta_AB_q, kap_AB_q, wb, tilt1, tilt2, include_jm1=False
            )
            if c_df is not None:
                return c_df
        # 3. Try KAEP_DF + JM1 Kantorovich if allowed:
        if allow_jm1:
            for wb in w_cands:
                _, c_dfj = solve_dual_kelley(
                    rm, "KAEP_DF", t_a_q, ua, ub, ca, cb, eta_AB_q, kap_AB_q, wb, tilt1, tilt2, include_jm1=True
                )
                if c_dfj is not None:
                    return c_dfj
        return None

    def certify_rect(ua: Fraction, ub: Fraction, ca: Fraction, cb: Fraction, depth: int):
        c = try_df_or_infeas(ua, ub, ca, cb, allow_jm1=(pidx >= 25))
        if c is not None:
            certs_out.append(c)
            return

        du_f = float(ub - ua)
        dc_f = float(cb - ca)

        def split_rect():
            u_rel = du_f / max(0.004, float(ub))
            c_rel = dc_f / (0.15 + float(cb))
            if (u_rel >= 0.5 * c_rel or (cb - ca) < Fraction(1, 100)) and (ub - ua) >= Fraction(1, 5000000):
                umid = Fraction(int(round(0.5 * float(ua + ub) * 100_000_000)), 100_000_000)
                if ua < umid < ub:
                    certify_rect(ua, umid, ca, cb, depth + 1)
                    certify_rect(umid, ub, ca, cb, depth + 1)
                    return True
            if (cb - ca) >= Fraction(1, 100):
                cmid = Fraction(int(round(0.5 * float(ca + cb) * 10_000)), 10_000)
                if ca < cmid < cb:
                    certify_rect(ua, ub, ca, cmid, depth + 1)
                    certify_rect(ua, ub, cmid, cb, depth + 1)
                    return True
            return False

        # Genuine island cell -> check floor theta FIRST (1 solve!) before binary searching upward:
        # Includes exact reviewed conjecture-K/STATUS.md structured-family constants:
        asc_cands = (
            Fraction(1, 1000), Fraction(1, 250), Fraction(1, 50), Fraction(257, 4932),
            Fraction(175, 888), Fraction(173, 594), Fraction(6, 11), Fraction(91, 144),
            Fraction(11, 9), Fraction(5, 3), Fraction(5, 1), Fraction(12, 1),
        )
        # If an earlier cell on this piece already capped piece min_theta, try that cap directly first (1 solve!):
        cap_th = cur_min_th[0]
        if cap_th is not None:
            _, c_cap = solve_dual_kelley(
                rm, "H7_ALLOW", t_a_q, ua, ub, ca, cb, eta_AB_q, kap_AB_q, Fraction(0), tilt1, tilt2,
                include_jm1=False, theta_q=cap_th
            )
            if c_cap is not None:
                certs_out.append(c_cap)
                return

        _, c_floor = solve_dual_kelley(
            rm, "H7_ALLOW", t_a_q, ua, ub, ca, cb, eta_AB_q, kap_AB_q, Fraction(0), tilt1, tilt2,
            include_jm1=False, theta_q=asc_cands[0]
        )
        if c_floor is None:
            if depth < 8 and split_rect():
                return
            raise RuntimeError(f"H7_ALLOW failed on {pid} rect u=[{float(ua):.5f},{float(ub):.5f}] chi=[{float(ca):.2f},{float(cb):.2f}]")

        # Binary search over asc_cands strictly below cap_th (only 2-4 solves):
        cands_use = [c for c in asc_cands if cap_th is None or c < cap_th]
        if not cands_use:
            cands_use = [asc_cands[0]]
        lo_i = 0
        hi_i = len(cands_use)
        th_feas = cands_use[0]
        c_feas = c_floor
        th_infeas = cap_th
        while lo_i + 1 < hi_i:
            mid_i = (lo_i + hi_i) // 2
            cand = cands_use[mid_i]
            _, cc = solve_dual_kelley(
                rm, "H7_ALLOW", t_a_q, ua, ub, ca, cb, eta_AB_q, kap_AB_q, Fraction(0), tilt1, tilt2,
                include_jm1=False, theta_q=cand
            )
            if cc is not None:
                lo_i = mid_i
                th_feas = cand
                c_feas = cc
            else:
                hi_i = mid_i
                th_infeas = cand

        if th_infeas is not None and th_feas < Fraction(1, 2):
            for _ in range(2):
                th_mid = floor_rat(0.5 * float(th_feas + th_infeas), 1000)
                if th_mid <= th_feas or th_mid >= th_infeas:
                    break
                _, cm = solve_dual_kelley(
                    rm, "H7_ALLOW", t_a_q, ua, ub, ca, cb, eta_AB_q, kap_AB_q, Fraction(0), tilt1, tilt2,
                    include_jm1=False, theta_q=th_mid
                )
                if cm is not None:
                    th_feas = th_mid
                    c_feas = cm
                else:
                    th_infeas = th_mid

        if cur_min_th[0] is None or th_feas < cur_min_th[0]:
            cur_min_th[0] = th_feas
        certs_out.append(c_feas)

    cur_min_th = [None]
    # Traverse u top-down so bottleneck high-u cells set cur_min_th first, avoiding wasted high-theta searches on low-u cells:
    for iu in reversed(range(len(u_edges) - 1)):
        for ic in range(len(chi_edges) - 1):
            certify_rect(u_edges[iu], u_edges[iu + 1], chi_edges[ic], chi_edges[ic + 1], 0)

    # Assign sequential cert_id, piece_idx, row_tag:
    counts = {"LOW_U_DF": 0, "INFEAS_R1": 0, "KAEP_DF": 0, "H7_ALLOW": 0}
    min_theta = None
    max_theta = None
    for idx_c, c in enumerate(certs_out, start=1):
        c["cert_id"] = f"{pid}_C{idx_c:04d}"
        c["piece_idx"] = pidx
        c["row_tag"] = rtag
        counts[c["kind"]] += 1
        if c["kind"] == "H7_ALLOW":
            th = Fraction(c["theta_cert"][0], c["theta_cert"][1])
            min_theta = th if min_theta is None else min(min_theta, th)
            max_theta = th if max_theta is None else max(max_theta, th)

    elapsed_s = time.time() - t0_piece
    summary = {
        "piece_id": pid,
        "piece_idx": pidx,
        "row_tag": rtag,
        "u_low_df": rat_pair(u1_q),
        "u_cap_hi": rat_pair(ucap_q),
        "total_certs": len(certs_out),
        "counts_by_kind": counts,
        "min_theta_allow": rat_pair(min_theta) if min_theta is not None else None,
        "max_theta_allow": rat_pair(max_theta) if max_theta is not None else None,
    }
    msg = (
        f"[{pid} row={rtag} {elapsed_s:5.1f}s] certs={len(certs_out)} {counts} "
        f"min_theta={'INF' if min_theta is None else f'{float(min_theta):.4f}'}"
    )
    if cache_path:
        os.makedirs(os.path.dirname(cache_path), exist_ok=True)
        with open(cache_path + ".tmp", "w", encoding="utf-8") as cf:
            json.dump({"summary": summary, "certs": certs_out}, cf)
        os.replace(cache_path + ".tmp", cache_path)
    return pidx, certs_out, summary, msg


# ==================== 4. STREAM SERIALIZER & SHARD WRITER ====================
def write_stream_for_cpp(hdr: dict, rows_spec: list, all_certs: list, stream_path: str):
    with open(stream_path, "w", encoding="utf-8") as f:
        def wr(pair):
            return f"{pair[0]} {pair[1]}"

        def wvec(vec):
            return f"{len(vec)}" + ("" if not vec else " " + " ".join(wr(x) for x in vec))

        f.write(f"{wr(hdr['U0_cut'])} {wr(hdr['eps_K'])}\n")
        f.write(wvec(hdr["t_knots"]) + "\n")
        f.write(wvec(hdr["c_rat"]) + "\n")
        f.write(wvec(hdr["s_gram"]) + "\n")
        f.write(wvec(hdr["rho_a"]) + "\n")
        f.write(wvec(hdr["rho_b"]) + "\n")
        f.write(wvec(hdr["lams_rice"]) + "\n")
        f.write(f"{len(rows_spec)}\n")
        for r in rows_spec:
            ins = r["ints"]
            f.write(f"{r['row_tag']} {ins['l']} {ins['beta']} {ins['bA']} {ins['bB']} {ins['nu5']}\n")
        f.write(f"{len(all_certs)}\n")
        for c in all_certs:
            f.write(f"{c['cert_id']} {c['piece_idx']} {c['row_tag']} {c['kind']} ")
            f.write(f"{wr(c['t_a'])} {wr(c['u_lo'])} {wr(c['u_hi'])} {wr(c['chi_lo'])} {wr(c['chi_hi'])} ")
            f.write(f"{wr(c['eta_AB'])} {wr(c['kappa_AB'])} {wr(c['w_blend'])} ")
            f.write(
                f"{wr(c['mu0_w'])} {wr(c['b_w'])} {wr(c['mug_w'])} "
                f"{wr(c['x_cap'])} {wr(c['C_cap_sq'])} {wr(c['mu_eff'])} {wr(c['theta_cert'])}\n"
            )
            for sk in ("secA", "secB"):
                sd = c[sk]
                f.write(
                    f"  {wr(sd['w_FY'])} {wr(sd['w_B'])} {wr(sd['w_Lam'])} {wr(sd['w_J'])} {wr(sd['w_Om'])} "
                    f"{wr(sd['lam_FY'])} {wr(sd['k_FY'])} {wr(sd['C_FY_cap'])} "
                    f"{wr(sd['m_h'])} {wr(sd['s_Lam'])} {wr(sd['m_a'])} "
                    f"{wr(sd['beta_J'])} {wr(sd['gamma_J'])} {wr(sd['lamK_J'])} "
                    f"{wvec(sd['xs_J'])} {wr(sd['c_Om'])}\n"
                )
            f.write(
                f"  {wr(c['c0'])} {wr(c['c1'])} {wr(c['a2_hi'])} {wr(c['a2_lo'])} {wr(c['a3'])} {wr(c['a_sq'])} "
                f"{wr(c['beta_v'])} {wr(c['beta_st'])} {wr(c['nu1'])} {wr(c['nu2'])} {wr(c['lam_S0'])} {wr(c['mu_S'])}\n"
            )
            f.write(f"  {wvec(c['lam_gram'])} {wvec(c['eta_stein'])} {wvec(c['gam_rice'])}\n")


def write_shards_and_manifest(out_dir: str, hdr: dict, piece_summaries: list, all_certs: list, max_shard_bytes: int = 185_000):
    # Remove any old shards first:
    for fn in os.listdir(out_dir):
        if fn.startswith("certs_shard_") and fn.endswith(".json"):
            os.remove(os.path.join(out_dir, fn))

    shard_files = []
    cur_batch = []
    cur_bytes = 200
    shard_idx = 1

    def flush_batch(batch, s_idx):
        sname = f"certs_shard_{s_idx:02d}.json"
        spath = os.path.join(out_dir, sname)
        lines = [f'{{"schema":"g80_h67_certs_shard_v1","shard_idx":{s_idx},"certs":[']
        for i, cert in enumerate(batch):
            sep = "," if i + 1 < len(batch) else ""
            lines.append(json.dumps(cert, separators=(",", ":")) + sep)
        lines.append("]}\n")
        content = "\n".join(lines).encode("utf-8")
        if len(content) >= 290_000:
            raise RuntimeError(f"Shard {sname} too large: {len(content)} bytes")
        with open(spath, "wb") as f:
            f.write(content)
        shard_files.append(sname)

    for cert in all_certs:
        c_bytes = len(json.dumps(cert, separators=(",", ":"))) + 2
        if cur_batch and cur_bytes + c_bytes > max_shard_bytes:
            flush_batch(cur_batch, shard_idx)
            shard_idx += 1
            cur_batch = []
            cur_bytes = 200
        cur_batch.append(cert)
        cur_bytes += c_bytes
    if cur_batch:
        flush_batch(cur_batch, shard_idx)

    manifest = {
        "schema": "g80_h67_certs_manifest_v1",
        "U0_cut": hdr["U0_cut"],
        "eps_K": hdr["eps_K"],
        "t_knots": hdr["t_knots"],
        "c_rat": hdr["c_rat"],
        "s_gram": hdr["s_gram"],
        "x_tang_num_den": hdr["x_tang_num_den"],
        "cs_m_tang": hdr["cs_m_tang"],
        "rho_a": hdr["rho_a"],
        "rho_b": hdr["rho_b"],
        "lams_rice": hdr["lams_rice"],
        "shards": shard_files,
        "total_certs": len(all_certs),
        "piece_summaries": piece_summaries,
    }
    man_path = os.path.join(out_dir, "certs_manifest.json")
    with open(man_path, "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
        f.write("\n")
    return man_path, [os.path.join(out_dir, sf) for sf in shard_files]


def repair_failed_cert_worker(args):
    cert, piece, rspec, rdump, hdr = args
    rm = RowModel(rdump, rspec, hdr)
    pidx = int(piece["piece_idx"])
    t_a_q = Fraction(piece["a_num"], 1_000_000)
    eta_AB_q = Fraction(piece["eta_AB"][0], piece["eta_AB"][1])
    kap_AB_q = Fraction(piece["kappa_AB"][0], piece["kappa_AB"][1])
    tilt1 = rspec["tilt1"]
    tilt2 = rspec["tilt2"]

    ua0 = Fraction(cert["u_lo"][0], cert["u_lo"][1])
    ub0 = Fraction(cert["u_hi"][0], cert["u_hi"][1])
    ca0 = Fraction(cert["chi_lo"][0], cert["chi_lo"][1])
    cb0 = Fraction(cert["chi_hi"][0], cert["chi_hi"][1])
    wb0 = Fraction(cert["w_blend"][0], cert["w_blend"][1])
    th0 = Fraction(cert["theta_cert"][0], cert["theta_cert"][1])
    kind0 = cert["kind"]

    out = []

    def sub_solve(ua, ub, ca, cb, depth):
        # At depth == 0 (already failed C++ outward rounding), always split in u (or chi) first to shrink v_iv width!
        eta_tight = eta_AB_q - Fraction(15, 10_000_000)
        if eta_tight <= 0:
            eta_tight = eta_AB_q * Fraction(95, 100)
        if depth > 0:
            if kind0 == "H7_ALLOW":
                for th_try in (th0, th0 * Fraction(9, 10), th0 * Fraction(3, 4), Fraction(1, 1000)):
                    th_q = floor_rat(float(th_try), 1000)
                    if th_q <= 0:
                        continue
                    m, cc = solve_dual_kelley(
                        rm, "H7_ALLOW", t_a_q, ua, ub, ca, cb, eta_tight, kap_AB_q, wb0, tilt1, tilt2,
                        include_jm1=False, theta_q=th_q
                    )
                    if cc is not None and m <= -5e-7:
                        cc["eta_AB"] = rat_pair(eta_AB_q)
                        out.append(cc)
                        return
            else:
                for jm in (False, True):
                    m, cc = solve_dual_kelley(
                        rm, kind0, t_a_q, ua, ub, ca, cb, eta_tight, kap_AB_q, wb0, tilt1, tilt2,
                        include_jm1=jm
                    )
                    if cc is not None and m <= -5e-7:
                        cc["eta_AB"] = rat_pair(eta_AB_q)
                        out.append(cc)
                        return
        if depth < 4:
            umid = Fraction(int(round(0.5 * float(ua + ub) * 100_000_000)), 100_000_000)
            if ua < umid < ub:
                sub_solve(ua, umid, ca, cb, depth + 1)
                sub_solve(umid, ub, ca, cb, depth + 1)
                return
            cmid = Fraction(int(round(0.5 * float(ca + cb) * 10_000)), 10_000)
            if ca < cmid < cb:
                sub_solve(ua, ub, ca, cmid, depth + 1)
                sub_solve(ua, ub, cmid, cb, depth + 1)
                return
        raise RuntimeError(f"Repair failed on {cert['cert_id']} u=[{float(ua)},{float(ub)}] chi=[{float(ca)},{float(cb)}]")

    sub_solve(ua0, ub0, ca0, cb0, 0)
    return cert["cert_id"], pidx, out


def rebuild_summary(piece: dict, certs_out: list):
    pid = piece["piece_id"]
    pidx = int(piece["piece_idx"])
    rtag = piece["row_tag"]
    u1_q = Fraction(certs_out[0]["u_hi"][0], certs_out[0]["u_hi"][1])
    ucap_q = Fraction(piece["u_cap_hi"][0], piece["u_cap_hi"][1])
    counts = {"LOW_U_DF": 0, "INFEAS_R1": 0, "KAEP_DF": 0, "H7_ALLOW": 0}
    min_theta = None
    max_theta = None
    for idx_c, c in enumerate(certs_out, start=1):
        c["cert_id"] = f"{pid}_C{idx_c:04d}"
        c["piece_idx"] = pidx
        c["row_tag"] = rtag
        counts[c["kind"]] += 1
        if c["kind"] == "H7_ALLOW":
            th = Fraction(c["theta_cert"][0], c["theta_cert"][1])
            min_theta = th if min_theta is None else min(min_theta, th)
            max_theta = th if max_theta is None else max(max_theta, th)
    return {
        "piece_id": pid,
        "piece_idx": pidx,
        "row_tag": rtag,
        "u_low_df": rat_pair(u1_q),
        "u_cap_hi": rat_pair(ucap_q),
        "total_certs": len(certs_out),
        "counts_by_kind": counts,
        "min_theta_allow": rat_pair(min_theta) if min_theta is not None else None,
        "max_theta_allow": rat_pair(max_theta) if max_theta is not None else None,
    }


def main():
    import re
    ap = argparse.ArgumentParser()
    ap.add_argument("--spec", default="g80_cover_spec.json")
    ap.add_argument("--rows-dump", default="rows_dump.json")
    ap.add_argument("--out-dir", default=".")
    ap.add_argument("--cpp-bin", default=None)
    ap.add_argument("--cpp-src", default="certify_g80_h67.cpp")
    ap.add_argument("--cache-dir", default="piece_cache")
    ap.add_argument("--threads", type=int, default=8)
    args = ap.parse_args()

    spec = json.load(open(args.spec, "r", encoding="utf-8"))
    rdump_all = json.load(open(args.rows_dump, "r", encoding="utf-8"))
    hdr = build_global_header()

    rspec_map = {r["row_tag"]: r for r in spec["rows"]}
    rdump_map = {r["tag"]: r for r in rdump_all["rows"]}
    pspec_map = {int(p["piece_idx"]): p for p in spec["pieces"]}

    tasks = []
    for piece in spec["pieces"]:
        rtag = piece["row_tag"]
        tasks.append((piece, rspec_map[rtag], rdump_map[rtag], hdr, args.cache_dir))

    results = []
    with concurrent.futures.ProcessPoolExecutor(max_workers=args.threads) as ex:
        futs = [ex.submit(solve_piece_worker, t) for t in reversed(tasks)]
        for fut in concurrent.futures.as_completed(futs):
            pidx, p_certs, p_sum, msg = fut.result()
            print(msg, flush=True)
            results.append((pidx, p_certs, p_sum))
    results.sort(key=lambda x: x[0])
    piece_certs_map = {pidx: p_certs for pidx, p_certs, _ in results}
    piece_sum_map = {pidx: p_sum for pidx, _, p_sum in results}

    for round_rep in range(4):
        all_certs = []
        piece_summaries = []
        for pidx in sorted(piece_certs_map.keys()):
            all_certs.extend(piece_certs_map[pidx])
            piece_summaries.append(piece_sum_map[pidx])

        man_path, shard_paths = write_shards_and_manifest(args.out_dir, hdr, piece_summaries, all_certs)
        print(f"Wrote manifest {man_path} and {len(shard_paths)} shards ({len(all_certs)} total certs).", flush=True)

        if not args.cpp_bin:
            break
        with tempfile.TemporaryDirectory() as tmpd:
            stream_path = os.path.join(tmpd, "certs_stream.txt")
            write_stream_for_cpp(hdr, spec["rows"], all_certs, stream_path)
            res_path = os.path.join(args.out_dir, "result.json")
            cmd = [
                args.cpp_bin, "--verify-stream", stream_path, res_path, str(args.threads),
                args.cpp_src, args.spec, man_path, *shard_paths,
            ]
            print("Running C++17 outward-rounded stream verifier:", " ".join(cmd[:8]), "...", flush=True)
            proc = subprocess.run(cmd, capture_output=True, text=True)
            if proc.returncode == 0:
                if proc.stdout:
                    print(proc.stdout, end="", flush=True)
                print("C++17 verification PASSED! Receipt written to", res_path, flush=True)
                break
            failed_ids = set(re.findall(r"CERT FAIL \[([A-Za-z0-9_]+)\]", proc.stderr + "\n" + proc.stdout))
            if not failed_ids or round_rep == 3:
                sys.stderr.write(proc.stderr)
                raise RuntimeError(f"C++17 stream verification failed (round {round_rep}): {len(failed_ids)} failed certs")
            print(f"Repairing {len(failed_ids)} marginal certificates with exact C++-aligned RowModel...", flush=True)
            rep_tasks = []
            for c in all_certs:
                if c["cert_id"] in failed_ids:
                    p = pspec_map[int(c["piece_idx"])]
                    rtag = p["row_tag"]
                    rep_tasks.append((c, p, rspec_map[rtag], rdump_map[rtag], hdr))
            replacements = {}
            touched_pieces = set()
            with concurrent.futures.ProcessPoolExecutor(max_workers=args.threads) as ex:
                for cid, pidx, new_list in ex.map(repair_failed_cert_worker, rep_tasks):
                    replacements[cid] = new_list
                    touched_pieces.add(pidx)
            for pidx in touched_pieces:
                new_p_certs = []
                for c in piece_certs_map[pidx]:
                    if c["cert_id"] in replacements:
                        new_p_certs.extend(replacements[c["cert_id"]])
                    else:
                        new_p_certs.append(c)
                p = pspec_map[pidx]
                p_sum = rebuild_summary(p, new_p_certs)
                piece_certs_map[pidx] = new_p_certs
                piece_sum_map[pidx] = p_sum
                if args.cache_dir:
                    cp = os.path.join(args.cache_dir, f"{p['piece_id']}.json")
                    with open(cp + ".tmp", "w", encoding="utf-8") as cf:
                        json.dump({"summary": p_sum, "certs": new_p_certs}, cf)
                    os.replace(cp + ".tmp", cp)


if __name__ == "__main__":
    main()
