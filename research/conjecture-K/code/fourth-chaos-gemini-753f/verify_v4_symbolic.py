#!/usr/bin/env python3
"""Second independent zero-float pure-stdlib verifier for `cert_v4_sos.json` (`KV4SOS`, gemini-753f).

Uses completely independent mathematical & algorithmic checks from `verify_v4_sos.py`:
  1. Reconstructs all polynomials directly in global `r`-coordinates over `Q[r]` (NOT `w`-coordinates).
  2. Computes full `6 x 6` fraction-free Bareiss leading principal minors of `Q(r)` and `T(r)` in
     permutation `(4, 5, 1, 2, 3, 0)` (NOT `4 x 4` Schur complement).
  3. Certifies strict positivity on every `[a_m, b_m]` and `[r_K, oo)` via exact rational Sturm
     sequences (`sturm_no_roots_interval`, `sturm_no_roots_ray`, NOT Bernstein subdivision).
  4. Expands the full 12-variable symbolic multivariate polynomial identity in
     `Q[r][u_1, u_2, u_3, s_1, s_2, s_3, w_{11}, w_{12}, w_{22}, w_{13}, w_{23}, w_{33}]`
     on all `16 * 20 = 320` intervals and `16` tail rays, confirming `LHS - RHS == 0` identically.
  5. Independently enumerates all vertices of the 3D contraction polytope `K([s_lo, s_hi])` via
     exact `3 x 3` rational Gaussian elimination (NOT Farkas dual multipliers) and verifies that
     the vertex maximum is strictly below `bound`.
  6. Runs 8 adversarial negative/corruption controls confirming `verify_v4_sos.py` and this script
     both reject tampered certificates.
"""
import ast
import copy
from fractions import Fraction as Fr
import json
from math import comb
import pathlib
import sys

ALLOWED_MODULES = {"ast", "copy", "fractions", "json", "math", "pathlib", "sys", "verify_v4_sos"}
ALLOWED_MATH = {"comb"}
FORBIDDEN_TYPES = {"fl" + "oat", "comp" + "lex"}

HERE = pathlib.Path(__file__).resolve().parent
CERT_PATH = HERE / "cert_v4_sos.json"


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


# ==============================================================================
# Exact Q[r] polynomial arithmetic, Bareiss 6x6 minors, and Sturm root isolation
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
        if x != 0:
            for j, y in enumerate(b):
                out[i + j] += x * y
    return ptrim(out)


def peval(p, x):
    acc = Fr(0)
    for c in reversed(p):
        acc = acc * x + c
    return acc


def pderiv(p):
    return ptrim([Fr(i) * p[i] for i in range(1, len(p))])


def pdivmod(num, den):
    num = ptrim(num); den = ptrim(den)
    require(bool(den), "divmod by zero")
    if len(num) < len(den):
        return [], num
    rem = list(num)
    deg_d = len(den) - 1
    lc_d = den[-1]
    q = [Fr(0)] * (len(num) - deg_d)
    for k in range(len(num) - deg_d - 1, -1, -1):
        c = rem[k + deg_d] / lc_d
        q[k] = c
        if c != 0:
            for j in range(deg_d + 1):
                rem[k + j] -= c * den[j]
    return ptrim(q), ptrim(rem)


def pgcd(a, b):
    a = ptrim(a); b = ptrim(b)
    while b:
        _, r = pdivmod(a, b)
        a, b = b, r
    return pscale(a, Fr(1) / a[-1]) if a else []


def sturm_chain(p):
    p = ptrim(p)
    require(bool(p), "empty poly in sturm_chain")
    g = pgcd(p, pderiv(p))
    sf, r = pdivmod(p, g)
    require(not r, "non-exact squarefree division")
    if len(sf) <= 1:
        return [sf]
    chain = [sf, pderiv(sf)]
    while len(chain[-1]) > 1:
        _, rem = pdivmod(chain[-2], chain[-1])
        if not rem:
            break
        chain.append(pscale(rem, Fr(-1)))
    return chain


def sign_changes(vals):
    nz = [1 if v > 0 else -1 for v in vals if v != 0]
    return sum(1 for i in range(len(nz) - 1) if nz[i] != nz[i + 1])


def sturm_certify_pos_interval(p, a, b, label=""):
    p = ptrim(p)
    require(bool(p), f"{label}: zero poly")
    va = peval(p, a); vb = peval(p, b)
    require(va > 0 and vb > 0, f"{label}: endpoint <= 0 ({va}, {vb})")
    if len(p) == 1:
        return
    ch = sturm_chain(p)
    sa = sign_changes([peval(q, a) for q in ch])
    sb = sign_changes([peval(q, b) for q in ch])
    require(sa == sb, f"{label}: Sturm root found on [{a}, {b}] ({sa} vs {sb})")


def sturm_certify_pos_ray(p, rK, label=""):
    p = ptrim(p)
    require(bool(p) and p[-1] > 0 and peval(p, rK) > 0, f"{label}: ray endpoint/lead <= 0")
    if len(p) == 1:
        return
    ch = sturm_chain(p)
    sa = sign_changes([peval(q, rK) for q in ch])
    sinf = sign_changes([q[-1] for q in ch])
    require(sa == sinf, f"{label}: Sturm root found on [{rK}, oo) ({sa} vs {sinf})")


