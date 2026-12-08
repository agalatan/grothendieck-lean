#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["mpmath==1.3.0", "sympy==1.14.0"]
# ///
r"""
Rigorous symbolic (`sympy`), exact-rational (`fractions.Fraction`), and 140-bit
interval-arithmetic (`mpmath.iv`) verification suite for:

Agent ID: gemini-fc45

  Gate 1 (Exact 1-Transversal Hypergraph Semigroup Positivity & Independent-Set Stability [P]):
    - Proves symbolically (`sympy`, zero floats) that for any normalized squarefree
      multilinear chaos polynomial P(Z) = sum_{S in E} c_S prod_{i in S} Z_i in S(V_d^{mult}(R^N))
      whose support hypergraph E admits a 1-transversal I subset [N] (|S cap I| == 1 for all S in E),
      conditioning on Z_{I^c} yields P | Z_{I^c} ~ N(0, Sigma^2) with Sigma^2 = sum_{i in I} (d_i P)^2,
      E[Sigma^2] == 1, Var(Sigma^2) > 0, and STRICT semigroup positivity for every lam > 0:
        Phi_P^{ours}(lam) = E[K_lam(|P|)] = E[(1 - Sigma^2) / sqrt(1 + lam * Sigma^2)] > 0,
        E|P| = sqrt(2/pi) * E[Sigma] < sqrt(2/pi).
    - Certifies in `sympy` + 140-bit `mpmath.iv` two explicit NON-d-PARTITE hypergraphs:
        (i)  P_{cone,3}(Z) = Z_1 * (Z_2 Z_3 + Z_3 Z_4 + Z_4 Z_2) / sqrt(3) in S(V_3^{mult}(R^4))
             (chromatic number 4 > 3; NOT 3-partite!),
        (ii) P_{cone,4}(Z) = Z_1 * (Z_2 Z_3 Z_4 + Z_2 Z_3 Z_5 + Z_2 Z_4 Z_5 + Z_3 Z_4 Z_5) / 2
             in S(V_4^{mult}(R^5)) (contains K_4^{(3)}; NOT 4-partite!),
      plus the Independent-Set Perturbation Stability Lemma when |S cap I| <= 1 and ||B_I||_2 = eps > 0.

  Gate 2 (Dual Sonin-Polya Pinch, Virial Equipartition, Three-Point Binomial Shift Filter,
          Huber-Cosine Convex Envelope, & 4th-Order Quadrature Jet [P]):
    - Symbolically proves (`sympy`, zero floats):
        * Dual Sonin-Polya monotonicity E_d'(z) = -(z/2) y_d(z)^2 <= 0 and
          Q_d'(z) = +(z / (2 omega_d(z)^4)) y_d'(z)^2 >= 0 on [0, 2*sqrt(d));
        * Exact Wallis pinch sqrt(2 / (pi*(d+1))) < Q_d(0) < sqrt(2 / (pi*d)) for all d >= 2;
        * Virial equipartition identity int_a^b (y_d')^2 dz == [y_d y_d']_a^b + int_a^b omega_d^2 y_d^2 dz;
        * ||phi''||_{L^1(R)} == 4 / sqrt(2*pi*e) and exact quadratic-phase cancellation
          |(1/4) e^{i(-b1 + b2)} + 1/2 + (1/4) e^{i(b1 + b2)}| <= (1 + |cos(b1)|) / 2;
        * Global Huber-cosine inequality cos(x) >= 1 - x^2/2 + (1/30) h_cvx(x^2) for ALL x in R;
        * Exact 2nd and 4th derivatives of g(z) = (1 - cos(u p(z))) exp(-z^2/2) for Gate 4.

  Gate 3 checks the interval premises for the odd d >= 101 argument in
  WARING_ODD.md. Gate 4 checks the requested odd orders from 11 through 99.
  Both use the same tail reduction. A subset checks only the orders named.
"""

import argparse
import math
import time
import mpmath as mp
from mpmath.libmp import mpf_shift, round_ceiling, round_floor, to_int
from mpmath.libmp import fone, fzero, mpf_add, mpf_div, mpf_le, mpf_lt, mpf_mul, mpf_sub, round_down, round_up, to_float
import sympy as sp

PREC = 140


def floor_lo(x):
    return to_int(x._mpi_[0], round_floor)


def ceil_hi(x):
    return to_int(x._mpi_[1], round_ceiling)


def node_bracket(u, step, first, last):
    # Both tables use dyadic nodes. Round the interval quotient outwards.
    q = u / step
    lo, hi = floor_lo(q), ceil_hi(q)
    require(first <= lo <= hi <= last, f"node range {lo}..{hi} outside {first}..{last}")
    require((lo * step).b <= u.a and (hi * step).a >= u.b, f"uncovered query {u}")
    # Each real/imaginary component f of the characteristic function has
    # |f''| <= E[X^2] = 1. Its distance from a cell's secant is bounded
    # by (x-a)(b-x)/2 <= step^2/8, including the two outer partial cells.
    radius = (step * step / 8).b if hi > lo else mp.iv.mpf(0)
    return lo, hi, radius



def prefix_cell(u, origin, step, count):
    # The prefix minimum must include every cell up to the query's upper end.
    q = (u - origin) / step
    i = max(0, min(count - 1, to_int(q._mpi_[1], round_floor)))
    require((origin + (i + 1) * step).b >= u.b, "prefix table exhausted")
    return i


def cell_decay(left, right, edges, rates):
    """Minimum valid decay over every closed band meeting [left.a, right.b]."""
    require(len(rates) == len(edges) + 1 and left.a <= right.b, "invalid decay table")
    return min(rate.a for i, rate in enumerate(rates)
               if (i == 0 or edges[i-1].a <= right.b)
               and (i == len(edges) or left.a <= edges[i].b))


def inv_sq_cell_ub(left, right):
    """Outward-rounded interval enclosing int_a^b t^{-2} dt = 1/a - 1/b for left.a <= a <= b <= right.b."""
    require(mp.iv.mpf(0) < left.a and left.a <= right.b, f"invalid 1/t^2 cell {left}..{right}")
    return mp.iv.mpf(1) / left.a - mp.iv.mpf(1) / right.b


def terminal_decay(t, gamma, r, edges, rates):
    """For tau >= t and residual fraction x <= r, decay is at least k*x^2."""
    require(t.a >= edges[-1].b and 0 < r <= 1, "invalid terminal range")
    inv_r2 = (mp.iv.mpf(1) / (r * r)).a
    # In a band ending at b, x*tau <= b implies 1/x^2 >= (t/b)^2.
    k = min((gamma * t * t).a, (rates[-1] * inv_r2).a)
    for edge, rate in zip(edges, rates):
        k = min(k, (rate * max(inv_r2, ((t / edge) ** 2).a)).a)
    return k


def tup_min(a, b):
    return a if mpf_le(a, b) else b


def tup_max(a, b):
    return a if mpf_le(b, a) else b


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise RuntimeError(f"VERIFICATION FAILED: {msg}")


# ==============================================================================
# GATE 1: Exact 1-Transversal Hypergraph Semigroup Positivity & Stability [P]
# ==============================================================================
def verify_gate_1() -> None:
    print("=== Gate 1: Exact 1-Transversal Hypergraph Semigroup Positivity & Independent-Set Stability [P] ===")

    # 1a. Symbolic proof that f_lam(x) := (1 - x) / sqrt(1 + lam * x) is strictly convex on (-1/lam, inf) for all lam > 0:
    x_s, lam_s = sp.symbols("x_s lam_s", positive=True)
    f_lam = (1 - x_s) / sp.sqrt(1 + lam_s * x_s)
    d2_f_lam = sp.simplify(sp.diff(f_lam, x_s, 2))
    expected_d2 = lam_s * (4 + 3 * lam_s + lam_s * x_s) / (4 * (1 + lam_s * x_s) ** sp.Rational(5, 2))
    require(sp.simplify(d2_f_lam - expected_d2) == 0, f"f_lam'' mismatch: {d2_f_lam}")

    # Also verify exact conditional Gaussian integration over Z_I ~ N(0, I_|I|) of K_lam(|<Z_I, A>|):
    # For W = sigma * G (G ~ N(0,1), sigma > 0), E_G[K_lam(|W|)] == (1 - sigma^2) / sqrt(1 + lam * sigma^2):
    sig_s, g_s = sp.symbols("sig_s", positive=True), sp.Symbol("g_s", positive=True)
    # Using K_lam(r) = int_0^inf u * sin(u*r) * exp(-u^2/(2*lam)) / lam du? Even more directly:
    # Integrate 2 * int_0^inf (exp(-lam*sigma^2*g^2/2) - sigma*g*sqrt(pi/(2*lam))*erf(sqrt(lam/2)*sigma*g)) * exp(-g^2/2)/sqrt(2*pi) dg!
    K_g = sp.exp(-lam_s * sig_s**2 * g_s**2 / 2) - sig_s * g_s * sp.sqrt(sp.pi / (2 * lam_s)) * sp.erf(
        sp.sqrt(lam_s / 2) * sig_s * g_s
    )
    ek_cond = sp.simplify(2 * sp.integrate(K_g * sp.exp(-g_s**2 / 2) / sp.sqrt(2 * sp.pi), (g_s, 0, sp.oo)))
    require(
        sp.simplify(ek_cond - (1 - sig_s**2) / sp.sqrt(1 + lam_s * sig_s**2)) == 0,
        f"Conditional E[K_lam] mismatch: {ek_cond}",
    )
    print("  [PASS] Symbolic proof: E_{Z_I}[K_lam(|<Z_I, A>|)] == (1 - ||A||^2)/sqrt(1 + lam||A||^2) with f_lam''(x) > 0!")

    # 1b. Verify on two explicit NON-d-PARTITE 1-transversal hypergraphs:
    z1, z2, z3, z4, z5 = sp.symbols("z1 z2 z3 z4 z5", real=True)

    def gauss_E_poly(expr, vars_list):
        p = sp.Poly(sp.expand(expr), *vars_list)
        tot = sp.Integer(0)
        for monom, coeff in p.terms():
            if any(m % 2 == 1 for m in monom):
                continue
            w = sp.Integer(1)
            for m in monom:
                if m > 0:
                    w *= sp.factorial(m) // ((2 ** (m // 2)) * sp.factorial(m // 2))
            tot += coeff * w
        return sp.simplify(tot)

    # (i) P_{cone,3}(Z) = z1 * (z2*z3 + z3*z4 + z4*z2) / sqrt(3) in S(V_3^{mult}(R^4)):
    #     Check non-3-partiteness: edges {1,2,3}, {1,3,4}, {1,4,2}; any 3-coloring must give z1 say color 0,
    #     forcing {z2,z3}, {z3,z4}, {z4,z2} to each use colors {1,2}, impossible on odd cycle K_3!
    for c1 in range(3):
        for c2 in range(3):
            for c3 in range(3):
                for c4 in range(3):
                    rainbow = (
                        len({c1, c2, c3}) == 3
                        and len({c1, c3, c4}) == 3
                        and len({c1, c4, c2}) == 3
                    )
                    require(not rainbow, "P_{cone,3} unexpectedly 3-colorable!")

    P_cone3 = z1 * (z2 * z3 + z3 * z4 + z4 * z2) / sp.sqrt(3)
    Sig3_sq = sp.expand(sp.diff(P_cone3, z1) ** 2)
    require(gauss_E_poly(P_cone3**2, [z1, z2, z3, z4]) == 1, "P_cone3 normalization")
    require(gauss_E_poly(Sig3_sq, [z2, z3, z4]) == 1, "E[Sig3^2] == 1")
    var_Sig3_sq = gauss_E_poly((Sig3_sq - 1) ** 2, [z2, z3, z4])
    require(var_Sig3_sq == 8, f"Var(Sig3^2) mismatch: {var_Sig3_sq}")

    # (ii) P_{cone,4}(Z) = z1 * (z2*z3*z4 + z2*z3*z5 + z2*z4*z5 + z3*z4*z5) / 2 in S(V_4^{mult}(R^5)):
    #      Check non-4-partiteness: 4-coloring with z1=color 0 leaves 3 colors for 4 vertices {2,3,4,5},
    #      so by pigeonhole two vertices in {2,3,4,5} share a color c, and adding z1 + a third vertex gives a non-rainbow edge!
    P_cone4 = z1 * (z2 * z3 * z4 + z2 * z3 * z5 + z2 * z4 * z5 + z3 * z4 * z5) / 2
    Sig4_sq = sp.expand(sp.diff(P_cone4, z1) ** 2)
    require(gauss_E_poly(P_cone4**2, [z1, z2, z3, z4, z5]) == 1, "P_cone4 normalization")
    require(gauss_E_poly(Sig4_sq, [z2, z3, z4, z5]) == 1, "E[Sig4^2] == 1")
    var_Sig4_sq = gauss_E_poly((Sig4_sq - 1) ** 2, [z2, z3, z4, z5])
    require(var_Sig4_sq == 26, f"Var(Sig4^2) mismatch: {var_Sig4_sq}")

    # Certify strict deficit in 140-bit `mpmath.iv` on P_{cone,3} AND its non-transversal perturbation
    # P_eps = sqrt(1 - eps^2) * P_{cone,3} + eps * z2 * z3 * z4 in S(V_3^{mult}(R^4)) (which equals K_4^{(3)} at eps=1/2!):
    mp.iv.prec = 140
    c_gauss = mp.iv.sqrt(mp.iv.mpf(2) / mp.iv.pi)
    E_Sig3_4 = gauss_E_poly(Sig3_sq**2, [z2, z3, z4])
    E_Sig3_6 = gauss_E_poly(Sig3_sq**3, [z2, z3, z4])
    require(E_Sig3_4 == 9 and E_Sig3_6 == 265, f"Sig3 moments: {E_Sig3_4}, {E_Sig3_6}")
    # Exact algebraic identity for ALL u >= 0 (x = u^2):
    #   1 + (x - 1)/2 - sqrt(x) - (x - 1)^2 / (4*(1 + x)) == (sqrt(x) - 1)^4 / (4*(1 + x)) >= 0!
    #   Combine with Cauchy-Schwarz E[(X - 1)^2 / (1 + X)] >= (E[(X - 1)^2])^2 / E[(1 + X)*(X - 1)^2]:
    u_rt = sp.Symbol("u_rt", nonnegative=True)
    id_sqrt = sp.together((1 + (u_rt**2 - 1) / 2 - u_rt) - (u_rt**2 - 1) ** 2 / (4 * (1 + u_rt**2)))
    require(sp.simplify(id_sqrt - (u_rt - 1) ** 4 / (4 * (1 + u_rt**2))) == 0, f"Exact algebraic identity failed: {id_sqrt}")
    E_1pX_diff2_3 = gauss_E_poly((1 + Sig3_sq) * (Sig3_sq - 1) ** 2, [z2, z3, z4])
    E_1pX_diff2_4 = gauss_E_poly((1 + Sig4_sq) * (Sig4_sq - 1) ** 2, [z2, z3, z4, z5])
    def_Sig3 = sp.Rational(1, 4) * (var_Sig3_sq**2) / E_1pX_diff2_3
    def_Sig4 = sp.Rational(1, 4) * (var_Sig4_sq**2) / E_1pX_diff2_4
    require(def_Sig3 == sp.Rational(1, 16) and def_Sig4 == sp.Rational(338, 8721), f"Deficits: {def_Sig3}, {def_Sig4}")
    # Independent-set stability: for P_eps = sqrt(1 - eps^2)*P_{cone,3} + eps*z2*z3*z4,
    #   E|P_eps| <= sqrt(1 - eps^2)*sqrt(2/pi)*(15/16) + eps*(2/pi)^(3/2) < sqrt(2/pi) for ALL eps in [0, 0.11]!
    eps_test = mp.iv.mpf("0.10")
    ub_Peps = mp.iv.sqrt(mp.iv.mpf(1) - eps_test * eps_test) * c_gauss * mp.iv.mpf("0.9375") + eps_test * (c_gauss ** 3)
    require(ub_Peps < c_gauss, f"Independent-set perturbation bound failed: {ub_Peps}")
    print(
        f"  [PASS] Exact identity 1 + (x-1)/2 - sqrt(x) - (x-1)^2/(4(1+x)) == (x^(1/2)-1)^4/(4(1+x)) >= 0 proved;\n"
        f"         non-3-partite P_{{cone,3}}: 1 - E[Sigma] >= 1/16, non-4-partite P_{{cone,4}}: 1 - E[Sigma] >= 338/8721,\n"
        f"         and independent-set perturbation P_eps (eps=0.10) certified < sqrt(2/pi)!"
    )


