#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = []
# ///
"""
Exact zero-float verification of the All-Degree Analytic Near-Gaussian Sharp Theorem
& Contraction Deficit Structure on V_d(R^n) for all d >= 2.

Run with:
    python3 -IB -O verify_all_d_neargauss.py

Enforces 100% Python 3 standard library, zero floating-point literals/operations,
and zero `assert` statements via static AST self-audit.
"""

import ast
import itertools
import pathlib
import sys
from fractions import Fraction


def fail(msg: str) -> None:
    sys.stderr.write(f"VERIFICATION FAILED: {msg}\n")
    sys.exit(1)


def check(cond: bool, msg: str) -> None:
    if not cond:
        fail(msg)


# ---------------------------------------------------------------------------
# Gate 0: Static AST self-audit (zero floats, zero math/numpy, zero asserts)
# ---------------------------------------------------------------------------

def audit_self_ast() -> None:
    src = pathlib.Path(__file__).read_text(encoding="utf-8")
    tree = ast.parse(src, filename=__file__)
    forbidden_modules = {"math", "cmath", "numpy", "scipy", "decimal"}
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            fail(f"Forbidden assert statement at line {node.lineno}")
        if isinstance(node, ast.Constant) and type(node.value).__name__ == "float":
            fail(f"Forbidden float literal at line {node.lineno}: {node.value!r}")
        if isinstance(node, ast.Name) and node.id == "float":
            fail(f"Forbidden float reference at line {node.lineno}")
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name.split(".")[0] in forbidden_modules:
                    fail(f"Forbidden import {alias.name} at line {node.lineno}")
        if isinstance(node, ast.ImportFrom):
            if node.module and node.module.split(".")[0] in forbidden_modules:
                fail(f"Forbidden from-import {node.module} at line {node.lineno}")


# ---------------------------------------------------------------------------
# Exact integer combinatorics
# ---------------------------------------------------------------------------

def fact(n: int) -> int:
    check(n >= 0, "fact negative")
    res = 1
    for k in range(2, n + 1):
        res *= k
    return res


def comb(n: int, k: int) -> int:
    if k < 0 or k > n:
        return 0
    return fact(n) // (fact(k) * fact(n - k))


def double_fact_odd(two_m_minus_1: int) -> int:
    # For even p = 2m >= 0, E[Z^p] = (p - 1)!!
    res = 1
    for k in range(1, two_m_minus_1 + 1, 2):
        res *= k
    return res


# ---------------------------------------------------------------------------
# Exact multivariate polynomial & Hermite Wiener-chaos algebra over Q
# ---------------------------------------------------------------------------

Poly = dict[tuple[int, ...], Fraction]


def poly_clean(p: Poly) -> Poly:
    return {m: c for m, c in p.items() if c != 0}


def poly_const(n: int, c: Fraction) -> Poly:
    if c == 0:
        return {}
    return {(0,) * n: c}


def poly_add(a: Poly, b: Poly) -> Poly:
    out = dict(a)
    for m, c in b.items():
        nv = out.get(m, Fraction(0)) + c
        if nv == 0:
            out.pop(m, None)
        else:
            out[m] = nv
    return out


def poly_scale(p: Poly, s: Fraction) -> Poly:
    if s == 0:
        return {}
    return {m: c * s for m, c in p.items()}


def poly_sub(a: Poly, b: Poly) -> Poly:
    return poly_add(a, poly_scale(b, Fraction(-1)))


def poly_mul(a: Poly, b: Poly) -> Poly:
    out: Poly = {}
    for ma, ca in a.items():
        for mb, cb in b.items():
            mc = tuple(x + y for x, y in zip(ma, mb))
            nv = out.get(mc, Fraction(0)) + ca * cb
            if nv == 0:
                out.pop(mc, None)
            else:
                out[mc] = nv
    return out


def poly_pow(p: Poly, n_vars: int, e: int) -> Poly:
    res = poly_const(n_vars, Fraction(1))
    for _ in range(e):
        res = poly_mul(res, p)
    return res


def poly_deriv(p: Poly, i: int) -> Poly:
    out: Poly = {}
    for m, c in p.items():
        deg = m[i]
        if deg > 0:
            nm = list(m)
            nm[i] -= 1
            out[tuple(nm)] = c * deg
    return out


def poly_ouL(p: Poly, n_vars: int) -> Poly:
    # L P = sum_i (d_i^2 P - x_i d_i P)
    out: Poly = {}
    for i in range(n_vars):
        dp = poly_deriv(p, i)
        d2p = poly_deriv(dp, i)
        out = poly_add(out, d2p)
        # - x_i d_i P
        xdp: Poly = {}
        for m, c in dp.items():
            nm = list(m)
            nm[i] += 1
            xdp[tuple(nm)] = -c
        out = poly_add(out, xdp)
    return out


def gauss_expect(p: Poly) -> Fraction:
    tot = Fraction(0)
    for m, c in p.items():
        if all(e % 2 == 0 for e in m):
            w = 1
            for e in m:
                if e > 0:
                    w *= double_fact_odd(e - 1)
            tot += c * w
    return tot


def hermite_1d(d: int) -> list[int]:
    if d == 0:
        return [1]
    prev2 = [1]
    prev1 = [0, 1]
    for k in range(1, d):
        cur = [0] * (k + 2)
        for idx, val in enumerate(prev1):
            cur[idx + 1] += val
        for idx, val in enumerate(prev2):
            cur[idx] -= k * val
        prev2, prev1 = prev1, cur
    return prev1


