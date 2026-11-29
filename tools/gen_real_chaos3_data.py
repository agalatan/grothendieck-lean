#!/usr/bin/env python3
"""Generate Grothe/LowerAnalytic/RealChaos3Rows/Row00.lean .. Row23.lean from data/real-chaos3/.

Verifies the pinned SHA-256 of the 24-row real third-chaos certificate, computes minimal exact
integer-Bernstein subdivision trees (Cover1) for each cell, tail ray, and (s_*, theta_*) corner,
and emits one Lean module per row proving `checkRealChaos3Row realChaos3RowNN claim = true`
by kernel reduction (`decide +kernel`).

Usage:
  python3 tools/gen_real_chaos3_data.py          # write Row00.lean .. Row23.lean
  python3 tools/gen_real_chaos3_data.py --check  # verify files match byte-for-byte
"""
import argparse
from fractions import Fraction as Fr
import glob
import hashlib
import json
from math import comb, gcd
import os
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CERT_DIR = os.path.join(REPO, "data", "real-chaos3")
OUT_DIR = os.path.join(REPO, "Grothe", "LowerAnalytic", "RealChaos3Rows")
EXPECTED_SHA256 = "5647d55ff38b058e94a9a646d2079feb217efb3467e8b9fd7fdde27ff06f6e1c"


def lcm(a: int, b: int) -> int:
    return a * b // gcd(a, b)


def p_trim_deg(p):
    d = len(p) - 1
    while d > 0 and p[d] == 0:
        d -= 1
    return max(d, 0)


def p_add(a, b):
    n = max(len(a), len(b))
    return [(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0) for i in range(n)]


def p_sub(a, b):
    n = max(len(a), len(b))
    return [(a[i] if i < len(a) else 0) - (b[i] if i < len(b) else 0) for i in range(n)]


def p_scale(c, a):
    return [c * x for x in a]


def p_mul(a, b):
    if not a or not b:
        return []
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                out[i + j] += x * y
    return out


def det2(a00, a01, a10, a11):
    return p_sub(p_mul(a00, a11), p_mul(a01, a10))


def det3(m):
    t0 = p_mul(m[0][0], det2(m[1][1], m[1][2], m[2][1], m[2][2]))
    t1 = p_mul(m[0][1], det2(m[1][0], m[1][2], m[2][0], m[2][2]))
    t2 = p_mul(m[0][2], det2(m[1][0], m[1][1], m[2][0], m[2][1]))
    return p_add(p_sub(t0, t1), t2)


def det4_sym(a00, a01, a02, a03, a11, a12, a13, a22, a23, a33):
    m0 = p_mul(a00, det3([[a11, a12, a13], [a12, a22, a23], [a13, a23, a33]]))
    m1 = p_mul(a01, det3([[a01, a12, a13], [a02, a22, a23], [a03, a23, a33]]))
    m2 = p_mul(a02, det3([[a01, a11, a13], [a02, a12, a23], [a03, a13, a33]]))
    m3 = p_mul(a03, det3([[a01, a11, a12], [a02, a12, a22], [a03, a13, a23]]))
    return p_sub(p_add(p_sub(m0, m1), m2), m3)


def p_affine(p, d, a, w):
    acc = []
    for j in range(d, -1, -1):
        val = p[j] if j < len(p) else 0
        acc = p_add(p_mul(acc, [a, w]), [val])
    while len(acc) < d + 1:
        acc.append(0)
    return acc[: d + 1]


def lcm_choose(d: int) -> int:
    m = 1
    for j in range(d + 1):
        m = lcm(m, comb(d, j))
    return m