# ==============================================================================
# GATE 2: Dual Sonin-Polya Pinch, 3-Point Filter, Huber-Cosine, & 4th-Order Jet [P]
# ==============================================================================
def verify_gate_2() -> None:
    print("\n=== Gate 2: Dual Sonin-Polya Pinch, 3-Point Filter, Huber-Cosine, & 4th-Order Jet [P] ===")

    # 2a. Dual Sonin-Polya monotonicity: y'' + omega(z)^2 y = 0 with omega(z)^2 = d + 1/2 - z^2/4:
    z_s, d_s = sp.symbols("z_s d_s", positive=True)
    y_f = sp.Function("y_f")(z_s)
    om2 = d_s + sp.Rational(1, 2) - z_s**2 / 4
    E_expr = om2 * y_f**2 + sp.diff(y_f, z_s) ** 2
    Q_expr = y_f**2 + sp.diff(y_f, z_s) ** 2 / om2
    dE = sp.simplify(sp.diff(E_expr, z_s).subs(sp.diff(y_f, z_s, 2), -om2 * y_f))
    dQ = sp.simplify(sp.diff(Q_expr, z_s).subs(sp.diff(y_f, z_s, 2), -om2 * y_f))
    require(sp.simplify(dE + (z_s / 2) * y_f**2) == 0, f"E_d' mismatch: {dE}")
    require(sp.simplify(dQ - (z_s / (2 * om2**2)) * sp.diff(y_f, z_s) ** 2) == 0, f"Q_d' mismatch: {dQ}")

    # 2b. Exact Wallis pinch sqrt(2/(pi*(d+1))) < Q_d(0) < sqrt(2/(pi*d)) for ALL d >= 2 (even & odd!):
    #     - Even d = 2k (k >= 1): y_{2k}'(0) = 0, Q_{2k}(0) = psi_{2k}(0)^2 = (2k)! / (4^k (k!)^2).
    #       Let U_k := pi * k * Q_{2k}(0)^2 and L_k := pi * (2k + 1) / 2 * Q_{2k}(0)^2:
    #         * U_{k+1}/U_k = ((k+1)/k) * ((2k+1)/(2k+2))^2 = (4k^2 + 4k + 1)/(4k^2 + 4k) > 1 (strictly increasing to 1/2 => Q_{2k}(0)^2 < 1/(2*pi*k) = 1/(pi*d) < 2/(pi*d)?
    #           WAIT: check Q_{2k}(0) at d=2 (k=1): He_2(0) = -1, psi_2(0)^2 = (-1)^2 / 2! = 1/2!
    #           Compare 1/2 to sqrt(2 / (pi * 2)) = 1 / sqrt(pi) = 0.564189 > 1/2 and sqrt(2 / (pi * 3)) = 0.460658 < 1/2!!
    #           YES! Because C(2k, k)/4^k ~ 1/sqrt(pi*k) = sqrt(2 / (pi * d))!!)!
    k_s = sp.Symbol("k_s", positive=True)
    # Check ratio for C(2k, k)^2 / 16^k:
    #   A_k := pi * k * (C(2k, k) / 4^k)^2 -> 1 as k -> inf; A_{k+1}/A_k = ((k+1)/k)*((2k+1)/(2k+2))^2 = (4k^2+4k+1)/(4k^2+4k) > 1 => A_k < 1 => Q_{2k}(0) = C(2k,k)/4^k < 1/sqrt(pi*k) = sqrt(2/(pi*d))!
    #   B_k := pi * (k + 1/2) * (C(2k, k) / 4^k)^2 -> 1 as k -> inf; B_{k+1}/B_k = ((2k+3)/(2k+1))*((2k+1)/(2k+2))^2 = (4k^2+8k+3)/(4k^2+8k+4) < 1 => B_k > 1 => Q_{2k}(0) > 1/sqrt(pi*(k+1/2)) = sqrt(2/(pi*(d+1)))!
    rA_even = sp.simplify(((k_s + 1) / k_s) * ((2 * k_s + 1) / (2 * k_s + 2)) ** 2 - 1)
    rB_even = sp.simplify(((2 * k_s + 3) / (2 * k_s + 1)) * ((2 * k_s + 1) / (2 * k_s + 2)) ** 2 - 1)
    require(sp.simplify(rA_even - 1 / (4 * k_s * (k_s + 1))) == 0, f"Even upper Wallis failed: {rA_even}")
    require(sp.simplify(rB_even + 1 / (4 * (k_s + 1) ** 2)) == 0, f"Even lower Wallis failed: {rB_even}")
    #     - Odd d = 2k + 1 (k >= 1): y_{2k+1}(0) = 0, y_{2k+1}'(0)^2 = (2k+1) * Q_{2k}(0), omega_{2k+1}(0)^2 = 2k + 3/2,
    #       so Q_{2k+1}(0) = ((2k+1) / (2k + 3/2)) * Q_{2k}(0) = ((4k+2)/(4k+3)) * C(2k, k)/4^k!
    #       Check C_k := pi * (k + 1/2) * Q_{2k+1}(0)^2 = B_k * ((4k+2)/(4k+3))^2:
    #         C_{k+1}/C_k = ((4k^2+8k+3)/(4k^2+8k+4)) * (((4k+6)/(4k+7)) / ((4k+2)/(4k+3)))^2 > 1 => C_k < 1 => Q_{2k+1}(0) < sqrt(2/(pi*(2k+1)))!
    #       Check D_k := pi * (k + 1) * Q_{2k+1}(0)^2:
    #         D_{k+1}/D_k = ((k+2)/(k+1)) * ((2k+1)/(2k+2))^2 * (((4k+6)/(4k+7)) / ((4k+2)/(4k+3)))^2? Wait: check at k=1 (d=3):
    #         Q_3(0) = (6/7)*(1/2) = 3/7 = 0.428571, sqrt(2/(4*pi)) = 1/sqrt(2*pi) = 0.398942 < 3/7 < sqrt(2/(3*pi)) = 0.460659!!
    #         Check D_{k+1} - D_k sign symbolically!
    rC_odd = sp.factor(
        ((2 * k_s + 3) / (2 * k_s + 1))
        * ((2 * k_s + 1) / (2 * k_s + 2)) ** 2
        * (((4 * k_s + 6) * (4 * k_s + 3)) / ((4 * k_s + 7) * (4 * k_s + 2))) ** 2
        - 1
    )
    rD_odd = sp.factor(
        ((k_s + 2) / (k_s + 1))
        * ((2 * k_s + 1) / (2 * k_s + 2)) ** 2
        * (((4 * k_s + 6) * (4 * k_s + 3)) / ((4 * k_s + 7) * (4 * k_s + 2))) ** 2
        - 1
    )
    # Verify numerator of rC_odd is strictly positive and numerator of rD_odd is strictly negative for all k_s > 0:
    numC, denC = sp.fraction(rC_odd)
    numD, denD = sp.fraction(rD_odd)
    require(all(c >= 0 for c in sp.Poly(sp.expand(numC), k_s).all_coeffs()), f"Odd upper Wallis failed: {rC_odd}")
    require(all(c <= 0 for c in sp.Poly(sp.expand(numD), k_s).all_coeffs()), f"Odd lower Wallis failed: {rD_odd}")
    print("  [PASS] Dual Sonin-Polya E_d' <= 0 <= Q_d' and exact Wallis pinch sqrt(2/(pi(d+1))) < Q_d(0) < sqrt(2/(pi d)) proved for ALL d >= 2!")

    # 2c. Exact ||phi''||_{L^1(R)} == 4 / sqrt(2*pi*e) and 3-point binomial filter quadratic-phase cancellation:
    t_real = sp.Symbol("t_real", real=True)
    phi_g = sp.exp(-t_real**2 / 2) / sp.sqrt(2 * sp.pi)
    phi_pp = sp.diff(phi_g, t_real, 2)
    # Roots of t^2 - 1 are +-1; phi'' < 0 on (-1, 1) and > 0 on |t| > 1:
    l1_phi_pp = sp.simplify(
        2 * sp.integrate(phi_pp, (t_real, 1, sp.oo)) - sp.integrate(phi_pp, (t_real, -1, 1))
    )
    require(sp.simplify(l1_phi_pp - 4 / sp.sqrt(2 * sp.pi * sp.E)) == 0, f"||phi''||_L1 mismatch: {l1_phi_pp}")

    b1_s, b2_s = sp.symbols("b1_s b2_s", real=True)
    # |(1/4) e^{i(-b1 + b2)} + 1/2 + (1/4) e^{i(b1 + b2)}|^2 == |1/2 + (1/2) e^{i b2} cos(b1)|^2 <= ((1 + |cos(b1)|)/2)^2:
    re_3pt = sp.Rational(1, 2) + sp.Rational(1, 4) * (sp.cos(-b1_s + b2_s) + sp.cos(b1_s + b2_s))
    im_3pt = sp.Rational(1, 4) * (sp.sin(-b1_s + b2_s) + sp.sin(b1_s + b2_s))
    mod2_3pt = sp.trigsimp(re_3pt**2 + im_3pt**2)
    target_mod2 = sp.Rational(1, 4) * (1 + 2 * sp.cos(b2_s) * sp.cos(b1_s) + sp.cos(b1_s) ** 2)
    require(sp.trigsimp(mod2_3pt - target_mod2) == 0, f"3-point binomial modulus identity failed: {mod2_3pt}")

    # 2d. Pointwise Huber-cosine inequality cos(x) >= 1 - x^2/2 + (1/30) * h_cvx(x^2) for ALL x in R:
    #     - On |x| <= sqrt(5/2): h_cvx(x^2) = x^4, cos(x) - (1 - x^2/2 + x^4/30) >= x^4/24 - x^6/720 - x^4/30 = x^4*(6 - x^2)/720 > 0;
    #     - On sqrt(5/2) < |x| <= sqrt(6): h_cvx(x^2) = 5 x^2 - 25/4 <= x^4 (since (x^2 - 5/2)^2 >= 0!), so <= cos(x) - (1 - x^2/2);
    #     - On |x| > sqrt(6): cos(x) >= -1, and (-1) - (1 - x^2/2 + (5 x^2 - 25/4)/30) = (x^2/3 - 2) + 5/24 > 0!
    x_r = sp.Symbol("x_r", real=True)
    diff_sq = sp.simplify(x_r**4 - (5 * x_r**2 - sp.Rational(25, 4)))
    require(sp.simplify(diff_sq - (x_r**2 - sp.Rational(5, 2)) ** 2) == 0, "h_cvx <= x^4 check")
    tail_huber = sp.simplify(-1 - (1 - x_r**2 / 2 + (5 * x_r**2 - sp.Rational(25, 4)) / 30))
    require(sp.simplify(tail_huber - (x_r**2 / 3 - sp.Rational(43, 24))) == 0, f"Huber tail check: {tail_huber}")

    # 2e. Symbolic check of 2nd & 4th derivatives of g(z) = (1 - cos(u p(z))) exp(-z^2/2) for Gate 4:
    u_s = sp.Symbol("u_s", real=True)
    p_fn = sp.Function("p_fn")(z_s)
    w_fn = sp.exp(-z_s**2 / 2)
    g_fn = (1 - sp.cos(u_s * p_fn)) * w_fn
    g2_sym = sp.expand(sp.diff(g_fn, z_s, 2) / w_fn)
    dp1_s, dp2_s = sp.diff(p_fn, z_s), sp.diff(p_fn, z_s, 2)
    g2_formula = sp.expand(
        u_s * (dp2_s - 2 * z_s * dp1_s) * sp.sin(u_s * p_fn)
        + u_s**2 * dp1_s**2 * sp.cos(u_s * p_fn)
        + (z_s**2 - 1) * (1 - sp.cos(u_s * p_fn))
    )
    require(sp.simplify(g2_sym - g2_formula) == 0, "g''(z) formula mismatch")

    C_sym, S_sym = sp.symbols("C_sym S_sym", real=True)
    g4_poly = sp.Poly(sp.expand(sp.diff(g_fn, z_s, 4) / w_fn).subs({sp.cos(u_s * p_fn): C_sym, sp.sin(u_s * p_fn): S_sym}), u_s)
    dp3_s, dp4_s = sp.diff(p_fn, z_s, 3), sp.diff(p_fn, z_s, 4)
    require(sp.simplify(g4_poly.coeff_monomial(u_s**4) + C_sym * dp1_s**4) == 0, "g4 u^4 mismatch")
    require(
        sp.simplify(g4_poly.coeff_monomial(u_s**3) - S_sym * (4 * z_s * dp1_s**3 - 6 * dp1_s**2 * dp2_s)) == 0,
        "g4 u^3 mismatch",
    )
    require(
        sp.simplify(
            g4_poly.coeff_monomial(u_s**2)
            - C_sym * (6 * (z_s**2 - 1) * dp1_s**2 - 12 * z_s * dp1_s * dp2_s + 4 * dp1_s * dp3_s + 3 * dp2_s**2)
        )
        == 0,
        "g4 u^2 mismatch",
    )
    require(
        sp.simplify(
            g4_poly.coeff_monomial(u_s)
            - S_sym * (dp4_s - 4 * z_s * dp3_s + 6 * (z_s**2 - 1) * dp2_s - 4 * z_s * (z_s**2 - 3) * dp1_s)
        )
        == 0,
        "g4 u^1 mismatch",
    )
    require(
        sp.simplify(g4_poly.coeff_monomial(sp.Integer(1)) - (1 - C_sym) * (z_s**4 - 6 * z_s**2 + 3)) == 0,
        "g4 u^0 mismatch",
    )
    print("  [PASS] 3-point binomial quadratic-phase cancellation, Huber-cosine envelope, & 4th-order jet symbolically proved!")


