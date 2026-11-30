#!/usr/bin/env python3
"""Offline Clarabel SDP + HiGHS Farkas LP + pure-integer Bernstein certificate generator
for `cert_v4_sos.json` (`KV4SOS`, gemini-753f).

Generates all 16 slabs covering `s(F) = E[F^4] - 3 in [0, 636]` on the 20-interval rational
knot mesh `U_KNOTS / 20`, quantizes every parameter to exact `int` at `SCALAR_SCALE = 10^12`
(`OM_SCALE = 10^6` for `omega_op`), enforces exact compact-support spline boundary conditions
and exact rational Farkas LP dual inequalities, and verifies every slab in pure integer
Bernstein arithmetic before writing `cert_v4_sos.json` and `data/fourth-chaos/cert_v4_sos.json`.
"""
from fractions import Fraction as Fr
import json
import math
import pathlib
import numpy as np
import scipy.sparse as sp
from scipy.optimize import linprog
import clarabel

from verify_v4_sos import (
    M_Q,
    padd,
    pmul,
    pscale,
    psub,
    psymdet3,
    psymdet4,
    ptrim,
    to_bern_ray_int,
    to_bern_unit_int,
    dc_split_int,
)

HERE = pathlib.Path(__file__).resolve().parent
REPO_ROOT = HERE.parent.parent.parent

U_KNOTS = [0, 1, 2, 4, 7, 11, 16, 22, 29, 37, 47, 60, 76, 96, 120, 160, 210, 270, 340, 400, 480]
KNOTS_FR = [Fr(u, 20) for u in U_KNOTS]
KNOTS_FL = [float(x) for x in KNOTS_FR]

SLABS = [
    (Fr(0), Fr(1, 2)),
    (Fr(1, 2), Fr(2)),
    (Fr(2), Fr(6)),
    (Fr(6), Fr(20)),
    (Fr(20), Fr(45)),
    (Fr(45), Fr(68)),
    (Fr(68), Fr(92)),
    (Fr(92), Fr(118)),
    (Fr(118), Fr(146)),
    (Fr(146), Fr(195)),
    (Fr(195), Fr(260)),
    (Fr(260), Fr(330)),
    (Fr(330), Fr(405)),
    (Fr(405), Fr(480)),
    (Fr(480), Fr(560)),
    (Fr(560), Fr(636)),
]

SCALAR_SCALE = 10**12
OM_SCALE = 10**6


def ceil_sqrt_int(q_fr, scale):
    if q_fr == 0:
        return 0
    n = math.ceil(math.sqrt(float(q_fr)) * scale)
    while Fr(n * n, scale * scale) < q_fr:
        n += 1
    while n > 0 and Fr((n - 1) * (n - 1), scale * scale) >= q_fr:
        n -= 1
    return n


def quant_int(val, scale=SCALAR_SCALE, nonneg=False):
    v = max(0.0, float(val)) if nonneg else float(val)
    return int(round(v * scale))


def bern_strict_depth(b, max_depth=6):
    used = 0
    stack = [(b, 0)]
    while stack:
        cur, dep = stack.pop()
        if min(cur) > 0:
            if dep > used:
                used = dep
            continue
        if cur[0] <= 0 or cur[-1] <= 0 or dep >= max_depth:
            return -1
        bl, br = dc_split_int(cur)
        stack.append((br, dep + 1))
        stack.append((bl, dep + 1))
    return used