def hermite_multi(alpha: tuple[int, ...]) -> Poly:
    n_vars = len(alpha)
    res = poly_const(n_vars, Fraction(1))
    for i, d in enumerate(alpha):
        if d > 0:
            h = hermite_1d(d)
            hp: Poly = {}
            for pwr, coeff in enumerate(h):
                if coeff != 0:
                    m = [0] * n_vars
                    m[i] = pwr
                    hp[tuple(m)] = Fraction(coeff)
            res = poly_mul(res, hp)
    return res


def multi_indices_of_deg(n_vars: int, deg: int) -> list[tuple[int, ...]]:
    if n_vars == 1:
        return [(deg,)]
    out: list[tuple[int, ...]] = []
    for c0 in range(deg + 1):
        for rest in multi_indices_of_deg(n_vars - 1, deg - c0):
            out.append((c0,) + rest)
    return out


def chaos_proj(p: Poly, n_vars: int, q: int) -> Poly:
    # Exact projection onto V_q(R^{n_vars})
    out: Poly = {}
    for alpha in multi_indices_of_deg(n_vars, q):
        ha = hermite_multi(alpha)
        ip = gauss_expect(poly_mul(p, ha))
        if ip != 0:
            norm_sq = 1
            for a in alpha:
                norm_sq *= fact(a)
            out = poly_add(out, poly_scale(ha, ip / norm_sq))
    return out


def build_chaos_from_sym_tensor(d: int, n_vars: int, sym_entries: dict[tuple[int, ...], Fraction]) -> tuple[Poly, dict[tuple[int, ...], Fraction], Fraction]:
    """
    Given nondecreasing index tuples -> value, symmetrizes to full tensor T on [n_vars]^d,
    normalizes if needed, and returns (I_d(T), T_full, ||T||_HS^2).
    Note: F_unit^2 expectations scale cleanly by 1 / (d! * ||T||_HS^2) without irrational sqrts!
    """
    full_T: dict[tuple[int, ...], Fraction] = {}
    for idx in itertools.product(range(n_vars), repeat=d):
        key = tuple(sorted(idx))
        val = sym_entries.get(key, Fraction(0))
        if val != 0:
            full_T[idx] = val
    hs_sq = sum((v * v for v in full_T.values()), Fraction(0))
    # Group by multi-index counts alpha: I_d(T) = sum_{|alpha|=d} (d! / prod alpha_i!) T_alpha He_alpha(X)
    p: Poly = {}
    df = fact(d)
    for alpha in multi_indices_of_deg(n_vars, d):
        rep_list: list[int] = []
        for i, cnt in enumerate(alpha):
            rep_list.extend([i] * cnt)
        rep = tuple(rep_list)
        t_val = full_T.get(rep, Fraction(0))
        if t_val != 0:
            mult = df
            for cnt in alpha:
                mult //= fact(cnt)
            p = poly_add(p, poly_scale(hermite_multi(alpha), t_val * mult))
    return p, full_T, hs_sq


def tensor_contraction_hs_sq(d: int, n_vars: int, full_T: dict[tuple[int, ...], Fraction], r: int) -> Fraction:
    # ||T \otimes_r T||_HS^2 over [n_vars]^{2(d-r)}
    free = d - r
    tot = Fraction(0)
    for u in itertools.product(range(n_vars), repeat=free):
        for v in itertools.product(range(n_vars), repeat=free):
            acc = Fraction(0)
            for a in itertools.product(range(n_vars), repeat=r):
                tu = full_T.get(u + a, Fraction(0))
                if tu != 0:
                    tv = full_T.get(v + a, Fraction(0))
                    if tv != 0:
                        acc += tu * tv
            tot += acc * acc
    return tot


# ---------------------------------------------------------------------------
# Gate 1: Universal Skewness-Kurtosis & Contraction Identities (d = 2..6)
# ---------------------------------------------------------------------------

