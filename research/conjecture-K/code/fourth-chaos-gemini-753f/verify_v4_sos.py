#!/usr/bin/env python3
"""Primary zero-float pure-stdlib verifier for `cert_v4_sos.json` (`KV4SOS`, gemini-753f).

Matches `Grothe/Chaos/Fourth/SOSCheck.lean` step for step in pure `int` / `Fraction` arithmetic:
  1. AST self-audit: zero float/complex literals or calls, zero bare `assert`s, Python 3 stdlib only.
  2. Machin pi enclosure certifying `pi_lo < pi < pi_hi`.
  3. Pure-integer unit-coordinate (`w in [0, 1]`) and ray (`y >= 0`) verification on all 16 slabs
     covering `s(F) = E[F^4] - 3 in [0, 636]`:
       - Exact `3x3` Sylvester positivity of `Mw`,
       - Exact `2x2` Cauchy-Schwarz cones `C_B1, C_B2a, C_B2b, C_B3` at all 21 knots,
       - Exact compact-support boundary conditions `Gk(r_K) = G82(r_K) = G83(r_K) = 0`,
       - Pure-integer De Casteljau Bernstein positivity of the `4x4` gradient Gram matrix `A(w)`
         and of the `4x4` diagonal-`(4, 5)` Schur complement `QT(w)` / `TT(y)` of `Q(w)` / `T(y)`,
       - Exact 6-multiplier Farkas LP certificate bounding the moment functional over the pure
         Cauchy-Schwarz contraction polytope `{s in [s_lo, s_hi], 0 <= a_1 <= 32, 0 <= a_2 <= 216,
         0 <= a_3 <= 10 a_1, a_3 = 4/3 s - 3 a_1 - 2 a_2}`.
"""
import ast
from fractions import Fraction as Fr
import json
from math import comb, gcd
import pathlib
import sys

ALLOWED_MODULES = {"ast", "fractions", "json", "math", "pathlib", "sys"}
ALLOWED_MATH = {"comb", "gcd"}
FORBIDDEN_TYPES = {"fl" + "oat", "comp" + "lex"}

HERE = pathlib.Path(__file__).resolve().parent
CERT_PATH = HERE / "cert_v4_sos.json"
M_Q = 192_000_000  # 3 * 20^6


class VerificationError(ValueError):
    pass


def require(cond, msg="verification failed"):
    if not cond:
        raise VerificationError(msg)


def self_audit_ast():
    p = pathlib.Path(__file__).resolve()
    tree = ast.parse(p.read_text(encoding="utf-8"), filename=str(p))
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise VerificationError(f"bare assert at line {node.lineno}")
        if isinstance(node, ast.Constant) and type(node.value).__name__ in FORBIDDEN_TYPES:
            raise VerificationError(f"forbidden literal at line {node.lineno}")
        if isinstance(node, ast.Import):
            for al in node.names:
                require(al.name in ALLOWED_MODULES, f"disallowed import {al.name}")
        if isinstance(node, ast.ImportFrom):
            require(node.module in ALLOWED_MODULES, f"disallowed from-import {node.module}")
            if node.module == "math":
                for al in node.names:
                    require(al.name in ALLOWED_MATH, f"disallowed math.{al.name}")
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
            require(node.func.id not in FORBIDDEN_TYPES, f"forbidden call {node.func.id}")


