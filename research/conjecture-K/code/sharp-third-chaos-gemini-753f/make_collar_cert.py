#!/usr/bin/env python3
"""Standalone generator for `cert_v3_collar.json`:
Generates contiguous Cubic-Bubble-phi_1 Quartic-eta SOS slabs across s in [1/2000, 1/20]
(strictly overlapping KCS458's (0, 1/1475] on [1/2000, 1/1475] and meeting KQS458's [1/20, 90] at 1/20),
proving E|F| < sqrt(2/pi) ||F||_2 unconditionally across ALL of V_3(R^n) (and E|q| < (sqrt(pi)/2)||q||_2 on H_{2,1}(C^n)).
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
import verify_collar as VC
import verify_collar_bernstein as VCB

SQ2 = np.sqrt(2.0)

R_KNOTS_V3 = (
    [Fr(k, 20) for k in range(0, 16)]
    + [Fr(16 + 2 * k, 20) for k in range(0, 8)]
    + [Fr(17 + 2 * k, 10) for k in range(0, 6)]
    + [Fr(30, 10), Fr(34, 10), Fr(39, 10), Fr(45, 10), Fr(52, 10), Fr(60, 10),
       Fr(70, 10), Fr(82, 10), Fr(96, 10), Fr(115, 10), Fr(140, 10)]
)

COLLAR_SLABS = [
    (Fr(1, 2000), Fr(1, 1200)),
    (Fr(1, 1200), Fr(1, 700)),
    (Fr(1, 700), Fr(1, 350)),
    (Fr(1, 350), Fr(1, 150)),
    (Fr(1, 150), Fr(1, 50)),
    (Fr(1, 50), Fr(1, 20)),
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
        settings.tol_gap_abs = 1e-12
        settings.tol_gap_rel = 1e-12
        settings.tol_feas = 1e-12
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


def s32_hi_fr(s_fr, S_SIG=10**12):
    if s_fr == 0:
        return Fr(0)
    n3, d3 = s_fr.numerator ** 3, s_fr.denominator ** 3
    num_scaled = (n3 * (S_SIG ** 2) + d3 - 1) // d3
    sq = isqrt(num_scaled - 1) + 1 if num_scaled > 0 else 0
    return Fr(sq, S_SIG)


def sqrt_ub_fr(q_fr, prec=10**10):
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


def build_collar_row(s_lo_fr, s_hi_fr, pad=4.0e-9, kden=10**11, n_lob=17):
    knots_fr = R_KNOTS_V3
    knots = np.array([float(x) for x in knots_fr])
    K = len(knots) - 1

    sig_lo_fr, sig_hi_fr = s32_hi_fr(s_lo_fr), s32_hi_fr(s_hi_fr)
    sqrt_m_ub_fr = sqrt_ub_fr(s_hi_fr / Fr(36), prec=10**10)
    s_mid_fr = (s_lo_fr + s_hi_fr) / 2
    r_anch_fr = Fr(isqrt((s_mid_fr.numerator * (10**16)) // s_mid_fr.denominator), 10**8)
    if r_anch_fr * r_anch_fr < s_lo_fr:
        r_anch_fr = sqrt_ub_fr(s_lo_fr, prec=10**8)
    assert s_lo_fr <= r_anch_fr * r_anch_fr <= s_hi_fr
    x_lo_fr = Fr(0)

    lob_nodes = 0.5 * (1.0 - np.cos(np.pi * np.arange(n_lob) / float(n_lob - 1)))
    int_pts, r_all = [], []
    for k in range(K):
        pts = knots[k] + (knots[k + 1] - knots[k]) * lob_nodes
        int_pts.append(list(range(len(r_all), len(r_all) + len(pts))))
        r_all.extend(pts)
    tail_pts = np.concatenate([np.linspace(14.0, 50.0, 32), 14.0 * np.geomspace(3.7, 2500.0, 36)])
    tail_idxs = list(range(len(r_all), len(r_all) + len(tail_pts)))
    r_all.extend(tail_pts)
    r_all = np.array(r_all)
    Phi, G = build_hat_basis_r(knots, r_all)
    G_R = build_hat_basis_r(knots, np.array([knots[K]]))[1][:, 0]

    Phi_b2 = np.zeros((K, len(r_all)))
    G_b2 = np.zeros((K, len(r_all)))
    Phi_b3 = np.zeros((K, len(r_all)))
    G_b3 = np.zeros((K, len(r_all)))
    for k in range(K):
        a, b = knots[k], knots[k + 1]
        h = b - a
        w = np.clip((r_all - a) / h, 0.0, 1.0)
        inside = (r_all >= a) & (r_all <= b)
        Phi_b2[k] = np.where(inside, w * (1.0 - w), 0.0)
        G_b2[k] = h * (0.5 * w**2 - (1.0 / 3.0) * w**3)
        Phi_b3[k] = np.where(inside, w * (1.0 - w) * (2.0 * w - 1.0), 0.0)
        G_b3[k] = -0.5 * h * (w**2) * ((1.0 - w) ** 2)

    cb = ConicBuilder()
    t_obj = cb.var()
    lam0, lam1, lam2, lam3 = cb.var(), cb.var(), cb.var(), cb.var()
    cb.add_nonneg(-1.0e-10 * 1e5, [(lam3, 1.0)])
    m00, m01, m11 = cb.var(), cb.var(), cb.var()
    mu00, mu01, mu11 = cb.var(), cb.var(), cb.var()
    cb.add_psd(2, [(-pad, [(mu00, 1.0)]), (0.0, [(mu01, 1.0)]), (-pad, [(mu11, 1.0)])])
    gam_vt, gam_ve = cb.var(), cb.var()

    lam_nu2 = cb.var()
    cb.add_nonneg(-1.0e-8, [(lam_nu2, 1.0)])
    lam_e3_pos, lam_e3_neg, lam_e4, delta_m11 = cb.var(), cb.var(), cb.var(), cb.var()
    cb.add_nonneg(0.0, [(lam_e3_pos, 1.0)])
    cb.add_nonneg(0.0, [(lam_e3_neg, 1.0)])
    cb.add_nonneg(-1.0e-8, [(lam_e4, 1.0)])
    cb.add_nonneg(0.0, [(delta_m11, 1.0)])
    lam_e3_expr = [(lam_e3_pos, 1.0), (lam_e3_neg, -1.0)]
    cb.add_psd(2, [(-1.0e-9, [(lam_e4, 1.0)]), (0.0, sc_terms(lam_e3_expr, 0.5)), (-1.0e-9, [(delta_m11, 1.0)])])
    cb.add_psd(2, [(-pad, [(m00, 1.0)]), (0.0, [(m01, 1.0)]), (-pad, [(m11, 1.0), (delta_m11, -1.0)])])

    c_br1 = cb.var(K + 1)
    c_br1_b2 = cb.var(K)
    c_br1_b3 = cb.var(K)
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
    q03_p = [cb.var(4) for _ in range(K)]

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
            q03_h = [(q03_p[k][m], w1 ** m) for m in range(4)]

            cb.add_psd(3, [
                (-0.5 * pad, [(mu00, 1.0)]), (0.0, [(mu01, 1.0)]), (-0.5 * pad, [(mu11, 1.0)] + lin(xi_we_kn) + sc_terms(h9_t, +1.0)),
                (0.0, sc_terms(L_sig + sc_terms(lin(lB_kn), -1.0), sc)),
                (0.0, sc_terms(L_nu0 + sc_terms(lin(lnu0_kn), -1.0) + sc_terms(lin(lnu_op_kn), -1.0), sc)),
                (-pad, tau3_h),
            ])
            cb.add_psd(2, [(0.0, [(lam_nu2, 1.0)]), (0.0, sc_terms(lin(lnu0_kn), 0.5)), (-pad, nu0_h)])
            cb.add_psd(2, [(0.0, lin(alpha_kn)), (0.0, sc_terms(lin(lnu_op_kn), 0.5)), (-pad, opc_h)])
            cb.add_psd(2, [(0.0, lin(alpha1_kn)), (0.0, sc_terms(L_nu1, 0.5)), (-pad, c1_h)])

            br1_const = (
                [(c_br1[j], +3.0 * Phi[j, idx_r] - 3.0 * rv * G[j, idx_r]) for j in range(K + 1)]
                + [(c_br1_b2[j], +3.0 * Phi_b2[j, idx_r] - 3.0 * rv * G_b2[j, idx_r]) for j in range(K)]
                + [(c_br1_b3[j], +3.0 * Phi_b3[j, idx_r] - 3.0 * rv * G_b3[j, idx_r]) for j in range(K)]
            )
            br1_tm1 = (
                [(c_br1[j], +3.0 * Phi[j, idx_r]) for j in range(K + 1)]
                + [(c_br1_b2[k], +3.0 * Phi_b2[k, idx_r]), (c_br1_b3[k], +3.0 * Phi_b3[k, idx_r])]
            )

            p_const = (
                [(lam0, 1.0), (lam1, Vv), (lam2, 1e-2 * V2v), (lam3, 1e-5 * V3v)]
                + sc_terms(nu0_h, -1.0) + sc_terms(opc_h, -1.0) + sc_terms(c1_h, -1.0) + sc_terms(tau3_h, -1.0)
                + sc_terms(lin(Ae_kn), -1.0) + sc_terms(lin(t2_kn), -1.0) + sc_terms(lin(alpha_kn), -3.0 * sqrt_m_fl)
                + sc_terms(lin(xi_we_kn), -4.0 * sqrt_m_fl)
                + sc_terms(lin(st_kn), -1.0) + sc_terms(lin(se_kn), -1.0) + sc_terms(lin(ste_kn), -1.0)
                + br1_const
            )
            p_tm1 = (
                [(gam_vt, +Vv)] + sc_terms(tau3_h, -1.0) + sc_terms(c1_h, -1.0) + sc_terms(lin(t2_kn), -2.0) + sc_terms(lin(alpha_kn), -3.0 * sqrt_m_fl)
                + sc_terms(lin(st_kn), -1.0) + sc_terms(lin(ste_kn), -1.0)
                + br1_tm1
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
        c_1 += [(c_br1_b2[j], -3.0 * rv * G_b2[j, idx_r]) for j in range(K)]
        c_tau = [(m00, -2.0), (m01, -2.0), (gam_vt, Vv), (c_br1[K], 3.0)] + [(col, -val) for col, val in xt_here]
        c_eta = [(m01, -2.0), (m11, -2.0), (delta_m11, 2.0), (gam_ve, Vv)] + [(col, -val) for col, val in xe_here]
        c_tau2 = [(m00, 1.0)]; c_te = [(m01, 2.0), (xte_tail, -1.0)]; c_eta2 = [(m11, 1.0), (delta_m11, -1.0)]
        S_fac = (1.0 + 0.05 * Vv) ** 1.5
        cb.add_psd(3, [
            (-rv / (S_fac * S_fac) - 1.5 * pad, sc_terms(c_1, 1.0 / (S_fac * S_fac))),
            (0.0, sc_terms(c_tau, 0.5 / S_fac)), (-pad, c_tau2),
            (0.0, sc_terms(c_eta, 0.5 / S_fac)), (0.0, sc_terms(c_te, 0.5)), (-pad, c_eta2),
        ])

    xs_samp = np.linspace(0.0, 1.0, 80)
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
    phi1_b2_i = [q_int(x_sol[c_br1_b2[j]]) for j in range(K)]
    phi1_b3_i = [q_int(x_sol[c_br1_b3[j]]) for j in range(K)]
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
    q03_i = [[q_int(x_sol[q03_p[k][m]]) for m in range(4)] for k in range(K)]

    xt0_q = max(Fr(0), Fr(int(round(float(x_sol[xt_tail0]) * 10**13)), 10**13))
    xt2_q = max(Fr(0), Fr(int(round(float(1e-3 * x_sol[xt_tail2]) * 10**15)), 10**15))
    xe0_q = max(Fr(0), Fr(int(round(float(x_sol[xe_tail0]) * 10**13)), 10**13))
    xe2_q = max(Fr(0), Fr(int(round(float(1e-3 * x_sol[xe_tail2]) * 10**15)), 10**15))
    xte_tail_q = max(Fr(0), Fr(int(round(float(x_sol[xte_tail]) * 10**13)), 10**13))

    lam0_q = Fr(q_int(x_sol[lam0] + 1.0e-8), kden)
    lam1_q = Fr(q_int(x_sol[lam1]), kden)
    lam2_q = Fr(int(round(float(1e-2 * x_sol[lam2]) * 10**13)), 10**13)
    lam3_q = max(Fr(1, 10**14), Fr(int(round(float(1e-5 * x_sol[lam3]) * 10**14)), 10**14))
    m00_q, m01_q, m11_q = Fr(q_int(x_sol[m00]), kden), Fr(q_int(x_sol[m01]), kden), Fr(q_int(x_sol[m11]), kden)
    mu00_q, mu01_q, mu11_q = Fr(q_int(x_sol[mu00]), kden), Fr(q_int(x_sol[mu01]), kden), Fr(q_int(x_sol[mu11]), kden)
    gvt_q, gve_q = Fr(q_int(x_sol[gam_vt]), kden), Fr(q_int(x_sol[gam_ve]), kden)

    lam_nu2_q = max(Fr(1, kden), Fr(q_int(x_sol[lam_nu2]), kden))
    lam_e4_q = max(Fr(1, kden), Fr(q_int(x_sol[lam_e4]), kden))
    lam_e3_q = Fr(q_int(x_sol[lam_e3_pos] - x_sol[lam_e3_neg]), kden)
    dm11_exact = (lam_e3_q * lam_e3_q) / (4 * lam_e4_q)
    delta_m11_q = Fr((dm11_exact.numerator * kden + dm11_exact.denominator - 1) // dm11_exact.denominator, kden)
    if m11_q - delta_m11_q <= Fr(1, 10**8):
        m11_q = delta_m11_q + Fr(1, 10**7)
    while m00_q * (m11_q - delta_m11_q) - m01_q * m01_q <= 0:
        m00_q += Fr(1, 10**7)
    while mu00_q <= 0 or mu11_q <= 0 or mu00_q * mu11_q - mu01_q * mu01_q <= 0:
        mu00_q += Fr(1, 10**8); mu11_q += Fr(1, 10**8)

    phi1_q = [Fr(x, kden) for x in phi1_i]
    phi1_b2_q = [Fr(x, kden) for x in phi1_b2_i]
    phi1_b3_q = [Fr(x, kden) for x in phi1_b3_i]
    phi2_q, phi3_q, phi8_q = ([Fr(x, kden) for x in arr] for arr in (phi2_i, phi3_i, phi8_i))
    psi4_q, psi7_q, psi9_q = ([Fr(x, kden) for x in arr] for arr in (psi4_i, psi7_i, psi9_i))
    lB_q, Ae_q = [Fr(x, kden) for x in lB_i], [Fr(x, kden) for x in Ae_i]
    lnu0_q, lnu_op_q, alpha_q, alpha1_q = ([Fr(x, kden) for x in arr] for arr in (lnu0_i, lnu_op_i, alpha_i, alpha1_i))

    h4_0 = -sum(Fr(1, 2) * (psi4_q[j] + psi4_q[j + 1]) * (knots_fr[j + 1] - knots_fr[j]) for j in range(K))
    h7_0 = -sum(Fr(1, 2) * (psi7_q[j] + psi7_q[j + 1]) * (knots_fr[j + 1] - knots_fr[j]) for j in range(K))
    h9_0 = -sum(Fr(1, 2) * (psi9_q[j] + psi9_q[j + 1]) * (knots_fr[j + 1] - knots_fr[j]) for j in range(K))
    rv_p = [Fr(0), Fr(1)]
    op_fac = VC.OP_COEFF_V3 * sqrt_m_ub_fr
    we_fac = VC.WE_OP_COEFF_V3 * sqrt_m_ub_fr

    # Pass 1: Polish sub-cones
    G2_v, G3_v, G8_v = Fr(0), Fr(0), Fr(0)
    H4_v, H7_v, H9_v = h4_0, h7_0, h9_0
    for k in range(K):
        a_lo, b_hi = knots_fr[k], knots_fr[k + 1]
        lin_p = lambda arr, k=k, a_lo=a_lo, b_hi=b_hi: VC.ptrim([arr[k] - ((arr[k + 1] - arr[k]) / (b_hi - a_lo)) * a_lo, (arr[k + 1] - arr[k]) / (b_hi - a_lo)])
        p2, p3, p8 = lin_p(phi2_q), lin_p(phi3_q), lin_p(phi8_q)
        ps4, ps7, ps9 = lin_p(psi4_q), lin_p(psi7_q), lin_p(psi9_q)
        g2, g3, g8 = VC.pprim(p2, a_lo, G2_v), VC.pprim(p3, a_lo, G3_v), VC.pprim(p8, a_lo, G8_v)
        h4, h7, h9 = VC.pprim(ps4, a_lo, H4_v), VC.pprim(ps7, a_lo, H7_v), VC.pprim(ps9, a_lo, H9_v)
        lb_p, ae_p = lin_p(lB_q), lin_p(Ae_q)
        lnu0_p, lnu_op_p, alpha_p, alpha1_p = lin_p(lnu0_q), lin_p(lnu_op_q), lin_p(alpha_q), lin_p(alpha1_q)
        p_w1 = VC.pscale([-a_lo, Fr(1)], Fr(1) / (b_hi - a_lo))

        def w1_eval_int(arr_int):
            acc, pw = [], [Fr(1)]
            for ci in arr_int:
                acc = VC.padd(acc, VC.pscale(pw, Fr(ci, kden)))
                pw = VC.pmul(pw, p_w1)
            return acc

        while True:
            t2_loc = [Fr(t2_i[k], kden), Fr(t2_i[k + 1], kden)]
            sl_t2 = (t2_loc[1] - t2_loc[0]) / (b_hi - a_lo)
            t2_p = VC.ptrim([t2_loc[0] - sl_t2 * a_lo, sl_t2])
            if VC.positive_on(VC.psub(VC.pmul(ae_p, t2_p), VC.pscale(VC.pmul(lb_p, lb_p), Fr(3, 2))), a_lo, b_hi):
                break
            t2_i[k] += max(1, kden // 10**8)
            t2_i[k + 1] += max(1, kden // 10**8)

        while True:
            nu0_p = w1_eval_int(nu0_sq_i[k])
            if VC.positive_on(VC.psub(VC.pscale(nu0_p, 4 * lam_nu2_q), VC.pmul(lnu0_p, lnu0_p)), a_lo, b_hi):
                break
            rs_g = np.linspace(float(a_lo), float(b_hi), 250)
            req = float(np.max(poly_eval_np(VC.pmul(lnu0_p, lnu0_p), rs_g) / (4.0 * float(lam_nu2_q)) - poly_eval_np(nu0_p, rs_g)))
            nu0_sq_i[k][0] += max(2, int(np.ceil((max(0.0, req) + 5e-9) * kden)))

        while True:
            opc_p = w1_eval_int(op_c_i[k])
            if VC.positive_on(VC.psub(VC.pscale(VC.pmul(alpha_p, opc_p), Fr(4)), VC.pmul(lnu_op_p, lnu_op_p)), a_lo, b_hi):
                break
            rs_g = np.linspace(float(a_lo), float(b_hi), 250)
            req = float(np.max(poly_eval_np(VC.pmul(lnu_op_p, lnu_op_p), rs_g) / np.maximum(1e-14, 4.0 * poly_eval_np(alpha_p, rs_g)) - poly_eval_np(opc_p, rs_g)))
            op_c_i[k][0] += max(2, int(np.ceil((max(0.0, req) + 5e-9) * kden)))

        Lnu1 = VC.padd(VC.pscale(g8, Fr(4)), VC.pscale(ps9, Fr(2)))
        while True:
            c1_p = w1_eval_int(c1_nu1_i[k])
            if VC.positive_on(VC.psub(VC.pscale(VC.pmul(alpha1_p, c1_p), Fr(4)), VC.pmul(Lnu1, Lnu1)), a_lo, b_hi):
                break
            rs_g = np.linspace(float(a_lo), float(b_hi), 250)
            req = float(np.max(poly_eval_np(VC.pmul(Lnu1, Lnu1), rs_g) / np.maximum(1e-14, 4.0 * poly_eval_np(alpha1_p, rs_g)) - poly_eval_np(c1_p, rs_g)))
            c1_nu1_i[k][0] += max(2, int(np.ceil((max(0.0, req) + 5e-9) * kden)))

        while True:
            xi_loc = [Fr(xi_we_i[k], kden), Fr(xi_we_i[k + 1], kden)]
            sl_xi = (xi_loc[1] - xi_loc[0]) / (b_hi - a_lo)
            xi_we_p = VC.ptrim([xi_loc[0] - sl_xi * a_lo, sl_xi])
            mu11_tilde = VC.padd(VC.padd([mu11_q], xi_we_p), h9)
            Dw_p = VC.psub(VC.pscale(mu11_tilde, mu00_q), [mu01_q * mu01_q])
            if VC.positive_on(Dw_p, a_lo, b_hi):
                break
            xi_we_i[k] += max(2, kden // 10**8)
            xi_we_i[k + 1] += max(2, kden // 10**8)

        Lsig, Lnu0 = VC.pscale(VC.padd(g2, ps4), Fr(2)), VC.pscale(VC.padd(g3, ps7), Fr(2))
        Lnu_rem = VC.psub(VC.psub(Lnu0, lnu0_p), lnu_op_p)
        lA_p = VC.psub(Lsig, lb_p)
        q_form = VC.padd(
            VC.psub(VC.pmul(mu11_tilde, VC.pmul(lA_p, lA_p)), VC.pscale(VC.pmul(lA_p, Lnu_rem), 2 * mu01_q)),
            VC.pscale(VC.pmul(Lnu_rem, Lnu_rem), mu00_q),
        )
        while True:
            T3_p = w1_eval_int(tau3_i[k])
            D_gram = VC.psub(VC.pmul(Dw_p, T3_p), VC.pscale(q_form, VC.GRAM_COEFF_V3))
            if VC.positive_on(D_gram, a_lo, b_hi):
                break
            rs_g = np.linspace(float(a_lo), float(b_hi), 300)
            req = float(np.max(float(VC.GRAM_COEFF_V3) * poly_eval_np(q_form, rs_g) / np.maximum(1e-14, poly_eval_np(Dw_p, rs_g)) - poly_eval_np(T3_p, rs_g)))
            tau3_i[k][0] += max(2, int(np.ceil((max(0.0, req) + 5e-9) * kden)))

        G2_v, G3_v, G8_v = VC.peval(g2, b_hi), VC.peval(g3, b_hi), VC.peval(g8, b_hi)
        H4_v, H7_v, H9_v = VC.peval(h4, b_hi), VC.peval(h7, b_hi), VC.peval(h9, b_hi)

    t2_q = [Fr(x, kden) for x in t2_i]
    xi_we_q = [Fr(x, kden) for x in xi_we_i]
    st_q, se_q, ste_q, see2_q, ste2_q = ([Fr(x, kden) for x in arr] for arr in (st_i, se_i, ste_i, see2_i, ste2_i))
    tau3_q = [[Fr(x, kden) for x in sub] for sub in tau3_i]
    nu0_sq_q = [[Fr(x, kden) for x in sub] for sub in nu0_sq_i]
    op_c_q = [[Fr(x, kden) for x in sub] for sub in op_c_i]
    c1_nu1_q = [[Fr(x, kden) for x in sub] for sub in c1_nu1_i]
    q03_q = [[Fr(x, kden) for x in sub] for sub in q03_i]

    # Pass 2: Polish 4x4 SOS minors and tail
    for _ in range(20):
        m11_eff = m11_q - delta_m11_q
        G1_v, G2_v, G3_v, G8_v = Fr(0), Fr(0), Fr(0), Fr(0)
        H4_v, H7_v, H9_v = h4_0, h7_0, h9_0
        any_fail = False
        b0_max, b2_max, b3_max, bm11_max = Fr(0), Fr(0), Fr(0), Fr(0)

        for k in range(K):
            a_lo, b_hi = knots_fr[k], knots_fr[k + 1]
            lin_p = lambda arr, k=k, a_lo=a_lo, b_hi=b_hi: VC.ptrim([arr[k] - ((arr[k + 1] - arr[k]) / (b_hi - a_lo)) * a_lo, (arr[k + 1] - arr[k]) / (b_hi - a_lo)])
            p1 = VC.build_phi1_poly(phi1_q, phi1_b2_q, phi1_b3_q, k, a_lo, b_hi)
            p2, p3, p8 = lin_p(phi2_q), lin_p(phi3_q), lin_p(phi8_q)
            ps4, ps7, ps9 = lin_p(psi4_q), lin_p(psi7_q), lin_p(psi9_q)
            ae_p, t2_p = lin_p(Ae_q), lin_p(t2_q)
            alpha_p, alpha1_p, xi_we_p = lin_p(alpha_q), lin_p(alpha1_q), lin_p(xi_we_q)
            st_p, se_p, ste_p, see2_p, ste2_p = lin_p(st_q), lin_p(se_q), lin_p(ste_q), lin_p(see2_q), lin_p(ste2_q)
            g1, g2, g3, g8 = VC.pprim(p1, a_lo, G1_v), VC.pprim(p2, a_lo, G2_v), VC.pprim(p3, a_lo, G3_v), VC.pprim(p8, a_lo, G8_v)
            h4, h7, h9 = VC.pprim(ps4, a_lo, H4_v), VC.pprim(ps7, a_lo, H7_v), VC.pprim(ps9, a_lo, H9_v)
            p_w1 = VC.pscale([-a_lo, Fr(1)], Fr(1) / (b_hi - a_lo))

            def w1_q(cfs):
                acc, pw = [], [Fr(1)]
                for c_ in cfs:
                    acc = VC.padd(acc, VC.pscale(pw, c_))
                    pw = VC.pmul(pw, p_w1)
                return acc

            nu0_sq_p, op_c_p, c1_p, T3_p, q03_p = w1_q(nu0_sq_q[k]), w1_q(op_c_q[k]), w1_q(c1_nu1_q[k]), w1_q(tau3_q[k]), w1_q(q03_q[k])

            p_0 = VC.psub(
                VC.padd([lam0_q, Fr(-1), lam1_q, Fr(0), lam2_q, Fr(0), lam3_q], VC.pscale(VC.psub(p1, VC.pmul(rv_p, g1)), Fr(3))),
                VC.padd(
                    VC.padd(VC.padd(nu0_sq_p, op_c_p), VC.padd(c1_p, T3_p)),
                    VC.padd(
                        VC.padd(VC.padd(ae_p, t2_p), VC.padd(VC.pscale(alpha_p, op_fac), VC.pscale(xi_we_p, we_fac))),
                        VC.padd(st_p, VC.padd(se_p, ste_p)),
                    ),
                ),
            )
            p_tm1 = VC.psub(
                VC.padd(
                    VC.padd([Fr(0), Fr(0), gvt_q], VC.pscale(p1, Fr(3))),
                    VC.psub(VC.pscale(VC.psub(p2, VC.pmul(rv_p, g2)), Fr(3)), VC.pscale(h4, Fr(4))),
                ),
                VC.padd(
                    VC.padd(T3_p, c1_p),
                    VC.padd(VC.padd(VC.pscale(t2_p, Fr(2)), VC.pscale(alpha_p, op_fac)), VC.padd(st_p, ste_p)),
                ),
            )
            p_em1 = VC.psub(
                VC.padd(
                    VC.padd([Fr(0), Fr(0), gve_q], VC.pscale(VC.psub(p3, VC.pmul(rv_p, g3)), Fr(3))),
                    VC.psub(VC.pscale(h4, Fr(4)), VC.pscale(h7, Fr(2))),
                ),
                VC.padd(
                    VC.padd(ae_p, VC.padd(VC.pscale(alpha_p, op_fac), VC.pscale(xi_we_p, we_fac))),
                    VC.padd(se_p, ste_p),
                ),
            )
            p_tm1_sq = VC.psub(VC.padd([m00_q], VC.pscale(p2, Fr(3))), t2_p)
            p_tm1_em1 = VC.psub(VC.padd([2 * m01_q], VC.pscale(p3, Fr(3))), VC.padd(VC.pscale(alpha_p, op_fac), ste_p))
            p_em1_sq = VC.psub(
                VC.psub(VC.padd([m11_q], VC.pscale(VC.psub(p8, VC.pmul(rv_p, g8)), Fr(3))), VC.pscale(h9, Fr(2))),
                VC.padd(VC.pscale(alpha1_p, op_fac), VC.padd(see2_p, ste2_p)),
            )
            p_tm1_em1sq = VC.psub(VC.pscale(p8, Fr(3)), ste2_p)
            p_em1_3 = VC.psub([lam_e3_q], VC.padd(VC.pscale(alpha1_p, op_fac), see2_p))

            Q00, Q01, Q02, Q03 = p_0, VC.pscale(p_tm1, Fr(1, 2)), VC.pscale(p_em1, Fr(1, 2)), q03_p
            Q11, Q12, Q13 = p_tm1_sq, VC.pscale(p_tm1_em1, Fr(1, 2)), VC.pscale(p_tm1_em1sq, Fr(1, 2))
            Q22, Q23, Q33 = VC.psub(p_em1_sq, VC.pscale(q03_p, Fr(2))), VC.pscale(p_em1_3, Fr(1, 2)), [lam_e4_q]
            Q_perm = [
                [Q33, Q13, Q23, Q03],
                [Q13, Q11, Q12, Q01],
                [Q23, Q12, Q22, Q02],
                [Q03, Q01, Q02, Q00],
            ]
            M2_s = VC.pdet([r_[:2] for r_ in Q_perm[:2]])
            M3_s = VC.pdet([r_[:3] for r_ in Q_perm[:3]])
            M4_s = VC.pdet(Q_perm)

            if not VC.positive_on(M2_s, a_lo, b_hi):
                m00_q += Fr(2, 10**8)
                any_fail = True
            elif not VC.positive_on(M3_s, a_lo, b_hi):
                any_fail = True
                rs_g = np.linspace(float(a_lo), float(b_hi), 400)
                def_q22 = float(np.max(-poly_eval_np(M3_s, rs_g) / np.maximum(1e-14, poly_eval_np(M2_s, rs_g))))
                step_q03 = max(2, int(np.ceil((0.5 * max(0.0, def_q22) * 1.15 + 5e-9) * kden)))
                q03_i[k][0] -= step_q03
                q03_q[k][0] = Fr(q03_i[k][0], kden)
            elif not VC.positive_on(M4_s, a_lo, b_hi):
                any_fail = True
                rs_g = np.linspace(float(a_lo), float(b_hi), 800)
                def_p0 = -poly_eval_np(M4_s, rs_g) / np.maximum(1e-14, poly_eval_np(M3_s, rs_g))
                if float(a_lo) >= 2.5:
                    req_l3 = max(0.0, float(np.max(def_p0 / (rs_g ** 6))))
                    b3_max = max(b3_max, Fr(max(1, int(np.ceil((req_l3 * 1.15 + 1e-13) * 10**14))), 10**14))
                elif float(a_lo) >= 1.4:
                    req_l2 = max(0.0, float(np.max(def_p0 / (rs_g ** 4))))
                    b2_max = max(b2_max, Fr(max(1, int(np.ceil((req_l2 * 1.15 + 2e-12) * 10**13))), 10**13))
                else:
                    need = max(0.0, float(np.max(def_p0)))
                    b0_max = max(b0_max, Fr(max(2, int(np.ceil((need * 1.15 + 5e-9) * kden))), kden))

            G1_v, G2_v, G3_v, G8_v = VC.peval(g1, b_hi), VC.peval(g2, b_hi), VC.peval(g3, b_hi), VC.peval(g8, b_hi)
            H4_v, H7_v, H9_v = VC.peval(h4, b_hi), VC.peval(h7, b_hi), VC.peval(h9, b_hi)

        a_tail = knots_fr[K]; rK2 = a_tail * a_tail
        g1_tail = VC.pprim([phi1_q[K]], a_tail, G1_v)
        xt_tail_p = VC.ptrim([xt0_q - xt2_q * rK2, Fr(0), xt2_q])
        xe_tail_p = VC.ptrim([xe0_q - xe2_q * rK2, Fr(0), xe2_q])
        P12_t = [m01_q - Fr(1, 2) * xte_tail_q]
        P11_t = [m00_q]
        P02_t = VC.pscale(VC.psub([-2 * m01_q - 2 * m11_eff, Fr(0), gve_q], xe_tail_p), Fr(1, 2))
        P01_t = VC.pscale(VC.psub([-2 * m00_q - 2 * m01_q + 3 * phi1_q[K], Fr(0), gvt_q], xt_tail_p), Fr(1, 2))
        P00_t = VC.psub([lam0_q + m00_q + 2 * m01_q + m11_eff, Fr(-1), lam1_q - gvt_q - gve_q, Fr(0), lam2_q, Fr(0), lam3_q],
                        VC.pscale(VC.pmul(rv_p, g1_tail), Fr(3)))
        M2_t = VC.psub(VC.pscale(P11_t, m11_eff), VC.pmul(P12_t, P12_t))
        q_off_t = VC.psub(VC.padd(VC.pscale(VC.pmul(P01_t, P01_t), m11_eff), VC.pmul(VC.pmul(P02_t, P02_t), P11_t)),
                          VC.pscale(VC.pmul(P01_t, VC.pmul(P02_t, P12_t)), Fr(2)))
        M3_t = VC.psub(VC.pmul(P00_t, M2_t), q_off_t)
        if not VC.positive_on(M2_t, a_tail, None):
            m00_q += Fr(2, 10**8); bm11_max = max(bm11_max, Fr(2, 10**8)); any_fail = True
        if not VC.positive_on(M3_t, a_tail, None):
            any_fail = True
            rs_g = 14.0 / np.linspace(1.0, 1e-5, 4000)
            def_p00 = poly_eval_np(q_off_t, rs_g) / np.maximum(1e-14, poly_eval_np(M2_t, rs_g)) - poly_eval_np(P00_t, rs_g)
            req_l3 = max(0.0, float(np.max(def_p00 / (rs_g ** 6))))
            b3_max = max(b3_max, Fr(max(1, int(np.ceil((req_l3 * 1.15 + 1e-13) * 10**14))), 10**14))

        if not any_fail:
            break
        m11_q += bm11_max
        lam0_q += b0_max; lam2_q += b2_max; lam3_q += b3_max

    C0 = lam0_q + lam1_q + 3 * lam2_q + 15 * lam3_q
    Cs = lam2_q + 15 * lam3_q + gvt_q / 3
    Cm = 8 * m00_q + 8 * m01_q + 2 * m11_q + 16 * mu00_q + 16 * mu01_q + 4 * mu11_q + 6 * gve_q
    Cu = 6 * m00_q + 24 * mu00_q
    qx = [Fr(36), Fr(0), Fr(54)]; qx2 = VC.pmul(qx, qx); qx3 = VC.pmul(qx2, qx)
    P6x = [Fr(0), Fr(32400), Fr(9720), Fr(14580)]

    le3_pos = lam_e3_q if lam_e3_q > 0 else Fr(0)
    le3_neg = -lam_e3_q if lam_e3_q < 0 else Fr(0)

    xs_fine = np.linspace(0.0, 1.0, 4000)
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

    B_fr = Fr(int(np.ceil((sup_fl + 2.0e-8) * 10**9)), 10**9)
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
                Nx = VC.padd(VC.psub(VC.pscale(qx3, B_fr - C0 - s_ep * Cs), VC.pmul([s_ep * Cm, Fr(0), s_ep * Cu], qx2)),
                             VC.pscale(qx, c_q1_pos - c_q1_neg))
                r_q1 = VC.padd(VC.pscale(P6x, lam3_q * sig_sec),
                               [(lam_nu2_q * (6 + 9 * theta) + theta * 8 * le3_pos) * sig_sec - theta * (4320 * lam3_q + 8 * le3_neg) * sig_tan])
                Rx = VC.padd(VC.pmul(r_q1, qx), [(1 - theta) * 48 * lam_e4_q * s52_sec])
                if not (VC.positive_on(Nx, x_lo_fr, Fr(1)) and VC.positive_on(VC.psub(VC.pmul(Nx, Nx), VC.pmul(VC.pmul(Rx, Rx), qx)), x_lo_fr, Fr(1))):
                    all_ok = False
        if all_ok:
            break
        B_fr += Fr(1, 10**8)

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
        "phi1_b2": phi1_b2_i,
        "phi1_b3": phi1_b3_i,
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
    VC.verify_v3_cubic_sos_row(row_dict)
    VCB.verify_v3_cubic_sos_row_bernstein(row_dict)
    return row_dict


def main():
    t0 = time.monotonic_ns()
    pi_lo, pi_hi = VC.verify_pi_bounds()
    c_target = np.sqrt(2.0 / np.pi)
    print(f"=== GENERATING `cert_v3_collar.json` ({len(COLLAR_SLABS)} Cubic-Bubble-phi1 Quartic-eta SOS slabs on [1/2000, 1/20]) ===")
    rows = []
    for idx, (slo, shi) in enumerate(COLLAR_SLABS):
        rdict = build_collar_row(slo, shi)
        b_fl = float(Fr(rdict["bound"]))
        print(f"  [{idx + 1}/{len(COLLAR_SLABS)}] s in [{str(slo):>6s}, {str(shi):>6s}] -> bound = {b_fl:.10f}  (diff to sqrt(2/pi) = {b_fl - c_target:+.3e}, Sturm + Bern + 8-var OK!)", flush=True)
        rows.append(rdict)

    max_b = max(Fr(r["bound"]) for r in rows)
    # Pick clean rational claim_real >= max_b and < sqrt(2/pi):
    claim_real = Fr(int(np.ceil(float(max_b) * 10**7)), 10**7)
    while (claim_real ** 2) * pi_hi >= 2:
        claim_real = max_b  # exact max_b itself is already rational!
        break
    # Pick clean rational claim_cplx > (pi / (2*sqrt(2))) * claim_real and < sqrt(pi)/2:
    cplx_min_sq = (pi_hi ** 2) * (claim_real ** 2) / 8
    claim_cplx = Fr(isqrt((cplx_min_sq.numerator * 10**16 + cplx_min_sq.denominator - 1) // cplx_min_sq.denominator) + 1, 10**8)
    assert 4 * (claim_cplx ** 2) < pi_lo

    cert = {
        "kind": "v3_cubic_phi1_collar_sos",
        "s_start": "1/2000",
        "s_end": "1/20",
        "collar_claim_real": str(claim_real),
        "collar_claim_complex": str(claim_cplx),
        "rows": rows,
    }
    p_out = HERE / "cert_v3_collar.json"
    p_out.write_text(json.dumps(cert, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"Wrote {p_out} ({p_out.stat().st_size:,} bytes)")

    VC.verify_certificate_dict(cert, quiet=False)
    VCB.verify_certificate_dict_bernstein(cert, quiet=False)
    print(f"\nGENERATED & DUAL-VERIFIED `cert_v3_collar.json` IN {(time.monotonic_ns() - t0)/1e9:.2f} s!")


if __name__ == "__main__":
    main()