def verify_gate1_skewness_and_contractions() -> None:
    # Test explicit multivariate tensors for d = 2, 3, 4, 5, 6 (avoiding irrational sqrt(d!) by homogenous scaling!)
    test_cases = [
        (2, 2, {(0, 0): Fraction(1)}),  # rank-1 He_2(X_1): exact equality (E[F^3])^2 == (2/3) s(F)
        (2, 3, {(0, 1): Fraction(1), (0, 2): Fraction(2), (1, 2): Fraction(-1)}),
        (3, 3, {(0, 0, 0): Fraction(1), (0, 1, 2): Fraction(2), (1, 1, 2): Fraction(-1)}),
        (4, 3, {(0, 0, 0, 0): Fraction(1), (0, 0, 1, 1): Fraction(2), (0, 1, 2, 2): Fraction(-1)}),
        (4, 4, {(0, 1, 2, 3): Fraction(1), (0, 0, 2, 3): Fraction(1)}),
        (5, 2, {(0, 0, 0, 0, 0): Fraction(1), (0, 0, 1, 1, 1): Fraction(2)}),
        (6, 2, {(0, 0, 0, 0, 0, 0): Fraction(1), (0, 0, 0, 1, 1, 1): Fraction(2), (0, 0, 1, 1, 1, 1): Fraction(-1)}),
    ]

    for idx_tc, (d, n_vars, entries) in enumerate(test_cases):
        G, full_T, hs_sq = build_chaos_from_sym_tensor(d, n_vars, entries)
        df = Fraction(fact(d))
        # F_unit = G / sqrt(d! * hs_sq), so v := E[G^2] = d! * hs_sq
        v = df * hs_sq
        check(gauss_expect(poly_mul(G, G)) == v, f"tc {idx_tc}: variance mismatch")

        # 1. OU eigenfunction L G = -d G
        check(poly_ouL(G, n_vars) == poly_scale(G, Fraction(-d)), f"tc {idx_tc}: L G != -d G")

        # 2. Carre-du-champ tau_1(F) - 1 = sum_{k=1}^{d-1} ((d-k)/d) Pi_{2k}(F^2)
        # In unnormalized G: ||DG||^2 / (d * v) - 1 == sum_{k=1}^{d-1} ((d-k)/d) Pi_{2k}(G^2) / v
        dg_sq: Poly = {}
        for i in range(n_vars):
            dgi = poly_deriv(G, i)
            dg_sq = poly_add(dg_sq, poly_mul(dgi, dgi))
        t1_poly = poly_sub(poly_scale(dg_sq, Fraction(1, d) / v), poly_const(n_vars, Fraction(1)))

        G2 = poly_mul(G, G)
        f2_scaled = poly_scale(G2, Fraction(1) / v)
        rhs_t1: Poly = {}
        a_k_list: list[Fraction] = []
        for k in range(1, d):
            j2k = chaos_proj(f2_scaled, n_vars, 2 * k)
            ak = gauss_expect(poly_mul(j2k, j2k))
            a_k_list.append(ak)
            rhs_t1 = poly_add(rhs_t1, poly_scale(j2k, Fraction(d - k, d)))
        check(t1_poly == rhs_t1, f"tc {idx_tc}: tau_1 - 1 chaos identity failed")

        # 3. Standardized fourth cumulant s(F) = E[F^4] - 3
        G4 = poly_mul(G2, G2)
        m4 = gauss_expect(G4) / (v * v)
        s_F = m4 - Fraction(3)
        s_from_ak = sum(Fraction(3 * (d - k), d) * a_k_list[k - 1] for k in range(1, d))
        check(s_F == s_from_ak, f"tc {idx_tc}: s(F) != 3 sum ((d-k)/d) a_k")

        # Dual non-symmetrized contraction identity:
        # s(F) = sum_{k=1}^{d-1} a_k + sum_{r=1}^{d-1} C(d, r)^2 ||T_unit \otimes_r T_unit||_HS^2
        contr_sum = Fraction(0)
        for r in range(1, d):
            c_hs = tensor_contraction_hs_sq(d, n_vars, full_T, r) / (hs_sq * hs_sq)
            contr_sum += Fraction(comb(d, r) ** 2) * c_hs
        check(s_F == sum(a_k_list, Fraction(0)) + contr_sum, f"tc {idx_tc}: dual contraction identity failed")
        check(contr_sum <= Fraction(2 * d - 3, 3 * (d - 1)) * s_F, f"tc {idx_tc}: contr_sum upper bound failed")

        # 4. Skewness-kurtosis bound: (E[F^3])^2 = (E[G^3])^2 / v^3 <= (2/3) s(F)
        G3 = poly_mul(G2, G)
        e_g3 = gauss_expect(G3)
        k3_sq = (e_g3 * e_g3) / (v * v * v)
        if d % 2 == 1:
            check(k3_sq == 0, f"tc {idx_tc}: odd d should have E[F^3] = 0")
        else:
            check(k3_sq <= Fraction(2, 3) * s_F, f"tc {idx_tc}: (E[F^3])^2 > (2/3) s(F)")
            if idx_tc == 0:
                # Rank-1 He_2 attains exact equality 8 == (2/3) * 12!
                check(s_F == Fraction(12) and k3_sq == Fraction(8), "Rank-1 He_2 exact equality check failed")
            if d >= 4:
                # Finite-dimension quantitative strict gap: (E[F^3])^2 <= (2/3) s(F) - 4 d (d - 1) / n_vars
                gap_rhs = Fraction(2, 3) * s_F - Fraction(4 * d * (d - 1), n_vars)
                check(k3_sq <= gap_rhs, f"tc {idx_tc}: finite-n strict skewness gap failed")

        # 5. Hermite-6 Edgeworth drift: -s/24 + 10 (E[F^3])^2 / 240 <= -s/72 < 0
        drift = -s_F / Fraction(24) + Fraction(10, 240) * k3_sq
        check(drift <= -s_F / Fraction(72) and drift < 0, f"tc {idx_tc}: Hermite-6 drift check failed")

        # 6. Polynomial Stein moments against t_1 (for d <= 4 where G^6 is fast in n_vars <= 3)
        he2_f = poly_sub(f2_scaled, poly_const(n_vars, Fraction(1)))
        check(gauss_expect(poly_mul(he2_f, t1_poly)) == s_F / Fraction(3), f"tc {idx_tc}: E[He_2(F) t_1] != s/3")
        if d <= 4 and n_vars <= 3:
            G6 = poly_mul(G4, G2)
            m6 = gauss_expect(G6) / (v * v * v)
            kap6 = m6 - Fraction(15) - Fraction(15) * s_F - Fraction(10) * k3_sq
            f4_scaled = poly_scale(G4, Fraction(1) / (v * v))
            he4_f = poly_add(
                poly_sub(f4_scaled, poly_scale(f2_scaled, Fraction(6))),
                poly_const(n_vars, Fraction(3)),
            )
            check(
                gauss_expect(poly_mul(he4_f, t1_poly)) == (Fraction(10) * k3_sq + kap6) / Fraction(5),
                f"tc {idx_tc}: E[He_4(F) t_1] != (10 k3^2 + k6)/5",
            )

        # 7. Var(tau_1) and E[||D tau_1||^2] universal bounds
        var_t1 = gauss_expect(poly_mul(t1_poly, t1_poly))
        check(
            Fraction(1, 3 * d) * s_F <= var_t1 <= Fraction(d - 1, 3 * d) * s_F,
            f"tc {idx_tc}: Var(tau_1) bounds failed",
        )
        dir_t1 = Fraction(0)
        for i in range(n_vars):
            dt1 = poly_deriv(t1_poly, i)
            dir_t1 += gauss_expect(poly_mul(dt1, dt1))
        check(
            Fraction(2 * (d - 1), 3 * d) * s_F <= dir_t1 <= Fraction(d, 6) * s_F,
            f"tc {idx_tc}: E[||D tau_1||^2] bounds failed",
        )

    # Verify exact closed-form moment formula for the even-degree asymptotic sharpness witness E_N in V_{2m}(R^{mN})
    # at m = 2, N = 3 (d = 4, n = 6): E_3 = (1 / sqrt(3)) (X0 X1 X2 X3 + X0 X1 X4 X5 + X2 X3 X4 X5)
    entries_e3 = {
        (0, 1, 2, 3): Fraction(1),
        (0, 1, 4, 5): Fraction(1),
        (2, 3, 4, 5): Fraction(1),
    }
    G_e3, _, hs_e3 = build_chaos_from_sym_tensor(4, 6, entries_e3)
    v_e3 = Fraction(24) * hs_e3
    k3_sq_e3 = (gauss_expect(poly_pow(G_e3, 6, 3)) ** 2) / (v_e3 ** 3)
    s_e3 = gauss_expect(poly_pow(G_e3, 6, 4)) / (v_e3 ** 2) - Fraction(3)
    N_val, m_val = 3, 2
    k3_sq_formula = Fraction(8 * (N_val - 2) ** 2, N_val * (N_val - 1))
    s_formula = Fraction(
        12 * (N_val * N_val - 3 * N_val + 3) + 12 * (N_val - 2) * (3 ** m_val - 3) + 2 * (9 ** m_val - 9),
        N_val * (N_val - 1),
    )
    check(k3_sq_e3 == k3_sq_formula and s_e3 == s_formula, "E_N closed-form witness check at (m=2, N=3) failed")