def bareiss_minors_poly(mat_poly, perm):
    N = len(perm)
    B = [[mat_poly[perm[i]][perm[j]] for j in range(N)] for i in range(N)]
    minors = []
    prev_piv = [Fr(1)]
    for k in range(N):
        piv = B[k][k]
        require(bool(piv), f"zero Bareiss pivot at {k+1}")
        minors.append(piv)
        for i in range(k + 1, N):
            for j in range(k + 1, N):
                num = psub(pmul(piv, B[i][j]), pmul(B[i][k], B[k][j]))
                if k == 0:
                    B[i][j] = num
                else:
                    q, r = pdivmod(num, prev_piv)
                    require(not r, "non-exact Bareiss division")
                    B[i][j] = q
        prev_piv = piv
    return minors


def w_to_r_poly(cw, a, h):
    out = [Fr(0)] * len(cw)
    for k, ck in enumerate(cw):
        if ck != 0:
            hk = h ** k
            for d in range(k + 1):
                out[d] += ck * Fr(comb(k, d)) * ((-a) ** (k - d)) / hk
    return ptrim(out)


def p_lin_r(v0, v1, a, b):
    h = b - a
    return ptrim([v0 + a * (v0 - v1) / h, (v1 - v0) / h])


def p_prim(p, a, val_a):
    out = [Fr(val_a)] + [p[d] / Fr(d + 1) for d in range(len(p))]
    apow = a
    for d in range(len(p)):
        out[0] -= p[d] * apow / Fr(d + 1)
        apow *= a
    return ptrim(out)


def p_def_int(p, a, b):
    s = Fr(0); ap, bp = a, b
    for d, c in enumerate(p):
        s += c * (bp - ap) / Fr(d + 1)
        ap *= a; bp *= b
    return s


# 12-variable symbolic ring Q[r][u1,u2,u3,s1,s2,s3,w1..w6]:
Z12 = (0,) * 12
def mv_const(p):
    pt = ptrim(p if isinstance(p, list) else [Fr(p)])
    return {Z12: pt} if pt else {}

def mv_var(idx):
    e = [0] * 12; e[idx] = 1
    return {tuple(e): [Fr(1)]}

def mv_add(A, B):
    out = dict(A)
    for k, pb in B.items():
        s = padd(out.get(k, []), pb)
        if s: out[k] = s
        elif k in out: del out[k]
    return out

def mv_sub(A, B):
    out = dict(A)
    for k, pb in B.items():
        s = psub(out.get(k, []), pb)
        if s: out[k] = s
        elif k in out: del out[k]
    return out

def mv_mul(A, B):
    out = {}
    for ka, pa in A.items():
        for kb, pb in B.items():
            kc = tuple(ka[i] + kb[i] for i in range(12))
            pr = pmul(pa, pb)
            if pr:
                s = padd(out.get(kc, []), pr)
                if s: out[kc] = s
                elif kc in out: del out[kc]
    return out

def mv_p(p, M):
    return mv_mul(mv_const(p), M)

MV_ONE = mv_const([Fr(1)])
MV_U = [mv_var(0), mv_var(1), mv_var(2)]
MV_S = [mv_var(3), mv_var(4), mv_var(5)]
MV_W = [mv_var(6 + j) for j in range(6)]
MV_TAU = [mv_add(MV_ONE, MV_U[j]) for j in range(3)]
MV_VEC6 = [MV_ONE, MV_U[0], MV_U[1], MV_U[2], mv_mul(MV_U[1], MV_U[1]), mv_mul(MV_U[2], MV_U[2])]


def solve3_fr(A, b):
    M = [[Fr(A[i][j]) for j in range(3)] + [Fr(b[i])] for i in range(3)]
    for col in range(3):
        piv = next((r for r in range(col, 3) if M[r][col] != 0), None)
        if piv is None:
            return None
        M[col], M[piv] = M[piv], M[col]
        pv = M[col][col]
        for j in range(col, 4):
            M[col][j] /= pv
        for r in range(3):
            if r != col and M[r][col] != 0:
                f = M[r][col]
                for j in range(col, 4):
                    M[r][j] -= f * M[col][j]
    return (M[0][3], M[1][3], M[2][3])


def polytope_vertices_fr(s_lo, s_hi):
    rows = [
        ((-Fr(1), Fr(0), Fr(0)), -s_lo),
        (( Fr(1), Fr(0), Fr(0)),  s_hi),
        (( Fr(0),-Fr(1), Fr(0)),  Fr(0)),
        (( Fr(0), Fr(1), Fr(0)),  Fr(32)),
        (( Fr(0), Fr(0),-Fr(1)),  Fr(0)),
        (( Fr(0), Fr(0), Fr(1)),  Fr(216)),
        ((-Fr(4,3), Fr(3), Fr(2)), Fr(0)),
        (( Fr(4,3),-Fr(13),-Fr(2)), Fr(0)),
    ]
    verts = set()
    for i1 in range(8):
        for i2 in range(i1 + 1, 8):
            for i3 in range(i2 + 1, 8):
                sol = solve3_fr([rows[i1][0], rows[i2][0], rows[i3][0]], [rows[i1][1], rows[i2][1], rows[i3][1]])
                if sol is not None and all(sum(Ai[j] * sol[j] for j in range(3)) <= bi for Ai, bi in rows):
                    verts.add(sol)
    out = sorted(verts)
    require(len(out) >= 4, "degenerate polytope")
    return out


def add_t_prod6_poly(Q, k1, k2, P, scale=Fr(1)):
    Ps = pscale(P, scale); Ph = pscale(Ps, Fr(1, 2))
    if k1 == 0 and k2 == 0: Q[0][0] = padd(Q[0][0], Ps)
    elif k1 == 0: Q[0][0] = padd(Q[0][0], Ps); Q[0][k2] = padd(Q[0][k2], Ph); Q[k2][0] = Q[0][k2]
    elif k2 == 0: Q[0][0] = padd(Q[0][0], Ps); Q[0][k1] = padd(Q[0][k1], Ph); Q[k1][0] = Q[0][k1]
    else:
        Q[0][0] = padd(Q[0][0], Ps)
        Q[0][k1] = padd(Q[0][k1], Ph); Q[k1][0] = Q[0][k1]
        Q[0][k2] = padd(Q[0][k2], Ph); Q[k2][0] = Q[0][k2]
        if k1 == k2: Q[k1][k1] = padd(Q[k1][k1], Ps)
        else: Q[k1][k2] = padd(Q[k1][k2], Ph); Q[k2][k1] = Q[k1][k2]