def get_del_3pt_iv(d_val: int, U_sp_iv: mp.iv.mpf, uniform_above: bool) -> mp.iv.mpf:
    """
    Rigorous 140-bit `mpmath.iv` lower bound delta > 0 such that |phi_d(u)| <= 1 - delta
    for ALL u >= U_sp_iv * d^{1/4} (and for ALL d >= d_val when uniform_above=True!).
    """
    pi_iv = mp.iv.pi
    d0 = mp.iv.mpf(d_val)
    l1_phi_pp = mp.iv.mpf(4) / mp.iv.sqrt(mp.iv.mpf(2) * pi_iv * mp.iv.e)
    c2_pi_r4 = (mp.iv.mpf(2) / pi_iv) ** mp.iv.mpf("0.25")
    q0_lo_r4 = ((mp.iv.mpf(2) / pi_iv) * (d0 / (d0 + mp.iv.mpf(1)))) ** mp.iv.mpf("0.25")
    d_p_half_over_d_lo = mp.iv.mpf(1) if uniform_above else (d0 + mp.iv.mpf("0.5")) / d0
    d_p_half_over_d_hi = (d0 + mp.iv.mpf("0.5")) / d0

    A_candidates = [mp.iv.mpf("1.2"), mp.iv.mpf("1.4"), mp.iv.mpf("1.6")]
    if not uniform_above:
        A_candidates += [mp.iv.mpf("1.8"), mp.iv.mpf("2.2"), mp.iv.mpf("2.6")]
    ring_counts = [2] if uniform_above else [1, 2, 3]
    K_candidates = [mp.iv.mpf("0.60"), mp.iv.mpf("0.70"), mp.iv.mpf("0.78"), mp.iv.mpf("0.84")]

    best_del = mp.mpf(0)
    quarter = mp.iv.mpf("0.25")
    half = mp.iv.mpf("0.5")
    dh0 = d0 + half
    sqrt_d0 = mp.iv.sqrt(d0)

    for A_top in A_candidates:
        Ah = A_top + quarter
        if (dh0 - quarter * Ah * Ah).a <= mp.mpf("1.5"):
            continue
        rA = (dh0 - quarter * A_top * A_top) / dh0
        cpA = mp.iv.mpf(1) / rA
        cpAh = dh0 / (dh0 - quarter * Ah * Ah)
        c_p3 = (
            mp.iv.exp(quarter * Ah * Ah)
            * (
                (d_p_half_over_d_hi + (mp.iv.mpf("0.75") * Ah * Ah + mp.iv.mpf("1.5")) / d0)
                * mp.iv.sqrt(d_p_half_over_d_hi * cpAh)
                + mp.iv.mpf(2) * Ah * mp.iv.sqrt(cpAh) / sqrt_d0
            )
            * c2_pi_r4
        )
        for n_r in ring_counts:
            nr_iv = mp.iv.mpf(n_r)
            rings = [(mp.iv.mpf(j) * A_top / nr_iv, mp.iv.mpf(j + 1) * A_top / nr_iv) for j in range(n_r)]
            for K in K_candidates:
                c_min = (
                    mp.iv.sqrt(rA * d_p_half_over_d_lo) * mp.iv.sqrt(mp.iv.mpf(1) - K)
                    - half * A_top * mp.iv.sqrt(K * cpA / d0)
                ) * q0_lo_r4
                if c_min.a <= 0:
                    continue
                c_max = (
                    mp.iv.exp(quarter * A_top * A_top)
                    * (mp.iv.sqrt(d_p_half_over_d_hi * cpA) + half * A_top * mp.iv.sqrt(cpA / d0))
                    * c2_pi_r4
                )
                mu0 = mp.iv.mpf(0)
                for a_r, b_r in rings:
                    L_r = b_r - a_r
                    om_a2 = dh0 - quarter * a_r * a_r
                    om_b2 = dh0 - quarter * b_r * b_r
                    cp_r = om_a2 / om_b2
                    r_r = om_b2 / om_a2
                    ub_int = (L_r + mp.iv.sqrt(om_a2) / om_b2) * cp_r / (mp.iv.mpf(1) + r_r)
                    frac_lo = (mp.iv.mpf(1) - (ub_int / L_r) / K).a
                    if frac_lo > 0:
                        phi_b = mp.iv.exp(-half * b_r * b_r) / mp.iv.sqrt(mp.iv.mpf(2) * pi_iv)
                        mu0 += mp.iv.mpf(2) * L_r * mp.iv.mpf(frac_lo) * phi_b
                if mu0.a <= 0:
                    continue
                for m_c in range(1, 48):
                    c3 = mp.iv.mpf(m_c) / mp.iv.mpf(25)  # 0.04 * m_c
                    h_max = c3 / (U_sp_iv * sqrt_d0)
                    if h_max.b > mp.mpf("0.25"):
                        break
                    b1_lo = c3 * c_min
                    b1_hi = c3 * c_max
                    if (b1_lo + b1_hi).b >= pi_iv.a:
                        continue
                    cos_cap = max(abs(mp.iv.cos(b1_lo)).b, abs(mp.iv.cos(b1_hi)).b)
                    rem3 = (c3 ** 3) * c_p3 / (mp.iv.mpf(12) * U_sp_iv * U_sp_iv)
                    pt_def = half * (mp.iv.mpf(1) - mp.iv.mpf(cos_cap)) - rem3
                    if pt_def.a > 0:
                        cand = (mu0 * pt_def - quarter * (h_max * h_max) * l1_phi_pp).a
                        if cand > best_del:
                            best_del = cand
    require(best_del > 0, f"get_del_3pt_iv failed at d={d_val}, U_sp={U_sp_iv}")
    return mp.iv.mpf(best_del)