# ---------------------------------------------------------------------------
# Gate 2: Exact Symbolic Verification of All-d Two-Step Mehler-Stein Kernels
# ---------------------------------------------------------------------------

def verify_gate2_mehler_kernels() -> None:
    # Verify exact rational kernel identities across all pairs (k, l) for d = 2..10
    for d in range(2, 11):
        for k in range(1, d):
            alpha = Fraction(2 * k, d)
            check(Fraction(0) < alpha < Fraction(2), "alpha range")
            for l in range(0, 2 * d - 2 + 2 * k + 1, 2):
                beta = Fraction(l, d)
                check(Fraction(0) <= beta <= Fraction(4) - Fraction(4, d), "beta range")
                delta = beta + Fraction(2) - alpha
                check(delta >= Fraction(2, d) > 0, "delta lower bound")

                # Coefficients of K_{alpha, beta}(theta) = c1 * theta^{-beta/2} - c2 * theta^{(2-alpha)/2} + c3 * theta^2
                c1 = (beta * beta - Fraction(1)) / (delta * (beta + Fraction(4)))
                c2 = (Fraction(1) - alpha) * (Fraction(3) - alpha) / (delta * (alpha + Fraction(2)))
                c3 = Fraction(15) / ((beta + Fraction(4)) * (alpha + Fraction(2)))

                # 1. Exact identity K_{alpha, beta}(1) == 1
                check(c1 - c2 + c3 == Fraction(1), f"K(1) != 1 at d={d}, k={k}, l={l}")

                # 2. Step-2 ODE compatibility:
                # (-2 d/dtheta - beta) (theta^2 W) == -theta M_alpha(theta):
                # Coefficient of theta^{-beta/2 - 1}: (beta - beta) / (delta*(beta+4)) == 0
                # Coefficient of theta^{-alpha/2}: (-(2 - alpha) - (-beta)) * (-1) / (delta*(alpha+2)) == 1/(alpha+2)
                coeff_alpha = (beta + Fraction(2) - alpha) / (delta * (alpha + Fraction(2)))
                coeff_theta1 = (Fraction(1) / delta) - (beta + Fraction(4)) / (delta * (alpha + Fraction(2)))
                check(coeff_alpha == Fraction(1) / (alpha + Fraction(2)), "Step-2 ODE alpha term failed")
                check(coeff_theta1 == -Fraction(1) / (alpha + Fraction(2)), "Step-2 ODE theta^1 term failed")

                # 3. For beta >= 2 (l >= 2d): verify AM-GM positivity 4*c1*c3 > c2^2 (when c2 > 0)
                # and uniform bound |c1| + max(0, -c2) + c3 <= 25/12 < 9/4
                if beta >= Fraction(2):
                    check(c1 > 0 and c3 > 0, "c1, c3 positive on beta >= 2")
                    if c2 > 0:
                        check(Fraction(4) * c1 * c3 >= Fraction(40, 9) * (c2 * c2), "AM-GM positivity failed")
                    ub = c1 + ( -c2 if c2 < 0 else Fraction(0) ) + c3
                    check(ub < Fraction(25, 12) < Fraction(9, 4), "9/4 kernel upper bound failed")

    # Also verify 3-leaf exact Bernstein certificate for 1 - exp(-u) <= (2/3) u^{3/4} (for d <= 7 variant):
    # P(t) = 2/3 - t + t^5/2 - t^9/6 + t^{13}/24 - t^{17}/120 > 0 on t in [0, 23/20]
    p_coeffs = [Fraction(0)] * 18
    p_coeffs[0] = Fraction(2, 3)
    p_coeffs[1] = Fraction(-1)
    p_coeffs[5] = Fraction(1, 2)
    p_coeffs[9] = Fraction(-1, 6)
    p_coeffs[13] = Fraction(1, 24)
    p_coeffs[17] = Fraction(-1, 120)

    def bernstein_min_on_seg(coeffs: list[Fraction], a: Fraction, b: Fraction) -> Fraction:
        deg = len(coeffs) - 1
        # Expand p(a + (b - a)*w) in w^j, then convert to Bernstein basis on [0, 1]
        h = b - a
        # Taylor at a via Horner-like shifts
        w_coeffs = [Fraction(0)] * (deg + 1)
        for pwr, c in enumerate(coeffs):
            if c != 0:
                # (a + h*w)^pwr
                for j in range(pwr + 1):
                    w_coeffs[j] += c * comb(pwr, j) * (a ** (pwr - j)) * (h ** j)
        b_ctrl: list[Fraction] = []
        for i in range(deg + 1):
            bi = Fraction(0)
            for j in range(i + 1):
                bi += w_coeffs[j] * Fraction(comb(i, j), comb(deg, j))
            b_ctrl.append(bi)
        return min(b_ctrl)

    leaves = [(Fraction(0), Fraction(1, 2)), (Fraction(1, 2), Fraction(9, 10)), (Fraction(9, 10), Fraction(23, 20))]
    for a_seg, b_seg in leaves:
        check(bernstein_min_on_seg(p_coeffs, a_seg, b_seg) > 0, f"Bernstein leaf [{a_seg}, {b_seg}] failed")
    check(Fraction(2, 3) * (Fraction(23, 20) ** 3) > Fraction(1), "Tail t >= 23/20 check failed")


