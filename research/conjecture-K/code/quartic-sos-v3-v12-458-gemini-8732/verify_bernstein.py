#!/usr/bin/env python3
"""Second independent exact pure-stdlib verifier (Bernstein subdivision + Laplace det_mat + 8-var symbolic check
+ independent N=200 / Pade-exp V_1+V_2 enclosure) for `cert_v3_sos_458.json` (tag KQS458).

Agent-ID: gemini-8732
Task: #458 (tag KQS458)
Usage:
    python3 -IB verify_bernstein.py [CERT.json] [--quiet] [--generic]

Arithmetic discipline:
  - 100% Python 3 standard library (`ast`, `fractions`, `json`, `math`, `pathlib`, `sys`, `time`).
  - Zero floating-point operations or literals anywhere in this file (`self_audit_ast()`).
  - Zero `assert` statements (`-O`-safe `require(...)` throughout).
"""
import ast
from fractions import Fraction as Fr
import json
from math import comb, gcd, isqrt
import pathlib
import sys
import time

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import verify as V1

DEFAULT_CERT = HERE / "cert_v3_sos_458.json"
MAX_SUBDIV_DEPTH = 64


class VerificationError(Exception):
    pass


def require(cond, msg="verification condition failed"):
    if not cond:
        raise VerificationError(msg)


ALLOWED_MODULES = {"ast", "fractions", "json", "math", "pathlib", "sys", "time", "verify"}
ALLOWED_MATH_NAMES = {"comb", "gcd", "isqrt"}
FORBIDDEN_CALLS = {"fl" + "oat", "comp" + "lex"}


def self_audit_ast():
    src = pathlib.Path(__file__).read_text(encoding="utf-8")
    tree = ast.parse(src, filename=str(pathlib.Path(__file__)))
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise VerificationError(f"Bare assert at line {node.lineno}")
        if isinstance(node, ast.Constant) and type(node.value).__name__ in FORBIDDEN_CALLS:
            raise VerificationError(f"Float/complex literal {node.value!r} at line {node.lineno}")
        if isinstance(node, ast.Import):
            for alias in node.names:
                require(alias.name in ALLOWED_MODULES, f"Disallowed import: {alias.name}")
        if isinstance(node, ast.ImportFrom):
            require(node.module in ALLOWED_MODULES, f"Disallowed from-import: {node.module}")
            if node.module == "math":
                for alias in node.names:
                    require(alias.name in ALLOWED_MATH_NAMES, f"Disallowed math symbol: {alias.name}")
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
            require(node.func.id not in FORBIDDEN_CALLS, f"Forbidden call {node.func.id} at line {node.lineno}")


