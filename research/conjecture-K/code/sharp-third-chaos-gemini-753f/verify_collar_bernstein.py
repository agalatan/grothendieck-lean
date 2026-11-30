#!/usr/bin/env python3
"""Independent exact rational De Casteljau Bernstein + 8-variable symbolic polynomial verifier
for `cert_v3_collar.json` (zero Sturm code shared with `verify_collar.py`).

100% Python 3 standard library (`ast`, `fractions`, `json`, `math`, `pathlib`, `sys`).
Zero floating-point operations, types, or literals (`self_audit_ast()`).
Zero `assert` statements (`-O`-safe `require(...)`).
"""
import ast
from fractions import Fraction as Fr
import json
from math import comb, gcd, isqrt
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
CERT_PATH = HERE / "cert_v3_collar.json"

ALLOWED_MODULES = {"ast", "fractions", "json", "math", "pathlib", "sys"}
ALLOWED_MATH_NAMES = {"comb", "gcd", "isqrt"}
FORBIDDEN_NAMES = {"fl" + "oat", "comp" + "lex"}
MAX_SUBDIV_DEPTH = 36

S_COVER_V3 = Fr(90)
GRAM_COEFF_V3 = Fr(3, 16)
SIGMA_SQ_COEFF_V3 = Fr(3, 2)
OP_COEFF_V3 = Fr(3)
WE_OP_COEFF_V3 = Fr(4)
WICK6_NEG_COEFF_V3 = Fr(4320)
NU2_T3_COEFF_V3 = Fr(9)
NU2_M32_COEFF_V3 = Fr(6)
ETA3_COEFF_V3 = Fr(8)
ETA4_M2_COEFF_V3 = Fr(12)
ETA4_T3_COEFF_V3 = Fr(48)


class VerificationError(ValueError):
    pass


def require(cond, msg="Bernstein verification check failed"):
    if not cond:
        raise VerificationError(msg)


def self_audit_ast(target_path=None):
    p = pathlib.Path(__file__) if target_path is None else pathlib.Path(target_path)
    src = p.read_text(encoding="utf-8")
    tree = ast.parse(src, filename=str(p))
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise VerificationError(f"{p.name}: bare assert at line {node.lineno}")
        if isinstance(node, ast.Constant) and type(node.value).__name__ in FORBIDDEN_NAMES:
            raise VerificationError(f"{p.name}: float/complex literal at line {node.lineno}")
        if isinstance(node, ast.Import):
            for alias in node.names:
                require(alias.name in ALLOWED_MODULES, f"{p.name}: disallowed import {alias.name}")
        if isinstance(node, ast.ImportFrom):
            require(node.module in ALLOWED_MODULES, f"{p.name}: disallowed from-import {node.module}")
            if node.module == "math":
                for alias in node.names:
                    require(alias.name in ALLOWED_MATH_NAMES, f"{p.name}: disallowed math.{alias.name}")
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
            require(node.func.id not in FORBIDDEN_NAMES, f"{p.name}: forbidden call {node.func.id}")


# ==============================================================================
# UNIVARIATE POLYNOMIAL CLASS & DE CASTELJAU BERNSTEIN SUBDIVISION
# ==============================================================================
class Poly:
    __slots__ = ("c",)

    def __init__(self, coeffs=()):
        q = [Fr(x) for x in coeffs]
        while q and q[-1] == 0:
            q.pop()
        self.c = tuple(q)

    @staticmethod
    def wrap(x):
        return x if isinstance(x, Poly) else Poly([x] if isinstance(x, (int, Fr)) else x)

    def __bool__(self):
        return bool(self.c)

    def __eq__(self, other):
        return self.c == Poly.wrap(other).c

    def __neg__(self):
        return Poly([-x for x in self.c])

    def __add__(self, other):
        o = Poly.wrap(other).c
        n = max(len(self.c), len(o))
        return Poly([(self.c[i] if i < len(self.c) else Fr(0)) + (o[i] if i < len(o) else Fr(0)) for i in range(n)])

    def __sub__(self, other):
        o = Poly.wrap(other).c
        n = max(len(self.c), len(o))
        return Poly([(self.c[i] if i < len(self.c) else Fr(0)) - (o[i] if i < len(o) else Fr(0)) for i in range(n)])

    def __mul__(self, other):
        o = Poly.wrap(other).c
        if not self.c or not o:
            return Poly()
        out = [Fr(0)] * (len(self.c) + len(o) - 1)
        for i, a in enumerate(self.c):
            if a:
                for j, b in enumerate(o):
                    out[i + j] += a * b
        return Poly(out)

    def __call__(self, x):
        x = Fr(x)
        acc = Fr(0)
        for c in reversed(self.c):
            acc = acc * x + c
        return acc

    def deriv(self):
        return Poly([i * self.c[i] for i in range(1, len(self.c))])

    def prim(self, a_lo, val_at_a):
        raw = Poly([Fr(0)] + [self.c[i] / (i + 1) for i in range(len(self.c))])
        return Poly([Fr(val_at_a) - raw(a_lo)] + list(raw.c[1:]))

    def shift_scale(self, a, w):
        res = Poly()
        lin = Poly([Fr(a), Fr(w)])
        for c in reversed(self.c):
            res = res * lin + Poly([c])
        return res