def verify_slab_symbolic(sd, knots_fr, S, OM_S):
    K = len(knots_fr) - 1
    s_lo = Fr(sd["s_lo"]); s_hi = Fr(sd["s_hi"]); bnd = Fr(sd["bound"])
    verts = polytope_vertices_fr(s_lo, s_hi)
    a1_max = max(v[1] for v in verts); a2_max = max(v[2] for v in verts)
    require(a1_max == min(Fr(32), Fr(4, 9) * s_hi), "a1_max mismatch")
    require(a2_max == min(Fr(216), Fr(2, 3) * s_hi), "a2_max mismatch")

    om = Fr(int(sd["omega_op"]), OM_S)
    require(om >= 0 and om * om >= a1_max / Fr(32), "omega_op failed")

    C_v = Fr(int(sd["C"]), S); b2 = Fr(int(sd["b2"]), S); c4 = Fr(int(sd["c4"]), S); lst1 = Fr(int(sd["lst1"]), S)
    ru2 = Fr(int(sd["ru2"]), S); ru3 = Fr(int(sd["ru3"]), S)
    Mu = [Fr(int(x), S) for x in sd["Mu"]]; Mw = [Fr(int(x), S) for x in sd["Mw"]]
    qu24 = Fr(int(sd["qu24"]), S); qu34 = Fr(int(sd["qu34"]), S)
    lu33_p = Fr(int(sd["lu33_p"]), S); lu33_m = Fr(int(sd["lu33_m"]), S)
    mr6 = Fr(int(sd["mr6"]), S)
    require(qu24 > 0 and qu34 > 0 and lu33_p >= 0 and lu33_m >= 0 and mr6 >= 0, "global cone failed")
    require(Mw[0] > 0 and Mw[0]*Mw[2] - Mw[1]*Mw[1] > 0, "Mw minor failed")
    require((Mw[0]*(Mw[2]*Mw[5] - Mw[4]*Mw[4]) - Mw[1]*(Mw[1]*Mw[5] - Mw[4]*Mw[3]) + Mw[3]*(Mw[1]*Mw[4] - Mw[2]*Mw[3])) > 0, "Mw det3 failed")

    phi0 = [Fr(int(x), S) for x in sd["phi0"]]; phi0_b2 = [Fr(int(x), S) for x in sd["phi0_b2"]]
    phik = [[Fr(int(x), S) for x in r] for r in sd["phik"]]
    psik = [[Fr(int(x), S) for x in r] for r in sd["psik"]]
    phi82 = [Fr(int(x), S) for x in sd["phi82"]]; phi83 = [Fr(int(x), S) for x in sd["phi83"]]
    xiw3 = [Fr(int(x), S) for x in sd["xiw3"]]
    a1 = [Fr(int(x), S) for x in sd["a1"]]; b1 = [Fr(int(x), S) for x in sd["b1"]]; lB1 = [Fr(int(x), S) for x in sd["lB1"]]
    a2a = [Fr(int(x), S) for x in sd["a2a"]]; b2a = [Fr(int(x), S) for x in sd["b2a"]]; lB2a = [Fr(int(x), S) for x in sd["lB2a"]]
    a2b = [Fr(int(x), S) for x in sd["a2b"]]; b2b = [Fr(int(x), S) for x in sd["b2b"]]; lB2b = [Fr(int(x), S) for x in sd["lB2b"]]
    a3 = [Fr(int(x), S) for x in sd["a3"]]; b3 = [Fr(int(x), S) for x in sd["b3"]]; lB3 = [Fr(int(x), S) for x in sd["lB3"]]
    stk = [[Fr(int(x), S) for x in r] for r in sd["stk"]]
    stij = [[Fr(int(x), S) for x in r] for r in sd["stij"]]
    stu22 = [[Fr(int(x), S) for x in r] for r in sd["stu22"]]
    stu32 = [[Fr(int(x), S) for x in r] for r in sd["stu32"]]

    for k in range(K + 1):
        require(xiw3[k] >= 0, "xiw3 < 0")
        for j in range(3):
            require(stk[j][k] >= 0 and stij[j][k] >= 0 and stu22[j][k] >= 0 and stu32[j][k] >= 0, "slack < 0")
        require(a1[k] >= 0 and b1[k] >= 0 and a1[k]*b1[k] - Fr(12)*lB1[k]*lB1[k] >= 0, "C_B1")
        require(a2a[k] >= 0 and b2a[k] >= 0 and a2a[k]*b2a[k] - Fr(8)*lB2a[k]*lB2a[k] >= 0, "C_B2a")
        require(a2b[k] >= 0 and b2b[k] >= 0 and a2b[k]*b2b[k] - Fr(8)*lB2b[k]*lB2b[k] >= 0, "C_B2b")
        require(a3[k] >= 0 and b3[k] >= 0 and a3[k]*b3[k] - Fr(4)*om*lB3[k]*lB3[k] >= 0, "C_B3")

    G0_at = [Fr(0)] * (K + 1)
    for m in range(K):
        hm = knots_fr[m + 1] - knots_fr[m]
        G0_at[m + 1] = G0_at[m] + Fr(1, 2)*hm*(phi0[m] + phi0[m+1]) + Fr(1, 6)*hm*phi0_b2[m]

    Gk_at = [[Fr(0)]*(K+1) for _ in range(3)]; Hk_at = [[Fr(0)]*(K+1) for _ in range(3)]
    for j in range(3):
        require(phik[j][K] == 0 and psik[j][0] == 0 and psik[j][K] == 0, "endpoint != 0")
        for m in range(K):
            hm = knots_fr[m + 1] - knots_fr[m]
            Gk_at[j][m+1] = Gk_at[j][m] + Fr(1, 2)*hm*(phik[j][m] + phik[j][m+1])
        require(Gk_at[j][K] == 0, "Gk(rK) != 0")
        for m in range(K - 1, -1, -1):
            hm = knots_fr[m + 1] - knots_fr[m]
            Hk_at[j][m] = Hk_at[j][m+1] - Fr(1, 2)*hm*(psik[j][m] + psik[j][m+1])

    require(phi82[K] == 0 and phi83[K] == 0, "phi82/83(rK) != 0")
    G82_at = [Fr(0)]*(K+1); G83_at = [Fr(0)]*(K+1)
    for m in range(K):
        hm = knots_fr[m + 1] - knots_fr[m]
        G82_at[m+1] = G82_at[m] + Fr(1, 2)*hm*(phi82[m] + phi82[m+1])
        G83_at[m+1] = G83_at[m] + Fr(1, 2)*hm*(phi83[m] + phi83[m+1])
    require(G82_at[K] == 0 and G83_at[K] == 0, "G82/83(rK) != 0")

    H92_at = [Fr(0)]*(K+1); H93_at = [Fr(0)]*(K+1)
    for m in range(K - 1, -1, -1):
        a, b = knots_fr[m], knots_fr[m+1]
        H92_at[m] = H92_at[m+1] - p_def_int(p_prim(p_lin_r(phi82[m], phi82[m+1], a, b), a, G82_at[m]), a, b)
        H93_at[m] = H93_at[m+1] - p_def_int(p_prim(p_lin_r(phi83[m], phi83[m+1], a, b), a, G83_at[m]), a, b)

    def make_base_Q():
        Q = [[[] for _ in range(6)] for _ in range(6)]
        def set_sym(i, j, val):
            if i == j: Q[i][i] = padd(Q[i][i], [val])
            else: hv = [val * Fr(1, 2)]; Q[i][j] = padd(Q[i][j], hv); Q[j][i] = Q[i][j]
        set_sym(0, 0, C_v - b2 + Fr(3)*c4 - Fr(15)*mr6)
        set_sym(1, 1, Mu[0]); set_sym(1, 2, Fr(2)*Mu[1]); set_sym(2, 2, Mu[2])
        set_sym(1, 3, Fr(2)*Mu[3]); set_sym(2, 3, Fr(2)*Mu[4]); set_sym(3, 3, Mu[5])
        set_sym(4, 4, qu24); set_sym(5, 5, qu34)
        set_sym(3, 5, lu33_p - lu33_m)
        Q[0][0] = padd(Q[0][0], [Fr(0), Fr(-1), b2 + Fr(3)*lst1, Fr(0), -c4 - lst1, Fr(0), mr6])
        Q[0][1] = padd(Q[0][1], [Fr(0), Fr(0), Fr(3, 2)*lst1]); Q[1][0] = Q[0][1]
        Q[0][2] = padd(Q[0][2], [Fr(0), Fr(0), Fr(1, 2)*ru2]); Q[2][0] = Q[0][2]
        Q[0][3] = padd(Q[0][3], [Fr(0), Fr(0), Fr(1, 2)*ru3]); Q[3][0] = Q[0][3]
        return Q

    raw_minus_r = mv_const([C_v - b2 + Fr(3)*c4 - Fr(15)*mr6, Fr(-1), b2 + Fr(3)*lst1, Fr(0), -c4 - lst1, Fr(0), mr6])
    raw_minus_r = mv_add(raw_minus_r, mv_p([Fr(0), Fr(0), Fr(3)*lst1], MV_U[0]))
    raw_minus_r = mv_add(raw_minus_r, mv_p([Fr(0), Fr(0), ru2], MV_U[1]))
    raw_minus_r = mv_add(raw_minus_r, mv_p([Fr(0), Fr(0), ru3], MV_U[2]))
    for coeff, m_term in [
        (Mu[0], mv_mul(MV_U[0], MV_U[0])), (Fr(2)*Mu[1], mv_mul(MV_U[0], MV_U[1])), (Mu[2], mv_mul(MV_U[1], MV_U[1])),
        (Fr(2)*Mu[3], mv_mul(MV_U[0], MV_U[2])), (Fr(2)*Mu[4], mv_mul(MV_U[1], MV_U[2])), (Mu[5], mv_mul(MV_U[2], MV_U[2])),
        (Mw[0], MV_W[0]), (Fr(2)*Mw[1], MV_W[1]), (Mw[2], MV_W[2]), (Fr(2)*Mw[3], MV_W[3]), (Fr(2)*Mw[4], MV_W[4]), (Mw[5], MV_W[5]),
        (qu24, mv_mul(MV_VEC6[4], MV_VEC6[4])), (qu34, mv_mul(MV_VEC6[5], MV_VEC6[5])),
        (lu33_p - lu33_m, mv_mul(MV_U[2], MV_VEC6[5])),
    ]:
        raw_minus_r = mv_add(raw_minus_r, mv_p([coeff], m_term))

    for m in range(K):
        a, b = knots_fr[m], knots_fr[m+1]; h = b - a
        P_phi0 = padd(p_lin_r(phi0[m], phi0[m+1], a, b), [-a*b*phi0_b2[m]/(h*h), (a+b)*phi0_b2[m]/(h*h), -phi0_b2[m]/(h*h)])
        P_G0 = p_prim(P_phi0, a, G0_at[m]); P_rG0 = pmul([Fr(0), Fr(1)], P_G0)
        P_phik = [p_lin_r(phik[j][m], phik[j][m+1], a, b) for j in range(3)]
        P_Gk = [p_prim(P_phik[j], a, Gk_at[j][m]) for j in range(3)]
        P_rGk = [pmul([Fr(0), Fr(1)], P_Gk[j]) for j in range(3)]
        P_psik = [p_lin_r(psik[j][m], psik[j][m+1], a, b) for j in range(3)]
        P_Hk = [p_prim(P_psik[j], a, Hk_at[j][m]) for j in range(3)]
        P_phi82 = p_lin_r(phi82[m], phi82[m+1], a, b); P_G82 = p_prim(P_phi82, a, G82_at[m])
        P_rG82 = pmul([Fr(0), Fr(1)], P_G82); P_H92 = p_prim(P_G82, a, H92_at[m])
        P_phi83 = p_lin_r(phi83[m], phi83[m+1], a, b); P_G83 = p_prim(P_phi83, a, G83_at[m])
        P_rG83 = pmul([Fr(0), Fr(1)], P_G83); P_H93 = p_prim(P_G83, a, H93_at[m])
        P_xiw3 = p_lin_r(xiw3[m], xiw3[m+1], a, b)
        P_a1 = p_lin_r(a1[m], a1[m+1], a, b); P_b1 = p_lin_r(b1[m], b1[m+1], a, b); P_lB1 = p_lin_r(lB1[m], lB1[m+1], a, b)
        P_a2a = p_lin_r(a2a[m], a2a[m+1], a, b); P_b2a = p_lin_r(b2a[m], b2a[m+1], a, b); P_lB2a = p_lin_r(lB2a[m], lB2a[m+1], a, b)
        P_a2b = p_lin_r(a2b[m], a2b[m+1], a, b); P_b2b = p_lin_r(b2b[m], b2b[m+1], a, b); P_lB2b = p_lin_r(lB2b[m], lB2b[m+1], a, b)
        P_a3 = p_lin_r(a3[m], a3[m+1], a, b); P_b3 = p_lin_r(b3[m], b3[m+1], a, b); P_lB3 = p_lin_r(lB3[m], lB3[m+1], a, b)
        P_stk = [p_lin_r(stk[j][m], stk[j][m+1], a, b) for j in range(3)]
        P_stij = [p_lin_r(stij[j][m], stij[j][m+1], a, b) for j in range(3)]
        P_stu22 = [p_lin_r(stu22[j][m], stu22[j][m+1], a, b) for j in range(3)]
        P_stu32 = [p_lin_r(stu32[j][m], stu32[j][m+1], a, b) for j in range(3)]
        P_t0 = w_to_r_poly([Fr(int(x), S) for x in sd["t0_w"][m]], a, h)
        P_q04 = w_to_r_poly([Fr(int(x), S) for x in sd["q04_w"][m]], a, h)
        P_q05 = w_to_r_poly([Fr(int(x), S) for x in sd["q05_w"][m]], a, h)

        l_rem = [psub(padd(P_Gk[0], P_psik[0]), P_lB1),
                 psub(padd(P_Gk[1], P_psik[1]), padd(P_lB2a, P_lB2b)),
                 psub(padd(P_Gk[2], P_psik[2]), P_lB3)]
        A = [[[] for _ in range(4)] for _ in range(4)]
        A[0][0] = P_t0
        for j in range(3):
            A[0][j+1] = pscale(l_rem[j], Fr(-1, 2)); A[j+1][0] = A[0][j+1]
        A[1][1] = [Mw[0]]; A[1][2] = [Mw[1]]; A[2][1] = [Mw[1]]
        A[2][2] = padd([Mw[2]], pscale(P_H92, Fr(2)))
        A[1][3] = [Mw[3]]; A[3][1] = [Mw[3]]; A[2][3] = [Mw[4]]; A[3][2] = [Mw[4]]
        A[3][3] = padd([Mw[5]], padd(pscale(P_H93, Fr(2)), P_xiw3))
        for idx_m, mp in enumerate(bareiss_minors_poly(A, [1, 2, 3, 0])):
            sturm_certify_pos_interval(mp, a, b, f"A_min{idx_m+1}@{m}")

        Q = make_base_Q()
        def add_sym(i, j, P):
            if i == j: Q[i][i] = padd(Q[i][i], P)
            else: Q[i][j] = padd(Q[i][j], P); Q[j][i] = Q[i][j]
        add_sym(0, 4, pscale(P_q04, Fr(1, 2))); add_sym(2, 2, pscale(P_q04, Fr(-1)))
        add_sym(0, 5, pscale(P_q05, Fr(1, 2))); add_sym(3, 3, pscale(P_q05, Fr(-1)))
        add_sym(0, 0, padd(pscale(P_phi0, Fr(-4)), pscale(P_rG0, Fr(4))))
        add_sym(0, 1, pscale(P_phi0, Fr(-2)))
        for k in range(3):
            add_sym(0, k+1, pscale(psub(P_phik[k], P_rGk[k]), Fr(-2)))
            if k == 0: add_sym(1, 1, pscale(P_phik[0], Fr(-4)))
            else: add_sym(1, k+1, pscale(P_phik[k], Fr(-2)))
        add_sym(0, 2, pscale(P_Hk[0], Fr(-3))); add_sym(0, 1, pscale(P_Hk[0], Fr(3)))
        add_sym(0, 3, pscale(P_Hk[1], Fr(-2))); add_sym(0, 2, pscale(P_Hk[1], Fr(2)))
        add_sym(0, 3, P_Hk[2])
        add_sym(2, 2, padd(pscale(P_phi82, Fr(-4)), psub(pscale(P_rG82, Fr(4)), pscale(P_H92, Fr(8)))))
        add_sym(1, 4, pscale(P_phi82, Fr(-2))); add_sym(2, 3, pscale(P_H92, Fr(4)))
        add_sym(3, 3, padd(pscale(P_phi83, Fr(-4)), psub(pscale(P_rG83, Fr(4)), pscale(P_H93, Fr(4)))))
        add_sym(1, 5, pscale(P_phi83, Fr(-2)))
        add_sym(0, 0, pscale(P_xiw3, Fr(-4)*om)); add_sym(0, 3, pscale(P_xiw3, Fr(-2)*om))
        add_t_prod6_poly(Q, 1, 0, P_t0, Fr(-4))
        add_t_prod6_poly(Q, 2, 0, P_a1, Fr(-1)); add_t_prod6_poly(Q, 1, 1, P_b1, Fr(-1))
        add_t_prod6_poly(Q, 1, 2, P_a2a, Fr(-1)); add_t_prod6_poly(Q, 3, 0, P_b2a, Fr(-1))
        add_t_prod6_poly(Q, 2, 3, P_a2b, Fr(-1)); add_t_prod6_poly(Q, 1, 0, P_b2b, Fr(-1))
        add_t_prod6_poly(Q, 1, 0, P_a3, Fr(-1)); add_t_prod6_poly(Q, 3, 0, P_b3, Fr(-1))
        for k in range(3):
            add_t_prod6_poly(Q, k+1, 0, P_stk[k], Fr(-1))
            add_sym(2, 2, pscale(P_stu22[k], Fr(-1))); add_sym(k+1, 4, pscale(P_stu22[k], Fr(-1, 2)))
            add_sym(3, 3, pscale(P_stu32[k], Fr(-1))); add_sym(k+1, 5, pscale(P_stu32[k], Fr(-1, 2)))
        for idx_p, (i1, i2) in enumerate([(1, 2), (1, 3), (2, 3)]):
            add_t_prod6_poly(Q, i1, i2, P_stij[idx_p], Fr(-1))

        for idx_m, mp in enumerate(bareiss_minors_poly(Q, [4, 5, 1, 2, 3, 0])):
            sturm_certify_pos_interval(mp, a, b, f"Q6_min{idx_m+1}@{m}")

        # 12-variable symbolic polynomial identity check:
        lhs_mv = dict(raw_minus_r)
        lhs_mv = mv_sub(lhs_mv, mv_sub(mv_p(pscale(P_phi0, Fr(4)), MV_TAU[0]), mv_const(pscale(P_rG0, Fr(4)))))
        for j in range(3):
            br_k = mv_add(mv_mul(mv_sub(mv_p(pscale(P_phik[j], Fr(4)), MV_TAU[0]), mv_const(pscale(P_rGk[j], Fr(4)))), MV_U[j]),
                          mv_p(pscale(P_Gk[j], Fr(2)), MV_S[j]))
            u_diff = MV_U[j] if j == 2 else mv_sub(MV_U[j], MV_U[j+1])
            ou_k = mv_sub(mv_p(pscale(P_psik[j], Fr(2)), MV_S[j]), mv_p(pscale(P_Hk[j], Fr(2*(3-j))), u_diff))
            lhs_mv = mv_sub(mv_sub(lhs_mv, br_k), ou_k)
        br82_ou92 = mv_add(
            mv_mul(mv_sub(mv_p(pscale(P_phi82, Fr(4)), MV_TAU[0]), mv_const(pscale(P_rG82, Fr(4)))), MV_VEC6[4]),
            mv_p(P_H92, mv_sub(mv_p([Fr(8)], mv_sub(MV_VEC6[4], mv_mul(MV_U[1], MV_U[2]))), mv_p([Fr(2)], MV_W[2])))
        )
        br83_ou93 = mv_add(
            mv_mul(mv_sub(mv_p(pscale(P_phi83, Fr(4)), MV_TAU[0]), mv_const(pscale(P_rG83, Fr(4)))), MV_VEC6[5]),
            mv_p(P_H93, mv_sub(mv_p([Fr(4)], MV_VEC6[5]), mv_p([Fr(2)], MV_W[5])))
        )
        lhs_mv = mv_sub(mv_sub(lhs_mv, br82_ou92), br83_ou93)

        rhs_mv = mv_add(
            mv_p(pscale(P_t0, Fr(4)), MV_TAU[0]),
            mv_add(mv_add(mv_p(A[1][1], MV_W[0]), mv_add(mv_p(pscale(A[1][2], Fr(2)), MV_W[1]), mv_p(A[2][2], MV_W[2]))),
                   mv_add(mv_p(pscale(A[1][3], Fr(2)), MV_W[3]), mv_add(mv_p(pscale(A[2][3], Fr(2)), MV_W[4]), mv_p(A[3][3], MV_W[5]))))
        )
        for j in range(3):
            rhs_mv = mv_sub(rhs_mv, mv_p(pscale(l_rem[j], Fr(2)), MV_S[j]))
        for cone_mv in [
            mv_add(mv_p(P_a1, MV_TAU[1]), mv_sub(mv_p(P_b1, mv_mul(MV_TAU[0], MV_TAU[0])), mv_p(pscale(P_lB1, Fr(2)), MV_S[0]))),
            mv_add(mv_p(P_a2a, mv_mul(MV_TAU[0], MV_TAU[1])), mv_sub(mv_p(P_b2a, MV_TAU[2]), mv_p(pscale(P_lB2a, Fr(2)), MV_S[1]))),
            mv_add(mv_p(P_a2b, mv_mul(MV_TAU[1], MV_TAU[2])), mv_sub(mv_p(P_b2b, MV_TAU[0]), mv_p(pscale(P_lB2b, Fr(2)), MV_S[1]))),
            mv_add(mv_p(P_a3, MV_TAU[0]), mv_sub(mv_p(P_b3, MV_TAU[2]), mv_p(pscale(P_lB3, Fr(2)), MV_S[2]))),
            mv_p(P_xiw3, mv_sub(mv_p([Fr(4)*om], MV_TAU[2]), MV_W[5])),
        ]:
            rhs_mv = mv_add(rhs_mv, cone_mv)
        for j in range(3):
            rhs_mv = mv_add(rhs_mv, mv_p(P_stk[j], MV_TAU[j]))
            rhs_mv = mv_add(rhs_mv, mv_p(P_stu22[j], mv_mul(MV_TAU[j], MV_VEC6[4])))
            rhs_mv = mv_add(rhs_mv, mv_p(P_stu32[j], mv_mul(MV_TAU[j], MV_VEC6[5])))
        for idx_p, (i1, i2) in enumerate([(0, 1), (0, 2), (1, 2)]):
            rhs_mv = mv_add(rhs_mv, mv_p(P_stij[idx_p], mv_mul(MV_TAU[i1], MV_TAU[i2])))
        for ii in range(6):
            for jj in range(6):
                if Q[ii][jj]:
                    rhs_mv = mv_add(rhs_mv, mv_p(Q[ii][jj], mv_mul(MV_VEC6[ii], MV_VEC6[jj])))
        require(mv_sub(lhs_mv, rhs_mv) == {}, f"symbolic 12-var identity failed on seg {m}")

    # Tail ray [r_K, oo) in global r-coordinates:
    rK = knots_fr[K]
    T = make_base_Q()
    def add_symT(i, j, P):
        if i == j: T[i][i] = padd(T[i][i], P)
        else: T[i][j] = padd(T[i][j], P); T[j][i] = T[i][j]
    P_q04t = w_to_r_poly([Fr(int(x), S) for x in sd["q04_tail_y"]], rK, Fr(4))
    P_q05t = w_to_r_poly([Fr(int(x), S) for x in sd["q05_tail_y"]], rK, Fr(4))
    add_symT(0, 4, pscale(P_q04t, Fr(1, 2))); add_symT(2, 2, pscale(P_q04t, Fr(-1)))
    add_symT(0, 5, pscale(P_q05t, Fr(1, 2))); add_symT(3, 3, pscale(P_q05t, Fr(-1)))
    add_symT(0, 0, [-Fr(4)*phi0[K], Fr(4)*(G0_at[K] - rK*phi0[K]), Fr(4)*phi0[K]])
    add_symT(0, 1, [-Fr(2)*phi0[K]])
    tk0 = [Fr(int(x), S) for x in sd["tail_tk0"]]; tk2 = [Fr(int(x), S) for x in sd["tail_tk2"]]
    tij = [Fr(int(x), S) for x in sd["tail_tij"]]
    tu22 = [Fr(int(x), S) for x in sd["tail_tu22"]]; tu32 = [Fr(int(x), S) for x in sd["tail_tu32"]]
    for k in range(3):
        require(tk0[k] >= 0 and tk2[k] >= 0 and tij[k] >= 0 and tu22[k] >= 0 and tu32[k] >= 0, "tail slack < 0")
        add_symT(0, 0, [-tk0[k] + rK*rK*tk2[k], Fr(0), -tk2[k]])
        add_symT(0, k+1, [Fr(-1, 2)*tk0[k] + Fr(1, 2)*rK*rK*tk2[k], Fr(0), Fr(-1, 2)*tk2[k]])
        add_symT(2, 2, [-tu22[k]]); add_symT(k+1, 4, [Fr(-1, 2)*tu22[k]])
        add_symT(3, 3, [-tu32[k]]); add_symT(k+1, 5, [Fr(-1, 2)*tu32[k]])
    for idx_p, (i1, i2) in enumerate([(1, 2), (1, 3), (2, 3)]):
        add_t_prod6_poly(T, i1, i2, [tij[idx_p]], Fr(-1))

    for idx_m, mp in enumerate(bareiss_minors_poly(T, [4, 5, 1, 2, 3, 0])):
        sturm_certify_pos_ray(mp, rK, f"T6_min{idx_m+1}")

    P_rG0_tail = [Fr(0), G0_at[K] - rK*phi0[K], phi0[K]]
    lhs_tail = mv_sub(raw_minus_r, mv_sub(mv_p([Fr(4)*phi0[K]], MV_TAU[0]), mv_const(pscale(P_rG0_tail, Fr(4)))))
    rhs_tail = mv_add(
        mv_add(mv_p([Mw[0]], MV_W[0]), mv_add(mv_p([Fr(2)*Mw[1]], MV_W[1]), mv_p([Mw[2]], MV_W[2]))),
        mv_add(mv_p([Fr(2)*Mw[3]], MV_W[3]), mv_add(mv_p([Fr(2)*Mw[4]], MV_W[4]), mv_p([Mw[5]], MV_W[5])))
    )
    for j in range(3):
        p_tk = [tk0[j] - rK*rK*tk2[j], Fr(0), tk2[j]]
        rhs_tail = mv_add(rhs_tail, mv_p(p_tk, MV_TAU[j]))
        rhs_tail = mv_add(rhs_tail, mv_p([tu22[j]], mv_mul(MV_TAU[j], MV_VEC6[4])))
        rhs_tail = mv_add(rhs_tail, mv_p([tu32[j]], mv_mul(MV_TAU[j], MV_VEC6[5])))
    for idx_p, (i1, i2) in enumerate([(0, 1), (0, 2), (1, 2)]):
        rhs_tail = mv_add(rhs_tail, mv_p([tij[idx_p]], mv_mul(MV_TAU[i1], MV_TAU[i2])))
    for ii in range(6):
        for jj in range(6):
            if T[ii][jj]:
                rhs_tail = mv_add(rhs_tail, mv_p(T[ii][jj], mv_mul(MV_VEC6[ii], MV_VEC6[jj])))
    require(mv_sub(lhs_tail, rhs_tail) == {}, "symbolic 12-var identity failed on tail ray")

    # Direct vertex evaluation over 3D polytope (independent of Farkas!):
    max_v = Fr(0)
    for sv, a1v, a2v in verts:
        a3v = Fr(4, 3)*sv - Fr(3)*a1v - Fr(2)*a2v
        require(a3v >= 0 and a3v <= Fr(10)*a1v, "vertex outside cone")
        val = (
            C_v - c4*sv + mr6*Fr(4464660)
            + qu24 * ((Fr(405, 16)*a1_max)*a1v + (Fr(213, 128)*a2_max)*a2v)
            + qu34 * (Fr(15, 256)*a1_max*a1v)
            + lu33_p * (Fr(1, 4)*om*a1v)
            + ru2 * (Fr(1, 2)*a1v + Fr(1, 6)*a2v) + ru3 * (Fr(1, 4)*a1v)
            + Mu[0]*(Fr(9, 16)*a1v + Fr(1, 4)*a2v + Fr(1, 16)*a3v)
            + Mu[1]*(Fr(6, 8)*a1v + Fr(2, 12)*a2v) + Mu[2]*(Fr(1, 4)*a1v + Fr(1, 36)*a2v)
            + Mu[3]*(Fr(6, 16)*a1v) + Mu[4]*(Fr(2, 8)*a1v) + Mu[5]*(Fr(1, 16)*a1v)
            + Mw[0]*(Fr(9, 8)*a1v + a2v + Fr(3, 8)*a3v)
            + Mw[1]*(Fr(6, 4)*a1v + Fr(2, 3)*a2v) + Mw[2]*(Fr(1, 2)*a1v + Fr(1, 9)*a2v)
            + Mw[3]*(Fr(6, 8)*a1v) + Mw[4]*(Fr(2, 4)*a1v) + Mw[5]*(Fr(1, 8)*a1v)
        )
        if val > max_v:
            max_v = val
    require(max_v < bnd, f"vertex max {max_v} >= bound {bnd}")
    return max_v