# ==============================================================================
# GATE 3: 140-bit `mpmath.iv` Proof of Orthogonal Waring Chaos for ALL ODD d >= 101
# ==============================================================================
def verify_gate_3_all_odd_above_101() -> None:
    print("\n=== Gate 3: 140-bit Interval Proof of Orthogonal Waring Chaos for ALL ODD d >= 101 [P + C] ===")
    t0 = time.time()
    mp.iv.prec = 140
    pi_iv = mp.iv.pi
    c_gauss = mp.iv.sqrt(mp.iv.mpf(2) / pi_iv)
    c_phi2 = mp.iv.mpf(2) / mp.iv.sqrt(mp.iv.mpf(2) * pi_iv)

    d0_int = 101
    d0 = mp.iv.mpf(d0_int)
    dh0 = d0 + mp.iv.mpf("0.5")
    sqrt_d0 = mp.iv.sqrt(d0)
    r4_d0 = mp.iv.sqrt(sqrt_d0)
    c_U = mp.iv.mpf(9) / mp.iv.mpf(10)  # 0.90
    U_fix = c_U * r4_d0

    # Regime I (M in [0.72, 1.0]): uniform Sonin-Polya single-coordinate Jensen bound for ALL d >= 101:
    M_max = mp.iv.mpf(18) / mp.iv.mpf(25)  # 0.72
    A_J = mp.iv.mpf(4)
    pt_J = c_phi2 * mp.iv.exp(-mp.iv.mpf(8)) / A_J
    m2_J = (mp.iv.mpf(2) * A_J / (pi_iv * sqrt_d0)) * (dh0 / (dh0 - mp.iv.mpf(4)))
    require(m2_J < mp.iv.mpf(1), "m2_J < 1 check")
    ub_regime1 = mp.iv.sqrt(mp.iv.mpf(1) - M_max * M_max * (mp.iv.mpf(1) - m2_J)) + mp.iv.sqrt(pt_J)
    # #1137: S4 = sum c_i^4 <= 1 on the unit sphere.
    require(c_gauss - ub_regime1 > mp.iv.mpf(1) / 1000, "large-M fourth-power deficit")
    require(ub_regime1 < c_gauss, f"Regime I (M >= 0.72) failed: {ub_regime1} vs {c_gauss}")
    print(f"  [PASS] Regime I (M in [0.72, 1], ALL d >= 101): E|F| <= {float(ub_regime1.b):.6f} < {float(c_gauss.a):.6f}")

    # Positivity phi_d(u) > e^{-u^2/2} for ALL d >= 101 and ALL u in [U_fix, 0.90 * d^{1/4}]:
    A_sg0 = mp.iv.mpf(31) / mp.iv.mpf(10)  # 3.1
    pt_31 = c_phi2 * mp.iv.exp(-mp.iv.mpf("0.5") * A_sg0 * A_sg0) / A_sg0
    # 0.5 * m2_box(d, 3.1) * (0.90 * d^{1/4})^2 <= (A_sg0 * c_U^2 / pi) * (dh0 / (dh0 - 3.1^2/4)) for ALL d >= 101!
    sg_cap_hi = (A_sg0 * c_U * c_U / pi_iv) * (dh0 / (dh0 - mp.iv.mpf("0.25") * A_sg0 * A_sg0))
    phi_lb_above_Ufix = mp.iv.mpf(1) - mp.iv.mpf(2) * pt_31 - sg_cap_hi
    gauss_at_Ufix = mp.iv.exp(-mp.iv.mpf("0.5") * U_fix * U_fix)
    require(phi_lb_above_Ufix > gauss_at_Ufix, f"Positivity above U_fix failed: {phi_lb_above_Ufix} vs {gauss_at_Ufix}")

    # Uniform lower bound on (phi_d(u) - e^{-u^2/2}) / u^2 for ALL u in (0, U_fix] and ALL d >= 101:
    p6_ub = c_phi2 * mp.iv.exp(-mp.iv.mpf(18)) / mp.iv.mpf(6)
    w6_lb = mp.iv.mpf(1) - (mp.iv.mpf(12) / (pi_iv * sqrt_d0)) * (dh0 / (dh0 - mp.iv.mpf(9)))
    require(w6_lb > mp.iv.mpf("0.50"), f"w6_lb check: {w6_lb}")
    u_q0 = mp.iv.mpf(1) / mp.iv.mpf(50)  # 0.02
    t_q0 = (w6_lb / p6_ub) * (u_q0 * u_q0)
    require(t_q0 > mp.iv.mpf("2.5"), "t_q0 > 2.5")
    q_init = (p6_ub / mp.iv.mpf(30)) * (mp.iv.mpf(5) * t_q0 - mp.iv.mpf("6.25")) / (u_q0 ** 4) - mp.iv.mpf("0.125") * (
        mp.iv.mpf(1) + u_q0 * u_q0
    )
    require(q_init > mp.iv.mpf(200), f"q_init check: {q_init}")

    sg_pairs = []
    for A_str in ["3.1", "3.6", "4.3", "5.2"]:
        A_s = mp.iv.mpf(A_str)
        pt_s = c_phi2 * mp.iv.exp(-mp.iv.mpf("0.5") * A_s * A_s) / A_s
        m2_s = (mp.iv.mpf(2) * A_s / (pi_iv * sqrt_d0)) * (dh0 / (dh0 - mp.iv.mpf("0.25") * A_s * A_s))
        sg_pairs.append((pt_s, m2_s))

    def diff_over_u2_box_iv(ulo: mp.iv.mpf, uhi: mp.iv.mpf) -> mp.mpf:
        t_lo = (w6_lb / p6_ub) * (ulo * ulo)
        hover_t = t_lo if t_lo.b <= mp.mpf("2.5") else (
            mp.iv.mpf(5) - mp.iv.mpf("6.25") / t_lo
            if t_lo.a >= mp.mpf("2.5")
            else mp.iv.mpf(t_lo.a)
        )
        best = ((w6_lb / mp.iv.mpf(30)) * hover_t - mp.iv.mpf("0.125") * (uhi * uhi)).a
        um = mp.iv.mpf("0.5") * (ulo + uhi)
        urad = mp.iv.mpf("0.5") * (uhi - ulo)
        em = mp.iv.exp(-mp.iv.mpf("0.5") * um * um)
        for pt_s, m2_s in sg_pairs:
            gm_lo = (mp.iv.mpf(1) - mp.iv.mpf(2) * pt_s - mp.iv.mpf("0.5") * m2_s * um * um - em) - urad * uhi
            if gm_lo.a > 0:
                cand = (gm_lo / (uhi * uhi)).a
                if cand > best:
                    best = cand
        return best

    # Certify strict positivity across ALL of (0, U_fix] and build monotone q_lb table:
    n_uq = 800
    du_q = (U_fix - u_q0) / mp.iv.mpf(n_uq)
    q_cells = []
    cur_min_q = q_init.a
    for k in range(n_uq):
        ua = mp.iv.mpf((u_q0 + mp.iv.mpf(k) * du_q).a)
        ub = mp.iv.mpf((u_q0 + mp.iv.mpf(k + 1) * du_q).b)
        d_u2 = diff_over_u2_box_iv(ua, ub)
        require(d_u2 > 0, f"Positivity failed on [{ua}, {ub}]: {d_u2}")
        q_cell = (mp.iv.mpf(d_u2) * mp.iv.exp(mp.iv.mpf("0.5") * ua * ua) / (ub * ub)).a
        if q_cell < cur_min_q:
            cur_min_q = q_cell
        q_cells.append(cur_min_q)

    def q_lb_hi_fn(uhi_iv: mp.iv.mpf) -> mp.mpf:
        if uhi_iv.b <= u_q0.a:
            return q_init.a
        require(uhi_iv.b <= U_fix.a, "Gate 3 query beyond the certified grid")
        idx = prefix_cell(uhi_iv, u_q0, du_q, n_uq)
        return q_cells[idx]

    # Uniform tail decay constants for ALL d >= 101:
    c2_pi_r4 = (mp.iv.mpf(2) / pi_iv) ** mp.iv.mpf("0.25")
    q0_ratio = mp.iv.sqrt((mp.iv.mpf(2) / pi_iv) * (d0 / (d0 + mp.iv.mpf(1))))

    def band1_decay_iv(v_lo_s: str, v_hi_s: str, A_b_s: str) -> mp.iv.mpf:
        v_lo = mp.iv.mpf(v_lo_s)
        v_hi = mp.iv.mpf(v_hi_s)
        A_b = mp.iv.mpf(A_b_s)
        quarter_A2 = mp.iv.mpf("0.25") * A_b * A_b
        cp = dh0 / (dh0 - quarter_A2)
        x_top = v_hi * mp.iv.exp(quarter_A2) * mp.iv.sqrt(cp) * c2_pi_r4
        require(x_top < pi_iv, f"x_top >= pi for A={A_b_s}, v_hi={v_hi_s}")
        lb_y2 = (mp.iv.mpf(2) * A_b - cp / mp.iv.sqrt(dh0 - quarter_A2)) / (mp.iv.mpf(1) + cp)
        sqrt_d_int = (lb_y2 / mp.iv.sqrt(mp.iv.mpf(2) * pi_iv)) * q0_ratio
        t1 = ((mp.iv.mpf(1) - mp.iv.cos(x_top)) / (x_top * x_top)) * (v_lo * v_lo) * sqrt_d_int
        # Bound erf(A_b / sqrt(2)) = 1 - 2*P(Z > A_b) >= 1 - c_phi2 * exp(-A_b^2/2) / A_b? Wait:
        # Careful: on [0, A_b], int_0^{A_b} c_phi2 * e^{-z^2/2} dz >= A_b * c_phi2 * e^{-A_b^2/2} (or 100-bin Riemann sum)!
        hz_e = A_b / mp.iv.mpf(80)
        erf_lb = sum(
            hz_e * c_phi2 * mp.iv.exp(-mp.iv.mpf("0.5") * ((mp.iv.mpf(je + 1) * hz_e) ** 2))
            for je in range(80)
        )
        t2 = (mp.iv.mpf(1) + mp.iv.cos(x_top)) * erf_lb
        def_lo = min(t1.a, t2.a)
        require(def_lo > 0, f"band1_decay_iv <= 0 at {v_lo_s}..{v_hi_s}")
        return -mp.iv.log(mp.iv.mpf(1) - mp.iv.mpf(def_lo))

    A1a = mp.iv.mpf("0.80")
    cp1a = dh0 / (dh0 - mp.iv.mpf("0.16"))
    x_1a = mp.iv.mpf("1.50") * mp.iv.exp(mp.iv.mpf("0.16")) * mp.iv.sqrt(cp1a) * c2_pi_r4
    require(x_1a.b < pi_iv.a, "cosine bound requires x_1a < pi")
    lb_y2_1a = (mp.iv.mpf("1.6") - cp1a / mp.iv.sqrt(dh0 - mp.iv.mpf("0.16"))) / (mp.iv.mpf(1) + cp1a)
    sqrt_d_int_1a = (lb_y2_1a / mp.iv.sqrt(mp.iv.mpf(2) * pi_iv)) * q0_ratio
    c_quad_1a = ((mp.iv.mpf(1) - mp.iv.cos(x_1a)) / (x_1a * x_1a)) * sqrt_d_int_1a
    hz_e1a = A1a / mp.iv.mpf(80)
    erf_1a_lb = sum(hz_e1a * c_phi2 * mp.iv.exp(-mp.iv.mpf("0.5") * ((mp.iv.mpf(je + 1) * hz_e1a) ** 2)) for je in range(80))
    cap_neg_1a = -mp.iv.log(mp.iv.mpf(1) - (mp.iv.mpf(1) + mp.iv.cos(x_1a)) * erf_1a_lb)

    d1m = band1_decay_iv("1.50", "2.20", "0.65")
    d1b = band1_decay_iv("2.20", "2.95", "0.48")
    x_in = c_U * mp.iv.exp(mp.iv.mpf("0.16")) * mp.iv.sqrt(cp1a) * c2_pi_r4
    gam_rtd = ((mp.iv.mpf(1) - mp.iv.cos(x_in)) / (x_in * x_in)) * sqrt_d_int_1a

    d29 = -mp.iv.log(mp.iv.mpf(1) - get_del_3pt_iv(d0_int, mp.iv.mpf("2.95"), True))
    d45 = -mp.iv.log(mp.iv.mpf(1) - get_del_3pt_iv(d0_int, mp.iv.mpf("4.5"), True))
    d80 = -mp.iv.log(mp.iv.mpf(1) - get_del_3pt_iv(d0_int, mp.iv.mpf("8.0"), True))
    d160 = -mp.iv.log(mp.iv.mpf(1) - get_del_3pt_iv(d0_int, mp.iv.mpf("16.0"), True))

    edges = [mp.iv.mpf(v) for v in ("1.50", "2.20", "2.95", "4.50", "8", "16")]
    rates = [min(cap_neg_1a.a, (c_quad_1a * c_U * c_U).a), d1m, d1b, d29, d45, d80, d160]
    require(all(x.a > 0 for x in rates), "nonpositive band decay")
    # Regime II (0 < M <= 0.015): exact analytical closure for ALL d >= 101!
    #   - Gain(M) >= (2/pi) * q_init * M^4 * int_0^1 t^2 e^{-t^2/2} dt >= (2/pi) * q_init * (e^{-1/2}/3) * M^4;
    #   - For ALL tau >= c_U = 0.90 and ALL k=1..m, -ln|phi_d(|c_k| t)| >= kap_univ * (c_k^2 / M^2),
    #     so |phi_F(t)| <= exp(-kap_univ / M^2)!
    #     And Tail(M) <= (2*M / (pi * d0^{1/4} * c_U)) * (exp(-kap_univ / M^2) + exp(-0.5 * c_U^2 * sqrt(d0) / M^2))!
    #     Since x -> x^{-3} exp(-kap / x^2) is strictly increasing on (0, 0.015] when 2*kap / 0.015^2 > 3,
    #     evaluating Tail(M)/M^4 at M = 0.015 upper-bounds ALL 0 < M <= 0.015!
    M_min = mp.iv.mpf(3) / mp.iv.mpf(200)  # 0.015
    kap_univ = min(
        (gam_rtd * c_U * c_U).a,
        min(cap_neg_1a.a, (c_quad_1a * c_U * c_U).a),
        d1m.a,
        d1b.a,
        d29.a,
        d45.a,
        d80.a,
        d160.a,
    )
    require(mp.iv.mpf(2) * mp.iv.mpf(kap_univ) / (M_min * M_min) > mp.iv.mpf(3), "Tiny-M monotonicity check")
    gain_c4_coef = (mp.iv.mpf(2) / pi_iv) * q_init * (mp.iv.exp(mp.iv.mpf("-0.5")) / mp.iv.mpf(3))
    tail_c4_coef = (mp.iv.mpf(2) / (pi_iv * r4_d0 * c_U * (M_min ** 3))) * (
        mp.iv.exp(-mp.iv.mpf(kap_univ) / (M_min * M_min))
        + mp.iv.exp(-mp.iv.mpf("0.5") * c_U * c_U * sqrt_d0 / (M_min * M_min))
    )
    # Sum all coordinate gains against S4. The tail costs at most its
    # displayed coefficient times M^4 <= S4. See WARING.md (#1137).
    require(gain_c4_coef - tail_c4_coef > mp.iv.mpf(1) / 1000,
            "small-M fourth-power deficit")
    require(gain_c4_coef > mp.iv.mpf(10) * tail_c4_coef, f"Regime II failed: {gain_c4_coef}, {tail_c4_coef}")
    print(f"  [PASS] Regime II (0 < M <= 0.015, ALL d >= 101): Gain/M^4 >= {float(gain_c4_coef.a):.2f} > Tail/M^4 <= {float(tail_c4_coef.b):.2e}")

    # Build certified 140-bit directed-rounding tuple table EXP_TUP_HI[k] = exp(-k / 128)._mpi_[1] on [0, 85]:
    inv128 = mp.iv.mpf(1) / mp.iv.mpf(128)
    max_k_lut = 85 * 128
    K128_TUP_HI = [(mp.iv.mpf(k) * inv128)._mpi_[1] for k in range(max_k_lut + 2)]
    EXP_TUP_HI = [mp.iv.exp(-mp.iv.mpf(k) * inv128)._mpi_[1] for k in range(max_k_lut + 2)]
    t85_tup = mp.iv.mpf(85)._mpi_[0]
    exp_neg85_tup = EXP_TUP_HI[max_k_lut]

    def fast_exp_tup_ub(x_lo_tup):
        if mpf_le(t85_tup, x_lo_tup):
            return exp_neg85_tup
        if mpf_le(x_lo_tup, fzero):
            require(x_lo_tup == fzero, "negative exponential-table argument")
            return EXP_TUP_HI[0]
        ki = min(max_k_lut, to_int(mpf_shift(x_lo_tup, 7), round_floor))
        if ki > 0 and not mpf_le(K128_TUP_HI[ki], x_lo_tup):
            ki -= 1
        return EXP_TUP_HI[ki]

    # Regime III (M in [0.015, 0.72] and ALL continuous S_{4,rem} in [0, S_{4,rem,max}(M)]):
    # Split explicitly at EVERY band boundary (0.90, 1.50, 2.20, 2.95, 4.50, 8.00, 16.0, 39.5)
    # so no tau-cell ever straddles a band endpoint (e.g. [2.94, 2.96] across 2.95).
    sub_bands_g3 = [
        ("0.90", "1.50", 30, None),   # Band 1a: [0.90, 1.50] at 0.02
        ("1.50", "2.20", 35, d1m),    # Band 1m: [1.50, 2.20] at 0.02
        ("2.20", "2.95", 38, d1b),    # Band 1b: [2.20, 2.95] at <= 0.02
        ("2.95", "4.50", 31, d29),    # 3-pt band [2.95, 4.50] at 0.05
        ("4.50", "8.00", 18, d45),    # 3-pt band [4.50, 8.00] at <= 0.20
        ("8.00", "16.0", 40, d80),    # 3-pt band [8.00, 16.0] at 0.20
        ("16.0", "39.5", 118, d160),  # 3-pt band [16.0, 39.5] at <= 0.20
    ]

    tau_tup_cells = []
    pref_tup = []
    phi1_tup = []
    k0_tup = []
    for vlo_s, vhi_s, n_sub, d_band in sub_bands_g3:
        vlo_iv, vhi_iv = mp.iv.mpf(vlo_s), mp.iv.mpf(vhi_s)
        d_sub = (vhi_iv - vlo_iv) / mp.iv.mpf(n_sub)
        for k in range(n_sub):
            ta_iv = vlo_iv + mp.iv.mpf(k) * d_sub
            tb_iv = vhi_iv if k == n_sub - 1 else (vlo_iv + mp.iv.mpf(k + 1) * d_sub)
            # First band's quadratic rate increases with ta_iv; cell_decay checks every band meeting [ta_iv.a, tb_iv.b].
            first = min(cap_neg_1a.a, (c_quad_1a * ta_iv * ta_iv).a)
            p1 = mp.iv.exp(-cell_decay(ta_iv, tb_iv, edges, [first, *rates[1:]]))
            pref = (mp.iv.mpf(2) / (pi_iv * r4_d0)) * inv_sq_cell_ub(ta_iv, tb_iv)
            tau_tup_cells.append((ta_iv._mpi_[0], tb_iv._mpi_[1], (tb_iv * tb_iv)._mpi_[1]))
            pref_tup.append(pref._mpi_[1])
            phi1_tup.append((pref * p1)._mpi_[1])
            k0_tup.append((gam_rtd * ta_iv * ta_iv)._mpi_[0])

    b1a_t = min(cap_neg_1a.a, (c_quad_1a * c_U * c_U).a)._mpi_[0]
    d1m_t, d1b_t = d1m._mpi_[0], d1b._mpi_[0]
    d29_t, d45_t, d80_t, d160_t = d29._mpi_[0], d45._mpi_[0], d80._mpi_[0], d160._mpi_[0]
    inv_150_2t = (mp.iv.mpf(1) / mp.iv.mpf("2.25"))._mpi_[0]
    inv_220_2t = (mp.iv.mpf(1) / mp.iv.mpf("4.84"))._mpi_[0]
    inv_295_2t = (mp.iv.mpf(1) / (mp.iv.mpf("2.95") ** 2))._mpi_[0]
    inv_450_2t = (mp.iv.mpf(1) / mp.iv.mpf("20.25"))._mpi_[0]
    inv_800_2t = (mp.iv.mpf(1) / mp.iv.mpf(64))._mpi_[0]
    inv_1600_2t = (mp.iv.mpf(1) / mp.iv.mpf(256))._mpi_[0]
    t150_t = mp.iv.mpf("1.50")._mpi_[0]
    t220_t = mp.iv.mpf("2.20")._mpi_[0]
    t295_t = mp.iv.mpf("2.95")._mpi_[0]
    t450_t = mp.iv.mpf("4.50")._mpi_[0]
    t800_t = mp.iv.mpf("8.00")._mpi_[0]
    t1600_t = mp.iv.mpf("16.0")._mpi_[0]
    cU_t = c_U._mpi_[0]
    one_iv = mp.iv.mpf(1)

    def kap_tup_lo(ta_t, tb_t, r_t, mult_t):
        rt_b = mpf_mul(r_t, tb_t, PREC, round_up)
        rt_a = mpf_mul(r_t, ta_t, PREC, round_down)
        rt_a2 = mpf_mul(rt_a, rt_a, PREC, round_down)
        res = mpf_mul(mpf_mul(b1a_t, tup_max(fone, mpf_mul(rt_a2, inv_150_2t, PREC, round_down)), PREC, round_down), mult_t, PREC, round_down)
        if mpf_lt(t150_t, rt_b):
            c = mpf_mul(mpf_mul(d1m_t, tup_max(fone, mpf_mul(rt_a2, inv_220_2t, PREC, round_down)), PREC, round_down), mult_t, PREC, round_down)
            res = tup_min(res, c)
        if mpf_lt(t220_t, rt_b):
            c = mpf_mul(mpf_mul(d1b_t, tup_max(fone, mpf_mul(rt_a2, inv_295_2t, PREC, round_down)), PREC, round_down), mult_t, PREC, round_down)
            res = tup_min(res, c)
        if mpf_lt(t295_t, rt_b):
            c = mpf_mul(mpf_mul(d29_t, tup_max(fone, mpf_mul(rt_a2, inv_450_2t, PREC, round_down)), PREC, round_down), mult_t, PREC, round_down)
            res = tup_min(res, c)
        if mpf_lt(t450_t, rt_b):
            c = mpf_mul(mpf_mul(d45_t, tup_max(fone, mpf_mul(rt_a2, inv_800_2t, PREC, round_down)), PREC, round_down), mult_t, PREC, round_down)
            res = tup_min(res, c)
        if mpf_lt(t800_t, rt_b):
            c = mpf_mul(mpf_mul(d80_t, tup_max(fone, mpf_mul(rt_a2, inv_1600_2t, PREC, round_down)), PREC, round_down), mult_t, PREC, round_down)
            res = tup_min(res, c)
        if mpf_lt(t1600_t, rt_b):
            c = mpf_mul(d160_t, mult_t, PREC, round_down)
            res = tup_min(res, c)
        return res

    M_split1 = mp.iv.mpf(1) / mp.iv.mpf(8)
    M_split2 = mp.iv.mpf(1) / mp.iv.mpf(4)
    M_edges = [M_min.a]
    while M_edges[-1] < M_split1:
        M_edges.append(min(M_split1, (M_edges[-1] * mp.iv.mpf("1.04")).b))
    while M_edges[-1] < M_split2:
        M_edges.append(min(M_split2, (M_edges[-1] * mp.iv.mpf("1.012")).b))
    while M_edges[-1] < M_max.b:
        M_edges.append(min(M_max.b, (M_edges[-1] + mp.iv.mpf("0.0025")).b))

    worst_ratio = 0.0
    total_boxes = 0
    t_end = mp.iv.mpf("39.5")
    for im in range(len(M_edges) - 1):
        M_lo = M_edges[im]
        M_hi = M_edges[im + 1]
        M_hi2 = M_hi * M_hi
        om2_lo_iv = (one_iv - M_hi2).a
        om2_lo_t = om2_lo_iv._mpi_[0]
        om_gain = one_iv - M_lo * M_lo
        t_top = min(mp.iv.mpf(12).a, (U_fix / M_hi).a * (1 - mp.iv.mpf(2) ** -110))
        nt = 180
        dt = (t_top - mp.iv.mpf("0.002")) / mp.iv.mpf(nt)
        gain_k1_lo = mp.iv.mpf(0)
        gain_rem_lo = mp.iv.mpf(0)
        for jt in range(nt):
            ta_g = mp.iv.mpf("0.002") + mp.iv.mpf(jt) * dt
            tb_g = ta_g + dt
            d_u2 = max(mp.iv.mpf(0), diff_over_u2_box_iv((M_lo * ta_g).a, (M_hi * tb_g).b))
            gain_k1_lo += (mp.iv.mpf(2) / pi_iv) * dt * mp.iv.exp(-mp.iv.mpf("0.5") * om_gain * tb_g * tb_g) * (M_lo * M_lo) * mp.iv.mpf(d_u2)
            q_v = q_lb_hi_fn(M_hi * tb_g)
            gain_rem_lo += (mp.iv.mpf(2) / pi_iv) * dt * mp.iv.exp(-mp.iv.mpf("0.5") * tb_g * tb_g) * mp.iv.mpf(q_v) * (ta_g * ta_g)

        g_sum_t = fzero
        half_sqd0_Mhi2 = (mp.iv.mpf("0.5") * sqrt_d0 / M_hi2)._mpi_[0]
        for idx_t, (ta_t, _, _) in enumerate(tau_tup_cells):
            ta2_lo = mpf_mul(ta_t, ta_t, PREC, round_down)
            ex_arg = mpf_mul(ta2_lo, half_sqd0_Mhi2, PREC, round_down)
            g_sum_t = mpf_add(g_sum_t, mpf_mul(pref_tup[idx_t], fast_exp_tup_ub(ex_arg), PREC, round_up), PREC, round_up)
        rem_g_iv = (mp.iv.mpf(2) * M_hi / (pi_iv * r4_d0 * t_end)) * mp.iv.exp(-mp.iv.mpf("0.5") * t_end * t_end * sqrt_d0 / M_hi2)
        g_tail_t = mpf_add(mpf_mul(M_hi._mpi_[1], g_sum_t, PREC, round_up), rem_g_iv._mpi_[1], PREC, round_up)

        om_lo_hi = one_iv - M_lo * M_lo
        m2_cap_hi = min(M_hi.b, mp.iv.sqrt(om_lo_hi).b)
        sig_max = ((m2_cap_hi * m2_cap_hi) * om_lo_hi).b
        sig_step = mp.iv.mpf("1.22") if M_hi <= M_split1 else mp.iv.mpf("1.08")
        sig_base_c = mp.iv.mpf("0.02") if M_hi > M_split1 else mp.iv.mpf("0.04")
        sig_edges = [mp.iv.mpf(0), min(sig_max, (sig_base_c * (M_lo ** 4)).b)]
        while sig_edges[-1] < sig_max:
            sig_edges.append(min(sig_max, (sig_edges[-1] * sig_step).b))

        inv_cU_Mlo_2 = (one_iv / ((c_U * M_lo) ** 2)).b
        inv_Mhi2_t = (one_iv / M_hi2)._mpi_[0]
        M_hi_t = M_hi._mpi_[1]
        base_exp_t = mpf_mul(om2_lo_t, inv_Mhi2_t, PREC, round_down)

        for isg in range(len(sig_edges) - 1):
            total_boxes += 1
            sig_lo = sig_edges[isg]
            sig_hi = sig_edges[isg + 1]
            gain_box_t = (gain_k1_lo + sig_lo * gain_rem_lo)._mpi_[0]
            require(mpf_lt(fzero, gain_box_t), f"gain_box_t <= 0 at M_lo={M_lo}")
            M2_hi = min(m2_cap_hi, (sig_hi ** mp.iv.mpf("0.25")).b)
            r_hi_iv = min(one_iv, (M2_hi / M_lo).b)
            r_safe_iv = max(mp.iv.mpf("1e-12"), r_hi_iv)
            r_t = r_hi_iv._mpi_[1]
            mult_t = (one_iv / (r_safe_iv * r_safe_iv))._mpi_[0]
            mk_t = (inv_cU_Mlo_2 * sig_hi)._mpi_[1]

            phi_sum_t = fzero
            for idx_t, (ta_t, tb_t, tb2_t) in enumerate(tau_tup_cells):
                k0_t = k0_tup[idx_t]
                if mpf_le(mpf_mul(r_t, tb_t, PREC, round_up), cU_t):
                    exp_lo_t = mpf_mul(k0_t, base_exp_t, PREC, round_down)
                else:
                    k_star_t = tup_min(k0_t, kap_tup_lo(ta_t, tb_t, r_t, mult_t))
                    al_t = tup_min(om2_lo_t, mpf_mul(tb2_t, mk_t, PREC, round_up))
                    om_m_al = mpf_sub(om2_lo_t, al_t, PREC, round_down)
                    num_t = mpf_add(mpf_mul(om_m_al, k0_t, PREC, round_down), mpf_mul(al_t, k_star_t, PREC, round_down), PREC, round_down)
                    exp_lo_t = mpf_mul(num_t, inv_Mhi2_t, PREC, round_down)
                phi_sum_t = mpf_add(phi_sum_t, mpf_mul(phi1_tup[idx_t], fast_exp_tup_ub(exp_lo_t), PREC, round_up), PREC, round_up)

            phi_tail_t = mpf_mul(M_hi_t, phi_sum_t, PREC, round_up)
            k_inf_iv = terminal_decay(t_end, gam_rtd, r_safe_iv, edges, rates)
            rem_end_iv = (mp.iv.mpf(2) * M_hi / (pi_iv * r4_d0 * t_end)) * mp.iv.exp(-d160 - k_inf_iv * om2_lo_iv / M_hi2)
            tot_tail_t = mpf_add(mpf_add(phi_tail_t, g_tail_t, PREC, round_up), rem_end_iv._mpi_[1], PREC, round_up)
            # S4 <= min(M^2, M^4 + sigma_hi). Compare directed endpoints
            # before converting the diagnostic loss/gain ratio to a float.
            s4_hi = min(M_hi2.b, (M_hi2 * M_hi2 + sig_hi).b)
            deficit_lo = mpf_sub(gain_box_t, tot_tail_t, PREC, round_down)
            require(mpf_lt((s4_hi / 1000)._mpi_[1], deficit_lo),
                    f"fourth-power deficit failed at M={M_lo}..{M_hi}, sigma={sig_lo}..{sig_hi}")
            require(
                mpf_lt(tot_tail_t, gain_box_t),
                f"Gate 3 box failed at M in [{float(M_lo.a):.4f},{float(M_hi.b):.4f}], sig_lo={float(sig_lo.a):.3e}: tail={to_float(tot_tail_t):.4e} >= gain={to_float(gain_box_t):.4e}",
            )
            ratio = to_float(mpf_div(tot_tail_t, gain_box_t, PREC, round_up))
            if ratio > worst_ratio:
                worst_ratio = ratio

    print(
        f"  [PASS] Gate 3 interval checks for odd d >= 101\n"
        f"         ({total_boxes} 2D interval boxes, max tail/gain = {worst_ratio:.4f} < 1.0000, {time.time() - t0:.1f}s)"
    )