def det_mat(M):
    n = len(M)
    if n == 1:
        return M[0][0]
    if n == 2:
        return M[0][0] * M[1][1] - M[0][1] * M[1][0]
    acc = Poly()
    for j in range(n):
        if not M[0][j]:
            continue
        sub = [[M[r][col] for col in range(n) if col != j] for r in range(1, n)]
        term = M[0][j] * det_mat(sub)
        acc = acc + term if (j % 2 == 0) else acc - term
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
    """Exact ray positivity on [a, oo) via rational inversion r = a + u/(1 - u), u in [0, 1]."""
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
# BERNSTEIN + 8-VARIABLE SYMBOLIC POLYNOMIAL ROW VERIFIER
# ==============================================================================
def verify_v3_cubic_sos_row_bernstein(row):
    stats = {"leaves": 0, "max_depth": 0}
    s_lo, s_hi = Fr(row["s_lo"]), Fr(row["s_hi"])
    require(0 <= s_lo < s_hi <= S_COVER_V3, f"invalid slab [{s_lo}, {s_hi}]")
    B_bound = Fr(row["bound"])
    sig_lo, sig_hi = Fr(row["sig_lo"]), Fr(row["sig_hi"])
    r_anch = Fr(row["r_anch"])
    x_lo = Fr(row["x_lo"])
    require(sig_lo >= 0 and sig_lo * sig_lo >= s_lo ** 3 and sig_hi >= 0 and sig_hi * sig_hi >= s_hi ** 3, "sig check")
    require(r_anch >= 0 and s_lo <= r_anch * r_anch <= s_hi, "r_anch check")

    knots = [Fr(x) for x in row["knots"]]
    K = len(knots) - 1
    kden = Fr(row["knot_den"])

    def get_arr(nm, exp_len):
        raw = row[nm]
        require(isinstance(raw, list) and len(raw) == exp_len and all(isinstance(x, int) for x in raw), f"bad {nm}")
        return [Fr(x, kden) for x in raw]

    phi1 = get_arr("phi1", K + 1)
    phi1_b2 = get_arr("phi1_b2", K)
    phi1_b3 = get_arr("phi1_b3", K)
    phi2 = get_arr("phi2", K + 1)
    phi3 = get_arr("phi3", K + 1)
    phi8 = get_arr("phi8", K + 1)
    psi4 = get_arr("psi4", K + 1)
    psi7 = get_arr("psi7", K + 1)
    psi9 = get_arr("psi9", K + 1)
    lB = get_arr("lB", K + 1)
    Ae = get_arr("Ae", K + 1)
    t2 = get_arr("t2", K + 1)
    lnu0 = get_arr("lnu0", K + 1)
    lnu_op = get_arr("lnu_op", K + 1)
    alpha_op = get_arr("alpha_op", K + 1)
    alpha1 = get_arr("alpha1", K + 1)
    xi_we = get_arr("xi_we", K + 1)
    st = get_arr("st", K + 1)
    se = get_arr("se", K + 1)
    ste = get_arr("ste", K + 1)
    see2 = get_arr("see2", K + 1)
    ste2 = get_arr("ste2", K + 1)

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
    require(det_mat([[Poly([lam_e4]), Poly([lam_e3 / 2])], [Poly([lam_e3 / 2]), Poly([delta_m11])]])(Fr(0)) >= 0, "eta_high PSD")

    m11_eff = m11 - delta_m11
    require(m00 > 0 and m11_eff > 0 and det_mat([[Poly([m00]), Poly([m01])], [Poly([m01]), Poly([m11_eff])]])(Fr(0)) > 0, "M_ker")
    require(mu00 > 0 and mu11 > 0 and det_mat([[Poly([mu00]), Poly([mu01])], [Poly([mu01]), Poly([mu11])]])(Fr(0)) > 0, "M_w")

    def trap_forward(arr):
        out = [Fr(0)]
        for j in range(K):
            out.append(out[-1] + Fr(1, 2) * (arr[j] + arr[j + 1]) * (knots[j + 1] - knots[j]))
        return out

    # Note: int_a^b w(1-w) dr = h/6 and int_a^b w(1-w)(2w-1) dr = 0!
    G1_kn = [Fr(0)]
    for j in range(K):
        h_j = knots[j + 1] - knots[j]
        G1_kn.append(G1_kn[-1] + Fr(1, 2) * (phi1[j] + phi1[j + 1]) * h_j + Fr(1, 6) * phi1_b2[j] * h_j)

    G2_kn, G3_kn, G8_kn = trap_forward(phi2), trap_forward(phi3), trap_forward(phi8)
    require(G2_kn[K] == 0 and G3_kn[K] == 0 and G8_kn[K] == 0, "compact support G_2/3/8 failed")
    psi4_int, psi7_int, psi9_int = trap_forward(psi4), trap_forward(psi7), trap_forward(psi9)
    H4_kn = [psi4_int[j] - psi4_int[K] for j in range(K + 1)]
    H7_kn = [psi7_int[j] - psi7_int[K] for j in range(K + 1)]
    H9_kn = [psi9_int[j] - psi9_int[K] for j in range(K + 1)]

    R_POLY = Poly([Fr(0), Fr(1)])
    V_POLY = Poly([Fr(0), Fr(0), Fr(1)])
    op_fac = OP_COEFF_V3 * sqrt_m_ub
    we_fac = WE_OP_COEFF_V3 * sqrt_m_ub

    MV_TM1 = mv_sub(MV_TAU, MV_ONE)
    MV_EM1 = mv_sub(MV_ETA, MV_ONE)
    MV_EM1_SQ = mv_mul(MV_EM1, MV_EM1)
    MV_EM1_3 = mv_mul(MV_EM1_SQ, MV_EM1)
    MV_EM1_4 = mv_mul(MV_EM1_SQ, MV_EM1_SQ)

    raw_base = mv_poly(Poly([lam0, Fr(0), lam1, Fr(0), lam2, Fr(0), lam3]))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(V_POLY * Poly([gvt])), MV_TM1))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(V_POLY * Poly([gve])), MV_EM1))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(m00), mv_mul(MV_TM1, MV_TM1)))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(2 * m01), mv_mul(MV_TM1, MV_EM1)))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(m11), MV_EM1_SQ))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(lam_e3), MV_EM1_3))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(lam_e4), MV_EM1_4))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(mu00), MV_WT))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(2 * mu01), MV_WTE))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(mu11), MV_WE))
    raw_base = mv_add(raw_base, mv_mul(mv_poly(lam_nu2), mv_mul(MV_NU, MV_NU)))

    for k in range(K):
        a_lo, b_hi = knots[k], knots[k + 1]
        h_k = b_hi - a_lo

        def lin_poly(arr, k=k, a_lo=a_lo, h_k=h_k):
            sl = (arr[k + 1] - arr[k]) / h_k
            return Poly([arr[k] - sl * a_lo, sl])

        p_w1 = Poly([-a_lo / h_k, Fr(1) / h_k])
        p_1mw1 = Poly([Fr(1)]) - p_w1
        p_2w1m1 = Poly([Fr(2)]) * p_w1 - Poly([Fr(1)])
        bub2 = p_w1 * p_1mw1
        bub3 = bub2 * p_2w1m1
        p1 = lin_poly(phi1) + Poly([phi1_b2[k]]) * bub2 + Poly([phi1_b3[k]]) * bub3
        require(p1(a_lo) == phi1[k] and p1(b_hi) == phi1[k + 1], f"phi1 continuity failed on k={k}")

        p2, p3, p8 = lin_poly(phi2), lin_poly(phi3), lin_poly(phi8)
        ps4, ps7, ps9 = lin_poly(psi4), lin_poly(psi7), lin_poly(psi9)
        lb_p, ae_p, t2_p = lin_poly(lB), lin_poly(Ae), lin_poly(t2)
        lnu0_p, lnu_op_p, alpha_p, alpha1_p = lin_poly(lnu0), lin_poly(lnu_op), lin_poly(alpha_op), lin_poly(alpha1)
        xi_we_p = lin_poly(xi_we)
        st_p, se_p, ste_p, see2_p, ste2_p = lin_poly(st), lin_poly(se), lin_poly(ste), lin_poly(see2), lin_poly(ste2)

        g1 = p1.prim(a_lo, G1_kn[k])
        g2, g3, g8 = p2.prim(a_lo, G2_kn[k]), p3.prim(a_lo, G3_kn[k]), p8.prim(a_lo, G8_kn[k])
        h4, h7, h9 = ps4.prim(a_lo, H4_kn[k]), ps7.prim(a_lo, H7_kn[k]), ps9.prim(a_lo, H9_kn[k])
        require(g1(b_hi) == G1_kn[k + 1] and g1.deriv() == p1, f"G_1 derivative/endpoint mismatch on k={k}")
        require(g2(b_hi) == G2_kn[k + 1] and g3(b_hi) == G3_kn[k + 1] and g8(b_hi) == G8_kn[k + 1], "G_2/3/8 mismatch")
        require(h4(b_hi) == H4_kn[k + 1] and h7(b_hi) == H7_kn[k + 1] and h9(b_hi) == H9_kn[k + 1], "H_4/7/9 mismatch")

        def w1_poly(cfs):
            acc, pw = Poly(), Poly([Fr(1)])
            for c_ in cfs:
                acc = acc + Poly([c_]) * pw
                pw = pw * p_w1
            return acc

        T3_p, nu0_sq_p, op_c_p, c1_p, q03_p = (
            w1_poly(tau3[k]), w1_poly(nu0_sq[k]), w1_poly(op_c[k]), w1_poly(c1_nu1[k]), w1_poly(q03[k])
        )

        # Bernstein positivity of all sub-cones:
        require(pos_on_segment(ae_p * t2_p - Poly([SIGMA_SQ_COEFF_V3]) * lb_p * lb_p, a_lo, b_hi, stats), f"C_B Bern k={k}")
        require(pos_on_segment(Poly([4 * lam_nu2]) * nu0_sq_p - lnu0_p * lnu0_p, a_lo, b_hi, stats), f"C_nu0 Bern k={k}")
        require(pos_on_segment(Poly([Fr(4)]) * alpha_p * op_c_p - lnu_op_p * lnu_op_p, a_lo, b_hi, stats), f"C_op Bern k={k}")
        Lnu1 = Poly([Fr(4)]) * g8 + Poly([Fr(2)]) * ps9
        require(pos_on_segment(Poly([Fr(4)]) * alpha1_p * c1_p - Lnu1 * Lnu1, a_lo, b_hi, stats), f"C_nu1 Bern k={k}")

        mu11_tilde = Poly([mu11]) + xi_we_p + h9
        Dw_p = Poly([mu00]) * mu11_tilde - Poly([mu01 * mu01])
        require(pos_on_segment(Dw_p, a_lo, b_hi, stats), f"D_w Bern k={k}")
        Lsig = Poly([Fr(2)]) * (g2 + ps4)
        Lnu0 = Poly([Fr(2)]) * (g3 + ps7)
        lA_p = Lsig - lb_p
        Lnu_rem = Lnu0 - lnu0_p - lnu_op_p
        gram_mat = [
            [Poly([Fr(1, 1) / GRAM_COEFF_V3]) * T3_p, Poly([Fr(1)]) * lA_p, Poly([Fr(1)]) * Lnu_rem],
            [Poly([Fr(1)]) * lA_p, Poly([Fr(4) * mu00]), Poly([Fr(4) * mu01])],
            [Poly([Fr(1)]) * Lnu_rem, Poly([Fr(4) * mu01]), Poly([Fr(4)]) * mu11_tilde],
        ]
        require(pos_on_segment(det_mat(gram_mat), a_lo, b_hi, stats), f"C_gram Bern k={k}")

        # Build exact 8-variable symbolic RHS - r:
        Br1 = mv_sub(mv_mul(mv_poly(Poly([Fr(3)]) * p1), MV_TAU), mv_poly(Poly([Fr(3)]) * R_POLY * g1))
        Br2 = mv_add(
            mv_mul(mv_sub(mv_mul(mv_poly(Poly([Fr(3)]) * p2), MV_TAU), mv_poly(Poly([Fr(3)]) * R_POLY * g2)), MV_TM1),
            mv_mul(mv_poly(Poly([Fr(2)]) * g2), MV_SIG),
        )
        Br3 = mv_add(
            mv_mul(mv_sub(mv_mul(mv_poly(Poly([Fr(3)]) * p3), MV_TAU), mv_poly(Poly([Fr(3)]) * R_POLY * g3)), MV_EM1),
            mv_mul(mv_poly(Poly([Fr(2)]) * g3), MV_NU),
        )
        Br8 = mv_add(
            mv_mul(mv_sub(mv_mul(mv_poly(Poly([Fr(3)]) * p8), MV_TAU), mv_poly(Poly([Fr(3)]) * R_POLY * g8)), MV_EM1_SQ),
            mv_mul(mv_poly(Poly([Fr(4)]) * g8), mv_mul(MV_EM1, MV_NU)),
        )
        Br4 = mv_sub(mv_mul(mv_poly(Poly([Fr(2)]) * ps4), MV_SIG),
                     mv_mul(mv_poly(Poly([Fr(4)]) * h4), mv_sub(MV_TAU, MV_ETA)))
        Br7 = mv_sub(mv_mul(mv_poly(Poly([Fr(2)]) * ps7), MV_NU),
                     mv_mul(mv_poly(Poly([Fr(2)]) * h7), MV_EM1))
        Br9 = mv_add(mv_mul(mv_poly(Poly([Fr(2)]) * ps9), mv_mul(MV_EM1, MV_NU)),
                     mv_mul(mv_poly(h9), mv_sub(MV_WE, mv_mul(mv_poly(Fr(2)), MV_EM1_SQ))))

        rhs_minus_r = mv_sub(raw_base, mv_poly(R_POLY))
        for Br in (Br1, Br2, Br3, Br8, Br4, Br7, Br9):
            rhs_minus_r = mv_add(rhs_minus_r, Br)

        # Build symbolic sum of nonnegative cones:
        C_gram = mv_add(
            mv_add(mv_mul(mv_poly(mu00), MV_WT), mv_mul(mv_poly(2 * mu01), MV_WTE)),
            mv_add(mv_mul(mv_poly(mu11_tilde), MV_WE),
                   mv_add(mv_mul(mv_poly(lA_p), MV_SIG),
                          mv_add(mv_mul(mv_poly(Lnu_rem), MV_NU), mv_mul(mv_poly(T3_p), MV_TAU)))),
        )
        C_B = mv_add(mv_mul(mv_poly(ae_p), MV_ETA),
                     mv_add(mv_mul(mv_poly(lb_p), MV_SIG), mv_mul(mv_poly(t2_p), mv_mul(MV_TAU, MV_TAU))))
        C_nu0 = mv_add(mv_mul(mv_poly(lam_nu2), mv_mul(MV_NU, MV_NU)),
                       mv_add(mv_mul(mv_poly(lnu0_p), MV_NU), mv_poly(nu0_sq_p)))
        C_op = mv_add(mv_mul(mv_poly(Poly([op_fac]) * alpha_p), mv_mul(MV_TAU, MV_ETA)),
                      mv_add(mv_mul(mv_poly(lnu_op_p), MV_NU), mv_poly(op_c_p)))
        C_nu1 = mv_add(mv_mul(mv_poly(Poly([op_fac]) * alpha1_p), mv_mul(MV_ETA, MV_EM1_SQ)),
                       mv_add(mv_mul(mv_poly(Lnu1), mv_mul(MV_EM1, MV_NU)), mv_mul(mv_poly(c1_p), MV_TAU)))
        C_we = mv_mul(mv_poly(xi_we_p), mv_sub(mv_mul(mv_poly(we_fac), MV_ETA), MV_WE))
        C_bdry = mv_add(
            mv_add(mv_mul(mv_poly(st_p), MV_TAU), mv_mul(mv_poly(se_p), MV_ETA)),
            mv_add(mv_mul(mv_poly(ste_p), mv_mul(MV_TAU, MV_ETA)),
                   mv_add(mv_mul(mv_poly(see2_p), mv_mul(MV_ETA, MV_EM1_SQ)),
                          mv_mul(mv_poly(ste2_p), mv_mul(MV_TAU, MV_EM1_SQ)))),
        )

        rem = rhs_minus_r
        for C_sub in (C_gram, C_B, C_nu0, C_op, C_nu1, C_we, C_bdry):
            rem = mv_sub(rem, C_sub)

        # Extract Q_sos entries directly from polynomial formulas and check exact 8-var identity!
        p_0 = (Poly([lam0, Fr(-1), lam1, Fr(0), lam2, Fr(0), lam3]) + Poly([Fr(3)]) * (p1 - R_POLY * g1)
               - (nu0_sq_p + op_c_p + c1_p + T3_p + ae_p + t2_p + Poly([op_fac]) * alpha_p
                  + Poly([we_fac]) * xi_we_p + st_p + se_p + ste_p))
        p_tm1 = (Poly([Fr(0), Fr(0), gvt]) + Poly([Fr(3)]) * p1 + Poly([Fr(3)]) * (p2 - R_POLY * g2) - Poly([Fr(4)]) * h4
                 - (T3_p + c1_p + Poly([Fr(2)]) * t2_p + Poly([op_fac]) * alpha_p + st_p + ste_p))
        p_em1 = (Poly([Fr(0), Fr(0), gve]) + Poly([Fr(3)]) * (p3 - R_POLY * g3) + Poly([Fr(4)]) * h4 - Poly([Fr(2)]) * h7
                 - (ae_p + Poly([op_fac]) * alpha_p + Poly([we_fac]) * xi_we_p + se_p + ste_p))
        p_tm1_sq = Poly([m00]) + Poly([Fr(3)]) * p2 - t2_p
        p_tm1_em1 = Poly([2 * m01]) + Poly([Fr(3)]) * p3 - (Poly([op_fac]) * alpha_p + ste_p)
        p_em1_sq = Poly([m11]) + Poly([Fr(3)]) * (p8 - R_POLY * g8) - Poly([Fr(2)]) * h9 - (Poly([op_fac]) * alpha1_p + see2_p + ste2_p)
        p_tm1_em1sq = Poly([Fr(3)]) * p8 - ste2_p
        p_em1_3 = Poly([lam_e3]) - (Poly([op_fac]) * alpha1_p + see2_p)

        Q00, Q01, Q02, Q03 = p_0, Poly([Fr(1, 2)]) * p_tm1, Poly([Fr(1, 2)]) * p_em1, q03_p
        Q11, Q12, Q13 = p_tm1_sq, Poly([Fr(1, 2)]) * p_tm1_em1, Poly([Fr(1, 2)]) * p_tm1_em1sq
        Q22, Q23, Q33 = p_em1_sq - Poly([Fr(2)]) * q03_p, Poly([Fr(1, 2)]) * p_em1_3, Poly([lam_e4])

        Q_perm = [
            [Q33, Q13, Q23, Q03],
            [Q13, Q11, Q12, Q01],
            [Q23, Q12, Q22, Q02],
            [Q03, Q01, Q02, Q00],
        ]
        require(pos_on_segment(det_mat([r_[:2] for r_ in Q_perm[:2]]), a_lo, b_hi, stats), f"M2_sos Bern k={k}")
        require(pos_on_segment(det_mat([r_[:3] for r_ in Q_perm[:3]]), a_lo, b_hi, stats), f"M3_sos Bern k={k}")
        require(pos_on_segment(det_mat(Q_perm), a_lo, b_hi, stats), f"M4_sos Bern k={k}")

        vec_v = [MV_ONE, MV_TM1, MV_EM1, MV_EM1_SQ]
        Q_orig = [
            [Q00, Q01, Q02, Q03],
            [Q01, Q11, Q12, Q13],
            [Q02, Q12, Q22, Q23],
            [Q03, Q13, Q23, Q33],
        ]
        C_sos = {}
        for ia in range(4):
            for jb in range(4):
                C_sos = mv_add(C_sos, mv_mul(mv_poly(Q_orig[ia][jb]), mv_mul(vec_v[ia], vec_v[jb])))
        require(mv_sub(rem, C_sos) == {}, f"8-variable symbolic polynomial identity failed on k={k}!")

    # Tail [r_K, oo) Bernstein + 8-variable symbolic check:
    a_tail = knots[K]
    rK2 = a_tail * a_tail
    g1_tail = Poly([phi1[K]]).prim(a_tail, G1_kn[K])
    xt_tail_p = Poly([xt0_tail - xt2_tail * rK2, Fr(0), xt2_tail])
    xe_tail_p = Poly([xe0_tail - xe2_tail * rK2, Fr(0), xe2_tail])
    P12_t = Poly([m01 - Fr(1, 2) * xte_tail])
    P11_t = Poly([m00])
    P02_t = Poly([Fr(1, 2)]) * (Poly([-2 * m01 - 2 * m11_eff, Fr(0), gve]) - xe_tail_p)
    P01_t = Poly([Fr(1, 2)]) * (Poly([-2 * m00 - 2 * m01 + 3 * phi1[K], Fr(0), gvt]) - xt_tail_p)
    P00_t = Poly([lam0 + m00 + 2 * m01 + m11_eff, Fr(-1), lam1 - gvt - gve, Fr(0), lam2, Fr(0), lam3]) - Poly([Fr(3)]) * R_POLY * g1_tail
    Q_tail = [
        [P11_t, P12_t, P01_t],
        [P12_t, Poly([m11_eff]), P02_t],
        [P01_t, P02_t, P00_t],
    ]
    require(pos_on_ray(det_mat([r_[:2] for r_ in Q_tail[:2]]), a_tail, stats), "M2_tail Bern failed")
    require(pos_on_ray(det_mat(Q_tail), a_tail, stats), "M3_tail Bern failed")

    Br1_tail = mv_sub(mv_mul(mv_poly(Poly([3 * phi1[K]])), MV_TAU), mv_poly(Poly([Fr(3)]) * R_POLY * g1_tail))
    rhs_tail_minus_r = mv_add(mv_sub(raw_base, mv_poly(R_POLY)), Br1_tail)
    C_tail_total = mv_add(
        mv_add(mv_mul(mv_poly(mu00), MV_WT), mv_add(mv_mul(mv_poly(2 * mu01), MV_WTE), mv_mul(mv_poly(mu11), MV_WE))),
        mv_add(
            mv_mul(mv_poly(lam_nu2), mv_mul(MV_NU, MV_NU)),
            mv_add(
                mv_add(mv_mul(mv_poly(delta_m11), MV_EM1_SQ),
                       mv_add(mv_mul(mv_poly(lam_e3), MV_EM1_3), mv_mul(mv_poly(lam_e4), MV_EM1_4))),
                mv_add(mv_mul(mv_poly(xt_tail_p), MV_TAU),
                       mv_add(mv_mul(mv_poly(xe_tail_p), MV_ETA),
                              mv_mul(mv_poly(xte_tail), mv_mul(MV_TAU, MV_ETA)))),
            ),
        ),
    )
    vec_tail = [MV_TAU, MV_ETA, MV_ONE]
    for ia in range(3):
        for jb in range(3):
            C_tail_total = mv_add(C_tail_total, mv_mul(mv_poly(Q_tail[ia][jb]), mv_mul(vec_tail[ia], vec_tail[jb])))
    require(mv_sub(rhs_tail_minus_r, C_tail_total) == {}, "8-variable tail polynomial identity failed!")

    # 4-corner Bernstein check:
    C0 = lam0 + lam1 + 3 * lam2 + 15 * lam3
    Cs = lam2 + 15 * lam3 + gvt / 3
    Cm = 8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve
    Cu = 6 * m00 + 24 * mu00
    qx = Poly([Fr(36), Fr(0), Fr(54)])
    qx2 = qx * qx
    qx3 = qx2 * qx
    P6x = Poly([Fr(0), Fr(32400), Fr(9720), Fr(14580)])
    s_mid = (s_lo + s_hi) / 2
    le3_pos = lam_e3 if lam_e3 > 0 else Fr(0)
    le3_neg = -lam_e3 if lam_e3 < 0 else Fr(0)

    for s_ep, sig_sec in ((s_lo, sig_lo), (s_hi, sig_hi)):
        sig_tan = Fr(3, 2) * r_anch * s_ep - Fr(1, 2) * (r_anch ** 3)
        ssq_sec = (s_lo + s_hi) * s_ep - s_lo * s_hi
        ssq_tan = 2 * s_mid * s_ep - s_mid * s_mid
        s52_sec = s_ep * sig_sec
        for theta in (0, 1):
            c_q1_pos = (1 - theta) * (WICK6_NEG_COEFF_V3 * lam3 + ETA3_COEFF_V3 * le3_neg) * ssq_tan
            c_q1_neg = ((1 - theta) * (NU2_T3_COEFF_V3 * lam_nu2 + ETA3_COEFF_V3 * le3_pos)
                        + (ETA4_M2_COEFF_V3 + theta * ETA4_T3_COEFF_V3) * lam_e4) * ssq_sec
            Nx = qx3 * Poly([B_bound - C0 - s_ep * Cs]) - Poly([s_ep * Cm, Fr(0), s_ep * Cu]) * qx2 + qx * Poly([c_q1_pos - c_q1_neg])
            r_q1 = P6x * Poly([lam3 * sig_sec]) + Poly([(lam_nu2 * (NU2_M32_COEFF_V3 + NU2_T3_COEFF_V3 * theta) + theta * ETA3_COEFF_V3 * le3_pos) * sig_sec
                                                        - theta * (WICK6_NEG_COEFF_V3 * lam3 + ETA3_COEFF_V3 * le3_neg) * sig_tan])
            Rx = r_q1 * qx + Poly([(1 - theta) * ETA4_T3_COEFF_V3 * lam_e4 * s52_sec])
            require(pos_on_segment(Nx, x_lo, Fr(1), stats), f"Nx Bern failed at {(s_ep, theta)}")
            require(pos_on_segment(Nx * Nx - Rx * Rx * qx, x_lo, Fr(1), stats), f"Nx^2-Rx^2 q Bern failed at {(s_ep, theta)}")
    return B_bound, stats


