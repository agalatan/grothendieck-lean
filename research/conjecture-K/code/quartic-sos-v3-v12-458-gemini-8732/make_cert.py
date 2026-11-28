#!/usr/bin/env python3
"""Standalone generator for `cert_v3_sos_458.json` (Issue #458, tag KQS458):
18 contiguous Quartic-eta Sum-of-Squares (SOS) Malliavin-Stein slabs on V_3(R^n) across s in [0, 90],
plus exact downstream degree-5/7 cutoffs at rho_0 = 554/625 = 0.8864 and V_1+V_2 verification metadata.

Usage:
    /usr/local/bin/python3 make_cert.py
"""
from fractions import Fraction as Fr
import json
from math import isqrt
import pathlib
import sys
import time

import clarabel
import numpy as np
import scipy.sparse as sp

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import verify as V1
import verify_bernstein as VB

SQ2 = np.sqrt(2.0)

# 40 intervals (41 exact rational knots in (1/20) Z covering [0, 14]):
R_KNOTS_V3 = (
    [Fr(k, 20) for k in range(0, 16)]
    + [Fr(16 + 2 * k, 20) for k in range(0, 8)]
    + [Fr(17 + 2 * k, 10) for k in range(0, 6)]
    + [Fr(30, 10), Fr(34, 10), Fr(39, 10), Fr(45, 10), Fr(52, 10), Fr(60, 10),
       Fr(70, 10), Fr(82, 10), Fr(96, 10), Fr(115, 10), Fr(140, 10)]
)

SLABS_V3_SOS = [
    (Fr(0), Fr(1, 20)),
    (Fr(1, 20), Fr(3, 50)),
    (Fr(3, 50), Fr(1, 10)),
    (Fr(1, 10), Fr(4, 25)),
    (Fr(4, 25), Fr(1, 4)),
    (Fr(1, 4), Fr(2, 5)),
    (Fr(2, 5), Fr(3, 4)),
    (Fr(3, 4), Fr(13, 10)),
    (Fr(13, 10), Fr(11, 5)),
    (Fr(11, 5), Fr(18, 5)),
    (Fr(18, 5), Fr(6)),
    (Fr(6), Fr(10)),
    (Fr(10), Fr(16)),
    (Fr(16), Fr(25)),
    (Fr(25), Fr(37)),
    (Fr(37), Fr(52)),
    (Fr(52), Fr(70)),
    (Fr(70), Fr(90)),
]


class ConicBuilder:
    def __init__(self):
        self.nvars = 0
        self.rows, self.cols, self.vals, self.b_list, self.cones = [], [], [], [], []
        self.nrows = 0

    def var(self, size=1):
        idx = np.arange(self.nvars, self.nvars + size, dtype=int)
        self.nvars += size
        return idx if size > 1 else int(idx[0])

    def _append_row(self, terms, rhs):
        r = self.nrows
        self.nrows += 1
        self.b_list.append(float(rhs))
        for col, coeff in terms:
            if coeff != 0.0:
                self.rows.append(r)
                self.cols.append(int(col))
                self.vals.append(-float(coeff))

    def add_eq(self, terms, rhs=0.0):
        self._append_row(terms, rhs)
        self.cones.append(clarabel.ZeroConeT(1))

    def add_nonneg(self, const, terms):
        self._append_row(terms, const)
        self.cones.append(clarabel.NonnegativeConeT(1))

    def add_psd(self, n, upper_col_major_exprs):
        idx = 0
        for col_j in range(n):
            for row_i in range(col_j + 1):
                const, terms = upper_col_major_exprs[idx]
                idx += 1
                if row_i < col_j:
                    self._append_row([(c, SQ2 * val) for c, val in terms], SQ2 * const)
                else:
                    self._append_row(terms, const)
        self.cones.append(clarabel.PSDTriangleConeT(n))

    def solve(self, obj_terms):
        q = np.zeros(self.nvars)
        for col, val in obj_terms:
            q[int(col)] += float(val)
        P = sp.csc_matrix((self.nvars, self.nvars))
        A = sp.csc_matrix((self.vals, (self.rows, self.cols)), shape=(self.nrows, self.nvars))
        b = np.array(self.b_list, dtype=float)
        merged = []
        for c in self.cones:
            if merged and type(c) is type(merged[-1]) and isinstance(c, (clarabel.ZeroConeT, clarabel.NonnegativeConeT)):
                merged[-1] = type(c)(merged[-1].dim + c.dim)
            else:
                merged.append(c)
        settings = clarabel.DefaultSettings()
        settings.verbose = False
        settings.max_iter = 1000
        return clarabel.DefaultSolver(P, q, A, b, merged, settings).solve()


def build_hat_basis_r(knots, r_pts):
    K_len = len(knots)
    Phi = np.zeros((K_len, len(r_pts)))
    G = np.zeros((K_len, len(r_pts)))
    for k in range(K_len):
        if k > 0:
            a, b = knots[k - 1], knots[k]
            x = np.clip(r_pts, a, b)
            Phi[k] += np.where((r_pts > a) & (r_pts <= b), (r_pts - a) / (b - a), 0.0)
            G[k] += (x - a) ** 2 / (2.0 * (b - a))
        if k < K_len - 1:
            a, b = knots[k], knots[k + 1]
            x = np.clip(r_pts, a, b)
            Phi[k] += np.where((r_pts > a) & (r_pts <= b), (b - r_pts) / (b - a), 0.0)
            G[k] += (x - a) - (x - a) ** 2 / (2.0 * (b - a))
            if k == 0:
                Phi[k] += np.where(r_pts <= a, 1.0, 0.0)
        else:
            Phi[k] += np.where(r_pts > knots[k], 1.0, 0.0)
            G[k] += np.maximum(r_pts - knots[k], 0.0)
    return Phi, G


def sc_terms(terms, sc):
    return [(c, sc * v) for c, v in terms]


def s32_hi_fr(s_fr, S_SIG=10**9):
    if s_fr == 0:
        return Fr(0)
    n3, d3 = s_fr.numerator ** 3, s_fr.denominator ** 3
    num_scaled = (n3 * (S_SIG ** 2) + d3 - 1) // d3
    sq = isqrt(num_scaled - 1) + 1 if num_scaled > 0 else 0
    return Fr(sq, S_SIG)


def sqrt_ub_fr(q_fr, prec=10**8):
    if q_fr == 0:
        return Fr(0)
    ns = (q_fr.numerator * prec * prec + q_fr.denominator - 1) // q_fr.denominator
    sq = isqrt(ns - 1) + 1 if ns > 0 else 0
    return Fr(sq, prec)


def poly_eval_np(p, xs):
    res = np.zeros_like(xs, dtype=float)
    for c in reversed(p):
        res = res * xs + float(c)
    return res


def quantize_cs_int(vals_raw, knots_fr, kden):
    K = len(knots_fr) - 1
    ints = [int(round(float(vals_raw[j]) * kden)) for j in range(K)] + [0]
    w20 = [int(20 * (knots_fr[j + 1] - knots_fr[j])) for j in range(K)]
    s40 = sum((ints[j] + ints[j + 1]) * w20[j] for j in range(K))
    assert w20[15] + w20[16] == 3
    if s40 % 2 != 0:
        step16 = 1 if s40 > 0 else -1
        ints[16] -= step16
        s40 -= 3 * step16
    rem2 = s40 // 2
    q14, r14 = divmod(rem2, 14)
    for j in range(1, 15):
        ints[j] -= q14 + (1 if (j - 1) < r14 else 0)
    chk = sum(Fr(1, 2) * (Fr(ints[j], kden) + Fr(ints[j + 1], kden)) * (knots_fr[j + 1] - knots_fr[j]) for j in range(K))
    assert chk == 0
    return ints


