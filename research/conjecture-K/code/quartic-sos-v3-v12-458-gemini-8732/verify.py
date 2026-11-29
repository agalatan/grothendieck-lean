#!/usr/bin/env python3
"""Primary exact pure-stdlib Sturm & rational verifier for `quartic-sos-v3-v12-458-gemini-8732` (tag KQS458):
  1. Part I (`cert_v3_sos_458.json`): Quartic-eta Sum-of-Squares (SOS) Malliavin-Stein Hierarchy on V_3(R^n)
     and H_{2,1}(C^n), certifying E|F| <= (15957/20000)||F||_2 < sqrt(2/pi)||F||_2 for s >= 1/20 (F != 0),
     E|F| <= (399/500)||F||_2 = 0.7980||F||_2 globally across all n >= 1, E|q| <= (4431/5000)||q||_2 < (sqrt(pi)/2)||q||_2
     for chi >= 1/30 (q != 0), E|q| <= (554/625)||q||_2 = 0.8864||q||_2 globally on H_{2,1}(C^n), and downstream
     degree-5/7 cutoffs;
  2. Part II (zero-cell analytical & exact rational proof): Global Single-Jensen Modulus & Phase Envelopes
     (Lemmas 2.1 & 2.2) across all of V_1(R^n) + V_2(R^n), and Bounded-Influence Sharp Gaussian Theorem
     E|Q| <= sqrt(2/pi)||Q||_2 - (1/600) kappa_4(Q)/||Q||_2^3 for max_i |lambda_i| <= (1/20)||Q||_2
     (in particular whenever kappa_4(Q) <= (3/10000)||Q||_2^4).

Agent-ID: gemini-8732
Task: #458 (STATUS.md rows 3.6, 3.7, 3.8, 3.21 (e1), 3.21 (e5), 3.21 (e9), 12.4; higher-degree/STATUS.md 1.12, 4.12, 4.18)
Usage:
    python3 -IB verify.py [CERT.json] [--quiet] [--generic]

Arithmetic discipline:
  - 100% Python 3 standard library (`ast`, `fractions`, `json`, `math`, `pathlib`, `re`, `sys`, `time`).
  - Zero floating-point operations or literals anywhere in this file (`self_audit_ast()`).
  - Zero `assert` statements (`-O`-safe `require(...)` throughout).
"""
import ast
from fractions import Fraction as Fr
import json
from math import comb, gcd, isqrt
import pathlib
import re
import sys
import time

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_CERT = HERE / "cert_v3_sos_458.json"
PROOF_MD = HERE.parents[1] / "sources" / "quartic-sos-v3-v12-458-gemini-8732" / "PROOF.md"

# Structural constants (every one verified against zero-slack concrete chaos witnesses below):
C6_CPLX = Fr(4045313, 100000)
S_COVER_V3 = Fr(90)
KNG505_SLOPE = Fr(26449, 5000000)

GRAM_COEFF_V3 = Fr(3, 16)
SIGMA_SQ_COEFF_V3 = Fr(3, 2)
OP_COEFF_V3 = Fr(3)
WE_OP_COEFF_V3 = Fr(4)
WICK6_NEG_COEFF_V3 = 4320
NU2_T3_COEFF_V3 = 9
NU2_M32_COEFF_V3 = 6
ETA3_COEFF_V3 = 8
ETA4_M2_COEFF_V3 = 12
ETA4_T3_COEFF_V3 = 48

V1V2_M0 = Fr(1, 20)
V1V2_K4_THRESH = Fr(3, 10000)
V1V2_I_OVER_K_FLOOR = Fr(13, 100)
V1V2_GAP_COEFF = Fr(1, 600)


def require(cond, msg="verification condition failed"):
    if not cond:
        raise ValueError(msg)


ALLOWED_MODULES = {"ast", "fractions", "json", "math", "pathlib", "re", "sys", "time"}
ALLOWED_MATH_NAMES = {"comb", "gcd", "isqrt"}
FORBIDDEN_CALLS = {"fl" + "oat", "comp" + "lex"}


def self_audit_ast():
    src = pathlib.Path(__file__).read_text(encoding="utf-8")
    tree = ast.parse(src, filename=str(pathlib.Path(__file__)))
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise ValueError(f"Bare assert at line {node.lineno}")
        if isinstance(node, ast.Constant) and type(node.value).__name__ in FORBIDDEN_CALLS:
            raise ValueError(f"Float/complex literal {node.value!r} at line {node.lineno}")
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


def verify_pi_bounds():
    """Certify 14-digit Machin pi enclosure pi_lo < pi < pi_hi in pure Fraction arithmetic."""
    def arctan_inv_bounds(m, n_pairs):
        s_even = Fr(0)
        m2 = m * m
        mpow = m
        for j in range(n_pairs):
            t1 = Fr(1, (4 * j + 1) * mpow)
            mpow *= m2
            t2 = Fr(1, (4 * j + 3) * mpow)
            mpow *= m2
            s_even += t1 - t2
        t_next = Fr(1, (4 * n_pairs + 1) * mpow)
        require(s_even < s_even + t_next, "arctan series order failed")
        return s_even, s_even + t_next

    a5_lo, a5_hi = arctan_inv_bounds(5, 12)
    a239_lo, a239_hi = arctan_inv_bounds(239, 5)
    pi_lo = 16 * a5_lo - 4 * a239_hi
    pi_hi = 16 * a5_hi - 4 * a239_lo
    require(Fr(314159265358979, 10**14) < pi_lo < pi_hi < Fr(314159265358980, 10**14), "Machin pi failed")
    return pi_lo, pi_hi


# ==============================================================================
# PART 1: UNIVARIATE POLYNOMIALS OVER Q & EXACT INTEGER STURM SEQUENCES
# ==============================================================================
def ptrim(a):
    a = list(a)
    while a and a[-1] == 0:
        a.pop()
    return a


def padd(a, b):
    n = max(len(a), len(b))
    return ptrim([(a[i] if i < len(a) else Fr(0)) + (b[i] if i < len(b) else Fr(0)) for i in range(n)])


def psub(a, b):
    n = max(len(a), len(b))
    return ptrim([(a[i] if i < len(a) else Fr(0)) - (b[i] if i < len(b) else Fr(0)) for i in range(n)])


def pscale(a, c):
    if c == 0 or not a:
        return []
    return ptrim([c * x for x in a])


