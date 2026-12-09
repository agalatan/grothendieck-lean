#!/usr/bin/env python3
"""Reproducible discovery and exact rational search for the historical coupled rows certificate.

Extracts ordinary Stein witnesses from `Grothe/Lower/RowData{06,07,09,13}.lean`, prices dilated
expectation plans at the sharp cubic first-moment upper bound `muHi = 8862269255 / 10^10` (`> √π/2`),
combines them on `row09` with the tightened antiholomorphic Stein knots from
`data/antistein-rows/antistein_0.845.json`, builds dilated expectation hulls across the nineteen
common fourth-excess slabs `s in [0, 42]`, optimizes coupled `(row06, row07)`, `(row07, row09)`,
and `(row09, row13)` segment weights from `cutLow = 2043/2560`, sharp remote cubic energy
cutoffs/tangent gains (`τ^2 + t^2 ≤ π / 4`), and `FirstChaos.weight`, prunes non-binding interior
hull knots, and verifies all outward integer grid tables in exact `fractions.Fraction` arithmetic.

Usage (from repository root):
  python3 research/identity-tail/code/coupled_07_09_13_search.py --check
  python3 research/identity-tail/code/coupled_07_09_13_search.py --write

Agent-ID: gemini-fc45
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import sys
import time
from fractions import Fraction as Q
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "research/identity-tail/code"))
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "research/identity-tail/code/radius-gain"))

try:
    import numpy as np
except ImportError:
    np = None

from coupled_stein_profile import TABLES  # noqa: E402
import first_chaos_profile as first  # noqa: E402
import retuned_rice_profile as rrp  # noqa: E402
from test_tight_shared_gate import EPS, PAD, header  # noqa: E402
from test_weighted_tight_gate import TestWeightedTightGate  # noqa: E402

PI_LO = Q(314159265358979323846, 10**20)
PI_HI = Q(314159265358979323847, 10**20)
MU_LO = Q(8862269254, 10**10)
MU_HI = Q(8862269255, 10**10)
CUT_LOW = Q(2043, 2560)
C6 = Q(4045313, 100000)
GRID_SCALE = 10**20

SLABS_19_Q = [
    (Q(0, 1), Q(1, 16)), (Q(1, 16), Q(1, 10)), (Q(1, 10), Q(3, 25)), (Q(3, 25), Q(9, 50)),
    (Q(9, 50), Q(6, 25)), (Q(6, 25), Q(13, 50)), (Q(13, 50), Q(8, 25)), (Q(8, 25), Q(7, 20)),
    (Q(7, 20), Q(9, 20)), (Q(9, 20), Q(1, 2)), (Q(1, 2), Q(3, 4)), (Q(3, 4), Q(6, 5)),
    (Q(6, 5), Q(5, 4)), (Q(5, 4), Q(2, 1)), (Q(2, 1), Q(4, 1)), (Q(4, 1), Q(8, 1)),
    (Q(8, 1), Q(10, 1)), (Q(10, 1), Q(16, 1)), (Q(16, 1), Q(42, 1)),
]
PARENT_09 = [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 7, 7, 8, 9, 10, 10, 11]
MAX_STOP_ROW = {6: Q(316, 1000), 7: Q(316, 1000), 9: Q(276, 1000), 13: Q(232, 1000)}


def q_floor(q: Q) -> int:
    return q.numerator // q.denominator


def q_ceil(q: Q) -> int:
    return -((-q.numerator) // q.denominator)


def q_str(q: Q) -> str:
    return f"{q.numerator}/{q.denominator}" if q.denominator != 1 else str(q.numerator)


def ceil_sqrt_q(q: Q, den: int = 10**12) -> Q:
    if q == 0:
        return Q(0)
    rhs = q.numerator * den * den
    k = math.isqrt((rhs - 1) // q.denominator) + 1
    ans = Q(k, den)
    assert ans * ans >= q
    return ans


def tau_sq_sharp(l_q: Q) -> Q:
    return PI_HI / 4 - l_q * l_q


def tau_sq_tang(t0_q: Q, t_q: Q) -> Q:
    return PI_HI / 4 + t0_q * t0_q - 2 * t0_q * t_q


def load_row_witness_pool(idx: int):
    txt = (ROOT / f"Grothe/Lower/RowData{idx:02d}.lean").read_text(encoding="utf-8")
    qs = re.findall(r'"([^"]*)"', txt)
    mesh_vs = [Q(t) for t in qs[1].split(",") if t]
    n_vs = len(mesh_vs)
    pool = []
    for ci, c_str in enumerate(qs[2:]):
        _, _, _, bank_s, nodes_s = c_str.split("|")
        bank = [[Q(int(t), 10000000) for t in b.split(",") if t] for b in bank_s.split(";") if b]
        for ni, n_str in enumerate(nodes_s.split(";")):
            if not n_str:
                continue
            sig_s, poly_s, cuts_s = n_str.split(":")
            sig = Q(sig_s)
            a0, a1, a2, a4, a6 = [Q(t) for t in poly_s.split(",")]
            ctoks = [t for t in cuts_s.split(",") if t]
            cuts = []
            for k in range(0, len(ctoks), 2):
                wt = Q(int(ctoks[k]), 10000000000)
                bi = int(ctoks[k + 1])
                cvec = bank[bi]
                assert len(cvec) == n_vs + 2
                cuts.append((wt, cvec[n_vs], cvec[n_vs + 1]))
            pool.append((ci, ni, sig, a0, a1, a2, a4, a6, cuts))
    return mesh_vs, pool


def exact_offset_q(d: Q, cuts) -> Q:
    d2 = d * d
    d4 = d2 * d2
    tot = Q(0)
    for wt, beta, alpha in cuts:
        tot += wt * (beta * beta - (beta + (d2 - 1) * alpha) ** 2 + 2 * alpha * alpha * (d4 - 1) / 3)
    return tot


def exact_node_cost_q(p, d: Q, s: Q, root: Q) -> Q:
    _, _, _, a0, a1, a2, a4, a6, cuts = p
    d2 = d * d
    d4 = d2 * d2
    d6 = d4 * d2
    return (
        a0 + a1 * MU_HI * d + a2 * d2 + a4 * (2 + s) * d4
        + a6 * (6 + 9 * s + C6 * s * root) * d6 - exact_offset_q(d, cuts)
    )


def discover_certificate() -> dict:
    assert (2 * MU_LO) ** 2 < PI_LO and (2 * MU_HI) ** 2 > PI_HI
    TestWeightedTightGate.setUpClass()
    source = TestWeightedTightGate()
    raw_headers = {idx: header(idx)[0] for idx in range(1, 15)}
    node_lists = {
        idx: [tuple(map(Q, xy.split(":"))) for xy in header(idx)[1].split(";")]
        for idx in range(1, 15)
    }

    delta = raw_headers[8][2]
    assert all(raw_headers[idx][2] == delta for idx in (6, 7, 9, 13))

    def exact_row_gate_tuple(idx: int):
        _, _, dlt, kappa, _, _, m11, m12, m13, m22, m23, m33, b1, b2, b3 = raw_headers[idx]
        n11 = m11 - (EPS - dlt) + 2 * (dlt * b1)
        x12 = m12 + dlt * b2
        y13 = m13 + dlt * b3
        base = kappa * dlt * dlt - dlt
        return (n11, x12, y13, m22, m23, m33, base)

    gate_tups = {idx: exact_row_gate_tuple(idx) for idx in (6, 7, 8, 9, 13)}

    def exact_pair_gain_q(i: int, j: int, th: Q) -> Q:
        gi, gj = gate_tups[i], gate_tups[j]
        n, x, y, a, b, c, base = [((1 - th) * u + th * v) for u, v in zip(gi, gj)]
        det = a * c - b * b
        assert a > 0 and det > 0
        return n - (c * x * x - 2 * b * x * y + a * y * y) / det - base

    pools = {idx: load_row_witness_pool(idx) for idx in (6, 7, 9, 13)}
    assert pools[7][0] == pools[9][0] and pools[6][0] == pools[13][0]
    mu_hi_f = float(MU_HI)

    def build_dense_pool_plans(idx: int, target_sigs_q: list[Q]):
        _, pool = pools[idx]
        p_sig_f = [float(p[2]) for p in pool]
        p_a0_f = [float(p[3]) for p in pool]
        p_a1_f = [float(p[4]) for p in pool]
        p_a2_f = [float(p[5]) for p in pool]
        p_a4_f = [float(p[6]) for p in pool]
        p_a6_f = [float(p[7]) for p in pool]
        off_c0_f, off_c2_f, off_c4_f = [], [], []
        for p in pool:
            c0 = c2 = c4 = 0.0
            for wt, bc, ac in p[8]:
                wf, bf, af = float(wt), float(bc), float(ac)
                c0 += wf * (bf * bf - (bf - af) ** 2 - (2.0 / 3.0) * af * af)
                c2 += wf * (-2.0 * af * (bf - af))
                c4 += wf * (-(1.0 / 3.0) * af * af)
            off_c0_f.append(c0)
            off_c2_f.append(c2)
            off_c4_f.append(c4)

        if np is not None:
            p_sig = np.array(p_sig_f)
            p_a0 = np.array(p_a0_f)
            p_a1 = np.array(p_a1_f)
            p_a2 = np.array(p_a2_f)
            p_a4 = np.array(p_a4_f)
            p_a6 = np.array(p_a6_f)
            off_c0 = np.array(off_c0_f)
            off_c2 = np.array(off_c2_f)
            off_c4 = np.array(off_c4_f)

        slab_roots = [(slo, shi, ceil_sqrt_q(slo), ceil_sqrt_q(shi)) for slo, shi in SLABS_19_Q]
        out_slabs = []
        for slo, shi, rl_q, rh_q in slab_roots:
            sl_f, sh_f = float(slo), float(shi)
            m4l, m4h = 2.0 + sl_f, 2.0 + sh_f
            m6l = 6.0 + 9.0 * sl_f + float(C6) * sl_f * float(rl_q)
            m6h = 6.0 + 9.0 * sh_f + float(C6) * sh_f * float(rh_q)
            pts = [(Q(0), node_lists[idx][0][1], ("zero", None))]
            for z_q in target_sigs_q:
                zf = float(z_q)
                if np is not None:
                    d = zf / p_sig
                    mask = (d > 0.0) & (d <= 2.5)
                    idxs = np.nonzero(mask)[0]
                    dm = d[mask]
                    d2 = dm * dm
                    d4 = d2 * d2
                    d6 = d4 * d2
                    off = off_c0[mask] + off_c2[mask] * d2 + off_c4[mask] * d4
                    base = p_a0[mask] + p_a1[mask] * mu_hi_f * dm + p_a2[mask] * d2 - off
                    vmax = np.maximum(
                        base + p_a4[mask] * m4l * d4 + p_a6[mask] * m6l * d6,
                        base + p_a4[mask] * m4h * d4 + p_a6[mask] * m6h * d6,
                    )
                    best_k = int(idxs[int(np.argmin(vmax))])
                else:
                    best_k = -1
                    best_vm = float("inf")
                    for k_i, ps in enumerate(p_sig_f):
                        dm = zf / ps
                        if 0.0 < dm <= 2.5:
                            d2 = dm * dm
                            d4 = d2 * d2
                            d6 = d4 * d2
                            off = off_c0_f[k_i] + off_c2_f[k_i] * d2 + off_c4_f[k_i] * d4
                            base = p_a0_f[k_i] + p_a1_f[k_i] * mu_hi_f * dm + p_a2_f[k_i] * d2 - off
                            vm = max(
                                base + p_a4_f[k_i] * m4l * d4 + p_a6_f[k_i] * m6l * d6,
                                base + p_a4_f[k_i] * m4h * d4 + p_a6_f[k_i] * m6h * d6,
                            )
                            if vm < best_vm:
                                best_vm = vm
                                best_k = k_i
                p_win = pool[best_k]
                ratio_q = z_q / p_win[2]
                assert p_win[2] * ratio_q == z_q and ratio_q > 0
                exact_v = max(
                    exact_node_cost_q(p_win, ratio_q, slo, rl_q),
                    exact_node_cost_q(p_win, ratio_q, shi, rh_q),
                )
                cap_up = Q(q_ceil(exact_v * 10**12), 10**12)
                assert exact_node_cost_q(p_win, ratio_q, slo, rl_q) <= cap_up
                assert exact_node_cost_q(p_win, ratio_q, shi, rh_q) <= cap_up
                pts.append((z_q, cap_up, ("plan", (p_win[0], p_win[1], ratio_q, rl_q, rh_q))))
            out_slabs.append((slo, shi, pts))
        return out_slabs

    sigs_06_q = sorted(set(
        [Q(10 * k, 1000) for k in range(1, 24)]
        + [Q(240 + 2 * k, 1000) for k in range(38)]
        + [MAX_STOP_ROW[6]]
    ))
    sigs_07_q = sorted(set(
        [Q(10 * k, 1000) for k in range(1, 19)]
        + [Q(185 + 2 * k, 1000) for k in range(34)]
        + [Q(410 + k, 2000) for k in range(85)]
        + [Q(252 + 2 * k, 1000) for k in range(32)]
        + [MAX_STOP_ROW[7]]
    ))
    sigs_09_q = sorted(set(
        [Q(10 * k, 1000) for k in range(1, 19)]
        + [Q(180 + 2 * k, 1000) for k in range(36)]
        + [Q(380 + k, 2000) for k in range(115)]
        + [Q(252 + 2 * k, 1000) for k in range(12)]
        + [MAX_STOP_ROW[9]]
    ))
    sigs_13_q = sorted(set(
        [Q(5 * k, 1000) for k in range(1, 37)]
        + [Q(180 + 2 * k, 1000) for k in range(26)]
        + [Q(380 + k, 2000) for k in range(52)]
        + [MAX_STOP_ROW[13]]
    ))

    raw_plans = {
        6: build_dense_pool_plans(6, sigs_06_q),
        7: build_dense_pool_plans(7, sigs_07_q),
        9: build_dense_pool_plans(9, sigs_09_q),
        13: build_dense_pool_plans(13, sigs_13_q),
    }

    a845 = json.loads((ROOT / "data/antistein-rows/antistein_0.845.json").read_text(encoding="utf-8"))
    c0_map = {
        6: node_lists[6][0][1],
        7: node_lists[7][0][1],
        9: Q(a845["nodes"][0][1]),
        13: node_lists[13][0][1],
    }

    def build_full_hull(idx: int, s_i: int):
        _, _, pts_raw = raw_plans[idx][s_i]
        candidates = list(pts_raw)
        if idx == 9:
            p_idx = PARENT_09[s_i]
            pcell = a845["cells"][p_idx]
            psl, psh = Q(pcell["s_lo"]), Q(pcell["s_hi"])
            for k_idx, nd in enumerate(pcell["nodes"]):
                z_nd = Q(0) if nd["kind"] == "zero" else Q(nd["sigma"])
                if z_nd > MAX_STOP_ROW[9]:
                    continue
                knd = nd["kind"]
                if knd == "zero":
                    candidates.append((Q(0), c0_map[9], ("old09", (p_idx, k_idx))))
                elif knd in ("quad", "anti"):
                    candidates.append((z_nd, Q(nd["val"]), ("old09", (p_idx, k_idx))))
                else:
                    a0, a1, a2, a4, a6 = (Q(nd[k]) for k in ("a0", "a1", "a2", "a4", "a6"))
                    rl, rh = Q(nd["sb_lo"]), Q(nd["sb_hi"])
                    v = max(
                        a0 + Q(93, 100) * a1 + a2 + a4 * (2 + psl) + a6 * (6 + 9 * psl + C6 * psl * rl),
                        a0 + Q(93, 100) * a1 + a2 + a4 * (2 + psh) + a6 * (6 + 9 * psh + C6 * psh * rh),
                    )
                    candidates.append((z_nd, v, ("old09", (p_idx, k_idx))))
        candidates.sort(key=lambda t: (t[0], t[1], 0 if t[2][0] in ("zero", "old09") else 1))
        dedup = []
        for z_q, v_q, src in candidates:
            if z_q > MAX_STOP_ROW[idx]:
                continue
            if dedup and dedup[-1][0] == z_q:
                continue
            dedup.append((z_q, v_q, src))
        assert dedup[0][0] == 0 and dedup[-1][0] == MAX_STOP_ROW[idx]
        hull = []
        for z_q, v_q, src in dedup:
            while len(hull) >= 2:
                (x1, y1, _), (x2, y2, _) = hull[-2], hull[-1]
                if (v_q - y2) * (x2 - x1) > (y2 - y1) * (z_q - x2):
                    break
                hull.pop()
            hull.append((z_q, v_q, src))
        assert hull[0][0] == 0 and hull[-1][0] == MAX_STOP_ROW[idx]
        return hull

    full_hulls = {idx: [build_full_hull(idx, s_i) for s_i in range(19)] for idx in (6, 7, 9, 13)}

    def prune_hull_smart(hull, s_i: int):
        def point_tol(xm: Q) -> Q:
            if s_i >= 12:
                return Q(1, 10**6) if Q(180, 1000) <= xm <= Q(246, 1000) else Q(1, 10**5)
            if s_i >= 8:
                return Q(1, 10**7) if Q(185, 1000) <= xm <= Q(246, 1000) else Q(5, 10**6)
            if Q(190, 1000) <= xm <= Q(246, 1000):
                return Q(10, 10**9)
            if Q(246, 1000) < xm <= Q(316, 1000):
                return Q(2, 10**6)
            if Q(170, 1000) <= xm <= Q(248, 1000):
                return Q(5, 10**7)
            return Q(5, 10**6)

        kept = [0, len(hull) - 1]
        while True:
            worst_ratio = Q(0)
            worst_idx = -1
            kept_sorted = sorted(kept)
            for a_i, b_i in zip(kept_sorted[:-1], kept_sorted[1:]):
                x0, y0, _ = hull[a_i]
                x1, y1, _ = hull[b_i]
                for m_i in range(a_i + 1, b_i):
                    xm, ym, _ = hull[m_i]
                    y_chord = y0 + (y1 - y0) * (xm - x0) / (x1 - x0)
                    rat = (y_chord - ym) / point_tol(xm)
                    if rat > worst_ratio:
                        worst_ratio = rat
                        worst_idx = m_i
            if worst_ratio <= 1 or worst_idx == -1:
                break
            kept.append(worst_idx)
        return [hull[i] for i in sorted(kept)]

    pruned_hulls = {
        idx: [prune_hull_smart(full_hulls[idx][s_i], s_i) for s_i in range(19)]
        for idx in (6, 7, 9, 13)
    }

    def make_grid_group(s_i: int, hull):
        slo, shi = SLABS_19_Q[s_i]
        sh_lo = q_floor(GRID_SCALE * slo)
        sh_hi = q_ceil(GRID_SCALE * shi)
        rects = []
        for (x0, y0, _), (x1, y1, _) in zip(hull[:-1], hull[1:]):
            slope = (y1 - y0) / (x1 - x0)
            inter = y0 - slope * x0
            rects.append((
                sh_lo, sh_hi, q_floor(GRID_SCALE * x0), q_ceil(GRID_SCALE * x1),
                q_ceil(GRID_SCALE * inter), q_ceil(GRID_SCALE * slope),
            ))
        return (sh_lo, sh_hi, rects)

    groups = {idx: [make_grid_group(s_i, pruned_hulls[idx][s_i]) for s_i in range(19)] for idx in (6, 7, 9, 13)}

    pair_overlaps = {}
    for idx_l, idx_r in [(6, 7), (7, 9), (9, 13)]:
        ovs = []
        for s_i in range(19):
            for l_r in groups[idx_l][s_i][2]:
                for r_r in groups[idx_r][s_i][2]:
                    lo = max(l_r[2], r_r[2])
                    hi = min(l_r[3], r_r[3])
                    if lo <= hi:
                        ovs.append((lo, hi, l_r[4], l_r[5], r_r[4], r_r[5]))
        pair_overlaps[(idx_l, idx_r)] = ovs

    def min_grid_bound_for_pair(idx_l: int, idx_r: int, stop_q: Q, w_q: Q, k_q: Q) -> Q:
        stop_z = q_ceil(GRID_SCALE * stop_q)
        w_den = w_q.denominator
        w8 = w_den - w_q.numerator
        w9 = w_q.numerator
        curv_z = w_den * q_floor(GRID_SCALE * k_q)
        assert curv_z > 0
        s_grid = GRID_SCALE
        s2 = s_grid * s_grid
        c4 = 4 * curv_z
        c2 = 2 * curv_z
        max_m_req = 0
        for lo, hi_raw, la, lb, ra, rb in pair_overlaps[(idx_l, idx_r)]:
            hi = stop_z if stop_z < hi_raw else hi_raw
            if lo <= hi:
                base_ab = w8 * la + w9 * ra
                b = (w8 * lb + w9 * rb) * s_grid
                if b <= c2 * lo:
                    c_req = b * lo - curv_z * lo * lo
                elif c2 * hi <= b:
                    c_req = b * hi - curv_z * hi * hi
                else:
                    c_req = -((-b * b) // c4)
                rhs_m = base_ab + (-((-c_req) // s2))
                m_req = -((-rhs_m) // w_den)
                if m_req > max_m_req:
                    max_m_req = m_req
        m14 = -((-max_m_req) // 10**6)
        bound_q = Q(m14, 10**14)
        assert q_floor(GRID_SCALE * bound_q) >= max_m_req
        return bound_q

    def check_slab_rects_exact(l_rects, r_rects, stop_q: Q, w_q: Q, k_q: Q, bound_q: Q) -> bool:
        stop_z = q_ceil(GRID_SCALE * stop_q)
        w_den = w_q.denominator
        w8 = w_den - w_q.numerator
        w9 = w_q.numerator
        curv_z = w_den * q_floor(GRID_SCALE * k_q)
        bud_z = w_den * q_floor(GRID_SCALE * bound_q)
        if curv_z <= 0:
            return False
        s_grid = GRID_SCALE
        s2 = s_grid * s_grid
        for l_rect in l_rects:
            for r_rect in r_rects:
                lo = max(l_rect[2], r_rect[2])
                hi = min(stop_z, min(l_rect[3], r_rect[3]))
                if lo <= hi:
                    if lo < 0:
                        return False
                    a = (bud_z - w8 * l_rect[4] - w9 * r_rect[4]) * s2
                    b = (w8 * l_rect[5] + w9 * r_rect[5]) * s_grid
                    if b <= 2 * curv_z * lo:
                        if 0 > a - b * lo + curv_z * lo * lo:
                            return False
                    elif 2 * curv_z * hi <= b:
                        if 0 > a - b * hi + curv_z * hi * hi:
                            return False
                    else:
                        if b * b > 4 * curv_z * a:
                            return False
        return True

    def verify_grid_check_exact(idx_l: int, idx_r: int, stop_q: Q, w_q: Q, k_q: Q, bound_q: Q):
        for s_i in range(19):
            assert check_slab_rects_exact(groups[idx_l][s_i][2], groups[idx_r][s_i][2], stop_q, w_q, k_q, bound_q)

    caps_row = {6: raw_headers[6][5], 7: raw_headers[7][5], 9: Q(a845["cap"]), 13: raw_headers[13][5]}
    kappas_row = {idx: raw_headers[idx][3] for idx in (6, 7, 9, 13)}
    env_rows = {
        6: (raw_headers[6][0], raw_headers[6][1], 2 * raw_headers[6][1] ** 2 / EPS + caps_row[6] + PAD),
        7: (raw_headers[7][0], raw_headers[7][1], 2 * raw_headers[7][1] ** 2 / EPS + caps_row[7] + PAD),
        9: source.rows[9],
        13: (raw_headers[13][0], raw_headers[13][1], 2 * raw_headers[13][1] ** 2 / EPS + caps_row[13] + PAD),
    }

    cut_67_79 = Q(41, 50)
    knots_67 = sorted(set(
        [CUT_LOW]
        + [Q(k, 1000) for k in range(799, 820)]
        + [cut_67_79]
    ))
    knots_79 = sorted(set(
        [cut_67_79]
        + [Q(k, 1000) for k in range(821, 834)]
        + [Q(k, 4000) for k in range(3334, 3366)]
        + [Q(k, 8000) for k in range(6696, 6721)]
        + [Q(k, 40000) for k in range(33526, 33539)]
        + [Q(8420, 10000), Q(8430, 10000), Q(27, 32)]
    ))
    knots_913 = sorted(set(
        [Q(27, 32)]
        + [Q(k, 2000) for k in range(1688, 1697)]
        + [Q(k, 8000) for k in range(6784, 6825)]
        + [Q(k, 40000) for k in range(33982, 33995)]
        + [Q(k, 2000) for k in range(1707, 1721)]
        + [Q(k, 400) for k in range(345, 355)]
        + [Q(8855, 10000), Q(8860, 10000), Q(88615, 100000), MU_HI]
    ))

    def quantize_stop(pair_id: int, l_q: Q) -> Q:
        t2_pos = max(Q(0), tau_sq_sharp(l_q))
        raw_stop = ceil_sqrt_q(t2_pos * delta * delta, 10**10)
        in_apex = (Q(8381, 10000) <= l_q <= Q(8385, 10000)) or (Q(8495, 10000) <= l_q <= Q(8499, 10000))
        in_peak = (Q(8365, 10000) <= l_q <= Q(8405, 10000)) or (Q(8485, 10000) <= l_q <= Q(8525, 10000))
        if in_apex:
            st = Q(q_ceil(raw_stop * 40000), 40000)
        elif in_peak:
            st = Q(q_ceil(raw_stop * 4000), 4000)
        elif Q(190, 1000) <= raw_stop <= Q(246, 1000):
            st = Q(q_ceil(raw_stop * 2000), 2000)
        else:
            st = Q(q_ceil(raw_stop * 200), 200)
        max_allowed = MAX_STOP_ROW[6] if pair_id == 0 else (MAX_STOP_ROW[9] if pair_id == 1 else MAX_STOP_ROW[13])
        assert st <= max_allowed
        assert max(Q(0), tau_sq_sharp(l_q)) * delta * delta <= st * st
        return st

    disc_cache = {}
    disc_float_cache = {}

    def get_raw_discount(idx_l: int, idx_r: int, stop_q: Q, w_q: Q, mu_r_q: Q) -> tuple[Q, Q]:
        key = (idx_l, idx_r, stop_q, w_q, mu_r_q)
        if key not in disc_cache:
            gain_q = exact_pair_gain_q(idx_l, idx_r, w_q) + mu_r_q
            k_q = ((1 - w_q) * kappas_row[idx_l] + w_q * kappas_row[idx_r]) + gain_q / (delta * delta)
            bound_q = min_grid_bound_for_pair(idx_l, idx_r, stop_q, w_q, k_q)
            base_cap = (1 - w_q) * caps_row[idx_l] + w_q * caps_row[idx_r]
            assert bound_q >= 0
            dr_q = base_cap - bound_q
            disc_cache[key] = (dr_q, bound_q)
            disc_float_cache[key] = float(dr_q)
        return disc_cache[key]

    env_rows_f = {idx: (float(e), float(b), float(c)) for idx, (e, b, c) in env_rows.items()}
    pen_f = {
        (i, j): float((2 / EPS) * (env_rows[i][1] - env_rows[j][1]) ** 2)
        for i, j in [(6, 7), (7, 9), (9, 13)]
    }

    def exact_segment_cap(idx_l: int, idx_r: int, l_q: Q, h_q: Q, w_l: Q, w_r: Q, d_l: Q, d_r: Q, tilt: Q) -> Q:
        e_l, b_l, c_l = env_rows[idx_l]
        e_r, b_r, c_r = env_rows[idx_r]
        pen = (2 / EPS) * (b_l - b_r) ** 2

        def val(t, w, d):
            return t * t - 2 * ((1 - w) * e_l + w * e_r) * t + ((1 - w) * c_l + w * c_r - pen * w * (1 - w)) - d + tilt * t * t

        q0 = val(l_q, w_l, d_l)
        q1 = val(h_q, w_r, d_r)
        qm = val((l_q + h_q) / 2, (w_l + w_r) / 2, (d_l + d_r) / 2)
        q2 = 2 * (q1 + q0 - 2 * qm)
        q1_lin = q1 - q0 - q2
        e = max(q0, q0 + q1_lin + q2)
        if q2 < 0:
            v = -q1_lin / (2 * q2)
            if 0 <= v <= 1:
                e = max(e, q0 + q1_lin * v + q2 * v * v)
        return e

    segs_57, _ = rrp.candidates()

    def compute_low_worst(w_fc: Q) -> Q:
        a_c = (1 - w_fc) * (1 - first.NU)
        b_c = w_fc
        c_c = (1 - w_fc) * first.NU
        lw = Q(0)
        for s in segs_57:
            if s.low >= CUT_LOW:
                continue
            assert s.high <= CUT_LOW
            a2, a1, a0 = s.hat
            dl = s.high - s.low
            c2 = a_c * a2 + b_c * dl * dl
            c1 = a_c * a1 + b_c * 2 * s.low * dl
            c0 = a_c * a0 + c_c + b_c * s.low * s.low
            vals = [c0, c0 + c1 + c2]
            if c2 < 0:
                xs = -c1 / (2 * c2)
                if 0 < xs < 1:
                    vals.append(c0 + c1 * xs + c2 * xs * xs)
            lw = max(lw, max(vals))
        return lw

    pair_defs = [(0, (6, 7), knots_67), (1, (7, 9), knots_79), (2, (9, 13), knots_913)]

    def optimize_all_segments(w_fc: Q):
        a_c = (1 - w_fc) * (1 - first.NU)
        b_c = w_fc
        c_c = (1 - w_fc) * first.NU
        tilt = b_c / a_c
        tilt_f = float(tilt)
        segs_out = []
        worst_cap = Q(0)
        coarse_ws = [Q(k, 1000) for k in range(0, 1001, 25)]
        w_float = {Q(k, 1000): k / 1000.0 for k in range(1001)}
        for pair_id, (idx_l, idx_r), knots in pair_defs:
            el_f, _, cl_f = env_rows_f[idx_l]
            er_f, _, cr_f = env_rows_f[idx_r]
            pf = pen_f[(idx_l, idx_r)]
            for l_q, h_q in zip(knots[:-1], knots[1:]):
                st_q = quantize_stop(pair_id, l_q)
                t0_q = (l_q + h_q) / 2
                lf, hf = float(l_q), float(h_q)
                l_t2_base = (1.0 + tilt_f) * lf * lf
                h_t2_base = (1.0 + tilt_f) * hf * hf
                is_hot = (Q(8332, 10000) <= l_q <= Q(8420, 10000)) or (Q(8475, 10000) <= l_q <= Q(8540, 10000))
                mu_cands = [Q(4 * k, 10000) for k in range(9)] if is_hot else [Q(0)]
                best_seg = None
                best_sc = Q(100)
                for mu_r in mu_cands:
                    t2_l = tau_sq_tang(t0_q, l_q) if mu_r > 0 else Q(0)
                    t2_h = tau_sq_tang(t0_q, h_q) if mu_r > 0 else Q(0)
                    m_tl_f = float(mu_r * t2_l)
                    m_th_f = float(mu_r * t2_h)

                    def pt_val_l(w):
                        key = (idx_l, idx_r, st_q, w, mu_r)
                        if key not in disc_float_cache:
                            get_raw_discount(idx_l, idx_r, st_q, w, mu_r)
                        wf = w_float[w]
                        omw = 1.0 - wf
                        dr_f = disc_float_cache[key] - m_tl_f
                        return l_t2_base - 2.0 * (omw * el_f + wf * er_f) * lf + (omw * cl_f + wf * cr_f - pf * wf * omw) - dr_f

                    def pt_val_h(w):
                        key = (idx_l, idx_r, st_q, w, mu_r)
                        if key not in disc_float_cache:
                            get_raw_discount(idx_l, idx_r, st_q, w, mu_r)
                        wf = w_float[w]
                        omw = 1.0 - wf
                        dr_f = disc_float_cache[key] - m_th_f
                        return h_t2_base - 2.0 * (omw * el_f + wf * er_f) * hf + (omw * cl_f + wf * cr_f - pf * wf * omw) - dr_f

                    c_wl = min(coarse_ws, key=pt_val_l)
                    c_wr = min(coarse_ws, key=pt_val_h)
                    kl0, kr0 = c_wl.numerator * (1000 // c_wl.denominator), c_wr.numerator * (1000 // c_wr.denominator)
                    step_w = 1 if is_hot else 5
                    wl_cands = [Q(k, 1000) for k in range(max(0, kl0 - 26), min(1000, kl0 + 26) + 1, step_w)]
                    wr_cands = [Q(k, 1000) for k in range(max(0, kr0 - 26), min(1000, kr0 + 26) + 1, step_w)]
                    best_wl = min(wl_cands, key=pt_val_l)
                    best_wr = min(wr_cands, key=pt_val_h)
                    d_raw_l, _ = get_raw_discount(idx_l, idx_r, st_q, best_wl, mu_r)
                    d_raw_r, _ = get_raw_discount(idx_l, idx_r, st_q, best_wr, mu_r)
                    sc = exact_segment_cap(
                        idx_l, idx_r, l_q, h_q, best_wl, best_wr,
                        d_raw_l - mu_r * t2_l, d_raw_r - mu_r * t2_h, tilt,
                    )
                    if sc < best_sc:
                        best_sc = sc
                        best_seg = (pair_id, l_q, h_q, best_wl, best_wr, t0_q, st_q, True, mu_r, d_raw_l, d_raw_r, sc)
                seg_b = a_c * best_sc + c_c
                if seg_b > worst_cap:
                    worst_cap = seg_b
                segs_out.append((seg_b, best_seg))
        return worst_cap, segs_out

    best_overall = None
    for w_num in range(258, 292, 3):
        w_fc = Q(w_num, 1000000)
        w_cap, segs_out = optimize_all_segments(w_fc)
        g_cap = max(w_cap, compute_low_worst(w_fc))
        if best_overall is None or g_cap < best_overall[0]:
            best_overall = (g_cap, w_fc, segs_out)

    w_c6 = int(best_overall[1] * 1000000)
    for w_num in range(w_c6 - 3, w_c6 + 4):
        w_fc = Q(w_num, 1000000)
        w_cap, segs_out = optimize_all_segments(w_fc)
        g_cap = max(w_cap, compute_low_worst(w_fc))
        if g_cap < best_overall[0]:
            best_overall = (g_cap, w_fc, segs_out)

    w_center = int(best_overall[1] * 10**8)
    for w_num8 in range(w_center - 90, w_center + 91, 10):
        w_fc = Q(w_num8, 10**8)
        w_cap, segs_out = optimize_all_segments(w_fc)
        g_cap = max(w_cap, compute_low_worst(w_fc))
        if g_cap < best_overall[0]:
            best_overall = (g_cap, w_fc, segs_out)

    global_exact, w_fc_win, segs_win = best_overall
    a_c = (1 - w_fc_win) * (1 - first.NU)
    b_c = w_fc_win
    c_c = (1 - w_fc_win) * first.NU
    low_worst = compute_low_worst(w_fc_win)
    assert low_worst <= global_exact
    cap_12 = Q(q_ceil(global_exact * 10**12), 10**12)
    endpoint_q = 1 / cap_12
    rounded_10 = Q(q_ceil(endpoint_q * 10**10) - 1, 10**10)
    assert rounded_10 < endpoint_q <= rounded_10 + Q(1, 10**10)

    pair_map = {0: (6, 7), 1: (7, 9), 2: (9, 13)}
    active_prices = {0: {}, 1: {}, 2: {}}
    active_checks = {0: [], 1: [], 2: []}
    for _, seg in segs_win:
        pair_id, l_q, h_q, w_l, w_r, t0_q, st_q, _, mu_r, d_raw_l, d_raw_r, _ = seg
        idx_l, idx_r = pair_map[pair_id]
        active_prices[pair_id].setdefault(st_q, {})
        for w_ep, d_raw in [(w_l, d_raw_l), (w_r, d_raw_r)]:
            _, bnd = disc_cache[(idx_l, idx_r, st_q, w_ep, mu_r)]
            gain_q = exact_pair_gain_q(idx_l, idx_r, w_ep) + mu_r
            k_q = ((1 - w_ep) * kappas_row[idx_l] + w_ep * kappas_row[idx_r]) + gain_q / (delta * delta)
            if (st_q, w_ep, mu_r) not in {(c[0], c[1], c[2]) for c in active_checks[pair_id]}:
                verify_grid_check_exact(idx_l, idx_r, st_q, w_ep, k_q, bnd)
                active_checks[pair_id].append((st_q, w_ep, mu_r, k_q, bnd))
            active_prices[pair_id][st_q][(w_ep, mu_r)] = d_raw
        t2_l = tau_sq_tang(t0_q, l_q) if mu_r > 0 else Q(0)
        t2_h = tau_sq_tang(t0_q, h_q) if mu_r > 0 else Q(0)
        sc_chk = exact_segment_cap(
            idx_l, idx_r, l_q, h_q, w_l, w_r, d_raw_l - mu_r * t2_l, d_raw_r - mu_r * t2_h, b_c / a_c,
        )
        assert sc_chk <= (cap_12 - c_c) / a_c

    pre_checks = {
        p_id: sorted(
            [
                (
                    q_ceil(GRID_SCALE * st_q),
                    w_ep.denominator - w_ep.numerator,
                    w_ep.numerator,
                    w_ep.denominator * q_floor(GRID_SCALE * k_q),
                    w_ep.denominator * q_floor(GRID_SCALE * bnd),
                )
                for st_q, w_ep, _, k_q, bnd in active_checks[p_id]
            ],
            key=lambda t: t[0],
            reverse=True,
        )
        for p_id in (0, 1, 2)
    }

    def check_pre_rects(l_rects, r_rects, checks_z) -> bool:
        s_grid = GRID_SCALE
        s2 = s_grid * s_grid
        for l_rect in l_rects:
            l2, l3, l4, l5 = l_rect[2], l_rect[3], l_rect[4], l_rect[5]
            for r_rect in r_rects:
                lo = l2 if l2 >= r_rect[2] else r_rect[2]
                hi_raw = l3 if l3 <= r_rect[3] else r_rect[3]
                if lo <= hi_raw:
                    if lo < 0:
                        return False
                    r4, r5 = r_rect[4], r_rect[5]
                    for stop_z, w8, w9, curv_z, bud_z in checks_z:
                        if stop_z < lo:
                            break
                        if curv_z <= 0:
                            return False
                        hi = stop_z if stop_z < hi_raw else hi_raw
                        a = (bud_z - w8 * l4 - w9 * r4) * s2
                        b = (w8 * l5 + w9 * r5) * s_grid
                        if b <= 2 * curv_z * lo:
                            if 0 > a - b * lo + curv_z * lo * lo:
                                return False
                        elif 2 * curv_z * hi <= b:
                            if 0 > a - b * hi + curv_z * hi * hi:
                                return False
                        else:
                            if b * b > 4 * curv_z * a:
                                return False
        return True

    rel_pairs_map = {
        6: [(0, 6, 7)],
        7: [(0, 6, 7), (1, 7, 9)],
        9: [(1, 7, 9), (2, 9, 13)],
        13: [(2, 9, 13)],
    }
    for idx in (6, 13, 7, 9):
        rel_pairs = rel_pairs_map[idx]
        for s_i in range(19):
            slo, shi = SLABS_19_Q[s_i]
            sh_lo = q_floor(GRID_SCALE * slo)
            sh_hi = q_ceil(GRID_SCALE * shi)
            changed = True
            while changed:
                changed = False
                hull = pruned_hulls[idx][s_i]
                order = sorted(range(1, len(hull) - 1), key=lambda m: (0 if hull[m][2][0] == "plan" else 1, m))
                for m in order:
                    (x0, y0, _), (x1, y1, _) = hull[m - 1], hull[m + 1]
                    slope = (y1 - y0) / (x1 - x0)
                    inter = y0 - slope * x0
                    merged_rect = [(
                        sh_lo, sh_hi, q_floor(GRID_SCALE * x0), q_ceil(GRID_SCALE * x1),
                        q_ceil(GRID_SCALE * inter), q_ceil(GRID_SCALE * slope),
                    )]
                    ok = True
                    for p_id, i_l, i_r in rel_pairs:
                        l_rs = merged_rect if idx == i_l else groups[i_l][s_i][2]
                        r_rs = merged_rect if idx == i_r else groups[i_r][s_i][2]
                        if not check_pre_rects(l_rs, r_rs, pre_checks[p_id]):
                            ok = False
                            break
                    if ok:
                        cand_hull = hull[:m] + hull[m + 1:]
                        pruned_hulls[idx][s_i] = cand_hull
                        groups[idx][s_i] = make_grid_group(s_i, cand_hull)
                        changed = True
                        break

    for p_id, (idx_l, idx_r) in [(0, (6, 7)), (1, (7, 9)), (2, (9, 13))]:
        for st_q, w_ep, _, k_q, bnd in active_checks[p_id]:
            verify_grid_check_exact(idx_l, idx_r, st_q, w_ep, k_q, bnd)

    cert_json = {
        "weight": q_str(w_fc_win),
        "cap": q_str(cap_12),
        "endpoint": q_str(endpoint_q),
        "rounded": q_str(rounded_10),
        "cut_low": q_str(CUT_LOW),
        "mu_hi": q_str(MU_HI),
        "max_stops": {str(idx): q_str(MAX_STOP_ROW[idx]) for idx in (6, 7, 9, 13)},
        "slabs": [[q_str(a), q_str(b)] for a, b in SLABS_19_Q],
        "parent_09": PARENT_09,
        "rows": {},
        "pairs": {},
        "segments": [],
    }

    for idx in (6, 7, 9, 13):
        w_set = sorted({src[1][:2] for h in pruned_hulls[idx] for _, _, src in h if src[0] == "plan"})
        w_map = {w_key: wi for wi, w_key in enumerate(w_set)}
        plans_list = []
        slab_picks = []
        for s_i, h in enumerate(pruned_hulls[idx]):
            slo, shi = SLABS_19_Q[s_i]
            refs = []
            for z_q, v_q, src in h:
                if src[0] == "zero":
                    refs.append({"kind": "zero"})
                elif src[0] == "old09":
                    refs.append({"kind": "old09", "cell": src[1][0], "knot": src[1][1]})
                else:
                    ci, ni, ratio_q, rl_q, rh_q = src[1]
                    p_idx = len(plans_list)
                    plans_list.append({
                        "witness": w_map[(ci, ni)],
                        "lo": q_str(slo), "hi": q_str(shi),
                        "sigma": q_str(z_q), "val": q_str(v_q),
                        "ratio": q_str(ratio_q), "root_lo": q_str(rl_q), "root_hi": q_str(rh_q),
                    })
                    refs.append({"kind": "plan", "idx": p_idx})
            slab_picks.append(refs)
        cert_json["rows"][str(idx)] = {
            "witnesses": [[ci, ni] for ci, ni in w_set],
            "plans": plans_list,
            "slabs": slab_picks,
        }

    for pair_id in (0, 1, 2):
        bands_json = []
        for st_q in sorted(active_prices[pair_id].keys()):
            items = [
                [q_str(w_q), q_str(mu_r_q), q_str(d_raw)]
                for (w_q, mu_r_q), d_raw in sorted(active_prices[pair_id][st_q].items())
            ]
            bands_json.append({"stop": q_str(st_q), "prices": items})
        cert_json["pairs"][str(pair_id)] = bands_json

    for _, seg in segs_win:
        pair_id, l_q, h_q, w_l, w_r, t0_q, st_q, _, mu_r, _, _, _ = seg
        cert_json["segments"].append({
            "pair": pair_id, "lo": q_str(l_q), "hi": q_str(h_q),
            "w_lo": q_str(w_l), "w_hi": q_str(w_r), "t0_rice": q_str(t0_q),
            "stop": q_str(st_q), "mu_r": q_str(mu_r),
        })
    return cert_json


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Check the reproduced JSON against its archived SHA-256")
    parser.add_argument("--write", action="store_true", help="Write the reproduced JSON to handoff/coupled_07_09_13.json")
    args = parser.parse_args()

    t0 = time.time()
    cert_json = discover_certificate()
    rendered = (json.dumps(cert_json, separators=(",", ":")) + "\n").encode("utf-8")
    digest = hashlib.sha256(rendered).hexdigest()
    target = ROOT / "handoff/coupled_07_09_13.json"

    print(
        f"Discovered endpoint {cert_json['endpoint']} (> {cert_json['rounded']}), "
        f"weight={cert_json['weight']}, cap={cert_json['cap']} in {time.time() - t0:.1f}s "
        f"(sha256={digest})"
    )

    if args.write:
        target.parent.mkdir(exist_ok=True)
        target.write_bytes(rendered)
        print(f"Wrote {target}")
    if args.check or not args.write:
        committed_digest = TABLES["coupled_sha256"]
        if digest != committed_digest:
            print(f"MISMATCH: reproduced {digest} != archived {committed_digest}", file=sys.stderr)
            return 1
        print(f"OK: archived SHA-256 matches ({len(rendered)} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