def dec_ceil8(q):
    q = Fr(q)
    require(q >= 0, "negative in dec_ceil8")
    n = (q.numerator * 10**8 + q.denominator - 1) // q.denominator
    return "%d.%08d" % (n // 10**8, n % 10**8)


def verify_pi_bounds():
    def arctan_inv(m, n_pairs):
        s = Fr(0)
        m2 = m * m
        mpow = m
        for j in range(n_pairs):
            t1 = Fr(1, (4 * j + 1) * mpow); mpow *= m2
            t2 = Fr(1, (4 * j + 3) * mpow); mpow *= m2
            s += t1 - t2
        return s, s + Fr(1, (4 * n_pairs + 1) * mpow)

    a5_lo, a5_hi = arctan_inv(5, 12)
    a239_lo, a239_hi = arctan_inv(239, 5)
    pi_lo = 16 * a5_lo - 4 * a239_hi
    pi_hi = 16 * a5_hi - 4 * a239_lo
    require(Fr(314159265358979, 10**14) < pi_lo < pi_hi < Fr(314159265358980, 10**14), "pi enclosure failed")
    return pi_lo, pi_hi


def ptrim(p):
    p = list(p)
    while p and p[-1] == 0:
        p.pop()
    return p


def padd(a, b):
    n = max(len(a), len(b))
    return ptrim([(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0) for i in range(n)])


def psub(a, b):
    n = max(len(a), len(b))
    return ptrim([(a[i] if i < len(a) else 0) - (b[i] if i < len(b) else 0) for i in range(n)])


def pscale(c, p):
    if c == 0 or not p:
        return []
    return ptrim([c * x for x in p])


def pmul(a, b):
    if not a or not b:
        return []
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x != 0:
            for j, y in enumerate(b):
                out[i + j] += x * y
    return ptrim(out)


def psymdet3(a00, a01, a02, a11, a12, a22):
    return padd(
        psub(pmul(a00, psub(pmul(a11, a22), pmul(a12, a12))),
             pmul(a01, psub(pmul(a01, a22), pmul(a12, a02)))),
        pmul(a02, psub(pmul(a01, a12), pmul(a11, a02)))
    )


def psymdet4(a00, a01, a02, a03, a11, a12, a13, a22, a23, a33):
    t0 = pmul(a00, psymdet3(a11, a12, a13, a22, a23, a33))
    t1 = pmul(a01, padd(psub(pmul(a01, psub(pmul(a22, a33), pmul(a23, a23))),
                             pmul(a12, psub(pmul(a02, a33), pmul(a23, a03)))),
                        pmul(a13, psub(pmul(a02, a23), pmul(a22, a03)))))
    t2 = pmul(a02, padd(psub(pmul(a01, psub(pmul(a12, a33), pmul(a13, a23))),
                             pmul(a11, psub(pmul(a02, a33), pmul(a03, a23)))),
                        pmul(a13, psub(pmul(a02, a13), pmul(a12, a03)))))
    t3 = pmul(a03, padd(psub(pmul(a01, psub(pmul(a12, a23), pmul(a22, a13))),
                             pmul(a11, psub(pmul(a02, a23), pmul(a22, a03)))),
                        pmul(a12, psub(pmul(a02, a13), pmul(a12, a03)))))
    return psub(padd(psub(t0, t1), t2), t3)


def lcm_int(a, b):
    return (a * b) // gcd(a, b)


def lcm_choose(d):
    m = 1
    for j in range(d + 1):
        m = lcm_int(m, comb(d, j))
    return m


def to_bern_unit_int(p, d):
    M = lcm_choose(d)
    out = []
    for m in range(d + 1):
        s = 0
        for k in range(m + 1):
            pk = p[k] if k < len(p) else 0
            s += pk * (comb(m, k) * (M // comb(d, k)))
        out.append(s)
    return out


def to_bern_ray_int(p, d):
    M = lcm_choose(d)
    return [(p[k] if k < len(p) else 0) * (M // comb(d, k)) for k in range(d + 1)]


def dc_split_int(b):
    d = len(b) - 1
    cur = list(b)
    left = [cur[0]]
    right = [cur[-1]]
    for _ in range(d):
        cur = [cur[i] + cur[i + 1] for i in range(len(cur) - 1)]
        left.append(cur[0])
        right.append(cur[-1])
    left_sc = [left[j] * (1 << (d - j)) for j in range(d + 1)]
    right_sc = [right[d - j] * (1 << j) for j in range(d + 1)]
    return left_sc, right_sc


def bern_certify_pos(b, max_depth=8, label=""):
    require(bool(b), f"{label}: empty Bernstein list")
    leaves = 0
    max_dep = 0
    stack = [(b, 0)]
    while stack:
        cur, dep = stack.pop()
        if min(cur) > 0:
            leaves += 1
            if dep > max_dep:
                max_dep = dep
            continue
        if cur[0] <= 0 or cur[-1] <= 0:
            raise VerificationError(f"{label}: endpoint <= 0 at depth {dep}")
        if dep >= max_depth:
            raise VerificationError(f"{label}: max_depth={max_depth} exceeded")
        bl, br = dc_split_int(cur)
        stack.append((br, dep + 1))
        stack.append((bl, dep + 1))
    return leaves, max_dep


def verify_slab_int(sd, knots, S, OM_S):
    K = len(knots) - 1
    s_lo = Fr(sd["s_lo"]); s_hi = Fr(sd["s_hi"])
    bnd = Fr(sd["bound"])
    require(0 <= s_lo < s_hi and bnd > 0, "invalid slab header")

    a1_max = min(Fr(32), Fr(4, 9) * s_hi)
    a2_max = min(Fr(216), Fr(2, 3) * s_hi)
    om_int = int(sd["omega_op"])
    require(om_int >= 0 and Fr(om_int * om_int, OM_S * OM_S) >= a1_max / Fr(32), "omega_op invalid")

    C_i = int(sd["C"]); b2_i = int(sd["b2"]); c4_i = int(sd["c4"]); lst1_i = int(sd["lst1"])
    ru2_i = int(sd["ru2"]); ru3_i = int(sd["ru3"])
    Mu_i = [int(x) for x in sd["Mu"]]; Mw_i = [int(x) for x in sd["Mw"]]
    qu24_i = int(sd["qu24"]); qu34_i = int(sd["qu34"])
    lu33_p_i = int(sd["lu33_p"]); lu33_m_i = int(sd["lu33_m"])
    mr6_i = int(sd["mr6"])
    eta_i = [int(x) for x in sd["eta"]]
    require(len(Mu_i) == 6 and len(Mw_i) == 6 and len(eta_i) == 6, "bad scalar vector length")
    require(qu24_i > 0 and qu34_i > 0 and lu33_p_i >= 0 and lu33_m_i >= 0 and mr6_i >= 0, "global cone sign failed")
    require(all(e >= 0 for e in eta_i), "negative Farkas multiplier")

    require(Mw_i[0] > 0, "Mw0 <= 0")
    require(Mw_i[0] * Mw_i[2] - Mw_i[1] * Mw_i[1] > 0, "Mw det2 <= 0")
    require((Mw_i[0] * (Mw_i[2] * Mw_i[5] - Mw_i[4] * Mw_i[4])
             - Mw_i[1] * (Mw_i[1] * Mw_i[5] - Mw_i[4] * Mw_i[3])
             + Mw_i[3] * (Mw_i[1] * Mw_i[4] - Mw_i[2] * Mw_i[3])) > 0, "Mw det3 <= 0")

    phi0 = [int(x) for x in sd["phi0"]]; phi0_b2 = [int(x) for x in sd["phi0_b2"]]
    phik = [[int(x) for x in r] for r in sd["phik"]]
    psik = [[int(x) for x in r] for r in sd["psik"]]
    phi82 = [int(x) for x in sd["phi82"]]; phi83 = [int(x) for x in sd["phi83"]]
    xiw3 = [int(x) for x in sd["xiw3"]]
    a1 = [int(x) for x in sd["a1"]]; b1 = [int(x) for x in sd["b1"]]; lB1 = [int(x) for x in sd["lB1"]]
    a2a = [int(x) for x in sd["a2a"]]; b2a = [int(x) for x in sd["b2a"]]; lB2a = [int(x) for x in sd["lB2a"]]
    a2b = [int(x) for x in sd["a2b"]]; b2b = [int(x) for x in sd["b2b"]]; lB2b = [int(x) for x in sd["lB2b"]]
    a3 = [int(x) for x in sd["a3"]]; b3 = [int(x) for x in sd["b3"]]; lB3 = [int(x) for x in sd["lB3"]]
    stk = [[int(x) for x in r] for r in sd["stk"]]
    stij = [[int(x) for x in r] for r in sd["stij"]]
    stu22 = [[int(x) for x in r] for r in sd["stu22"]]
    stu32 = [[int(x) for x in r] for r in sd["stu32"]]

    for k in range(K + 1):
        require(xiw3[k] >= 0, "xiw3 < 0")
        for j in range(3):
            require(stk[j][k] >= 0 and stij[j][k] >= 0 and stu22[j][k] >= 0 and stu32[j][k] >= 0, "slack < 0")
        require(a1[k] >= 0 and b1[k] >= 0 and a1[k] * b1[k] - 12 * lB1[k] * lB1[k] >= 0, "C_B1 failed")
        require(a2a[k] >= 0 and b2a[k] >= 0 and a2a[k] * b2a[k] - 8 * lB2a[k] * lB2a[k] >= 0, "C_B2a failed")
        require(a2b[k] >= 0 and b2b[k] >= 0 and a2b[k] * b2b[k] - 8 * lB2b[k] * lB2b[k] >= 0, "C_B2b failed")
        require(a3[k] >= 0 and b3[k] >= 0 and OM_S * a3[k] * b3[k] - 4 * om_int * lB3[k] * lB3[k] >= 0, "C_B3 failed")

    G0_120 = [0] * (K + 1)
    for m in range(K):
        dm = knots[m + 1] - knots[m]
        G0_120[m + 1] = G0_120[m] + dm * (3 * (phi0[m] + phi0[m + 1]) + phi0_b2[m])

    Gk_40 = [[0] * (K + 1) for _ in range(3)]
    Hk_40 = [[0] * (K + 1) for _ in range(3)]
    for j in range(3):
        require(phik[j][K] == 0 and psik[j][0] == 0 and psik[j][K] == 0, "phik/psik endpoint != 0")
        for m in range(K):
            dm = knots[m + 1] - knots[m]
            Gk_40[j][m + 1] = Gk_40[j][m] + dm * (phik[j][m] + phik[j][m + 1])
        require(Gk_40[j][K] == 0, "Gk(r_K) != 0")
        for m in range(K - 1, -1, -1):
            dm = knots[m + 1] - knots[m]
            Hk_40[j][m] = Hk_40[j][m + 1] - dm * (psik[j][m] + psik[j][m + 1])

    require(phi82[K] == 0 and phi83[K] == 0, "phi82/83 endpoint != 0")
    G82_40 = [0] * (K + 1); G83_40 = [0] * (K + 1)
    for m in range(K):
        dm = knots[m + 1] - knots[m]
        G82_40[m + 1] = G82_40[m] + dm * (phi82[m] + phi82[m + 1])
        G83_40[m + 1] = G83_40[m] + dm * (phi83[m] + phi83[m + 1])
    require(G82_40[K] == 0 and G83_40[K] == 0, "G82/G83(r_K) != 0")

    H92_2400 = [0] * (K + 1); H93_2400 = [0] * (K + 1)
    for m in range(K - 1, -1, -1):
        dm = knots[m + 1] - knots[m]
        H92_2400[m] = H92_2400[m + 1] - (3 * dm * G82_40[m] + dm * dm * (2 * phi82[m] + phi82[m + 1]))
        H93_2400[m] = H93_2400[m + 1] - (3 * dm * G83_40[m] + dm * dm * (2 * phi83[m] + phi83[m + 1]))

    tot_leaves = 0; max_dep = 0
    def p_lin_w(v0, v1):
        return ptrim([v0, v1 - v0])

    for m in range(K):
        um = knots[m]; dm = knots[m + 1] - knots[m]
        r20 = [um, dm]
        r20_2 = pmul(r20, r20); r20_4 = pmul(r20_2, r20_2); r20_6 = pmul(r20_4, r20_2)

        Gk_40_w = [ptrim([Gk_40[j][m], 2 * dm * phik[j][m], dm * (phik[j][m + 1] - phik[j][m])]) for j in range(3)]
        Hk_40_w = [ptrim([Hk_40[j][m], 2 * dm * psik[j][m], dm * (psik[j][m + 1] - psik[j][m])]) for j in range(3)]
        H92_2400_w = ptrim([H92_2400[m], 3 * dm * G82_40[m], 3 * dm * dm * phi82[m], dm * dm * (phi82[m + 1] - phi82[m])])
        H93_2400_w = ptrim([H93_2400[m], 3 * dm * G83_40[m], 3 * dm * dm * phi83[m], dm * dm * (phi83[m + 1] - phi83[m])])

        lrem_40 = [
            psub(padd(Gk_40_w[0], pscale(40, p_lin_w(psik[0][m], psik[0][m + 1]))), pscale(40, p_lin_w(lB1[m], lB1[m + 1]))),
            psub(padd(Gk_40_w[1], pscale(40, p_lin_w(psik[1][m], psik[1][m + 1]))), pscale(40, padd(p_lin_w(lB2a[m], lB2a[m + 1]), p_lin_w(lB2b[m], lB2b[m + 1])))),
            psub(padd(Gk_40_w[2], pscale(40, p_lin_w(psik[2][m], psik[2][m + 1]))), pscale(40, p_lin_w(lB3[m], lB3[m + 1]))),
        ]
        t0_wm = [int(x) for x in sd["t0_w"][m]]
        q04_wm = [int(x) for x in sd["q04_w"][m]]
        q05_wm = [int(x) for x in sd["q05_w"][m]]
        require(len(t0_wm) <= 5 and len(q04_wm) <= 4 and len(q05_wm) <= 4, "bad w-poly degree")

        A00 = pscale(1200, t0_wm)
        A01 = pscale(-15, lrem_40[0]); A02 = pscale(-15, lrem_40[1]); A03 = pscale(-15, lrem_40[2])
        A11 = [1200 * Mw_i[0]]; A12 = [1200 * Mw_i[1]]; A13 = [1200 * Mw_i[3]]
        A22 = padd([1200 * Mw_i[2]], H92_2400_w); A23 = [1200 * Mw_i[4]]
        A33 = padd([1200 * Mw_i[5]], padd(H93_2400_w, pscale(1200, p_lin_w(xiw3[m], xiw3[m + 1]))))

        mA2 = psub(pmul(A11, A22), pmul(A12, A12))
        mA3 = psymdet3(A11, A12, A13, A22, A23, A33)
        mA4 = psymdet4(A00, A01, A02, A03, A11, A12, A13, A22, A23, A33)
        for deg_m, poly_m, lbl in [(3, mA2, "mA2"), (6, mA3, "mA3"), (10, mA4, "mA4")]:
            require(len(poly_m) <= deg_m + 1, f"{lbl} degree overflow")
            lv, dp = bern_certify_pos(to_bern_unit_int(poly_m, deg_m), label=f"{lbl}@{m}")
            tot_leaves += lv; max_dep = max(max_dep, dp)

        Q4 = [[[] for _ in range(4)] for _ in range(4)]
        def add_q(i, j, p):
            if i == j: Q4[i][i] = padd(Q4[i][i], p)
            else:
                a_i, b_i = (i, j) if i < j else (j, i)
                Q4[a_i][b_i] = padd(Q4[a_i][b_i], p)

        def add_tprod(k1, k2, P_s, sc_int):
            Ps = pscale(sc_int * M_Q, P_s); Ph = pscale(sc_int * (M_Q // 2), P_s)
            if k1 == 0 and k2 == 0: add_q(0, 0, Ps)
            elif k1 == 0: add_q(0, 0, Ps); add_q(0, k2, Ph)
            elif k2 == 0: add_q(0, 0, Ps); add_q(0, k1, Ph)
            else:
                add_q(0, 0, Ps); add_q(0, k1, Ph); add_q(0, k2, Ph)
                if k1 == k2: add_q(k1, k1, Ps)
                else: add_q(k1, k2, Ph)

        add_q(0, 0, [M_Q * (C_i - b2_i + 3 * c4_i - 15 * mr6_i)])
        add_q(0, 0, pscale(-M_Q * S // 20, r20))
        add_q(0, 0, pscale((M_Q // 400) * (b2_i + 3 * lst1_i), r20_2))
        add_q(0, 0, pscale((M_Q // 160_000) * (-c4_i - lst1_i), r20_4))
        add_q(0, 0, pscale((M_Q // 64_000_000) * mr6_i, r20_6))
        add_q(0, 1, pscale(3 * (M_Q // 800) * lst1_i, r20_2))
        add_q(0, 2, pscale((M_Q // 800) * ru2_i, r20_2))
        add_q(0, 3, pscale((M_Q // 800) * ru3_i, r20_2))
        add_q(1, 1, [M_Q * Mu_i[0]]); add_q(1, 2, [M_Q * Mu_i[1]]); add_q(2, 2, [M_Q * Mu_i[2]])
        add_q(1, 3, [M_Q * Mu_i[3]]); add_q(2, 3, [M_Q * Mu_i[4]]); add_q(3, 3, [M_Q * Mu_i[5]])
        add_q(2, 2, pscale(-M_Q, q04_wm)); add_q(3, 3, pscale(-M_Q, q05_wm))

        P_phi0_w = ptrim([phi0[m], phi0[m + 1] - phi0[m] + phi0_b2[m], -phi0_b2[m]])
        G0_120_w = ptrim([G0_120[m], 6 * dm * phi0[m], 3 * dm * (phi0[m + 1] - phi0[m] + phi0_b2[m]), -2 * dm * phi0_b2[m]])
        add_q(0, 0, psub(pscale(M_Q // 600, pmul(r20, G0_120_w)), pscale(4 * M_Q, P_phi0_w)))
        add_q(0, 1, pscale(-2 * M_Q, P_phi0_w))
        for k in range(3):
            P_pk = p_lin_w(phik[k][m], phik[k][m + 1])
            add_q(0, k + 1, psub(pscale(M_Q // 400, pmul(r20, Gk_40_w[k])), pscale(2 * M_Q, P_pk)))
            if k == 0: add_q(1, 1, pscale(-4 * M_Q, P_pk))
            else: add_q(1, k + 1, pscale(-2 * M_Q, P_pk))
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
        add_q(0, 0, pscale(-4 * (M_Q // OM_S) * om_int, P_xiw3))
        add_q(0, 3, pscale(-2 * (M_Q // OM_S) * om_int, P_xiw3))

        add_tprod(1, 0, t0_wm, -4)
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

        Q4_two = [ptrim(q04_wm), psub(pscale(-4, P_p82), p_lin_w(stu22[0][m], stu22[0][m + 1])),
                  pscale(-1, p_lin_w(stu22[1][m], stu22[1][m + 1])), pscale(-1, p_lin_w(stu22[2][m], stu22[2][m + 1]))]
        Q5_two = [ptrim(q05_wm), psub(pscale(-4, P_p83), p_lin_w(stu32[0][m], stu32[0][m + 1])),
                  pscale(-1, p_lin_w(stu32[1][m], stu32[1][m + 1])), psub([lu33_p_i - lu33_m_i], p_lin_w(stu32[2][m], stu32[2][m + 1]))]
        QT = [[[] for _ in range(4)] for _ in range(4)]
        d45 = qu24_i * qu34_i
        for i in range(4):
            for j in range(i, 4):
                QT[i][j] = psub(pscale(d45, Q4[i][j]),
                                pscale(M_Q // 4, padd(pscale(qu34_i, pmul(Q4_two[i], Q4_two[j])),
                                                      pscale(qu24_i, pmul(Q5_two[i], Q5_two[j])))))
        mQ1 = QT[1][1]
        mQ2 = psub(pmul(QT[1][1], QT[2][2]), pmul(QT[1][2], QT[1][2]))
        mQ3 = psymdet3(QT[1][1], QT[1][2], QT[1][3], QT[2][2], QT[2][3], QT[3][3])
        mQ4 = psymdet4(QT[0][0], QT[0][1], QT[0][2], QT[0][3], QT[1][1], QT[1][2], QT[1][3], QT[2][2], QT[2][3], QT[3][3])
        for deg_m, poly_m, lbl in [(2, mQ1, "mQ1"), (5, mQ2, "mQ2"), (8, mQ3, "mQ3"), (14, mQ4, "mQ4")]:
            require(len(poly_m) <= deg_m + 1, f"{lbl} degree overflow")
            lv, dp = bern_certify_pos(to_bern_unit_int(poly_m, deg_m), label=f"{lbl}@{m}")
            tot_leaves += lv; max_dep = max(max_dep, dp)

    r20_y = [knots[K], 80]
    r20_y2 = pmul(r20_y, r20_y); r20_y4 = pmul(r20_y2, r20_y2); r20_y6 = pmul(r20_y4, r20_y2)
    T4 = [[[] for _ in range(4)] for _ in range(4)]
    def add_t(i, j, p):
        if i == j: T4[i][i] = padd(T4[i][i], p)
        else:
            a_i, b_i = (i, j) if i < j else (j, i)
            T4[a_i][b_i] = padd(T4[a_i][b_i], p)
    def add_tprod_T(k1, k2, c_int):
        Ps = [-c_int * M_Q]; Ph = [-c_int * (M_Q // 2)]
        add_t(0, 0, Ps); add_t(0, k1, Ph); add_t(0, k2, Ph); add_t(k1, k2, Ph)

    q04_ty = [int(x) for x in sd["q04_tail_y"]]
    q05_ty = [int(x) for x in sd["q05_tail_y"]]
    require(len(q04_ty) <= 3 and len(q05_ty) <= 3, "bad tail q degree")
    add_t(0, 0, [M_Q * (C_i - b2_i + 3 * c4_i - 15 * mr6_i)])
    add_t(0, 0, pscale(-M_Q * S // 20, r20_y))
    add_t(0, 0, pscale((M_Q // 400) * (b2_i + 3 * lst1_i), r20_y2))
    add_t(0, 0, pscale((M_Q // 160_000) * (-c4_i - lst1_i), r20_y4))
    add_t(0, 0, pscale((M_Q // 64_000_000) * mr6_i, r20_y6))
    add_t(0, 1, pscale(3 * (M_Q // 800) * lst1_i, r20_y2))
    add_t(0, 2, pscale((M_Q // 800) * ru2_i, r20_y2))
    add_t(0, 3, pscale((M_Q // 800) * ru3_i, r20_y2))
    add_t(1, 1, [M_Q * Mu_i[0]]); add_t(1, 2, [M_Q * Mu_i[1]]); add_t(2, 2, [M_Q * Mu_i[2]])
    add_t(1, 3, [M_Q * Mu_i[3]]); add_t(2, 3, [M_Q * Mu_i[4]]); add_t(3, 3, [M_Q * Mu_i[5]])
    add_t(2, 2, pscale(-M_Q, q04_ty)); add_t(3, 3, pscale(-M_Q, q05_ty))

    G0_tail_120_y = ptrim([G0_120[K], 480 * phi0[K]])
    add_t(0, 0, psub(pscale(M_Q // 600, pmul(r20_y, G0_tail_120_y)), [4 * M_Q * phi0[K]]))
    add_t(0, 1, [-2 * M_Q * phi0[K]])

    tk0 = [int(x) for x in sd["tail_tk0"]]; tk2 = [int(x) for x in sd["tail_tk2"]]
    tij = [int(x) for x in sd["tail_tij"]]
    tu22 = [int(x) for x in sd["tail_tu22"]]; tu32 = [int(x) for x in sd["tail_tu32"]]
    uK_sq = knots[K] * knots[K]
    for k in range(3):
        require(tk0[k] >= 0 and tk2[k] >= 0 and tij[k] >= 0 and tu22[k] >= 0 and tu32[k] >= 0, "tail slack < 0")
        p_tk_400 = psub(pscale(tk2[k], psub([uK_sq], r20_y2)), [400 * tk0[k]])
        add_t(0, 0, pscale(M_Q // 400, p_tk_400))
        add_t(0, k + 1, pscale(M_Q // 800, p_tk_400))
        add_t(2, 2, [-M_Q * tu22[k]]); add_t(3, 3, [-M_Q * tu32[k]])
    for idx_p, (i1, i2) in enumerate([(1, 2), (1, 3), (2, 3)]):
        add_tprod_T(i1, i2, tij[idx_p])

    T4_two = [ptrim(q04_ty), [-tu22[0]], [-tu22[1]], [-tu22[2]]]
    T5_two = [ptrim(q05_ty), [-tu32[0]], [-tu32[1]], [lu33_p_i - lu33_m_i - tu32[2]]]
    TT = [[[] for _ in range(4)] for _ in range(4)]
    d45 = qu24_i * qu34_i
    for i in range(4):
        for j in range(i, 4):
            TT[i][j] = psub(pscale(d45, T4[i][j]),
                            pscale(M_Q // 4, padd(pscale(qu34_i, pmul(T4_two[i], T4_two[j])),
                                                  pscale(qu24_i, pmul(T5_two[i], T5_two[j])))))
    mT1 = TT[1][1]
    mT2 = psub(pmul(TT[1][1], TT[2][2]), pmul(TT[1][2], TT[1][2]))
    mT3 = psymdet3(TT[1][1], TT[1][2], TT[1][3], TT[2][2], TT[2][3], TT[3][3])
    mT4 = psymdet4(TT[0][0], TT[0][1], TT[0][2], TT[0][3], TT[1][1], TT[1][2], TT[1][3], TT[2][2], TT[2][3], TT[3][3])
    require(len(mT1) == 1 and mT1[0] > 0, "mT1 <= 0")
    for deg_m, poly_m, lbl in [(2, mT2, "mT2"), (4, mT3, "mT3"), (10, mT4, "mT4")]:
        require(len(poly_m) <= deg_m + 1, f"{lbl} degree overflow")
        lv, dp = bern_certify_pos(to_bern_ray_int(poly_m, deg_m), label=lbl)
        tot_leaves += lv; max_dep = max(max_dep, dp)

    # Exact Farkas LP dual verification:
    c0_fr = Fr(C_i + 4464660 * mr6_i, S)
    cs_fr = Fr(-c4_i, S) + Fr(Mu_i[0], 12 * S) + Fr(Mw_i[0], 2 * S)
    ca1_fr = (
        Fr(qu24_i, S) * Fr(405, 16) * a1_max
        + Fr(qu34_i, S) * Fr(15, 256) * a1_max
        + Fr(lu33_p_i, S) * Fr(om_int, 4 * OM_S)
        + Fr(ru2_i, 2 * S) + Fr(ru3_i, 4 * S)
        + Fr(6 * Mu_i[0] + 12 * Mu_i[1] + 4 * Mu_i[2] + 6 * Mu_i[3] + 4 * Mu_i[4] + Mu_i[5], 16 * S)
        + Fr(12 * Mw_i[1] + 4 * Mw_i[2] + 6 * Mw_i[3] + 4 * Mw_i[4] + Mw_i[5], 8 * S)
    )
    ca2_fr = (
        Fr(qu24_i, S) * Fr(213, 128) * a2_max
        + Fr(ru2_i, 6 * S)
        + Fr(9 * Mu_i[0] + 12 * Mu_i[1] + 2 * Mu_i[2], 72 * S)
        + Fr(9 * Mw_i[0] + 24 * Mw_i[1] + 4 * Mw_i[2], 36 * S)
    )
    require(cs_fr <= Fr(-eta_i[0] + eta_i[1] - 4 * eta_i[4] + 4 * eta_i[5], S), "Farkas s slope failed")
    require(ca1_fr <= Fr(eta_i[2] + 9 * eta_i[4] - 39 * eta_i[5], S), "Farkas a1 slope failed")
    require(ca2_fr <= Fr(eta_i[3] + 6 * eta_i[4] - 6 * eta_i[5], S), "Farkas a2 slope failed")

    farkas_ub = c0_fr + (Fr(-eta_i[0], S) * s_lo + Fr(eta_i[1], S) * s_hi + Fr(32 * eta_i[2] + 216 * eta_i[3], S))
    require(farkas_ub < bnd, f"Farkas upper bound {farkas_ub} >= bound {bnd}")
    return s_lo, s_hi, bnd, tot_leaves, max_dep


def main():
    self_audit_ast()
    pi_lo, pi_hi = verify_pi_bounds()
    two_over_pi_lo = Fr(2) / pi_hi

    cert = json.loads(CERT_PATH.read_text(encoding="utf-8"))
    S = int(cert["scalar_scale"])
    OM_S = int(cert["om_scale"])
    knots = [int(u) for u in cert["knots_u20"]]
    require(S == 10**12 and OM_S == 10**6, "unexpected scale")
    require(knots[0] == 0 and knots[-1] == 480 and all(knots[i] < knots[i + 1] for i in range(len(knots) - 1)), "bad knots")

    slabs = cert["slabs"]
    require(len(slabs) == 16, "expected 16 slabs")
    prev_hi = Fr(0)
    global_max = Fr(0)
    low_hi_max = Fr(0)
    sharp_tail_max = Fr(0)
    total_leaves = 0
    overall_dep = 0

    print("=== Primary Zero-Float Integer Verifier (`cert_v4_sos.json`) ===")
    for idx_s, sd in enumerate(slabs):
        slo, shi, bnd, lv, dp = verify_slab_int(sd, knots, S, OM_S)
        require(slo == prev_hi, f"slab gap {prev_hi} != {slo}")
        prev_hi = shi
        total_leaves += lv; overall_dep = max(overall_dep, dp)
        if bnd > global_max:
            global_max = bnd
        if (shi <= Fr(45) or slo >= Fr(146)) and bnd > low_hi_max:
            low_hi_max = bnd
        if slo >= Fr(330) and bnd > sharp_tail_max:
            sharp_tail_max = bnd
        if bnd * bnd < two_over_pi_lo:
            tag = "< sqrt(2/pi)"
        elif bnd * bnd < Fr(17, 25):
            tag = "< sqrt(17/25)"
        else:
            tag = "< 829/1000 < 5/6"
        print(f"  Row {idx_s:02d} [{str(slo):>3s}, {str(shi):>3s}]: bound = {dec_ceil8(bnd)} ({tag}, leaves={lv}, depth={dp})")

    require(prev_hi == Fr(636), "slabs did not reach 636")
    require(global_max < Fr(829, 1000), f"global max {global_max} >= 829/1000")
    require(low_hi_max * low_hi_max < Fr(17, 25), "low/high s regime failed < sqrt(17/25)")
    require(sharp_tail_max * sharp_tail_max < two_over_pi_lo, "high-kurtosis [330, 636] failed < sqrt(2/pi)")
    require(Fr(829, 1000) ** 2 * pi_hi ** 2 < Fr(8) * Fr(461, 500) ** 2, "complex 461/500 bound failed")
    print(f"PASS: All 16 slabs [0, 636] verified ({total_leaves} leaves, max_depth={overall_dep}): "
          f"global <= {dec_ceil8(global_max)} < 829/1000 < 5/6; "
          f"[0, 45] U [146, 636] <= {dec_ceil8(low_hi_max)} < sqrt(17/25); "
          f"[330, 636] <= {dec_ceil8(sharp_tail_max)} < sqrt(2/pi)!")


if __name__ == "__main__":
    main()