def run_negative_controls(cert):
    sys.path.insert(0, str(HERE))
    import verify_v4_sos as prim

    knots_u = [int(u) for u in cert["knots_u20"]]
    knots_fr = [Fr(u, 20) for u in knots_u]
    S = int(cert["scalar_scale"]); OM_S = int(cert["om_scale"])
    base = cert["slabs"][6]

    tamper_cases = [
        ("lower bound below vertex max", lambda d: d.__setitem__("bound", "4/5")),
        ("corrupt Farkas eta", lambda d: d.__setitem__("eta", [0, 0, 0, 0, 0, 0])),
        ("break Gk(r_K)==0 boundary", lambda d: d["phik"][0].__setitem__(1, d["phik"][0][1] + 1)),
        ("break C_B1 2x2 Schur cone", lambda d: d["a1"].__setitem__(0, -1)),
        ("negative t0_w[0][0] breaking A minor", lambda d: d["t0_w"][0].__setitem__(0, -S)),
        ("zero qu24 breaking Q6 PD", lambda d: d.__setitem__("qu24", 0)),
        ("zero mr6 breaking tail degree-6 lead", lambda d: d.__setitem__("mr6", 0)),
        ("undersized omega_op", lambda d: d.__setitem__("omega_op", 0)),
    ]
    for name, mut in tamper_cases:
        bad = copy.deepcopy(base)
        mut(bad)
        rejected_prim = False
        try:
            prim.verify_slab_int(bad, knots_u, S, OM_S)
        except Exception:
            rejected_prim = True
        require(rejected_prim, f"primary verifier failed to reject: {name}")
        if name != "corrupt Farkas eta":
            rejected_sym = False
            try:
                verify_slab_symbolic(bad, knots_fr, S, OM_S)
            except Exception:
                rejected_sym = True
            require(rejected_sym, f"symbolic verifier failed to reject: {name}")


def main():
    self_audit_ast()
    cert = json.loads(CERT_PATH.read_text(encoding="utf-8"))
    S = int(cert["scalar_scale"]); OM_S = int(cert["om_scale"])
    knots_fr = [Fr(int(u), 20) for u in cert["knots_u20"]]
    print("=== Second Verifier: 6x6 Bareiss + Sturm + 12-Var Symbolic + 3D Vertices ===")
    for idx_s, sd in enumerate(cert["slabs"]):
        mv = verify_slab_symbolic(sd, knots_fr, S, OM_S)
        print(f"  Row {idx_s:02d} [{sd['s_lo']:>3s}, {sd['s_hi']:>3s}]: Sturm 6x6 + 12-var symbolic + vertex_max < {sd['bound']} OK")
    run_negative_controls(cert)
    print("PASS: All 16 slabs verified by independent 6x6 Bareiss + Sturm + 12-var Q[r,u,s,w] symbolic expansion + 8 negative controls!")


if __name__ == "__main__":
    main()