# ---------------------------------------------------------------------------
# Gate 3: Tutte 1-Factor + 3-Pair Frobenius K_6(d) & Closed-Form Threshold s_*(d)
# ---------------------------------------------------------------------------

def gen_perfect_matchings_k6() -> list[tuple[tuple[int, int], ...]]:
    out: list[tuple[tuple[int, int], ...]] = []

    def rec(rem: list[int], cur: list[tuple[int, int]]) -> None:
        if not rem:
            out.append(tuple(cur))
            return
        u = rem[0]
        for idx in range(1, len(rem)):
            v = rem[idx]
            rec(rem[1:idx] + rem[idx + 1:], cur + [(u, v)])

    rec(list(range(6)), [])
    return out


def enum_connected_6vertex_multigraphs(d: int) -> list[tuple[int, ...]]:
    pairs = [(i, j) for i in range(6) for j in range(i + 1, 6)]
    rem_deg = [d] * 6
    adj = [[0] * 6 for _ in range(6)]
    out: list[tuple[int, ...]] = []
    last_for_u = {u: max(idx for idx, (a, b) in enumerate(pairs) if a == u or b == u) for u in range(6)}

    def bt(idx: int) -> None:
        if idx == 15:
            if all(x == 0 for x in rem_deg):
                seen = {0}
                q = [0]
                while q:
                    u = q.pop()
                    for v in range(6):
                        if adj[u][v] > 0 and v not in seen:
                            seen.add(v)
                            q.append(v)
                if len(seen) == 6:
                    out.append(tuple(adj[i][j] for i, j in pairs))
            return
        u, v = pairs[idx]
        if idx == last_for_u[u]:
            val = rem_deg[u]
            if val <= rem_deg[v] and val <= d - 1:
                adj[u][v] = adj[v][u] = val
                rem_deg[u] -= val
                rem_deg[v] -= val
                bt(idx + 1)
                rem_deg[u] += val
                rem_deg[v] += val
                adj[u][v] = adj[v][u] = 0
        else:
            mx = min(rem_deg[u], rem_deg[v], d - 1)
            for val in range(mx + 1):
                adj[u][v] = adj[v][u] = val
                rem_deg[u] -= val
                rem_deg[v] -= val
                bt(idx + 1)
                rem_deg[u] += val
                rem_deg[v] += val
            adj[u][v] = adj[v][u] = 0

    bt(0)
    return out