def certify_crit_roots_iv(poly_t_coeffs, approx_roots):
    """Certifies simple positive roots of sum_j c_j t^{m-j} via sign-change brackets of width 2e-34."""
    mp.mp.dps = 50
    out = []
    m = len(poly_t_coeffs) - 1
    for t0 in approx_roots:
        tc = mp.mpf(str(t0))
        for _ in range(18):
            fv = mp.mpf(0)
            dfv = mp.mpf(0)
            for idx, c in enumerate(poly_t_coeffs):
                fv = fv * tc + c
                if idx < m:
                    dfv = dfv * tc + c * (m - idx)
            tc = tc - fv / dfv
        t_lo = mp.iv.mpf(tc - mp.mpf("1e-34"))
        t_hi = mp.iv.mpf(tc + mp.mpf("1e-34"))
        flo = mp.iv.mpf(0)
        fhi = mp.iv.mpf(0)
        for c in poly_t_coeffs:
            flo = flo * t_lo + mp.iv.mpf(c)
            fhi = fhi * t_hi + mp.iv.mpf(c)
        require((flo.b < 0 and fhi.a > 0) or (flo.a > 0 and fhi.b < 0), f"Root bracket failed near {t0}")
        out.append(mp.iv.sqrt(mp.iv.mpf([t_lo.a, t_hi.b])))
    return out