def _verify_pi_bounds_bern():
    def atan_b(x, n_pairs=35):
        lo = sum(Fr((-1) ** j) * (x ** (2 * j + 1)) / (2 * j + 1) for j in range(2 * n_pairs))
        hi = lo + (x ** (4 * n_pairs + 1)) / (4 * n_pairs + 1)
        require(lo < hi, "atan order")
        return lo, hi
    l5, h5 = atan_b(Fr(1, 5))
    l239, h239 = atan_b(Fr(1, 239))
    return 16 * l5 - 4 * h239, 16 * h5 - 4 * l239


def verify_certificate_dict_bernstein(cert, quiet=False):
    self_audit_ast()
    pi_lo, pi_hi = _verify_pi_bounds_bern()
    require(cert.get("kind") == "v3_cubic_phi1_collar_sos", "bad kind")
    rows = cert["rows"]
    s_start, s_end = Fr(cert["s_start"]), Fr(cert["s_end"])
    require(s_start <= Fr(1, 1475) and s_end >= Fr(1, 20), "collar range check")
    claim_real = Fr(cert["collar_claim_real"])
    claim_cplx = Fr(cert["collar_claim_complex"])
    require((claim_real ** 2) * pi_hi < 2, "collar_claim_real >= sqrt(2/pi)")
    require(4 * (claim_cplx ** 2) < pi_lo and (pi_hi ** 2) * (claim_real ** 2) < 8 * (claim_cplx ** 2),
            "collar_claim_complex check failed")
    require(Fr(rows[0]["s_lo"]) == s_start and Fr(rows[-1]["s_hi"]) == s_end, "endpoints")
    tot_leaves, max_d = 0, 0
    for idx, row in enumerate(rows):
        if idx > 0:
            require(Fr(row["s_lo"]) == Fr(rows[idx - 1]["s_hi"]), "slab contiguity")
        b_row, st = verify_v3_cubic_sos_row_bernstein(row)
        require(b_row <= claim_real, "row exceeds claim_real")
        tot_leaves += st["leaves"]
        if st["max_depth"] > max_d:
            max_d = st["max_depth"]
        if not quiet:
            print(f"  [Bernstein + 8-var Collar {idx + 1}/{len(rows)}] s in [{row['s_lo']}, {row['s_hi']}] -> OK ({st['leaves']} leaves, max_depth={st['max_depth']})")
    if not quiet:
        print(f"BERNSTEIN + 8-VAR SYMBOLIC VERIFICATION PASSED ({tot_leaves} total leaves, max_depth={max_d}).")
    return tot_leaves, max_d


def main():
    quiet = "--quiet" in sys.argv
    cert = json.loads(CERT_PATH.read_text(encoding="utf-8"))
    verify_certificate_dict_bernstein(cert, quiet=quiet)


if __name__ == "__main__":
    main()
