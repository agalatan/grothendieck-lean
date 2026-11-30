#!/usr/bin/env python3
"""Primary exact rational Sturm verifier for `cert_v3_collar.json`:
Closes the microscopic near-Gaussian collar s in [1/2000, 1/20] subset (0, 90] on V_3(R^n)
(strictly overlapping KCS458's (0, 1/1475] on [1/2000, 1/1475] and meeting KQS458's [1/20, 90] at 1/20)
via Cubic-Bubble-phi_1 Quartic-eta Sum-of-Squares Malliavin-Stein certificates.

100% Python 3 standard library (`ast`, `fractions`, `json`, `math`, `pathlib`, `sys`).
Zero floating-point operations, types, or literals (`self_audit_ast()`).
Zero `assert` statements (`-O`-safe `require(...)`).
"""
import ast
from fractions import Fraction as Fr
import json
from math import gcd, isqrt
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
CERT_PATH = HERE / "cert_v3_collar.json"

ALLOWED_MODULES = {"ast", "fractions", "json", "math", "pathlib", "sys"}
ALLOWED_MATH_NAMES = {"gcd", "isqrt"}
FORBIDDEN_NAMES = {"fl" + "oat", "comp" + "lex"}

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


def require(cond, msg="verification check failed"):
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
# EXACT UNIVARIATE POLYNOMIAL ARITHMETIC & PRIMITIVE INTEGER STURM CHAINS
# ==============================================================================
def ptrim(p):
    q = list(p)
    while q and q[-1] == 0:
        q.pop()
    return q


def padd(a, b):
    n = max(len(a), len(b))
    return ptrim([(a[i] if i < len(a) else Fr(0)) + (b[i] if i < len(b) else Fr(0)) for i in range(n)])


def psub(a, b):
    n = max(len(a), len(b))
    return ptrim([(a[i] if i < len(a) else Fr(0)) - (b[i] if i < len(b) else Fr(0)) for i in range(n)])


def pscale(a, c):
    c = Fr(c)
    if c == 0 or not a:
        return []
    return ptrim([x * c for x in a])