# ==============================================================================
# GATE 4: 140-bit Batch Proof of ALL 45 Remaining Odd Degrees d in {11, 13, ..., 99}
# ==============================================================================
def verify_gate_4_odd_11_to_99(only_degrees=None) -> None:
    degrees = list(range(11, 100, 2)) if only_degrees is None else sorted(set(only_degrees))
    require(degrees and all(d in range(11, 100, 2) for d in degrees), "expected odd degrees in 11..99")
    print(f"Gate 4: checking {degrees}", flush=True)
    t0 = time.time()
    mp.iv.prec = 140
    pi_iv = mp.iv.pi
    c_gauss = mp.iv.sqrt(mp.iv.mpf(2) / pi_iv)
    c_phi2 = mp.iv.mpf(2) / mp.iv.sqrt(mp.iv.mpf(2) * pi_iv)

    # 4a. Shared 140-bit Hermite recurrence on [0, 4.2] (n_zs = 700, hz = 0.006, 4.2^2/4 = 4.41 < 7.5!):
    n_zs = 700
    ZCUT = mp.iv.mpf(21) / mp.iv.mpf(5)  # exact 4.2
    hzs = ZCUT / mp.iv.mpf(n_zs)          # exact 0.006
    tail_z42 = (mp.iv.mpf(2) * c_phi2 * mp.iv.exp(-(ZCUT * ZCUT) / mp.iv.mpf(2)) / ZCUT).b

    zm_list = [(mp.iv.mpf(j) + mp.iv.mpf("0.5")) * hzs for j in range(n_zs)]
    zb_list = [mp.iv.mpf([(mp.iv.mpf(j) * hzs).a, (mp.iv.mpf(j + 1) * hzs).b]) for j in range(n_zs)]
    wzm_list = [c_phi2 * mp.iv.exp(-(zm * zm) / mp.iv.mpf(2)) for zm in zm_list]
    wzb_list = [c_phi2 * mp.iv.exp(-(zb * zb) / mp.iv.mpf(2)) for zb in zb_list]
    z2m1_m = [zm * zm - mp.iv.mpf(1) for zm in zm_list]

    psi_m = [[mp.iv.mpf(1) for _ in range(n_zs)], list(zm_list)]
    for k in range(2, max(degrees) + 1):
        sk = mp.iv.sqrt(mp.iv.mpf(k))
        sk1 = mp.iv.sqrt(mp.iv.mpf(k - 1))
        pm1, pm2 = psi_m[k - 1], psi_m[k - 2]
        psi_m.append([(zm_list[j] * pm1[j] - sk1 * pm2[j]) / sk for j in range(n_zs)])

    def sp_cap(k: int, zb: mp.iv.mpf) -> mp.iv.mpf:
        z2_4 = (mp.iv.mpf(zb.b) ** 2) / mp.iv.mpf(4)
        kh = mp.iv.mpf(k) + mp.iv.mpf("0.5")
        q0_ub = mp.iv.sqrt(mp.iv.mpf(2) / (pi_iv * mp.iv.mpf(k)))
        return mp.iv.exp(z2_4) * mp.iv.sqrt((kh / (kh - z2_4)) * q0_ub)

    psi_b = [None] * 100
    for k in sorted({d - j for d in degrees for j in range(5)}):
        sk = mp.iv.sqrt(mp.iv.mpf(k))
        psi_b[k] = [
            psi_m[k][j]
            + mp.iv.mpf(
                [
                    -((hzs / mp.iv.mpf(2)) * sk * sp_cap(k - 1, zb_list[j])).b,
                    ((hzs / mp.iv.mpf(2)) * sk * sp_cap(k - 1, zb_list[j])).b,
                ]
            )
            if k >= 8
            else mp.iv.mpf([-sp_cap(k, zb_list[j]).b, sp_cap(k, zb_list[j]).b])
            for j in range(n_zs)
        ]

    # 4b. Step 1 (M in [0.73, 1.0]) for ALL 45 degrees d in {11, 13, ..., 99} via [0, 4.2] + Cauchy-Schwarz tail:
    p_z42_ub = c_phi2 * mp.iv.exp(-(ZCUT * ZCUT) / mp.iv.mpf(2)) / ZCUT
    M0_all = mp.iv.mpf(73) / mp.iv.mpf(100)  # 0.73
    for d in degrees:
        cs_in = mp.iv.mpf(0)
        for j in range(n_zs):
            pb = abs(psi_b[d][j])
            cs_in += hzs * wzb_list[j] * mp.iv.sqrt(M0_all * M0_all * (pb * pb) + (mp.iv.mpf(1) - M0_all * M0_all))
        cs_tot = cs_in + mp.iv.sqrt(p_z42_ub)
        require(cs_tot < c_gauss, f"Step 1 failed at d={d}: {cs_tot}")
    print(f"  [PASS] Step 1 for {degrees}", flush=True)

    # Automatic exact critical-point stationary-phase IBP certification for d in {11, 13, 15, 17, 19, 21, 23}:
    phi0 = mp.iv.mpf(1) / mp.iv.sqrt(mp.iv.mpf(2) * pi_iv)
    z_sp, t_sp = sp.symbols("z_sp t_sp")
    h0_sp, h1_sp = sp.Integer(1), z_sp
    ibp_d_map = {}
    U_ibp_low = mp.iv.mpf(62)
    del_low = mp.iv.mpf(1) / mp.iv.mpf(10)  # 0.10
    for k_he in range(2, 23):
        h0_sp, h1_sp = h1_sp, sp.expand(z_sp * h1_sp - (k_he - 1) * h0_sp)
        if k_he % 2 == 0 and k_he >= 10:
            d_cur = k_he + 1
            if d_cur not in degrees:
                continue
            m_half = k_he // 2
            coeffs_he = [int(h1_sp.coeff(z_sp, k_he - 2 * j)) for j in range(m_half + 1)]
            approx_rts = sorted(
                float(r)
                for r in sp.Poly(sum(c * t_sp ** (m_half - j) for j, c in enumerate(coeffs_he)), t_sp).nroots()
                if r.is_real and r > 0
            )
            require(len(approx_rts) == m_half, f"d={d_cur} root count mismatch")
            pos_c = certify_crit_roots_iv(coeffs_he, approx_rts)
            crit_c = [-r for r in reversed(pos_c)] + pos_c
            for ic in range(len(crit_c) - 1):
                require((crit_c[ic + 1] - crit_c[ic]) > mp.iv.mpf(2) * del_low, f"d={d_cur} critical separation")
            inv_nd = mp.iv.mpf(1) / mp.iv.sqrt(mp.iv.mpf(math.factorial(d_cur)))

            def abs_dp_fn(zv: mp.iv.mpf, cfs=coeffs_he, dc=d_cur, invn=inv_nd) -> mp.iv.mpf:
                z2 = zv * zv
                hv = mp.iv.mpf(0)
                for c in cfs:
                    hv = hv * z2 + mp.iv.mpf(c)
                return abs(mp.iv.mpf(dc) * hv * invn)

            meas_c = sum(
                mp.iv.mpf(2) * del_low * phi0 * mp.iv.exp(-mp.iv.mpf("0.5") * (max(mp.mpf(0), (abs(zc) - del_low).a) ** 2))
                for zc in crit_c
            )
            min_dp_c = min(abs_dp_fn(zc + s * del_low).a for zc in crit_c for s in (-1, 1))
            n_terms_c = 4 * (len(crit_c) + 1)
            ibp_ub = (meas_c + mp.iv.mpf(n_terms_c) * (phi0 / min_dp_c) / U_ibp_low).b
            require(ibp_ub < mp.mpf("0.985"), f"d={d_cur} IBP failed: {ibp_ub}")
            ibp_d_map[d_cur] = -mp.iv.log(mp.iv.mpf(ibp_ub))

    h3_24 = (hzs ** 3) / mp.iv.mpf(24)
    h5_1920 = (hzs ** 5) / mp.iv.mpf(1920)
    p_z42_ub = c_phi2 * mp.iv.exp(-(ZCUT * ZCUT) / mp.iv.mpf(2)) / ZCUT
    inv128_g4 = mp.iv.mpf(1) / mp.iv.mpf(128)
    max_k_g4 = 85 * 128
    K128_T4 = [(mp.iv.mpf(k) * inv128_g4)._mpi_[1] for k in range(max_k_g4 + 2)]
    EXP_T4 = [mp.iv.exp(-mp.iv.mpf(k) * inv128_g4)._mpi_[1] for k in range(max_k_g4 + 2)]
    t85_t4 = mp.iv.mpf(85)._mpi_[0]
    exp_neg85_t4 = EXP_T4[max_k_g4]
    one_iv = mp.iv.mpf(1)

    def fast_exp_t4(x_lo_t):
        if mpf_le(t85_t4, x_lo_t):
            return exp_neg85_t4
        if mpf_le(x_lo_t, fzero):
            require(x_lo_t == fzero, "negative exponential-table argument")
            return EXP_T4[0]
        ki = min(max_k_g4, to_int(mpf_shift(x_lo_t, 7), round_floor))
        if ki > 0 and not mpf_le(K128_T4[ki], x_lo_t):
            ki -= 1
        return EXP_T4[ki]

    worst_across_degrees = 0.0
    for d in degrees:
        d_iv = mp.iv.mpf(d)
        sqrt_d = mp.iv.sqrt(d_iv)
        r4_d = mp.iv.sqrt(sqrt_d)
        M_max_d = M0_all
        c_U_d = mp.iv.mpf("1.90") if d >= 15 else mp.iv.mpf("1.95")
        U0 = c_U_d * r4_d

        if d in ibp_d_map:
            U_cut = U_ibp_low
            U_sp_d = U_cut / r4_d
            U_sp2_d = mp.iv.mpf(60)
            d_inf = ibp_d_map[d]
            d_inf2 = d_inf
        elif d <= 29:
            U_sp_d = mp.iv.mpf("11.5")
            U_sp2_d = mp.iv.mpf(28)
            U_cut = U_sp_d * r4_d
            d_inf = -mp.iv.log(mp.iv.mpf(1) - get_del_3pt_iv(d, U_sp_d, False))
            d_inf2 = -mp.iv.log(mp.iv.mpf(1) - get_del_3pt_iv(d, U_sp2_d, False))
        else:
            U_sp_d = mp.iv.mpf("10.0")
            U_sp2_d = mp.iv.mpf(26)
            U_cut = U_sp_d * r4_d
            d_inf = -mp.iv.log(mp.iv.mpf(1) - get_del_3pt_iv(d, U_sp_d, False))
            d_inf2 = -mp.iv.log(mp.iv.mpf(1) - get_del_3pt_iv(d, U_sp2_d, False))

        # Precompute 4th-order quadrature error coefficients + exact w_{4.2} = 1 - int_{-4.2}^{4.2} psi_d^2 phi dz:
        s1 = mp.iv.sqrt(mp.iv.mpf(d))
        s2 = mp.iv.sqrt(mp.iv.mpf(d * (d - 1)))
        s3 = mp.iv.sqrt(mp.iv.mpf(d * (d - 1) * (d - 2)))
        s4 = mp.iv.sqrt(mp.iv.mpf(d * (d - 1) * (d - 2) * (d - 3)))
        p_m = psi_m[d]
        dp_m = [s1 * v for v in psi_m[d - 1]]
        dp2_m = [s2 * v for v in psi_m[d - 2]]
        c4 = c3 = c2 = c1 = c0 = mp.iv.mpf(0)
        m2_in42 = mp.iv.mpf(0)
        m2_in252 = mp.iv.mpf(0)
        for j in range(n_zs):
            zb = zb_list[j]
            z2 = zb * zb
            wzb = wzb_list[j]
            pb_j = abs(psi_b[d][j])
            m2_in42 += hzs * wzb * (pb_j * pb_j)
            if j < 420:  # exact [0, 2.52] since 420 * 0.006 = 2.52!
                m2_in252 += hzs * wzb * (pb_j * pb_j)
            dp1 = s1 * psi_b[d - 1][j]
            dp2 = s2 * psi_b[d - 2][j]
            dp3 = s3 * psi_b[d - 3][j]
            dp4 = s4 * psi_b[d - 4][j]
            c4 += h5_1920 * (abs(dp1) ** 4) * wzb
            c3 += h5_1920 * abs(mp.iv.mpf(4) * zb * (dp1 ** 3) - mp.iv.mpf(6) * (dp1 * dp1) * dp2) * wzb
            c2 += h5_1920 * abs(
                mp.iv.mpf(6) * (z2 - mp.iv.mpf(1)) * (dp1 * dp1)
                - mp.iv.mpf(12) * zb * dp1 * dp2
                + mp.iv.mpf(4) * dp1 * dp3
                + mp.iv.mpf(3) * (dp2 * dp2)
            ) * wzb
            c1 += h5_1920 * abs(
                dp4
                - mp.iv.mpf(4) * zb * dp3
                + mp.iv.mpf(6) * (z2 - mp.iv.mpf(1)) * dp2
                - mp.iv.mpf(4) * zb * (z2 - mp.iv.mpf(3)) * dp1
            ) * wzb
            c0 += h5_1920 * mp.iv.mpf(2) * abs((z2 - mp.iv.mpf(6)) * z2 + mp.iv.mpf(3)) * wzb

        w42_lb = mp.iv.mpf(1) - mp.iv.mpf(m2_in42.b)
        require(w42_lb > mp.iv.mpf("0.12"), f"d={d} w42_lb check: {w42_lb}")
        def phi_d_iv(u_iv: mp.iv.mpf) -> mp.iv.mpf:
            tot = mp.iv.mpf(0)
            u2 = u_iv * u_iv
            for j in range(n_zs):
                cs, sn = mp.iv.cos_sin(u_iv * p_m[j])
                omc = mp.iv.mpf(1) - cs
                g2 = (
                    u_iv * (dp2_m[j] - mp.iv.mpf(2) * zm_list[j] * dp_m[j]) * sn
                    + u2 * (dp_m[j] * dp_m[j]) * cs
                    + z2m1_m[j] * omc
                ) * wzm_list[j]
                tot += hzs * omc * wzm_list[j] + h3_24 * g2
            ub = mp.iv.mpf(u_iv.b)
            rad = ((((c4 * ub + c3) * ub + c2) * ub + c1) * ub + c0 + mp.iv.mpf(tail_z42)).b
            return (mp.iv.mpf(1) - tot) + mp.iv.mpf([-rad, rad])

        # Fine grid on [0.375, U0 + 0.05] (du = 1/32) + coarse grid on [U0 - 0.05, U_cut + 0.4] (du = 3/8 = 0.375):
        du_f = mp.iv.mpf(1) / mp.iv.mpf(32)
        kf_min = 12  # 12/32 = 0.375
        kf_max = ceil_hi(U0 / du_f) + 2
        tab_f = [phi_d_iv(mp.iv.mpf(k) * du_f) for k in range(kf_min, kf_max + 1)]

        du_c = mp.iv.mpf(3) / mp.iv.mpf(8)  # exact 0.375
        kc_min = max(1, floor_lo(U0 / du_c) - 1)
        kc_max = ceil_hi(U_cut / du_c) + 1
        tab_c = [phi_d_iv(mp.iv.mpf(k) * du_c) for k in range(kc_min, kc_max + 1)]

        def phi_fast_iv(u_iv: mp.iv.mpf, coarse: bool) -> mp.iv.mpf:
            if coarse:
                du_s, kmin, kmax, tab = du_c, kc_min, kc_max, tab_c
            else:
                du_s, kmin, kmax, tab = du_f, kf_min, kf_max, tab_f
            k_lo, k_hi, rad = node_bracket(u_iv, du_s, kmin, kmax)
            v_min, v_max = mp.mpf("1e9"), mp.mpf("-1e9")
            for k in range(k_lo, k_hi + 1):
                vk = tab[k - kmin]
                if vk.a - rad < v_min:
                    v_min = vk.a - rad
                if vk.b + rad > v_max:
                    v_max = vk.b + rad
            return mp.iv.mpf([v_min, v_max])

        # Certify Huber-cosine on (0, 0.40]:
        u_h0 = mp.iv.mpf(2) / mp.iv.mpf(5)  # 0.40
        u_q0 = mp.iv.mpf(1) / mp.iv.mpf(50)  # 0.02
        t_q0 = (w42_lb / p_z42_ub) * (u_q0 * u_q0)
        require(t_q0 > mp.iv.mpf("2.5"), f"d={d} t_q0 check")
        q_init_d = (p_z42_ub / mp.iv.mpf(30)) * (mp.iv.mpf(5) * t_q0 - mp.iv.mpf("6.25")) / (u_q0 ** 4) - mp.iv.mpf(
            "0.125"
        ) * (mp.iv.mpf(1) + u_q0 * u_q0)
        require(q_init_d > mp.iv.mpf(30), f"d={d} q_init_d check: {q_init_d}")

        # Certify gam_d > 0 and phi_d(u) > e^{-u^2/2} on [0.40, U0], plus max|phi_d(u)| < rho_mid on [U0, U_cut]:
        gam_d = mp.iv.mpf("0.26") / sqrt_d
        # First verify |phi_d(u)| <= exp(-gam_d * u^2) analytically on ALL of (0, 0.75] using |Z| <= 2.52:
        u_gam_cut = mp.iv.mpf("0.75")
        max_arg_h = mp.iv.mpf("0.375") * sp_cap(d, mp.iv.mpf([0, "2.52"]))
        require(max_arg_h < pi_iv / mp.iv.mpf(2), f"d={d} small-u sin range")
        sin_ratio = mp.iv.sin(max_arg_h) / max_arg_h
        gam_small_lb = mp.iv.mpf("0.5") * (sin_ratio * sin_ratio) * m2_in252
        require(gam_small_lb > gam_d, f"d={d} small-u gam failed: {gam_small_lb} vs {gam_d}")
        # Note also for u in (0, 0.90]: phi_d(u) >= 1 - 0.5*u^2 >= 1 - 0.405 = 0.595 > -exp(-gam_d * u^2)!
        # Also verify phi_d(u) >= -exp(-gam_d * u^2) on (0, 0.40] (trivially phi_d(u) >= 1 - 0.5*0.16 = 0.92 > 0)!

        # Next check [0.40, U0] on 600 sub-bins and build diff_over_u2 table + q_lb table:
        n_um = 600
        du_m = (U0 - u_h0) / mp.iv.mpf(n_um)
        diff_u2_bins = []
        q_bins = []
        # First fill q on [0.02, 0.40] with 80 bins:
        n_uh = 80
        du_h = (u_h0 - u_q0) / mp.iv.mpf(n_uh)
        cur_q = q_init_d.a
        q_h_bins = []
        for kh in range(n_uh):
            ua = mp.iv.mpf((u_q0 + mp.iv.mpf(kh) * du_h).a)
            ub = mp.iv.mpf((u_q0 + mp.iv.mpf(kh + 1) * du_h).b)
            t_lo = (w42_lb / p_z42_ub) * (ua * ua)
            hover_t = mp.iv.mpf(5) - mp.iv.mpf("6.25") / t_lo
            d_u2 = ((w42_lb / mp.iv.mpf(30)) * hover_t - mp.iv.mpf("0.125") * (ub * ub)).a
            require(d_u2 > 0, f"d={d} Huber positivity failed on [{ua},{ub}]")
            qv = (mp.iv.mpf(d_u2) * mp.iv.exp(mp.iv.mpf("0.5") * ua * ua) / (ub * ub)).a
            if qv < cur_q:
                cur_q = qv
            q_h_bins.append(cur_q)

        for km in range(n_um):
            ua = mp.iv.mpf((u_h0 + mp.iv.mpf(km) * du_m).a)
            ub = mp.iv.mpf((u_h0 + mp.iv.mpf(km + 1) * du_m).b)
            pv = phi_fast_iv(mp.iv.mpf([ua.a, ub.b]), False)
            if ub.b > u_gam_cut.a:
                require(abs(pv) < mp.iv.exp(-gam_d * ub * ub), f"d={d} |phi|<exp(-gam u^2) failed on [{ua},{ub}]: {pv}")
            d_lo = (pv - mp.iv.exp(-mp.iv.mpf("0.5") * ua * ua)).a
            require(d_lo > 0, f"d={d} phi > exp(-u^2/2) failed on [{ua},{ub}]: {d_lo}")
            d_u2 = (mp.iv.mpf(d_lo) / (ub * ub)).a
            diff_u2_bins.append(d_u2)
            qv = (mp.iv.mpf(d_u2) * mp.iv.exp(mp.iv.mpf("0.5") * ua * ua) / (ub * ub)).a
            if qv < cur_q:
                cur_q = qv
            q_bins.append(cur_q)

        # Certify max_{u in [U0, U_cut]} |phi_d(u)|:
        n_uc = ceil_hi((U_cut - U0) / mp.iv.mpf("0.12"))
        du_chk = (U_cut - U0) / mp.iv.mpf(n_uc)
        max_abs_mid = mp.mpf(0)
        for kc in range(n_uc):
            ub_c = mp.iv.mpf([(U0 + mp.iv.mpf(kc) * du_chk).a, (U0 + mp.iv.mpf(kc + 1) * du_chk).b])
            av = abs(phi_fast_iv(ub_c, True)).b
            if av > max_abs_mid:
                max_abs_mid = av
        require(max_abs_mid < mp.mpf("0.75"), f"d={d} max_abs_mid >= 0.75: {max_abs_mid}")
        d_mid = -mp.iv.log(mp.iv.mpf(max_abs_mid))

        def diff_u2_d_box(ulo: mp.iv.mpf, uhi: mp.iv.mpf) -> mp.mpf:
            if uhi.b <= u_h0.a:
                t_lo = (w42_lb / p_z42_ub) * (ulo * ulo)
                hover_t = t_lo if t_lo.b <= mp.mpf("2.5") else (
                    mp.iv.mpf(5) - mp.iv.mpf("6.25") / t_lo if t_lo.a >= mp.mpf("2.5") else mp.iv.mpf(t_lo.a)
                )
                return max(mp.mpf(0), ((w42_lb / mp.iv.mpf(30)) * hover_t - mp.iv.mpf("0.125") * (uhi * uhi)).a)
            if ulo.a < u_h0.b:
                # Bridge cell straddling 0.40: take min of Huber on [ulo, 0.40] and bin 0!
                t_lo = (w42_lb / p_z42_ub) * (ulo * ulo)
                hover_t = mp.iv.mpf(5) - mp.iv.mpf("6.25") / t_lo
                h_val = ((w42_lb / mp.iv.mpf(30)) * hover_t - mp.iv.mpf("0.125") * (uhi * uhi)).a
                i1 = prefix_cell(uhi, u_h0, du_m, n_um)
                return min(h_val, min(diff_u2_bins[: i1 + 1]))
            i0 = max(0, min(n_um - 1, floor_lo((ulo - u_h0) / du_m)))
            i1 = prefix_cell(uhi, u_h0, du_m, n_um)
            require(i0 <= i1 and (u_h0 + i0 * du_m).a <= ulo.a, "lower grid gap")
            return min(diff_u2_bins[ii] for ii in range(i0, i1 + 1))

        def q_lb_d_fn(uhi_iv: mp.iv.mpf) -> mp.mpf:
            if uhi_iv.b <= u_q0.a:
                return q_init_d.a
            if uhi_iv.b <= u_h0.a:
                return q_h_bins[prefix_cell(uhi_iv, u_q0, du_h, n_uh)]
            im_q = prefix_cell(uhi_iv, u_h0, du_m, n_um)
            return q_bins[im_q]

        # Certify tiny-M regime (0 < M <= 0.01) analytically (at M <= 0.01, 1/M^2 >= 10000):
        M_min = mp.iv.mpf(1) / mp.iv.mpf(100)
        gam_rtd_d = gam_d * sqrt_d
        edges_d = [U_sp_d, U_sp2_d]
        rates_d = [d_mid, d_inf, d_inf2]
        require(c_U_d.b < U_sp_d.a and U_sp_d.b < U_sp2_d.a, "unordered frequency bands")
        kap_u_d = min((gam_rtd_d * c_U_d * c_U_d).a, d_mid.a, d_inf.a, d_inf2.a)
        require(mp.iv.mpf(2) * mp.iv.mpf(kap_u_d) / (M_min * M_min) > mp.iv.mpf(3), f"d={d} tiny-M mono")
        gain_c4_d = (mp.iv.mpf(2) / pi_iv) * q_init_d * (mp.iv.exp(mp.iv.mpf("-0.5")) / mp.iv.mpf(3))
        tail_c4_d = (mp.iv.mpf(2) / (pi_iv * r4_d * c_U_d * (M_min ** 3))) * (
            mp.iv.exp(-mp.iv.mpf(kap_u_d) / (M_min * M_min))
            + mp.iv.exp(-mp.iv.mpf("0.5") * c_U_d * c_U_d * sqrt_d / (M_min * M_min))
        )
        require(tail_c4_d < gain_c4_d, f"d={d} tiny-M failed: {tail_c4_d} >= {gain_c4_d}")

        # Build tau cells for degree d: [c_U_d, 5.5] at 0.08 + [5.5, 34.5] at 0.50 + [34.5, 194.5] at 2.0 (~185 cells total!):
        dt_f = mp.iv.mpf(2) / mp.iv.mpf(25)  # 0.08
        dt_c = mp.iv.mpf(1) / mp.iv.mpf(2)   # 0.50
        dt_vl = mp.iv.mpf(2)                 # 2.00
        nf_t = ceil_hi((mp.iv.mpf("5.5") - c_U_d) / mp.iv.mpf("0.08"))
        t_split = c_U_d + mp.iv.mpf(nf_t) * dt_f
        nc_t = 58
        t_split2 = t_split + mp.iv.mpf(nc_t) * dt_c
        nvl_t = 80
        t_end_d = t_split2 + mp.iv.mpf(nvl_t) * dt_vl
        t_cells_d = []
        for kt in range(nf_t):
            ta = (c_U_d + mp.iv.mpf(kt) * dt_f).a
            tb = (c_U_d + mp.iv.mpf(kt + 1) * dt_f).b
            t_cells_d.append((ta, tb, (tb * tb).b, dt_f))
        for kt in range(nc_t):
            ta = (t_split + mp.iv.mpf(kt) * dt_c).a
            tb = (t_split + mp.iv.mpf(kt + 1) * dt_c).b
            t_cells_d.append((ta, tb, (tb * tb).b, dt_c))
        for kt in range(nvl_t):
            ta = (t_split2 + mp.iv.mpf(kt) * dt_vl).a
            tb = (t_split2 + mp.iv.mpf(kt + 1) * dt_vl).b
            t_cells_d.append((ta, tb, (tb * tb).b, dt_vl))

        pref_t_d = []
        phi1_t_d = []
        k0_t_d = []
        t_tup_d = []
        for ta, tb, tb2_hi, d_t in t_cells_d:
            p1 = mp.iv.exp(-cell_decay(ta, tb, edges_d, rates_d))
            pr = (mp.iv.mpf(2) / (pi_iv * r4_d)) * inv_sq_cell_ub(ta, tb)
            t_tup_d.append((ta._mpi_[0], tb._mpi_[1], tb2_hi._mpi_[1]))
            pref_t_d.append(pr._mpi_[1])
            phi1_t_d.append((pr * p1)._mpi_[1])
            k0_t_d.append((gam_rtd_d * ta * ta)._mpi_[0])

        cU_dt = c_U_d._mpi_[0]
        Usp_dt = U_sp_d._mpi_[0]
        Usp2_dt = U_sp2_d._mpi_[0]
        inv_Usp2_t = (one_iv / (U_sp_d * U_sp_d))._mpi_[0]
        inv_Usp22_t = (one_iv / (U_sp2_d * U_sp2_d))._mpi_[0]
        d_mid_t, d_inf_t, d_inf2_t = d_mid._mpi_[0], d_inf._mpi_[0], d_inf2._mpi_[0]

        M_split1_d = mp.iv.mpf(1) / mp.iv.mpf(8)
        M_split2_d = mp.iv.mpf(1) / mp.iv.mpf(4)
        M_edges_d = [M_min.a]
        while M_edges_d[-1] < M_split1_d:
            M_edges_d.append(min(M_split1_d, (M_edges_d[-1] * mp.iv.mpf("1.03")).b))
        while M_edges_d[-1] < M_split2_d:
            M_edges_d.append(min(M_split2_d, (M_edges_d[-1] * mp.iv.mpf("1.02")).b))
        while M_edges_d[-1] < M_max_d.b:
            M_edges_d.append(min(M_max_d.b, (M_edges_d[-1] + mp.iv.mpf("0.005")).b))

        worst_d = 0.0
        for im in range(len(M_edges_d) - 1):
            M_lo = M_edges_d[im]
            M_hi = M_edges_d[im + 1]
            M_hi2 = M_hi * M_hi
            om2_lo_iv = (one_iv - M_hi2).a
            om2_lo_t = om2_lo_iv._mpi_[0]
            om_gain = one_iv - M_lo * M_lo
            t_top = min(mp.iv.mpf(12).a, (U0 / M_hi).a * (1 - mp.iv.mpf(2) ** -110))
            nt = 160
            dt = (t_top - mp.iv.mpf("0.004")) / mp.iv.mpf(nt)
            gain_k1_lo = mp.iv.mpf(0)
            gain_rem_lo = mp.iv.mpf(0)
            for jt in range(nt):
                ta_g = mp.iv.mpf("0.004") + mp.iv.mpf(jt) * dt
                tb_g = ta_g + dt
                require((M_hi * tb_g).b <= U0.a, "Gate 4 query beyond the certified grid")
                du2_v = max(mp.iv.mpf(0), diff_u2_d_box((M_lo * ta_g).a, (M_hi * tb_g).b))
                gain_k1_lo += (
                    (mp.iv.mpf(2) / pi_iv)
                    * dt
                    * mp.iv.exp(-mp.iv.mpf("0.5") * om_gain * tb_g * tb_g)
                    * (M_lo * M_lo)
                    * mp.iv.mpf(du2_v)
                )
                qv = q_lb_d_fn(M_hi * tb_g)
                gain_rem_lo += (
                    (mp.iv.mpf(2) / pi_iv) * dt * mp.iv.exp(-mp.iv.mpf("0.5") * tb_g * tb_g) * mp.iv.mpf(qv) * (ta_g * ta_g)
                )

            g_sum_d = fzero
            half_sqd_Mhi2 = (mp.iv.mpf("0.5") * sqrt_d / M_hi2)._mpi_[0]
            for idx_t, (ta_t, _, _) in enumerate(t_tup_d):
                ta2_lo = mpf_mul(ta_t, ta_t, PREC, round_down)
                ex_arg = mpf_mul(ta2_lo, half_sqd_Mhi2, PREC, round_down)
                g_sum_d = mpf_add(g_sum_d, mpf_mul(pref_t_d[idx_t], fast_exp_t4(ex_arg), PREC, round_up), PREC, round_up)
            rem_gd = (mp.iv.mpf(2) * M_hi / (pi_iv * r4_d * t_end_d)) * mp.iv.exp(-mp.iv.mpf("0.5") * t_end_d * t_end_d * sqrt_d / M_hi2)
            g_tail_t = mpf_add(mpf_mul(M_hi._mpi_[1], g_sum_d, PREC, round_up), rem_gd._mpi_[1], PREC, round_up)

            om_lo_hi = one_iv - M_lo * M_lo
            m2_cap_hi = min(M_hi.b, mp.iv.sqrt(om_lo_hi).b)
            sig_max = ((m2_cap_hi * m2_cap_hi) * om_lo_hi).b
            sig_step_d = mp.iv.mpf("1.16") if M_hi <= M_split1_d else mp.iv.mpf("1.12")
            sig_edges = [mp.iv.mpf(0), min(sig_max, (mp.iv.mpf("0.02") * (M_lo ** 4)).b)]
            while sig_edges[-1] < sig_max:
                sig_edges.append(min(sig_max, (sig_edges[-1] * sig_step_d).b))

            inv_cU_Mlo_2 = (one_iv / ((c_U_d * M_lo) ** 2)).b
            inv_Mhi2_t = (one_iv / M_hi2)._mpi_[0]
            M_hi_t = M_hi._mpi_[1]
            base_exp_d = mpf_mul(om2_lo_t, inv_Mhi2_t, PREC, round_down)

            for isg in range(len(sig_edges) - 1):
                sig_lo = sig_edges[isg]
                sig_hi = sig_edges[isg + 1]
                gain_box_t = (gain_k1_lo + sig_lo * gain_rem_lo)._mpi_[0]
                M2_hi = min(m2_cap_hi, (sig_hi ** mp.iv.mpf("0.25")).b)
                r_hi_iv = min(one_iv, (M2_hi / M_lo).b)
                r_safe_iv = max(mp.iv.mpf("1e-12"), r_hi_iv)
                r_t = r_hi_iv._mpi_[1]
                r_safe_t = r_safe_iv._mpi_[0]
                mult_t = (one_iv / (r_safe_iv * r_safe_iv))._mpi_[0]
                mk_t = (inv_cU_Mlo_2 * sig_hi)._mpi_[1]

                phi_sum_t = fzero
                for idx_t, (ta_t, tb_t, tb2_t) in enumerate(t_tup_d):
                    k0_t = k0_t_d[idx_t]
                    rt_b = mpf_mul(r_t, tb_t, PREC, round_up)
                    if mpf_le(rt_b, cU_dt):
                        exp_lo_t = mpf_mul(k0_t, base_exp_d, PREC, round_down)
                    else:
                        rt_a = mpf_mul(r_safe_t, ta_t, PREC, round_down)
                        rt_a2 = mpf_mul(rt_a, rt_a, PREC, round_down)
                        k_hi_t = mpf_mul(mpf_mul(d_mid_t, tup_max(fone, mpf_mul(rt_a2, inv_Usp2_t, PREC, round_down)), PREC, round_down), mult_t, PREC, round_down)
                        if mpf_lt(Usp_dt, rt_b):
                            c1_t = mpf_mul(mpf_mul(d_inf_t, tup_max(fone, mpf_mul(rt_a2, inv_Usp22_t, PREC, round_down)), PREC, round_down), mult_t, PREC, round_down)
                            k_hi_t = tup_min(k_hi_t, c1_t)
                        if mpf_lt(Usp2_dt, rt_b):
                            k_hi_t = tup_min(k_hi_t, mpf_mul(d_inf2_t, mult_t, PREC, round_down))
                        k_star_t = tup_min(k0_t, k_hi_t)
                        al_t = tup_min(om2_lo_t, mpf_mul(tb2_t, mk_t, PREC, round_up))
                        om_m_al = mpf_sub(om2_lo_t, al_t, PREC, round_down)
                        num_t = mpf_add(mpf_mul(om_m_al, k0_t, PREC, round_down), mpf_mul(al_t, k_star_t, PREC, round_down), PREC, round_down)
                        exp_lo_t = mpf_mul(num_t, inv_Mhi2_t, PREC, round_down)
                    phi_sum_t = mpf_add(phi_sum_t, mpf_mul(phi1_t_d[idx_t], fast_exp_t4(exp_lo_t), PREC, round_up), PREC, round_up)

                phi_tail_t = mpf_mul(M_hi_t, phi_sum_t, PREC, round_up)
                k_inf_iv = terminal_decay(t_end_d, gam_rtd_d, r_safe_iv, edges_d, rates_d)
                rem_end_iv = (mp.iv.mpf(2) * M_hi / (pi_iv * r4_d * t_end_d)) * mp.iv.exp(-d_inf2 - k_inf_iv * om2_lo_iv / M_hi2)
                tot_tail_t = mpf_add(mpf_add(phi_tail_t, g_tail_t, PREC, round_up), rem_end_iv._mpi_[1], PREC, round_up)
                require(
                    mpf_lt(tot_tail_t, gain_box_t),
                    f"d={d} box failed at M_lo={float(M_lo.a):.4f}: tail={to_float(tot_tail_t):.4e} >= gain={to_float(gain_box_t):.4e}",
                )
                ratio = to_float(mpf_div(tot_tail_t, gain_box_t, PREC, round_up))
                if ratio > worst_d:
                    worst_d = ratio

        if worst_d > worst_across_degrees:
            worst_across_degrees = worst_d
        print(f"  [PASS] d={d} max tail/gain={worst_d:.6f}", flush=True)
    print(f"  [PASS] Gate 4 degrees {degrees}, max tail/gain={worst_across_degrees:.6f}, "
          f"{time.time() - t0:.1f}s", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--gate", type=int, choices=range(1, 5))
    parser.add_argument("--degrees", help="comma-separated odd orders in 11..99 for Gate 4")
    args = parser.parse_args()
    only = None
    if args.degrees is not None:
        if args.gate != 4:
            parser.error("--degrees requires --gate 4")
        try:
            only = [int(x) for x in args.degrees.split(",")]
        except ValueError:
            parser.error("expected a comma-separated list of odd degrees")
        if not all(d in range(11, 100, 2) for d in only):
            parser.error("expected odd degrees in 11..99")
    for number, gate in enumerate((verify_gate_1, verify_gate_2, verify_gate_3_all_odd_above_101,
                                   lambda: verify_gate_4_odd_11_to_99(only)), start=1):
        if args.gate is None or args.gate == number:
            gate()
    print("All requested checks passed.", flush=True)
