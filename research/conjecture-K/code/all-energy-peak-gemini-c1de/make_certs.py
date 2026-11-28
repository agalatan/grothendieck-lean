#!/usr/bin/env python3
"""Offline candidate generator (N only) for Issue #971 (KAEP, STATUS 7.5.19).

Agent-ID: gemini-c1de. Refs #971, #918, #826, #436, #177.
Run with `/usr/local/bin/python3 make_certs.py` (uses numpy, scipy, cvxpy + CLARABEL).
Floating-point optimization is used ONLY to propose rational Stein duals and adaptive
box partitions. Every accepted dual and every leaf inequality is verified independently
in 100% zero-float, zero-assert Python 3 stdlib Fraction arithmetic by `verify.py`.
"""

from bisect import bisect_left, bisect_right
from fractions import Fraction as F
import hashlib
import json
import math
from math import comb, factorial, isqrt
from pathlib import Path
import sys
import time

import cvxpy as cp
import numpy as np
from scipy.special import erfc

HERE = Path(__file__).resolve().parent
CODE_DIR = HERE.parent
REPO_ROOT = CODE_DIR.parents[2]
CK_DIR = REPO_ROOT / "research/conjecture-K"

# Import exact helpers for generation-time self-verification:
sys.path.insert(0, str(CODE_DIR / "audit-2026-11-15-codex-a7c4/remote_stein_original"))
from exact import add, cut_numerator, positive, scale, shift, tail_positive, test_pieces  # noqa: E402

A_PK = F(699, 1250)
B_PK = F(179, 1250)
P_PK = F(2500, 1891)
RHO_PK = F(5053, 10000)
DEN_PK = 1 + RHO_PK * RHO_PK
C_ISO_PK = F(6, 25)
C6_EXACT = F(4045313, 100000)
S_LO = F(13739535256614, 10**13)
U_BAND_START = F(463, 10000)
U_BAND_END = F(2, 5)

# Score barriers from STATUS 11.49a + 8 refined sub-bands on [0.068, 0.25] (verified in verify.py):
EXTRA_SCORE_SPECS = [
    (F(17, 250), F(2, 25), F(268, 10000)),     # [0.068, 0.080]: gamma <= 0.0268
    (F(11, 125), F(1, 10), F(231, 10000)),     # [0.088, 0.100]: gamma <= 0.0231
    (F(1, 10), F(23, 200), F(213, 10000)),     # [0.100, 0.115]: gamma <= 0.0213
    (F(23, 200), F(13, 100), F(195, 10000)),   # [0.115, 0.130]: gamma <= 0.0195
    (F(13, 100), F(3, 20), F(179, 10000)),     # [0.130, 0.150]: gamma <= 0.0179
    (F(3, 20), F(7, 40), F(163, 10000)),       # [0.150, 0.175]: gamma <= 0.0163
    (F(7, 40), F(41, 200), F(148, 10000)),     # [0.175, 0.205]: gamma <= 0.0148
    (F(41, 200), F(1, 4), F(134, 10000)),      # [0.205, 0.250]: gamma <= 0.0134
]
SCORE_BARRIERS = [
    (F(463, 10000), F(51, 1000), F(32, 1000)),
    (F(51, 1000), F(6, 100), F(307, 10000)),
    (F(6, 100), F(17, 250), F(285, 10000)),
    (F(17, 250), F(2, 25), F(268, 10000)),
    (F(2, 25), F(11, 125), F(245, 10000)),
    *EXTRA_SCORE_SPECS[1:],
    (F(1, 4), None, F(133, 10000)),
]

# Certified rational constants verified in verify.py:
SHIFT_DELTA_SLOPE_UNIV = F(13, 250)  # Universal u > 0: ||dh||_2 <= (13/250) sqrt(delta) = 0.052 sqrt(delta)
SHIFT_SPLINE_BANDS = [
    (F(463, 10000), F(17, 250), F(427, 10000)),     # [0.0463, 0.068]: ||dh||_2 <= 0.0427 sqrt(delta)
    (F(17, 250), F(11, 125), F(203, 5000)),         # [0.068, 0.088]:  ||dh||_2 <= 0.0406 sqrt(delta)
    (F(11, 125), F(11, 100), F(389, 10000)),        # [0.088, 0.110]:  ||dh||_2 <= 0.0389 sqrt(delta)
    (F(11, 100), F(13, 100), F(373, 10000)),        # [0.110, 0.130]:  ||dh||_2 <= 0.0373 sqrt(delta)
    (F(13, 100), F(31, 200), F(9, 250)),            # [0.130, 0.155]:  ||dh||_2 <= 0.0360 sqrt(delta)
    (F(31, 200), F(1, 5), F(173, 5000)),            # [0.155, 0.200]:  ||dh||_2 <= 0.0346 sqrt(delta)
    (F(1, 5), F(2, 5), F(13, 400)),                 # [0.200, 0.400]:  ||dh||_2 <= 0.0325 sqrt(delta)
]
C12_LIN_CAP = F(167, 1000)       # ||c_1/2||_2 <= (167/1000) sqrt(u) (STATUS 7.5.18 Thm 1)
C35_LIN_CAP = F(139, 1000)       # ||c_3/5||_2 <= (139/1000) sqrt(u) (STATUS 11.30: sqrt(19321/10^6) = 139/1000)
ERR_LIN_CAP = F(7, 2000)         # ||e||_2 <= (7/2000) sqrt(u) (STATUS 7.1.6 & 7.5.18 Thm 1)

# Multi-slope Fenchel-Young (k, lambda) candidates (verified in verify.py):
DH_FY_SLOPES = [
    (F(7, 1000), F(3, 25)),      # k = 0.007, lam = 0.120 (KBUC pair)
    (F(11, 500), F(13, 200)),    # k = 0.022, lam = 0.065
    (F(1, 25), F(1, 20)),        # k = 0.040, lam = 0.050
    (F(7, 100), F(1, 50)),       # k = 0.070, lam = 0.020
]
C12_FY_SLOPES = [
    (F(-3, 100), F(2, 5)),       # k = -0.030, lam = 0.400 (KBUC pair)
    (F(1, 50), F(1, 4)),         # k = +0.020, lam = 0.250
    (F(7, 250), F(11, 50)),      # k = +0.028, lam = 0.220
    (F(4, 125), F(21, 100)),     # k = +0.032, lam = 0.210
    (F(1, 25), F(9, 50)),        # k = +0.040, lam = 0.180
    (F(11, 200), F(7, 50)),      # k = +0.055, lam = 0.140
    (F(13, 200), F(1, 10)),      # k = +0.065, lam = 0.100
]
C35_FY_SLOPES = [
    (F(53, 500), F(11, 50)),     # k = +0.106, lam = 0.220 (18 * 0.147^2 <= 9 * 0.220^2)
    (F(57, 500), F(1, 5)),       # k = +0.114, lam = 0.200 (18 * 0.139^2 <= 9 * 0.200^2)
]

THETAS = [F(0), F(1, 10), F(1, 5), F(3, 10), F(2, 5), F(1, 2), F(3, 5), F(7, 10), F(4, 5), F(9, 10), F(19, 20)]
MULTIPLIERS = [
    F(-3, 20), F(-1, 8), F(-1, 10), F(-2, 25), F(-3, 50), F(-1, 25), F(-1, 50), F(-1, 100),
    F(0), F(1, 100), F(1, 50), F(1, 25), F(3, 50), F(2, 25), F(1, 10), F(1, 8), F(3, 20), F(1, 5),
]


def parse_hex(s: str) -> F:
    t = s.strip()
    sign = -1 if t.startswith("-") else 1
    if t[0] in "+-":
        t = t[1:]
    if t.startswith(("0x", "0X")):
        mant_str, exp_str = t[2:].lower().split("p", 1)
        exp = int(exp_str, 10)
        ip, fp = mant_str.split(".", 1) if "." in mant_str else (mant_str, "")
        mant = int(ip + fp, 16)
        if mant == 0:
            return F(0)
        sh = exp - 4 * len(fp)
        val = F(mant << sh, 1) if sh >= 0 else F(mant, 1 << (-sh))
        return -val if sign < 0 else val
    return F(s)