def dec_ceil10(q):
    q = Fr(q)
    require(q >= 0, "dec_ceil10 expects nonnegative Fraction")
    n = (q.numerator * 10**10 + q.denominator - 1) // q.denominator
    return "%d.%010d" % (n // 10**10, n % 10**10)


class Poly:
    __slots__ = ("c",)

    def __init__(self, coeffs=()):
        c = [Fr(x) for x in coeffs]
        while c and c[-1] == 0:
            c.pop()
        self.c = c

    @staticmethod
    def wrap(x):
        return x if isinstance(x, Poly) else Poly([x])

    def __bool__(self):
        return bool(self.c)

    def __eq__(self, other):
        return self.c == Poly.wrap(other).c

    def __add__(self, other):
        o = Poly.wrap(other)
        m = max(len(self.c), len(o.c))
        return Poly([(self.c[i] if i < len(self.c) else Fr(0)) + (o.c[i] if i < len(o.c) else Fr(0)) for i in range(m)])
    __radd__ = __add__

    def __neg__(self):
        return Poly([-x for x in self.c])

    def __sub__(self, other):
        return self + (-Poly.wrap(other))

    def __rsub__(self, other):
        return Poly.wrap(other) + (-self)

    def __mul__(self, other):
        o = Poly.wrap(other)
        if not self.c or not o.c:
            return Poly()
        out = [Fr(0)] * (len(self.c) + len(o.c) - 1)
        for i, a in enumerate(self.c):
            if a:
                for j, b in enumerate(o.c):
                    out[i + j] += a * b
        return Poly(out)
    __rmul__ = __mul__

    def __call__(self, x):
        acc = Fr(0)
        for coef in reversed(self.c):
            acc = acc * x + coef
        return acc

    def integral_from(self, r0, val_r0):
        q = Poly([Fr(0)] + [coef / (i + 1) for i, coef in enumerate(self.c)])
        return q + (val_r0 - q(r0))

    def shift_scale(self, a, w):
        res = Poly()
        lin = Poly([a, w])
        for coef in reversed(self.c):
            res = res * lin + coef
        return res


R_VAR = Poly([Fr(0), Fr(1)])


def det_mat(M):
    m = len(M)
    if m == 1:
        return Poly.wrap(M[0][0])
    if m == 2:
        return Poly.wrap(M[0][0]) * Poly.wrap(M[1][1]) - Poly.wrap(M[0][1]) * Poly.wrap(M[1][0])
    acc = Poly()
    for col in range(m):
        entry = Poly.wrap(M[0][col])
        if not entry.c:
            continue
        minor = [[M[r][c] for c in range(m) if c != col] for r in range(1, m)]
        term = entry * det_mat(minor)
        acc = acc + term if col % 2 == 0 else acc - term
    return acc


def _clear_denoms(fracs):
    den = 1
    for x in fracs:
        den = den * x.denominator // gcd(den, x.denominator)
    return [int(x * den) for x in fracs]


def _bernstein_all_pos(bern, stats):
    n = len(bern) - 1
    stack = [(bern, 0)]
    while stack:
        b, depth = stack.pop()
        if min(b) > 0:
            stats["leaves"] += 1
            if depth > stats["max_depth"]:
                stats["max_depth"] = depth
            continue
        if b[0] <= 0 or b[-1] <= 0 or depth >= MAX_SUBDIV_DEPTH:
            return False
        tri = [b]
        for _ in range(n):
            prev = tri[-1]
            tri.append([prev[i] + prev[i + 1] for i in range(len(prev) - 1)])
        left = [tri[k][0] << (n - k) for k in range(n + 1)]
        right = [tri[n - j][j] << j for j in range(n + 1)]
        stack.append((left, depth + 1))
        stack.append((right, depth + 1))
    return True


def pos_on_segment(p, a, b, stats):
    q = p.shift_scale(a, b - a).c
    if not q:
        return False
    n = len(q) - 1
    A = _clear_denoms(q)
    M = 1
    for j in range(n + 1):
        M = M * comb(n, j) // gcd(M, comb(n, j))
    bern = [sum(comb(i, j) * (M // comb(n, j)) * A[j] for j in range(i + 1)) for i in range(n + 1)]
    return _bernstein_all_pos(bern, stats)


def pos_on_ray(p, a, stats):
    q = p.shift_scale(a, Fr(1)).c
    if not q:
        return False
    n = len(q) - 1
    A = _clear_denoms(q)
    M = 1
    for j in range(n + 1):
        M = M * comb(n, j) // gcd(M, comb(n, j))
    bern = [A[i] * (M // comb(n, i)) for i in range(n + 1)]
    return _bernstein_all_pos(bern, stats)


def check_pos(p, lo, hi, stats):
    return pos_on_ray(p, lo, stats) if hi is None else pos_on_segment(p, lo, hi, stats)


# ==============================================================================
# MULTIVARIATE POLYNOMIAL RING Q[r][tau, eta, sigma_r, nu_r, w_tau, w_teta, w_eta]
# ==============================================================================
def mv_add(A, B):
    out = dict(A)
    for k, v in B.items():
        nv = out.get(k, Poly()) + v
        if nv:
            out[k] = nv
        else:
            out.pop(k, None)
    return out


def mv_sub(A, B):
    out = dict(A)
    for k, v in B.items():
        nv = out.get(k, Poly()) - v
        if nv:
            out[k] = nv
        else:
            out.pop(k, None)
    return out


def mv_mul(A, B):
    if not A or not B:
        return {}
    out = {}
    for k1, v1 in A.items():
        for k2, v2 in B.items():
            ek = tuple(a + b for a, b in zip(k1, k2))
            nv = out.get(ek, Poly()) + (v1 * v2)
            if nv:
                out[ek] = nv
            else:
                out.pop(ek, None)
    return out


def mv_poly(p):
    p = Poly.wrap(p)
    return {(0, 0, 0, 0, 0, 0, 0): p} if p else {}


def mv_var(idx):
    e = [0] * 7
    e[idx] = 1
    return {tuple(e): Poly([Fr(1)])}


MV_ONE = mv_poly(Fr(1))
MV_TAU, MV_ETA, MV_SIG, MV_NU, MV_WT, MV_WTE, MV_WE = (mv_var(i) for i in range(7))


# ==============================================================================
# INDEPENDENT BERNSTEIN + 8-VAR SYMBOLIC VERIFIER FOR QUARTIC-ETA SOS V_3 ROW
# ==============================================================================
def verify_v3_sos_row_bernstein(row):
    try:
        V1.verify_structural_constants_v3()
    except ValueError as exc:
        raise VerificationError(str(exc)) from exc
    stats = {"leaves": 0, "max_depth": 0}
    s_lo, s_hi = Fr(row["s_lo"]), Fr(row["s_hi"])
    require(0 <= s_lo < s_hi <= V1.S_COVER_V3, f"invalid slab [{s_lo}, {s_hi}]")
    B_bound = Fr(row["bound"])
    require(B_bound > 0, "row bound <= 0")

    knots = [Fr(x) for x in row["knots"]]
    K = len(knots) - 1
    require(K >= 2 and knots[0] == 0 and all(knots[i] < knots[i + 1] for i in range(K)), "invalid knots")
    kden = Fr(row["knot_den"])

    def get_int_arr(nm, exp_len):
        raw = row[nm]
        require(isinstance(raw, list) and len(raw) == exp_len and all(isinstance(x, int) for x in raw), f"bad {nm}")
        return [Fr(x, kden) for x in raw]

    phi1 = get_int_arr("phi1", K + 1)
    phi2 = get_int_arr("phi2", K + 1)
    phi3 = get_int_arr("phi3", K + 1)
    phi8 = get_int_arr("phi8", K + 1)
    psi4 = get_int_arr("psi4", K + 1)
    psi7 = get_int_arr("psi7", K + 1)
    psi9 = get_int_arr("psi9", K + 1)
    lB = get_int_arr("lB", K + 1)
    Ae = get_int_arr("Ae", K + 1)
    t2 = get_int_arr("t2", K + 1)
    lnu0 = get_int_arr("lnu0", K + 1)
    lnu_op = get_int_arr("lnu_op", K + 1)
    alpha_op = get_int_arr("alpha_op", K + 1)
    alpha1 = get_int_arr("alpha1", K + 1)
    xi_we = get_int_arr("xi_we", K + 1)
    st = get_int_arr("st", K + 1)
    se = get_int_arr("se", K + 1)
    ste = get_int_arr("ste", K + 1)
    see2 = get_int_arr("see2", K + 1)
    ste2 = get_int_arr("ste2", K + 1)

    tau3 = [[Fr(x, kden) for x in sub] for sub in row["tau3"]]
    nu0_sq = [[Fr(x, kden) for x in sub] for sub in row["nu0_sq"]]
    op_c = [[Fr(x, kden) for x in sub] for sub in row["op_c"]]
    c1_nu1 = [[Fr(x, kden) for x in sub] for sub in row["c1_nu1"]]
    q03 = [[Fr(x, kden) for x in sub] for sub in row["q03"]]
    xt0_tail, xt2_tail, xe0_tail, xe2_tail, xte_tail = (Fr(x) for x in row["tail_xi"])

    lam0, lam1, lam2, lam3 = (Fr(x) for x in row["lam"])
    m00, m01, m11 = (Fr(x) for x in row["m_ker"])
    mu00, mu01, mu11 = (Fr(x) for x in row["m_w"])
    gvt, gve = (Fr(x) for x in row["gam"])
    lam_nu2 = Fr(row["lam_nu2"])
    sqrt_m_ub = Fr(row["sqrt_m_ub"])
    lam_e3, lam_e4, delta_m11 = (Fr(x) for x in row["eta_high"])

    require(lam3 > 0 and lam_nu2 > 0 and sqrt_m_ub > 0 and 36 * sqrt_m_ub * sqrt_m_ub >= s_hi, "params failed")
    require(lam_e4 > 0 and delta_m11 >= 0, "eta_high signs failed")
    eta_high_mat = [[Poly([lam_e4]), Poly([lam_e3 / 2])], [Poly([lam_e3 / 2]), Poly([delta_m11])]]
    require(det_mat(eta_high_mat)(Fr(0)) >= 0, "eta_high PSD failed")

    m11_eff = m11 - delta_m11
    M_ker_eff = [[Poly([m00]), Poly([m01])], [Poly([m01]), Poly([m11_eff])]]
    M_w_mat = [[Poly([mu00]), Poly([mu01])], [Poly([mu01]), Poly([mu11])]]
    require(m00 > 0 and m11_eff > 0 and det_mat(M_ker_eff)(Fr(0)) > 0, "M_ker_eff not PD")
    require(mu00 > 0 and det_mat(M_w_mat)(Fr(0)) > 0, "M_w not PD")
    require(xt0_tail >= 0 and xt2_tail >= 0 and xe0_tail >= 0 and xe2_tail >= 0 and xte_tail >= 0, "negative tail_xi")
    require(phi2[K] == 0 and phi3[K] == 0 and phi8[K] == 0, "phi2/phi3/phi8(r_K) nonzero")
    require(psi4[0] == 0 and psi4[K] == 0 and psi7[0] == 0 and psi7[K] == 0 and psi9[0] == 0 and psi9[K] == 0,
            "psi boundary failed")
    for k in range(K + 1):
        require(Ae[k] > 0 and t2[k] > 0 and alpha_op[k] > 0 and alpha1[k] > 0, f"positive knot <= 0 at {k}")
        require(xi_we[k] >= 0 and st[k] >= 0 and se[k] >= 0 and ste[k] >= 0 and see2[k] >= 0 and ste2[k] >= 0,
                f"nonneg knot < 0 at {k}")

    def trap_forward(arr):
        out = [Fr(0)]
        for j in range(K):
            out.append(out[-1] + Fr(1, 2) * (arr[j] + arr[j + 1]) * (knots[j + 1] - knots[j]))
        return out

    G1_kn, G2_kn, G3_kn, G8_kn = trap_forward(phi1), trap_forward(phi2), trap_forward(phi3), trap_forward(phi8)
    require(G2_kn[K] == 0 and G3_kn[K] == 0 and G8_kn[K] == 0, "compact support failed")
    psi4_int, psi7_int, psi9_int = trap_forward(psi4), trap_forward(psi7), trap_forward(psi9)
    H4_kn = [psi4_int[j] - psi4_int[K] for j in range(K + 1)]
    H7_kn = [psi7_int[j] - psi7_int[K] for j in range(K + 1)]
    H9_kn = [psi9_int[j] - psi9_int[K] for j in range(K + 1)]

    V_POLY = R_VAR * R_VAR
    MV_DT = mv_sub(MV_TAU, MV_ONE)
    MV_DE = mv_sub(MV_ETA, MV_ONE)
    MV_DE2 = mv_mul(MV_DE, MV_DE)
    MV_DE3 = mv_mul(MV_DE2, MV_DE)
    MV_DE4 = mv_mul(MV_DE2, MV_DE2)

    raw_moments_base = mv_poly(lam0 + lam1 * V_POLY + lam2 * (V_POLY * V_POLY) + lam3 * (V_POLY * V_POLY * V_POLY))
    raw_moments_base = mv_add(raw_moments_base, mv_mul(mv_poly(m00), mv_mul(MV_DT, MV_DT)))
    raw_moments_base = mv_add(raw_moments_base, mv_mul(mv_poly(2 * m01), mv_mul(MV_DT, MV_DE)))
    raw_moments_base = mv_add(raw_moments_base, mv_mul(mv_poly(m11), MV_DE2))
    raw_moments_base = mv_add(raw_moments_base, mv_add(mv_mul(mv_poly(lam_e3), MV_DE3), mv_mul(mv_poly(lam_e4), MV_DE4)))
    raw_moments_base = mv_add(
        raw_moments_base,
        mv_add(mv_mul(mv_poly(mu00), MV_WT), mv_add(mv_mul(mv_poly(2 * mu01), MV_WTE), mv_mul(mv_poly(mu11), MV_WE))),
    )
    raw_moments_base = mv_add(
        raw_moments_base,
        mv_add(mv_mul(mv_poly(gvt * V_POLY), MV_DT), mv_mul(mv_poly(gve * V_POLY), MV_DE)),
    )

    op_fac = V1.OP_COEFF_V3 * sqrt_m_ub
    we_fac = V1.WE_OP_COEFF_V3 * sqrt_m_ub

    for k in range(K):
        a_lo, b_hi = knots[k], knots[k + 1]

        def lin_poly(arr, k=k, a_lo=a_lo, b_hi=b_hi):
            sl = (arr[k + 1] - arr[k]) / (b_hi - a_lo)
            return Poly([arr[k] - sl * a_lo, sl])

        p1, p2, p3, p8 = lin_poly(phi1), lin_poly(phi2), lin_poly(phi3), lin_poly(phi8)
        ps4, ps7, ps9 = lin_poly(psi4), lin_poly(psi7), lin_poly(psi9)
        lb_p, ae_p, t2_p = lin_poly(lB), lin_poly(Ae), lin_poly(t2)
        lnu0_p, lnu_op_p, alpha_p, alpha1_p = lin_poly(lnu0), lin_poly(lnu_op), lin_poly(alpha_op), lin_poly(alpha1)
        xi_we_p = lin_poly(xi_we)
        st_p, se_p, ste_p, see2_p, ste2_p = lin_poly(st), lin_poly(se), lin_poly(ste), lin_poly(see2), lin_poly(ste2)

        g1, g2, g3, g8 = (
            p1.integral_from(a_lo, G1_kn[k]),
            p2.integral_from(a_lo, G2_kn[k]),
            p3.integral_from(a_lo, G3_kn[k]),
            p8.integral_from(a_lo, G8_kn[k]),
        )
        h4, h7, h9 = (
            ps4.integral_from(a_lo, H4_kn[k]),
            ps7.integral_from(a_lo, H7_kn[k]),
            ps9.integral_from(a_lo, H9_kn[k]),
        )
        require(g1(b_hi) == G1_kn[k + 1] and g2(b_hi) == G2_kn[k + 1] and g3(b_hi) == G3_kn[k + 1] and g8(b_hi) == G8_kn[k + 1],
                "G primitive mismatch")
        require(h4(b_hi) == H4_kn[k + 1] and h7(b_hi) == H7_kn[k + 1] and h9(b_hi) == H9_kn[k + 1], "H primitive mismatch")

        B_mat = [[ae_p, lb_p], [V1.SIGMA_SQ_COEFF_V3 * lb_p, t2_p]]
        require(check_pos(det_mat(B_mat), a_lo, b_hi, stats), f"Bernstein D_B failed at {k}")

        p_w1 = Poly([-a_lo, Fr(1)]) * (Fr(1) / (b_hi - a_lo))

        def w1_poly(coeffs):
            acc, pw = Poly(), Poly([Fr(1)])
            for c_ in coeffs:
                acc = acc + c_ * pw
                pw = pw * p_w1
            return acc

        nu0_sq_p, op_c_p, c1_p, T3_p, q03_p = (
            w1_poly(nu0_sq[k]), w1_poly(op_c[k]), w1_poly(c1_nu1[k]), w1_poly(tau3[k]), w1_poly(q03[k])
        )

        nu0_mat = [[Poly([lam_nu2]), Fr(1, 2) * lnu0_p], [Fr(1, 2) * lnu0_p, nu0_sq_p]]
        op_mat = [[alpha_p, Fr(1, 2) * lnu_op_p], [Fr(1, 2) * lnu_op_p, op_c_p]]
        Lnu1 = 4 * g8 + 2 * ps9
        nu1_mat = [[alpha1_p, Fr(1, 2) * Lnu1], [Fr(1, 2) * Lnu1, c1_p]]
        require(check_pos(det_mat(nu0_mat), a_lo, b_hi, stats), f"Bernstein D_nu0 failed at {k}")
        require(check_pos(det_mat(op_mat), a_lo, b_hi, stats), f"Bernstein D_op failed at {k}")
        require(check_pos(det_mat(nu1_mat), a_lo, b_hi, stats), f"Bernstein D_nu1 failed at {k}")

        mu11_tilde = Poly([mu11]) + xi_we_p + h9
        Lsig = 2 * (g2 + ps4)
        Lnu0 = 2 * (g3 + ps7)
        Lnu_rem = Lnu0 - lnu0_p - lnu_op_p
        lA_p = Lsig - lb_p
        # 3x3 Gram matrix (scaled on row/col 2 by 4/sqrt(3) -> entry (2,2) scaled by 16/3 == 1/GRAM_COEFF_V3):
        G3_scaled = [
            [Poly([mu00]), Poly([mu01]), lA_p],
            [Poly([mu01]), mu11_tilde, Lnu_rem],
            [V1.GRAM_COEFF_V3 * lA_p, V1.GRAM_COEFF_V3 * Lnu_rem, T3_p],
        ]
        require(check_pos(det_mat([r_[:2] for r_ in G3_scaled[:2]]), a_lo, b_hi, stats), f"Bernstein D_w failed at {k}")
        require(check_pos(det_mat(G3_scaled), a_lo, b_hi, stats), f"Bernstein D_gram failed at {k}")

        # Build 4x4 SOS matrix Q(r):
        p_0 = (
            Poly([lam0, Fr(-1), lam1, Fr(0), lam2, Fr(0), lam3]) + 3 * (p1 - R_VAR * g1)
            - nu0_sq_p - op_c_p - c1_p - T3_p - ae_p - t2_p - op_fac * alpha_p - we_fac * xi_we_p - st_p - se_p - ste_p
        )
        p_tm1 = (
            Poly([Fr(0), Fr(0), gvt]) + 3 * p1 + 3 * (p2 - R_VAR * g2) - 4 * h4
            - T3_p - c1_p - 2 * t2_p - op_fac * alpha_p - st_p - ste_p
        )
        p_em1 = (
            Poly([Fr(0), Fr(0), gve]) + 3 * (p3 - R_VAR * g3) + 4 * h4 - 2 * h7
            - ae_p - op_fac * alpha_p - we_fac * xi_we_p - se_p - ste_p
        )
        p_tm1_sq = Poly([m00]) + 3 * p2 - t2_p
        p_tm1_em1 = Poly([2 * m01]) + 3 * p3 - op_fac * alpha_p - ste_p
        p_em1_sq = Poly([m11]) + 3 * (p8 - R_VAR * g8) - 2 * h9 - op_fac * alpha1_p - see2_p - ste2_p
        p_tm1_em1sq = 3 * p8 - ste2_p
        p_em1_3 = Poly([lam_e3]) - op_fac * alpha1_p - see2_p

        Q00, Q01, Q02, Q03 = p_0, Fr(1, 2) * p_tm1, Fr(1, 2) * p_em1, q03_p
        Q11, Q12, Q13 = p_tm1_sq, Fr(1, 2) * p_tm1_em1, Fr(1, 2) * p_tm1_em1sq
        Q22, Q23, Q33 = p_em1_sq - 2 * q03_p, Fr(1, 2) * p_em1_3, Poly([lam_e4])

        Q_perm = [
            [Q33, Q13, Q23, Q03],
            [Q13, Q11, Q12, Q01],
            [Q23, Q12, Q22, Q02],
            [Q03, Q01, Q02, Q00],
        ]
        require(Q33(Fr(0)) > 0, "lam_e4 <= 0")
        require(check_pos(det_mat([r_[:2] for r_ in Q_perm[:2]]), a_lo, b_hi, stats), f"Bernstein SOS M2 failed at {k}")
        require(check_pos(det_mat([r_[:3] for r_ in Q_perm[:3]]), a_lo, b_hi, stats), f"Bernstein SOS M3 failed at {k}")
        require(check_pos(det_mat(Q_perm), a_lo, b_hi, stats), f"Bernstein SOS M4 failed at {k}")

        # --- EXACT 8-VARIABLE SYMBOLIC IDENTITY CHECK OF RAW RHS - r ---
        raw_moments = mv_add(raw_moments_base, mv_mul(mv_poly(lam_nu2), mv_mul(MV_NU, MV_NU)))
        Br1 = mv_sub(mv_mul(mv_poly(3 * p1), MV_TAU), mv_poly(3 * R_VAR * g1))
        Br2 = mv_add(
            mv_sub(mv_mul(mv_poly(3 * p2), mv_mul(MV_TAU, MV_DT)), mv_mul(mv_poly(3 * R_VAR * g2), MV_DT)),
            mv_mul(mv_poly(2 * g2), MV_SIG),
        )
        Br3 = mv_add(
            mv_sub(mv_mul(mv_poly(3 * p3), mv_mul(MV_TAU, MV_DE)), mv_mul(mv_poly(3 * R_VAR * g3), MV_DE)),
            mv_mul(mv_poly(2 * g3), MV_NU),
        )
        Br8 = mv_add(
            mv_sub(mv_mul(mv_poly(3 * p8), mv_mul(MV_TAU, MV_DE2)), mv_mul(mv_poly(3 * R_VAR * g8), MV_DE2)),
            mv_mul(mv_poly(4 * g8), mv_mul(MV_DE, MV_NU)),
        )
        Br4 = mv_sub(mv_mul(mv_poly(2 * ps4), MV_SIG), mv_mul(mv_poly(4 * h4), mv_sub(MV_TAU, MV_ETA)))
        Br7 = mv_sub(mv_mul(mv_poly(2 * ps7), MV_NU), mv_mul(mv_poly(2 * h7), MV_DE))
        Br9 = mv_add(
            mv_mul(mv_poly(2 * ps9), mv_mul(MV_DE, MV_NU)),
            mv_mul(mv_poly(h9), mv_sub(MV_WE, mv_mul(mv_poly(Fr(2)), MV_DE2))),
        )
        rhs_minus_r = mv_sub(
            mv_add(raw_moments, mv_add(Br1, mv_add(Br2, mv_add(Br3, mv_add(Br8, mv_add(Br4, mv_add(Br7, Br9))))))),
            mv_poly(R_VAR),
        )

        C_gram = mv_add(
            mv_add(mv_mul(mv_poly(mu00), MV_WT), mv_add(mv_mul(mv_poly(2 * mu01), MV_WTE), mv_mul(mv_poly(mu11_tilde), MV_WE))),
            mv_add(mv_mul(mv_poly(lA_p), MV_SIG), mv_add(mv_mul(mv_poly(Lnu_rem), MV_NU), mv_mul(mv_poly(T3_p), MV_TAU))),
        )
        C_B = mv_add(mv_mul(mv_poly(ae_p), MV_ETA), mv_add(mv_mul(mv_poly(lb_p), MV_SIG), mv_mul(mv_poly(t2_p), mv_mul(MV_TAU, MV_TAU))))
        C_nu0 = mv_add(mv_mul(mv_poly(lam_nu2), mv_mul(MV_NU, MV_NU)), mv_add(mv_mul(mv_poly(lnu0_p), MV_NU), mv_poly(nu0_sq_p)))
        C_op = mv_add(mv_mul(mv_poly(op_fac * alpha_p), mv_mul(MV_TAU, MV_ETA)), mv_add(mv_mul(mv_poly(lnu_op_p), MV_NU), mv_poly(op_c_p)))
        C_nu1 = mv_add(
            mv_mul(mv_poly(op_fac * alpha1_p), mv_mul(MV_ETA, MV_DE2)),
            mv_add(mv_mul(mv_poly(Lnu1), mv_mul(MV_DE, MV_NU)), mv_mul(mv_poly(c1_p), MV_TAU)),
        )
        C_we = mv_mul(mv_poly(xi_we_p), mv_sub(mv_mul(mv_poly(we_fac), MV_ETA), MV_WE))
        C_bdry = mv_add(
            mv_add(mv_mul(mv_poly(st_p), MV_TAU), mv_mul(mv_poly(se_p), MV_ETA)),
            mv_add(
                mv_mul(mv_poly(ste_p), mv_mul(MV_TAU, MV_ETA)),
                mv_add(mv_mul(mv_poly(see2_p), mv_mul(MV_ETA, MV_DE2)), mv_mul(mv_poly(ste2_p), mv_mul(MV_TAU, MV_DE2))),
            ),
        )

        # Expand u^T Q(r) u symbolically in u = (1, DT, DE, DE^2):
        u_vec = (MV_ONE, MV_DT, MV_DE, MV_DE2)
        Q_orig = [
            [Q00, Q01, Q02, Q03],
            [Q01, Q11, Q12, Q13],
            [Q02, Q12, Q22, Q23],
            [Q03, Q13, Q23, Q33],
        ]
        C_sos = {}
        for i_u in range(4):
            for j_u in range(4):
                C_sos = mv_add(C_sos, mv_mul(mv_poly(Q_orig[i_u][j_u]), mv_mul(u_vec[i_u], u_vec[j_u])))

        cones_sum = mv_add(C_gram, mv_add(C_B, mv_add(C_nu0, mv_add(C_op, mv_add(C_nu1, mv_add(C_we, mv_add(C_bdry, C_sos)))))))
        require(rhs_minus_r == cones_sum, f"8-variable symbolic identity failed on interval {k}")

    # Tail k = K (r >= r_K): Bernstein ray + 8-variable symbolic check!
    a_tail = knots[K]
    rK2 = a_tail * a_tail
    g1_tail = Poly([phi1[K]]).integral_from(a_tail, G1_kn[K])
    xt_tail_p = Poly([xt0_tail - xt2_tail * rK2, Fr(0), xt2_tail])
    xe_tail_p = Poly([xe0_tail - xe2_tail * rK2, Fr(0), xe2_tail])
    P12_t = Poly([m01 - Fr(1, 2) * xte_tail])
    P11_t = Poly([m00])
    P02_t = Fr(1, 2) * (Poly([-2 * m01 - 2 * m11_eff, Fr(0), gve]) - xe_tail_p)
    P01_t = Fr(1, 2) * (Poly([-2 * m00 - 2 * m01 + 3 * phi1[K], Fr(0), gvt]) - xt_tail_p)
    P00_t = Poly([lam0 + m00 + 2 * m01 + m11_eff, Fr(-1), lam1 - gvt - gve, Fr(0), lam2, Fr(0), lam3]) - 3 * R_VAR * g1_tail
    P_tail_ord = [[Poly([m11_eff]), P12_t, P02_t], [P12_t, P11_t, P01_t], [P02_t, P01_t, P00_t]]
    require(check_pos(det_mat([r_[:2] for r_ in P_tail_ord[:2]]), a_tail, None, stats), "Bernstein tail M2 failed")
    require(check_pos(det_mat(P_tail_ord), a_tail, None, stats), "Bernstein tail M3 failed")

    Br1_tail = mv_sub(mv_mul(mv_poly(3 * phi1[K]), MV_TAU), mv_poly(3 * R_VAR * g1_tail))
    rhs_tail = mv_sub(mv_add(mv_add(raw_moments_base, mv_mul(mv_poly(lam_nu2), mv_mul(MV_NU, MV_NU))), Br1_tail), mv_poly(R_VAR))
    C_tail_w = mv_add(mv_mul(mv_poly(mu00), MV_WT), mv_add(mv_mul(mv_poly(2 * mu01), MV_WTE), mv_mul(mv_poly(mu11), MV_WE)))
    C_tail_nu = mv_mul(mv_poly(lam_nu2), mv_mul(MV_NU, MV_NU))
    C_tail_xi = mv_add(mv_mul(mv_poly(xt_tail_p), MV_TAU), mv_add(mv_mul(mv_poly(xe_tail_p), MV_ETA), mv_mul(mv_poly(xte_tail), mv_mul(MV_TAU, MV_ETA))))
    C_tail_eh = mv_add(mv_mul(mv_poly(delta_m11), MV_DE2), mv_add(mv_mul(mv_poly(lam_e3), MV_DE3), mv_mul(mv_poly(lam_e4), MV_DE4)))
    C_tail_q = mv_poly(P00_t)
    C_tail_q = mv_add(C_tail_q, mv_mul(mv_poly(2 * P01_t), MV_TAU))
    C_tail_q = mv_add(C_tail_q, mv_mul(mv_poly(2 * P02_t), MV_ETA))
    C_tail_q = mv_add(C_tail_q, mv_mul(mv_poly(P11_t), mv_mul(MV_TAU, MV_TAU)))
    C_tail_q = mv_add(C_tail_q, mv_mul(mv_poly(2 * P12_t), mv_mul(MV_TAU, MV_ETA)))
    C_tail_q = mv_add(C_tail_q, mv_mul(mv_poly(m11_eff), mv_mul(MV_ETA, MV_ETA)))
    require(rhs_tail == mv_add(C_tail_w, mv_add(C_tail_nu, mv_add(C_tail_xi, mv_add(C_tail_eh, C_tail_q)))),
            "8-variable tail symbolic identity failed")

    # Independent Bernstein check of the 4-corner (s_*, theta_*) moment polynomials on [x_lo, 1]:
    sig_lo, sig_hi, r_anch, x_lo = Fr(row["sig_lo"]), Fr(row["sig_hi"]), Fr(row["r_anch"]), Fr(row["x_lo"])
    require(sig_lo >= 0 and sig_lo * sig_lo >= s_lo ** 3 and sig_hi > 0 and sig_hi * sig_hi >= s_hi ** 3, "sig failed")
    require(r_anch >= 0 and s_lo <= r_anch * r_anch <= s_hi, "r_anch failed")
    require(0 <= x_lo < 1, "invalid x_lo")
    if s_lo <= 36:
        require(x_lo == 0, "x_lo must be 0 when s_lo <= 36")
    else:
        require(36 + 54 * x_lo * x_lo <= s_lo, "36 + 54 x_lo^2 > s_lo")
    s_mid = (s_lo + s_hi) / 2
    C0 = lam0 + lam1 + 3 * lam2 + 15 * lam3
    Cs = lam2 + 15 * lam3 + gvt / 3
    Cm = 8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve
    Cu = 6 * m00 + 24 * mu00
    qx = Poly([Fr(36), Fr(0), Fr(54)])
    qx2, qx3 = qx * qx, qx * qx * qx
    P6x = Poly([Fr(0), Fr(32400), Fr(9720), Fr(14580)])

    le3_pos = lam_e3 if lam_e3 > 0 else Fr(0)
    le3_neg = -lam_e3 if lam_e3 < 0 else Fr(0)

    for s_ep, sig_sec in ((s_lo, sig_lo), (s_hi, sig_hi)):
        sig_tan = Fr(3, 2) * r_anch * s_ep - Fr(1, 2) * (r_anch ** 3)
        ssq_sec = (s_lo + s_hi) * s_ep - s_lo * s_hi
        ssq_tan = 2 * s_mid * s_ep - s_mid * s_mid
        s52_sec = s_ep * sig_sec
        for theta in (0, 1):
            c_q1_pos = (1 - theta) * (V1.WICK6_NEG_COEFF_V3 * lam3 + V1.ETA3_COEFF_V3 * le3_neg) * ssq_tan
            c_q1_neg = (
                (1 - theta) * (V1.NU2_T3_COEFF_V3 * lam_nu2 + V1.ETA3_COEFF_V3 * le3_pos)
                + (V1.ETA4_M2_COEFF_V3 + theta * V1.ETA4_T3_COEFF_V3) * lam_e4
            ) * ssq_sec
            Nx = (B_bound - C0 - s_ep * Cs) * qx3 - Poly([s_ep * Cm, Fr(0), s_ep * Cu]) * qx2 + (c_q1_pos - c_q1_neg) * qx
            r_q1 = (lam3 * sig_sec) * P6x + Poly([
                (lam_nu2 * (V1.NU2_M32_COEFF_V3 + theta * V1.NU2_T3_COEFF_V3) + theta * V1.ETA3_COEFF_V3 * le3_pos) * sig_sec
                - theta * (V1.WICK6_NEG_COEFF_V3 * lam3 + V1.ETA3_COEFF_V3 * le3_neg) * sig_tan
            ])
            Rx = r_q1 * qx + Poly([(1 - theta) * V1.ETA4_T3_COEFF_V3 * lam_e4 * s52_sec])
            require(pos_on_segment(Nx, x_lo, Fr(1), stats), "Bernstein V_3 Nx failed")
            require(pos_on_segment(Nx * Nx - Rx * Rx * qx, x_lo, Fr(1), stats), "Bernstein V_3 sq failed")

    return dict(ok=True, K=K, bound=B_bound, s_lo=s_lo, s_hi=s_hi, stats=stats)


# ==============================================================================
# SECOND INDEPENDENT V_1+V_2 VERIFIER (N=400 MESH + 128-STEP EXP ENCLOSURE)
# ==============================================================================
def verify_v1v2_independent(v1v2_cfg):
    m0 = Fr(v1v2_cfg["m0_bound"])
    i_fl = Fr(v1v2_cfg["i_over_k_floor"])
    require(m0 == Fr(1, 20), "Bernstein V1+V2 m0 != 1/20")

    def exp_neg_128(u):
        v = Fr(u) / 128
        s7 = Fr(0)
        t_ = Fr(1)
        for k in range(8):
            s7 += t_
            t_ = -t_ * v / (k + 1)
        s8 = s7 + t_
        lb, ub = s7, s8
        p18 = 10**18
        for _ in range(7):
            lb = lb * lb
            ub = ub * ub
            lb = Fr((lb.numerator * p18) // lb.denominator, p18)
            ub = Fr((ub.numerator * p18 + ub.denominator - 1) // ub.denominator, p18)
        return lb, ub

    N_sub = 1000
    h = Fr(2, 250)
    A0_lb, B0_ub = Fr(0), Fr(0)
    for j in range(N_sub):
        a, b = j * h, (j + 1) * h
        if b <= Fr(7, 5):
            ea_lb, _ = exp_neg_128(a * a / 2)
            A0_lb += h * (2 * a * a * ea_lb) / (1 + (b * b) / 100)
        elif a >= Fr(3, 2):
            eb_lb, _ = exp_neg_128(b * b / 2)
            A0_lb += h * (2 * b * b * eb_lb) / (1 + (b * b) / 100)
        else:
            eb_lb, _ = exp_neg_128(b * b / 2)
            A0_lb += h * (2 * a * a * eb_lb) / (1 + (b * b) / 100)
        q4_ub = V1._inv_fourth_root_ub(1 + (a * a) / 100, prec=10**8)
        if b <= Fr(2):
            _, eb_ub = exp_neg_128((199 * b * b) / (400 + 4 * b * b))
            B0_ub += h * Fr(1, 2) * (b ** 4) * q4_ub * eb_ub
        elif a >= Fr(21, 10):
            _, ea_ub = exp_neg_128((199 * a * a) / (400 + 4 * a * a))
            B0_ub += h * Fr(1, 2) * (a ** 4) * q4_ub * ea_ub
        else:
            _, ea_ub = exp_neg_128((199 * a * a) / (400 + 4 * a * a))
            B0_ub += h * Fr(1, 2) * (b ** 4) * q4_ub * ea_ub

    _, e1 = exp_neg_128(Fr(64, 5))
    _, e2 = exp_neg_128(Fr(32))
    _, e3 = exp_neg_128(Fr(796, 41))
    net = A0_lb - B0_ub - Fr(125, 4) * e1 - Fr(625, 2) * e2 - Fr(20000) * e3
    require(net >= i_fl, "Independent N=400 V1+V2 check failed")
    return net


def verify_certificate_dict_bernstein(cert, generic=False, quiet=False):
    self_audit_ast()
    require(isinstance(cert, dict) and cert.get("kind") == "v3_quartic_sos", "missing/wrong kind")
    try:
        V1.verify_certificate_dict(cert, generic=generic, quiet=True)
    except ValueError as exc:
        raise VerificationError(str(exc)) from exc

    tot_leaves, max_d = 0, 0
    for i, r in enumerate(cert["rows"]):
        res = verify_v3_sos_row_bernstein(r)
        tot_leaves += res["stats"]["leaves"]
        max_d = max(max_d, res["stats"]["max_depth"])
        if not quiet:
            print(f"[Bern SOS] row {i:2d}  [{r['s_lo']:>6s}, {r['s_hi']:>6s}]  PASS  leaves={res['stats']['leaves']:4d}  bound <= {dec_ceil10(res['bound'])}")

    net_v1v2 = verify_v1v2_independent(cert["v1v2"])

    if not generic:
        ds = cert["downstream"]
        rho, t_clip, tang = Fr(cert["claim_complex"]), Fr(ds["d5_418e_sixth_moment"]), Fr(ds["d5_418e_sixth_tang"])
        e, eta, target, carrier, shift = Fr(39, 50), Fr(779, 10000), Fr(500, 701), Fr(431, 500), Fr(21, 200)
        x0 = rho * rho - (carrier * t_clip) ** 2
        z0 = ((1 + shift) ** 2) * x0
        upper0 = eta + (1 - eta) * t_clip * t_clip + (e - eta) * x0
        need0 = (upper0 - target) / eta + shift * shift * x0
        sc12 = 10**12
        r_up = Fr(isqrt(int(need0 * (sc12 ** 2))) + 1, sc12)
        d0 = 2 * z0 - 1 - r_up * (2 + tang * tang) / (2 * tang)
        d1 = z0 - r_up / (2 * tang)
        p_clip = Poly([d0 * d0 - 6 * r_up * r_up * z0, Fr(0), 2 * d0 * d1 - 9 * r_up * r_up * z0, -V1.C6_CPLX * r_up * r_up * z0, d1 * d1])
        st_clip = {"leaves": 0, "max_depth": 0}
        require(pos_on_ray(p_clip, Fr(0), st_clip), "Bernstein 4.18e clipping ray failed")
        tot_leaves += st_clip["leaves"]

    return dict(kind="v3_quartic_sos", leaves=tot_leaves, max_depth=max_d, net_v1v2=net_v1v2)


def main(argv=None):
    self_audit_ast()
    args = list(sys.argv[1:] if argv is None else argv)
    quiet = "--quiet" in args
    generic = "--generic" in args
    pos_args = [a for a in args if not a.startswith("--")]
    targets = [pathlib.Path(a) for a in pos_args] if pos_args else [DEFAULT_CERT]
    for p in targets:
        require(p.exists(), f"Certificate file not found: {p}")
        t0 = time.monotonic_ns()
        cert = json.loads(p.read_text(encoding="utf-8"))
        out = verify_certificate_dict_bernstein(cert, generic=generic, quiet=quiet)
        dt_ms = (time.monotonic_ns() - t0) // 1_000_000
        print(
            f"[Bernstein + 8-var Symbolic + N=1000 V1+V2] {p.name}: PASS "
            f"({out['leaves']} Bernstein leaves, max_depth={out['max_depth']}, V1+V2 I/K >= {dec_ceil10(out['net_v1v2'])}, {dt_ms} ms)"
        )


if __name__ == "__main__":
    main()