def check_slab_pure_int(sd):
    knots = sd["knots"]
    K = len(knots) - 1
    s_hi = Fr(sd["s_hi"])
    a1_max = min(Fr(32), Fr(4, 9) * s_hi)
    om_int = sd["omega_op"]
    if not (om_int >= 0 and Fr(om_int * om_int, OM_SCALE * OM_SCALE) >= a1_max / Fr(32)):
        raise ValueError("omega_op bound failed")

    C_i, b2_i, c4_i, lst1_i = sd["C"], sd["b2"], sd["c4"], sd["lst1"]
    ru2_i, ru3_i = sd["ru2"], sd["ru3"]
    Mu_i, Mw_i = sd["Mu"], sd["Mw"]
    qu24_i, qu34_i = sd["qu24"], sd["qu34"]
    lu33_p_i, lu33_m_i, mr6_i = sd["lu33_p"], sd["lu33_m"], sd["mr6"]
    if not (qu24_i > 0 and qu34_i > 0 and lu33_p_i >= 0 and lu33_m_i >= 0 and mr6_i >= 0):
        raise ValueError("scalar sign failed")
    if not (Mw_i[0] > 0 and Mw_i[0] * Mw_i[2] - Mw_i[1] * Mw_i[1] > 0):
        raise ValueError("Mw 2x2 failed")
    det3_mw = (
        Mw_i[0] * (Mw_i[2] * Mw_i[5] - Mw_i[4] * Mw_i[4])
        - Mw_i[1] * (Mw_i[1] * Mw_i[5] - Mw_i[4] * Mw_i[3])
        + Mw_i[3] * (Mw_i[1] * Mw_i[4] - Mw_i[2] * Mw_i[3])
    )
    if det3_mw <= 0:
        raise ValueError("Mw 3x3 failed")

    phi0, phi0_b2 = sd["phi0"], sd["phi0_b2"]
    phik, psik = sd["phik"], sd["psik"]
    phi82, phi83, xiw3 = sd["phi82"], sd["phi83"], sd["xiw3"]
    a1, b1, lB1 = sd["a1"], sd["b1"], sd["lB1"]
    a2a, b2a, lB2a = sd["a2a"], sd["b2a"], sd["lB2a"]
    a2b, b2b, lB2b = sd["a2b"], sd["b2b"], sd["lB2b"]
    a3, b3, lB3 = sd["a3"], sd["b3"], sd["lB3"]
    stk, stij, stu22, stu32 = sd["stk"], sd["stij"], sd["stu22"], sd["stu32"]

    G0_120 = [0] * (K + 1)
    for m in range(K):
        dm = knots[m + 1] - knots[m]
        G0_120[m + 1] = G0_120[m] + dm * (3 * (phi0[m] + phi0[m + 1]) + phi0_b2[m])

    Gk_40 = [[0] * (K + 1) for _ in range(3)]
    Hk_40 = [[0] * (K + 1) for _ in range(3)]
    for j in range(3):
        for m in range(K):
            dm = knots[m + 1] - knots[m]
            Gk_40[j][m + 1] = Gk_40[j][m] + dm * (phik[j][m] + phik[j][m + 1])
        for m in range(K - 1, -1, -1):
            dm = knots[m + 1] - knots[m]
            Hk_40[j][m] = Hk_40[j][m + 1] - dm * (psik[j][m] + psik[j][m + 1])

    G82_40 = [0] * (K + 1)
    G83_40 = [0] * (K + 1)
    for m in range(K):
        dm = knots[m + 1] - knots[m]
        G82_40[m + 1] = G82_40[m] + dm * (phi82[m] + phi82[m + 1])
        G83_40[m + 1] = G83_40[m] + dm * (phi83[m] + phi83[m + 1])

    H92_2400 = [0] * (K + 1)
    H93_2400 = [0] * (K + 1)
    for m in range(K - 1, -1, -1):
        dm = knots[m + 1] - knots[m]
        H92_2400[m] = H92_2400[m + 1] - (3 * dm * G82_40[m] + dm * dm * (2 * phi82[m] + phi82[m + 1]))
        H93_2400[m] = H93_2400[m + 1] - (3 * dm * G83_40[m] + dm * dm * (2 * phi83[m] + phi83[m + 1]))

    max_dep = 0

    def p_lin_w(v0, v1):
        return ptrim([v0, v1 - v0])

    for m in range(K):
        um = knots[m]
        dm = knots[m + 1] - knots[m]
        r20 = [um, dm]
        r20_2 = pmul(r20, r20)
        r20_4 = pmul(r20_2, r20_2)
        r20_6 = pmul(r20_4, r20_2)
        Gk_40_w = [ptrim([Gk_40[j][m], 2 * dm * phik[j][m], dm * (phik[j][m + 1] - phik[j][m])]) for j in range(3)]
        Hk_40_w = [ptrim([Hk_40[j][m], 2 * dm * psik[j][m], dm * (psik[j][m + 1] - psik[j][m])]) for j in range(3)]
        H92_2400_w = ptrim([H92_2400[m], 3 * dm * G82_40[m], 3 * dm * dm * phi82[m], dm * dm * (phi82[m + 1] - phi82[m])])
        H93_2400_w = ptrim([H93_2400[m], 3 * dm * G83_40[m], 3 * dm * dm * phi83[m], dm * dm * (phi83[m + 1] - phi83[m])])
        lrem_40 = [
            psub(padd(Gk_40_w[0], pscale(40, p_lin_w(psik[0][m], psik[0][m + 1]))), pscale(40, p_lin_w(lB1[m], lB1[m + 1]))),
            psub(padd(Gk_40_w[1], pscale(40, p_lin_w(psik[1][m], psik[1][m + 1]))),
                 pscale(40, padd(p_lin_w(lB2a[m], lB2a[m + 1]), p_lin_w(lB2b[m], lB2b[m + 1])))),
            psub(padd(Gk_40_w[2], pscale(40, p_lin_w(psik[2][m], psik[2][m + 1]))), pscale(40, p_lin_w(lB3[m], lB3[m + 1]))),
        ]
        A00 = pscale(1200, sd["t0_w"][m])
        A01, A02, A03 = pscale(-15, lrem_40[0]), pscale(-15, lrem_40[1]), pscale(-15, lrem_40[2])
        A11, A12, A13 = [1200 * Mw_i[0]], [1200 * Mw_i[1]], [1200 * Mw_i[3]]
        A22, A23 = padd([1200 * Mw_i[2]], H92_2400_w), [1200 * Mw_i[4]]
        A33 = padd([1200 * Mw_i[5]], padd(H93_2400_w, pscale(1200, p_lin_w(xiw3[m], xiw3[m + 1]))))
        for deg_m, poly_m in [
            (3, psub(pmul(A11, A22), pmul(A12, A12))),
            (6, psymdet3(A11, A12, A13, A22, A23, A33)),
            (10, psymdet4(A00, A01, A02, A03, A11, A12, A13, A22, A23, A33)),
        ]:
            d_used = bern_strict_depth(to_bern_unit_int(poly_m, deg_m))
            if d_used < 0:
                raise ValueError(f"A minor deg {deg_m} failed on seg {m}")
            max_dep = max(max_dep, d_used)

        Q4 = [[[] for _ in range(4)] for _ in range(4)]

        def add_q(i, j, p):
            a_i, b_i = (i, j) if i <= j else (j, i)
            Q4[a_i][b_i] = padd(Q4[a_i][b_i], p)

        def add_tprod(k1, k2, P_s, sc_int):
            Ps, Ph = pscale(sc_int * M_Q, P_s), pscale(sc_int * (M_Q // 2), P_s)
            if k1 == 0 and k2 == 0:
                add_q(0, 0, Ps)
            elif k1 == 0:
                add_q(0, 0, Ps); add_q(0, k2, Ph)
            elif k2 == 0:
                add_q(0, 0, Ps); add_q(0, k1, Ph)
            else:
                add_q(0, 0, Ps); add_q(0, k1, Ph); add_q(0, k2, Ph)
                add_q(k1, k2, Ps if k1 == k2 else Ph)

        add_q(0, 0, [M_Q * (C_i - b2_i + 3 * c4_i - 15 * mr6_i)])
        add_q(0, 0, pscale(-M_Q * SCALAR_SCALE // 20, r20))
        add_q(0, 0, pscale((M_Q // 400) * (b2_i + 3 * lst1_i), r20_2))
        add_q(0, 0, pscale((M_Q // 160_000) * (-c4_i - lst1_i), r20_4))
        add_q(0, 0, pscale((M_Q // 64_000_000) * mr6_i, r20_6))
        add_q(0, 1, pscale(3 * (M_Q // 800) * lst1_i, r20_2))
        add_q(0, 2, pscale((M_Q // 800) * ru2_i, r20_2))
        add_q(0, 3, pscale((M_Q // 800) * ru3_i, r20_2))
        add_q(1, 1, [M_Q * Mu_i[0]]); add_q(1, 2, [M_Q * Mu_i[1]]); add_q(2, 2, [M_Q * Mu_i[2]])
        add_q(1, 3, [M_Q * Mu_i[3]]); add_q(2, 3, [M_Q * Mu_i[4]]); add_q(3, 3, [M_Q * Mu_i[5]])
        add_q(2, 2, pscale(-M_Q, sd["q04_w"][m]))
        add_q(3, 3, pscale(-M_Q, sd["q05_w"][m]))
        P_phi0_w = ptrim([phi0[m], phi0[m + 1] - phi0[m] + phi0_b2[m], -phi0_b2[m]])
        G0_120_w = ptrim([G0_120[m], 6 * dm * phi0[m], 3 * dm * (phi0[m + 1] - phi0[m] + phi0_b2[m]), -2 * dm * phi0_b2[m]])
        add_q(0, 0, psub(pscale(M_Q // 600, pmul(r20, G0_120_w)), pscale(4 * M_Q, P_phi0_w)))
        add_q(0, 1, pscale(-2 * M_Q, P_phi0_w))
        for k in range(3):
            P_pk = p_lin_w(phik[k][m], phik[k][m + 1])
            add_q(0, k + 1, psub(pscale(M_Q // 400, pmul(r20, Gk_40_w[k])), pscale(2 * M_Q, P_pk)))
            add_q(1, k + 1, pscale(-4 * M_Q if k == 0 else -2 * M_Q, P_pk))
        add_q(0, 2, pscale(-3 * (M_Q // 40), Hk_40_w[0])); add_q(0, 1, pscale(3 * (M_Q // 40), Hk_40_w[0]))
        add_q(0, 3, pscale(-2 * (M_Q // 40), Hk_40_w[1])); add_q(0, 2, pscale(2 * (M_Q // 40), Hk_40_w[1]))
        add_q(0, 3, pscale(M_Q // 40, Hk_40_w[2]))
        P_p82 = p_lin_w(phi82[m], phi82[m + 1])
        G82_40_w = ptrim([G82_40[m], 2 * dm * phi82[m], dm * (phi82[m + 1] - phi82[m])])
        add_q(2, 2, psub(psub(pscale(M_Q // 200, pmul(r20, G82_40_w)), pscale(4 * M_Q, P_p82)), pscale(M_Q // 300, H92_2400_w)))
        add_q(2, 3, pscale(M_Q // 600, H92_2400_w))
        P_p83 = p_lin_w(phi83[m], phi83[m + 1])
        G83_40_w = ptrim([G83_40[m], 2 * dm * phi83[m], dm * (phi83[m + 1] - phi83[m])])
        add_q(3, 3, psub(psub(pscale(M_Q // 200, pmul(r20, G83_40_w)), pscale(4 * M_Q, P_p83)), pscale(M_Q // 600, H93_2400_w)))
        P_xiw3 = p_lin_w(xiw3[m], xiw3[m + 1])
        add_q(0, 0, pscale(-4 * (M_Q // OM_SCALE) * om_int, P_xiw3))
        add_q(0, 3, pscale(-2 * (M_Q // OM_SCALE) * om_int, P_xiw3))
        add_tprod(1, 0, sd["t0_w"][m], -4)
        add_tprod(2, 0, p_lin_w(a1[m], a1[m + 1]), -1); add_tprod(1, 1, p_lin_w(b1[m], b1[m + 1]), -1)
        add_tprod(1, 2, p_lin_w(a2a[m], a2a[m + 1]), -1); add_tprod(3, 0, p_lin_w(b2a[m], b2a[m + 1]), -1)
        add_tprod(2, 3, p_lin_w(a2b[m], a2b[m + 1]), -1); add_tprod(1, 0, p_lin_w(b2b[m], b2b[m + 1]), -1)
        add_tprod(1, 0, p_lin_w(a3[m], a3[m + 1]), -1); add_tprod(3, 0, p_lin_w(b3[m], b3[m + 1]), -1)
        for k in range(3):
            add_tprod(k + 1, 0, p_lin_w(stk[k][m], stk[k][m + 1]), -1)
            add_q(2, 2, pscale(-M_Q, p_lin_w(stu22[k][m], stu22[k][m + 1])))
            add_q(3, 3, pscale(-M_Q, p_lin_w(stu32[k][m], stu32[k][m + 1])))
        for idx_p, (i1, i2) in enumerate([(1, 2), (1, 3), (2, 3)]):
            add_tprod(i1, i2, p_lin_w(stij[idx_p][m], stij[idx_p][m + 1]), -1)

        Q4_two = [
            ptrim(sd["q04_w"][m]),
            psub(pscale(-4, P_p82), p_lin_w(stu22[0][m], stu22[0][m + 1])),
            pscale(-1, p_lin_w(stu22[1][m], stu22[1][m + 1])),
            pscale(-1, p_lin_w(stu22[2][m], stu22[2][m + 1])),
        ]
        Q5_two = [
            ptrim(sd["q05_w"][m]),
            psub(pscale(-4, P_p83), p_lin_w(stu32[0][m], stu32[0][m + 1])),
            pscale(-1, p_lin_w(stu32[1][m], stu32[1][m + 1])),
            psub([lu33_p_i - lu33_m_i], p_lin_w(stu32[2][m], stu32[2][m + 1])),
        ]
        QT = [[[] for _ in range(4)] for _ in range(4)]
        d45 = qu24_i * qu34_i
        for i in range(4):
            for j in range(i, 4):
                QT[i][j] = psub(
                    pscale(d45, Q4[i][j]),
                    pscale(M_Q // 4, padd(pscale(qu34_i, pmul(Q4_two[i], Q4_two[j])),
                                          pscale(qu24_i, pmul(Q5_two[i], Q5_two[j])))),
                )
        for deg_m, poly_m in [
            (2, QT[1][1]),
            (5, psub(pmul(QT[1][1], QT[2][2]), pmul(QT[1][2], QT[1][2]))),
            (8, psymdet3(QT[1][1], QT[1][2], QT[1][3], QT[2][2], QT[2][3], QT[3][3])),
            (14, psymdet4(QT[0][0], QT[0][1], QT[0][2], QT[0][3], QT[1][1], QT[1][2], QT[1][3], QT[2][2], QT[2][3], QT[3][3])),
        ]:
            d_used = bern_strict_depth(to_bern_unit_int(poly_m, deg_m))
            if d_used < 0:
                raise ValueError(f"QT minor deg {deg_m} failed on seg {m}")
            max_dep = max(max_dep, d_used)

    r20_y = [knots[K], 80]
    r20_y2 = pmul(r20_y, r20_y)
    r20_y4 = pmul(r20_y2, r20_y2)
    r20_y6 = pmul(r20_y4, r20_y2)
    T4 = [[[] for _ in range(4)] for _ in range(4)]

    def add_t(i, j, p):
        a_i, b_i = (i, j) if i <= j else (j, i)
        T4[a_i][b_i] = padd(T4[a_i][b_i], p)

    add_t(0, 0, [M_Q * (C_i - b2_i + 3 * c4_i - 15 * mr6_i)])
    add_t(0, 0, pscale(-M_Q * SCALAR_SCALE // 20, r20_y))
    add_t(0, 0, pscale((M_Q // 400) * (b2_i + 3 * lst1_i), r20_y2))
    add_t(0, 0, pscale((M_Q // 160_000) * (-c4_i - lst1_i), r20_y4))
    add_t(0, 0, pscale((M_Q // 64_000_000) * mr6_i, r20_y6))
    add_t(0, 1, pscale(3 * (M_Q // 800) * lst1_i, r20_y2))
    add_t(0, 2, pscale((M_Q // 800) * ru2_i, r20_y2))
    add_t(0, 3, pscale((M_Q // 800) * ru3_i, r20_y2))
    add_t(1, 1, [M_Q * Mu_i[0]]); add_t(1, 2, [M_Q * Mu_i[1]]); add_t(2, 2, [M_Q * Mu_i[2]])
    add_t(1, 3, [M_Q * Mu_i[3]]); add_t(2, 3, [M_Q * Mu_i[4]]); add_t(3, 3, [M_Q * Mu_i[5]])
    add_t(2, 2, pscale(-M_Q, sd["q04_tail_y"]))
    add_t(3, 3, pscale(-M_Q, sd["q05_tail_y"]))
    G0_tail_120_y = ptrim([G0_120[K], 480 * phi0[K]])
    add_t(0, 0, psub(pscale(M_Q // 600, pmul(r20_y, G0_tail_120_y)), [4 * M_Q * phi0[K]]))
    add_t(0, 1, [-2 * M_Q * phi0[K]])
    tk0, tk2, tij = sd["tail_tk0"], sd["tail_tk2"], sd["tail_tij"]
    tu22, tu32 = sd["tail_tu22"], sd["tail_tu32"]
    uK_sq = knots[K] * knots[K]
    for k in range(3):
        p_tk_400 = psub(pscale(tk2[k], psub([uK_sq], r20_y2)), [400 * tk0[k]])
        add_t(0, 0, pscale(M_Q // 400, p_tk_400))
        add_t(0, k + 1, pscale(M_Q // 800, p_tk_400))
        add_t(2, 2, [-M_Q * tu22[k]]); add_t(3, 3, [-M_Q * tu32[k]])
    for idx_p, (i1, i2) in enumerate([(1, 2), (1, 3), (2, 3)]):
        Ps, Ph = [-tij[idx_p] * M_Q], [-tij[idx_p] * (M_Q // 2)]
        add_t(0, 0, Ps); add_t(0, i1, Ph); add_t(0, i2, Ph); add_t(i1, i2, Ph)
    T4_two = [ptrim(sd["q04_tail_y"]), [-tu22[0]], [-tu22[1]], [-tu22[2]]]
    T5_two = [ptrim(sd["q05_tail_y"]), [-tu32[0]], [-tu32[1]], [lu33_p_i - lu33_m_i - tu32[2]]]
    TT = [[[] for _ in range(4)] for _ in range(4)]
    d45 = qu24_i * qu34_i
    for i in range(4):
        for j in range(i, 4):
            TT[i][j] = psub(
                pscale(d45, T4[i][j]),
                pscale(M_Q // 4, padd(pscale(qu34_i, pmul(T4_two[i], T4_two[j])),
                                      pscale(qu24_i, pmul(T5_two[i], T5_two[j])))),
            )
    if not (len(TT[1][1]) == 1 and TT[1][1][0] > 0):
        raise ValueError("TT[1][1] failed")
    for deg_m, poly_m in [
        (2, psub(pmul(TT[1][1], TT[2][2]), pmul(TT[1][2], TT[1][2]))),
        (4, psymdet3(TT[1][1], TT[1][2], TT[1][3], TT[2][2], TT[2][3], TT[3][3])),
        (10, psymdet4(TT[0][0], TT[0][1], TT[0][2], TT[0][3], TT[1][1], TT[1][2], TT[1][3], TT[2][2], TT[2][3], TT[3][3])),
    ]:
        d_used = bern_strict_depth(to_bern_ray_int(poly_m, deg_m))
        if d_used < 0:
            raise ValueError(f"TT minor deg {deg_m} failed on tail")
        max_dep = max(max_dep, d_used)
    return max_dep


def solve_and_quantize_slab(s_lo_fr, s_hi_fr):
    K = len(U_KNOTS) - 1
    knots = KNOTS_FL
    s_lo, s_hi = float(s_lo_fr), float(s_hi_fr)
    a1_max_fr = min(Fr(32), Fr(4, 9) * s_hi_fr)
    a2_max_fr = min(Fr(216), Fr(2, 3) * s_hi_fr)
    om_int = min(OM_SCALE, ceil_sqrt_int(a1_max_fr / Fr(32), OM_SCALE))
    om_fr = Fr(om_int, OM_SCALE)
    omega_op = float(om_fr)
    u34_a1_fr = Fr(15, 256) * a1_max_fr
    u33p_a1_fr = Fr(1, 4) * om_fr

    idx = 0
    i_C = idx; idx += 1
    i_b2 = idx; idx += 1
    i_c4 = idx; idx += 1
    i_lst1 = idx; idx += 1
    i_ru2 = idx; idx += 1
    i_ru3 = idx; idx += 1
    i_Mu = [idx + j for j in range(6)]; idx += 6
    i_Mw = [idx + j for j in range(6)]; idx += 6
    i_qu24 = idx; idx += 1
    i_qu34 = idx; idx += 1
    i_lu33_p = idx; idx += 1
    i_lu33_m = idx; idx += 1
    i_mr6 = idx; idx += 1
    i_eta = [idx + j for j in range(6)]; idx += 6
    i_top = idx; idx += 1
    i_phi0 = np.arange(idx, idx + K + 1); idx += K + 1
    i_phi0_b2 = np.arange(idx, idx + K); idx += K
    i_phik = [np.arange(idx + j * (K + 1), idx + (j + 1) * (K + 1)) for j in range(3)]; idx += 3 * (K + 1)
    i_psik = [np.arange(idx + j * (K + 1), idx + (j + 1) * (K + 1)) for j in range(3)]; idx += 3 * (K + 1)
    i_phi82 = np.arange(idx, idx + K + 1); idx += K + 1
    i_phi83 = np.arange(idx, idx + K + 1); idx += K + 1
    i_xiw3 = np.arange(idx, idx + K + 1); idx += K + 1
    i_q04 = np.arange(idx, idx + 4 * K).reshape(K, 4); idx += 4 * K
    i_q05 = np.arange(idx, idx + 4 * K).reshape(K, 4); idx += 4 * K
    i_q04_tail = np.arange(idx, idx + 3); idx += 3
    i_q05_tail = np.arange(idx, idx + 3); idx += 3
    i_a1 = np.arange(idx, idx + K + 1); idx += K + 1
    i_b1 = np.arange(idx, idx + K + 1); idx += K + 1
    i_lB1 = np.arange(idx, idx + K + 1); idx += K + 1
    i_a2a = np.arange(idx, idx + K + 1); idx += K + 1
    i_b2a = np.arange(idx, idx + K + 1); idx += K + 1
    i_lB2a = np.arange(idx, idx + K + 1); idx += K + 1
    i_a2b = np.arange(idx, idx + K + 1); idx += K + 1
    i_b2b = np.arange(idx, idx + K + 1); idx += K + 1
    i_lB2b = np.arange(idx, idx + K + 1); idx += K + 1
    i_a3 = np.arange(idx, idx + K + 1); idx += K + 1
    i_b3 = np.arange(idx, idx + K + 1); idx += K + 1
    i_lB3 = np.arange(idx, idx + K + 1); idx += K + 1
    i_stk = [np.arange(idx + j * (K + 1), idx + (j + 1) * (K + 1)) for j in range(3)]; idx += 3 * (K + 1)
    i_stij = [np.arange(idx + j * (K + 1), idx + (j + 1) * (K + 1)) for j in range(3)]; idx += 3 * (K + 1)
    i_stu22 = [np.arange(idx + j * (K + 1), idx + (j + 1) * (K + 1)) for j in range(3)]; idx += 3 * (K + 1)
    i_stu32 = [np.arange(idx + j * (K + 1), idx + (j + 1) * (K + 1)) for j in range(3)]; idx += 3 * (K + 1)
    i_tail_tk0 = [idx, idx + 1, idx + 2]; idx += 3
    i_tail_tk2 = [idx, idx + 1, idx + 2]; idx += 3
    i_tail_tij = [idx, idx + 1, idx + 2]; idx += 3
    i_tail_tu22 = [idx, idx + 1, idx + 2]; idx += 3
    i_tail_tu32 = [idx, idx + 1, idx + 2]; idx += 3
    i_t0_poly = np.arange(idx, idx + 5 * K).reshape(K, 5); idx += 5 * K
    n_params = idx
    MAX_D = 7

    def poly_lin_knot(arr_idx, m):
        a, b = knots[m], knots[m + 1]; h = b - a
        P = np.zeros((MAX_D, n_params))
        P[0, arr_idx[m]] += 1.0 + a / h; P[0, arr_idx[m + 1]] += -a / h
        P[1, arr_idx[m]] += -1.0 / h; P[1, arr_idx[m + 1]] += 1.0 / h
        return P

    def poly_phi0(m):
        P = poly_lin_knot(i_phi0, m)
        a, b = knots[m], knots[m + 1]; h = b - a
        P[0, i_phi0_b2[m]] += -a * b / (h * h)
        P[1, i_phi0_b2[m]] += (a + b) / (h * h)
        P[2, i_phi0_b2[m]] += -1.0 / (h * h)
        return P

    def poly_prim(P, a, val_at_a_vec):
        out = np.zeros((MAX_D, n_params))
        out[0, :] = val_at_a_vec.copy()
        for d in range(MAX_D - 1):
            out[d + 1, :] += P[d, :] / (d + 1)
            out[0, :] -= P[d, :] * (a ** (d + 1)) / (d + 1)
        return out

    def poly_mul_r(P):
        out = np.zeros((MAX_D, n_params))
        out[1:MAX_D, :] = P[0:MAX_D - 1, :]
        return out

    G0_at = np.zeros((K + 1, n_params))
    for m in range(K):
        h = knots[m + 1] - knots[m]
        G0_at[m + 1] = G0_at[m].copy()
        G0_at[m + 1, i_phi0[m]] += 0.5 * h; G0_at[m + 1, i_phi0[m + 1]] += 0.5 * h
        G0_at[m + 1, i_phi0_b2[m]] += h / 6.0

    Gk_at = [np.zeros((K + 1, n_params)) for _ in range(3)]
    Hk_at = [np.zeros((K + 1, n_params)) for _ in range(3)]
    for j in range(3):
        for m in range(K):
            h = knots[m + 1] - knots[m]
            Gk_at[j][m + 1] = Gk_at[j][m].copy()
            Gk_at[j][m + 1, i_phik[j][m]] += 0.5 * h; Gk_at[j][m + 1, i_phik[j][m + 1]] += 0.5 * h
            Hk_at[j][0, i_psik[j][m]] -= 0.5 * h; Hk_at[j][0, i_psik[j][m + 1]] -= 0.5 * h
        for m in range(K):
            h = knots[m + 1] - knots[m]
            Hk_at[j][m + 1] = Hk_at[j][m].copy()
            Hk_at[j][m + 1, i_psik[j][m]] += 0.5 * h; Hk_at[j][m + 1, i_psik[j][m + 1]] += 0.5 * h

    G82_at = np.zeros((K + 1, n_params))
    G83_at = np.zeros((K + 1, n_params))
    for m in range(K):
        h = knots[m + 1] - knots[m]
        G82_at[m + 1] = G82_at[m].copy()
        G82_at[m + 1, i_phi82[m]] += 0.5 * h; G82_at[m + 1, i_phi82[m + 1]] += 0.5 * h
        G83_at[m + 1] = G83_at[m].copy()
        G83_at[m + 1, i_phi83[m]] += 0.5 * h; G83_at[m + 1, i_phi83[m + 1]] += 0.5 * h

    H92_at = np.zeros((K + 1, n_params))
    H93_at = np.zeros((K + 1, n_params))
    for m in range(K - 1, -1, -1):
        a, b = knots[m], knots[m + 1]
        P_82 = poly_prim(poly_lin_knot(i_phi82, m), a, G82_at[m])
        H92_at[m] = H92_at[m + 1] + sum(P_82[d, :] * ((b ** (d + 1) - a ** (d + 1)) / (d + 1)) for d in range(MAX_D))
        P_83 = poly_prim(poly_lin_knot(i_phi83, m), a, G83_at[m])
        H93_at[m] = H93_at[m + 1] + sum(P_83[d, :] * ((b ** (d + 1) - a ** (d + 1)) / (d + 1)) for d in range(MAX_D))

    U_glob = np.zeros((6, 6, n_params))

    def add_u6(i, j, col, val):
        if i == j:
            U_glob[i, i, col] += val
        else:
            a_i, b_i = (i, j) if i < j else (j, i)
            U_glob[a_i, b_i, col] += 0.5 * val

    add_u6(0, 0, i_C, 1.0); add_u6(0, 0, i_b2, -1.0); add_u6(0, 0, i_c4, 3.0); add_u6(0, 0, i_mr6, -15.0)
    add_u6(1, 1, i_Mu[0], 1.0); add_u6(1, 2, i_Mu[1], 2.0); add_u6(2, 2, i_Mu[2], 1.0)
    add_u6(1, 3, i_Mu[3], 2.0); add_u6(2, 3, i_Mu[4], 2.0); add_u6(3, 3, i_Mu[5], 1.0)
    add_u6(4, 4, i_qu24, 1.0); add_u6(5, 5, i_qu34, 1.0)
    add_u6(3, 5, i_lu33_p, 1.0); add_u6(3, 5, i_lu33_m, -1.0)

    clean_row4 = s_lo_fr >= Fr(92)
    basis_A0 = [(0, 0), (0, 1), (0, 2), (1, 0), (2, 0), (3, 0)]
    basis_A1 = [(0, 0), (0, 1), (1, 0), (2, 0), (3, 0)]
    basis_Q0 = [(0, 0), (0, 1), (0, 2), (0, 3), (1, 0), (1, 1), (2, 0), (2, 1), (3, 0), (3, 1), (4, 0), (5, 0)]
    basis_Q1 = [(0, 0), (0, 1), (0, 2), (1, 0), (2, 0), (3, 0), (4, 0), (5, 0)]
    basis_T0 = [(0, 0), (0, 1), (0, 2), (0, 3), (1, 0), (2, 0), (2, 1), (3, 0), (3, 1), (4, 0), (5, 0)]
    basis_T1 = [(0, 0), (0, 1), (0, 2), (1, 0), (2, 0), (3, 0)]

    psd_specs = []
    cur_var = n_params

    def alloc_psd(dim):
        nonlocal cur_var
        off = cur_var; cur_var += dim * (dim + 1) // 2; psd_specs.append(dim)
        return off, dim

    mw_psd = alloc_psd(3)
    cb_psds = [[alloc_psd(2) for _ in range(4)] for _ in range(K + 1)]
    int_psds = [(alloc_psd(6), alloc_psd(5), alloc_psd(len(basis_Q0)), alloc_psd(len(basis_Q1))) for _ in range(K)]
    tail_psds = (alloc_psd(len(basis_T0)), alloc_psd(len(basis_T1)))

    total_vars = cur_var
    c_vec = np.zeros(total_vars); c_vec[i_top] = 1.0
    eq_r, eq_c, eq_v, eq_b = [], [], [], []; eq_cnt = 0

    def add_eq(cv_list, rhs=0.0):
        nonlocal eq_cnt
        for c, v in cv_list:
            if v != 0.0:
                eq_r.append(eq_cnt); eq_c.append(c); eq_v.append(v)
        eq_b.append(rhs); eq_cnt += 1

    ineq_r, ineq_c, ineq_v, ineq_b = [], [], [], []; ineq_cnt = 0

    def add_le_zero(cv_list, rhs=0.0):
        nonlocal ineq_cnt
        for c, v in cv_list:
            if v != 0.0:
                ineq_r.append(ineq_cnt); ineq_c.append(c); ineq_v.append(v)
        ineq_b.append(rhs); ineq_cnt += 1

    sqrt2 = math.sqrt(2.0)
    psd_eps = 2.5e-6
    psd_eps_q4 = 1.5e-7 if s_lo_fr < Fr(20) else 2.5e-8
    psd_eps_q5 = 1.5e-7

    off_mw, _ = mw_psd
    for k, (sc, dg) in enumerate(zip([1.0, sqrt2, 1.0, sqrt2, sqrt2, 1.0], [True, False, True, False, False, True])):
        add_eq([(i_Mw[k], sc), (off_mw + k, -1.0)], psd_eps if dg else 0.0)

    cb_defs = [
        (i_a1, i_lB1, i_b1, math.sqrt(12.0)),
        (i_a2a, i_lB2a, i_b2a, math.sqrt(8.0)),
        (i_a2b, i_lB2b, i_b2b, math.sqrt(8.0)),
        (i_a3, i_lB3, i_b3, 2.0 * math.sqrt(max(omega_op, 1e-12))),
    ]
    for k in range(K + 1):
        for b_idx, (ia, il, ib, sc_off) in enumerate(cb_defs):
            off_2, _ = cb_psds[k][b_idx]
            add_eq([(ia[k], 1.0), (off_2 + 0, -1.0)], psd_eps)
            add_eq([(il[k], sqrt2 * sc_off), (off_2 + 1, -1.0)], 0.0)
            add_eq([(ib[k], 1.0), (off_2 + 2, -1.0)], psd_eps)
        if clean_row4:
            add_eq([(i_phi82[k], 1.0)], 0.0)
            for j in range(3):
                add_eq([(i_stu22[j][k], 1.0)], 0.0)
    if clean_row4:
        for j in range(3):
            add_eq([(i_tail_tu22[j], 1.0)], 0.0)

    for j in range(3):
        add_eq([(i_phik[j][K], 1.0)], 0.0)
        add_eq([(col, Gk_at[j][K, col]) for col in range(n_params) if Gk_at[j][K, col] != 0.0], 0.0)
        add_eq([(i_psik[j][0], 1.0)], 0.0)
        add_eq([(i_psik[j][K], 1.0)], 0.0)
    if not clean_row4:
        add_eq([(i_phi82[K], 1.0)], 0.0)
        add_eq([(col, G82_at[K, col]) for col in range(n_params) if G82_at[K, col] != 0.0], 0.0)
    add_eq([(i_phi83[K], 1.0)], 0.0)
    add_eq([(col, G83_at[K, col]) for col in range(n_params) if G83_at[K, col] != 0.0], 0.0)

    add_le_zero([(i_c4, -1.0), (i_Mu[0], 1.0 / 12.0), (i_Mw[0], 0.5),
                 (i_eta[0], 1.0), (i_eta[1], -1.0), (i_eta[4], 4.0), (i_eta[5], -4.0)], 0.0)
    add_le_zero([
        (i_qu24, float(Fr(405, 16) * a1_max_fr)), (i_qu34, float(u34_a1_fr)), (i_lu33_p, float(u33p_a1_fr)),
        (i_ru2, 0.5), (i_ru3, 0.25),
        (i_Mu[0], 6.0 / 16.0), (i_Mu[1], 6.0 / 8.0), (i_Mu[2], 1.0 / 4.0),
        (i_Mu[3], 6.0 / 16.0), (i_Mu[4], 2.0 / 8.0), (i_Mu[5], 1.0 / 16.0),
        (i_Mw[1], 6.0 / 4.0), (i_Mw[2], 0.5), (i_Mw[3], 6.0 / 8.0), (i_Mw[4], 0.5), (i_Mw[5], 1.0 / 8.0),
        (i_eta[2], -1.0), (i_eta[4], -9.0), (i_eta[5], 39.0),
    ], 0.0)
    add_le_zero([
        (i_qu24, float(Fr(213, 128) * a2_max_fr)), (i_ru2, 1.0 / 6.0),
        (i_Mu[0], 1.0 / 8.0), (i_Mu[1], 1.0 / 6.0), (i_Mu[2], 1.0 / 36.0),
        (i_Mw[0], 0.25), (i_Mw[1], 2.0 / 3.0), (i_Mw[2], 1.0 / 9.0),
        (i_eta[3], -1.0), (i_eta[4], -6.0), (i_eta[5], 6.0),
    ], 0.0)
    sc_row = 1.0 / (1.0 + s_hi)
    add_le_zero([
        (i_C, sc_row), (i_mr6, 4464660.0 * sc_row),
        (i_eta[0], -s_lo * sc_row), (i_eta[1], s_hi * sc_row),
        (i_eta[2], 32.0 * sc_row), (i_eta[3], 216.0 * sc_row), (i_top, -sc_row),
    ], 0.0)

    def r_to_w_mat(a, h):
        M = np.zeros((MAX_D, MAX_D))
        for d in range(MAX_D):
            for k in range(d + 1):
                M[k, d] = math.comb(d, k) * (a ** (d - k)) * (h ** k)
        return M

    def w_to_r_mat(a, h):
        M = np.zeros((MAX_D, MAX_D))
        for k in range(MAX_D):
            for d in range(k + 1):
                M[d, k] = math.comb(k, d) * ((-a) ** (k - d)) / (h ** k)
        return M

    def add_matrix_sos_eq(Target, rhs_T, dim_mat, b0, psd0, loc_poly_w, b1, psd1, a_shift, h_scale):
        M_rw = r_to_w_mat(a_shift, h_scale)
        Target_w = np.einsum("kd,ijdc->ijkc", M_rw, Target)
        rhs_w = np.einsum("kd,ijd->ijk", M_rw, rhs_T)
        if a_shift >= knots[K] - 1e-9:
            rhs_w[0, 0, 0] += 1e-4; rhs_w[0, 0, 2] += (h_scale ** 2) * 5e-6
            rhs_w[0, 0, 4] += (h_scale ** 4) * 2e-6; rhs_w[0, 0, 6] += (h_scale ** 6) * 5e-10
            rhs_w[2, 2, 0] += 1e-5; rhs_w[3, 3, 0] += 1e-5
            rhs_w[2, 2, 2] += (h_scale ** 2) * 5e-8; rhs_w[3, 3, 2] += (h_scale ** 2) * 5e-8
        sos_acc = [[[[] for _ in range(MAX_D)] for _ in range(dim_mat)] for _ in range(dim_mat)]
        for b_list, (off, dim), mult_c in [(b0, psd0, [(0, 1.0)]), (b1, psd1, loc_poly_w)]:
            t_idx = 0
            for c_i in range(dim):
                for r_i in range(c_i + 1):
                    vcol = off + t_idx; t_idx += 1
                    mi, pi = b_list[r_i]; mj, pj = b_list[c_i]
                    if r_i == c_i:
                        for dm, cm in mult_c:
                            if pi + pj + dm < MAX_D:
                                sos_acc[mi][mi][pi + pj + dm].append((vcol, -cm))
                    elif mi == mj:
                        for dm, cm in mult_c:
                            if pi + pj + dm < MAX_D:
                                sos_acc[mi][mi][pi + pj + dm].append((vcol, -sqrt2 * cm))
                    else:
                        a_i, b_i = (mi, mj) if mi < mj else (mj, mi)
                        for dm, cm in mult_c:
                            if pi + pj + dm < MAX_D:
                                sos_acc[a_i][b_i][pi + pj + dm].append((vcol, -(1.0 / sqrt2) * cm))
        for i in range(dim_mat):
            for j in range(i, dim_mat):
                for d in range(MAX_D):
                    z_terms = [(col, Target_w[i, j, d, col]) for col in range(n_params) if abs(Target_w[i, j, d, col]) > 1e-15]
                    add_eq(z_terms + sos_acc[i][j][d], rhs_w[i, j, d])

    def add_poly_t_prod6(Q_mat, k1, k2, P_coeff, scale=1.0):
        if k1 == 0 and k2 == 0:
            Q_mat[0, 0] += scale * P_coeff
        elif k1 == 0:
            Q_mat[0, 0] += scale * P_coeff; Q_mat[0, k2] += 0.5 * scale * P_coeff
        elif k2 == 0:
            Q_mat[0, 0] += scale * P_coeff; Q_mat[0, k1] += 0.5 * scale * P_coeff
        else:
            Q_mat[0, 0] += scale * P_coeff; Q_mat[0, k1] += 0.5 * scale * P_coeff; Q_mat[0, k2] += 0.5 * scale * P_coeff
            if k1 == k2:
                Q_mat[k1, k1] += scale * P_coeff
            else:
                a_i, b_i = (k1, k2) if k1 < k2 else (k2, k1)
                Q_mat[a_i, b_i] += 0.5 * scale * P_coeff

    for m in range(K):
        a, b = knots[m], knots[m + 1]; h = b - a
        loc_w = [(1, 1.0), (2, -1.0)]
        M_wr = w_to_r_mat(a, h)
        P_phi0 = poly_phi0(m); P_G0 = poly_prim(P_phi0, a, G0_at[m]); P_rG0 = poly_mul_r(P_G0)
        P_phik = [poly_lin_knot(i_phik[j], m) for j in range(3)]
        P_Gk = [poly_prim(P_phik[j], a, Gk_at[j][m]) for j in range(3)]
        P_rGk = [poly_mul_r(P_Gk[j]) for j in range(3)]
        P_psik = [poly_lin_knot(i_psik[j], m) for j in range(3)]
        P_Hk = [poly_prim(P_psik[j], a, Hk_at[j][m]) for j in range(3)]
        P_phi82 = poly_lin_knot(i_phi82, m); P_G82 = poly_prim(P_phi82, a, G82_at[m]); P_rG82 = poly_mul_r(P_G82)
        P_H92_tr = -poly_prim(-P_G82, a, H92_at[m])
        P_phi83 = poly_lin_knot(i_phi83, m); P_G83 = poly_prim(P_phi83, a, G83_at[m]); P_rG83 = poly_mul_r(P_G83)
        P_H93_tr = -poly_prim(-P_G83, a, H93_at[m])
        P_xiw3 = poly_lin_knot(i_xiw3, m)
        P_a1, P_b1, P_lB1 = poly_lin_knot(i_a1, m), poly_lin_knot(i_b1, m), poly_lin_knot(i_lB1, m)
        P_a2a, P_b2a, P_lB2a = poly_lin_knot(i_a2a, m), poly_lin_knot(i_b2a, m), poly_lin_knot(i_lB2a, m)
        P_a2b, P_b2b, P_lB2b = poly_lin_knot(i_a2b, m), poly_lin_knot(i_b2b, m), poly_lin_knot(i_lB2b, m)
        P_a3, P_b3, P_lB3 = poly_lin_knot(i_a3, m), poly_lin_knot(i_b3, m), poly_lin_knot(i_lB3, m)
        P_stk = [poly_lin_knot(i_stk[j], m) for j in range(3)]
        P_stij = [poly_lin_knot(i_stij[j], m) for j in range(3)]
        P_stu22 = [poly_lin_knot(i_stu22[j], m) for j in range(3)]
        P_stu32 = [poly_lin_knot(i_stu32[j], m) for j in range(3)]
        P_t0_w = np.zeros((MAX_D, n_params)); P_q04_w = np.zeros((MAX_D, n_params)); P_q05_w = np.zeros((MAX_D, n_params))
        for d in range(5):
            P_t0_w[d, i_t0_poly[m, d]] = 1.0
        for d in range(4):
            P_q04_w[d, i_q04[m, d]] = 1.0; P_q05_w[d, i_q05[m, d]] = 1.0
        P_t0 = M_wr @ P_t0_w; P_q04 = M_wr @ P_q04_w; P_q05 = M_wr @ P_q05_w

        l_rem = [P_Gk[0] + P_psik[0] - P_lB1, P_Gk[1] + P_psik[1] - P_lB2a - P_lB2b, P_Gk[2] + P_psik[2] - P_lB3]
        A_mat = np.zeros((4, 4, MAX_D, n_params)); A_rhs = np.zeros((4, 4, MAX_D))
        for ii in range(4):
            A_rhs[ii, ii, 0] = psd_eps
        A_mat[0, 0] = P_t0
        for j in range(3):
            A_mat[0, j + 1] = -0.5 * l_rem[j]
        A_mat[1, 1, 0, i_Mw[0]] = 1.0; A_mat[1, 2, 0, i_Mw[1]] = 1.0
        A_mat[2, 2, 0, i_Mw[2]] = 1.0; A_mat[2, 2] += 2.0 * P_H92_tr
        A_mat[1, 3, 0, i_Mw[3]] = 1.0; A_mat[2, 3, 0, i_Mw[4]] = 1.0
        A_mat[3, 3, 0, i_Mw[5]] = 1.0; A_mat[3, 3] += 2.0 * P_H93_tr + P_xiw3
        psd_A0, psd_A1, psd_Q0, psd_Q1 = int_psds[m]
        add_matrix_sos_eq(A_mat, A_rhs, 4, basis_A0, psd_A0, loc_w, basis_A1, psd_A1, a, h)

        Q_mat = np.zeros((6, 6, MAX_D, n_params)); Q_rhs = np.zeros((6, 6, MAX_D))
        for ii in range(4):
            Q_rhs[ii, ii, 0] = psd_eps
        Q_rhs[4, 4, 0] = psd_eps_q4; Q_rhs[5, 5, 0] = psd_eps_q5
        Q_rhs[0, 0, 2] = 5e-7; Q_rhs[2, 2, 2] = 1e-7; Q_rhs[3, 3, 2] = 1e-7
        Q_mat[:, :, 0, :] += U_glob; Q_rhs[0, 0, 1] = 1.0
        Q_mat[0, 0, 2, i_b2] += 1.0; Q_mat[0, 0, 4, i_c4] += -1.0; Q_mat[0, 0, 6, i_mr6] += 1.0
        Q_mat[0, 0, 4, i_lst1] += -1.0; Q_mat[0, 0, 2, i_lst1] += 3.0; Q_mat[0, 1, 2, i_lst1] += 1.5
        Q_mat[0, 2, 2, i_ru2] += 0.5; Q_mat[0, 3, 2, i_ru3] += 0.5
        Q_mat[0, 4] += 0.5 * P_q04; Q_mat[2, 2] -= 1.0 * P_q04
        Q_mat[0, 5] += 0.5 * P_q05; Q_mat[3, 3] -= 1.0 * P_q05
        Q_mat[0, 0] += -4.0 * P_phi0 + 4.0 * P_rG0; Q_mat[0, 1] += -2.0 * P_phi0
        for k in range(3):
            Q_mat[0, k + 1] += -2.0 * (P_phik[k] - P_rGk[k])
            Q_mat[1, k + 1] += (-4.0 if k == 0 else -2.0) * P_phik[k]
        Q_mat[0, 2] += -3.0 * P_Hk[0]; Q_mat[0, 1] += 3.0 * P_Hk[0]
        Q_mat[0, 3] += -2.0 * P_Hk[1]; Q_mat[0, 2] += 2.0 * P_Hk[1]
        Q_mat[0, 3] += 1.0 * P_Hk[2]
        Q_mat[2, 2] += -4.0 * P_phi82 + 4.0 * P_rG82 - 8.0 * P_H92_tr; Q_mat[1, 4] += -2.0 * P_phi82; Q_mat[2, 3] += 4.0 * P_H92_tr
        Q_mat[3, 3] += -4.0 * P_phi83 + 4.0 * P_rG83 - 4.0 * P_H93_tr; Q_mat[1, 5] += -2.0 * P_phi83
        Q_mat[0, 0] -= 4.0 * omega_op * P_xiw3; Q_mat[0, 3] -= 2.0 * omega_op * P_xiw3
        add_poly_t_prod6(Q_mat, 1, 0, P_t0, -4.0)
        add_poly_t_prod6(Q_mat, 2, 0, P_a1, -1.0); add_poly_t_prod6(Q_mat, 1, 1, P_b1, -1.0)
        add_poly_t_prod6(Q_mat, 1, 2, P_a2a, -1.0); add_poly_t_prod6(Q_mat, 3, 0, P_b2a, -1.0)
        add_poly_t_prod6(Q_mat, 2, 3, P_a2b, -1.0); add_poly_t_prod6(Q_mat, 1, 0, P_b2b, -1.0)
        add_poly_t_prod6(Q_mat, 1, 0, P_a3, -1.0); add_poly_t_prod6(Q_mat, 3, 0, P_b3, -1.0)
        for k in range(3):
            add_poly_t_prod6(Q_mat, k + 1, 0, P_stk[k], -1.0)
            Q_mat[2, 2] -= P_stu22[k]; Q_mat[k + 1, 4] -= 0.5 * P_stu22[k]
            Q_mat[3, 3] -= P_stu32[k]; Q_mat[k + 1, 5] -= 0.5 * P_stu32[k]
        for idx_p, (i1, i2) in enumerate([(1, 2), (1, 3), (2, 3)]):
            add_poly_t_prod6(Q_mat, i1, i2, P_stij[idx_p], -1.0)
        add_matrix_sos_eq(Q_mat, Q_rhs, 6, basis_Q0, psd_Q0, loc_w, basis_Q1, psd_Q1, a, h)

    rK = knots[K]; h_tail = 4.0; loc_tail_y = [(1, 1.0)]; M_tail_wr = w_to_r_mat(rK, h_tail)
    T_mat = np.zeros((6, 6, MAX_D, n_params)); T_rhs = np.zeros((6, 6, MAX_D))
    for ii in range(4):
        T_rhs[ii, ii, 0] = psd_eps
    T_rhs[4, 4, 0] = psd_eps_q4; T_rhs[5, 5, 0] = psd_eps_q5
    T_mat[:, :, 0, :] += U_glob; T_rhs[0, 0, 1] = 1.0
    T_mat[0, 0, 2, i_b2] += 1.0; T_mat[0, 0, 4, i_c4] += -1.0; T_mat[0, 0, 6, i_mr6] += 1.0
    T_mat[0, 0, 4, i_lst1] += -1.0; T_mat[0, 0, 2, i_lst1] += 3.0; T_mat[0, 1, 2, i_lst1] += 1.5
    T_mat[0, 2, 2, i_ru2] += 0.5; T_mat[0, 3, 2, i_ru3] += 0.5
    P_q04t_y = np.zeros((MAX_D, n_params)); P_q05t_y = np.zeros((MAX_D, n_params))
    for d in range(3):
        P_q04t_y[d, i_q04_tail[d]] = 1.0; P_q05t_y[d, i_q05_tail[d]] = 1.0
    P_q04t = M_tail_wr @ P_q04t_y; P_q05t = M_tail_wr @ P_q05t_y
    T_mat[0, 4] += 0.5 * P_q04t; T_mat[2, 2] -= 1.0 * P_q04t
    T_mat[0, 5] += 0.5 * P_q05t; T_mat[3, 3] -= 1.0 * P_q05t
    T_mat[0, 0, 0, i_phi0[K]] += -4.0; T_mat[0, 1, 0, i_phi0[K]] += -2.0
    T_mat[0, 0, 1, :] += 4.0 * G0_at[K]; T_mat[0, 0, 1, i_phi0[K]] += -4.0 * rK; T_mat[0, 0, 2, i_phi0[K]] += 4.0
    for k in range(3):
        T_mat[0, 0, 0, i_tail_tk0[k]] += -1.0; T_mat[0, k + 1, 0, i_tail_tk0[k]] += -0.5
        T_mat[0, 0, 0, i_tail_tk2[k]] += rK * rK; T_mat[0, 0, 2, i_tail_tk2[k]] += -1.0
        T_mat[0, k + 1, 0, i_tail_tk2[k]] += 0.5 * rK * rK; T_mat[0, k + 1, 2, i_tail_tk2[k]] += -0.5
        T_mat[2, 2, 0, i_tail_tu22[k]] -= 1.0; T_mat[k + 1, 4, 0, i_tail_tu22[k]] -= 0.5
        T_mat[3, 3, 0, i_tail_tu32[k]] -= 1.0; T_mat[k + 1, 5, 0, i_tail_tu32[k]] -= 0.5
    for idx_p, (i1, i2) in enumerate([(1, 2), (1, 3), (2, 3)]):
        P_c = np.zeros((MAX_D, n_params)); P_c[0, i_tail_tij[idx_p]] = 1.0
        add_poly_t_prod6(T_mat, i1, i2, P_c, -1.0)
    add_matrix_sos_eq(T_mat, T_rhs, 6, basis_T0, tail_psds[0], loc_tail_y, basis_T1, tail_psds[1], rK, h_tail)

    nn_cols = (
        [i_qu24, i_qu34, i_lu33_p, i_lu33_m, i_mr6]
        + i_eta + list(i_xiw3)
        + [c for j in range(3) for c in i_stk[j]]
        + [c for j in range(3) for c in i_stij[j]]
        + [c for j in range(3) for c in i_stu22[j]]
        + [c for j in range(3) for c in i_stu32[j]]
        + list(i_tail_tk0) + list(i_tail_tk2) + list(i_tail_tij)
        + list(i_tail_tu22) + list(i_tail_tu32)
    )
    A_eq = sp.csr_matrix((eq_v, (eq_r, eq_c)), shape=(eq_cnt, total_vars)); b_eq = np.array(eq_b)
    A_le = sp.csr_matrix((ineq_v, (ineq_r, ineq_c)), shape=(ineq_cnt, total_vars)); b_le = np.array(ineq_b)
    A_nn = sp.csr_matrix(([-1.0] * len(nn_cols), (range(len(nn_cols)), nn_cols)), shape=(len(nn_cols), total_vars))
    b_nn = np.zeros(len(nn_cols))
    cones = [clarabel.ZeroConeT(eq_cnt), clarabel.NonnegativeConeT(ineq_cnt + len(nn_cols))]
    psd_r, psd_c, psd_v = [], [], []; p_row = 0; cur_off = n_params
    for dim in psd_specs:
        ntri = dim * (dim + 1) // 2
        for j in range(ntri):
            psd_r.append(p_row + j); psd_c.append(cur_off + j); psd_v.append(-1.0)
        p_row += ntri; cur_off += ntri
        cones.append(clarabel.PSDTriangleConeT(dim))
    A_psd = sp.csr_matrix((psd_v, (psd_r, psd_c)), shape=(p_row, total_vars)); b_psd = np.zeros(p_row)
    A_all = sp.vstack([A_eq, A_le, A_nn, A_psd], format="csc")
    b_all = np.concatenate([b_eq, b_le, b_nn, b_psd])
    P_all = sp.diags([1e-11] * total_vars, format="csc")
    settings = clarabel.DefaultSettings(); settings.verbose = False
    settings.tol_gap_abs = 1e-11; settings.tol_gap_rel = 1e-11; settings.tol_feas = 1e-11; settings.max_iter = 800
    sol = clarabel.DefaultSolver(P_all, c_vec, A_all, b_all, cones, settings).solve()
    x = sol.x

    def qvec(indices, nonneg=False):
        return [quant_int(x[c], SCALAR_SCALE, nonneg=nonneg) for c in indices]

    def enforce_zero_prim_int(vals):
        vals = list(vals); vals[K] = 0
        dms = [U_KNOTS[m + 1] - U_KNOTS[m] for m in range(K)]
        wts = [U_KNOTS[m + 1] - U_KNOTS[m - 1] for m in range(1, K)]
        corr = int(round(sum(dms[m] * (vals[m] + vals[m + 1]) for m in range(K)) / sum(wts)))
        for m in range(1, K):
            vals[m] -= corr
        rem = sum(dms[m] * (vals[m] + vals[m + 1]) for m in range(K))
        b_adj = rem % 2
        a_adj = (rem - 5 * b_adj) // 2
        vals[1] -= a_adj; vals[3] -= b_adj
        if sum(dms[m] * (vals[m] + vals[m + 1]) for m in range(K)) != 0:
            raise ValueError("zero primitive failed")
        return vals

    def quant_2x2_knot(ia, il, ib, c_num, c_den):
        va = qvec(ia, True); vl = qvec(il, False); vb = qvec(ib, True)
        for k in range(K + 1):
            va[k] = max(1, va[k]); vb[k] = max(1, vb[k])
            need = (c_num * vl[k] * vl[k] + c_den - 1) // c_den
            if va[k] * vb[k] < need:
                vb[k] = (need + va[k] - 1) // va[k]
        return va, vl, vb

    a1_i, lB1_i, b1_i = quant_2x2_knot(i_a1, i_lB1, i_b1, 12, 1)
    a2a_i, lB2a_i, b2a_i = quant_2x2_knot(i_a2a, i_lB2a, i_b2a, 8, 1)
    a2b_i, lB2b_i, b2b_i = quant_2x2_knot(i_a2b, i_lB2b, i_b2b, 8, 1)
    a3_i, lB3_i, b3_i = quant_2x2_knot(i_a3, i_lB3, i_b3, 4 * om_int, OM_SCALE)

    phik_i = [enforce_zero_prim_int(qvec(i_phik[j])) for j in range(3)]
    psik_i = []
    for j in range(3):
        vp = qvec(i_psik[j]); vp[0] = 0; vp[K] = 0; psik_i.append(vp)
    z_k = [0] * (K + 1)
    phi82_i = list(z_k) if clean_row4 else enforce_zero_prim_int(qvec(i_phi82))
    phi83_i = enforce_zero_prim_int(qvec(i_phi83))

    last_err = None
    for mult in [1, 2, 4, 8, 16, 32]:
        sc_mu = 1.0 + 0.1 * s_hi
        eps_t0 = int(round((mult * 3e-7 / sc_mu) * SCALAR_SCALE))
        dmw = int(round((mult * 2e-6 / sc_mu) * SCALAR_SCALE))
        dmu = 8 * eps_t0 + int(round((mult * 3e-6 / sc_mu) * SCALAR_SCALE))
        dc = 8 * eps_t0 + int(round((mult * 8e-6) * SCALAR_SCALE))
        dq4 = int(round((mult * (1.5e-7 if s_lo < 20 else 3e-8) / (1.0 + 0.04 * s_hi * s_hi)) * SCALAR_SCALE)) + 5
        dq5 = int(round((mult * 8e-8 / (1.0 + 0.0004 * s_hi * s_hi)) * SCALAR_SCALE)) + 5
        dmr6 = mult * 30
        dc4 = int(round((mult * 5e-7 / (1.0 + 0.05 * s_hi)) * SCALAR_SCALE))

        C_i = quant_int(x[i_C]) + dc
        b2_i = quant_int(x[i_b2])
        c4_i = quant_int(x[i_c4]) - dc4
        lst1_i = quant_int(x[i_lst1])
        ru2_i = quant_int(x[i_ru2])
        ru3_i = quant_int(x[i_ru3])
        Mu_i = [quant_int(x[c]) + (dmu if j in (0, 2, 5) else 0) for j, c in enumerate(i_Mu)]
        Mw_i = [quant_int(x[c]) + (dmw if j in (0, 2, 5) else 0) for j, c in enumerate(i_Mw)]
        qu24_i = max(1, quant_int(x[i_qu24], nonneg=True) + dq4)
        qu34_i = max(1, quant_int(x[i_qu34], nonneg=True) + dq5)
        lu33_p_i = quant_int(x[i_lu33_p], nonneg=True)
        lu33_m_i = quant_int(x[i_lu33_m], nonneg=True)
        mr6_i = max(1, quant_int(x[i_mr6], nonneg=True) + dmr6)
        t0_w_i = [[quant_int(x[c]) + (eps_t0 if d == 0 else 0) for d, c in enumerate(i_t0_poly[m])] for m in range(K)]
        q04_w_i = [[quant_int(x[c]) for c in i_q04[m]] for m in range(K)]
        q05_w_i = [[quant_int(x[c]) for c in i_q05[m]] for m in range(K)]
        q04_ty_i = [quant_int(x[c]) for c in i_q04_tail]; q04_ty_i[2] = min(-1, q04_ty_i[2])
        q05_ty_i = [quant_int(x[c]) for c in i_q05_tail]; q05_ty_i[2] = min(-1, q05_ty_i[2])

        c0_fr = Fr(C_i + 4464660 * mr6_i, SCALAR_SCALE)
        cs_fr = Fr(-c4_i, SCALAR_SCALE) + Fr(Mu_i[0], 12 * SCALAR_SCALE) + Fr(Mw_i[0], 2 * SCALAR_SCALE)
        ca1_fr = (
            Fr(qu24_i, SCALAR_SCALE) * Fr(405, 16) * a1_max_fr
            + Fr(qu34_i, SCALAR_SCALE) * u34_a1_fr
            + Fr(lu33_p_i, SCALAR_SCALE) * u33p_a1_fr
            + Fr(ru2_i, 2 * SCALAR_SCALE) + Fr(ru3_i, 4 * SCALAR_SCALE)
            + Fr(6 * Mu_i[0] + 12 * Mu_i[1] + 4 * Mu_i[2] + 6 * Mu_i[3] + 4 * Mu_i[4] + Mu_i[5], 16 * SCALAR_SCALE)
            + Fr(12 * Mw_i[1] + 4 * Mw_i[2] + 6 * Mw_i[3] + 4 * Mw_i[4] + Mw_i[5], 8 * SCALAR_SCALE)
        )
        ca2_fr = (
            Fr(qu24_i, SCALAR_SCALE) * Fr(213, 128) * a2_max_fr
            + Fr(ru2_i, 6 * SCALAR_SCALE)
            + Fr(9 * Mu_i[0] + 12 * Mu_i[1] + 2 * Mu_i[2], 72 * SCALAR_SCALE)
            + Fr(9 * Mw_i[0] + 24 * Mw_i[1] + 4 * Mw_i[2], 36 * SCALAR_SCALE)
        )
        res_lp = linprog(
            c=[-s_lo, s_hi, 32.0, 216.0, 0.0, 0.0],
            A_ub=[
                [1.0, -1.0, 0.0, 0.0, 4.0, -4.0],
                [0.0, 0.0, -1.0, 0.0, -9.0, 39.0],
                [0.0, 0.0, 0.0, -1.0, -6.0, 6.0],
            ],
            b_ub=[-float(cs_fr), -float(ca1_fr), -float(ca2_fr)],
            bounds=[(0.0, None)] * 6,
            method="highs",
        )
        eta_i = [max(0, int(math.floor(v * SCALAR_SCALE))) for v in res_lp.x]

        def bump_up(cur_lhs_fr, target_fr):
            if cur_lhs_fr >= target_fr:
                return 0
            diff = target_fr - cur_lhs_fr
            return (diff.numerator * SCALAR_SCALE + diff.denominator - 1) // diff.denominator

        eta_i[1] += bump_up(Fr(-eta_i[0] + eta_i[1] - 4 * eta_i[4] + 4 * eta_i[5], SCALAR_SCALE), cs_fr)
        eta_i[2] += bump_up(Fr(eta_i[2] + 9 * eta_i[4] - 39 * eta_i[5], SCALAR_SCALE), ca1_fr)
        eta_i[3] += bump_up(Fr(eta_i[3] + 6 * eta_i[4] - 6 * eta_i[5], SCALAR_SCALE), ca2_fr)

        exact_val = c0_fr + (
            Fr(-eta_i[0], SCALAR_SCALE) * s_lo_fr
            + Fr(eta_i[1], SCALAR_SCALE) * s_hi_fr
            + Fr(32 * eta_i[2] + 216 * eta_i[3], SCALAR_SCALE)
        )
        bnd_fr = Fr((exact_val.numerator * 10**7) // exact_val.denominator + 1, 10**7)

        sd = {
            "s_lo": str(s_lo_fr),
            "s_hi": str(s_hi_fr),
            "bound": str(bnd_fr),
            "knots": U_KNOTS,
            "omega_op": om_int,
            "C": C_i, "b2": b2_i, "c4": c4_i, "lst1": lst1_i,
            "ru2": ru2_i, "ru3": ru3_i,
            "Mu": Mu_i, "Mw": Mw_i,
            "qu24": qu24_i, "qu34": qu34_i,
            "lu33_p": lu33_p_i, "lu33_m": lu33_m_i,
            "mr6": mr6_i, "eta": eta_i,
            "phi0": qvec(i_phi0), "phi0_b2": qvec(i_phi0_b2),
            "phik": phik_i, "psik": psik_i,
            "phi82": phi82_i, "phi83": phi83_i,
            "xiw3": qvec(i_xiw3, True),
            "a1": a1_i, "b1": b1_i, "lB1": lB1_i,
            "a2a": a2a_i, "b2a": b2a_i, "lB2a": lB2a_i,
            "a2b": a2b_i, "b2b": b2b_i, "lB2b": lB2b_i,
            "a3": a3_i, "b3": b3_i, "lB3": lB3_i,
            "stk": [qvec(i_stk[j], True) for j in range(3)],
            "stij": [qvec(i_stij[j], True) for j in range(3)],
            "stu22": [list(z_k) for _ in range(3)] if clean_row4 else [qvec(i_stu22[j], True) for j in range(3)],
            "stu32": [qvec(i_stu32[j], True) for j in range(3)],
            "tail_tk0": qvec(i_tail_tk0, True),
            "tail_tk2": qvec(i_tail_tk2, True),
            "tail_tij": qvec(i_tail_tij, True),
            "tail_tu22": [0, 0, 0] if clean_row4 else qvec(i_tail_tu22, True),
            "tail_tu32": qvec(i_tail_tu32, True),
            "t0_w": t0_w_i, "q04_w": q04_w_i, "q05_w": q05_w_i,
            "q04_tail_y": q04_ty_i, "q05_tail_y": q05_ty_i,
        }
        try:
            mdep = check_slab_pure_int(sd)
            return sd, float(x[i_top]), bnd_fr, mult, mdep
        except ValueError as e:
            last_err = e
    raise RuntimeError(f"Failed slab [{s_lo_fr}, {s_hi_fr}]: {last_err}")


def main():
    cert = {"scalar_scale": SCALAR_SCALE, "om_scale": OM_SCALE, "knots_u20": U_KNOTS, "slabs": []}
    for idx_s, (slo, shi) in enumerate(SLABS):
        sd, fl_val, bnd_fr, mult, mdep = solve_and_quantize_slab(slo, shi)
        sd_json = {k: v for k, v in sd.items() if k != "knots"}
        cert["slabs"].append(sd_json)
        print(
            f"Row {idx_s:02d} [{str(slo):>3s}, {str(shi):>3s}]: "
            f"float={fl_val:.7f}, exact_bound={bnd_fr} ({float(bnd_fr):.7f}), mult={mult}, max_bern_depth={mdep}",
            flush=True,
        )
    raw_txt = json.dumps(cert, separators=(",", ":")) + "\n"
    for out_path in [HERE / "cert_v4_sos.json", REPO_ROOT / "data" / "fourth-chaos" / "cert_v4_sos.json"]:
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(raw_txt, encoding="utf-8")
        print(f"Wrote {out_path} ({len(raw_txt)} bytes)")


if __name__ == "__main__":
    main()