def rat_sqrt_lo(q: F, scale: int = 10**11) -> F:
    q = F(q)
    if q == 0:
        return F(0)
    return F(isqrt((q.numerator * scale * scale) // q.denominator), scale)


def rat_sqrt_hi(q: F, scale: int = 10**11) -> F:
    q = F(q)
    if q == 0:
        return F(0)
    q_int, rem = divmod(q.numerator * scale * scale, q.denominator)
    r = isqrt(q_int)
    if r * r < q_int or rem > 0:
        r += 1
    return F(r, scale)


def exp_neg_hi(x: F, cnt: int = 120) -> F:
    tot = F(1)
    term = F(1)
    for k in range(1, cnt):
        term = term * x / k
        tot += term
    return F(1) / tot


def exp_neg_lo(x: F, cnt: int = 120) -> F:
    tot = F(1)
    term = F(1)
    for k in range(1, cnt):
        term = term * x / k
        tot += term
    first = term * x / cnt
    hi_pos = tot + first / (1 - x / F(cnt + 1))
    return F(1) / hi_pos


# ============================================================================
# 1. Exact Fenchel-Young Dual Constants from cert_kernels.json
# ============================================================================
def build_exp_t_grid() -> list[tuple[int, int, int]]:
    S = 10**10
    S2 = S * S
    W_SCALE = 10**16
    out = []
    e_prev_hi = F(1)
    for q in range(1, 1801):
        T_hi = F(q, 100)
        e_cur_lo = exp_neg_lo(T_hi, cnt=120)
        e_cur_hi = exp_neg_hi(T_hi, cnt=120)
        w = e_prev_hi - e_cur_lo
        w_int = (w.numerator * W_SCALE + w.denominator - 1) // w.denominator
        sq_int = isqrt((q * S2 + 99) // 100)
        if sq_int * sq_int * 100 < q * S2:
            sq_int += 1
        out.append((q, sq_int, w_int))
        e_prev_hi = e_cur_hi
    return out


def compute_fy_dual_const(cell_H: list[tuple[F, F, F]], H_tail: F, H_global_max: F, lam: F, t_grid) -> F:
    T_max = F(18)
    S = 10**10
    S2 = S * S
    W_SCALE = 10**16
    lam_num, lam_den = lam.numerator, lam.denominator
    int_cells = []
    for vl, vh, hm in cell_H:
        if hm == 0:
            continue
        h_int = (hm.numerator * S + hm.denominator - 1) // hm.denominator
        r_lo_hi = isqrt((vl.numerator * S2 + vl.denominator - 1) // vl.denominator)
        if r_lo_hi * r_lo_hi * vl.denominator < vl.numerator * S2:
            r_lo_hi += 1
        r_hi_hi = isqrt((vh.numerator * S2 + vh.denominator - 1) // vh.denominator)
        if r_hi_hi * r_hi_hi * vh.denominator < vh.numerator * S2:
            r_hi_hi += 1
        vtx_unit_num = h_int * h_int * lam_den
        vtx_unit_den = 400 * lam_num
        lam_vl_floor = (lam_num * vl.numerator * S2) // (lam_den * vl.denominator)
        lam_vh_floor = (lam_num * vh.numerator * S2) // (lam_den * vh.denominator)
        t_cut_lo_num = 400 * lam_num * lam_num * vl.numerator * S2
        t_cut_lo_den = h_int * h_int * lam_den * lam_den * vl.denominator
        t_cut_hi_num = 400 * lam_num * lam_num * vh.numerator * S2
        t_cut_hi_den = h_int * h_int * lam_den * lam_den * vh.denominator
        int_cells.append((
            h_int, r_lo_hi, r_hi_hi, lam_vl_floor, lam_vh_floor,
            vtx_unit_num, vtx_unit_den, t_cut_lo_num, t_cut_lo_den, t_cut_hi_num, t_cut_hi_den
        ))

    # Exact [25, inf) ray cell (rho >= 5):
    ht_int = (H_tail.numerator * S + H_tail.denominator - 1) // H_tail.denominator
    tail_r_lo = 5 * S
    tail_lam_vl_floor = (25 * lam_num * S2) // lam_den
    tail_vtx_num = ht_int * ht_int * lam_den
    tail_vtx_den = 400 * lam_num
    tail_t_cut_lo_num = 400 * 25 * lam_num * lam_num * S2
    tail_t_cut_lo_den = ht_int * ht_int * lam_den * lam_den

    integral_num = 0
    for q, sq_t_int, w_int in t_grid:
        if q * tail_t_cut_lo_den < tail_t_cut_lo_num:
            best = max(0, (sq_t_int * ht_int * tail_r_lo + S - 1) // S - tail_lam_vl_floor)
        else:
            best = (q * tail_vtx_num + tail_vtx_den - 1) // tail_vtx_den
        for (
            h_int, r_lo_hi, r_hi_hi, lam_vl_floor, lam_vh_floor,
            vtx_unit_num, vtx_unit_den, t_cut_lo_num, t_cut_lo_den, t_cut_hi_num, t_cut_hi_den
        ) in int_cells:
            if q * t_cut_lo_den < t_cut_lo_num:
                val = (sq_t_int * h_int * r_lo_hi + S - 1) // S - lam_vl_floor
            elif q * t_cut_hi_den > t_cut_hi_num:
                val = (sq_t_int * h_int * r_hi_hi + S - 1) // S - lam_vh_floor
            else:
                val = (q * vtx_unit_num + vtx_unit_den - 1) // vtx_unit_den
            if val > best:
                best = val
        integral_num += best * w_int

    main_int_hi = F(integral_num, S2 * W_SCALE)
    e18_hi = exp_neg_hi(T_max, cnt=120)
    tail_T_hi = (H_global_max * H_global_max / (4 * lam)) * F(19) * e18_hi
    return main_int_hi + tail_T_hi


def cell_wedge_diff_exact(nodes: list, i: int, w_pos: F, pos_slot: int, w_neg: F, neg_slot: int) -> F:
    v0 = nodes[i][0]
    v1 = nodes[i + 1][0]
    dv = v1 - v0
    P0 = w_pos * nodes[i][pos_slot][1]
    P1 = w_pos * nodes[i + 1][pos_slot][1]
    N0_lo = nodes[i][neg_slot][0]
    N1_lo = nodes[i + 1][neg_slot][0]
    mono_hi = P0 - w_neg * N1_lo
    if i == 0 or i + 2 >= len(nodes):
        return mono_hi
    vp = nodes[i - 1][0]
    vn = nodes[i + 2][0]
    d1 = dv * max(F(0), nodes[i - 1][neg_slot][1] - N0_lo) / (v0 - vp)
    d2 = dv * max(F(0), N1_lo - nodes[i + 2][neg_slot][1]) / (vn - v1)
    q10 = P0 - w_neg * N0_lo
    q11 = P1 - w_neg * (N0_lo - d1)
    q20 = P0 - w_neg * (N1_lo + d2)
    q21 = P1 - w_neg * N1_lo
    end_max = max(min(q10, q20), min(q11, q21))
    D0 = q10 - q20
    D1 = q21 - q11
    if (D0 > 0 and D1 > 0) or (D0 < 0 and D1 < 0):
        aD0, aD1 = abs(D0), abs(D1)
        end_max = max(end_max, (aD1 * q10 + aD0 * q11) / (aD0 + aD1))
    return min(mono_hi, end_max)


def compute_all_fy_lines(repo_root: Path):
    ck_path = repo_root / "research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/cert_kernels.json"
    ck = json.loads(ck_path.read_text())
    raw_nodes = ck["targets"]["peak"]["nodes"]
    nodes = []
    for nd in raw_nodes:
        v = parse_hex(nd[0])
        j_iv = (parse_hex(nd[1][0]), parse_hex(nd[1][1]))
        a_iv = (parse_hex(nd[2][0]), parse_hex(nd[2][1]))
        b_iv = (parse_hex(nd[3][0]), parse_hex(nd[3][1]))
        nodes.append((v, j_iv, a_iv, b_iv))

    t_grid = build_exp_t_grid()
    j0_lo, j0_hi = nodes[0][1]
    j_end_hi = nodes[-1][1][1]
    kA_end_hi = nodes[-1][2][1]

    dh_lines = []
    for k_sh, lam in DH_FY_SLOPES:
        dh_tail_lo = max(F(0), F(1, 10) * (j0_lo - j_end_hi))
        dh_tail_hi = F(1, 10) * j0_hi
        H_tail = max(abs(dh_tail_lo - k_sh), abs(dh_tail_hi - k_sh))
        H_glob = H_tail
        cells = []
        for i in range(len(nodes) - 1):
            v0, j0, _, _ = nodes[i]
            v1, j1, _, _ = nodes[i + 1]
            lo_i = max(F(0), F(1, 10) * (j0_lo - j0[1]))
            hi_i = F(1, 10) * (j0_hi - j1[0])
            hm = max(abs(lo_i - k_sh), abs(hi_i - k_sh))
            if hm > H_glob:
                H_glob = hm
            cells.append((v0, v1, hm))
        dc = compute_fy_dual_const(cells, H_tail, H_glob, lam, t_grid)
        dc_cap = F((dc.numerator * 10**9 + dc.denominator - 1) // dc.denominator + 2, 10**9)
        dh_lines.append((k_sh, lam, dc_cap))
        print(f"dh FY (k={k_sh}, lam={lam}): dual_const <= {float(dc):.8f} < {float(dc_cap):.8f}")

    c12_lines = []
    for k_sh, lam in C12_FY_SLOPES:
        c12_tail_lo = -kA_end_hi
        c12_tail_hi = F(1, 2) * j_end_hi
        H_tail = max(abs(c12_tail_lo - k_sh), abs(c12_tail_hi - k_sh))
        H_glob = H_tail
        cells = []
        for i in range(len(nodes) - 1):
            v0 = nodes[i][0]
            v1 = nodes[i + 1][0]
            hi_i = cell_wedge_diff_exact(nodes, i, F(1, 2), 1, F(1), 2)
            lo_i = -cell_wedge_diff_exact(nodes, i, F(1), 2, F(1, 2), 1)
            hm = max(abs(lo_i - k_sh), abs(hi_i - k_sh))
            if hm > H_glob:
                H_glob = hm
            cells.append((v0, v1, hm))
        dc = compute_fy_dual_const(cells, H_tail, H_glob, lam, t_grid)
        dc_cap = F((dc.numerator * 10**9 + dc.denominator - 1) // dc.denominator + 2, 10**9)
        c12_lines.append((k_sh, lam, dc_cap))
        print(f"c12 FY (k={k_sh}, lam={lam}): dual_const <= {float(dc):.8f} < {float(dc_cap):.8f}")

    # c35 FY on [0, 9] using STATUS 11.30 (-1/40 < h_{3/5}(v) < 253/1000 => 18 H_glob^2 <= 9 lam^2 kills rho >= 3 on T <= 18):
    c35_lines = []
    for k_sh, lam in C35_FY_SLOPES:
        H_glob = max(abs(F(-1, 40) - k_sh), abs(F(253, 1000) - k_sh))
        if not (18 * H_glob * H_glob <= 9 * lam * lam):
            raise RuntimeError(f"c35 FY {k_sh}, {lam} violates 18 H^2 <= 9 lam^2")
        cells = []
        for i in range(len(nodes) - 1):
            v0 = nodes[i][0]
            if v0 >= F(9):
                break
            v1 = min(nodes[i + 1][0], F(9))
            hi_i = cell_wedge_diff_exact(nodes, i, F(3, 5), 1, F(1), 2)
            lo_i = -cell_wedge_diff_exact(nodes, i, F(1), 2, F(3, 5), 1)
            hm = min(H_glob, max(abs(lo_i - k_sh), abs(hi_i - k_sh)))
            cells.append((v0, v1, hm))
        dc = compute_fy_dual_const(cells, F(0), H_glob, lam, t_grid)
        dc_cap = F((dc.numerator * 10**9 + dc.denominator - 1) // dc.denominator + 2, 10**9)
        c35_lines.append((k_sh, lam, dc_cap))
        print(f"c35 FY (k={k_sh}, lam={lam}): dual_const <= {float(dc):.8f} < {float(dc_cap):.8f}")

    return dh_lines, c12_lines, c35_lines


# ============================================================================
# 1b. Exact Zero-Float Cell Majorants M_cell of m_shift''(x) & 16-Cell Spline Barriers
# ============================================================================
def compute_m2_shift_enclosures_and_splines():
    Q_SCALE = 10**12
    ceil_int = lambda q: (q.numerator * Q_SCALE + q.denominator - 1) // q.denominator
    floor_int = lambda q: (q.numerator * Q_SCALE) // q.denominator

    t_pts = (
        [F(k, 256) for k in range(256)]
        + [F(k, 64) for k in range(64, 256)]
        + [F(k, 16) for k in range(64, 145)]
    )
    u_pts_int, g_hi_int = [], []
    for tm in t_pts:
        p = A_PK + B_PK * tm
        q = A_PK + 3 * B_PK * tm
        D = p * q
        R = B_PK / p + 3 * B_PK / q
        um = tm * p * p
        ehi = exp_neg_hi(tm, cnt=70)
        u_pts_int.append(ceil_int(um))
        g_hi_int.append(ceil_int(ehi * (1 + R) / (D * D)))

    y_cut = F(7, 2)
    Ns = 448
    dy = y_cut / Ns
    ym_sq_lo = [floor_int((m * dy) ** 2) for m in range(Ns)]
    ycut_sq_lo = floor_int(y_cut * y_cut)
    pi_lo = F(3141592653589793, 10**15)

    # Fine 480-subinterval bound on [0, 12/5] (step 1/200 = 20 subintervals per 1/10 spline cell):
    fine480 = []
    for j in range(480):
        xj_lo = F(j, 200)
        xj_hi = F(j + 1, 200)
        wj_lo = floor_int(xj_lo * xj_lo)
        acc = sum(g_hi_int[bisect_right(u_pts_int, wj_lo + y2) - 1] for y2 in ym_sq_lo)
        it = bisect_right(u_pts_int, wj_lo + ycut_sq_lo) - 1
        tm = t_pts[it]
        pm = A_PK + B_PK * tm
        qm = A_PK + 3 * B_PK * tm
        Dm = pm * qm
        Rm = B_PK / pm + 3 * B_PK / qm
        tail = exp_neg_hi(tm, cnt=70) * (1 + Rm) / (2 * y_cut * Dm)
        I_hi = F(acc, Q_SCALE) * dy + tail
        fine480.append(F(4, 5) * xj_hi * I_hi / pi_lo)

    t_pts_ref = (
        [F(k, 4096) for k in range(4096)]
        + [F(k, 1024) for k in range(1024, 4096)]
        + [F(k, 256) for k in range(1024, 2305)]
    )
    u_ref_int, g_ref_int = [], []
    for tm in t_pts_ref:
        p = A_PK + B_PK * tm
        q = A_PK + 3 * B_PK * tm
        D = p * q
        R = B_PK / p + 3 * B_PK / q
        um = tm * p * p
        ehi = exp_neg_hi(tm, cnt=70)
        u_ref_int.append(ceil_int(um))
        g_ref_int.append(ceil_int(ehi * (1 + R) / (D * D)))
    Ns_ref = 7168
    dy_ref = y_cut / Ns_ref
    ym_ref_sq_lo = [floor_int((m * dy_ref) ** 2) for m in range(Ns_ref)]
    for j in range(45, 68):
        sub_max = F(0)
        for s in range(16 * j, 16 * (j + 1)):
            xs_lo, xs_hi = F(s, 3200), F(s + 1, 3200)
            ws_lo = floor_int(xs_lo * xs_lo)
            acc_r = sum(g_ref_int[bisect_right(u_ref_int, ws_lo + y2) - 1] for y2 in ym_ref_sq_lo)
            it_r = bisect_right(u_ref_int, ws_lo + ycut_sq_lo) - 1
            tm_r = t_pts_ref[it_r]
            pm_r, qm_r = A_PK + B_PK * tm_r, A_PK + 3 * B_PK * tm_r
            Dm_r = pm_r * qm_r
            Rm_r = B_PK / pm_r + 3 * B_PK / qm_r
            tail_r = exp_neg_hi(tm_r, cnt=70) * (1 + Rm_r) / (2 * y_cut * Dm_r)
            val_r = F(4, 5) * xs_hi * (F(acc_r, Q_SCALE) * dy_ref + tail_r) / pi_lo
            if val_r > sub_max:
                sub_max = val_r
        fine480[j] = sub_max

    N = 60
    M_cells_q = []
    for c in range(N):
        mc_hi = max(fine480[8 * c : 8 * (c + 1)])
        M_cells_q.append(mc_hi)

    p4 = A_PK + B_PK * F(4)
    q4 = A_PK + 3 * B_PK * F(4)
    R4 = B_PK / p4 + 3 * B_PK / q4
    M_tail_q = F(8, 5) * exp_neg_hi(F(4), cnt=70) * (1 + R4) / (q4 * q4)
    M_univ = max(max(M_cells_q), M_tail_q)
    print(f"m_shift'' universal cap <= {float(M_univ):.6f} (< 27/100={float(F(27,100)):.4f}: {M_univ < F(27,100)})")

    # Solve 60-cell C^1 cubic spline supersolutions on [0, 12/5] (step 1/25, constant on [12/5, inf)) for each band:
    h_q = F(1, 25)
    h_f = 0.04
    M_cells_f = [float(x) for x in M_cells_q]
    splines_out = []
    for u_lo, u_hi, slope_cap in SHIFT_SPLINE_BANDS:
        vals = cp.Variable(N + 1)
        ders = cp.Variable(N + 1)
        K = cp.Variable()
        cons = [vals[0] >= 1e-4, ders[N] == 0, (5.0 / 3.0) * vals[N] >= float(M_tail_q) + 5e-4]
        for i in range(N):
            xl = i * h_f
            xh = (i + 1) * h_f
            v0, v1, d0, d1 = vals[i], vals[i + 1], ders[i], ders[i + 1]
            jump = v1 - v0
            c2 = (3 * jump / h_f - (2 * d0 + d1)) / h_f
            c3 = (d0 + d1 - 2 * jump / h_f) / (h_f * h_f)
            for bp in [v0, v0 + h_f * d0 / 3, v1 - h_f * d1 / 3, v1]:
                cons += [bp >= 1e-4, bp <= K]
            for u_ep in (float(u_lo), float(u_hi)):
                p0, dp0, ddp0, dddp = v0, d0, 2 * c2, 6 * c3
                p1, dp1, ddp1 = v1, d1, 2 * c2 + 6 * c3 * h_f
                f0 = (5 / 3) * p0 + xl * dp0 - (u_ep / 2) * ddp0
                df0 = (8 / 3) * dp0 + xl * ddp0 - (u_ep / 2) * dddp
                f1 = (5 / 3) * p1 + xh * dp1 - (u_ep / 2) * ddp1
                df1 = (8 / 3) * dp1 + xh * ddp1 - (u_ep / 2) * dddp
                for bf in [f0, f0 + h_f * df0 / 3, f1 - h_f * df1 / 3, f1]:
                    cons.append(bf >= M_cells_f[i] + 3e-4)
        prob = cp.Problem(cp.Minimize(K), cons)
        prob.solve(solver="CLARABEL", tol_gap_abs=1e-9, tol_gap_rel=1e-9, tol_feas=1e-9, max_iter=800)
        if K.value is None:
            raise RuntimeError(f"Shift spline LP failed on [{u_lo}, {u_hi}]")
        # Round values and derivatives to integer / 10^8 without altering their differences:
        SCALE_S = 10**8
        v_ints = [int(round(float(x) * SCALE_S)) for x in vals.value]
        d_ints = [int(round(float(x) * SCALE_S)) for x in ders.value]
        d_ints[N] = 0
        # Exact rational Bernstein check & exact supremum K_q = max Bernstein control point:
        K_q = F(v_ints[N], SCALE_S)
        if F(5, 3) * F(v_ints[N], SCALE_S) < M_tail_q or v_ints[0] < 0 or v_ints[N] <= 0:
            raise RuntimeError("Shift spline tail/boundary failed")
        for i in range(N):
            xl_q, xh_q = i * h_q, (i + 1) * h_q
            v0_q, v1_q = F(v_ints[i], SCALE_S), F(v_ints[i + 1], SCALE_S)
            d0_q, d1_q = F(d_ints[i], SCALE_S), F(d_ints[i + 1], SCALE_S)
            jump_q = v1_q - v0_q
            c2_q = (3 * jump_q / h_q - (2 * d0_q + d1_q)) / h_q
            c3_q = (d0_q + d1_q - 2 * jump_q / h_q) / (h_q * h_q)
            bp_q = (v0_q, v0_q + h_q * d0_q / 3, v1_q - h_q * d1_q / 3, v1_q)
            if min(bp_q) < 0:
                raise RuntimeError(f"Shift spline nonnegativity failed on cell {i}")
            if max(bp_q) > K_q:
                K_q = max(bp_q)
            for u_ep in (u_lo, u_hi):
                ddp0_q, dddp_q = 2 * c2_q, 6 * c3_q
                ddp1_q = 2 * c2_q + 6 * c3_q * h_q
                f0_q = F(5, 3) * v0_q + xl_q * d0_q - (u_ep / 2) * ddp0_q
                df0_q = F(8, 3) * d0_q + xl_q * ddp0_q - (u_ep / 2) * dddp_q
                f1_q = F(5, 3) * v1_q + xh_q * d1_q - (u_ep / 2) * ddp1_q
                df1_q = F(8, 3) * d1_q + xh_q * ddp1_q - (u_ep / 2) * dddp_q
                bf_q = (f0_q, f0_q + h_q * df0_q / 3, f1_q - h_q * df1_q / 3, f1_q)
                if min(bf_q) < M_cells_q[i]:
                    raise RuntimeError(f"Shift spline ODE residual failed on cell {i} at u={u_ep}")
        if (K_q * K_q) * F(11, 108) >= slope_cap * slope_cap:
            raise RuntimeError(f"Shift spline K={float(K_q)} exceeds slope_cap={float(slope_cap)} on [{u_lo}, {u_hi}]")
        print(f"Certified 60-cell shift spline on [{u_lo}, {u_hi}]: K={float(K_q):.6f}, slope <= {float(slope_cap):.4f}")
        splines_out.append({
            "lo": f"{u_lo.numerator}/{u_lo.denominator}",
            "hi": f"{u_hi.numerator}/{u_hi.denominator}",
            "slope_cap": f"{slope_cap.numerator}/{slope_cap.denominator}",
            "values_1e8": v_ints,
            "derivs_1e8": d_ints,
        })
    return splines_out


def solve_extra_score_barriers(ck_dir: Path) -> list[dict]:
    """Generate and exact-Bernstein-verify 5 refined 80-cell score barriers on [0.095, 0.25]."""
    sys.path.insert(0, str(CODE_DIR / "uncapped-stein-score-codex-a7c4"))
    import verify as uss_verify

    sources_exact = uss_verify.load_source()
    old_dir = ck_dir / "code/tilted-sector-2026-11-15"

    class SplineF:
        def __init__(self, vals, ders):
            n = len(vals) - 1
            self.n = n
            self.pieces = []
            for i in range(n):
                j = vals[i + 1] - vals[i]
                self.pieces.append((vals[i], ders[i], 3 * n * n * j - n * (2 * ders[i] + ders[i + 1]), n * n * (ders[i] + ders[i + 1] - 2 * n * j)))

        def jet(self, x, mid):
            i = min(int(self.n * mid), self.n - 1)
            a, b, c, d = self.pieces[i]
            t = x - i / self.n
            return (a + t * (b + t * (c + t * d)), b + t * (2 * c + 3 * d * t), 2 * c + 6 * d * t, 6 * d)

    def ords_val(jets, x, y, u=None):
        def vs(jet, z):
            f, df, ddf, dddf = jet
            return (f, df) if u is None else ((5 / 3) * f + z * df - 0.5 * u * ddf, (8 / 3) * df + z * ddf - 0.5 * u * dddf)

        a, da = vs(jets[0], x)
        b, db = vs(jets[1], y)
        return np.array([a, a + (y - x) * da / 3, b - (y - x) * db / 3, b])

    sources_f = []
    for tag in ("", "30", "35", "44"):
        d = json.loads((old_dir / f"deficit_structure_content_witness_absolute{tag}.json").read_text())
        sources_f.append((SplineF([float(F(v)) for v in d["values"]], [float(F(v)) for v in d["derivatives"]]), [float(F(u)) for u in d["u"]]))

    n = 80
    edges = sorted({i / m for m in (80, 500) for i in range(m + 1)})
    M_pos_rows, M_ang_rows, M_f0, M_u0, rhs_best = [], [], [], [], []
    for x, y in zip(edges, edges[1:]):
        mid = 0.5 * (x + y)
        i = min(int(n * mid), n - 1)
        cands = [ords_val([sp.jet(x, mid), sp.jet(y, mid)], x, y, u) for sp, us in sources_f for u in us]
        ang = ords_val([sources_f[-1][0].jet(x, mid), sources_f[-1][0].jet(y, mid)], x, y)
        best_c = min(cands, key=lambda c: float(np.max(c)))

        def jet_rows(z):
            t = z - i / n
            c_vec = np.array([-3 * n * n, 3 * n * n, -2 * n, -n], dtype=float)
            d_vec = np.array([2 * n**3, -2 * n**3, n * n, n * n], dtype=float)
            f_v = np.array([1.0, 0.0, t, 0.0]) + (t**2) * c_vec + (t**3) * d_vec
            df_v = np.array([0.0, 0.0, 1.0, 0.0]) + 2 * t * c_vec + 3 * (t**2) * d_vec
            ddf_v = 2 * c_vec + 6 * t * d_vec
            dddf_v = 6 * d_vec
            return f_v, df_v, ddf_v, dddf_v

        jx, jy = jet_rows(x), jet_rows(y)
        ord0 = np.vstack([jx[0], jx[0] + (y - x) * jx[1] / 3, jy[0] - (y - x) * jy[1] / 3, jy[0]])
        Lx0, Lx_d0 = (5 / 3) * jx[0] + x * jx[1], (8 / 3) * jx[1] + x * jx[2]
        Ly0, Ly_d0 = (5 / 3) * jy[0] + y * jy[1], (8 / 3) * jy[1] + y * jy[2]
        ord_L0 = np.vstack([Lx0, Lx0 + (y - x) * Lx_d0 / 3, Ly0 - (y - x) * Ly_d0 / 3, Ly0])
        Lxu, Lx_du = 0.5 * jx[2], 0.5 * jx[3]
        Lyu, Ly_du = 0.5 * jy[2], 0.5 * jy[3]
        ord_Lu = np.vstack([Lxu, Lxu + (y - x) * Lx_du / 3, Lyu - (y - x) * Ly_du / 3, Lyu])
        cols = [i, i + 1, 81 + i, 81 + i + 1]
        for r in range(4):
            rp = np.zeros(164)
            rp[cols] = ord0[r]
            M_pos_rows.append(rp)
            ru = np.zeros(164)
            ru[cols] = -ord0[r]
            ru[162] = ang[r]
            ru[163] = 1.0
            M_ang_rows.append(ru)
            rf = np.zeros(164)
            rf[cols] = ord_L0[r]
            rl = np.zeros(164)
            rl[cols] = ord_Lu[r]
            M_f0.append(rf)
            M_u0.append(rl)
            rhs_best.append(best_c[r])

    M_pos = np.array(M_pos_rows)
    M_ang = np.array(M_ang_rows)
    M_f0 = np.array(M_f0)
    M_u0 = np.array(M_u0)
    rhs_best = np.array(rhs_best)

    out_rows = []
    edges_exact = sorted({F(i, m) for m in (80, 500) for i in range(m + 1)})
    for u0_q, u1_q, gam_cap in EXTRA_SCORE_SPECS:
        X = cp.Variable(164)
        u0_f, u1_f = float(u0_q), float(u1_q)
        cons = [
            X[0] >= 1e-5,
            X[81 + 80] >= 1e-5,
            X[80] >= 0.36 + 1e-5,
            0.36 * X[162] + X[163] - X[80] >= 2e-5,
            X[162] >= 0,
            X[163] >= 0,
            M_pos @ X >= 1e-5,
            M_ang @ X >= 2e-5,
            (M_f0 - u0_f * M_u0) @ X >= rhs_best + 5e-5,
            (M_f0 - u1_f * M_u0) @ X >= rhs_best + 5e-5,
        ]
        obj = X[162] * math.sqrt(13 / 400) + X[163] * math.sqrt(11 / 108)
        cp.Problem(cp.Minimize(obj), cons).solve(solver="CLARABEL", tol_gap_abs=1e-10, tol_gap_rel=1e-10, tol_feas=1e-10)
        xv = X.value
        v_ints = [int(round(float(z) * 10**10)) for z in xv[:81]]
        d_ints = [int(round(float(z) * 10**10)) for z in xv[81:162]]
        al_q = F(int(round(float(xv[162]) * 10**8)), 10**8)
        be_q = F(int(round(float(xv[163]) * 10**8)) + 5, 10**8)  # +5e-8 safety on beta
        left = al_q * al_q * F(13, 400)
        right = be_q * be_q * F(11, 108)
        room = gam_cap - left - right
        if not (room >= 0 and room * room >= 4 * left * right):
            raise RuntimeError(f"Extra score barrier [{u0_q}, {u1_q}] exceeded gam_cap={float(gam_cap)}")
        # Exact Bernstein check against 4 inherited splines:
        sp_new = uss_verify.Spline([F(v, 10**10) for v in v_ints], [F(d, 10**10) for d in d_ints])
        for x_e, y_e in zip(edges_exact, edges_exact[1:]):
            mid_e = (x_e + y_e) / 2
            fresh = [sp_new.jet(z_e, mid_e) for z_e in (x_e, y_e)]
            old_cands = []
            past = None
            for old_sp, us_e in sources_exact:
                past = [old_sp.jet(z_e, mid_e) for z_e in (x_e, y_e)]
                old_cands.extend(uss_verify.ordinates(past, x_e, y_e, u_e) for u_e in us_e)
            angular = uss_verify.ordinates(past, x_e, y_e)
            bnds = uss_verify.ordinates(fresh, x_e, y_e)
            if not all(0 <= b <= al_q * a + be_q for b, a in zip(bnds, angular)):
                raise RuntimeError(f"Extra barrier angular check failed on [{u0_q}, {u1_q}]")
            for u_ep in (u0_q, u1_q):
                if not uss_verify.dominates_source(uss_verify.ordinates(fresh, x_e, y_e, u_ep), old_cands):
                    raise RuntimeError(f"Extra barrier PDE check failed on [{u0_q}, {u1_q}]")
        print(f"Certified 80-cell 11.49a score barrier on [{u0_q}, {u1_q}]: gamma <= {float(gam_cap):.4f}")
        out_rows.append({
            "lo": f"{u0_q.numerator}/{u0_q.denominator}",
            "hi": f"{u1_q.numerator}/{u1_q.denominator}",
            "alpha": f"{al_q.numerator}/{al_q.denominator}",
            "beta": f"{be_q.numerator}/{be_q.denominator}",
            "gamma": f"{gam_cap.numerator}/{gam_cap.denominator}",
            "values": v_ints,
            "derivatives": d_ints,
        })
    return out_rows


# ============================================================================
# 2. Gauss-Radau Peak Curvature & Whole-Ray Stein Dual Generator
# ============================================================================
def load_caps_and_radau():
    src = json.loads((CODE_DIR / "audit-2026-11-15-codex-a7c4/remote_stein_original/profile-caps.json").read_text())
    ext = json.loads((CK_DIR / "sources/received-2026-11-15-tilted-sector/deficit_dual_profile_caps.json").read_text())
    caps = [
        (F(row["interval"][0]), F(row["interval"][1]), list(map(F, row["coefficients"])))
        for row in src["cells"] + ext["cells"]
    ]
    caps.append((F(64), None, list(map(F, ext["tail"]))))

    # Import verify_raw_content + radau for exact Radau parameters:
    sys.path.insert(0, str(CODE_DIR / "raw-content-2026-11-17-gemini-5331"))
    sys.path.insert(0, str(CODE_DIR / "radau-physical-shoulder-codex-a7c4"))
    import verify_raw_content as raw_mod
    import radau as radau_mod

    derivs, _ = raw_mod.compute_deficit_moments_and_rice_poly(
        A_PK, B_PK, raw_mod.single_pole_integrals(A_PK, B_PK, n=26), raw_mod.single_pole_integrals(A_PK, 3 * B_PK, n=26)
    )
    curv_fn, r_nodes, r_weights = radau_mod.checked_bound(derivs)
    print(f"Radau curvature: w0={float(r_weights[0]):.10f}, mixture_max={float(curv_fn.mixture_max):.12f}")
    return caps, curv_fn, r_nodes, r_weights


def check_stein_node_exact(row: dict, knots: list[F], caps: list, depth: int = 20) -> bool:
    v = F(row["v"])
    if "phi_1e8" in row:
        values = [F(x, 10**8) for x in row["phi_1e8"]]
    else:
        values = list(map(F, row["phi"]))
    beta, t, lam, mu, nu = (F(row[k]) for k in ("beta", "t", "lam", "mu", "nu"))
    if not (lam > 0 and mu > 0 and nu >= 0 and knots[0] == 0 and len(knots) == len(values)):
        return False
    P = list(map(F, row["coefficients"]))
    if not (len(P) == 4 and P[3] >= 0):
        return False
    pieces = test_pieces(knots, values)
    starts = [c[0] / v for c in caps]
    tail = F(128)
    while tail <= max(knots[-1], starts[-1]):
        tail *= 2
    pts = sorted(set(knots + starts + [tail]))
    for a, b in zip(pts, pts[1:]):
        j = bisect_right(knots, a) - 1
        k = bisect_right(starts, a) - 1
        _, _, A, B, e = pieces[j]
        cap = [c * (v**i) for i, c in enumerate(caps[k][2])]
        R = add(shift(add(P, scale(cap, -1)), 2), scale(cut_numerator(A, B, e, beta, t, lam, mu, nu), -1))
        if a == 0:
            if not (R[0] == 0 and R[1] == 0):
                return False
            R = R[2:]
        if not positive(R, a, b, depth):
            return False
    _, _, A, B, e = pieces[-1]
    cap = [c * (v**i) for i, c in enumerate(caps[-1][2])]
    R = add(shift(add(P, scale(cap, -1)), 2), scale(cut_numerator(A, B, e, beta, t, lam, mu, nu), -1))
    return tail_positive(R, tail)


def profile_matrices_np(U: np.ndarray, knots_np: np.ndarray):
    n_pts, n_knots = len(U), len(knots_np)
    phi = np.zeros((n_pts, n_knots))
    prim = np.zeros((n_pts, n_knots))
    prefix = np.zeros((n_knots, n_knots))
    for j in range(n_knots - 1):
        prefix[j + 1] = prefix[j]
        prefix[j + 1, j : j + 2] += (knots_np[j + 1] - knots_np[j]) / 2.0
    for i, x in enumerate(U):
        j = min(np.searchsorted(knots_np, x, side="right") - 1, n_knots - 1)
        if j == n_knots - 1:
            phi[i, j] = 1.0
            prim[i] = prefix[j]
            prim[i, j] += x - knots_np[j]
        else:
            ln = knots_np[j + 1] - knots_np[j]
            r = x - knots_np[j]
            z = r / ln
            phi[i, j] = 1.0 - z
            phi[i, j + 1] = z
            prim[i] = prefix[j]
            prim[i, j] += r - r * r / (2.0 * ln)
            prim[i, j + 1] += r * r / (2.0 * ln)
    ratio = np.zeros_like(prim)
    nz = U > 0
    ratio[nz] = prim[nz] / U[nz, None]
    d = phi - ratio
    d[~nz] = 0.0
    return phi, prim - phi, d


def generate_stein_dual(u_q: F, chi_f: float, knots_q: list[F], knots_np: np.ndarray, caps: list) -> dict:
    u_f = float(u_q)
    starts = np.array([float(c[0]) for c in caps])
    coeff = []
    for c in caps:
        p = [float(x) for x in c[2]]
        while len(p) < 4:
            p.append(0.0)
        coeff.append(p)
    coeff = np.array(coeff)

    def eval_caps_np(s):
        idx = np.maximum(0, np.searchsorted(starts, s, side="right") - 1)
        cc = coeff[idx]
        return ((cc[:, 3] * s + cc[:, 2]) * s + cc[:, 1]) * s + cc[:, 0]

    U = np.unique(
        np.concatenate([
            np.linspace(0.0, 2.0, 220),
            np.linspace(2.0, 12.0, 220),
            np.linspace(12.0, 64.0, 160),
            np.geomspace(64.0, max(320.0, 64.0 / u_f * 2.5), 140),
            knots_np,
            starts / u_f,
        ])
    )
    phiM, AM, dM = profile_matrices_np(U, knots_np)
    prof = eval_caps_np(u_f * U)
    n = len(U)
    ones = np.ones(n)

    phi = cp.Variable(len(knots_np))
    beta = cp.Variable()
    t = cp.Variable()
    lam = cp.Variable()
    mu = cp.Variable()
    nu = cp.Variable(nonneg=True)
    P = cp.Variable(4)
    z1 = cp.Variable(n)
    z2 = cp.Variable(n)

    f = -(phiM @ phi + beta) / 2.0 + (2.0 * t + lam / 3.0) * U
    g = -(dM @ phi) / 2.0 + (t + mu / 3.0 - nu / 2.0) * U
    w = 1.0 / (1.0 + U * U)
    fw = cp.multiply(np.sqrt(w), f)
    gw = cp.multiply(np.sqrt(w), g)
    basis = np.column_stack([ones, U, U * U, U**3]) * w[:, None]

    cons = [
        phi[0] == 0,
        lam >= 1e-7 * u_f * u_f,
        mu >= 1e-7 * u_f * u_f,
        P[3] >= 1e-8,
        cp.SOC(lam * ones + z1, cp.vstack([2.0 * fw, lam * ones - z1]), axis=0),
        cp.SOC(mu * ones + z2, cp.vstack([2.0 * gw, mu * ones - z2]), axis=0),
        basis @ P >= cp.multiply(w, prof + AM @ phi + (nu / 3.0 - 2.0 * t) * (U * U - 2.0)) + z1 + z2,
    ]
    c6_f = float(C6_EXACT)
    moments = np.array([1.0, 1.0, 2.0 + chi_f, 6.0 + 9.0 * chi_f + c6_f * (chi_f**1.5)])
    prob = cp.Problem(cp.Minimize(moments @ P), cons)
    prob.solve(solver="CLARABEL", tol_gap_abs=1e-9, tol_gap_rel=1e-9, tol_feas=1e-9, max_iter=800)
    if P.value is None:
        raise RuntimeError(f"CLARABEL failed at u={u_q}, chi={chi_f}: {prob.status}")

    # Round to compact exact decimal strings and integer phi_1e8 (< 300 KB JSON!):
    def dec_str(val: float, digits: int = 10) -> str:
        n = int(round(float(val) * (10**digits)))
        if n == 0:
            return "0"
        sign = "-" if n < 0 else ""
        an = abs(n)
        ip, fp = divmod(an, 10**digits)
        if fp == 0:
            return f"{sign}{ip}"
        fp_s = str(fp).zfill(digits).rstrip("0")
        return f"{sign}{ip}.{fp_s}"

    P_val = P.value.copy()
    phi_1e8 = [int(round(float(x) * 10**8)) for x in phi.value]
    phi_1e8[0] = 0
    beta_s = dec_str(beta.value, 10)
    t_s = dec_str(t.value, 10)
    lam_s = dec_str(max(float(lam.value), 1e-7 * u_f * u_f), 12)
    mu_s = dec_str(max(float(mu.value), 1e-7 * u_f * u_f), 12)
    nu_s = dec_str(max(0.0, float(nu.value)), 10)

    for sl in [1.2e-6, 4e-6, 1.5e-5, 6e-5, 2.5e-4, 1e-3]:
        P_try = P_val.copy()
        P_try[0] += sl
        P_try[1] += sl * 0.25
        P_try[2] += sl * 0.05
        P_try[3] = max(P_try[3] + sl * 1e-4, 2e-8)
        row = {
            "v": f"{u_q.numerator}/{u_q.denominator}",
            "phi_1e8": phi_1e8,
            "beta": beta_s,
            "t": t_s,
            "lam": lam_s,
            "mu": mu_s,
            "nu": nu_s,
            "coefficients": [dec_str(x, 11) for x in P_try],
        }
        if check_stein_node_exact(row, knots_q, caps):
            return row
    raise RuntimeError(f"Exact Bernstein acceptance failed at u={u_q}, chi={chi_f}")


# ============================================================================
# 3. Exact Leaf Bounds & Adaptive Partition Cover of [0.0463, 0.40] x [0, 42]
# ============================================================================
def m6_hi(chi: F) -> F:
    return 6 + 9 * chi + C6_EXACT * chi * rat_sqrt_hi(chi)


def dual_price(p_coeffs: tuple[F, F, F, F], u: F, x0: F, x1: F) -> F:
    a, b, c, e = p_coeffs
    return max(a + b + c * (2 + z) + e * m6_hi(z) - P_PK * u for z in (x0, x1))


def score_gamma_35(u_lo: F, u_hi: F) -> F:
    # Valid on [0.0463, inf): SCORE_BARRIERS has decreasing gammas, so the barrier active at u_lo
    # dominates all higher barriers (or if straddling, min gamma at u_lo is valid across [u_lo, inf)!):
    # Wait: let's check! In SCORE_BARRIERS:
    # [.0463, .051]: .032; [.051, .06]: .0307; [.06, .08]: .0285; [.08, .12]: .0245; [.12, .25]: .0191; [.25, inf): .0133.
    # Because .032 > .0307 > .0285 > .0245 > .0191 > .0133, on ANY interval [u_lo, u_hi] subset [0.0463, inf),
    # for every u in [u_lo, u_hi], u lies in some row j >= j(u_lo), where gamma_j <= gamma_{j(u_lo)}!
    # Still, we split our initial energy grid at ALL barrier edges (.051, .06, .08, .12, .25) so every cell lies inside a single row!
    for lo, hi, gam in SCORE_BARRIERS:
        if u_lo >= lo and (hi is None or u_hi <= hi):
            return gam
    # Fallback if straddling: max gamma among overlapped rows (i.e. gamma at u_lo):
    for lo, hi, gam in SCORE_BARRIERS:
        if hi is None or u_lo < hi:
            return gam
    return F(2, 25)


def shift_slope_on(u_lo: F, u_hi: F) -> F:
    for lo, hi, sl in SHIFT_SPLINE_BANDS:
        if u_lo >= lo and u_hi <= hi:
            return sl
    for lo, hi, sl in SHIFT_SPLINE_BANDS:
        if u_lo < hi:
            return sl
    return SHIFT_DELTA_SLOPE_UNIV


def content_bounds_on_box(u_lo: F, u_hi: F, chi_hi: F, dh_lines, c12_lines, c35_lines) -> tuple[F, F, F, F]:
    """Return certified upper bounds (c35_hi, c12_hi, dh_hi, e_hi) on [u_lo, u_hi] x [0, chi_hi]."""
    delta_hi = u_hi * u_hi * chi_hi
    sq_delta = rat_sqrt_hi(delta_hi)
    sq_u = rat_sqrt_hi(u_hi)

    gam35 = score_gamma_35(u_lo, u_hi)
    dh_fy = min(lam * u_hi + dc for _, lam, dc in dh_lines)
    dh_stein = shift_slope_on(u_lo, u_hi) * sq_delta
    dh_hi = min(dh_fy, dh_stein)

    c12_fy = min(lam * u_hi + dc for _, lam, dc in c12_lines)
    c35_fy_11_30 = F(1, 50) + F(13, 50) * max(F(0), u_hi - U_BAND_START)
    c35_fy = min([c35_fy_11_30] + [lam * u_hi + dc for _, lam, dc in c35_lines])
    c35_d32 = rat_sqrt_hi(F(14, 5) * delta_hi * sq_delta)
    c35_stein = rat_sqrt_hi(gam35) * sq_delta

    c35_hi = min(C35_LIN_CAP * sq_u, c35_fy, c35_d32, c35_stein, c12_fy + dh_hi)
    c12_hi = min(C12_LIN_CAP * sq_u, c12_fy, c35_hi + dh_hi)
    e_hi = min(ERR_LIN_CAP * sq_u, rat_sqrt_hi(F(3, 100) * delta_hi * sq_delta))
    return c35_hi, c12_hi, dh_hi, e_hi


def inc_half_tilt_tail(c12_hi: F, e_hi: F, v_cut: F) -> F:
    """Upper bound on max_{V >= v_cut, W >= 0} (Lambda_hat(G) - Lambda(q)) via KUOS Thm 2 + KBUC."""
    a12 = c12_hi + (RHO_PK / DEN_PK) * e_hi
    b12 = e_hi / DEN_PK
    ab2 = a12 * a12 + b12 * b12
    # Max of 2 sqrt(ab2 * d * V) - c_iso * d * V over V >= v_cut:
    # Unconstrained vertex is at d * V_* = ab2 / c_iso^2:
    if ab2 >= (C_ISO_PK * C_ISO_PK) * DEN_PK * v_cut:
        return ab2 / C_ISO_PK
    # Decreasing for V >= v_cut: evaluate at V = v_cut:
    return 2 * rat_sqrt_hi(ab2 * DEN_PK * v_cut) - C_ISO_PK * DEN_PK * v_cut


def inc_blend_cell(
    c35_hi: F, c12_hi: F, dh_hi: F, e_hi: F, u_hi: F, chi_hi: F, v_lo: F, v_hi: F, theta: F, m_spec: F | str
) -> F | None:
    """Upper bound on max_{V in [v_lo, v_hi], W >= 0} (Lambda_hat(G) - Lambda(q)) via (1-theta)*(7.5.13) + theta*(7.5.17)."""
    k0 = min(4 * u_hi, u_hi * (1 + rat_sqrt_hi(F(3, 4) * chi_hi))) / 2 - F(463, 5000)
    k_eff = (1 - theta) * (k0 + 2 * v_hi)
    c_th = min((1 - theta) * c35_hi + theta * c12_hi, c35_hi + theta * dh_hi, c12_hi + (1 - theta) * dh_hi)
    a_coef = c_th + (RHO_PK / DEN_PK) * e_hi
    b_coef = e_hi / DEN_PK
    c_R = (1 - theta) * F(31, 100) + theta * F(6, 25)
    c_U = (1 - theta) * F(2, 25) + theta * F(6, 25)
    if m_spec == "lin":
        rad = rat_sqrt_hi(DEN_PK * v_hi)
        charge = k_eff - c_U * DEN_PK
        return 2 * rat_sqrt_hi(a_coef * a_coef + b_coef * b_coef) * rad + charge * (v_hi if charge >= 0 else v_lo)
    if m_spec == "semi":
        if theta >= F(1):
            return None
        rad = rat_sqrt_hi(DEN_PK * v_hi)
        charge = k_eff - c_U * DEN_PK
        return (a_coef * a_coef) / (c_R - c_U) + 2 * b_coef * rad + charge * (v_hi if charge >= 0 else v_lo)
    m = F(m_spec)
    ar = c_R - k_eff / DEN_PK + m
    au = c_U - k_eff / DEN_PK + m
    if ar <= 0 or au <= 0:
        return None
    return (a_coef * a_coef) / ar + (b_coef * b_coef) / au + m * DEN_PK * (v_hi if m >= 0 else v_lo)


def build_v_plan(u_lo: F, u_hi: F, chi_hi: F, allow: F, dh_lines, c12_lines, c35_lines):
    """Find (v_cut, v_cells) proving max_{V >= 0} inc <= allow - target_margin, or None."""
    target_margin = F(55, 10**7)  # >= 5.5e-6 strict clearance (> 5e-6 required by verify.py)
    if allow <= target_margin:
        return None
    budget = allow - target_margin
    c35_hi, c12_hi, dh_hi, e_hi = content_bounds_on_box(u_lo, u_hi, chi_hi, dh_lines, c12_lines, c35_lines)

    # First try v_cut = 0 (pure s_A = 1/2 across ALL V >= 0!):
    inc0 = inc_half_tilt_tail(c12_hi, e_hi, F(0))
    if inc0 <= budget:
        return F(0), [], allow - inc0

    # Find the smallest v_cut in v_grid where the s_A = 1/2 tail [v_cut, inf) <= budget:
    v_grid = [
        F(0), F(1, 10000), F(5, 10000), F(1, 1000), F(2, 1000), F(4, 1000), F(7, 1000),
        F(10, 1000), F(14, 1000), F(18, 1000), F(22, 1000), F(26, 1000), F(30, 1000),
        F(34, 1000), F(38, 1000), F(42, 1000), F(46, 1000), F(50, 1000), F(55, 1000),
        F(61, 1000), F(68, 1000), F(78, 1000), F(90, 1000),
    ]
    vc = None
    tail_inc = None
    for cand_vc in v_grid[1:]:
        ti = inc_half_tilt_tail(c12_hi, e_hi, cand_vc)
        if ti <= budget:
            vc = cand_vc
            tail_inc = ti
            break
    if vc is None:
        return None

    # Fast float pre-screening + exact Fraction certification on [0, vc]:
    budget_f = float(budget)
    c35_f, c12_f, dh_f, e_f = float(c35_hi), float(c12_hi), float(dh_hi), float(e_hi)
    u_f, chi_f = float(u_hi), float(chi_hi)
    den_f, rho_f = float(DEN_PK), float(RHO_PK)
    k0_f = min(4.0 * u_f, u_f * (1.0 + math.sqrt(0.75 * chi_f))) * 0.5 - 0.0926
    b_f = e_f / den_f
    m_candidates = ["lin", "semi"] + MULTIPLIERS

    th_pre = []
    for th in THETAS:
        th_f = float(th)
        c_th_f = min((1.0 - th_f) * c35_f + th_f * c12_f, c35_f + th_f * dh_f, c12_f + (1.0 - th_f) * dh_f)
        a_f = c_th_f + (rho_f / den_f) * e_f
        cR_f = (1.0 - th_f) * 0.31 + th_f * 0.24
        cU_f = (1.0 - th_f) * 0.08 + th_f * 0.24
        th_s = f"{th.numerator}/{th.denominator}" if th.denominator != 1 else str(th.numerator)
        th_pre.append((th, th_s, th_f, a_f, math.hypot(a_f, b_f), cR_f, cU_f))

    m_pre = []
    for m_spec in m_candidates:
        if isinstance(m_spec, str):
            m_pre.append((m_spec, m_spec, None))
        else:
            ms = f"{m_spec.numerator}/{m_spec.denominator}" if m_spec.denominator != 1 else str(m_spec.numerator)
            m_pre.append((m_spec, ms, float(m_spec)))

    def float_best_on(vl_f: float, vh_f: float):
        rad_f = math.sqrt(den_f * vh_f)
        best_f = 1e30
        best_pair = None
        for th, th_s, th_f, a_f, ab_hypot, cR_f, cU_f in th_pre:
            ke_f = (1.0 - th_f) * (k0_f + 2.0 * vh_f)
            ke_d = ke_f / den_f
            for m_spec, m_tag, m_f in m_pre:
                if m_f is None:
                    ch_f = ke_f - cU_f * den_f
                    v_ext = vh_f if ch_f >= 0.0 else vl_f
                    if m_tag == "lin":
                        val_f = 2.0 * ab_hypot * rad_f + ch_f * v_ext
                    else:
                        if th_f >= 1.0:
                            continue
                        val_f = (a_f * a_f) / (cR_f - cU_f) + 2.0 * b_f * rad_f + ch_f * v_ext
                else:
                    ar_f = cR_f - ke_d + m_f
                    au_f = cU_f - ke_d + m_f
                    if ar_f <= 1e-12 or au_f <= 1e-12:
                        continue
                    val_f = (a_f * a_f) / ar_f + (b_f * b_f) / au_f + m_f * den_f * (vh_f if m_f >= 0.0 else vl_f)
                if val_f < best_f:
                    best_f = val_f
                    best_pair = (th, th_s, m_spec, m_tag)
        return best_f, best_pair

    pts = [v for v in v_grid if v < vc] + [vc]
    # Pointwise feasibility check at interior grid knots (abort immediately if any V point exceeds budget):
    for vp in pts[1:]:
        vp_f = float(vp)
        pf, _ = float_best_on(vp_f, vp_f)
        if pf > budget_f + 1e-7:
            return None

    v_cells = []
    worst_inc = tail_inc

    def cover_sub(vl: F, vh: F, v_depth: int) -> bool:
        nonlocal worst_inc
        bf, pair = float_best_on(float(vl), float(vh))
        if pair is not None and bf <= budget_f + 2e-6:
            th, th_s, m_spec, m_tag = pair
            val_q = inc_blend_cell(c35_hi, c12_hi, dh_hi, e_hi, u_hi, chi_hi, vl, vh, th, m_spec)
            if val_q is not None and val_q <= budget:
                if val_q > worst_inc:
                    worst_inc = val_q
                v_cells.append([f"{vl.numerator}/{vl.denominator}", f"{vh.numerator}/{vh.denominator}", th_s, m_tag])
                return True
        if v_depth >= 3:
            return False
        vm = (vl + vh) / 2
        return cover_sub(vl, vm, v_depth + 1) and cover_sub(vm, vh, v_depth + 1)

    for vl, vh in zip(pts, pts[1:]):
        if not cover_sub(vl, vh, 0):
            return None

    # Coalesce adjacent v_cells that share the same (theta, multiplier) if merged cell still <= budget:
    merged = []
    for cell in v_cells:
        if merged and merged[-1][2] == cell[2] and merged[-1][3] == cell[3]:
            vl_m = F(merged[-1][0])
            vh_m = F(cell[1])
            th_val = F(cell[2])
            m_tag = cell[3]
            m_val = m_tag if m_tag in ("lin", "semi") else F(m_tag)
            val_m = inc_blend_cell(c35_hi, c12_hi, dh_hi, e_hi, u_hi, chi_hi, vl_m, vh_m, th_val, m_val)
            if val_m is not None and val_m <= budget:
                merged[-1][1] = cell[1]
                if val_m > worst_inc:
                    worst_inc = val_m
                continue
        merged.append(cell)
    return vc, merged, allow - worst_inc


def main():
    t0 = time.perf_counter()
    dh_lines, c12_lines, c35_lines = compute_all_fy_lines(REPO_ROOT)
    shift_splines = compute_m2_shift_enclosures_and_splines()
    extra_barriers = solve_extra_score_barriers(CK_DIR)
    caps, curv_fn, r_nodes, r_weights = load_caps_and_radau()

    # Load existing duals.json on [0.0463, 0.057]:
    duals_pack = json.loads((CODE_DIR / "uncapped-peak-consumer-codex-a7c4/duals.json").read_text())
    knots_q = list(map(F, duals_pack["knots"]))
    knots_np = np.array([float(x) for x in knots_q])

    # Organize dual bank: list of dicts with source ("legacy", idx) or ("new", idx)
    bank_by_u: dict[F, list[tuple[str, int, tuple[F, F, F, F], dict]]] = {}
    for idx, row in enumerate(duals_pack["models"]):
        u = F(row["v"])
        if u >= U_BAND_START:
            P = tuple(map(F, row["coefficients"]))
            bank_by_u.setdefault(u, []).append(("legacy", idx, P, row))

    # Generate new whole-ray Stein duals across [0.060, 0.400]:
    new_u_list = [
        F(60, 1000), F(64, 1000), F(69, 1000), F(75, 1000), F(82, 1000),
        F(90, 1000), F(98, 1000), F(106, 1000), F(114, 1000), F(123, 1000),
        F(133, 1000), F(146, 1000), F(165, 1000), F(190, 1000), F(220, 1000),
        F(250, 1000), F(295, 1000), F(345, 1000), F(400, 1000),
    ]
    chi_anchors_dense = [0.05, 0.35, 1.0, 2.1, 3.4, 4.5, 5.6, 7.0, 10.5, 17.5, 27.5]
    chi_anchors_upper = [0.08, 0.8, 3.0, 7.0, 14.0, 26.0]
    new_duals_raw = []
    for u_q in new_u_list:
        anchors = chi_anchors_dense if u_q < F(165, 1000) else chi_anchors_upper
        for chi_a in anchors:
            row = generate_stein_dual(u_q, chi_a, knots_q, knots_np, caps)
            new_idx = len(new_duals_raw)
            new_duals_raw.append(row)
            P = tuple(map(F, row["coefficients"]))
            bank_by_u.setdefault(u_q, []).append(("new", new_idx, P, row))
        print(f"Generated & Bernstein-verified {len(anchors)} whole-ray duals at u = {u_q} ({float(u_q):.3f})", flush=True)

    u_energies = sorted(bank_by_u.keys())
    print(f"Total energy nodes covering [{float(u_energies[0])}, {float(u_energies[-1])}]: {len(u_energies)}")

    def best_dual_on(u_node: F, x0: F, x1: F):
        best = None
        for src_tag, idx, P, _ in bank_by_u[u_node]:
            val = dual_price(P, u_node, x0, x1)
            if best is None or val < best[0]:
                best = (val, src_tag, idx)
        return best

    def box_radial_upper(l: F, h: F, x0: F, x1: F):
        j = bisect_left(u_energies, h)
        if not (0 < j < len(u_energies) and u_energies[j - 1] <= l):
            raise RuntimeError(f"Box [{l}, {h}] not bracketed by energy nodes")
        a, b = u_energies[j - 1], u_energies[j]
        pl, srcl, idxl = best_dual_on(a, x0, x1)
        pr, srcr, idxr = best_dual_on(b, x0, x1)
        chord = max(((b - z) * pl + (z - a) * pr) / (b - a) for z in (l, h))
        z = min(h, max(l, (a + b) / 2))
        curv = curv_fn(a, 2 + x1)
        return chord + curv * (z - a) * (b - z) / 2, (srcl, idxl, a), (srcr, idxr, b)

    # Initial grid aligned with ALL dual energies and ALL score / shift spline barrier edges:
    barrier_cuts = [
        F(51, 1000), F(6, 100), F(17, 250), F(2, 25), F(11, 125), F(1, 10),
        F(11, 100), F(23, 200), F(13, 100), F(3, 20), F(31, 200), F(7, 40),
        F(1, 5), F(41, 200), F(1, 4),
    ]
    u_cuts = sorted(set(u_energies + barrier_cuts))
    chi_cuts = [F(0), F(1, 10), F(1, 4), F(1, 2), F(1), F(2), F(4), F(7), F(12), F(20), F(30), F(42)]

    def q_s(q: F) -> str:
        return str(q.numerator) if q.denominator == 1 else f"{q.numerator}/{q.denominator}"

    todo = [
        (ul, uh, xl, xh, 0)
        for ul, uh in zip(u_cuts, u_cuts[1:])
        for xl, xh in zip(chi_cuts, chi_cuts[1:])
    ]
    leaves = []
    min_clear = S_LO
    while todo:
        ul, uh, xl, xh, depth = todo.pop()
        rad_hi, d_left, d_right = box_radial_upper(ul, uh, xl, xh)
        allow = S_LO - rad_hi
        plan = build_v_plan(ul, uh, xh, allow, dh_lines, c12_lines, c35_lines)
        if plan is not None:
            v_cut, v_cells, clear = plan
            if clear < min_clear:
                min_clear = clear
            leaves.append({
                "box": [q_s(ul), q_s(uh), q_s(xl), q_s(xh)],
                "left_dual": [d_left[0], d_left[1]],
                "right_dual": [d_right[0], d_right[1]],
                "v_cut": q_s(v_cut),
                "v_cells": [[q_s(F(c[0])), q_s(F(c[1])), c[2], c[3]] for c in v_cells],
                "worst_inc": allow - clear,
            })
            continue
        if depth >= 16:
            raise RuntimeError(f"Failed to close box [{float(ul)}, {float(uh)}] x [{float(xl)}, {float(xh)}] (allow={float(allow)})")
        if (uh - ul) * (F(2, 5) + xh / 10) > F(1, 500) * (xh - xl):
            um = (ul + uh) / 2
            todo.append((um, uh, xl, xh, depth + 1))
            todo.append((ul, um, xl, xh, depth + 1))
        else:
            xm = (xl + xh) / 2
            todo.append((ul, uh, xm, xh, depth + 1))
            todo.append((ul, uh, xl, xm, depth + 1))

    leaves.sort(key=lambda r: (F(r["box"][0]), F(r["box"][2])))

    # Greedy exact dual-pruning pass: drop any new Stein dual whose removal preserves >= 5.5e-6 clearance on all leaves!
    prune_margin = F(55, 10**7)
    usage_counts = {}
    for r in leaves:
        for side in ("left_dual", "right_dual"):
            if r[side][0] == "new":
                usage_counts[r[side][1]] = usage_counts.get(r[side][1], 0) + 1
    for cand_idx in sorted(usage_counts.keys(), key=lambda i: usage_counts[i]):
        u_node = F(new_duals_raw[cand_idx]["v"])
        if len(bank_by_u[u_node]) <= 1:
            continue
        saved_list = list(bank_by_u[u_node])
        bank_by_u[u_node] = [entry for entry in saved_list if not (entry[0] == "new" and entry[1] == cand_idx)]
        affected = [
            r for r in leaves
            if (r["left_dual"][0] == "new" and r["left_dual"][1] == cand_idx)
            or (r["right_dual"][0] == "new" and r["right_dual"][1] == cand_idx)
        ]
        updates = []
        ok_prune = True
        for r in affected:
            ul_q, uh_q, xl_q, xh_q = (F(x) for x in r["box"])
            rad_hi_new, dl_new, dr_new = box_radial_upper(ul_q, uh_q, xl_q, xh_q)
            cl_new = (S_LO - rad_hi_new) - r["worst_inc"]
            if cl_new < prune_margin:
                ok_prune = False
                break
            updates.append((r, [dl_new[0], dl_new[1]], [dr_new[0], dr_new[1]], cl_new))
        if ok_prune:
            for r, dl_u, dr_u, cl_new in updates:
                r["left_dual"] = dl_u
                r["right_dual"] = dr_u
                if cl_new < min_clear:
                    min_clear = cl_new
        else:
            bank_by_u[u_node] = saved_list

    # Remap used duals so we only serialize the exact used subset!
    used_legacy = sorted({
        r[side][1]
        for r in leaves
        for side in ("left_dual", "right_dual")
        if r[side][0] == "legacy"
    })
    used_new = sorted({
        r[side][1]
        for r in leaves
        for side in ("left_dual", "right_dual")
        if r[side][0] == "new"
    })
    new_remap = {old_i: new_i for new_i, old_i in enumerate(used_new)}
    kept_new_duals = [new_duals_raw[i] for i in used_new]

    compact_leaves = []
    for r in leaves:
        ld = f"L{r['left_dual'][1]}" if r["left_dual"][0] == "legacy" else f"N{new_remap[r['left_dual'][1]]}"
        rd = f"L{r['right_dual'][1]}" if r["right_dual"][0] == "legacy" else f"N{new_remap[r['right_dual'][1]]}"
        compact_leaves.append([r["box"], ld, rd, r["v_cut"], r["v_cells"]])

    cert = {
        "schema": "all-energy-peak-v1",
        "agent_id": "gemini-c1de",
        "issue": 971,
        "u_domain": ["463/10000", "2/5"],
        "chi_domain": ["0", "42"],
        "knots": [f"{k.numerator}/{k.denominator}" if k.denominator != 1 else str(k.numerator) for k in knots_q],
        "used_legacy_indices": used_legacy,
        "new_stein_duals": kept_new_duals,
        "dh_fy_lines": [
            [f"{k.numerator}/{k.denominator}", f"{lam.numerator}/{lam.denominator}", f"{dc.numerator}/{dc.denominator}"]
            for k, lam, dc in dh_lines
        ],
        "c12_fy_lines": [
            [f"{k.numerator}/{k.denominator}", f"{lam.numerator}/{lam.denominator}", f"{dc.numerator}/{dc.denominator}"]
            for k, lam, dc in c12_lines
        ],
        "c35_fy_lines": [
            [f"{k.numerator}/{k.denominator}", f"{lam.numerator}/{lam.denominator}", f"{dc.numerator}/{dc.denominator}"]
            for k, lam, dc in c35_lines
        ],
        "shift_splines": shift_splines,
        "extra_score_barriers": extra_barriers,
        "radau": {
            "nodes": [f"{x.numerator}/{x.denominator}" for x in r_nodes],
            "weights": [f"{x.numerator}/{x.denominator}" for x in r_weights],
            "mixture_max": f"{curv_fn.mixture_max.numerator}/{curv_fn.mixture_max.denominator}",
        },
        "leaves": compact_leaves,
    }

    out_path = HERE / "cert_all_energy_peak.json"
    out_bytes = (json.dumps(cert, separators=(",", ":")) + "\n").encode("utf-8")
    out_path.write_bytes(out_bytes)
    dt = time.perf_counter() - t0
    vcut0_cnt = sum(1 for lf in compact_leaves if lf[3] == "0")
    print(f"\nWrote {out_path.name}: {len(out_bytes):,} bytes (< 300,000 B) in {dt:.1f}s!")
    print(f"Used legacy duals: {len(used_legacy)}, new Stein duals: {len(kept_new_duals)}")
    print(f"Closed leaves: {len(compact_leaves)} ({vcut0_cnt} closed by pure s_A=1/2 with v_cut=0)")
    print(f"Minimum strict clearance below S_lo across [0.0463, 0.40] x [0, 42] x [0, inf)^2: {float(min_clear):.8f}")


if __name__ == "__main__":
    main()