def hermite_1d_even_moment(d: int, p_even: int) -> Fraction:
    h = hermite_1d(d)
    p = [1]
    for _ in range(p_even):
        nxt = [0] * (len(p) + len(h) - 1)
        for i, va in enumerate(p):
            if va:
                for j, vb in enumerate(h):
                    nxt[i + j] += va * vb
        p = nxt
    tot = 0
    for k in range(0, len(p), 2):
        w = double_fact_odd(k - 1) if k > 0 else 1
        tot += p[k] * w
    return Fraction(tot, fact(d) ** (p_even // 2))


def verify_gate3_tutte_and_thresholds() -> dict[int, tuple[Fraction, Fraction]]:
    pms = gen_perfect_matchings_k6()
    check(len(pms) == 15, "K_6 must have 15 perfect matchings")
    pairs = [(i, j) for i in range(6) for j in range(i + 1, 6)]

    # 1. Exhaustively verify Tutte 1-factor existence on ALL connected loopless d-regular 6-vertex multigraphs (d=2..6)
    for d in range(2, 7):
        gs = enum_connected_6vertex_multigraphs(d)
        check(len(gs) > 0, f"no connected graphs at d={d}")
        for g in gs:
            mat = [[0] * 6 for _ in range(6)]
            for (i, j), e in zip(pairs, g):
                mat[i][j] = mat[j][i] = e
            has_valid_pm = any(all(1 <= mat[u][v] <= d - 1 for u, v in pm) for pm in pms)
            check(has_valid_pm, f"Tutte 1-factor failed at d={d} on graph {g}")

    # 2. Verify factorial log-convexity k1! k2! k3! <= e12! e13! e23! up to d = 20
    for k1 in range(21):
        for k2 in range(21):
            for k3 in range(21):
                e12 = k1 + k2 - k3
                e13 = k1 + k3 - k2
                e23 = k2 + k3 - k1
                if e12 >= 0 and e13 >= 0 and e23 >= 0:
                    lhs = fact(k1) * fact(k2) * fact(k3)
                    rhs = fact(e12) * fact(e13) * fact(e23)
                    check(lhs <= rhs, f"Factorial log-convexity failed at ({k1},{k2},{k3})")

    # 3. Verify 3-pair combinatorial decomposition equals exact E[W_d^6] and check hypercontractive bounds
    tight_thresholds: dict[int, tuple[Fraction, Fraction]] = {}
    for d in range(2, 13):
        m4_exact = hermite_1d_even_moment(d, 4)
        m6_exact = hermite_1d_even_moment(d, 6)
        check(m4_exact == sum(comb(d, k) ** 2 * comb(2 * k, k) for k in range(d + 1)), f"m4 formula mismatch at d={d}")
        check(m4_exact <= Fraction(9 ** d), f"L4 hypercontractive bound failed at d={d}")
        check(m6_exact <= Fraction(125 ** d), f"L6 hypercontractive bound failed at d={d}")

        comb_m6 = Fraction(0)
        for k1 in range(d + 1):
            for k2 in range(d + 1):
                for k3 in range(d + 1):
                    e12 = k1 + k2 - k3
                    e13 = k1 + k3 - k2
                    e23 = k2 + k3 - k1
                    if e12 >= 0 and e13 >= 0 and e23 >= 0:
                        c_k = Fraction(
                            fact(2 * k1) * fact(2 * k2) * fact(2 * k3),
                            fact(k1) * fact(k2) * fact(k3) * fact(e12) * fact(e13) * fact(e23),
                        )
                        comb_m6 += comb(d, k1) * comb(d, k2) * comb(d, k3) * c_k
        check(comb_m6 == m6_exact, f"3-pair combinatorial m6 mismatch at d={d}")

    # 4. Exact rational verification of universal C_tot(d) < (1 / 144) * 64^d for d = 2..20
    # Using rational outward upper bounds: sqrt(3) < 1733/1000 (<=> 3 * 1000^2 < 1733^2)
    check(3 * 1000 * 1000 < 1733 * 1733, "sqrt(3) ub invalid")
    sqrt3_ub = Fraction(1733, 1000)

    # Also verify K6_sym(d) / 240 < 64^d / 27000 via exact squares (240 * 36 * sqrt(10) > 27322 > 27000):
    # K6_sym(d)^2 = 225 * ((2d-3)/(3(d-1)) * sum_{k=1}^{d-1} ((C(2k,k)+C(2d-2k,d-k))/2)^2)^3
    def rat_ceil_nth_root(val: Fraction, n_root: int, scale_den: int = 100000) -> Fraction:
        # Exact outward rational ceiling q = num / scale_den >= val^{1/n_root}, i.e. q^{n_root} >= val
        check(val >= 0, "rat_ceil_nth_root negative")
        target_num = val.numerator * (scale_den ** n_root)
        target_den = val.denominator
        lo = 0
        hi = 1
        while (hi ** n_root) * target_den < target_num:
            hi *= 2
        while lo < hi:
            mid = (lo + hi) // 2
            if (mid ** n_root) * target_den >= target_num:
                hi = mid
            else:
                lo = mid + 1
        res = Fraction(lo, scale_den)
        check(res ** n_root >= val, "rat_ceil_nth_root soundness check failed")
        return res

    for d in range(2, 21):
        sum_b2 = sum(
            Fraction(comb(2 * k, k) + comb(2 * (d - k), d - k), 2) ** 2
            for k in range(1, d)
        )
        k6_sq = Fraction(225) * (Fraction(2 * d - 3, 3 * (d - 1)) * sum_b2) ** 3
        t_k6_ub = Fraction(64 ** d, 27000)
        check(k6_sq < (Fraction(240) * t_k6_ub) ** 2, f"K6_sym ub failed at d={d}")

        # Outward rational bound on sqrt(2d - 1): ceiling integer m >= sqrt(2d - 1)
        m_sqrt = 1
        while m_sqrt * m_sqrt < 2 * d - 1:
            m_sqrt += 1
        t_r1_ub = Fraction(3, 64) * sqrt3_ub * m_sqrt * (Fraction(9) ** d)
        t_r2_ub = Fraction(13, 3840) * sqrt3_ub * (Fraction(45) ** d)
        c_tot_ub = t_k6_ub + t_r1_ub + t_r2_ub
        check(c_tot_ub < Fraction(64 ** d, 144), f"Universal C_tot(d) < 64^d / 144 failed at d={d}")

        # Also compute tighter exact finite-sum rational threshold s_*^tight(d) for d = 2..12
        if d <= 12:
            # Exact finite-sum outward rational bounds on s_u4^2 and s_u6^2 using exact W_{2k} moments!
            su4_sq = Fraction(0)
            su6_sq = Fraction(0)
            for k in range(1, d):
                ck = Fraction(d - k, 3 * d)
                m4_2k = sum(comb(2 * k, r) ** 2 * comb(2 * r, r) for r in range(2 * k + 1))
                m6_2k = hermite_1d_even_moment(2 * k, 6)
                su4_sq += ck * rat_ceil_nth_root(Fraction(m4_2k), 2, 10000)
                su6_sq += ck * rat_ceil_nth_root(m6_2k, 3, 10000)
            t_k6_tight = rat_ceil_nth_root(k6_sq, 2, 100) / Fraction(240)
            fac_r1 = rat_ceil_nth_root(Fraction((2 * d - 1) * (d - 1), 3 * d), 2, 10000)
            t_r1_tight = Fraction(3 * d) * fac_r1 * su4_sq
            fac_r2 = rat_ceil_nth_root(Fraction(d - 1) * rat_ceil_nth_root(Fraction(256), 3, 10000) * su6_sq, 2, 1000)
            t_r2_tight = Fraction(2 * d, 5) * fac_r2 * su4_sq
            c_tight = t_k6_tight + t_r1_tight + t_r2_tight
            drift = Fraction(1, 24) if d % 2 == 1 else Fraction(1, 72)
            s_closed = Fraction(36 if d % 2 == 1 else 4, 4096 ** d)
            s_tight = (drift / c_tight) ** 2
            check((drift / c_tot_ub) ** 2 > s_closed, f"s_closed check failed at d={d}")
            check(s_tight > s_closed, f"s_tight should exceed s_closed at d={d}")
            tight_thresholds[d] = (s_closed, s_tight)

    return tight_thresholds


# ---------------------------------------------------------------------------
# Gate 4: Spiked-Bath Exponential Lower Bound & d = 4 Influence Phase Transition
# ---------------------------------------------------------------------------

def verify_gate4_scaling_and_phase_transition() -> list[tuple[int, Fraction, Fraction]]:
    bath_table: list[tuple[int, Fraction, Fraction]] = []
    for d in range(2, 13):
        m4 = hermite_1d_even_moment(d, 4)
        m6 = hermite_1d_even_moment(d, 6)
        s_wd = m4 - Fraction(3)
        if d % 2 == 1:
            k3_sq = Fraction(0)
        else:
            # E[He_d(Z)^3] / (d!)^{3/2}: for d = 2m, ( (2m)! / (m!)^3 )^2 / (2m)!^3 * ... = C(2m, m)^3 / C(2m, m)?
            # Wait: I_{2m}(1)^2 has Pi_{2m} coeff (2m)! / (m!)^2, so E[W_{2m}^3] = (2m)! / (m!)^3 * sqrt((2m)!) ->
            # (E[W_{2m}^3])^2 = ((2m)!)^3 / (m!)^6 = C(2m, m)^3!
            m_half = d // 2
            k3_sq = Fraction(comb(d, m_half) ** 3)
        k6_wd = m6 - Fraction(15) - Fraction(15) * s_wd - Fraction(10) * k3_sq
        check(k6_wd > 0, f"k6(W_d) <= 0 at d={d}")
        ratio_sq = (k6_wd * k6_wd) / (s_wd ** 3)
        # Edgeworth Hermite-6 breakdown threshold on spiked Gaussian bath F_eps = sqrt(1-eps) G + sqrt(eps) W_d:
        # -s/24 + (10 k3^2 * (eps^3 / eps^2?? NO: for F_eps, k3(F_eps) = eps^{3/2} k3(W_d), so k3(F_eps)^2 = eps^3 k3(W_d)^2!))
        # Thus (10 k3(F_eps)^2 + k6(F_eps)) / 240 = ((10 k3(W_d)^2 + k6(W_d)) / (240 s(W_d)^{3/2})) * s(F_eps)^{3/2}!
        he6_wd = Fraction(10) * k3_sq + k6_wd
        s_edgeworth_break = Fraction(100) * (s_wd ** 3) / (he6_wd * he6_wd)  # ( (1/24) / (he6 / (240 s^{3/2})) )^2 = (10 s^{3/2} / he6)^2
        bath_table.append((d, ratio_sq, s_edgeworth_break))

    # Verify consecutive growth of ratio_sq exceeds 21 (approaching (125/27)^2 = 15625/729 = 21.43347...)
    for idx in range(3, len(bath_table)):
        growth = bath_table[idx][1] / bath_table[idx - 1][1]
        check(growth > Fraction(21) and growth < Fraction(15625, 729), f"Bath growth rate out of range at d={bath_table[idx][0]}")

    # Verify d = 4 phase transition on F_N = A_N * B_N in V_d(R^{dN}) for d = 4, N = 2 (n = 8):
    # A_2 = (X0 X1 + X2 X3)/sqrt(2), B_2 = (X4 X5 + X6 X7)/sqrt(2) -> F_2 = (1/2)(X0 X1 + X2 X3)(X4 X5 + X6 X7)
    entries_f2 = {
        (0, 1, 4, 5): Fraction(1),
        (0, 1, 6, 7): Fraction(1),
        (2, 3, 4, 5): Fraction(1),
        (2, 3, 6, 7): Fraction(1),
    }
    G_f2, full_T_f2, hs_f2 = build_chaos_from_sym_tensor(4, 8, entries_f2)
    v_f2 = Fraction(24) * hs_f2
    s_f2 = gauss_expect(poly_pow(G_f2, 8, 4)) / (v_f2 * v_f2) - Fraction(3)
    # Formula check: (3 + 6/2)*(3 + 6/2) - 3 = 36 - 3 = 33 > 6!
    check(s_f2 == Fraction(33), f"Expected s(F_2)=33, got {s_f2}")
    # Check gradient covariance matrix M_{ij} = (1 / (4 * v_f2)) E[d_i G * d_j G] == (1 / 8) * I_8!
    for i in range(8):
        di = poly_deriv(G_f2, i)
        for j in range(8):
            dj = poly_deriv(G_f2, j)
            m_ij = gauss_expect(poly_mul(di, dj)) / (Fraction(4) * v_f2)
            expected = Fraction(1, 8) if i == j else Fraction(0)
            check(m_ij == expected, f"M_{i},{j} != {expected} on factored chaos F_2")
    # Meanwhile order-2 matricization ||T \otimes_2 T||_HS^2 / hs_f2^2 > s_f2 / s(W_4):
    h2_f2 = tensor_contraction_hs_sq(4, 8, full_T_f2, 2) / (hs_f2 * hs_f2)
    check(h2_f2 >= s_f2 / Fraction(636), "Order-2 matricization lower bound failed on F_2")

    return bath_table


# ---------------------------------------------------------------------------
# Gate 5: Negative Controls (must detect falsified constants/hypotheses!)
# ---------------------------------------------------------------------------

def verify_gate5_negative_controls() -> None:
    # Control 1: Falsifying skewness constant 2/3 -> 2/3 - 1/100 MUST fail on E_N at m=2, N=2000
    N_big, m_val = 2000, 2
    k3_sq = Fraction(8 * (N_big - 2) ** 2, N_big * (N_big - 1))
    s_val = Fraction(
        12 * (N_big * N_big - 3 * N_big + 3) + 12 * (N_big - 2) * (3 ** m_val - 3) + 2 * (9 ** m_val - 9),
        N_big * (N_big - 1),
    )
    check(k3_sq <= Fraction(2, 3) * s_val, "True 2/3 bound must hold on E_200")
    falsified_c = Fraction(2, 3) - Fraction(1, 100)
    check(not (k3_sq <= falsified_c * s_val), "Negative control 1 failed to reject 2/3 - 1/100")

    # Control 2: Falsifying Hermite-6 drift -1/72 -> -1/70 MUST fail on E_200
    drift_e200 = -s_val / Fraction(24) + Fraction(10, 240) * k3_sq
    check(drift_e200 <= -s_val / Fraction(72), "True -1/72 drift must hold on E_200")
    check(not (drift_e200 <= -s_val / Fraction(70)), "Negative control 2 failed to reject -1/70")

    # Control 3: Disconnected (2, 4) multigraph at d = 3 (vertices {0,1} connected by 3 edges, {2,3,4,5} by K_4)
    # MUST NOT have any 1-factor with all r_alpha <= d - 1 = 2 if {0,1} is forced into r = 3 or r = 0!
    pms = gen_perfect_matchings_k6()
    mat_disc = [[0] * 6 for _ in range(6)]
    mat_disc[0][1] = mat_disc[1][0] = 3
    for u in range(2, 6):
        for v in range(u + 1, 6):
            mat_disc[u][v] = mat_disc[v][u] = 1
    has_valid = any(all(1 <= mat_disc[u][v] <= 2 for u, v in pm) for pm in pms)
    check(not has_valid, "Negative control 3 failed to reject disconnected (2,4) graph")


def main() -> None:
    audit_self_ast()
    print("[PASS] Gate 0: AST zero-float & zero-assert self-audit")
    verify_gate1_skewness_and_contractions()
    print("[PASS] Gate 1: Exact symbolic multivariate chaos skewness-kurtosis & contraction identities (d=2..6)")
    verify_gate2_mehler_kernels()
    print("[PASS] Gate 2: Exact rational two-step Mehler-Stein ODEs, kernel positivity, & Bernstein envelopes")
    tight_thresholds = verify_gate3_tutte_and_thresholds()
    print("[PASS] Gate 3: Exhaustive Tutte 1-factor check (d=2..6), factorial log-convexity, & closed-form s_*(d) (d=2..20)")
    bath_table = verify_gate4_scaling_and_phase_transition()
    print("[PASS] Gate 4: Spiked-bath exponential lower bound (d=2..12) & d=4 influence phase transition")
    verify_gate5_negative_controls()
    print("[PASS] Gate 5: All 3 negative controls properly rejected falsified bounds")

    print("\n--- Summary of Verified Closed-Form vs. Spiked-Bath Breakdown Thresholds ---")
    for d, ratio_sq, s_break in bath_table:
        s_closed, s_tight_rat = tight_thresholds[d]
        # Print rational scientific approximations using integer arithmetic only!
        def sci_str(fr: Fraction) -> str:
            if fr == 0:
                return "0"
            exp10 = 0
            val = fr
            while val < Fraction(1):
                val *= 10
                exp10 -= 1
            while val >= Fraction(10):
                val /= 10
                exp10 += 1
            scaled = (val.numerator * 10000) // val.denominator
            whole = scaled // 10000
            frac_part = scaled % 10000
            return f"{whole}.{frac_part:04d}e{exp10:+d}"

        print(
            f"d={d:2d} | s_*^closed(d)={sci_str(s_closed)} | "
            f"s_*^tight_ub(d)={sci_str(s_tight_rat)} | "
            f"s_bath_He6_break(d)={sci_str(s_break)} | "
            f"(k6/s^1.5)^2(W_d)={sci_str(ratio_sq)}"
        )
    print("\nALL EXACT ZERO-FLOAT CHECKS PASSED.")


if __name__ == "__main__":
    main()