def to_bern_seg(p, d, a, w):
    q = p_affine(p, d, a, w)
    m = lcm_choose(d)
    return [
        sum(q[k] * comb(i, k) * (m // comb(d, k)) for k in range(i + 1))
        for i in range(d + 1)
    ]


def to_bern_ray(p, d, a, w):
    q = p_affine(p, d, a, w)
    m = lcm_choose(d)
    return [q[k] * (m // comb(d, k)) for k in range(d + 1)]


def build_cover(b, depth=0):
    if all(x >= 0 for x in b):
        return ".leaf"
    if b[0] <= 0 or b[-1] <= 0 or depth >= 36:
        raise ValueError(f"Bernstein subdivision failed at depth={depth}, ends=({b[0]}, {b[-1]})")
    n = len(b) - 1
    tri = [b]
    for _ in range(n):
        prev = tri[-1]
        tri.append([prev[i] + prev[i + 1] for i in range(len(prev) - 1)])
    left = [tri[k][0] << (n - k) for k in range(n + 1)]
    right = [tri[n - j][j] << j for j in range(n + 1)]
    return f"(.split {build_cover(left, depth + 1)} {build_cover(right, depth + 1)})"


def cov_seg01(p):
    d = p_trim_deg(p)
    return d, build_cover(to_bern_seg(p, d, 0, 1))


def cov_ray(p, a):
    d = p_trim_deg(p)
    return d, build_cover(to_bern_ray(p, d, a, 10))


def fmt_rat(q: Fr) -> str:
    if q.denominator == 1:
        return str(q.numerator)
    return f"({q.numerator} / {q.denominator})"


def wrap_tokens(tokens, indent="      ", width=98):
    if not tokens:
        return "[]"
    lines = []
    cur = indent
    for i, tok in enumerate(tokens):
        sep = ", " if i + 1 < len(tokens) else ""
        piece = tok + sep
        if cur != indent and len(cur) + len(piece) > width:
            lines.append(cur.rstrip())
            cur = indent + piece
        else:
            cur += piece
    if cur.strip():
        lines.append(cur.rstrip())
    if len(lines) == 1 and len(lines[0].strip()) <= 64:
        return "[" + lines[0].strip() + "]"
    return "[\n" + "\n".join(lines) + "\n    ]"


def fmt_int_list(xs, indent="      "):
    return wrap_tokens([str(x) for x in xs], indent=indent)


def fmt_dc(dc, indent="    ", width=96):
    d, cov = dc
    s = f"({d}, {cov})"
    if len(indent) + len(s) + 12 <= width:
        return s
    # Break long Cover1 expressions cleanly across spaces
    words = s.split(" ")
    lines = []
    cur = indent + "  "
    for w in words:
        if cur.strip() and len(cur) + 1 + len(w) > width:
            lines.append(cur)
            cur = indent + "  " + w
        else:
            cur = cur + (" " if cur.strip() else "") + w
    if cur.strip():
        lines.append(cur)
    return "\n" + "\n".join(lines)


def build_corner_polys(raw, scale, s_ep: Fr, sig_sec: Fr, theta: Fr):
    s_lo, s_hi = Fr(raw["s_lo"]), Fr(raw["s_hi"])
    bound = Fr(raw["bound"])
    r_anch = Fr(raw["r_anch"])
    x_lo = Fr(raw["x_lo"])

    lam0, lam1, lam2, lam3 = (Fr(x) for x in raw["lam"])
    m00, m01, m11 = (Fr(x) for x in raw["m_ker"])
    mu00, mu01, mu11 = (Fr(x) for x in raw["m_w"])
    gvt, gve = (Fr(x) for x in raw["gam"])
    lam_nu2 = Fr(raw["lam_nu2"])
    lam_e3, lam_e4, _ = (Fr(x) for x in raw["eta_high"])

    c0 = lam0 + lam1 + 3 * lam2 + 15 * lam3
    cs = lam2 + 15 * lam3 + gvt / 3
    cm = 8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve
    cu = 6 * m00 + 24 * mu00
    qx = [Fr(36), Fr(0), Fr(54)]
    qx2 = [Fr(1296), Fr(0), Fr(3888), Fr(0), Fr(2916)]
    qx3 = [Fr(46656), Fr(0), Fr(209952), Fr(0), Fr(314928), Fr(0), Fr(157464)]
    p6x = [Fr(0), Fr(32400), Fr(9720), Fr(14580)]
    s_mid = (s_lo + s_hi) / 2
    le3_pos = lam_e3 if lam_e3 > 0 else Fr(0)
    le3_neg = -lam_e3 if lam_e3 < 0 else Fr(0)
    sig_tan = Fr(3, 2) * r_anch * s_ep - Fr(1, 2) * (r_anch ** 3)
    ssq_sec = (s_lo + s_hi) * s_ep - s_lo * s_hi
    ssq_tan = 2 * s_mid * s_ep - s_mid * s_mid
    s52_sec = s_ep * sig_sec
    cq1_pos = (1 - theta) * (4320 * lam3 + 8 * le3_neg) * ssq_tan
    cq1_neg = ((1 - theta) * (9 * lam_nu2 + 8 * le3_pos) + (12 + 48 * theta) * lam_e4) * ssq_sec

    nx = p_add(
        p_sub(p_scale(bound - c0 - s_ep * cs, qx3), p_mul([s_ep * cm, Fr(0), s_ep * cu], qx2)),
        p_scale(cq1_pos - cq1_neg, qx),
    )
    rq1 = p_add(
        p_scale(lam3 * sig_sec, p6x),
        [
            (lam_nu2 * (6 + 9 * theta) + 8 * theta * le3_pos) * sig_sec
            - theta * (4320 * lam3 + 8 * le3_neg) * sig_tan
        ],
    )
    rx = p_add(p_mul(rq1, qx), [(1 - theta) * 48 * lam_e4 * s52_sec])
    dx = p_sub(p_mul(nx, nx), p_mul(p_mul(rx, rx), qx))
    h = 1 - x_lo
    nx_u = p_affine(nx, 6, x_lo, h)
    rx_u = p_affine(rx, 5, x_lo, h)
    dx_u = p_affine(dx, 12, x_lo, h)
    return nx_u, rx_u, dx_u


def render_row(idx: int, raw: dict) -> str:
    tag = f"{idx:02d}"
    s_lo, s_hi = Fr(raw["s_lo"]), Fr(raw["s_hi"])
    bound = Fr(raw["bound"])
    claim = Fr(raw["claim_bound"])
    sig_lo, sig_hi = Fr(raw["sig_lo"]), Fr(raw["sig_hi"])
    r_anch = Fr(raw["r_anch"])
    x_lo = Fr(raw["x_lo"])

    kden = int(raw["knot_den"])
    S = kden
    for key in ["lam", "m_ker", "m_w", "gam", "eta_high", "tail_xi"]:
        for v in raw[key]:
            S = lcm(S, Fr(v).denominator)
    S = lcm(S, Fr(raw["lam_nu2"]).denominator)
    M = Fr(raw["sqrt_m_ub"]).denominator
    sqrtM = int(Fr(raw["sqrt_m_ub"]) * M)
    mul_k = S // kden

    knots = [int(Fr(x) * 20) for x in raw["knots"]]
    K = len(knots) - 1

    def arr(nm):
        return [int(x) * mul_k for x in raw[nm]]

    phi1 = arr("phi1")
    phi1_b2 = arr("phi1_b2") if "phi1_b2" in raw else [0] * K
    phi1_b3 = arr("phi1_b3") if "phi1_b3" in raw else [0] * K
    phi2, phi3, phi8 = arr("phi2"), arr("phi3"), arr("phi8")
    psi4, psi7, psi9 = arr("psi4"), arr("psi7"), arr("psi9")
    lB, Ae, t2 = arr("lB"), arr("Ae"), arr("t2")
    lnu0, lnu_op, alpha_op, alpha1 = arr("lnu0"), arr("lnu_op"), arr("alpha_op"), arr("alpha1")
    xi_we = arr("xi_we")
    st, se, ste, see2, ste2 = arr("st"), arr("se"), arr("ste"), arr("see2"), arr("ste2")

    tau3 = [[int(x) * mul_k for x in sub] for sub in raw["tau3"]]
    nu0_sq = [[int(x) * mul_k for x in sub] for sub in raw["nu0_sq"]]
    op_c = [[int(x) * mul_k for x in sub] for sub in raw["op_c"]]
    c1_nu1 = [[int(x) * mul_k for x in sub] for sub in raw["c1_nu1"]]
    q03 = [[int(x) * mul_k for x in sub] for sub in raw["q03"]]

    lam0, lam1, lam2, lam3 = (int(Fr(x) * S) for x in raw["lam"])
    m00, m01, m11 = (int(Fr(x) * S) for x in raw["m_ker"])
    mu00, mu01, mu11 = (int(Fr(x) * S) for x in raw["m_w"])
    gvt, gve = (int(Fr(x) * S) for x in raw["gam"])
    lam_nu2 = int(Fr(raw["lam_nu2"]) * S)
    lam_e3, lam_e4, delta_m11 = (int(Fr(x) * S) for x in raw["eta_high"])
    xt0_t, xt2_t, xe0_t, xe2_t, xte_t = (int(Fr(x) * S) for x in raw["tail_xi"])

    def trap240(a):
        out = [0]
        for j in range(K):
            dK = knots[j + 1] - knots[j]
            out.append(out[-1] + 6 * dK * (a[j] + a[j + 1]))
        return out

    G1_kn = [0]
    for j in range(K):
        dK = knots[j + 1] - knots[j]
        G1_kn.append(G1_kn[-1] + dK * (6 * (phi1[j] + phi1[j + 1]) + 2 * phi1_b2[j]))
    G2_kn, G3_kn, G8_kn = trap240(phi2), trap240(phi3), trap240(phi8)
    ps4_i, ps7_i, ps9_i = trap240(psi4), trap240(psi7), trap240(psi9)
    H4_kn = [ps4_i[j] - ps4_i[K] for j in range(K + 1)]
    H7_kn = [ps7_i[j] - ps7_i[K] for j in range(K + 1)]
    H9_kn = [ps9_i[j] - ps9_i[K] for j in range(K + 1)]

    def fmt_knot(j: int, ind="    ") -> str:
        vals = [
            knots[j], phi1[j], phi2[j], phi3[j], phi8[j], psi4[j], psi7[j], psi9[j],
            lB[j], Ae[j], t2[j], lnu0[j], lnu_op[j], alpha_op[j], alpha1[j], xi_we[j],
            st[j], se[j], ste[j], see2[j], ste2[j],
        ]
        toks = [str(v) for v in vals]
        lines = []
        cur = ind + "  "
        for i, t in enumerate(toks):
            sep = ", " if i + 1 < len(toks) else ""
            piece = t + sep
            if cur.strip() and len(cur) + len(piece) > 94:
                lines.append(cur.rstrip())
                cur = ind + "  " + piece
            else:
                cur += piece
        if cur.strip():
            lines.append(cur.rstrip())
        return "⟨\n" + "\n".join(lines) + f"\n{ind}⟩"

    C192 = 192000000
    cell_blocks = []
    for k in range(K):
        K0, K1 = knots[k], knots[k + 1]
        dK = K1 - K0
        r20 = [K0, dK]
        r20_2 = p_mul(r20, r20)
        r20_4 = p_mul(r20_2, r20_2)
        r20_6 = p_mul(r20_4, r20_2)

        def linW(a):
            return [a[k], a[k + 1] - a[k]]

        def primLinW(g_kn, a):
            return [g_kn[k], 12 * dK * a[k], 6 * dK * (a[k + 1] - a[k])]

        c1_p1 = phi1[k + 1] - phi1[k] + phi1_b2[k] - phi1_b3[k]
        c2_p1 = -phi1_b2[k] + 3 * phi1_b3[k]
        c3_p1 = -2 * phi1_b3[k]
        p1W = [phi1[k], c1_p1, c2_p1, c3_p1]
        g1_240 = [G1_kn[k], 12 * dK * phi1[k], 6 * dK * c1_p1, 4 * dK * c2_p1, 3 * dK * c3_p1]

        p2W, p3W, p8W = linW(phi2), linW(phi3), linW(phi8)
        ps4W, ps7W, ps9W = linW(psi4), linW(psi7), linW(psi9)
        lbW, aeW, t2W = linW(lB), linW(Ae), linW(t2)
        lnu0W, lnuOpW, alopW, al1W = linW(lnu0), linW(lnu_op), linW(alpha_op), linW(alpha1)
        xiWeW = linW(xi_we)
        stW, seW, steW, see2W, ste2W = linW(st), linW(se), linW(ste), linW(see2), linW(ste2)

        g2_240, g3_240, g8_240 = primLinW(G2_kn, phi2), primLinW(G3_kn, phi3), primLinW(G8_kn, phi8)
        h4_240, h7_240, h9_240 = primLinW(H4_kn, psi4), primLinW(H7_kn, psi7), primLinW(H9_kn, psi9)

        dbW = p_sub(p_scale(2, p_mul(aeW, t2W)), p_scale(3, p_mul(lbW, lbW)))
        dnu0W = p_sub(p_scale(4 * lam_nu2, nu0_sq[k]), p_mul(lnu0W, lnu0W))
        dopW = p_sub(p_scale(4, p_mul(alopW, op_c[k])), p_mul(lnuOpW, lnuOpW))
        lnu1_60 = p_add(g8_240, p_scale(120, ps9W))
        dnu1W = p_sub(p_scale(14400, p_mul(al1W, c1_nu1[k])), p_mul(lnu1_60, lnu1_60))
        mu11t_240 = p_add(p_scale(240, p_add([mu11], xiWeW)), h9_240)
        dw_exact = p_sub(p_scale(mu00, mu11t_240), [240 * mu01 * mu01])
        dw_strict = p_sub(dw_exact, [1])
        lA_120 = p_add(g2_240, p_scale(120, p_sub(p_scale(2, ps4W), lbW)))
        lnuRem_120 = p_add(g3_240, p_scale(120, p_sub(p_scale(2, ps7W), p_add(lnu0W, lnuOpW))))
        quad_gram = p_add(
            p_sub(
                p_mul(mu11t_240, p_mul(lA_120, lA_120)),
                p_scale(480 * mu01, p_mul(lA_120, lnuRem_120)),
            ),
            p_scale(240 * mu00, p_mul(lnuRem_120, lnuRem_120)),
        )
        dgramW = p_sub(p_scale(230400, p_mul(dw_exact, tau3[k])), p_scale(3, quad_gram))

        A00 = [6 * M * lam_e4]
        A01 = p_scale(3 * M, p_sub(p_scale(3, p8W), ste2W))
        A11 = p_scale(6 * M, p_sub(p_add([m00], p_scale(3, p2W)), t2W))
        A02 = p_scale(120, p_sub([M * lam_e3], p_add(p_scale(3 * sqrtM, al1W), p_scale(M, see2W))))
        A12 = p_scale(
            120,
            p_sub(
                p_scale(M, p_add([2 * m01], p_scale(3, p3W))),
                p_add(p_scale(3 * sqrtM, alopW), p_scale(M, steW)),
            ),
        )
        A22 = p_sub(
            p_sub(
                p_add([9600 * M * m11], p_scale(28800 * M, p8W)),
                p_add(p_scale(6 * M, p_mul(r20, g8_240)), p_scale(80 * M, h9_240)),
            ),
            p_add(
                p_scale(28800 * sqrtM, al1W),
                p_add(p_scale(9600 * M, p_add(see2W, ste2W)), p_scale(19200 * M, q03[k])),
            ),
        )
        A03 = p_scale(48000 * M, q03[k])
        p_tm1_4800 = p_sub(
            p_sub(
                p_add(p_scale(12 * M * gvt, r20_2), p_scale(14400 * M, p_add(p1W, p2W))),
                p_add(p_scale(3 * M, p_mul(r20, g2_240)), p_scale(80 * M, h4_240)),
            ),
            p_add(
                p_scale(
                    4800 * M,
                    p_add(tau3[k], p_add(c1_nu1[k], p_add(p_scale(2, t2W), p_add(stW, steW)))),
                ),
                p_scale(14400 * sqrtM, alopW),
            ),
        )
        p_em1_4800 = p_sub(
            p_add(
                p_add(p_scale(12 * M * gve, r20_2), p_scale(14400 * M, p3W)),
                p_sub(
                    p_scale(80 * M, h4_240),
                    p_add(p_scale(3 * M, p_mul(r20, g3_240)), p_scale(40 * M, h7_240)),
                ),
            ),
            p_add(
                p_scale(4800 * M, p_add(aeW, p_add(seW, steW))),
                p_scale(4800 * sqrtM, p_add(p_scale(3, alopW), p_scale(4, xiWeW))),
            ),
        )
        A13 = p_scale(5, p_tm1_4800)
        A23 = p_scale(200, p_em1_4800)
        p0_U = p_sub(
            p_add(
                p_add(
                    p_sub([C192 * M * lam0], p_scale(9600000 * S * M, r20)),
                    p_add(
                        p_scale(480000 * M * lam1, r20_2),
                        p_add(p_scale(1200 * M * lam2, r20_4), p_scale(3 * M * lam3, r20_6)),
                    ),
                ),
                p_sub(p_scale(3 * C192 * M, p1W), p_scale(120000 * M, p_mul(r20, g1_240))),
            ),
            p_add(
                p_scale(
                    C192 * M,
                    p_add(
                        nu0_sq[k],
                        p_add(
                            op_c[k],
                            p_add(
                                c1_nu1[k],
                                p_add(
                                    tau3[k],
                                    p_add(aeW, p_add(t2W, p_add(stW, p_add(seW, steW)))),
                                ),
                            ),
                        ),
                    ),
                ),
                p_scale(C192 * sqrtM, p_add(p_scale(3, alopW), p_scale(4, xiWeW))),
            ),
        )
        A33 = p_scale(2, p0_U)

        m2_strict = p_sub(det2(A00, A01, A01, A11), [1])
        m3_strict = p_sub(det3([[A00, A01, A02], [A01, A11, A12], [A02, A12, A22]]), [1])
        m4_nonneg = det4_sym(A00, A01, A02, A03, A11, A12, A13, A22, A23, A33)

        c_db = cov_seg01(dbW)
        c_nu0 = cov_seg01(dnu0W)
        c_op = cov_seg01(dopW)
        c_nu1 = cov_seg01(dnu1W)
        c_dw = cov_seg01(dw_strict)
        c_gram = cov_seg01(dgramW)
        c_m2 = cov_seg01(m2_strict)
        c_m3 = cov_seg01(m3_strict)
        c_m4 = cov_seg01(m4_nonneg)

        cb = "\n".join(
            [
                "    {",
                f"      next := {fmt_knot(k + 1, ind='      ')}",
                f"      b2 := {phi1_b2[k]}",
                f"      b3 := {phi1_b3[k]}",
                f"      tau3 := {fmt_int_list(tau3[k], indent='        ')}",
                f"      nu0Sq := {fmt_int_list(nu0_sq[k], indent='        ')}",
                f"      opC := {fmt_int_list(op_c[k], indent='        ')}",
                f"      c1Nu1 := {fmt_int_list(c1_nu1[k], indent='        ')}",
                f"      q03 := {fmt_int_list(q03[k], indent='        ')}",
                f"      cDB := {fmt_dc(c_db, indent='      ')}",
                f"      cNu0 := {fmt_dc(c_nu0, indent='      ')}",
                f"      cOp := {fmt_dc(c_op, indent='      ')}",
                f"      cNu1 := {fmt_dc(c_nu1, indent='      ')}",
                f"      cDw := {fmt_dc(c_dw, indent='      ')}",
                f"      cGram := {fmt_dc(c_gram, indent='      ')}",
                f"      cM2 := {fmt_dc(c_m2, indent='      ')}",
                f"      cM3 := {fmt_dc(c_m3, indent='      ')}",
                f"      cM4 := {fmt_dc(c_m4, indent='      ')}",
                "    }",
            ]
        )
        cell_blocks.append(cb)

    # Tail ray:
    KK = knots[K]
    m11_eff = m11 - delta_m11
    t00 = [6 * m00]
    t01 = [6 * m01 - 3 * xte_t]
    t11 = [6 * m11_eff]
    t02 = [24000 * (-2 * m00 - 2 * m01 + 3 * phi1[K] - xt0_t) + 60 * xt2_t * KK * KK, 0, 60 * (gvt - xt2_t)]
    t12 = [24000 * (-2 * m01 - 2 * m11_eff - xe0_t) + 60 * xe2_t * KK * KK, 0, 60 * (gve - xe2_t)]
    t22 = [
        384000000 * (lam0 + m00 + 2 * m01 + m11_eff),
        -19200000 * S - 240000 * (G1_kn[K] - 12 * KK * phi1[K]),
        960000 * (lam1 - gvt - gve) - 2880000 * phi1[K],
        0,
        2400 * lam2,
        0,
        6 * lam3,
    ]
    m3_tail = det3([[t00, t01, t02], [t01, t11, t12], [t02, t12, t22]])
    tail_cov = cov_ray(m3_tail, KK)

    # 4-corner cScale and covers:
    corners = [
        (s_lo, sig_lo, Fr(0)),
        (s_lo, sig_lo, Fr(1)),
        (s_hi, sig_hi, Fr(0)),
        (s_hi, sig_hi, Fr(1)),
    ]
    c_polys = [build_corner_polys(raw, S, se_, ss_, th_) for (se_, ss_, th_) in corners]
    c_scale = 1
    dx_den_lcm = 1
    for nx_u, rx_u, dx_u in c_polys:
        for q in nx_u:
            c_scale = lcm(c_scale, q.denominator)
        d_rx = 1
        for q in rx_u:
            d_rx = lcm(d_rx, q.denominator)
        c_scale = lcm(c_scale, d_rx * x_lo.denominator)
        for q in dx_u:
            dx_den_lcm = lcm(dx_den_lcm, q.denominator)
    if (c_scale * c_scale) % dx_den_lcm != 0:
        c_scale = lcm(c_scale, dx_den_lcm)

    corner_cov_strs = []
    for nx_u, _, dx_u in c_polys:
        nx_int = []
        for q in nx_u:
            qs = q * c_scale
            if qs.denominator != 1:
                raise ValueError("c_scale failed on nx_u")
            nx_int.append(qs.numerator)
        dx_int = []
        for q in dx_u:
            qs = q * (c_scale * c_scale)
            if qs.denominator != 1:
                raise ValueError("c_scale^2 failed on dx_u")
            dx_int.append(qs.numerator)
        cn = cov_seg01(nx_int)
        cd = cov_seg01(p_sub(dx_int, [1]))
        corner_cov_strs.append(f"    ({fmt_dc(cn, indent='    ')}, {fmt_dc(cd, indent='    ')})")

    lines = [
        "import Grothe.LowerAnalytic.RealChaos3RowCheck",
        "",
        "/-!",
        f"# Certified real third-chaos SOS bound: row {tag} (`s ∈ [{raw['s_lo']}, {raw['s_hi']}]`)",
        "",
        "Generated by `tools/gen_real_chaos3_data.py` from `data/real-chaos3/`; do not edit.",
        "-/",
        "",
        "set_option warningAsError true",
        "",
        "namespace Grothe.LowerAnalytic",
        "",
        f"def realChaos3Row{tag} : RealChaos3Row where",
        f"  sLo := {fmt_rat(s_lo)}",
        f"  sHi := {fmt_rat(s_hi)}",
        f"  bound := {fmt_rat(bound)}",
        f"  sigLo := {fmt_rat(sig_lo)}",
        f"  sigHi := {fmt_rat(sig_hi)}",
        f"  rAnch := {fmt_rat(r_anch)}",
        f"  xLo := {fmt_rat(x_lo)}",
        f"  scale := {S}",
        f"  mScale := {M}",
        f"  sqrtM := {sqrtM}",
        f"  cScale := {c_scale}",
        f"  lam0 := {lam0}",
        f"  lam1 := {lam1}",
        f"  lam2 := {lam2}",
        f"  lam3 := {lam3}",
        f"  m00 := {m00}",
        f"  m01 := {m01}",
        f"  m11 := {m11}",
        f"  mu00 := {mu00}",
        f"  mu01 := {mu01}",
        f"  mu11 := {mu11}",
        f"  gvt := {gvt}",
        f"  gve := {gve}",
        f"  lamNu2 := {lam_nu2}",
        f"  lamE3 := {lam_e3}",
        f"  lamE4 := {lam_e4}",
        f"  deltaM11 := {delta_m11}",
        f"  xt0Tail := {xt0_t}",
        f"  xt2Tail := {xt2_t}",
        f"  xe0Tail := {xe0_t}",
        f"  xe2Tail := {xe2_t}",
        f"  xteTail := {xte_t}",
        f"  h4Init := {H4_kn[0]}",
        f"  h7Init := {H7_kn[0]}",
        f"  h9Init := {H9_kn[0]}",
        f"  knot0 := {fmt_knot(0, ind='  ')}",
        "  cells := [",
        ",\n".join(cell_blocks),
        "  ]",
        f"  tailCov := {fmt_dc(tail_cov, indent='  ')}",
        "  cornerCovs := [",
        ",\n".join(corner_cov_strs),
        "  ]",
        "",
        f"theorem realChaos3Row{tag}_ok :",
        f"    checkRealChaos3Row realChaos3Row{tag} {fmt_rat(claim)} = true := by",
        "  decide +kernel",
        "",
        "end Grothe.LowerAnalytic",
        "",
    ]
    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="verify generated files match on disk")
    args = ap.parse_args()

    head = json.load(open(os.path.join(CERT_DIR, "head.json"), encoding="utf-8"))
    row_paths = sorted(glob.glob(os.path.join(CERT_DIR, "row_*.json")))
    rows = [json.load(open(p, encoding="utf-8")) for p in row_paths]
    joined = {"kind": head["kind"], "rows": rows}
    digest = hashlib.sha256(json.dumps(joined, sort_keys=True).encode("utf-8")).hexdigest()
    if digest != EXPECTED_SHA256 or head["sha256"] != EXPECTED_SHA256:
        sys.exit(f"SHA-256 mismatch: expected {EXPECTED_SHA256}, got {digest}")

    os.makedirs(OUT_DIR, exist_ok=True)
    mismatches = []
    max_line = 0
    for idx, row in enumerate(rows):
        out_path = os.path.join(OUT_DIR, f"Row{idx:02d}.lean")
        text = render_row(idx, row)
        for ln in text.splitlines():
            if len(ln) > max_line:
                max_line = len(ln)
        content_bytes = text.encode("utf-8")
        if args.check:
            if not os.path.exists(out_path):
                mismatches.append(out_path)
            else:
                with open(out_path, "rb") as f:
                    if f.read() != content_bytes:
                        mismatches.append(out_path)
        else:
            with open(out_path, "wb") as f:
                f.write(content_bytes)
    if args.check:
        if mismatches:
            sys.exit("Out-of-date generated files:\n" + "\n".join(mismatches))
        print(f"OK: all {len(rows)} rows match data/real-chaos3 (sha256 {digest[:12]}..., max_line={max_line})")
    else:
        print(f"Generated {len(rows)} row modules in {OUT_DIR} (sha256 {digest[:12]}..., max_line={max_line})")


if __name__ == "__main__":
    main()