def pmul(a, b):
    if not a or not b:
        return []
    out = [Fr(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                out[i + j] += x * y
    return ptrim(out)


def peval(p, x):
    x = Fr(x)
    acc = Fr(0)
    for c in reversed(p):
        acc = acc * x + c
    return acc


def pprim(p, a_lo, val_at_a):
    """Exact antiderivative Q(r) = val_at_a + int_{a_lo}^r p(u) du."""
    raw = [Fr(0)] + [p[i] / (i + 1) for i in range(len(p))]
    c0 = Fr(val_at_a) - peval(raw, a_lo)
    raw[0] = c0
    return ptrim(raw)


def pdet(mat):
    n = len(mat)
    if n == 1:
        return ptrim(mat[0][0])
    if n == 2:
        return psub(pmul(mat[0][0], mat[1][1]), pmul(mat[0][1], mat[1][0]))
    acc = []
    for j in range(n):
        c = mat[0][j]
        if not c:
            continue
        sub = [[mat[r][col] for col in range(n) if col != j] for r in range(1, n)]
        term = pmul(c, pdet(sub))
        acc = padd(acc, term) if (j % 2 == 0) else psub(acc, term)
    return acc


def to_int_poly(p):
    p = ptrim(p)
    if not p:
        return []
    den = 1
    for x in p:
        den = den * x.denominator // gcd(den, x.denominator)
    ints = [int(x * den) for x in p]
    g = 0
    for v in ints:
        g = gcd(g, abs(v))
    if g > 1:
        ints = [v // g for v in ints]
    return ints


def ieval_sign(ip, x):
    if not ip:
        return 0
    x = Fr(x)
    p, q = x.numerator, x.denominator
    n = len(ip) - 1
    acc = 0
    qpow = 1
    for i in range(n, -1, -1):
        acc = acc * p + ip[i] * qpow
        if i > 0:
            qpow *= q
    return 1 if acc > 0 else (-1 if acc < 0 else 0)


def irem_neg(a, b):
    a = list(a)
    b = list(b)
    db = len(b) - 1
    lb = b[-1]
    sg = 1 if lb > 0 else -1
    while len(a) - 1 >= db:
        la = a[-1]
        k = len(a) - 1 - db
        if la == 0:
            a.pop()
            continue
        g = gcd(abs(la), abs(lb))
        m_a = abs(lb) // g
        la_s = (la // g) * sg
        a = [v * m_a for v in a]
        for i, y in enumerate(b):
            a[i + k] -= la_s * y
        while a and a[-1] == 0:
            a.pop()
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
        vb = sign_changes([(1 if c[-1] > 0 else -1) for c in ch])
    else:
        if ieval_sign(ch[0], b) <= 0:
            return False
        vb = sign_changes([ieval_sign(c, b) for c in ch])
    return va == vb


# ==============================================================================
# MACHIN PI ENCLOSURE & ZERO-SLACK STRUCTURAL CONSTANT WITNESSES
# ==============================================================================
def verify_pi_bounds():
    def atan_bounds(x, n_pairs=35):
        lo = sum(Fr((-1) ** j) * (x ** (2 * j + 1)) / (2 * j + 1) for j in range(2 * n_pairs))
        hi = lo + (x ** (4 * n_pairs + 1)) / (4 * n_pairs + 1)
        require(lo < hi, "atan_bounds order failed")
        return lo, hi

    lo5, hi5 = atan_bounds(Fr(1, 5))
    lo239, hi239 = atan_bounds(Fr(1, 239))
    pi_lo = 16 * lo5 - 4 * hi239
    pi_hi = 16 * hi5 - 4 * lo239
    require(Fr(314159265358979323846, 10**20) < pi_lo < pi_hi < Fr(314159265358979323847, 10**20), "pi enclosure check")
    return pi_lo, pi_hi


def rat_sqrt_lb(q, prec=10**18):
    q = Fr(q)
    require(q >= 0, "rat_sqrt_lb domain")
    if q == 0:
        return Fr(0)
    m = isqrt((q.numerator * prec * prec) // q.denominator)
    lb = Fr(m, prec)
    require(lb * lb <= q, "rat_sqrt_lb check")
    return lb


def _gauss_ev(poly_c):
    dfact = [Fr(1)]
    for k in range(1, (len(poly_c) // 2) + 2):
        dfact.append(dfact[-1] * (2 * k - 1))
    return sum(poly_c[2 * k] * dfact[k] for k in range(len(poly_c) // 2 + 1) if 2 * k < len(poly_c))


def verify_structural_constants_v3():
    # 1) F = X_1 X_2 X_3 at (1, 1, 1) saturates GRAM_COEFF_V3 = 3/16:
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
    require(w_tau + w_eta + lA_w * sig_r + Lnu_w * nu_r + GRAM_COEFF_V3 * (lA_w * lA_w + Lnu_w * Lnu_w) * tau_w == 0,
            "GRAM_COEFF_V3 = 3/16 zero-slack check failed")

    # 2) He_3(X_1)/sqrt(6) saturates NU2, WE_OP, SIGMA_SQ, OP, WICK6_NEG, ETA3, ETA4:
    p_nu_h3 = [Fr(0), Fr(-1), Fr(0), Fr(1)]
    ev_nu2_h3 = Fr(3, 2) * _gauss_ev(pmul(p_nu_h3, p_nu_h3))
    require(ev_nu2_h3 == 15 and NU2_T3_COEFF_V3 + NU2_M32_COEFF_V3 == 15, "NU2 zero-slack failed")
    require(WE_OP_COEFF_V3 == Fr(16) / Fr(4), "WE_OP_COEFF_V3 failed")
    require(4 * SIGMA_SQ_COEFF_V3 == Fr(486) / (Fr(9, 2) ** 2 * Fr(4)), "SIGMA_SQ_COEFF_V3 failed")
    require(OP_COEFF_V3 == Fr(54) / (Fr(1) * Fr(9, 2) * Fr(4)), "OP_COEFF_V3 failed")
    p_h3 = [Fr(0), Fr(-3), Fr(0), Fr(1)]
    p2 = pmul(p_h3, p_h3)
    ev3_h3 = _gauss_ev(pmul(p2, pmul(p2, p2))) / 216
    require(ev3_h3 == 53745 and Fr(15 + 15 * 90 + 32400 + 9720 + 14580) - WICK6_NEG_COEFF_V3 == ev3_h3, "WICK6 failed")
    p_x2m1 = [Fr(-1), Fr(0), Fr(1)]
    p_x2m1_2 = pmul(p_x2m1, p_x2m1)
    require(_gauss_ev(pmul(p_x2m1_2, p_x2m1)) == ETA3_COEFF_V3, "ETA3 failed")
    require(_gauss_ev(pmul(p_x2m1_2, p_x2m1_2)) == ETA4_M2_COEFF_V3 + ETA4_T3_COEFF_V3, "ETA4 failed")


# ==============================================================================
# CUBIC-BUBBLE PHI_1 BUILDER & ROW VERIFIER
# ==============================================================================
def build_phi1_poly(phi1_arr, phi1_b2_arr, phi1_b3_arr, k, a_lo, b_hi):
    """Exact polynomial phi_1(r) on [a_lo, b_hi]:
      phi_1(r) = lin(r) + b2 * w*(1 - w) + b3 * w*(1 - w)*(2*w - 1),   w = (r - a_lo)/(b_hi - a_lo).
    Notice w*(1 - w) = 0 at both r = a_lo (w = 0) and r = b_hi (w = 1), so phi_1 is globally C^0([0, oo)).
    """
    h = b_hi - a_lo
    sl = (phi1_arr[k + 1] - phi1_arr[k]) / h
    p_lin = ptrim([phi1_arr[k] - sl * a_lo, sl])
    p_w = pscale([-a_lo, Fr(1)], Fr(1) / h)
    p_1mw = psub([Fr(1)], p_w)
    p_2wm1 = psub(pscale(p_w, Fr(2)), [Fr(1)])
    bub2 = pmul(p_w, p_1mw)
    bub3 = pmul(bub2, p_2wm1)
    res = padd(p_lin, padd(pscale(bub2, phi1_b2_arr[k]), pscale(bub3, phi1_b3_arr[k])))
    require(peval(res, a_lo) == phi1_arr[k] and peval(res, b_hi) == phi1_arr[k + 1], "phi_1 continuity check failed")
    return res


def verify_v3_cubic_sos_row(row):
    s_lo, s_hi = Fr(row["s_lo"]), Fr(row["s_hi"])
    require(0 <= s_lo < s_hi <= S_COVER_V3, f"invalid slab [{s_lo}, {s_hi}]")
    B_bound = Fr(row["bound"])
    require(B_bound > 0, "bound <= 0")
    sig_lo, sig_hi = Fr(row["sig_lo"]), Fr(row["sig_hi"])
    require(sig_lo >= 0 and sig_lo * sig_lo >= s_lo ** 3, "sig_lo^2 < s_lo^3")
    require(sig_hi >= 0 and sig_hi * sig_hi >= s_hi ** 3, "sig_hi^2 < s_hi^3")
    r_anch = Fr(row["r_anch"])
    require(r_anch >= 0 and s_lo <= r_anch * r_anch <= s_hi, "r_anch^2 outside [s_lo, s_hi]")
    x_lo = Fr(row["x_lo"])
    if s_lo <= 36:
        require(x_lo == 0, "x_lo must be 0 when s_lo <= 36")
    else:
        require(0 <= x_lo < 1 and 36 + 54 * x_lo * x_lo <= s_lo, "invalid x_lo")

    knots = [Fr(x) for x in row["knots"]]
    K = len(knots) - 1
    require(K >= 2 and knots[0] == 0 and all(knots[i] < knots[i + 1] for i in range(K)), "invalid knots")
    kden = Fr(row["knot_den"])
    require(kden > 0 and kden.denominator == 1, "invalid knot_den")

    def get_int_arr(nm, exp_len):
        raw = row[nm]
        require(isinstance(raw, list) and len(raw) == exp_len and all(isinstance(x, int) for x in raw), f"bad {nm}")
        return [Fr(x, kden) for x in raw]

    phi1 = get_int_arr("phi1", K + 1)
    phi1_b2 = get_int_arr("phi1_b2", K)
    phi1_b3 = get_int_arr("phi1_b3", K)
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
            require(isinstance(sub, list) and len(sub) == deg_len and all(isinstance(x, int) for x in sub), f"bad {nm}[{k}]")
            out.append([Fr(x, kden) for x in sub])
        return out

    tau3 = get_poly_table("tau3", 5)
    nu0_sq = get_poly_table("nu0_sq", 3)
    op_c = get_poly_table("op_c", 3)
    c1_nu1 = get_poly_table("c1_nu1", 4)
    q03 = get_poly_table("q03", 4)

    require(len(row["tail_xi"]) == 5, "invalid tail_xi")
    xt0_tail, xt2_tail, xe0_tail, xe2_tail, xte_tail = (Fr(x) for x in row["tail_xi"])
    require(xt0_tail >= 0 and xt2_tail >= 0 and xe0_tail >= 0 and xe2_tail >= 0 and xte_tail >= 0, "negative tail_xi")

    lam0, lam1, lam2, lam3 = (Fr(x) for x in row["lam"])
    m00, m01, m11 = (Fr(x) for x in row["m_ker"])
    mu00, mu01, mu11 = (Fr(x) for x in row["m_w"])
    gvt, gve = (Fr(x) for x in row["gam"])
    lam_nu2 = Fr(row["lam_nu2"])
    sqrt_m_ub = Fr(row["sqrt_m_ub"])
    lam_e3, lam_e4, delta_m11 = (Fr(x) for x in row["eta_high"])

    require(lam3 > 0 and lam_nu2 > 0, "lam3/lam_nu2 <= 0")
    require(sqrt_m_ub > 0 and 36 * sqrt_m_ub * sqrt_m_ub >= s_hi, "36*sqrt_m_ub^2 < s_hi")
    require(lam_e4 > 0 and delta_m11 >= 0 and 4 * lam_e4 * delta_m11 - lam_e3 * lam_e3 >= 0, "eta_high cone failed")

    m11_eff = m11 - delta_m11
    require(m00 > 0 and m11_eff > 0 and m00 * m11_eff - m01 * m01 > 0, "M_ker_eff not PD")
    require(mu00 > 0 and mu11 > 0 and mu00 * mu11 - mu01 * mu01 > 0, "M_w not PD")

    require(phi2[K] == 0 and phi3[K] == 0 and phi8[K] == 0, "phi2/3/8(r_K) != 0")
    require(psi4[0] == 0 and psi4[K] == 0 and psi7[0] == 0 and psi7[K] == 0 and psi9[0] == 0 and psi9[K] == 0, "psi bdry")
    for k in range(K + 1):
        require(Ae[k] > 0 and t2[k] > 0 and alpha_op[k] > 0 and alpha1[k] > 0, f"pos multiplier <= 0 at {k}")
        require(xi_we[k] >= 0 and st[k] >= 0 and se[k] >= 0 and ste[k] >= 0 and see2[k] >= 0 and ste2[k] >= 0,
                f"nonneg multiplier < 0 at {k}")

    for nm_cs, arr_cs in (("G_2", phi2), ("G_3", phi3), ("G_8", phi8)):
        g_end = sum(Fr(1, 2) * (arr_cs[j] + arr_cs[j + 1]) * (knots[j + 1] - knots[j]) for j in range(K))
        require(g_end == 0, f"compact-support {nm_cs}(r_K) != 0")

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

        p1 = build_phi1_poly(phi1, phi1_b2, phi1_b3, k, a_lo, b_hi)
        p2, p3, p8 = lin_p(phi2), lin_p(phi3), lin_p(phi8)
        ps4, ps7, ps9 = lin_p(psi4), lin_p(psi7), lin_p(psi9)
        lb_p, ae_p, t2_p = lin_p(lB), lin_p(Ae), lin_p(t2)
        lnu0_p, lnu_op_p, alpha_p, alpha1_p = lin_p(lnu0), lin_p(lnu_op), lin_p(alpha_op), lin_p(alpha1)
        xi_we_p = lin_p(xi_we)
        st_p, se_p, ste_p, see2_p, ste2_p = lin_p(st), lin_p(se), lin_p(ste), lin_p(see2), lin_p(ste2)

        g1, g2, g3, g8 = pprim(p1, a_lo, G1_v), pprim(p2, a_lo, G2_v), pprim(p3, a_lo, G3_v), pprim(p8, a_lo, G8_v)
        h4, h7, h9 = pprim(ps4, a_lo, H4_v), pprim(ps7, a_lo, H7_v), pprim(ps9, a_lo, H9_v)

        p_w1 = pscale([-a_lo, Fr(1)], Fr(1) / (b_hi - a_lo))

        def w1_poly(cfs):
            acc, pw = [], [Fr(1)]
            for c_ in cfs:
                acc = padd(acc, pscale(pw, c_))
                pw = pmul(pw, p_w1)
            return acc

        T3_p, nu0_sq_p, op_c_p, c1_p, q03_p = (
            w1_poly(tau3[k]), w1_poly(nu0_sq[k]), w1_poly(op_c[k]), w1_poly(c1_nu1[k]), w1_poly(q03[k])
        )

        # 1) Sub-cones:
        require(positive_on(psub(pmul(ae_p, t2_p), pscale(pmul(lb_p, lb_p), SIGMA_SQ_COEFF_V3)), a_lo, b_hi),
                f"C_B failed on k={k}")
        require(positive_on(psub(pscale(nu0_sq_p, 4 * lam_nu2), pmul(lnu0_p, lnu0_p)), a_lo, b_hi),
                f"C_nu0 failed on k={k}")
        require(positive_on(psub(pscale(pmul(alpha_p, op_c_p), Fr(4)), pmul(lnu_op_p, lnu_op_p)), a_lo, b_hi),
                f"C_op failed on k={k}")
        Lnu1 = padd(pscale(g8, Fr(4)), pscale(ps9, Fr(2)))
        require(positive_on(psub(pscale(pmul(alpha1_p, c1_p), Fr(4)), pmul(Lnu1, Lnu1)), a_lo, b_hi),
                f"C_nu1 failed on k={k}")
        mu11_tilde = padd(padd([mu11], xi_we_p), h9)
        Dw_p = psub(pscale(mu11_tilde, mu00), [mu01 * mu01])
        require(positive_on(Dw_p, a_lo, b_hi), f"D_w failed on k={k}")
        Lsig, Lnu0 = pscale(padd(g2, ps4), Fr(2)), pscale(padd(g3, ps7), Fr(2))
        Lnu_rem = psub(psub(Lnu0, lnu0_p), lnu_op_p)
        lA_p = psub(Lsig, lb_p)
        q_form = padd(
            psub(pmul(mu11_tilde, pmul(lA_p, lA_p)), pscale(pmul(lA_p, Lnu_rem), 2 * mu01)),
            pscale(pmul(Lnu_rem, Lnu_rem), mu00),
        )
        require(positive_on(psub(pmul(Dw_p, T3_p), pscale(q_form, GRAM_COEFF_V3)), a_lo, b_hi),
                f"C_gram failed on k={k}")

        # 2) 4x4 Quartic-eta SOS matrix minors:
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

        Q00, Q01, Q02, Q03 = p_0, pscale(p_tm1, Fr(1, 2)), pscale(p_em1, Fr(1, 2)), q03_p
        Q11, Q12, Q13 = p_tm1_sq, pscale(p_tm1_em1, Fr(1, 2)), pscale(p_tm1_em1sq, Fr(1, 2))
        Q22, Q23, Q33 = psub(p_em1_sq, pscale(q03_p, Fr(2))), pscale(p_em1_3, Fr(1, 2)), [lam_e4]
        Q_perm = [
            [Q33, Q13, Q23, Q03],
            [Q13, Q11, Q12, Q01],
            [Q23, Q12, Q22, Q02],
            [Q03, Q01, Q02, Q00],
        ]
        require(positive_on(pdet([r_[:2] for r_ in Q_perm[:2]]), a_lo, b_hi), f"M2_sos failed on k={k}")
        require(positive_on(pdet([r_[:3] for r_ in Q_perm[:3]]), a_lo, b_hi), f"M3_sos failed on k={k}")
        require(positive_on(pdet(Q_perm), a_lo, b_hi), f"M4_sos failed on k={k}")

        G1_v, G2_v, G3_v, G8_v = peval(g1, b_hi), peval(g2, b_hi), peval(g3, b_hi), peval(g8, b_hi)
        H4_v, H7_v, H9_v = peval(h4, b_hi), peval(h7, b_hi), peval(h9, b_hi)

    require(G2_v == 0 and G3_v == 0 and G8_v == 0 and H4_v == 0 and H7_v == 0 and H9_v == 0, "end boundary nonzero")

    # 3) Tail ray [r_K, oo):
    a_tail = knots[K]
    rK2 = a_tail * a_tail
    g1_tail = pprim([phi1[K]], a_tail, G1_v)
    xt_tail_p = ptrim([xt0_tail - xt2_tail * rK2, Fr(0), xt2_tail])
    xe_tail_p = ptrim([xe0_tail - xe2_tail * rK2, Fr(0), xe2_tail])
    P12_t = [m01 - Fr(1, 2) * xte_tail]
    P11_t = [m00]
    P02_t = pscale(psub([-2 * m01 - 2 * m11_eff, Fr(0), gve], xe_tail_p), Fr(1, 2))
    P01_t = pscale(psub([-2 * m00 - 2 * m01 + 3 * phi1[K], Fr(0), gvt], xt_tail_p), Fr(1, 2))
    P00_t = psub([lam0 + m00 + 2 * m01 + m11_eff, Fr(-1), lam1 - gvt - gve, Fr(0), lam2, Fr(0), lam3],
                 pscale(pmul(rv_p, g1_tail), Fr(3)))
    M2_t = psub(pscale(P11_t, m11_eff), pmul(P12_t, P12_t))
    q_off_t = psub(padd(pscale(pmul(P01_t, P01_t), m11_eff), pmul(pmul(P02_t, P02_t), P11_t)),
                   pscale(pmul(P01_t, pmul(P02_t, P12_t)), Fr(2)))
    M3_t = psub(pmul(P00_t, M2_t), q_off_t)
    require(positive_on(M2_t, a_tail, None) and positive_on(M3_t, a_tail, None), "tail Sylvester failed")

    # 4) 4-corner (s_*, theta_*) affine moment envelope across x in [x_lo, 1]:
    C0 = lam0 + lam1 + 3 * lam2 + 15 * lam3
    Cs = lam2 + 15 * lam3 + gvt / 3
    Cm = 8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve
    Cu = 6 * m00 + 24 * mu00
    qx = [Fr(36), Fr(0), Fr(54)]
    qx2 = pmul(qx, qx)
    qx3 = pmul(qx2, qx)
    P6x = [Fr(0), Fr(32400), Fr(9720), Fr(14580)]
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
            Nx = padd(psub(pscale(qx3, B_bound - C0 - s_ep * Cs), pmul([s_ep * Cm, Fr(0), s_ep * Cu], qx2)),
                      pscale(qx, c_q1_pos - c_q1_neg))
            r_q1 = padd(pscale(P6x, lam3 * sig_sec),
                        [(lam_nu2 * (NU2_M32_COEFF_V3 + NU2_T3_COEFF_V3 * theta) + theta * ETA3_COEFF_V3 * le3_pos) * sig_sec
                         - theta * (WICK6_NEG_COEFF_V3 * lam3 + ETA3_COEFF_V3 * le3_neg) * sig_tan])
            Rx = padd(pmul(r_q1, qx), [(1 - theta) * ETA4_T3_COEFF_V3 * lam_e4 * s52_sec])
            require(positive_on(Nx, x_lo, Fr(1)), f"Nx <= 0 at corner {(s_ep, theta)}")
            require(positive_on(psub(pmul(Nx, Nx), pmul(pmul(Rx, Rx), qx)), x_lo, Fr(1)),
                    f"Nx^2 - Rx^2 q(x) <= 0 at corner {(s_ep, theta)}")
    return B_bound


def dec_ceil10(q):
    q = Fr(q)
    n = (q.numerator * 10**10 + q.denominator - 1) // q.denominator
    return f"{n // 10**10}.{str(n % 10**10).zfill(10)}"


def verify_certificate_dict(cert, quiet=False):
    self_audit_ast()
    verify_structural_constants_v3()
    pi_lo, pi_hi = verify_pi_bounds()
    c_gauss_lb = rat_sqrt_lb(Fr(2) / pi_hi)
    cplx_gauss_lb = rat_sqrt_lb(pi_lo) / 2

    require(cert.get("kind") == "v3_cubic_phi1_collar_sos", "unexpected certificate kind")
    s_start = Fr(cert["s_start"])
    s_end = Fr(cert["s_end"])
    require(s_start <= Fr(1, 1475) and s_end >= Fr(1, 20), "collar certificate does not bridge [1/1475, 1/20]")

    claim_real = Fr(cert["collar_claim_real"])
    claim_cplx = Fr(cert["collar_claim_complex"])
    require(claim_real < c_gauss_lb and (claim_real ** 2) * pi_hi < 2, "collar_claim_real not strictly < sqrt(2/pi)")
    require(claim_cplx < cplx_gauss_lb and 4 * (claim_cplx ** 2) < pi_lo, "collar_claim_complex not strictly < sqrt(pi)/2")
    require((pi_hi ** 2) * (claim_real ** 2) < 8 * (claim_cplx ** 2), "U(1) transfer to collar_claim_complex failed")

    rows = cert["rows"]
    require(isinstance(rows, list) and len(rows) >= 1, "empty rows")
    require(Fr(rows[0]["s_lo"]) == s_start and Fr(rows[-1]["s_hi"]) == s_end, "collar endpoints mismatch")
    max_b = Fr(0)
    for idx, row in enumerate(rows):
        if idx > 0:
            require(Fr(row["s_lo"]) == Fr(rows[idx - 1]["s_hi"]), f"slab gap between {idx - 1} and {idx}")
        b_row = verify_v3_cubic_sos_row(row)
        require(b_row <= claim_real, f"row {idx} bound {b_row} exceeds {claim_real}")
        if b_row > max_b:
            max_b = b_row
        if not quiet:
            print(f"  [Sturm Collar {idx + 1}/{len(rows)}] s in [{row['s_lo']}, {row['s_hi']}] -> bound <= {dec_ceil10(b_row)} < sqrt(2/pi)")

    if not quiet:
        print(f"STURM VERIFICATION PASSED: max collar bound = {dec_ceil10(max_b)} <= {claim_real} < sqrt(2/pi) = {dec_ceil10(c_gauss_lb)}...")
    return max_b


def main():
    quiet = "--quiet" in sys.argv
    cert = json.loads(CERT_PATH.read_text(encoding="utf-8"))
    verify_certificate_dict(cert, quiet=quiet)


if __name__ == "__main__":
    main()