def build_v3_sos_row(s_lo_fr, s_hi_fr, pad=None, kden=None, n_lob=11):
    if kden is None:
        kden = 10**9 if s_hi_fr <= Fr(2, 5) else 10**8
    if pad is None:
        pad = 3.0e-7 if s_hi_fr <= Fr(2, 5) else 2.0e-6
    knots_fr = R_KNOTS_V3
    knots = np.array([float(x) for x in knots_fr])
    K = len(knots) - 1

    sig_lo_fr, sig_hi_fr = s32_hi_fr(s_lo_fr), s32_hi_fr(s_hi_fr)
    sqrt_m_ub_fr = sqrt_ub_fr(s_hi_fr / Fr(36), prec=10**8)
    s_mid_fr = (s_lo_fr + s_hi_fr) / 2
    r_anch_fr = Fr(isqrt((s_mid_fr.numerator * (10**12)) // s_mid_fr.denominator), 10**6)
    if r_anch_fr * r_anch_fr < s_lo_fr:
        r_anch_fr = sqrt_ub_fr(s_lo_fr, prec=10**6)
    assert s_lo_fr <= r_anch_fr * r_anch_fr <= s_hi_fr

    x_lo_fr = Fr(0) if s_lo_fr <= Fr(36) else Fr(isqrt((((s_lo_fr - Fr(36)) / Fr(54)).numerator * 10**12) // ((s_lo_fr - Fr(36)) / Fr(54)).denominator), 10**6)

    lob_nodes = 0.5 * (1.0 - np.cos(np.pi * np.arange(n_lob) / float(n_lob - 1)))
    int_pts, r_all = [], []
    for k in range(K):
        pts = knots[k] + (knots[k + 1] - knots[k]) * lob_nodes
        int_pts.append(list(range(len(r_all), len(r_all) + len(pts))))
        r_all.extend(pts)
    tail_pts = np.concatenate([np.linspace(14.0, 50.0, 28), 14.0 * np.geomspace(3.7, 2500.0, 32)])
    tail_idxs = list(range(len(r_all), len(r_all) + len(tail_pts)))
    r_all.extend(tail_pts)
    r_all = np.array(r_all)
    Phi, G = build_hat_basis_r(knots, r_all)
    G_R = build_hat_basis_r(knots, np.array([knots[K]]))[1][:, 0]

    cb = ConicBuilder()
    t_obj = cb.var()
    lam0, lam1, lam2, lam3 = cb.var(), cb.var(), cb.var(), cb.var()
    cb.add_nonneg(-2.0e-8 * 1e5, [(lam3, 1.0)])
    m00, m01, m11 = cb.var(), cb.var(), cb.var()
    mu00, mu01, mu11 = cb.var(), cb.var(), cb.var()
    cb.add_psd(2, [(-pad, [(mu00, 1.0)]), (0.0, [(mu01, 1.0)]), (-pad, [(mu11, 1.0)])])
    gam_vt, gam_ve = cb.var(), cb.var()

    lam_nu2 = cb.var()
    cb.add_nonneg(-1.0e-6, [(lam_nu2, 1.0)])
    lam_e3_pos, lam_e3_neg, lam_e4, delta_m11 = cb.var(), cb.var(), cb.var(), cb.var()
    cb.add_nonneg(0.0, [(lam_e3_pos, 1.0)])
    cb.add_nonneg(0.0, [(lam_e3_neg, 1.0)])
    cb.add_nonneg(-1.0e-6, [(lam_e4, 1.0)])
    cb.add_nonneg(0.0, [(delta_m11, 1.0)])
    lam_e3_expr = [(lam_e3_pos, 1.0), (lam_e3_neg, -1.0)]
    cb.add_psd(2, [(-1.0e-7, [(lam_e4, 1.0)]), (0.0, sc_terms(lam_e3_expr, 0.5)), (-1.0e-7, [(delta_m11, 1.0)])])
    cb.add_psd(2, [(-pad, [(m00, 1.0)]), (0.0, [(m01, 1.0)]), (-pad, [(m11, 1.0), (delta_m11, -1.0)])])

    c_br1 = cb.var(K + 1)
    c_br2 = cb.var(K); cb.add_eq([(c_br2[k], G_R[k]) for k in range(K)], 0.0)
    c_br3 = cb.var(K); cb.add_eq([(c_br3[k], G_R[k]) for k in range(K)], 0.0)
    c_br8 = cb.var(K); cb.add_eq([(c_br8[k], G_R[k]) for k in range(K)], 0.0)
    c_br4 = cb.var(K - 1)
    c_br7 = cb.var(K - 1)
    c_br9 = cb.var(K - 1)

    lB_kn = cb.var(K + 1); Ae_kn = cb.var(K + 1); t2_kn = cb.var(K + 1)
    lnu0_kn = cb.var(K + 1); lnu_op_kn = cb.var(K + 1); alpha_kn = cb.var(K + 1)
    alpha1_kn = cb.var(K + 1); xi_we_kn = cb.var(K + 1)
    st_kn = cb.var(K + 1); se_kn = cb.var(K + 1); ste_kn = cb.var(K + 1)
    see2_kn = cb.var(K + 1); ste2_kn = cb.var(K + 1)
    for k in range(K + 1):
        for arr_p in (Ae_kn, t2_kn, alpha_kn, alpha1_kn):
            cb.add_nonneg(-pad, [(arr_p[k], 1.0)])
        for arr_nn in (xi_we_kn, st_kn, se_kn, ste_kn, see2_kn, ste2_kn):
            cb.add_nonneg(0.0, [(arr_nn[k], 1.0)])

    tau3_c = [cb.var(5) for _ in range(K)]
    nu0_sq_c = [cb.var(3) for _ in range(K)]
    op_c_p = [cb.var(3) for _ in range(K)]
    c1_nu1_p = [cb.var(4) for _ in range(K)]
    q03_p = [cb.var(3) for _ in range(K)]

    xt_tail0, xt_tail2, xe_tail0, xe_tail2, xte_tail = cb.var(), cb.var(), cb.var(), cb.var(), cb.var()
    for xv in (xt_tail0, xt_tail2, xe_tail0, xe_tail2, xte_tail):
        cb.add_nonneg(0.0, [(xv, 1.0)])

    sc = np.sqrt(3.0) / 4.0
    sqrt_m_fl = float(sqrt_m_ub_fr)
    for k in range(K):
        for w1 in (0.0, 0.5, 1.0):
            w0 = 1.0 - w1
            cb.add_psd(2, [
                (-pad, [(Ae_kn[k], w0), (Ae_kn[k + 1], w1)]),
                (0.0, [(lB_kn[k], np.sqrt(1.5) * w0), (lB_kn[k + 1], np.sqrt(1.5) * w1)]),
                (-pad, [(t2_kn[k], w0), (t2_kn[k + 1], w1)]),
            ])

        for idx_r in int_pts[k]:
            rv = r_all[idx_r]; Vv = rv * rv; V2v = Vv * Vv; V3v = V2v * Vv
            w1 = (rv - knots[k]) / (knots[k + 1] - knots[k]); w0 = 1.0 - w1
            lin = lambda kn, k=k, w0=w0, w1=w1: [(kn[k], w0), (kn[k + 1], w1)]
            h4_t = [(c_br4[j - 1], -(G_R[j] - G[j, idx_r])) for j in range(1, K)]
            h7_t = [(c_br7[j - 1], -(G_R[j] - G[j, idx_r])) for j in range(1, K)]
            h9_t = [(c_br9[j - 1], -(G_R[j] - G[j, idx_r])) for j in range(1, K)]
            L_sig = [(c_br2[j], 2.0 * G[j, idx_r]) for j in range(K)] + [(c_br4[j - 1], 2.0 * Phi[j, idx_r]) for j in range(1, K)]
            L_nu0 = [(c_br3[j], 2.0 * G[j, idx_r]) for j in range(K)] + [(c_br7[j - 1], 2.0 * Phi[j, idx_r]) for j in range(1, K)]
            L_nu1 = [(c_br8[j], 4.0 * G[j, idx_r]) for j in range(K)] + [(c_br9[j - 1], 2.0 * Phi[j, idx_r]) for j in range(1, K)]

            tau3_h = [(tau3_c[k][m], w1 ** m) for m in range(5)]
            nu0_h = [(nu0_sq_c[k][m], w1 ** m) for m in range(3)]
            opc_h = [(op_c_p[k][m], w1 ** m) for m in range(3)]
            c1_h = [(c1_nu1_p[k][m], w1 ** m) for m in range(4)]
            q03_h = [(q03_p[k][m], w1 ** m) for m in range(3)]

            cb.add_psd(3, [
                (-0.5 * pad, [(mu00, 1.0)]), (0.0, [(mu01, 1.0)]), (-0.5 * pad, [(mu11, 1.0)] + lin(xi_we_kn) + sc_terms(h9_t, +1.0)),
                (0.0, sc_terms(L_sig + sc_terms(lin(lB_kn), -1.0), sc)),
                (0.0, sc_terms(L_nu0 + sc_terms(lin(lnu0_kn), -1.0) + sc_terms(lin(lnu_op_kn), -1.0), sc)),
                (-pad, tau3_h),
            ])
            cb.add_psd(2, [(0.0, [(lam_nu2, 1.0)]), (0.0, sc_terms(lin(lnu0_kn), 0.5)), (-pad, nu0_h)])
            cb.add_psd(2, [(0.0, lin(alpha_kn)), (0.0, sc_terms(lin(lnu_op_kn), 0.5)), (-pad, opc_h)])
            cb.add_psd(2, [(0.0, lin(alpha1_kn)), (0.0, sc_terms(L_nu1, 0.5)), (-pad, c1_h)])

            p_const = (
                [(lam0, 1.0), (lam1, Vv), (lam2, 1e-2 * V2v), (lam3, 1e-5 * V3v)]
                + sc_terms(nu0_h, -1.0) + sc_terms(opc_h, -1.0) + sc_terms(c1_h, -1.0) + sc_terms(tau3_h, -1.0)
                + sc_terms(lin(Ae_kn), -1.0) + sc_terms(lin(t2_kn), -1.0) + sc_terms(lin(alpha_kn), -3.0 * sqrt_m_fl)
                + sc_terms(lin(xi_we_kn), -4.0 * sqrt_m_fl)
                + sc_terms(lin(st_kn), -1.0) + sc_terms(lin(se_kn), -1.0) + sc_terms(lin(ste_kn), -1.0)
                + [(c_br1[j], +3.0 * Phi[j, idx_r] - 3.0 * rv * G[j, idx_r]) for j in range(K + 1)]
            )
            p_tm1 = (
                [(gam_vt, +Vv)] + sc_terms(tau3_h, -1.0) + sc_terms(c1_h, -1.0) + sc_terms(lin(t2_kn), -2.0) + sc_terms(lin(alpha_kn), -3.0 * sqrt_m_fl)
                + sc_terms(lin(st_kn), -1.0) + sc_terms(lin(ste_kn), -1.0)
                + [(c_br1[j], +3.0 * Phi[j, idx_r]) for j in range(K + 1)]
                + [(c_br2[j], +3.0 * (Phi[j, idx_r] - rv * G[j, idx_r])) for j in range(K)] + sc_terms(h4_t, -4.0)
            )
            p_em1 = (
                [(gam_ve, +Vv)] + sc_terms(lin(Ae_kn), -1.0) + sc_terms(lin(alpha_kn), -3.0 * sqrt_m_fl)
                + sc_terms(lin(xi_we_kn), -4.0 * sqrt_m_fl)
                + sc_terms(lin(se_kn), -1.0) + sc_terms(lin(ste_kn), -1.0)
                + [(c_br3[j], +3.0 * (Phi[j, idx_r] - rv * G[j, idx_r])) for j in range(K)]
                + sc_terms(h4_t, +4.0) + sc_terms(h7_t, -2.0)
            )
            p_tm1_sq = [(m00, 1.0)] + sc_terms(lin(t2_kn), -1.0) + [(c_br2[j], +3.0 * Phi[j, idx_r]) for j in range(K)]
            p_tm1_em1 = [(m01, 2.0)] + sc_terms(lin(alpha_kn), -3.0 * sqrt_m_fl) + sc_terms(lin(ste_kn), -1.0) + [(c_br3[j], +3.0 * Phi[j, idx_r]) for j in range(K)]
            p_em1_sq = (
                [(m11, 1.0)] + sc_terms(lin(alpha1_kn), -3.0 * sqrt_m_fl)
                + sc_terms(lin(see2_kn), -1.0) + sc_terms(lin(ste2_kn), -1.0)
                + [(c_br8[j], +3.0 * (Phi[j, idx_r] - rv * G[j, idx_r])) for j in range(K)] + sc_terms(h9_t, -2.0)
            )
            p_tm1_em1sq = sc_terms(lin(ste2_kn), -1.0) + [(c_br8[j], +3.0 * Phi[j, idx_r]) for j in range(K)]
            p_em1_3 = lam_e3_expr + sc_terms(lin(alpha1_kn), -3.0 * sqrt_m_fl) + sc_terms(lin(see2_kn), -1.0)
            p_em1_4 = [(lam_e4, 1.0)]
            S_fac = (1.0 + 0.05 * Vv) ** 1.5
            cb.add_psd(4, [
                (-rv / (S_fac * S_fac) - 1.5 * pad, sc_terms(p_const, 1.0 / (S_fac * S_fac))),
                (0.0, sc_terms(p_tm1, 0.5 / S_fac)), (-pad, p_tm1_sq),
                (0.0, sc_terms(p_em1, 0.5 / S_fac)), (0.0, sc_terms(p_tm1_em1, 0.5)), (-pad, p_em1_sq + sc_terms(q03_h, -2.0)),
                (0.0, sc_terms(q03_h, 1.0 / S_fac)), (0.0, sc_terms(p_tm1_em1sq, 0.5)), (0.0, sc_terms(p_em1_3, 0.5)), (-0.1 * pad, p_em1_4),
            ])

    for idx_r in tail_idxs:
        rv = r_all[idx_r]; Vv = rv * rv; V2v = Vv * Vv; V3v = V2v * Vv
        xt_here = [(xt_tail0, 1.0), (xt_tail2, 1e-3 * (Vv - knots[K]**2))]
        xe_here = [(xe_tail0, 1.0), (xe_tail2, 1e-3 * (Vv - knots[K]**2))]
        c_1 = [(lam0, 1.0), (lam1, Vv), (lam2, 1e-2 * V2v), (lam3, 1e-5 * V3v),
               (m00, 1.0), (m01, 2.0), (m11, 1.0), (delta_m11, -1.0), (gam_vt, -Vv), (gam_ve, -Vv)]
        c_1 += [(c_br1[j], -3.0 * rv * G[j, idx_r]) for j in range(K + 1)]
        c_tau = [(m00, -2.0), (m01, -2.0), (gam_vt, Vv), (c_br1[K], 3.0)] + [(col, -val) for col, val in xt_here]
        c_eta = [(m01, -2.0), (m11, -2.0), (delta_m11, 2.0), (gam_ve, Vv)] + [(col, -val) for col, val in xe_here]
        c_tau2 = [(m00, 1.0)]; c_te = [(m01, 2.0), (xte_tail, -1.0)]; c_eta2 = [(m11, 1.0), (delta_m11, -1.0)]
        S_fac = (1.0 + 0.05 * Vv) ** 1.5
        cb.add_psd(3, [
            (-rv / (S_fac * S_fac) - 1.5 * pad, sc_terms(c_1, 1.0 / (S_fac * S_fac))),
            (0.0, sc_terms(c_tau, 0.5 / S_fac)), (-pad, c_tau2),
            (0.0, sc_terms(c_eta, 0.5 / S_fac)), (0.0, sc_terms(c_te, 0.5)), (-pad, c_eta2),
        ])

    xs_samp = np.linspace(float(x_lo_fr), 1.0, 60)
    r_anch_fl = float(r_anch_fr)
    s_mid_fl = float(s_mid_fr)
    for s_fr, sig_fr in ((s_lo_fr, sig_lo_fr), (s_hi_fr, sig_hi_fr)):
        sv, sig_sec_v = float(s_fr), float(sig_fr)
        sig_tan_v = 1.5 * r_anch_fl * sv - 0.5 * (r_anch_fl ** 3)
        ssq_sec_v = float(s_lo_fr + s_hi_fr) * sv - float(s_lo_fr * s_hi_fr)
        ssq_tan_v = 2.0 * s_mid_fl * sv - s_mid_fl * s_mid_fl
        s52_sec_v = sv * sig_sec_v
        for xv in xs_samp:
            qv = 36.0 + 54.0 * xv * xv
            mv, uv = sv / qv, sv * xv * xv / qv
            p6v = 216.0 * (67.5 * xv**3 + 45.0 * xv**2 + 150.0 * xv)
            for theta in (0.0, 1.0):
                t3_pos = (1.0 - theta) * (ssq_sec_v / (qv**2)) + theta * (sig_sec_v / (qv**1.5))
                t3_neg = (1.0 - theta) * (ssq_tan_v / (qv**2)) + theta * (sig_tan_v / (qv**1.5))
                e4_ub = (12.0 + 48.0 * theta) * (ssq_sec_v / (qv**2)) + 48.0 * (1.0 - theta) * (s52_sec_v / (qv**2.5))
                cb.add_nonneg(0.0, [
                    (t_obj, 1.0),
                    (lam0, -1.0), (lam1, -1.0), (lam2, -1e-2 * (3.0 + sv)),
                    (lam3, -1e-5 * (15.0 + 15.0 * sv + sig_sec_v * p6v / (qv**1.5) - 4320.0 * t3_neg)),
                    (gam_vt, -(sv / 3.0)), (gam_ve, -(6.0 * mv)),
                    (m00, -(8.0 * mv + 6.0 * uv)), (m01, -(8.0 * mv)), (m11, -(2.0 * mv)),
                    (mu00, -(16.0 * mv + 24.0 * uv)), (mu01, -(16.0 * mv)), (mu11, -(4.0 * mv)),
                    (lam_nu2, -(9.0 * t3_pos + 6.0 * (sig_sec_v / (qv**1.5)))),
                    (lam_e3_pos, -(8.0 * t3_pos)),
                    (lam_e3_neg, +(8.0 * t3_neg)),
                    (lam_e4, -e4_ub),
                ])

    sol = cb.solve([(t_obj, 1.0)])
    x_sol = np.array(sol.x, dtype=float)
    q_int = lambda v: int(round(float(v) * kden))

    phi1_i = [q_int(x_sol[c_br1[j]]) for j in range(K + 1)]
    phi2_i = quantize_cs_int([x_sol[c_br2[j]] for j in range(K)], knots_fr, kden)
    phi3_i = quantize_cs_int([x_sol[c_br3[j]] for j in range(K)], knots_fr, kden)
    phi8_i = quantize_cs_int([x_sol[c_br8[j]] for j in range(K)], knots_fr, kden)
    psi4_i = [0] + [q_int(x_sol[c_br4[j]]) for j in range(K - 1)] + [0]
    psi7_i = [0] + [q_int(x_sol[c_br7[j]]) for j in range(K - 1)] + [0]
    psi9_i = [0] + [q_int(x_sol[c_br9[j]]) for j in range(K - 1)] + [0]

    lB_i = [q_int(x_sol[lB_kn[j]]) for j in range(K + 1)]
    Ae_i = [max(10, q_int(x_sol[Ae_kn[j]])) for j in range(K + 1)]
    t2_i = [max(10, q_int(x_sol[t2_kn[j]])) for j in range(K + 1)]
    lnu0_i = [q_int(x_sol[lnu0_kn[j]]) for j in range(K + 1)]
    lnu_op_i = [q_int(x_sol[lnu_op_kn[j]]) for j in range(K + 1)]
    alpha_i = [max(10, q_int(x_sol[alpha_kn[j]])) for j in range(K + 1)]
    alpha1_i = [max(10, q_int(x_sol[alpha1_kn[j]])) for j in range(K + 1)]
    xi_we_i = [max(0, q_int(x_sol[xi_we_kn[j]])) for j in range(K + 1)]
    st_i = [max(0, q_int(x_sol[st_kn[j]])) for j in range(K + 1)]
    se_i = [max(0, q_int(x_sol[se_kn[j]])) for j in range(K + 1)]
    ste_i = [max(0, q_int(x_sol[ste_kn[j]])) for j in range(K + 1)]
    see2_i = [max(0, q_int(x_sol[see2_kn[j]])) for j in range(K + 1)]
    ste2_i = [max(0, q_int(x_sol[ste2_kn[j]])) for j in range(K + 1)]

    tau3_i = [[q_int(x_sol[tau3_c[k][m]]) for m in range(5)] for k in range(K)]
    nu0_sq_i = [[q_int(x_sol[nu0_sq_c[k][m]]) for m in range(3)] for k in range(K)]
    op_c_i = [[q_int(x_sol[op_c_p[k][m]]) for m in range(3)] for k in range(K)]
    c1_nu1_i = [[q_int(x_sol[c1_nu1_p[k][m]]) for m in range(4)] for k in range(K)]
    q03_i = [[q_int(x_sol[q03_p[k][m]]) for m in range(3)] for k in range(K)]

    xt0_q = max(Fr(0), Fr(int(round(float(x_sol[xt_tail0]) * 10**11)), 10**11))
    xt2_q = max(Fr(0), Fr(int(round(float(1e-3 * x_sol[xt_tail2]) * 10**13)), 10**13))
    xe0_q = max(Fr(0), Fr(int(round(float(x_sol[xe_tail0]) * 10**11)), 10**11))
    xe2_q = max(Fr(0), Fr(int(round(float(1e-3 * x_sol[xe_tail2]) * 10**13)), 10**13))
    xte_tail_q = max(Fr(0), Fr(int(round(float(x_sol[xte_tail]) * 10**11)), 10**11))

    lam0_q = Fr(q_int(x_sol[lam0] + 5.0e-7), kden)
    lam1_q = Fr(q_int(x_sol[lam1]), kden)
    lam2_q = Fr(int(round(float(1e-2 * x_sol[lam2]) * 10**11)), 10**11)
    lam3_q = max(Fr(1, 10**12), Fr(int(round(float(1e-5 * x_sol[lam3]) * 10**12)), 10**12))
    m00_q, m01_q, m11_q = Fr(q_int(x_sol[m00]), kden), Fr(q_int(x_sol[m01]), kden), Fr(q_int(x_sol[m11]), kden)
    mu00_q, mu01_q, mu11_q = Fr(q_int(x_sol[mu00]), kden), Fr(q_int(x_sol[mu01]), kden), Fr(q_int(x_sol[mu11]), kden)
    gvt_q, gve_q = Fr(q_int(x_sol[gam_vt]), kden), Fr(q_int(x_sol[gam_ve]), kden)

    lam_nu2_q = max(Fr(1, kden), Fr(q_int(x_sol[lam_nu2]), kden))
    lam_e4_q = max(Fr(1, kden), Fr(q_int(x_sol[lam_e4]), kden))
    lam_e3_q = Fr(q_int(x_sol[lam_e3_pos] - x_sol[lam_e3_neg]), kden)
    dm11_exact = (lam_e3_q * lam_e3_q) / (4 * lam_e4_q)
    delta_m11_q = Fr((dm11_exact.numerator * kden + dm11_exact.denominator - 1) // dm11_exact.denominator, kden)
    if m11_q - delta_m11_q <= Fr(1, 10**6):
        m11_q = delta_m11_q + Fr(1, 10**5)
    while m00_q * (m11_q - delta_m11_q) - m01_q * m01_q <= 0:
        m00_q += Fr(1, 10**5)
    while mu00_q <= 0 or mu11_q <= 0 or mu00_q * mu11_q - mu01_q * mu01_q <= 0:
        mu00_q += Fr(1, 10**6); mu11_q += Fr(1, 10**6)

    phi1_q, phi2_q, phi3_q, phi8_q = ([Fr(x, kden) for x in arr] for arr in (phi1_i, phi2_i, phi3_i, phi8_i))
    psi4_q, psi7_q, psi9_q = ([Fr(x, kden) for x in arr] for arr in (psi4_i, psi7_i, psi9_i))
    lB_q, Ae_q = [Fr(x, kden) for x in lB_i], [Fr(x, kden) for x in Ae_i]
    lnu0_q, lnu_op_q, alpha_q, alpha1_q = ([Fr(x, kden) for x in arr] for arr in (lnu0_i, lnu_op_i, alpha_i, alpha1_i))

    h4_0 = -sum(Fr(1, 2) * (psi4_q[j] + psi4_q[j + 1]) * (knots_fr[j + 1] - knots_fr[j]) for j in range(K))
    h7_0 = -sum(Fr(1, 2) * (psi7_q[j] + psi7_q[j + 1]) * (knots_fr[j + 1] - knots_fr[j]) for j in range(K))
    h9_0 = -sum(Fr(1, 2) * (psi9_q[j] + psi9_q[j + 1]) * (knots_fr[j + 1] - knots_fr[j]) for j in range(K))
    rv_p = [Fr(0), Fr(1)]
    op_fac = V1.OP_COEFF_V3 * sqrt_m_ub_fr
    we_fac = V1.WE_OP_COEFF_V3 * sqrt_m_ub_fr

    # Pass 1: Polish sub-cones (D_B, D_nu0, D_op, D_nu1, D_w, D_gram) across k = 0..K-1:
    G2_v, G3_v, G8_v = Fr(0), Fr(0), Fr(0)
    H4_v, H7_v, H9_v = h4_0, h7_0, h9_0
    for k in range(K):
        a_lo, b_hi = knots_fr[k], knots_fr[k + 1]
        lin_p = lambda arr, k=k, a_lo=a_lo, b_hi=b_hi: V1.ptrim([arr[k] - ((arr[k + 1] - arr[k]) / (b_hi - a_lo)) * a_lo, (arr[k + 1] - arr[k]) / (b_hi - a_lo)])
        p2, p3, p8 = lin_p(phi2_q), lin_p(phi3_q), lin_p(phi8_q)
        ps4, ps7, ps9 = lin_p(psi4_q), lin_p(psi7_q), lin_p(psi9_q)
        g2, g3, g8 = V1.pprim(p2, a_lo, G2_v), V1.pprim(p3, a_lo, G3_v), V1.pprim(p8, a_lo, G8_v)
        h4, h7, h9 = V1.pprim(ps4, a_lo, H4_v), V1.pprim(ps7, a_lo, H7_v), V1.pprim(ps9, a_lo, H9_v)
        lb_p, ae_p = lin_p(lB_q), lin_p(Ae_q)
        lnu0_p, lnu_op_p, alpha_p, alpha1_p = lin_p(lnu0_q), lin_p(lnu_op_q), lin_p(alpha_q), lin_p(alpha1_q)
        p_w1 = V1.pscale([-a_lo, Fr(1)], Fr(1) / (b_hi - a_lo))

        def w1_eval_int(arr_int):
            acc, pw = [], [Fr(1)]
            for ci in arr_int:
                acc = V1.padd(acc, V1.pscale(pw, Fr(ci, kden)))
                pw = V1.pmul(pw, p_w1)
            return acc

        while True:
            t2_loc = [Fr(t2_i[k], kden), Fr(t2_i[k + 1], kden)]
            sl_t2 = (t2_loc[1] - t2_loc[0]) / (b_hi - a_lo)
            t2_p = V1.ptrim([t2_loc[0] - sl_t2 * a_lo, sl_t2])
            if V1.positive_on(V1.psub(V1.pmul(ae_p, t2_p), V1.pscale(V1.pmul(lb_p, lb_p), Fr(3, 2))), a_lo, b_hi):
                break
            t2_i[k] += max(1, kden // 10**6)
            t2_i[k + 1] += max(1, kden // 10**6)

        while True:
            nu0_p = w1_eval_int(nu0_sq_i[k])
            if V1.positive_on(V1.psub(V1.pscale(nu0_p, 4 * lam_nu2_q), V1.pmul(lnu0_p, lnu0_p)), a_lo, b_hi):
                break
            rs_g = np.linspace(float(a_lo), float(b_hi), 200)
            req = float(np.max(poly_eval_np(V1.pmul(lnu0_p, lnu0_p), rs_g) / (4.0 * float(lam_nu2_q)) - poly_eval_np(nu0_p, rs_g)))
            nu0_sq_i[k][0] += max(3, int(np.ceil((max(0.0, req) + 2e-7) * kden)))

        while True:
            opc_p = w1_eval_int(op_c_i[k])
            if V1.positive_on(V1.psub(V1.pscale(V1.pmul(alpha_p, opc_p), Fr(4)), V1.pmul(lnu_op_p, lnu_op_p)), a_lo, b_hi):
                break
            rs_g = np.linspace(float(a_lo), float(b_hi), 200)
            req = float(np.max(poly_eval_np(V1.pmul(lnu_op_p, lnu_op_p), rs_g) / np.maximum(1e-12, 4.0 * poly_eval_np(alpha_p, rs_g)) - poly_eval_np(opc_p, rs_g)))
            op_c_i[k][0] += max(3, int(np.ceil((max(0.0, req) + 2e-7) * kden)))

        Lnu1 = V1.padd(V1.pscale(g8, Fr(4)), V1.pscale(ps9, Fr(2)))
        while True:
            c1_p = w1_eval_int(c1_nu1_i[k])
            if V1.positive_on(V1.psub(V1.pscale(V1.pmul(alpha1_p, c1_p), Fr(4)), V1.pmul(Lnu1, Lnu1)), a_lo, b_hi):
                break
            rs_g = np.linspace(float(a_lo), float(b_hi), 200)
            req = float(np.max(poly_eval_np(V1.pmul(Lnu1, Lnu1), rs_g) / np.maximum(1e-12, 4.0 * poly_eval_np(alpha1_p, rs_g)) - poly_eval_np(c1_p, rs_g)))
            c1_nu1_i[k][0] += max(3, int(np.ceil((max(0.0, req) + 2e-7) * kden)))

        while True:
            xi_loc = [Fr(xi_we_i[k], kden), Fr(xi_we_i[k + 1], kden)]
            sl_xi = (xi_loc[1] - xi_loc[0]) / (b_hi - a_lo)
            xi_we_p = V1.ptrim([xi_loc[0] - sl_xi * a_lo, sl_xi])
            mu11_tilde = V1.padd(V1.padd([mu11_q], xi_we_p), h9)
            Dw_p = V1.psub(V1.pscale(mu11_tilde, mu00_q), [mu01_q * mu01_q])
            if V1.positive_on(Dw_p, a_lo, b_hi):
                break
            xi_we_i[k] += max(5, kden // 10**6)
            xi_we_i[k + 1] += max(5, kden // 10**6)

        Lsig, Lnu0 = V1.pscale(V1.padd(g2, ps4), Fr(2)), V1.pscale(V1.padd(g3, ps7), Fr(2))
        Lnu_rem = V1.psub(V1.psub(Lnu0, lnu0_p), lnu_op_p)
        lA_p = V1.psub(Lsig, lb_p)
        q_form = V1.padd(
            V1.psub(V1.pmul(mu11_tilde, V1.pmul(lA_p, lA_p)), V1.pscale(V1.pmul(lA_p, Lnu_rem), 2 * mu01_q)),
            V1.pscale(V1.pmul(Lnu_rem, Lnu_rem), mu00_q),
        )
        while True:
            T3_p = w1_eval_int(tau3_i[k])
            D_gram = V1.psub(V1.pmul(Dw_p, T3_p), V1.pscale(q_form, V1.GRAM_COEFF_V3))
            if V1.positive_on(D_gram, a_lo, b_hi):
                break
            rs_g = np.linspace(float(a_lo), float(b_hi), 300)
            req = float(np.max(float(V1.GRAM_COEFF_V3) * poly_eval_np(q_form, rs_g) / np.maximum(1e-12, poly_eval_np(Dw_p, rs_g)) - poly_eval_np(T3_p, rs_g)))
            tau3_i[k][0] += max(5, int(np.ceil((max(0.0, req) + 3e-7) * kden)))

        G2_v, G3_v, G8_v = V1.peval(g2, b_hi), V1.peval(g3, b_hi), V1.peval(g8, b_hi)
        H4_v, H7_v, H9_v = V1.peval(h4, b_hi), V1.peval(h7, b_hi), V1.peval(h9, b_hi)

    t2_q = [Fr(x, kden) for x in t2_i]
    xi_we_q = [Fr(x, kden) for x in xi_we_i]
    st_q, se_q, ste_q, see2_q, ste2_q = ([Fr(x, kden) for x in arr] for arr in (st_i, se_i, ste_i, see2_i, ste2_i))
    tau3_q = [[Fr(x, kden) for x in sub] for sub in tau3_i]
    nu0_sq_q = [[Fr(x, kden) for x in sub] for sub in nu0_sq_i]
    op_c_q = [[Fr(x, kden) for x in sub] for sub in op_c_i]
    c1_nu1_q = [[Fr(x, kden) for x in sub] for sub in c1_nu1_i]
    q03_q = [[Fr(x, kden) for x in sub] for sub in q03_i]

    # Pass 2: Polish 4x4 SOS minors M2_sos, M3_sos, M4_sos across k = 0..K-1 and tail M2_tail, M3_tail:
    for _ in range(15):
        m11_eff = m11_q - delta_m11_q
        G1_v, G2_v, G3_v, G8_v = Fr(0), Fr(0), Fr(0), Fr(0)
        H4_v, H7_v, H9_v = h4_0, h7_0, h9_0
        any_fail = False
        b0_max, b2_max, b3_max, bm11_max = Fr(0), Fr(0), Fr(0), Fr(0)

        for k in range(K):
            a_lo, b_hi = knots_fr[k], knots_fr[k + 1]
            lin_p = lambda arr, k=k, a_lo=a_lo, b_hi=b_hi: V1.ptrim([arr[k] - ((arr[k + 1] - arr[k]) / (b_hi - a_lo)) * a_lo, (arr[k + 1] - arr[k]) / (b_hi - a_lo)])
            p1, p2, p3, p8 = lin_p(phi1_q), lin_p(phi2_q), lin_p(phi3_q), lin_p(phi8_q)
            ps4, ps7, ps9 = lin_p(psi4_q), lin_p(psi7_q), lin_p(psi9_q)
            ae_p, t2_p = lin_p(Ae_q), lin_p(t2_q)
            alpha_p, alpha1_p, xi_we_p = lin_p(alpha_q), lin_p(alpha1_q), lin_p(xi_we_q)
            st_p, se_p, ste_p, see2_p, ste2_p = lin_p(st_q), lin_p(se_q), lin_p(ste_q), lin_p(see2_q), lin_p(ste2_q)
            g1, g2, g3, g8 = V1.pprim(p1, a_lo, G1_v), V1.pprim(p2, a_lo, G2_v), V1.pprim(p3, a_lo, G3_v), V1.pprim(p8, a_lo, G8_v)
            h4, h7, h9 = V1.pprim(ps4, a_lo, H4_v), V1.pprim(ps7, a_lo, H7_v), V1.pprim(ps9, a_lo, H9_v)
            p_w1 = V1.pscale([-a_lo, Fr(1)], Fr(1) / (b_hi - a_lo))

            def w1_q(cfs):
                acc, pw = [], [Fr(1)]
                for c_ in cfs:
                    acc = V1.padd(acc, V1.pscale(pw, c_))
                    pw = V1.pmul(pw, p_w1)
                return acc

            nu0_sq_p, op_c_p, c1_p, T3_p, q03_p = w1_q(nu0_sq_q[k]), w1_q(op_c_q[k]), w1_q(c1_nu1_q[k]), w1_q(tau3_q[k]), w1_q(q03_q[k])

            p_0 = V1.psub(
                V1.padd([lam0_q, Fr(-1), lam1_q, Fr(0), lam2_q, Fr(0), lam3_q], V1.pscale(V1.psub(p1, V1.pmul(rv_p, g1)), Fr(3))),
                V1.padd(
                    V1.padd(V1.padd(nu0_sq_p, op_c_p), V1.padd(c1_p, T3_p)),
                    V1.padd(
                        V1.padd(V1.padd(ae_p, t2_p), V1.padd(V1.pscale(alpha_p, op_fac), V1.pscale(xi_we_p, we_fac))),
                        V1.padd(st_p, V1.padd(se_p, ste_p)),
                    ),
                ),
            )
            p_tm1 = V1.psub(
                V1.padd(
                    V1.padd([Fr(0), Fr(0), gvt_q], V1.pscale(p1, Fr(3))),
                    V1.psub(V1.pscale(V1.psub(p2, V1.pmul(rv_p, g2)), Fr(3)), V1.pscale(h4, Fr(4))),
                ),
                V1.padd(
                    V1.padd(T3_p, c1_p),
                    V1.padd(V1.padd(V1.pscale(t2_p, Fr(2)), V1.pscale(alpha_p, op_fac)), V1.padd(st_p, ste_p)),
                ),
            )
            p_em1 = V1.psub(
                V1.padd(
                    V1.padd([Fr(0), Fr(0), gve_q], V1.pscale(V1.psub(p3, V1.pmul(rv_p, g3)), Fr(3))),
                    V1.psub(V1.pscale(h4, Fr(4)), V1.pscale(h7, Fr(2))),
                ),
                V1.padd(
                    V1.padd(ae_p, V1.padd(V1.pscale(alpha_p, op_fac), V1.pscale(xi_we_p, we_fac))),
                    V1.padd(se_p, ste_p),
                ),
            )
            p_tm1_sq = V1.psub(V1.padd([m00_q], V1.pscale(p2, Fr(3))), t2_p)
            p_tm1_em1 = V1.psub(V1.padd([2 * m01_q], V1.pscale(p3, Fr(3))), V1.padd(V1.pscale(alpha_p, op_fac), ste_p))
            p_em1_sq = V1.psub(
                V1.psub(V1.padd([m11_q], V1.pscale(V1.psub(p8, V1.pmul(rv_p, g8)), Fr(3))), V1.pscale(h9, Fr(2))),
                V1.padd(V1.pscale(alpha1_p, op_fac), V1.padd(see2_p, ste2_p)),
            )
            p_tm1_em1sq = V1.psub(V1.pscale(p8, Fr(3)), ste2_p)
            p_em1_3 = V1.psub([lam_e3_q], V1.padd(V1.pscale(alpha1_p, op_fac), see2_p))

            Q00, Q01, Q02, Q03 = p_0, V1.pscale(p_tm1, Fr(1, 2)), V1.pscale(p_em1, Fr(1, 2)), q03_p
            Q11, Q12, Q13 = p_tm1_sq, V1.pscale(p_tm1_em1, Fr(1, 2)), V1.pscale(p_tm1_em1sq, Fr(1, 2))
            Q22, Q23, Q33 = V1.psub(p_em1_sq, V1.pscale(q03_p, Fr(2))), V1.pscale(p_em1_3, Fr(1, 2)), [lam_e4_q]
            Q_perm = [
                [Q33, Q13, Q23, Q03],
                [Q13, Q11, Q12, Q01],
                [Q23, Q12, Q22, Q02],
                [Q03, Q01, Q02, Q00],
            ]
            M2_s = V1.pdet([r_[:2] for r_ in Q_perm[:2]])
            M3_s = V1.pdet([r_[:3] for r_ in Q_perm[:3]])
            M4_s = V1.pdet(Q_perm)

            if not V1.positive_on(M2_s, a_lo, b_hi):
                m00_q += Fr(2, 10**6)
                any_fail = True
            elif not V1.positive_on(M3_s, a_lo, b_hi):
                any_fail = True
                rs_g = np.linspace(float(a_lo), float(b_hi), 400)
                def_q22 = float(np.max(-poly_eval_np(M3_s, rs_g) / np.maximum(1e-12, poly_eval_np(M2_s, rs_g))))
                step_q03 = max(2, int(np.ceil((0.5 * max(0.0, def_q22) * 1.1 + 2e-7) * kden)))
                q03_i[k][0] -= step_q03
                q03_q[k][0] = Fr(q03_i[k][0], kden)
            elif not V1.positive_on(M4_s, a_lo, b_hi):
                any_fail = True
                rs_g = np.linspace(float(a_lo), float(b_hi), 600)
                def_p0 = -poly_eval_np(M4_s, rs_g) / np.maximum(1e-12, poly_eval_np(M3_s, rs_g))
                if float(a_lo) >= 2.5:
                    req_l3 = max(0.0, float(np.max(def_p0 / (rs_g ** 6))))
                    b3_max = max(b3_max, Fr(max(1, int(np.ceil((req_l3 * 1.15 + 2e-11) * 10**12))), 10**12))
                elif float(a_lo) >= 1.4:
                    req_l2 = max(0.0, float(np.max(def_p0 / (rs_g ** 4))))
                    b2_max = max(b2_max, Fr(max(1, int(np.ceil((req_l2 * 1.15 + 5e-10) * 10**11))), 10**11))
                else:
                    need = max(0.0, float(np.max(def_p0)))
                    b0_max = max(b0_max, Fr(max(5, int(np.ceil((need * 1.1 + 3e-7) * kden))), kden))

            G1_v, G2_v, G3_v, G8_v = V1.peval(g1, b_hi), V1.peval(g2, b_hi), V1.peval(g3, b_hi), V1.peval(g8, b_hi)
            H4_v, H7_v, H9_v = V1.peval(h4, b_hi), V1.peval(h7, b_hi), V1.peval(h9, b_hi)

        # Tail check k = K:
        a_tail = knots_fr[K]; rK2 = a_tail * a_tail
        g1_tail = V1.pprim([phi1_q[K]], a_tail, G1_v)
        xt_tail_p = V1.ptrim([xt0_q - xt2_q * rK2, Fr(0), xt2_q])
        xe_tail_p = V1.ptrim([xe0_q - xe2_q * rK2, Fr(0), xe2_q])
        P12_t = [m01_q - Fr(1, 2) * xte_tail_q]
        P11_t = [m00_q]
        P02_t = V1.pscale(V1.psub([-2 * m01_q - 2 * m11_eff, Fr(0), gve_q], xe_tail_p), Fr(1, 2))
        P01_t = V1.pscale(V1.psub([-2 * m00_q - 2 * m01_q + 3 * phi1_q[K], Fr(0), gvt_q], xt_tail_p), Fr(1, 2))
        P00_t = V1.psub([lam0_q + m00_q + 2 * m01_q + m11_eff, Fr(-1), lam1_q - gvt_q - gve_q, Fr(0), lam2_q, Fr(0), lam3_q],
                        V1.pscale(V1.pmul(rv_p, g1_tail), Fr(3)))
        M2_t = V1.psub(V1.pscale(P11_t, m11_eff), V1.pmul(P12_t, P12_t))
        q_off_t = V1.psub(V1.padd(V1.pscale(V1.pmul(P01_t, P01_t), m11_eff), V1.pmul(V1.pmul(P02_t, P02_t), P11_t)),
                          V1.pscale(V1.pmul(P01_t, V1.pmul(P02_t, P12_t)), Fr(2)))
        M3_t = V1.psub(V1.pmul(P00_t, M2_t), q_off_t)
        if not V1.positive_on(M2_t, a_tail, None):
            m00_q += Fr(2, 10**6); bm11_max = max(bm11_max, Fr(2, 10**6)); any_fail = True
        if not V1.positive_on(M3_t, a_tail, None):
            any_fail = True
            rs_g = 14.0 / np.linspace(1.0, 1e-5, 4000)
            def_p00 = poly_eval_np(q_off_t, rs_g) / np.maximum(1e-12, poly_eval_np(M2_t, rs_g)) - poly_eval_np(P00_t, rs_g)
            req_l3 = max(0.0, float(np.max(def_p00 / (rs_g ** 6))))
            b3_max = max(b3_max, Fr(max(1, int(np.ceil((req_l3 * 1.1 + 2e-11) * 10**12))), 10**12))

        if not any_fail:
            break
        m11_q += bm11_max
        lam0_q += b0_max; lam2_q += b2_max; lam3_q += b3_max

    # Compute exact minimal B_fr passing all 4 corners (s_ep, theta):
    C0 = lam0_q + lam1_q + 3 * lam2_q + 15 * lam3_q
    Cs = lam2_q + 15 * lam3_q + gvt_q / 3
    Cm = 8 * m00_q + 8 * m01_q + 2 * m11_q + 16 * mu00_q + 16 * mu01_q + 4 * mu11_q + 6 * gve_q
    Cu = 6 * m00_q + 24 * mu00_q
    qx = [Fr(36), Fr(0), Fr(54)]; qx2 = V1.pmul(qx, qx); qx3 = V1.pmul(qx2, qx)
    P6x = [Fr(0), Fr(32400), Fr(9720), Fr(14580)]

    le3_pos = lam_e3_q if lam_e3_q > 0 else Fr(0)
    le3_neg = -lam_e3_q if lam_e3_q < 0 else Fr(0)

    xs_fine = np.linspace(float(x_lo_fr), 1.0, 4000)
    qv_f = 36.0 + 54.0 * xs_fine * xs_fine
    p6_f = 216.0 * (67.5 * xs_fine**3 + 45.0 * xs_fine**2 + 150.0 * xs_fine)
    sup_fl = 0.0
    for s_ep, sig_sec in ((s_lo_fr, sig_lo_fr), (s_hi_fr, sig_hi_fr)):
        sig_tan = Fr(3, 2) * r_anch_fr * s_ep - Fr(1, 2) * (r_anch_fr ** 3)
        ssq_sec = (s_lo_fr + s_hi_fr) * s_ep - s_lo_fr * s_hi_fr
        ssq_tan = 2 * s_mid_fr * s_ep - s_mid_fr * s_mid_fr
        s52_sec = s_ep * sig_sec
        for theta in (0, 1):
            c_q1_pos = float((1 - theta) * (4320 * lam3_q + 8 * le3_neg) * ssq_tan)
            c_q1_neg = float(((1 - theta) * (9 * lam_nu2_q + 8 * le3_pos) + (12 + theta * 48) * lam_e4_q) * ssq_sec)
            rx_v = (
                float(lam3_q * sig_sec) * p6_f
                + float((lam_nu2_q * (6 + 9 * theta) + theta * 8 * le3_pos) * sig_sec - theta * (4320 * lam3_q + 8 * le3_neg) * sig_tan)
            ) * qv_f + float((1 - theta) * 48 * lam_e4_q * s52_sec)
            val_x = float(C0 + s_ep * Cs) + (float(s_ep) * (float(Cm) + float(Cu) * xs_fine**2)) / qv_f + (c_q1_neg - c_q1_pos) / (qv_f**2) + np.abs(rx_v) / (qv_f**2.5)
            sup_fl = max(sup_fl, float(np.max(val_x)))

    B_fr = Fr(int(np.ceil((sup_fl + 5.0e-7) * 10**8)), 10**8)
    while True:
        all_ok = True
        for s_ep, sig_sec in ((s_lo_fr, sig_lo_fr), (s_hi_fr, sig_hi_fr)):
            sig_tan = Fr(3, 2) * r_anch_fr * s_ep - Fr(1, 2) * (r_anch_fr ** 3)
            ssq_sec = (s_lo_fr + s_hi_fr) * s_ep - s_lo_fr * s_hi_fr
            ssq_tan = 2 * s_mid_fr * s_ep - s_mid_fr * s_mid_fr
            s52_sec = s_ep * sig_sec
            for theta in (0, 1):
                c_q1_pos = (1 - theta) * (4320 * lam3_q + 8 * le3_neg) * ssq_tan
                c_q1_neg = ((1 - theta) * (9 * lam_nu2_q + 8 * le3_pos) + (12 + theta * 48) * lam_e4_q) * ssq_sec
                Nx = V1.padd(V1.psub(V1.pscale(qx3, B_fr - C0 - s_ep * Cs), V1.pmul([s_ep * Cm, Fr(0), s_ep * Cu], qx2)),
                             V1.pscale(qx, c_q1_pos - c_q1_neg))
                r_q1 = V1.padd(V1.pscale(P6x, lam3_q * sig_sec),
                               [(lam_nu2_q * (6 + 9 * theta) + theta * 8 * le3_pos) * sig_sec - theta * (4320 * lam3_q + 8 * le3_neg) * sig_tan])
                Rx = V1.padd(V1.pmul(r_q1, qx), [(1 - theta) * 48 * lam_e4_q * s52_sec])
                if not (V1.positive_on(Nx, x_lo_fr, Fr(1)) and V1.positive_on(V1.psub(V1.pmul(Nx, Nx), V1.pmul(V1.pmul(Rx, Rx), qx)), x_lo_fr, Fr(1))):
                    all_ok = False
        if all_ok:
            break
        B_fr += Fr(1, 10**7)

    row_dict = {
        "s_lo": str(s_lo_fr),
        "s_hi": str(s_hi_fr),
        "bound": str(B_fr),
        "sig_lo": str(sig_lo_fr),
        "sig_hi": str(sig_hi_fr),
        "r_anch": str(r_anch_fr),
        "sqrt_m_ub": str(sqrt_m_ub_fr),
        "x_lo": str(x_lo_fr),
        "knot_den": kden,
        "knots": [str(x) for x in knots_fr],
        "lam": [str(lam0_q), str(lam1_q), str(lam2_q), str(lam3_q)],
        "m_ker": [str(m00_q), str(m01_q), str(m11_q)],
        "m_w": [str(mu00_q), str(mu01_q), str(mu11_q)],
        "gam": [str(gvt_q), str(gve_q)],
        "lam_nu2": str(lam_nu2_q),
        "eta_high": [str(lam_e3_q), str(lam_e4_q), str(delta_m11_q)],
        "phi1": phi1_i,
        "phi2": phi2_i,
        "phi3": phi3_i,
        "phi8": phi8_i,
        "psi4": psi4_i,
        "psi7": psi7_i,
        "psi9": psi9_i,
        "lB": lB_i,
        "Ae": Ae_i,
        "t2": t2_i,
        "lnu0": lnu0_i,
        "lnu_op": lnu_op_i,
        "alpha_op": alpha_i,
        "alpha1": alpha1_i,
        "xi_we": xi_we_i,
        "st": st_i,
        "se": se_i,
        "ste": ste_i,
        "see2": see2_i,
        "ste2": ste2_i,
        "tau3": tau3_i,
        "nu0_sq": nu0_sq_i,
        "op_c": op_c_i,
        "c1_nu1": c1_nu1_i,
        "q03": q03_i,
        "tail_xi": [str(xt0_q), str(xt2_q), str(xe0_q), str(xe2_q), str(xte_tail_q)],
    }
    V1.verify_v3_sos_row(row_dict)
    VB.verify_v3_sos_row_bernstein(row_dict)
    return row_dict


def compute_downstream_dict(rho, pi_lo, pi_hi):
    e, eta, target, carrier = Fr(39, 50), Fr(779, 10000), Fr(500, 701), Fr(431, 500)
    c_hi = e * (rho ** 2) + (eta ** 2) / (pi_lo * e)
    t2_max = (target - c_hi) / (1 - eta)
    t_418a = Fr(isqrt((t2_max.numerator * 10**12) // t2_max.denominator), 10**6)
    while (1 - eta) * (t_418a ** 2) + c_hi >= target:
        t_418a -= Fr(1, 10**6)

    def solve_ell8(weight, offset):
        intercept = offset + weight * (rho ** 2)
        sl = 1 - eta - weight * (carrier ** 2)
        t2_m = (target - intercept) / sl
        tv = Fr(isqrt((t2_m.numerator * 10**16) // t2_m.denominator), 10**8)
        while intercept + sl * (tv ** 2) >= target:
            tv -= Fr(1, 10**8)
        return tv

    t_pars = solve_ell8(e - eta, eta)
    mass_e, mass_c = Fr(25, 31), Fr(1, 2) + 2 * Fr(47, 1953)
    mass_s = Fr(3798855002922010337121170986221578569, 22939068096000000000000000000000000000)
    t_mass = solve_ell8(e - eta * mass_e / mass_c, eta * (1 + mass_s / mass_c))

    shift, tang, sc12 = Fr(21, 200), Fr(7071, 5000), 10**12
    nu_ell = carrier * carrier

    def clip_passes(tv):
        x0 = rho * rho - nu_ell * tv * tv
        z0 = ((1 + shift) ** 2) * x0
        upper0 = eta + (1 - eta) * tv * tv + (e - eta) * x0
        if upper0 <= target:
            return True
        need0 = (upper0 - target) / eta + shift * shift * x0
        r_up = Fr(isqrt(int(need0 * (sc12 ** 2))) + 1, sc12)
        d0 = 2 * z0 - 1 - r_up * (2 + tang * tang) / (2 * tang)
        d1 = z0 - r_up / (2 * tang)
        if d0 <= 0 or d1 <= 0:
            return False
        p_clip = [d0 * d0 - 6 * r_up * r_up * z0, Fr(0), 2 * d0 * d1 - 9 * r_up * r_up * z0, -V1.C6_CPLX * r_up * r_up * z0, d1 * d1]
        return V1.positive_on(p_clip, Fr(0), None)

    lo_i, hi_i = 45893283, 47000000
    while lo_i < hi_i:
        mid_i = (lo_i + hi_i + 1) // 2
        if clip_passes(Fr(mid_i, 10**8)):
            lo_i = mid_i
        else:
            hi_i = mid_i - 1
    t_clip = Fr(lo_i, 10**8)

    t1 = t_clip + Fr(1, 10**8)
    x1 = rho * rho - nu_ell * t1 * t1
    z1 = ((1 + shift) ** 2) * x1
    gran = Fr(1, sc12)
    s_fail = None
    for sw in [Fr(1, 10**8)] + [Fr(sn, 1000) for sn in range(1, 8000, 1)]:
        sq_s_up = Fr(isqrt(int(sw * (sc12 ** 2))) + 1, sc12)
        mlo = 6 + 9 * sw + V1.C6_CPLX * sw * (sq_s_up - gran)
        den_lo = Fr(isqrt(int(z1 * mlo * (sc12 ** 2))), sc12) + Fr(isqrt(int((2 + sw) * (sc12 ** 2))), sc12)
        corr_hi = ((z1 * (2 + sw) - 1) ** 2) / (den_lo * den_lo) - shift * shift * x1
        if eta + (1 - eta) * t1 * t1 + (e - eta) * x1 - eta * corr_hi > target:
            s_fail = sw
            break
    assert s_fail is not None

    def try_418f(t_pure_cand, t_kng_cand):
        ds_tmp = {
            "deg7_1403_cap": str(Fr(1000, 1403) / (rho * rho)),
            "deg5_1402_cap": str(Fr(500, 701) / (rho * rho)),
            "d5_418a_cutoff": str(t_418a),
            "d5_418e_parseval": str(t_pars),
            "d5_418e_sixth_moment": str(t_clip),
            "d5_418e_sixth_tang": str(tang),
            "d5_418e_sixth_fail_s": str(s_fail),
            "d5_418e_lean_mass": str(t_mass),
            "d5_418f_spectral_24_pure": str(t_pure_cand),
            "d5_418f_spectral_24_kng": str(t_kng_cand),
        }
        try:
            V1.verify_downstream(ds_tmp, rho, pi_lo, pi_hi)
            return True, ds_tmp
        except Exception:
            return False, None

    lo_p, hi_p = 45702, 47000
    while lo_p < hi_p:
        mid_p = (lo_p + hi_p + 1) // 2
        ok, _ = try_418f(Fr(mid_p, 100000), Fr(45702, 100000))
        if ok:
            lo_p = mid_p
        else:
            hi_p = mid_p - 1

    lo_k, hi_k = lo_p, 47000
    while lo_k < hi_k:
        mid_k = (lo_k + hi_k + 1) // 2
        ok, _ = try_418f(Fr(lo_p, 100000), Fr(mid_k, 100000))
        if ok:
            lo_k = mid_k
        else:
            hi_k = mid_k - 1

    ok_final, ds_final = try_418f(Fr(lo_p, 100000), Fr(lo_k, 100000))
    assert ok_final
    return ds_final


def main():
    t0 = time.monotonic_ns()
    pi_lo, pi_hi = V1.verify_pi_bounds()

    print(f"=== GENERATING `cert_v3_sos_458.json` ({len(SLABS_V3_SOS)} Quartic-eta SOS slabs on V_3(R^n), s in [0, 90]) ===")
    rows = []
    for idx, (slo, shi) in enumerate(SLABS_V3_SOS):
        rdict = build_v3_sos_row(slo, shi)
        tgt_sub = Fr(3989, 5000) if slo >= Fr(1, 10) else Fr(15957, 20000)
        if slo >= Fr(1, 20) and shi <= Fr(2, 5) and Fr(rdict["bound"]) > tgt_sub:
            for pad_alt, nlob_alt in ((2.5e-7, 19), (6.0e-7, 11)):
                ralt = build_v3_sos_row(slo, shi, pad=pad_alt, n_lob=nlob_alt)
                if Fr(ralt["bound"]) < Fr(rdict["bound"]):
                    rdict = ralt
        rows.append(rdict)
        print(f"[SOS {idx:2d}/{len(SLABS_V3_SOS)}] s in [{str(slo):>5s}, {str(shi):>5s}] -> bound = {float(Fr(rdict['bound'])):.8f}  (Sturm + Bern + 8-var OK)", flush=True)

    max_global = max(Fr(r["bound"]) for r in rows)
    max_005 = max(Fr(r["bound"]) for r in rows if Fr(r["s_lo"]) >= Fr(1, 20))
    max_006 = max(Fr(r["bound"]) for r in rows if Fr(r["s_lo"]) >= Fr(3, 50))
    max_010 = max(Fr(r["bound"]) for r in rows if Fr(r["s_lo"]) >= Fr(1, 10))
    print(f"Max global = {float(max_global):.8f}, max [>=1/20] = {float(max_005):.8f}, max [>=3/50] = {float(max_006):.8f}, max [>=1/10] = {float(max_010):.8f}")

    claim_real = Fr(399, 500)
    claim_cplx = Fr(554, 625)
    if max_005 <= Fr(15957, 20000):
        sharp_real_005 = Fr(15957, 20000)
    elif max_005 <= Fr(39893, 50000):
        sharp_real_005 = Fr(39893, 50000)
    else:
        sharp_real_005 = Fr(79787, 100000)
    sharp_cplx_005 = Fr(4431, 5000) if (pi_hi ** 2) * (sharp_real_005 ** 2) < 8 * (Fr(4431, 5000) ** 2) else Fr(44311, 50000)
    sharp_real_006 = Fr(15957, 20000) if max_006 <= Fr(15957, 20000) else (Fr(19946, 25000) if max_006 <= Fr(19946, 25000) else Fr(39893, 50000))
    ds_dict = compute_downstream_dict(claim_cplx, pi_lo, pi_hi)
    print("Downstream cutoffs at rho_0 = 554/625:", json.dumps(ds_dict, indent=2))

    cert = {
        "kind": "v3_quartic_sos",
        "claim_real": str(claim_real),
        "sharp_hi_s": "1/20",
        "sharp_hi_claim_real": str(sharp_real_005),
        "sharp_hi_s_006": "3/50",
        "sharp_hi_claim_real_006": str(sharp_real_006),
        "sharp_hi_s_010": "1/10",
        "sharp_hi_claim_real_010": "3989/5000",
        "claim_complex": str(claim_cplx),
        "sharp_hi_chi": "1/30",
        "sharp_hi_claim_complex": str(sharp_cplx_005),
        "v1v2": {
            "m0_bound": "1/20",
            "k4_thresh": "3/10000",
            "i_over_k_floor": "13/100",
            "gap_coeff": "1/600",
        },
        "downstream": ds_dict,
        "rows": rows,
    }
    p_out = HERE / "cert_v3_sos_458.json"
    p_out.write_text(json.dumps(cert, separators=(",", ":")) + "\n", encoding="utf-8")
    sz = p_out.stat().st_size
    print(f"Wrote {p_out} ({sz:,} bytes < 300,000 bytes)")
    assert sz < 300_000

    V1.verify_certificate_dict(cert, quiet=False)
    VB.verify_certificate_dict_bernstein(cert, quiet=False)
    dt_s = (time.monotonic_ns() - t0) / 1e9
    print(f"\nGENERATED & DUAL-VERIFIED `cert_v3_sos_458.json` END-TO-END IN {dt_s:.1f} s!")


if __name__ == "__main__":
    main()