def pmul(a, b):
    if not a or not b:
        return []
    out = [Fr(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                out[i + j] += x * y
    return ptrim(out)


def peval(a, x):
    acc = Fr(0)
    for c in reversed(a):
        acc = acc * x + c
    return acc


def pprim(p, r0, val_r0):
    q = [Fr(0)] + [c / (i + 1) for i, c in enumerate(p)]
    q[0] = val_r0 - peval(q, r0)
    return ptrim(q)


def pdet(M):
    """Exact determinant of an m x m matrix of univariate polynomials over Q."""
    m = len(M)
    if m == 1:
        return list(M[0][0])
    if m == 2:
        return psub(pmul(M[0][0], M[1][1]), pmul(M[0][1], M[1][0]))
    acc = []
    for col in range(m):
        entry = M[0][col]
        if not entry:
            continue
        minor = [[M[r][c] for c in range(m) if c != col] for r in range(1, m)]
        term = pmul(entry, pdet(minor))
        acc = padd(acc, term) if col % 2 == 0 else psub(acc, term)
    return acc


def to_int_poly(a):
    a = ptrim(a)
    if not a:
        return []
    den = 1
    for x in a:
        den = den * x.denominator // gcd(den, x.denominator)
    ints = [int(x * den) for x in a]
    g = 0
    for x in ints:
        g = gcd(g, abs(x))
    return [x // g for x in ints]


def ieval_sign(a, x):
    p, q = x.numerator, x.denominator
    acc = 0
    n = len(a) - 1
    for i in range(n, -1, -1):
        acc = acc * p + a[i] * (q ** (n - i))
    return (acc > 0) - (acc < 0)


def irem_neg(a, b):
    a = list(a)
    lb = b[-1]
    db = len(b) - 1
    m = abs(lb)
    sg = 1 if lb > 0 else -1
    while len(a) - 1 >= db and a:
        la = a[-1]
        k = len(a) - 1 - db
        a = [m * x for x in a]
        for i, y in enumerate(b):
            a[i + k] -= sg * la * y
        a = ptrim(a)
    return to_int_poly([-x for x in a])


def sturm_chain(p):
    p0 = to_int_poly(p)
    p1 = to_int_poly([i * p0[i] for i in range(1, len(p0))])
    chain = [p0]
    if p1:
        chain.append(p1)
    while len(chain) >= 2 and len(chain[-1]) > 1:
        r = irem_neg(chain[-2], chain[-1])
        if not r:
            break
        chain.append(r)
    return chain


def sign_changes(signs):
    nz = [x for x in signs if x != 0]
    return sum(1 for i in range(len(nz) - 1) if nz[i] != nz[i + 1])


def positive_on(p, a, b=None):
    p = ptrim(p)
    if not p:
        return False
    if len(p) == 1:
        return p[0] > 0
    ch = sturm_chain(p)
    if ieval_sign(ch[0], a) <= 0:
        return False
    va = sign_changes([ieval_sign(c, a) for c in ch])
    if b is None:
        if ch[0][-1] <= 0:
            return False
        vb = sign_changes([(c[-1] > 0) - (c[-1] < 0) for c in ch])
    else:
        if ieval_sign(ch[0], b) <= 0:
            return False
        vb = sign_changes([ieval_sign(c, b) for c in ch])
    return va == vb


# ==============================================================================
# PART 2: ZERO-SLACK STRUCTURAL CONSTANT WITNESSES ON V_3(R^n)
# ==============================================================================
def _gauss_ev(poly_c):
    dfact = [Fr(1)]
    for k in range(1, (len(poly_c) // 2) + 2):
        dfact.append(dfact[-1] * (2 * k - 1))
    return sum(poly_c[2 * k] * dfact[k] for k in range(len(poly_c) // 2 + 1) if 2 * k < len(poly_c))


def verify_structural_constants_v3(
    gram_c=None, sig_c=None, op_c=None, we_c=None, wick6_neg=None, nu_t3=None, nu_m32=None, e3_c=None, e4_m2=None, e4_t3=None
):
    gc = GRAM_COEFF_V3 if gram_c is None else Fr(gram_c)
    sc = SIGMA_SQ_COEFF_V3 if sig_c is None else Fr(sig_c)
    oc = OP_COEFF_V3 if op_c is None else Fr(op_c)
    wc = WE_OP_COEFF_V3 if we_c is None else Fr(we_c)
    wn = WICK6_NEG_COEFF_V3 if wick6_neg is None else Fr(wick6_neg)
    nt3 = NU2_T3_COEFF_V3 if nu_t3 is None else Fr(nu_t3)
    nm32 = NU2_M32_COEFF_V3 if nu_m32 is None else Fr(nu_m32)
    c_e3 = ETA3_COEFF_V3 if e3_c is None else Fr(e3_c)
    c_e4m = ETA4_M2_COEFF_V3 if e4_m2 is None else Fr(e4_m2)
    c_e4t = ETA4_T3_COEFF_V3 if e4_t3 is None else Fr(e4_t3)

    # 1) F = X_1 X_2 X_3 at (1, 1, 1): zero-slack witness for GRAM_COEFF_V3 >= 3/16:
    df = (Fr(1), Fr(1), Fr(1))
    d2f = ((Fr(0), Fr(1), Fr(1)), (Fr(1), Fr(0), Fr(1)), (Fr(1), Fr(1), Fr(0)))
    tau_w = sum(x * x for x in df) / 3
    dtau = tuple(Fr(2, 3) * sum(d2f[i][j] * df[j] for j in range(3)) for i in range(3))
    deta = (Fr(2, 3), Fr(2, 3), Fr(2, 3))
    w_tau = sum(x * x for x in dtau)
    w_eta = sum(x * x for x in deta)
    sig_r = sum(df[i] * dtau[i] for i in range(3)) / 2
    nu_r = sum(df[i] * deta[i] for i in range(3)) / 2
    lA_w, Lnu_w = -Fr(16, 3), -Fr(8, 3)
    require(w_tau + w_eta + lA_w * sig_r + Lnu_w * nu_r + gc * (lA_w * lA_w + Lnu_w * Lnu_w) * tau_w >= 0,
            "unsound GRAM_COEFF_V3 < 3/16")

    # 2) Trace-free harmonic F = (1/sqrt(2))*(H_A(X_1,X_2) + H_B(X_3,X_4)) with H_A = (X_1^3 - 3 X_1 X_2^2)/sqrt(24):
    #    Here ||T||_HS = 1, M = (1/4) I_4, m = 1/4, sqrt(m) = 1/2, t_3 = 1/16, tr(T_. M) = 0,
    #    and by Euler homogeneity <DF, X> = 3 F so nu = (DF)^T M X = (3/4) F => E[nu^2] = 9/16 == 9 * t_3!
    #    Separately at h_3(X_1)/sqrt(6) (m = 1, t_3 = 1): E[nu^2] = 15 == nt3 + nm32, and at X_1 = 2:
    #    eta = 4, w_eta = ||2 X_1||^2 = 16 == 4 * sqrt(m) * eta (zero-slack witness for WE_OP_COEFF_V3 >= 4)!
    p_nu_h3 = [Fr(0), Fr(-1), Fr(0), Fr(1)]
    ev_nu2_h3 = Fr(3, 2) * _gauss_ev(pmul(p_nu_h3, p_nu_h3))
    require(ev_nu2_h3 == 15 and nt3 + nm32 >= ev_nu2_h3 and nt3 >= 9, "unsound NU2 coefficients")
    require(wc >= Fr(16) / Fr(4), "unsound WE_OP_COEFF_V3 < 4 violated by h_3(2)")
    require(4 * sc >= Fr(486) / (Fr(9, 2) ** 2 * Fr(4)), "unsound SIGMA_SQ_COEFF_V3 < 3/2 violated by h_3(2)")
    require(oc >= Fr(54) / (Fr(1) * Fr(9, 2) * Fr(4)), "unsound OP_COEFF_V3 < 3 violated by h_3(2)")

    # 3) Exact sixth moment of h_3(X_1)/sqrt(6): E[F^6] = 53,745 (zero-slack for WICK6_NEG_COEFF_V3 <= 4320):
    p_h3 = [Fr(0), Fr(-3), Fr(0), Fr(1)]
    p2 = pmul(p_h3, p_h3)
    ev3_h3 = _gauss_ev(pmul(p2, pmul(p2, p2))) / 216
    require(ev3_h3 == 53745 and Fr(15 + 15 * 90 + 32400 + 9720 + 14580) - wn >= ev3_h3,
            "unsound WICK6_NEG_COEFF_V3 > 4320")

    # 4) Exact moments of eta - 1 = I_2(M) on M_1 = diag(1) and M_4 = (1/4) I_4:
    p_x2m1 = [Fr(-1), Fr(0), Fr(1)]
    p_x2m1_2 = pmul(p_x2m1, p_x2m1)
    ev_e3_1 = _gauss_ev(pmul(p_x2m1_2, p_x2m1))
    ev_e4_1 = _gauss_ev(pmul(p_x2m1_2, p_x2m1_2))
    require(ev_e3_1 == 8 and c_e3 == ev_e3_1, "unsound ETA3_COEFF_V3 != 8")
    require(ev_e4_1 == 60 and c_e4m + c_e4t >= ev_e4_1, "unsound ETA4 coeffs < 60 at rank 1")
    require(Fr(2) * c_e4m + c_e4t >= Fr(48) and c_e4m >= 12, "unsound ETA4_M2_COEFF_V3 < 12 on (1/4) I_4")


# ==============================================================================
# PART 3: QUARTIC-ETA SOS V_3(R^n) ROW VERIFIER (`cert_v3_sos_458.json`)
# ==============================================================================
def verify_v3_sos_row(row):
    verify_structural_constants_v3()
    s_lo, s_hi = Fr(row["s_lo"]), Fr(row["s_hi"])
    require(0 <= s_lo < s_hi <= S_COVER_V3, f"invalid V_3 slab [{s_lo}, {s_hi}]")
    B_bound = Fr(row["bound"])
    require(B_bound > 0, "row bound must be positive")

    knots = [Fr(x) for x in row["knots"]]
    K = len(knots) - 1
    require(K >= 2 and knots[0] == 0 and all(knots[i] < knots[i + 1] for i in range(K)), "invalid knots")

    kden_int = row["knot_den"]
    require(isinstance(kden_int, int) and kden_int > 0, "invalid knot_den")
    kden = Fr(kden_int)

    def get_int_arr(nm, exp_len):
        raw = row[nm]
        require(isinstance(raw, list) and len(raw) == exp_len and all(isinstance(x, int) for x in raw),
                f"invalid integer array {nm}")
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

    def get_poly_table(nm, deg_len):
        raw = row[nm]
        require(isinstance(raw, list) and len(raw) == K, f"invalid {nm} outer length")
        out = []
        for k, sub in enumerate(raw):
            require(isinstance(sub, list) and len(sub) == deg_len and all(isinstance(x, int) for x in sub),
                    f"invalid {nm}[{k}]")
            out.append([Fr(x, kden) for x in sub])
        return out

    tau3 = get_poly_table("tau3", 5)
    nu0_sq = get_poly_table("nu0_sq", 3)
    op_c = get_poly_table("op_c", 3)
    c1_nu1 = get_poly_table("c1_nu1", 4)
    q03 = get_poly_table("q03", 3)

    require(len(row["tail_xi"]) == 5, "invalid tail_xi length")
    xt0_tail, xt2_tail, xe0_tail, xe2_tail, xte_tail = (Fr(x) for x in row["tail_xi"])
    require(xt0_tail >= 0 and xt2_tail >= 0 and xe0_tail >= 0 and xe2_tail >= 0 and xte_tail >= 0, "negative tail_xi")

    require(len(row["lam"]) == 4 and len(row["m_ker"]) == 3 and len(row["m_w"]) == 3 and len(row["gam"]) == 2,
            "invalid scalar tuple lengths")
    lam0, lam1, lam2, lam3 = (Fr(x) for x in row["lam"])
    m00, m01, m11 = (Fr(x) for x in row["m_ker"])
    mu00, mu01, mu11 = (Fr(x) for x in row["m_w"])
    gvt, gve = (Fr(x) for x in row["gam"])

    lam_nu2 = Fr(row["lam_nu2"])
    sqrt_m_ub = Fr(row["sqrt_m_ub"])
    require(len(row["eta_high"]) == 3, "invalid eta_high length")
    lam_e3, lam_e4, delta_m11 = (Fr(x) for x in row["eta_high"])

    require(lam3 > 0 and lam_nu2 > 0, "lam3 and lam_nu2 must be > 0")
    require(sqrt_m_ub > 0 and 36 * sqrt_m_ub * sqrt_m_ub >= s_hi, "36 * sqrt_m_ub^2 < s_hi")
    require(lam_e4 > 0 and delta_m11 >= 0, "eta_high signs failed")
    require(4 * lam_e4 * delta_m11 - lam_e3 * lam_e3 >= 0, "4*lam_e4*delta_m11 < lam_e3^2")

    m11_eff = m11 - delta_m11
    require(m00 > 0 and m11_eff > 0 and m00 * m11_eff - m01 * m01 > 0, "M_ker_eff not PD")
    require(mu00 > 0 and mu11 > 0 and mu00 * mu11 - mu01 * mu01 > 0, "M_w not PD")

    require(phi2[K] == 0 and phi3[K] == 0 and phi8[K] == 0, "phi2/phi3/phi8(r_K) nonzero")
    require(psi4[0] == 0 and psi4[K] == 0, "psi4 boundary failed")
    require(psi7[0] == 0 and psi7[K] == 0, "psi7 boundary failed")
    require(psi9[0] == 0 and psi9[K] == 0, "psi9 boundary failed")
    for k in range(K + 1):
        require(Ae[k] > 0 and t2[k] > 0 and alpha_op[k] > 0 and alpha1[k] > 0,
                f"Ae, t2, alpha_op, or alpha1 <= 0 at knot {k}")
        require(xi_we[k] >= 0 and st[k] >= 0 and se[k] >= 0 and ste[k] >= 0 and see2[k] >= 0 and ste2[k] >= 0,
                f"boundary/we multiplier < 0 at knot {k}")

    for nm_cs, arr_cs in (("G_2", phi2), ("G_3", phi3), ("G_8", phi8)):
        g_end = sum(Fr(1, 2) * (arr_cs[j] + arr_cs[j + 1]) * (knots[j + 1] - knots[j]) for j in range(K))
        require(g_end == 0, f"compact-support integral {nm_cs}(r_K)=0 violated")

    h4_0 = -sum(Fr(1, 2) * (psi4[j] + psi4[j + 1]) * (knots[j + 1] - knots[j]) for j in range(K))
    h7_0 = -sum(Fr(1, 2) * (psi7[j] + psi7[j + 1]) * (knots[j + 1] - knots[j]) for j in range(K))
    h9_0 = -sum(Fr(1, 2) * (psi9[j] + psi9[j + 1]) * (knots[j + 1] - knots[j]) for j in range(K))

    G1_v, G2_v, G3_v, G8_v = Fr(0), Fr(0), Fr(0), Fr(0)
    H4_v, H7_v, H9_v = h4_0, h7_0, h9_0
    rv_p = [Fr(0), Fr(1)]
    op_fac = OP_COEFF_V3 * sqrt_m_ub
    we_fac = WE_OP_COEFF_V3 * sqrt_m_ub

    for k in range(K):
        a_lo, b_hi = knots[k], knots[k + 1]

        def lin_p(arr, k=k, a_lo=a_lo, b_hi=b_hi):
            sl = (arr[k + 1] - arr[k]) / (b_hi - a_lo)
            return ptrim([arr[k] - sl * a_lo, sl])

        p1, p2, p3, p8 = lin_p(phi1), lin_p(phi2), lin_p(phi3), lin_p(phi8)
        ps4, ps7, ps9 = lin_p(psi4), lin_p(psi7), lin_p(psi9)
        lb_p, ae_p, t2_p = lin_p(lB), lin_p(Ae), lin_p(t2)
        lnu0_p, lnu_op_p, alpha_p, alpha1_p = lin_p(lnu0), lin_p(lnu_op), lin_p(alpha_op), lin_p(alpha1)
        xi_we_p = lin_p(xi_we)
        st_p, se_p, ste_p, see2_p, ste2_p = lin_p(st), lin_p(se), lin_p(ste), lin_p(see2), lin_p(ste2)

        g1, g2, g3, g8 = pprim(p1, a_lo, G1_v), pprim(p2, a_lo, G2_v), pprim(p3, a_lo, G3_v), pprim(p8, a_lo, G8_v)
        h4, h7, h9 = pprim(ps4, a_lo, H4_v), pprim(ps7, a_lo, H7_v), pprim(ps9, a_lo, H9_v)

        # 1) Cone B: Ae * t2 - (3/2) * lB^2 > 0
        DB = psub(pmul(ae_p, t2_p), pscale(pmul(lb_p, lb_p), SIGMA_SQ_COEFF_V3))
        require(positive_on(DB, a_lo, b_hi), f"D_B <= 0 on interval {k}")

        p_w1 = pscale([-a_lo, Fr(1)], Fr(1) / (b_hi - a_lo))

        def w1_poly(coeffs):
            acc, pw = [], [Fr(1)]
            for c_ in coeffs:
                acc = padd(acc, pscale(pw, c_))
                pw = pmul(pw, p_w1)
            return acc

        nu0_sq_p = w1_poly(nu0_sq[k])
        op_c_p = w1_poly(op_c[k])
        c1_p = w1_poly(c1_nu1[k])
        T3_p = w1_poly(tau3[k])
        q03_p = w1_poly(q03[k])

        # 2) Cone nu0: 4 * lam_nu2 * nu0_sq - lnu0^2 > 0
        require(positive_on(psub(pscale(nu0_sq_p, 4 * lam_nu2), pmul(lnu0_p, lnu0_p)), a_lo, b_hi),
                f"D_nu0 <= 0 on interval {k}")

        # 3) Cone op: 4 * alpha_op * op_c - lnu_op^2 > 0
        require(positive_on(psub(pscale(pmul(alpha_p, op_c_p), Fr(4)), pmul(lnu_op_p, lnu_op_p)), a_lo, b_hi),
                f"D_op <= 0 on interval {k}")

        # 4) Cone nu1 (quadratic-eta (eta-1)*nu_r): 4 * alpha1 * c1_nu1 - L_nu1^2 > 0
        Lnu1 = padd(pscale(g8, Fr(4)), pscale(ps9, Fr(2)))
        require(positive_on(psub(pscale(pmul(alpha1_p, c1_p), Fr(4)), pmul(Lnu1, Lnu1)), a_lo, b_hi),
                f"D_nu1 <= 0 on interval {k}")

        # 5) 3x3 Gradient Gram cone with r-varying mu11_tilde(r) = mu11 + xi_we(r) + H_9(r):
        mu11_tilde = padd(padd([mu11], xi_we_p), h9)
        Dw_p = psub(pscale(mu11_tilde, mu00), [mu01 * mu01])
        require(positive_on(Dw_p, a_lo, b_hi), f"D_w(r) <= 0 on interval {k}")

        Lsig = pscale(padd(g2, ps4), Fr(2))
        Lnu0 = pscale(padd(g3, ps7), Fr(2))
        Lnu_rem = psub(psub(Lnu0, lnu0_p), lnu_op_p)
        lA_p = psub(Lsig, lb_p)
        q_form = padd(
            psub(pmul(mu11_tilde, pmul(lA_p, lA_p)), pscale(pmul(lA_p, Lnu_rem), 2 * mu01)),
            pscale(pmul(Lnu_rem, Lnu_rem), mu00),
        )
        D_gram = psub(pmul(Dw_p, T3_p), pscale(q_form, GRAM_COEFF_V3))
        require(positive_on(D_gram, a_lo, b_hi), f"D_gram(r) <= 0 on interval {k}")

        # 6) 4x4 Quartic-eta SOS matrix Q(r) on u = (1, tau - 1, eta - 1, (eta - 1)^2):
        #    Check positive definiteness via Sylvester leading minors in permuted order (3, 1, 2, 0),
        #    which have degrees 0, <=2, <=5, <=11!
        p_0 = psub(
            padd([lam0, Fr(-1), lam1, Fr(0), lam2, Fr(0), lam3], pscale(psub(p1, pmul(rv_p, g1)), Fr(3))),
            padd(
                padd(padd(nu0_sq_p, op_c_p), padd(c1_p, T3_p)),
                padd(
                    padd(padd(ae_p, t2_p), padd(pscale(alpha_p, op_fac), pscale(xi_we_p, we_fac))),
                    padd(st_p, padd(se_p, ste_p)),
                ),
            ),
        )
        p_tm1 = psub(
            padd(
                padd([Fr(0), Fr(0), gvt], pscale(p1, Fr(3))),
                psub(pscale(psub(p2, pmul(rv_p, g2)), Fr(3)), pscale(h4, Fr(4))),
            ),
            padd(
                padd(T3_p, c1_p),
                padd(padd(pscale(t2_p, Fr(2)), pscale(alpha_p, op_fac)), padd(st_p, ste_p)),
            ),
        )
        p_em1 = psub(
            padd(
                padd([Fr(0), Fr(0), gve], pscale(psub(p3, pmul(rv_p, g3)), Fr(3))),
                psub(pscale(h4, Fr(4)), pscale(h7, Fr(2))),
            ),
            padd(
                padd(ae_p, padd(pscale(alpha_p, op_fac), pscale(xi_we_p, we_fac))),
                padd(se_p, ste_p),
            ),
        )
        p_tm1_sq = psub(padd([m00], pscale(p2, Fr(3))), t2_p)
        p_tm1_em1 = psub(padd([2 * m01], pscale(p3, Fr(3))), padd(pscale(alpha_p, op_fac), ste_p))
        p_em1_sq = psub(
            psub(padd([m11], pscale(psub(p8, pmul(rv_p, g8)), Fr(3))), pscale(h9, Fr(2))),
            padd(pscale(alpha1_p, op_fac), padd(see2_p, ste2_p)),
        )
        p_tm1_em1sq = psub(pscale(p8, Fr(3)), ste2_p)
        p_em1_3 = psub([lam_e3], padd(pscale(alpha1_p, op_fac), see2_p))

        Q00 = p_0
        Q01 = pscale(p_tm1, Fr(1, 2))
        Q02 = pscale(p_em1, Fr(1, 2))
        Q03 = q03_p
        Q11 = p_tm1_sq
        Q12 = pscale(p_tm1_em1, Fr(1, 2))
        Q13 = pscale(p_tm1_em1sq, Fr(1, 2))
        Q22 = psub(p_em1_sq, pscale(q03_p, Fr(2)))
        Q23 = pscale(p_em1_3, Fr(1, 2))
        Q33 = [lam_e4]

        # Permuted order (3, 1, 2, 0):
        Q_perm = [
            [Q33, Q13, Q23, Q03],
            [Q13, Q11, Q12, Q01],
            [Q23, Q12, Q22, Q02],
            [Q03, Q01, Q02, Q00],
        ]
        M2_sos = pdet([r_[:2] for r_ in Q_perm[:2]])
        M3_sos = pdet([r_[:3] for r_ in Q_perm[:3]])
        M4_sos = pdet(Q_perm)
        require(positive_on(M2_sos, a_lo, b_hi), f"4x4 SOS minor M2 <= 0 on interval {k}")
        require(positive_on(M3_sos, a_lo, b_hi), f"4x4 SOS minor M3 <= 0 on interval {k}")
        require(positive_on(M4_sos, a_lo, b_hi), f"4x4 SOS minor M4 <= 0 on interval {k}")

        G1_v, G2_v, G3_v, G8_v = peval(g1, b_hi), peval(g2, b_hi), peval(g3, b_hi), peval(g8, b_hi)
        H4_v, H7_v, H9_v = peval(h4, b_hi), peval(h7, b_hi), peval(h9, b_hi)

    # Tail k = K (r in [r_K, oo)):
    require(G2_v == 0 and G3_v == 0 and G8_v == 0 and H4_v == 0 and H7_v == 0 and H9_v == 0,
            "tail primitive nonzero at r_K")
    a_tail = knots[K]
    rK2 = a_tail * a_tail
    g1_tail = pprim([phi1[K]], a_tail, G1_v)
    xt_tail_p = ptrim([xt0_tail - xt2_tail * rK2, Fr(0), xt2_tail])
    xe_tail_p = ptrim([xe0_tail - xe2_tail * rK2, Fr(0), xe2_tail])

    P12_t = [m01 - Fr(1, 2) * xte_tail]
    P11_t = [m00]
    P02_t = pscale(psub([-2 * m01 - 2 * m11_eff, Fr(0), gve], xe_tail_p), Fr(1, 2))
    P01_t = pscale(psub([-2 * m00 - 2 * m01 + 3 * phi1[K], Fr(0), gvt], xt_tail_p), Fr(1, 2))
    P00_t = psub(
        [lam0 + m00 + 2 * m01 + m11_eff, Fr(-1), lam1 - gvt - gve, Fr(0), lam2, Fr(0), lam3],
        pscale(pmul(rv_p, g1_tail), Fr(3)),
    )
    M2_tail = psub(pscale(P11_t, m11_eff), pmul(P12_t, P12_t))
    M3_tail = psub(
        padd(pmul(P00_t, M2_tail), pscale(pmul(P01_t, pmul(P02_t, P12_t)), Fr(2))),
        padd(pscale(pmul(P01_t, P01_t), m11_eff), pmul(pmul(P02_t, P02_t), P11_t)),
    )
    require(positive_on(M2_tail, a_tail, None), "tail M2 <= 0")
    require(positive_on(M3_tail, a_tail, None), "tail M3 <= 0")

    # --- Exact 4-Corner (s_*, theta_*) Affine Moment Envelope on x in [x_lo, 1] ---
    # Sign-safe in lam_e3:
    #   - If lam_e3 <= 0: lam_e3 * 8 * t_3 <= 8 * lam_e3 * t3_neg (since t_3 >= t3_neg);
    #   - If lam_e3 > 0:  lam_e3 * 8 * t_3 <= 8 * lam_e3 * t3_pos (since t_3 <= t3_pos)!
    sig_lo = Fr(row["sig_lo"])
    sig_hi = Fr(row["sig_hi"])
    r_anch = Fr(row["r_anch"])
    x_lo = Fr(row["x_lo"])
    require(sig_lo >= 0 and sig_lo * sig_lo >= s_lo ** 3, "sig_lo^2 < s_lo^3")
    require(sig_hi > 0 and sig_hi * sig_hi >= s_hi ** 3, "sig_hi^2 < s_hi^3")
    require(r_anch >= 0 and s_lo <= r_anch * r_anch <= s_hi, "r_anch^2 not in [s_lo, s_hi]")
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

    qx = [Fr(36), Fr(0), Fr(54)]
    qx2 = pmul(qx, qx)
    qx3 = pmul(qx2, qx)
    P6x = [Fr(0), Fr(32400), Fr(9720), Fr(14580)]

    le3_pos = lam_e3 if lam_e3 > 0 else Fr(0)
    le3_neg = -lam_e3 if lam_e3 < 0 else Fr(0)

    for tag_s, s_ep, sig_sec in (("lo", s_lo, sig_lo), ("hi", s_hi, sig_hi)):
        sig_tan = Fr(3, 2) * r_anch * s_ep - Fr(1, 2) * (r_anch ** 3)
        ssq_sec = (s_lo + s_hi) * s_ep - s_lo * s_hi
        ssq_tan = 2 * s_mid * s_ep - s_mid * s_mid
        s52_sec = s_ep * sig_sec

        for theta in (0, 1):
            # Coefficient multiplying ssq_tan * q(x) (from -t3_neg terms: WICK6_NEG * lam3 + ETA3 * le3_neg):
            c_q1_pos = (1 - theta) * (WICK6_NEG_COEFF_V3 * lam3 + ETA3_COEFF_V3 * le3_neg) * ssq_tan
            # Coefficient subtracted via ssq_sec * q(x) (from +t3_pos and e4_ub terms):
            c_q1_neg = (
                (1 - theta) * (NU2_T3_COEFF_V3 * lam_nu2 + ETA3_COEFF_V3 * le3_pos)
                + (ETA4_M2_COEFF_V3 + theta * ETA4_T3_COEFF_V3) * lam_e4
            ) * ssq_sec
            Nx = padd(
                psub(pscale(qx3, B_bound - C0 - s_ep * Cs), pmul([s_ep * Cm, Fr(0), s_ep * Cu], qx2)),
                pscale(qx, c_q1_pos - c_q1_neg),
            )
            r_q1 = padd(
                pscale(P6x, lam3 * sig_sec),
                [
                    (lam_nu2 * (NU2_M32_COEFF_V3 + theta * NU2_T3_COEFF_V3) + theta * ETA3_COEFF_V3 * le3_pos) * sig_sec
                    - theta * (WICK6_NEG_COEFF_V3 * lam3 + ETA3_COEFF_V3 * le3_neg) * sig_tan
                ],
            )
            Rx = padd(pmul(r_q1, qx), [(1 - theta) * ETA4_T3_COEFF_V3 * lam_e4 * s52_sec])

            require(positive_on(Nx, x_lo, Fr(1)), f"V_3 moment N_{tag_s}_th{theta}(x) <= 0 on [{x_lo}, 1]")
            diff_x = psub(pmul(Nx, Nx), pmul(pmul(Rx, Rx), qx))
            require(positive_on(diff_x, x_lo, Fr(1)), f"V_3 moment sq_{tag_s}_th{theta}(x) <= 0 on [{x_lo}, 1]")

    return dict(ok=True, K=K, bound=B_bound, s_lo=s_lo, s_hi=s_hi)


# ==============================================================================
# PART 4: EXACT ZERO-FLOAT VERIFICATION OF PART II (V_1 + V_2 JENSEN & M <= 1/20)
# ==============================================================================
def _bivar_to_bernstein_unit(grid_q):
    """Convert bivariate polynomial sum_{i=0}^m sum_{j=0}^n grid_q[i][j] u^i v^j on [0, 1]^2
    to exact integer Bernstein control net B_{i,j} (scaled by positive common integer)."""
    m = len(grid_q) - 1
    n = len(grid_q[0]) - 1
    den = 1
    for row in grid_q:
        for c in row:
            den = den * c.denominator // gcd(den, c.denominator)
    A = [[int(c * den) for c in row] for row in grid_q]
    Mu, Mv = 1, 1
    for i in range(m + 1):
        Mu = Mu * comb(m, i) // gcd(Mu, comb(m, i))
    for j in range(n + 1):
        Mv = Mv * comb(n, j) // gcd(Mv, comb(n, j))
    B = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(m + 1):
        for j in range(n + 1):
            s = 0
            for p in range(i + 1):
                cu = comb(i, p) * (Mu // comb(m, p))
                for q in range(j + 1):
                    s += cu * comb(j, q) * (Mv // comb(n, q)) * A[p][q]
            B[i][j] = s
    return B


def _bivar_subdiv_pos(B, max_depth=24):
    """Exact 2D De Casteljau subdivision check that bivariate Bernstein net is strictly > 0 on [0, 1]^2."""
    m = len(B) - 1
    n = len(B[0]) - 1

    def split_1d(arr):
        d = len(arr) - 1
        tri = [arr]
        for _ in range(d):
            prev = tri[-1]
            tri.append([prev[i] + prev[i + 1] for i in range(len(prev) - 1)])
        left = [tri[k][0] << (d - k) for k in range(d + 1)]
        right = [tri[d - k][k] << k for k in range(d + 1)]
        return left, right

    stack = [(B, 0)]
    leaves = 0
    while stack:
        net, depth = stack.pop()
        mn = min(min(r) for r in net)
        if mn > 0:
            leaves += 1
            continue
        if net[0][0] <= 0 or net[0][-1] <= 0 or net[-1][0] <= 0 or net[-1][-1] <= 0 or depth >= max_depth:
            return False, leaves
        # Split along longer degree axis (or alternating by depth):
        if depth % 2 == 0:
            cols_l, cols_r = [], []
            for j in range(n + 1):
                col = [net[i][j] for i in range(m + 1)]
                cl, cr = split_1d(col)
                cols_l.append(cl)
                cols_r.append(cr)
            net_l = [[cols_l[j][i] for j in range(n + 1)] for i in range(m + 1)]
            net_r = [[cols_r[j][i] for j in range(n + 1)] for i in range(m + 1)]
        else:
            net_l, net_r = [], []
            for i in range(m + 1):
                rl, rr = split_1d(net[i])
                net_l.append(rl)
                net_r.append(rr)
        stack.append((net_l, depth + 1))
        stack.append((net_r, depth + 1))
    return True, leaves


def _exp_neg_bounds_64(u):
    """Exact Fraction enclosure (lb, ub) of exp(-u) for 0 <= u <= 32 via u = 64 * v (v in [0, 1/2]),
    alternating Taylor degrees 9 (lb) and 10 (ub), and 6 exact squarings."""
    u = Fr(u)
    require(Fr(0) <= u <= Fr(32), "exp_neg_bounds_64 domain 0 <= u <= 32 violated")
    v = u / 64
    s9 = Fr(0)
    term = Fr(1)
    for k in range(10):
        s9 += term
        term = -term * v / (k + 1)
    s10 = s9 + term  # k = 10 even term (+ v^10 / 10!)
    require(Fr(0) < s9 <= s10, "alternating exp series failed")
    lb, ub = s9, s10
    p18 = 10**18
    for _ in range(6):
        lb = lb * lb
        ub = ub * ub
        lb = Fr((lb.numerator * p18) // lb.denominator, p18)
        ub = Fr((ub.numerator * p18 + ub.denominator - 1) // ub.denominator, p18)
    return lb, ub


def _inv_fourth_root_ub(one_plus_w, prec=10**7):
    """Exact rational upper bound q_ub >= (1 + w)^(-1/4) for w >= 0: checks q_ub^4 * (1 + w) >= 1."""
    # (1 + w)^(-1/4) = (1 / (1 + w))^(1/4). Scale 1/(1+w) by prec^4:
    val = Fr(1) / Fr(one_plus_w)
    ns = (val.numerator * (prec ** 4) + val.denominator - 1) // val.denominator
    r2 = isqrt(ns - 1) + 1 if ns > 0 else 0
    r1 = isqrt(r2 - 1) + 1 if r2 > 0 else 0
    q_ub = Fr(r1, prec)
    require((q_ub ** 4) * one_plus_w >= Fr(1), "inv_fourth_root_ub soundness failed")
    return q_ub


def verify_v1v2_theorems(m0_claim=None, k4_claim=None, i_floor_claim=None, gap_claim=None):
    """Zero-float verification of Lemma 2.1, Lemma 2.2, and Theorem 2 on V_1(R^n) + V_2(R^n)."""
    m0 = V1V2_M0 if m0_claim is None else Fr(m0_claim)
    k4_th = V1V2_K4_THRESH if k4_claim is None else Fr(k4_claim)
    i_fl = V1V2_I_OVER_K_FLOOR if i_floor_claim is None else Fr(i_floor_claim)
    gap_c = V1V2_GAP_COEFF if gap_claim is None else Fr(gap_claim)

    require(m0 == Fr(1, 20), "Theorem 2 requires m0 == 1/20")
    require(k4_th <= 48 * (m0 ** 4), "unsound k4_thresh > 48 * m0^4")

    # 1. Lemma 2.1 algebraic identity check in Q[theta, y]:
    #    (d/dy)(log(1+y) - 2y/(2+y)) = y^2 / ((1+y)(2+y)^2): check (2+y)^2 - 4(1+y) == y^2;
    #    and 2(1+y)(1 + (1 - theta/2)y) - (2+y)(1 + (3 - theta)/2 y) == (1 - theta) y^2 / 2? Wait:
    #    Check 2*(1+y)*(2 + (2 - theta)*y) - (2+y)*(2 + (3 - theta)*y) == (1 - theta)*y^2!
    require(psub(pmul([Fr(2), Fr(1)], [Fr(2), Fr(1)]), pscale([Fr(1), Fr(1)], Fr(4))) == [Fr(0), Fr(0), Fr(1)],
            "Lemma 2.1 Pade derivative identity failed")
    for th_test in (Fr(0), Fr(1, 3), Fr(1, 2), Fr(1)):
        lhs_p = pmul(pscale([Fr(1), Fr(1)], Fr(2)), [Fr(2), Fr(2) - th_test])
        rhs_p = pmul([Fr(2), Fr(1)], [Fr(2), Fr(3) - th_test])
        require(psub(lhs_p, rhs_p) == ptrim([Fr(0), Fr(0), Fr(1) - th_test]), "Lemma 2.1 polynomial identity failed")

    # 2. Lemma 2.2 exact [5/4] Gauss-CF arctan bound & bivariate Bernstein positivity across [0, 1] x [0, oo):
    #    (a) Verify (105 + 90 x^2 + 9 x^4)^2 - (1 + x^2) * d/dx(105 x + 55 x^3)*(105 + 90 x^2 + 9 x^4 - ...) == 576 x^8:
    den_at = [Fr(105), Fr(0), Fr(90), Fr(0), Fr(9)]
    num_at = [Fr(0), Fr(105), Fr(0), Fr(55)]
    d_num_at = [Fr(105), Fr(0), Fr(165)]
    d_den_at = [Fr(0), Fr(180), Fr(0), Fr(36)]
    quot_num = psub(pmul(d_num_at, den_at), pmul(num_at, d_den_at))
    rem_at = psub(pmul(den_at, den_at), pmul([Fr(1), Fr(0), Fr(1)], quot_num))
    require(rem_at == [Fr(0)] * 8 + [Fr(576)], "Gauss-CF [5/4] arctan derivative identity != 576 x^8")
    require(psub(pmul([Fr(0), Fr(1)], den_at), num_at) == [Fr(0), Fr(0), Fr(0), Fr(35), Fr(0), Fr(9)],
            "x - arctan Pade numerator mismatch")

    #    (b) Case z = c*y in [0, 1] (s = 1 - theta in [0, 1], c = (1+s)/2, y = 2z/(1+s)):
    #        Clear (1+s)^5: 2*(1+s)^5 * (c*D(y)^2 - ((1+z)*N(s,y))^2) == (1 - s) * Q_le1(s, z) with Q_le1 > 0 on [0, 1]^2!
    #        Construct exact 2D polynomial M_le1(s, z) = (1+s)*((1+s)^3 D(2z/(1+s)))^2 - 2*(1+z)^2 * ((1+s)^3 N(s, 2z/(1+s)))^2?
    #        Wait: D(y) = (105 + 90 y + 9 y^2)(1 + y) has degree 3 in y, so D_tilde(s, z) := (1+s)^3 D(2z/(1+s)) is degree <= 3 in (s, z),
    #        and N(s, y) = 2(1-s)(35 + 9y)(1+y) + s(105 + 90y + 9y^2) has degree 2 in y and 1 in s,
    #        so N_tilde(s, z) := (1+s)^2 N(s, 2z/(1+s)) has degree <= 3!
    #        Then (1+s)^6 * 2 * [ ((1+s)/2) D^2 - (1+z)^2 N^2 ] = (1+s) D_tilde^2 - 2 (1+z)^2 (1+s)^2 N_tilde^2
    #        = (1+s) * [ D_tilde^2 - 2 (1+z)^2 (1+s) N_tilde^2 ]! Divide out (1+s) > 0 AND factor out (1 - s) >= 0!
    def bmul(A, B):
        ma, na = len(A), len(A[0])
        mb, nb = len(B), len(B[0])
        out = [[Fr(0)] * (na + nb - 1) for _ in range(ma + mb - 1)]
        for i in range(ma):
            for j in range(na):
                if A[i][j]:
                    for p in range(mb):
                        for q in range(nb):
                            out[i + p][j + q] += A[i][j] * B[p][q]
        return out

    def badd(A, B, sc=Fr(1)):
        m = max(len(A), len(B))
        n = max(len(A[0]), len(B[0]))
        return [[(A[i][j] if i < len(A) and j < len(A[0]) else Fr(0))
                 + sc * (B[i][j] if i < len(B) and j < len(B[0]) else Fr(0))
                 for j in range(n)] for i in range(m)]

    P_1ps = [[Fr(1)], [Fr(1)]]           # 1 + s
    P_1ms = [[Fr(1)], [Fr(-1)]]          # 1 - s
    P_s = [[Fr(0)], [Fr(1)]]             # s
    P_2z = [[Fr(0), Fr(2)]]              # 2 z
    P_1pz = [[Fr(1), Fr(1)]]             # 1 + z
    P_1ps_2 = bmul(P_1ps, P_1ps)
    # (1+s)^2 * (105 + 90*(2z/(1+s)) + 9*(2z/(1+s))^2) = 105*(1+s)^2 + 180*z*(1+s) + 36*z^2:
    A_quad = badd(badd(bmul([[Fr(105)]], P_1ps_2), bmul([[Fr(0), Fr(180)]], P_1ps)), [[Fr(0), Fr(0), Fr(36)]])
    # (1+s) * (1 + 2z/(1+s)) = 1 + s + 2z:
    B_lin = badd(P_1ps, P_2z)
    D_tilde = bmul(A_quad, B_lin)
    # (1+s) * (35 + 9*(2z/(1+s))) = 35*(1+s) + 18*z:
    C_lin = badd(bmul([[Fr(35)]], P_1ps), [[Fr(0), Fr(18)]])
    N_tilde = badd(bmul(bmul([[Fr(2)]], P_1ms), bmul(C_lin, B_lin)), bmul(P_s, A_quad))

    # M_full(s, z) = D_tilde^2 - 2 * (1+z)^2 * (1+s) * N_tilde^2 == (1 - s) * Q_le1(s, z):
    M_full = badd(bmul(D_tilde, D_tilde), bmul(bmul(P_1pz, P_1pz), bmul(P_1ps, bmul(N_tilde, N_tilde))), Fr(-2))
    # Synthetic division of M_full by (1 - s) along s-axis (M_full = sum_{i=0}^7 row_i(z) s^i, sum_i row_i(z) == 0):
    deg_s = len(M_full) - 1
    nz_cols = len(M_full[0])
    for j in range(nz_cols):
        require(sum(M_full[i][j] for i in range(deg_s + 1)) == 0, "Lemma 2.2 (1 - s) factor check failed")
    # Since 1 - s = -(s - 1), Q_le1[k] = sum_{i=k+1}^{deg_s} M_full[i] ? Check:
    # (1 - s) * sum_{k=0}^{d-1} q_k s^k = q_0 + sum_{k=1}^{d-1} (q_k - q_{k-1}) s^k - q_{d-1} s^d => q_k = sum_{i=0}^k M_full[i]!
    Q_le1 = [[sum(M_full[i][j] for i in range(k + 1)) for j in range(nz_cols)] for k in range(deg_s)]
    require(bmul(P_1ms, Q_le1) == M_full, "Lemma 2.2 Q_le1 factorization mismatch")
    ok_q_le1, leaves_le1 = _bivar_subdiv_pos(_bivar_to_bernstein_unit(Q_le1))
    require(ok_q_le1, "Lemma 2.2 Q_le1 bivariate Bernstein failed on [0, 1]^2")

    #    (c) Case z = 1 + w >= 1 (w >= 0, u = theta = 1 - s in [0, 1], s = 1 - u):
    #        Substitute s = 1 - u (so 1 + s = 2 - u) and y = 2*(1 + w)/(2 - u) into (2-u)^6 * (D(y)^2 - 4*y*N(1-u, y)^2):
    P_2mu = [[Fr(2)], [Fr(-1)]]          # 2 - u
    P_u = [[Fr(0)], [Fr(1)]]             # u
    P_1mu = [[Fr(1)], [Fr(-1)]]          # 1 - u
    P_2_1pw = [[Fr(2), Fr(2)]]           # 2*(1 + w)
    P_2mu_2 = bmul(P_2mu, P_2mu)
    Aq_2 = badd(badd(bmul([[Fr(105)]], P_2mu_2), bmul([[Fr(180), Fr(180)]], P_2mu)),
                bmul([[Fr(9)]], bmul(P_2_1pw, P_2_1pw)))
    Bl_2 = badd(P_2mu, P_2_1pw)
    Dt_2 = bmul(Aq_2, Bl_2)              # (2 - u)^3 D(y)
    Cl_2 = badd(bmul([[Fr(35)]], P_2mu), [[Fr(18), Fr(18)]])
    Nt_2 = badd(bmul(bmul([[Fr(2)]], P_u), bmul(Cl_2, Bl_2)), bmul(P_1mu, Aq_2))  # (2 - u)^2 N
    # M_ge1(u, w) = Dt_2^2 - 4 * 2*(1+w) * (2 - u) * Nt_2^2:
    M_ge1 = badd(bmul(Dt_2, Dt_2), bmul(bmul([[Fr(8), Fr(8)]], P_2mu), bmul(Nt_2, Nt_2)), Fr(-1))
    # Verify M_ge1(0, w) == 576 * w^2 * (3 w^2 + 36 w + 68)^2 (SOS >= 0!):
    sos_u0 = pmul([Fr(0), Fr(0), Fr(576)], pmul([Fr(68), Fr(36), Fr(3)], [Fr(68), Fr(36), Fr(3)]))
    require(ptrim(M_ge1[0]) == sos_u0, "Lemma 2.2 u=0 SOS slice mismatch")
    # Split w in [0, 1/5] (where M_ge1(u, w) = sos_u0(w) + u * R_ge1(u, w) with R_ge1 > 0 on [0, 1] x [0, 1/5])
    # and w in [1/5, oo) (write w = 1/5 + t/(1 - t) = (1 + 4 t)/(5(1 - t)) for t in [0, 1], cleared by (5(1 - t))^6):
    R_ge1 = M_ge1[1:]  # rows i = 1..7 divided by u!
    R_ge1_sub = [[R_ge1[i][j] * (Fr(1, 5) ** j) for j in range(len(R_ge1[0]))] for i in range(len(R_ge1))]
    ok_r_sub, leaves_ge1_a = _bivar_subdiv_pos(_bivar_to_bernstein_unit(R_ge1_sub))
    require(ok_r_sub, "Lemma 2.2 R_ge1 failed on [0, 1] x [0, 1/5]")

    # For w >= 1/5: write w = (1 + 4 t) / (5 (1 - t)) for t in [0, 1], multiply by (5 (1 - t))^6:
    deg_w = len(M_ge1[0]) - 1
    require(deg_w == 6, "unexpected w degree in M_ge1")
    pw_num = [[Fr(1), Fr(4)]]   # 1 + 4 t
    pw_den = [[Fr(5), Fr(-5)]]  # 5 - 5 t
    num_pows = [[[Fr(1)]]]
    den_pows = [[[Fr(1)]]]
    for _ in range(deg_w):
        num_pows.append(bmul(num_pows[-1], pw_num))
        den_pows.append(bmul(den_pows[-1], pw_den))
    M_ge1_ray = [[Fr(0)] * (deg_w + 1) for _ in range(len(M_ge1))]
    for i in range(len(M_ge1)):
        for j in range(deg_w + 1):
            c_ij = M_ge1[i][j]
            if c_ij:
                term_t = bmul(num_pows[j], den_pows[deg_w - j])[0]
                for k_t, v_t in enumerate(term_t):
                    M_ge1_ray[i][k_t] += c_ij * v_t
    ok_ray, leaves_ge1_b = _bivar_subdiv_pos(_bivar_to_bernstein_unit(M_ge1_ray))
    require(ok_ray, "Lemma 2.2 M_ge1 failed on [0, 1] x [1/5, oo)")

    # 3. Exact zero-float rational proof of Theorem 2 for ALL M in (0, 1/20]:
    #    Partition [0, 8] into N_sub = 800 subintervals of width h = 1/100, using certified unimodal monotonicity:
    #    - f_A(t) = 2 t^2 e^{-t^2/2} has f_A'(t) = 2 t (2 - t^2) e^{-t^2/2}: strictly increasing on [0, 7/5] ((7/5)^2 < 2)
    #      and strictly decreasing on [3/2, 8] ((3/2)^2 > 2);
    #    - f_B(t) = (1/2) t^4 exp(-199 t^2/(400 + 4 t^2)) has log-derivative (1/t)(4 - 9950 t^2/(100 + t^2)^2):
    #      strictly increasing on [0, 2] (9950 * 4 = 39800 < 4 * 100^2 = 40000) and strictly decreasing on [21/10, 8]
    #      (by convexity of 100/t + t on (0, oo), max_{[21/10, 8]}(100/t + t)^2 = (10441/210)^2 < 9950/4).
    require(Fr(7, 5) ** 2 < Fr(2) < Fr(3, 2) ** 2, "f_A turning-point check failed")
    require(9950 * 4 < 4 * (100 ** 2) and 4 * (10441 ** 2) < 9950 * (210 ** 2) and 4 * (41 ** 2) < 9950 * 4,
            "f_B turning-point check failed")
    N_sub = 800
    h = Fr(1, 100)
    require(N_sub * h == Fr(8), "mesh endpoint != 8")
    A0_lb = Fr(0)
    B0_main_ub = Fr(0)
    for j in range(N_sub):
        a = j * h
        b = (j + 1) * h
        if b <= Fr(7, 5):
            ea_lb, _ = _exp_neg_bounds_64(a * a / 2)
            num_a_lb = 2 * a * a * ea_lb
        elif a >= Fr(3, 2):
            eb_lb, _ = _exp_neg_bounds_64(b * b / 2)
            num_a_lb = 2 * b * b * eb_lb
        else:
            eb_lb, _ = _exp_neg_bounds_64(b * b / 2)
            num_a_lb = 2 * a * a * eb_lb
        A0_lb += h * num_a_lb / (1 + (b * b) / 100)

        q4_ub = _inv_fourth_root_ub(1 + (a * a) / 100)
        if b <= Fr(2):
            _, eb_ub = _exp_neg_bounds_64((199 * b * b) / (400 + 4 * b * b))
            B0_main_ub += h * Fr(1, 2) * (b ** 4) * q4_ub * eb_ub
        elif a >= Fr(21, 10):
            _, ea_ub = _exp_neg_bounds_64((199 * a * a) / (400 + 4 * a * a))
            B0_main_ub += h * Fr(1, 2) * (a ** 4) * q4_ub * ea_ub
        else:
            _, ea_ub = _exp_neg_bounds_64((199 * a * a) / (400 + 4 * a * a))
            B0_main_ub += h * Fr(1, 2) * (b ** 4) * q4_ub * ea_ub

    # Analytic tail bounds:
    #   B0_tail_ub = (125/4) * exp(-64/5)   (on [8, T(M)], since (1 - 2 M^2)/(2(1 + 4 M^2 t^2)) >= 199/656 > 3/10),
    #   C_gauss_ub = (625/2) * exp(-32)     (from (1/M^4) int_{T(M)}^oo e^{-t^2/2}/t^2 dt <= (125/(8 M)) e^{-2/(25 M^2)}),
    #   C_rup_ub   = 20000 * exp(-796/41)   (from s = M t >= 2/5, alpha(s) >= 199/4100, M <= 1/20).
    require(Fr(199, 656) > Fr(3, 10) and Fr(199, 4100) > Fr(3, 800), "exponent monotonicity constants failed")
    _, e_64_5_ub = _exp_neg_bounds_64(Fr(64, 5))
    _, e_32_ub = _exp_neg_bounds_64(Fr(32))
    _, e_796_41_ub = _exp_neg_bounds_64(Fr(796, 41))
    B0_tail_ub = Fr(125, 4) * e_64_5_ub
    C_over_M4_ub = Fr(625, 2) * e_32_ub + Fr(20000) * e_796_41_ub

    I_over_K_lb = A0_lb - B0_main_ub - B0_tail_ub - C_over_M4_ub
    require(I_over_K_lb >= i_fl, "V1+V2 I(Q)/K lower bound below claimed floor")

    # Verify (2 / pi) * (i_fl / 48) > gap_c (using Machin pi_hi):
    _, pi_hi = verify_pi_bounds()
    require(Fr(2) * i_fl > Fr(48) * pi_hi * gap_c, "gap_coeff exceeds (2/pi)*(i_fl/48)")

    return dict(
        ok=True,
        leaves_lemma22=leaves_le1 + leaves_ge1_a + leaves_ge1_b,
        A0_lb=A0_lb,
        B0_main_ub=B0_main_ub,
        I_over_K_lb=I_over_K_lb,
    )


# ==============================================================================
# PART 5: COMPLEX PHASE-AVERAGING & DOWNSTREAM DEGREE-5/7 CONSEQUENCES
# ==============================================================================
def verify_complex_transfer(claim_real, sharp_s, sharp_real, claim_cplx, sharp_chi, sharp_cplx, pi_lo, pi_hi):
    require(claim_real > 0 and claim_cplx > 0, "claims must be positive")
    require(claim_real * claim_real < Fr(17, 25), "claim_real >= sqrt(17/25)")
    require((pi_hi ** 2) * (claim_real ** 2) < 8 * (claim_cplx ** 2), "U(1) transfer exceeds claim_complex")
    if sharp_s is not None:
        require(sharp_real > 0 and sharp_cplx > 0 and sharp_chi > 0, "sharp claims must be positive")
        require(pi_hi * (sharp_real ** 2) < 2, "sharp_hi_claim_real >= sqrt(2/pi)")
        require(Fr(3, 2) * sharp_chi >= sharp_s, "(3/2) * sharp_hi_chi < sharp_hi_s")
        require((pi_hi ** 2) * (sharp_real ** 2) < 8 * (sharp_cplx ** 2),
                "U(1) sharp transfer exceeds sharp_hi_claim_complex")
        require(4 * (sharp_cplx ** 2) < pi_lo, "sharp_hi_claim_complex >= sqrt(pi)/2")
        if sharp_chi == Fr(1, 30):
            require(((1 + Fr(6)) ** 2) * sharp_chi == Fr(49, 30), "Corollary 1C 49/30 threshold mismatch")
            require(((1 + Fr(8, 5)) ** 2) * sharp_chi == Fr(169, 750), "Corollary 1C 169/750 threshold mismatch")


def verify_downstream(ds, rho, pi_lo, pi_hi):
    require(isinstance(ds, dict) and rho > 0, "invalid downstream args")
    cap_d7 = Fr(ds["deg7_1403_cap"])
    cap_d5 = Fr(ds["deg5_1402_cap"])
    require(cap_d7 == Fr(1000, 1403) / (rho * rho), "deg7_1403_cap mismatch")
    require(cap_d5 == Fr(500, 701) / (rho * rho), "deg5_1402_cap mismatch")
    # Note: 9067/10000 = 0.9067 is the unconstrained free degree-7 cubic weight in higher-degree/STATUS.md 1.12!
    require(cap_d7 > Fr(9067, 10000) and cap_d5 > Fr(9078, 10000), "t=0 cap improvement check failed")

    e, eta, target = Fr(39, 50), Fr(779, 10000), Fr(500, 701)
    carrier = Fr(431, 500)

    # 4.18a strict 6-decimal crossing bracket:
    t_418a = Fr(ds["d5_418a_cutoff"])
    require(t_418a > Fr(322343, 1000000), "4.18a did not strictly improve over KCS458")
    c_hi = e * (rho ** 2) + (eta ** 2) / (pi_lo * e)
    c_lo = e * (rho ** 2) + (eta ** 2) / (pi_hi * e)
    require((1 - eta) * (t_418a ** 2) + c_hi < target, "4.18a upper bound fails at t_418a")
    require((1 - eta) * ((t_418a + Fr(1, 10**6)) ** 2) + c_lo > target, "4.18a next 10^-6 step does not fail")

    # 4.18e Parseval & Lean-mass strict 8-decimal brackets:
    def check_elliptic_8dec(t_val, weight, offset, label):
        intercept = offset + weight * (rho ** 2)
        sl = 1 - eta - weight * (carrier ** 2)
        require(weight > 0 and sl > 0 and target > intercept, label + " signs failed")
        t_next = t_val + Fr(1, 10**8)
        require(intercept + sl * (t_val ** 2) < target < intercept + sl * (t_next ** 2), label + " 10^-8 bracket failed")

    t_pars = Fr(ds["d5_418e_parseval"])
    require(t_pars > Fr(45526477, 100000000), "4.18e Parseval did not improve over KCS458")
    check_elliptic_8dec(t_pars, e - eta, eta, "4.18e Parseval")

    mass_e = Fr(25, 31)
    mass_c = Fr(1, 2) + 2 * Fr(47, 1953)
    mass_s = Fr(3798855002922010337121170986221578569, 22939068096000000000000000000000000000)
    t_mass = Fr(ds["d5_418e_lean_mass"])
    require(t_mass > Fr(45437959, 100000000), "4.18e Lean mass did not improve over KCS458")
    check_elliptic_8dec(t_mass, e - eta * mass_e / mass_c, eta * (1 + mass_s / mass_c), "4.18e Lean mass")

    # 4.18e sixth-moment clipping:
    t_clip = Fr(ds["d5_418e_sixth_moment"])
    tang = Fr(ds["d5_418e_sixth_tang"])
    s_fail = Fr(ds["d5_418e_sixth_fail_s"])
    require(t_clip > Fr(45893282, 100000000) and tang > 0 and s_fail > 0, "4.18e sixth-moment params invalid")
    shift = Fr(21, 200)
    nu_ell = carrier * carrier
    x0 = rho * rho - nu_ell * t_clip * t_clip
    z0 = ((1 + shift) ** 2) * x0
    upper0 = eta + (1 - eta) * t_clip * t_clip + (e - eta) * x0
    require(upper0 > target and 0 < x0 < 1 and 2 * z0 > 1, "4.18e clipping range failed")
    need0 = (upper0 - target) / eta + shift * shift * x0
    sc12 = 10**12
    r_up = Fr(isqrt(int(need0 * (sc12 ** 2))) + 1, sc12)
    d0 = 2 * z0 - 1 - r_up * (2 + tang * tang) / (2 * tang)
    d1 = z0 - r_up / (2 * tang)
    require(d0 > 0 and d1 > 0, "4.18e clipping d0/d1 <= 0")
    poly_clip = [d0 * d0 - 6 * r_up * r_up * z0, Fr(0), 2 * d0 * d1 - 9 * r_up * r_up * z0, -C6_CPLX * r_up * r_up * z0, d1 * d1]
    require(positive_on(poly_clip, Fr(0), None), "4.18e clipping Sturm check on [0, oo) failed")

    t_clip_next = t_clip + Fr(1, 10**8)
    x1 = rho * rho - nu_ell * t_clip_next * t_clip_next
    z1 = ((1 + shift) ** 2) * x1
    gran = Fr(1, sc12)
    sq_s_up = Fr(isqrt(int(s_fail * (sc12 ** 2))) + 1, sc12)
    mlo = 6 + 9 * s_fail + C6_CPLX * s_fail * (sq_s_up - gran)
    den_lo = Fr(isqrt(int(z1 * mlo * (sc12 ** 2))), sc12) + Fr(isqrt(int((2 + s_fail) * (sc12 ** 2))), sc12)
    require(den_lo > 0, "4.18e clipping den_lo <= 0")
    corr_hi = ((z1 * (2 + s_fail) - 1) ** 2) / (den_lo * den_lo) - shift * shift * x1
    require(eta + (1 - eta) * t_clip_next * t_clip_next + (e - eta) * x1 - eta * corr_hi > target,
            "4.18e clipping next 10^-8 point did not fail")

    # 4.18f 24 Lean spectral mass witnesses:
    t_418f_pure = Fr(ds["d5_418f_spectral_24_pure"])
    t_418f_kng = Fr(ds["d5_418f_spectral_24_kng"])
    require(t_418f_pure > Fr(45701, 100000) and t_418f_kng >= Fr(45701, 100000), "4.18f cutoffs did not improve")

    repo_root = HERE.parents[3]
    lean_text = (repo_root / "Grothe" / "Lower" / "MassWitnessData.lean").read_text(encoding="utf-8")
    names = re.findall(r"def (massWit\d+) : SWit :=", lean_text)
    pool_m = re.search(r"def massWitnesses : List SWit := \[(.*?)\]", lean_text, re.S)
    require(pool_m and names == re.findall(r"massWit\d+", pool_m[1]) and len(names) == 24, "24 Lean witnesses failed")
    blocks = re.findall(r"def massWit\d+ : SWit :=\s*⟨(.*?⟩),", lean_text, re.S)
    pool = []
    for blk in blocks:
        terms = [Fr(int(n_), int(d_ or 1)) for n_, d_ in re.findall(r"\((-?\d+) : ℚ\)(?:\s*/\s*(\d+))?", blk)]
        require(len(terms) == 6, "witness arity != 6")
        tau_w, a0, a1, a2, a4, a6 = terms
        require(0 < tau_w < 1 and a1 == 0 and a6 >= 0, "witness signs failed")
        pool.append((4 * tau_w / 3, a0 + a2 + 2 * a4 + 6 * a6, a4 + 9 * a6, C6_CPLX * a6))

    sc10 = 10**10
    down10 = lambda x: Fr((x * sc10).__floor__(), sc10)
    up10 = lambda x: -down10(-x)
    sqrt_lo10 = lambda x: Fr(isqrt(int(x * (sc10 ** 2))), sc10)
    sqrt_hi10 = lambda x: sqrt_lo10(x) + Fr(1, sc10)

    a_min = Fr(11, 20)
    t_init = Fr(455, 1000)
    require((e - eta) * (rho ** 2) + eta + (1 - eta - (e - eta) * (carrier ** 2)) * (t_init ** 2) < target,
            "4.18f initial [0, 0.455] failed")
    r_ax = 2 * (Fr(179, 200) ** 2) - 1
    cross = 2 * sqrt_hi10(3 * (1 + r_ax * r_ax))
    tail_c = 2 * (1 + r_ax * r_ax)
    mu2 = pi_hi / 4

    def quad_max_w(qa, qb, qc, lo, hi):
        vals = [(qa * lo + qb) * lo + qc, (qa * hi + qb) * hi + qc]
        if qa < 0:
            v_ = -qb / (2 * qa)
            if lo < v_ < hi:
                vals.append((qa * v_ + qb) * v_ + qc)
        return max(vals)

    def run_418f_cover(t_end, S_cplx):
        require(t_end > t_init and eta + (1 - eta) * t_end * t_end + (e - eta) * a_min < target, "4.18f range failed")
        boxes = 0

        def handle_box(t0_, t1_, y0_, y1_, depth):
            nonlocal boxes
            d0_, d1_ = (carrier * t0_) ** 2, (carrier * t1_) ** 2
            au = up10(rho * rho - d0_)
            if S_cplx is not None:
                for _ in range(2):
                    if au < a_min:
                        break
                    lo_w, hi_w = d0_ / (au + d0_), d1_ / (a_min + d1_)
                    sy = y1_ * y1_
                    sm = quad_max_w(sy - cross * y1_ + tail_c, cross * y1_ - 2 * sy, sy, lo_w, hi_w)
                    au = min(au, up10(mu2 * ((1 + S_cplx * sm) ** 2) - d0_))
            if au < a_min:
                boxes += 1
                return
            sq_au = sqrt_lo10(au)
            best_val = max(
                (2 * mass_e * p_ * sq_au - max(a_ + b_ * y0_**2 + d_ * y0_**3, a_ + b_ * y1_**2 + d_ * y1_**3)) / mass_c
                for p_, a_, b_, d_ in pool
            )
            if eta + (1 - eta) * t1_ * t1_ + e * au - eta * best_val < target:
                boxes += 1
                return
            require(depth < 30, f"4.18f unresolved box [{t0_}, {t1_}] x [{y0_}, {y1_}]")
            if 30 * (t1_ - t0_) > y1_ - y0_:
                tm_ = (t0_ + t1_) / 2
                handle_box(t0_, tm_, y0_, y1_, depth + 1)
                handle_box(tm_, t1_, y0_, y1_, depth + 1)
            else:
                ym_ = (y0_ + y1_) / 2
                handle_box(t0_, t1_, y0_, ym_, depth + 1)
                handle_box(t0_, t1_, ym_, y1_, depth + 1)

        handle_box(t_init, t_end, Fr(0), Fr(13, 2), 0)
        return boxes

    return dict(boxes_pure=run_418f_cover(t_418f_pure, None), boxes_kng=run_418f_cover(t_418f_kng, KNG505_SLOPE))


# ==============================================================================
# PART 6: TOP-LEVEL CERTIFICATE DISPATCHER & PROSE AUDIT
# ==============================================================================
def verify_certificate_dict(cert, generic=False, quiet=False):
    self_audit_ast()
    require(isinstance(cert, dict) and cert.get("kind") == "v3_quartic_sos", "certificate kind must be 'v3_quartic_sos'")

    pi_lo, pi_hi = verify_pi_bounds()
    claim_real = Fr(cert["claim_real"])
    claim_cplx = Fr(cert["claim_complex"])
    sharp_s = Fr(cert["sharp_hi_s"])
    sharp_real = Fr(cert["sharp_hi_claim_real"])
    sharp_chi = Fr(cert["sharp_hi_chi"])
    sharp_cplx = Fr(cert["sharp_hi_claim_complex"])
    verify_complex_transfer(claim_real, sharp_s, sharp_real, claim_cplx, sharp_chi, sharp_cplx, pi_lo, pi_hi)

    rows = cert["rows"]
    require(isinstance(rows, list) and len(rows) >= 1, "rows must be non-empty")
    prev = Fr(0)
    found_sharp = False
    for i, r in enumerate(rows):
        slo, shi = Fr(r["s_lo"]), Fr(r["s_hi"])
        require(slo == prev and shi > slo, f"V_3 row {i} contiguity failed")
        if slo == sharp_s:
            found_sharp = True
        prev = shi
    require(prev >= S_COVER_V3 and found_sharp, "V_3 cover or sharp_s start failed")

    v1v2_cfg = cert["v1v2"]
    v1v2_res = verify_v1v2_theorems(
        m0_claim=Fr(v1v2_cfg["m0_bound"]),
        k4_claim=Fr(v1v2_cfg["k4_thresh"]),
        i_floor_claim=Fr(v1v2_cfg["i_over_k_floor"]),
        gap_claim=Fr(v1v2_cfg["gap_coeff"]),
    )

    if not generic:
        require(claim_real <= Fr(399, 500), "default theorem mode requires V_3 claim_real <= 399/500")
        require(claim_cplx <= Fr(554, 625), "default theorem mode requires H_{2,1} claim_complex <= 554/625")
        require(sharp_s <= Fr(1, 20) and sharp_chi <= Fr(1, 30), "default theorem mode requires sharp_s <= 1/20, sharp_chi <= 1/30")
        require(sharp_real <= Fr(79787, 100000) and sharp_cplx <= Fr(44311, 50000), "default sharp claims exceeded")
        require("downstream" in cert, "default mode requires downstream dict")
        # Also verify intermediate sub-regimes [3/50, 90] and [1/10, 90] <= 3989/5000:
        hi_006 = [Fr(r["bound"]) for r in rows if Fr(r["s_lo"]) >= Fr(3, 50)]
        hi_010 = [Fr(r["bound"]) for r in rows if Fr(r["s_lo"]) >= Fr(1, 10)]
        claim_006 = Fr(cert.get("sharp_hi_claim_real_006", "19946/25000"))
        require(claim_006 <= Fr(39893, 50000), "sharp_hi_claim_real_006 too large")
        require(bool(hi_006) and any(Fr(r["s_lo"]) == Fr(3, 50) for r in rows) and max(hi_006) <= claim_006,
                "V_3 [3/50, 90] sub-regime check failed")
        require(bool(hi_010) and any(Fr(r["s_lo"]) == Fr(1, 10) for r in rows) and max(hi_010) <= Fr(3989, 5000),
                "V_3 [1/10, 90] <= 3989/5000 check failed")

    ds_res = verify_downstream(cert["downstream"], claim_cplx, pi_lo, pi_hi) if not generic else None

    worst_real, worst_idx, worst_hi = Fr(0), -1, None
    for i, r in enumerate(rows):
        res = verify_v3_sos_row(r)
        b_i = res["bound"]
        if b_i > worst_real:
            worst_real, worst_idx = b_i, i
        if res["s_lo"] >= sharp_s and (worst_hi is None or b_i > worst_hi):
            worst_hi = b_i
        if not quiet:
            print(f"V_3 SOS row {i:2d}  s in [{r['s_lo']:>6s}, {r['s_hi']:>6s}]  K={res['K']:2d}  PASS  bound <= {dec_ceil10(b_i)}")

    require(worst_real <= claim_real, f"V_3 worst {worst_real} > {claim_real}")
    require(worst_hi is not None and worst_hi <= sharp_real, f"V_3 sharp worst {worst_hi} > {sharp_real}")

    if not generic and PROOF_MD.exists():
        proof_txt = PROOF_MD.read_text(encoding="utf-8")
        for tok in (
            cert["claim_real"], cert["sharp_hi_claim_real"], cert["claim_complex"], cert["sharp_hi_claim_complex"],
            "1/20", "1/30", "49/30", "169/750", "3/10000", "13/100", "1/600", "97656250/107650787", "48828125/53787029",
            "KRS501", "KCS458", "1/1475", "42 v^2/N", "721", "53745",
            cert["downstream"]["d5_418a_cutoff"],
            cert["downstream"]["d5_418e_parseval"],
            cert["downstream"]["d5_418e_sixth_moment"],
            cert["downstream"]["d5_418e_lean_mass"],
            cert["downstream"]["d5_418f_spectral_24_pure"],
            cert["downstream"]["d5_418f_spectral_24_kng"],
        ):
            require(tok in proof_txt, f"PROOF.md missing verified constant {tok!r}")

    return dict(
        kind="v3_quartic_sos",
        worst_real=worst_real,
        worst_idx=worst_idx,
        worst_hi=worst_hi,
        v1v2=v1v2_res,
        downstream=ds_res,
    )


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
        out = verify_certificate_dict(cert, generic=generic, quiet=quiet)
        dt_ms = (time.monotonic_ns() - t0) // 1_000_000
        print(
            f"[Sturm + Rational KQS458] {p.name}: all {len(cert['rows'])} SOS rows PASS, "
            f"global V_3 <= {dec_ceil10(out['worst_real'])} <= {cert['claim_real']}, "
            f"sharp [>={cert['sharp_hi_s']}] <= {dec_ceil10(out['worst_hi'])} <= {cert['sharp_hi_claim_real']} < sqrt(2/pi); "
            f"H_{{2,1}} <= {cert['claim_complex']} (sharp [>={cert['sharp_hi_chi']}] <= {cert['sharp_hi_claim_complex']}); "
            f"V_1+V_2 M<=1/20 I/K >= {dec_ceil10(out['v1v2']['I_over_K_lb'])} >= {cert['v1v2']['i_over_k_floor']} [{dt_ms} ms]"
        )


if __name__ == "__main__":
    main()
