#!/usr/bin/env python3
"""Pure-stdlib exact rational verifier for g80 witness cover, retained-defender
pure-cost quadratic decoupling, and 128-point second-order 5-shell Stage-0 gate certificate (Refs #922, #453).

Agent-ID: gemini-41f5
Python 3 standard library only; executes identically under `python3 -IB` and `python3 -IB -O`.
AST-audited: zero floating-point literals/calls, zero Decimal usage, zero assert statements.
"""

import argparse
import ast
from fractions import Fraction as F
import hashlib
import json
from math import factorial, isqrt
from pathlib import Path
import re
import sys

sys.dont_write_bytecode = True


class VerificationError(RuntimeError):
    """Raised whenever any exact rational, symbolic, or receipt check fails."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(msg)


# ============================================================================
# 1. Exact Integer-Root & Rational Interval Helpers (Zero Float, Zero Decimal)
# ============================================================================

def isqrt_ceil(n: int) -> int:
    check(n >= 0, "isqrt_ceil requires n >= 0")
    if n == 0:
        return 0
    r = isqrt(n)
    return r if r * r == n else r + 1


def sqrt_frac_iv(q: F, scale_bits: int = 128) -> tuple[F, F]:
    """Outward rational bracket [lo, hi] enclosing sqrt(q) to 2^{-scale_bits}."""
    check(q >= 0, "sqrt_frac_iv requires q >= 0")
    if q == 0:
        return (F(0), F(0))
    # Multiply q = num / den by 2^{2*scale_bits}:
    num_scaled = q.numerator << (2 * scale_bits)
    den = q.denominator
    # We want floor/ceil of sqrt(num_scaled / den) = sqrt(num_scaled * den) / den:
    prod = num_scaled * den
    lo_i = isqrt(prod)
    hi_i = isqrt_ceil(prod)
    lo = F(lo_i, den << scale_bits)
    hi = F(hi_i, den << scale_bits)
    check(lo * lo <= q <= hi * hi, "sqrt_frac_iv soundness")
    return (lo, hi)


def machin_pi_iv() -> tuple[F, F]:
    """Outward rational bracket for pi = 16*arctan(1/5) - 4*arctan(1/239)."""
    def atan_inv(q: int, terms: int) -> tuple[F, F]:
        q2 = q * q
        p = q
        acc = F(0)
        for k in range(terms):
            term = F(1, (2 * k + 1) * p)
            acc = acc + term if k % 2 == 0 else acc - term
            p *= q2
        rem = F(1, (2 * terms + 1) * p)
        return (acc - rem, acc + rem)

    a5_lo, a5_hi = atan_inv(5, 22)
    a239_lo, a239_hi = atan_inv(239, 10)
    return (16 * a5_lo - 4 * a239_hi, 16 * a5_hi - 4 * a239_lo)


def dyadic_to_frac(dy: list) -> F:
    check(isinstance(dy, list) and len(dy) == 3, "dyadic must be [sign, mant, exp2]")
    sign, mant, exp2 = dy
    check(isinstance(sign, int) and isinstance(mant, int) and isinstance(exp2, int), "dyadic ints")
    check(sign in (0, 1) and mant >= 0, "dyadic sign/mant")
    if mant == 0:
        return F(0)
    val = F(mant << exp2, 1) if exp2 >= 0 else F(mant, 1 << (-exp2))
    return -val if sign == 1 else val


def iv_from_json(obj: dict) -> tuple[F, F]:
    check(isinstance(obj, dict) and "lo_dy" in obj and "hi_dy" in obj, "missing dyadic interval")
    lo = dyadic_to_frac(obj["lo_dy"])
    hi = dyadic_to_frac(obj["hi_dy"])
    check(lo <= hi, f"inverted interval: {lo} > {hi}")
    return (lo, hi)


def iv_add(a: tuple[F, F], b: tuple[F, F]) -> tuple[F, F]:
    return (a[0] + b[0], a[1] + b[1])


def iv_sub(a: tuple[F, F], b: tuple[F, F]) -> tuple[F, F]:
    return (a[0] - b[1], a[1] - b[0])


def iv_mul(a: tuple[F, F], b: tuple[F, F]) -> tuple[F, F]:
    pts = (a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1])
    return (min(pts), max(pts))


def iv_sq(a: tuple[F, F]) -> tuple[F, F]:
    if a[0] >= 0:
        return (a[0] * a[0], a[1] * a[1])
    if a[1] <= 0:
        return (a[1] * a[1], a[0] * a[0])
    m = max(-a[0], a[1])
    return (F(0), m * m)


def iv_div(a: tuple[F, F], b: tuple[F, F]) -> tuple[F, F]:
    check(b[0] > 0 or b[1] < 0, "interval division by zero-straddling interval")
    inv_b = (F(1) / b[1], F(1) / b[0])
    return iv_mul(a, inv_b)


def fmt_dec(q: F, digits: int = 7, *, upper: bool = False) -> str:
    scale = 10 ** digits
    if q >= 0:
        n = (q.numerator * scale + q.denominator - 1) // q.denominator if upper else (q.numerator * scale) // q.denominator
        return f"+{n // scale}.{str(n % scale).zfill(digits)}"
    aq = -q
    n = (aq.numerator * scale) // aq.denominator if upper else (aq.numerator * scale + aq.denominator - 1) // aq.denominator
    return f"-{n // scale}.{str(n % scale).zfill(digits)}"


# ============================================================================
# 2. Pinned Mathematical Specifications
# ============================================================================

PINNED_G80_ROWS = [
    ("0.6600", 6600, [591927,  67619, -52119, -30561,  4775], [18, 10]),
    ("0.7000", 7000, [640510,  82216, -58798, -34086,  6827], [18, 10]),
    ("0.7200", 7200, [665915,  90240, -62275, -35902,  8076], [19, 10]),
    ("0.7400", 7400, [692094,  98761, -65846, -37758,  9488], [19, 10]),
    ("0.7600", 7600, [719080, 107787, -69517, -39655, 11078], [19, 10]),
    ("0.7800", 7800, [746877, 117329, -73289, -41602, 12857], [15, 10]),
    ("0.7900", 7900, [761084, 122299, -75210, -42593, 13821], [15, 10]),
    ("0.8000", 8000, [775503, 127400, -77163, -43602, 14840], [15, 10]),
    ("0.8100", 8100, [790129, 132638, -79142, -44622, 15913], [15, 10]),
    ("0.8200", 8200, [804967, 138013, -81155, -45661, 17043], [15, 10]),
    ("0.8300", 8300, [820028, 143523, -83211, -46721, 18236], [15, 10]),
    ("0.8400", 8400, [835281, 149179, -85281, -47798, 19487], [15, 10]),
    ("0.8425", 8425, [839136, 150619, -85812, -48072, 19810], [15, 10]),
    ("0.8450", 8450, [842992, 152059, -86344, -48346, 20138], [15, 10]),
    ("0.8475", 8475, [846873, 153512, -86871, -48621, 20471], [15, 10]),
    ("0.8500", 8500, [850748, 154978, -87396, -48897, 20804], [15, 10]),
    ("0.8525", 8525, [854653, 156455, -87929, -49177, 21143], [15, 10]),
    ("0.8550", 8550, [858557, 157933, -88462, -49456, 21487], [15, 10]),
    ("0.8600", 8600, [866425, 160923, -89567, -50019, 22190], [15, 10]),
    ("0.8650", 8650, [874335, 163953, -90649, -50589, 22909], [15, 10]),
    ("0.8700", 8700, [882296, 167021, -91756, -51166, 23646], [15, 10]),
    ("0.8750", 8750, [890308, 170127, -92864, -51748, 24401], [15, 10]),
    ("0.8800", 8800, [898376, 173273, -93998, -52337, 25175], [15, 10]),
    ("0.8860", 8860, [908023, 177340, -94778, -52697, 26172], [15, 10]),
]

PINNED_G80_PIECES = [
    ( 1, 528000, 565000,  0),
    ( 2, 565000, 600000,  1),
    ( 3, 600000, 625000,  1),
    ( 4, 625000, 649000,  2),
    ( 5, 649000, 670000,  3),
    ( 6, 670000, 690000,  3),
    ( 7, 690000, 710000,  4),
    ( 8, 710000, 730000,  5),
    ( 9, 730000, 750000,  6),
    (10, 750000, 770000,  7),
    (11, 770000, 790000,  8),
    (12, 790000, 814821,  9),
    (13, 814821, 824892,  9),
    (14, 824892, 834936, 10),
    (15, 834936, 841205, 11),
    (16, 841205, 843712, 12),
    (17, 843712, 846219, 13),
    (18, 846219, 848723, 14),
    (19, 848723, 851232, 15),
    (20, 851232, 853737, 16),
    (21, 853737, 857495, 17),
    (22, 857495, 862498, 18),
    (23, 862498, 867501, 19),
    (24, 867501, 872505, 20),
    (25, 872505, 877504, 21),
    (26, 877504, 882990, 22),
    (27, 882990, 886227, 23),
]

M_GRID_FRACS = [
    F(2, 1), F(51, 25), F(43, 20), F(12, 5), F(29, 10), F(19, 5),
    F(11, 2), F(17, 2), F(27, 2), F(21, 1), F(31, 1), F(44, 1),
]


# ============================================================================
# 3. Gate 1: Source-Code AST Audit, C++ Zero-libm Audit, & Lean File Binding
# ============================================================================

def audit_python_source(src: str, label: str) -> None:
    tree = ast.parse(src, filename=label)
    banned_names = {"fl" + "oat", "Dec" + "imal", "com" + "plex"}
    banned_mods = {"dec" + "imal", "numpy", "scipy", "mpmath", "ctypes"}
    for node in ast.walk(tree):
        check(not isinstance(node, ast.Assert), f"{label}: assert statement forbidden")
        if isinstance(node, ast.Constant):
            check(
                isinstance(node.value, (str, bytes, int, type(None), type(...))),
                f"{label}: non-exact literal {node.value!r} forbidden",
            )
        elif isinstance(node, ast.Name):
            check(node.id not in banned_names, f"{label}: banned identifier {node.id}")
        elif isinstance(node, ast.Attribute):
            check(node.attr not in banned_names, f"{label}: banned attribute {node.attr}")
        elif isinstance(node, ast.Import):
            for alias in node.names:
                root_mod = alias.name.split(".")[0]
                check(root_mod not in banned_mods, f"{label}: banned import {alias.name}")
        elif isinstance(node, ast.ImportFrom):
            if node.module:
                root_mod = node.module.split(".")[0]
                check(root_mod not in banned_mods, f"{label}: banned from-import {node.module}")


def strip_cpp_comments_and_strings(cpp_src: str) -> str:
    # Remove block comments, line comments, and string literals in a single pass:
    pattern = re.compile(r'//.*?$|/\*.*?\*/|"(?:\\.|[^"\\])*"', re.DOTALL | re.MULTILINE)
    return pattern.sub(" ", cpp_src)


def audit_cpp_source(cpp_src: str) -> None:
    check("-ffp-contract=off" in cpp_src and "-frounding-math" in cpp_src,
          "certify_h8.cpp must document -ffp-contract=off -frounding-math")
    cleaned = strip_cpp_comments_and_strings(cpp_src)
    check("<cmath>" not in cleaned and "<math.h>" not in cleaned,
          "certify_h8.cpp must not include <cmath> or <math.h>")
    check("FE_TONEAREST" in cleaned, "certify_h8.cpp must enforce FE_TONEAREST")
    banned_libm = (
        "sqrt", "sqrtf", "sqrtl", "cbrt", "hypot", "exp", "exp2", "expm1",
        "log", "log2", "log10", "log1p", "sin", "cos", "tan", "asin", "acos",
        "atan", "atan2", "sinh", "cosh", "tanh", "erf", "erfc", "tgamma",
        "lgamma", "pow", "ldexp", "frexp", "fma",
    )
    for fn in banned_libm:
        pat = re.compile(rf"(?<![A-Za-z0-9_])(?:std::)?{fn}\s*\(")
        check(pat.search(cleaned) is None, f"certify_h8.cpp calls banned math routine '{fn}'")


def verify_lean_bindings(repo_root: Path, meta: dict) -> None:
    check(meta["witness"]["C6_lean"] == [4045313, 100000], "C6_lean metadata mismatch")
    moment_lean = (repo_root / "Grothe" / "Lower" / "Moment.lean").read_text(encoding="utf-8")
    check("def C6 : ℚ := 4045313 / 100000" in moment_lean,
          "Grothe/Lower/Moment.lean C6 binding missing")
    moments_analytic = (repo_root / "Grothe" / "LowerAnalytic" / "Moments.lean").read_text(encoding="utf-8")
    check("lemma C6_eq : C6 = 4045313 / 100000" in moments_analytic,
          "Grothe/LowerAnalytic/Moments.lean C6_eq binding missing")


# ============================================================================
# 4. Gate 2: Pi Bracket, Sharp Radius, & Six-Subspace Wick Orthogonality (H3^{ret+})
# ============================================================================

def verify_pi_and_sharp_radius(meta: dict) -> tuple[F, F]:
    pi_lo, pi_hi = machin_pi_iv()
    rec_pi = iv_from_json(meta["pi_iv"])
    check(rec_pi[0] <= pi_lo and pi_hi <= rec_pi[1], "pi_iv does not enclose Machin pi bracket")
    check(rec_pi[1] - rec_pi[0] < F(1, 10**13), "pi_iv too wide")

    rho_lo = F(886226, 1000000)
    rho_sharp = F(886227, 1000000)
    check(meta["witness"]["rho0_sharp"] == [886227, 1000000], "rho0_sharp metadata mismatch")
    check(4 * rho_lo * rho_lo < pi_lo and pi_hi < 4 * rho_sharp * rho_sharp,
          "sharp radius bracket 0.886226 < sqrt(pi)/2 < 0.886227 failed")

    rec_sp2 = iv_from_json(meta["sqrt_pi_div_two_iv"])
    check(4 * rec_sp2[0] * rec_sp2[0] <= pi_lo and pi_hi <= 4 * rec_sp2[1] * rec_sp2[1],
          "sqrt_pi_div_two_iv soundness failed")
    check(rec_sp2[1] < rho_sharp, "sqrt_pi_div_two_iv.hi < 886227/10^6 failed")
    return (pi_lo, pi_hi)


def verify_six_subspace_orthogonality() -> None:
    """Exact Gaussian Wick inner-product check over Q(sqrt(2), sqrt(3))[i] on C^3 = (z1, y1, y2).
    Represent algebraic scalars in Q[s2, s3] / (s2^2 - 2, s3^2 - 3) with basis (1, s2, s3, s2*s3)
    and complex entries (re, im) so every norm and inner product is 100% exact!
    """
    # Scalar in Q(sqrt(2), sqrt(3)): tuple (a0, a2, a3, a6) = a0 + a2*sqrt(2) + a3*sqrt(3) + a6*sqrt(6)
    ZERO_S = (F(0), F(0), F(0), F(0))
    ONE_S = (F(1), F(0), F(0), F(0))

    def s_add(x, y):
        return (x[0] + y[0], x[1] + y[1], x[2] + y[2], x[3] + y[3])

    def s_sub(x, y):
        return (x[0] - y[0], x[1] - y[1], x[2] - y[2], x[3] - y[3])

    def s_mul(x, y):
        x0, x2, x3, x6 = x
        y0, y2, y3, y6 = y
        return (
            x0 * y0 + 2 * x2 * y2 + 3 * x3 * y3 + 6 * x6 * y6,
            x0 * y2 + x2 * y0 + 3 * x3 * y6 + 3 * x6 * y3,
            x0 * y3 + 2 * x2 * y6 + x3 * y0 + 2 * x6 * y2,
            x0 * y6 + x2 * y3 + x3 * y2 + x6 * y0,
        )

    def c_add(u, v):
        return (s_add(u[0], v[0]), s_add(u[1], v[1]))

    def c_mul(u, v):
        return (s_sub(s_mul(u[0], v[0]), s_mul(u[1], v[1])),
                s_add(s_mul(u[0], v[1]), s_mul(u[1], v[0])))

    def c_conj(u):
        neg_im = (-u[1][0], -u[1][1], -u[1][2], -u[1][3])
        return (u[0], neg_im)

    ZERO_C = (ZERO_S, ZERO_S)
    INV_SQRT2 = ((F(0), F(1, 2), F(0), F(0)), ZERO_S)
    INV_SQRT6 = ((F(0), F(0), F(0), F(1, 6)), ZERO_S)
    INV_SQRT12 = ((F(0), F(0), F(1, 6), F(0)), ZERO_S)

    def c_rat(q: F, im: F = F(0)):
        return ((q, F(0), F(0), F(0)), (im, F(0), F(0), F(0)))

    # Polynomial: dict mapping exponent tuple ((a0,b0),(a1,b1),(a2,b2)) -> complex Q(sqrt2,sqrt3) coeff
    def p_add(p, q):
        out = dict(p)
        for m, v in q.items():
            nv = c_add(out.get(m, ZERO_C), v)
            if nv == ZERO_C:
                out.pop(m, None)
            else:
                out[m] = nv
        return out

    def p_scale(c, p):
        if c == ZERO_C:
            return {}
        return {m: c_mul(c, v) for m, v in p.items()}

    def p_mul(p, q):
        out = {}
        for m1, v1 in p.items():
            for m2, v2 in q.items():
                m = tuple((m1[k][0] + m2[k][0], m1[k][1] + m2[k][1]) for k in range(3))
                nv = c_add(out.get(m, ZERO_C), c_mul(v1, v2))
                if nv == ZERO_C:
                    out.pop(m, None)
                else:
                    out[m] = nv
        return out

    def p_conj(p):
        return {tuple((m[k][1], m[k][0]) for k in range(3)): c_conj(v) for m, v in p.items()}

    def wick_inner(p, q):
        """Exact L^2(CN(0, I_3)) inner product E[p * conj(q)]."""
        acc = ZERO_C
        prod = p_mul(p, p_conj(q))
        for m, v in prod.items():
            if all(m[k][0] == m[k][1] for k in range(3)):
                w = factorial(m[0][0]) * factorial(m[1][0]) * factorial(m[2][0])
                acc = c_add(acc, c_mul(c_rat(F(w)), v))
        return acc

    ONE_P = {((0, 0), (0, 0), (0, 0)): (ONE_S, ZERO_S)}
    z1 = {((1, 0), (0, 0), (0, 0)): (ONE_S, ZERO_S)}
    zb1 = p_conj(z1)
    y1 = {((0, 0), (1, 0), (0, 0)): (ONE_S, ZERO_S)}
    yb1 = p_conj(y1)
    y2 = {((0, 0), (0, 0), (1, 0)): (ONE_S, ZERO_S)}
    yb2 = p_conj(y2)

    T_z1 = p_mul(z1, zb1)
    T_y1 = p_mul(y1, yb1)

    e11_z1 = p_add(T_z1, p_scale(c_rat(F(-1)), ONE_P))
    e20_z1 = p_scale(INV_SQRT2, p_mul(z1, z1))
    e21_z1 = p_scale(INV_SQRT2, p_mul(z1, p_add(T_z1, p_scale(c_rat(F(-2)), ONE_P))))
    e12_z1 = p_conj(e21_z1)
    e32_z1 = p_scale(
        INV_SQRT12,
        p_mul(z1, p_add(p_mul(T_z1, T_z1), p_add(p_scale(c_rat(F(-6)), T_z1), p_scale(c_rat(F(6)), ONE_P)))),
    )

    # Check orthonormal visible modes:
    vis_modes = [ONE_P, z1, e11_z1, e20_z1, e21_z1, e12_z1, e32_z1]
    for i, mi in enumerate(vis_modes):
        for j, mj in enumerate(vis_modes):
            ip = wick_inner(mi, mj)
            expected = (ONE_S, ZERO_S) if i == j else ZERO_C
            check(ip == expected, f"visible Wick orthonormality failed at ({i}, {j}): {ip}")

    # Concrete remote chaos representatives on (y1, y2):
    q_rem = p_add(
        p_scale(INV_SQRT2, p_mul(y1, p_add(T_y1, p_scale(c_rat(F(-2)), ONE_P)))),
        p_scale(c_rat(F(1, 3), F(1, 5)), p_mul(p_mul(y1, y1), yb2)),
    )  # in H_{2,1}(C^2)
    Q11_y = p_add(p_add(T_y1, p_scale(c_rat(F(-1)), ONE_P)), p_scale(c_rat(F(2, 5), F(-1, 3)), p_mul(y1, yb2)))
    Q20_y = p_add(p_scale(INV_SQRT2, p_mul(y1, y1)), p_scale(c_rat(F(1, 2), F(3, 7)), p_mul(y1, y2)))
    zeta_32_rem = p_add(
        p_scale(INV_SQRT12, p_mul(y1, p_add(p_mul(T_y1, T_y1), p_add(p_scale(c_rat(F(-6)), T_y1), p_scale(c_rat(F(6)), ONE_P))))),
        p_scale(INV_SQRT6, p_mul(p_mul(y1, p_mul(y1, y1)), p_mul(yb2, yb2))),
    )  # in 1 x H_{3,2}(C^2)

    # 1) H_{1,0} orthogonality: <-xi0 * z1, tilt in H_{1,0}(y)> == 0
    tilt_y = p_add(p_scale(c_rat(F(7, 20)), y1), p_scale(c_rat(F(1, 8), F(-1, 5)), y2))
    check(wick_inner(z1, tilt_y) == ZERO_C, "H_{1,0} orthogonality failed")

    # 2) H_{2,1} orthogonality: <D_{3,h}^univ, e_{2,1}(z1)> == 0 and <D_{3,h}^univ, 1 x q_rem> == 0
    D3h_univ = p_add(p_mul(z1, Q11_y), p_mul(zb1, Q20_y))
    check(wick_inner(D3h_univ, e21_z1) == ZERO_C, "D_{3,h}^univ vs e_{2,1}(z1) orthogonality failed")
    check(wick_inner(D3h_univ, q_rem) == ZERO_C, "D_{3,h}^univ vs 1 x H_{2,1}(y) orthogonality failed")

    # 3) H_{3,2} orthogonality: C(q) = bA * q * e11(z1) + bB * conj(q) * e20(z1)
    Cq = p_add(
        p_scale(c_rat(F(-87396, 1000000)), p_mul(q_rem, e11_z1)),
        p_scale(c_rat(F(-48897, 1000000)), p_mul(p_conj(q_rem), e20_z1)),
    )
    ret_k_subspaces = [
        zeta_32_rem,                        # 1 x H_{3,2}(y)
        p_mul(e21_z1, Q11_y),               # e_{2,1}(z1) x H_{1,1}(y)
        p_mul(e12_z1, Q20_y),               # e_{1,2}(z1) x H_{2,0}(y)
        p_scale(c_rat(F(-7, 100)), e32_z1), # C * e_{3,2}(z1)
    ]
    for idx, sub_p in enumerate(ret_k_subspaces):
        check(wick_inner(Cq, sub_p) == ZERO_C, f"C(q) not orthogonal to retained H_{{3,2}} subspace {idx}")
    for i in range(4):
        for j in range(i + 1, 4):
            check(wick_inner(ret_k_subspaces[i], ret_k_subspaces[j]) == ZERO_C,
                  f"retained H_{{3,2}} subspaces {i} and {j} not orthogonal")

    # 4) Exact net quadratic budget identity for combined defender z1*Q11 - c11*e21(z1)*Q11
    #    (Theorem 1 eq. (2.2): adversary -p1*||z1*Q11||^2 + retained defender +p2*||c11*e21*Q11||^2):
    c11 = F(-3, 40)
    p1 = F(5, 4)
    p2 = F(2500, 341)
    comb_11 = p_add(p_mul(z1, Q11_y), p_scale(c_rat(-c11), p_mul(e21_z1, Q11_y)))
    norm_Q11 = wick_inner(Q11_y, Q11_y)[0][0]
    norm_comb = wick_inner(comb_11, comb_11)[0][0]
    check(norm_comb == (1 + c11 * c11) * norm_Q11, "combined Wick L2 norm failed")
    net_comb = (
        p1 * wick_inner(p_mul(z1, Q11_y), p_mul(z1, Q11_y))[0][0]
        - p2 * (c11 * c11) * wick_inner(p_mul(e21_z1, Q11_y), p_mul(e21_z1, Q11_y))[0][0]
    )
    check(net_comb == (p1 - c11 * c11 * p2) * norm_Q11, "combined net quadratic budget identity failed")
    check(p1 - c11 * c11 * p2 == F(6595, 5456) > 1, "combined net quadratic budget exact value failed")

    # 5) Exact net quadratic budget identity for purely visible odd mode e21(z1) - c0*z1 - c32*e32(z1)
    #    (Theorem 1 eq. (2.2): adversary -p1*||e21||^2 + retained defenders +||c0*z1||^2 + p2*||c32*e32||^2):
    c0_xi = F(-9, 20)
    c32_k = F(-7, 100)
    comb_vis = p_add(e21_z1, p_add(p_scale(c_rat(-c0_xi), z1), p_scale(c_rat(-c32_k), e32_z1)))
    check(wick_inner(comb_vis, comb_vis)[0][0] == 1 + c0_xi * c0_xi + c32_k * c32_k, "visible Wick L2 norm failed")
    net_vis = (
        p1 * wick_inner(e21_z1, e21_z1)[0][0]
        - (c0_xi * c0_xi) * wick_inner(z1, z1)[0][0]
        - p2 * (c32_k * c32_k) * wick_inner(e32_z1, e32_z1)[0][0]
    )
    check(net_vis == p1 - c0_xi * c0_xi - c32_k * c32_k * p2, "visible net quadratic budget identity failed")
    check(net_vis == F(137979, 136400) > 1, "visible net quadratic budget exact value failed")


# ============================================================================
# 5. Gate 3 & Gate 4: All 24 g80 Rows, Binding-Box PolyMaj Replay, 27-Piece Cover,
#    Zero-Content Shift (4.44), & Global Pure-Cost / COUPLED.md Decoupling
# ============================================================================

def verify_coupled_algebraic_lemma() -> None:
    """Verify COUPLED.md eq. (1) finite-amplitude pointwise modulus inequality:
    for A > 1 and a = A / (2A - 1) (so 1/a = 2 - 1/A),
    2*(s*x - 1) + (1 - 2*s*x + s^2)/A + (1/a)*(1 - s^2)*(1 - x^2) + (1 - s^2)*x^2
      == -(1 - 1/A) * ((s - x)^2 + s^2 * (1 - x^2)) <= 0 identically in Q[s, x]!"""
    for A_num, A_den in ((18, 10), (19, 10), (15, 10), (2, 1)):
        A = F(A_num, A_den)
        check(A > 1, "A > 1 required")
        a = A / (2 * A - 1)
        check(F(1, 2) < a < 1, "1/2 < a < 1 required")
        inv_a = F(1) / a
        check(inv_a == 2 - F(1) / A, "1/a == 2 - 1/A failed")
        # Verify polynomial identity across a 5x5 rational Vandermonde grid (degree <= 4 in (s, x)):
        for s in (F(0), F(1, 5), F(1, 2), F(4, 5), F(1)):
            for x in (F(-1), F(-1, 3), F(0), F(2, 5), F(1)):
                lhs = (
                    2 * (s * x - 1)
                    + (1 - 2 * s * x + s * s) / A
                    + inv_a * (1 - s * s) * (1 - x * x)
                    + (1 - s * s) * (x * x)
                )
                rhs = -(1 - F(1) / A) * ((s - x) ** 2 + s * s * (1 - x * x))
                check(lhs == rhs and rhs <= 0, f"COUPLED.md eq. (1) polynomial identity failed at (s={s}, x={x})")


def verify_binding_box_polymaj(rw_ints: list, box: dict, C_cert: tuple[F, F]) -> None:
    l = F(rw_ints[0], 1000000)
    beta = F(rw_ints[1], 1000000)
    bA = F(rw_ints[2], 1000000)
    bB = F(rw_ints[3], 1000000)
    p1 = F(5, 4)
    p2 = F(2500, 341)
    k_q = p1 - (bA * bA + bB * bB) * p2
    rho0 = F(886227, 1000000)
    C6 = F(4045313, 100000)
    _, ls_sq_hi = sqrt_frac_iv(1 + bA * bA + bB * bB)
    Ls_hi = 2 * ls_sq_hi
    _ = l

    sig_a = dyadic_to_frac(box["sig_a_dy"])
    sig_b = dyadic_to_frac(box["sig_b_dy"])
    nu_a = dyadic_to_frac(box["nu_a_dy"])
    nu_b = dyadic_to_frac(box["nu_b_dy"])
    box_G_hi = dyadic_to_frac(box["box_G_hi_dy"])
    check(0 <= sig_a < sig_b and nu_a < nu_b, "binding_box bounds invalid")

    s_nodes = [dyadic_to_frac(x) for x in box["s_nodes_dy"]]
    psi_hi_a = [dyadic_to_frac(x) for x in box["psi_hi_a_dy"]]
    psi_hi_b = [dyadic_to_frac(x) for x in box["psi_hi_b_dy"]]
    M = len(s_nodes)
    check(M == 374 and s_nodes[0] == 0 and s_nodes[-1] == F(15, 2), "binding_box s_nodes grid mismatch")
    for i in range(M - 1):
        check(s_nodes[i] < s_nodes[i + 1], "s_nodes strictly increasing")

    SR = s_nodes[-1]
    SR2 = SR * SR
    SR3 = SR2 * SR
    SR4 = SR2 * SR2
    SR5 = SR4 * SR

    corners = [
        (sig_a, nu_a, psi_hi_a),
        (sig_a, nu_b, psi_hi_b),
        (sig_b, nu_a, psi_hi_a),
        (sig_b, nu_b, psi_hi_b),
    ]
    check(len(box["corners_pm"]) == 4, "4 corners required")
    corner_sups = []
    for ic, (sig_c, nu_c, psi_hi) in enumerate(corners):
        pms = box["corners_pm"][ic]
        check(len(pms) == 11, "11 m-subintervals required per corner")
        base_pen = k_q * sig_c * sig_c + nu_c * nu_c * p2
        s2 = sig_c * sig_c
        s4 = s2 * s2
        s6 = s4 * s2
        best_c = None
        for im in range(11):
            a0, a1, a2, a4, a6 = (dyadic_to_frac(v) for v in pms[im])
            check(a1 >= 0 and a6 >= 0, f"PolyMaj a1,a6 >= 0 failed at corner {ic}, m_idx {im}")
            # Outer-ray positivity at SR = 15/2:
            check(a4 + 5 * SR2 * a6 >= 0, "PolyMaj P^(4)(SR) >= 0 failed")
            check(a2 + 6 * SR2 * a4 + 15 * SR4 * a6 >= 0, "PolyMaj P''(SR) >= 0 failed")
            check(a1 + 2 * SR * a2 + 4 * SR3 * a4 + 6 * SR5 * a6 >= Ls_hi, "PolyMaj P'(SR) >= Ls failed")

            # Node & chord-curvature majorization across all 373 panels on [0, 15/2]:
            p_vals = []
            p2_vals = []
            for s in s_nodes:
                ss2 = s * s
                ss4 = ss2 * ss2
                p_vals.append(a0 + a1 * s + a2 * ss2 + a4 * ss4 + a6 * ss4 * ss2)
                p2_vals.append(2 * a2 + 12 * a4 * ss2 + 30 * a6 * ss4)
            for i in range(M - 1):
                ds = s_nodes[i + 1] - s_nodes[i]
                M_pos = max(F(0), p2_vals[i], p2_vals[i + 1])
                curv = F(1, 8) * ds * ds * M_pos
                check(p_vals[i] >= psi_hi[i] + curv, f"PolyMaj panel {i} left endpoint failed")
                check(p_vals[i + 1] >= psi_hi[i + 1] + curv, f"PolyMaj panel {i} right endpoint failed")

            # Evaluate convex g(m) at endpoints ma, mb of [M_GRID[im], M_GRID[im+1]]:
            for m_pt in (M_GRID_FRACS[im], M_GRID_FRACS[im + 1]):
                dm = m_pt - 2
                _, sq_dm_hi = sqrt_frac_iv(dm)
                bm3_hi = 9 * m_pt - 12 + C6 * dm * sq_dm_hi
                val_hi = a0 + a1 * sig_c * rho0 + a2 * s2 + a4 * s4 * m_pt + a6 * s6 * bm3_hi - base_pen
                if best_c is None or val_hi > best_c:
                    best_c = val_hi
        corner_sups.append(best_c)

    curv_s = F(1, 4) * k_q * (sig_b - sig_a) ** 2
    curv_n = F(1, 4) * p2 * (nu_b - nu_a) ** 2
    recomputed_box_hi = max(corner_sups) + curv_s + curv_n
    check(recomputed_box_hi <= box_G_hi, "binding_box box_G_hi mismatch")
    check(2 * beta * beta * p1 + recomputed_box_hi <= C_cert[1],
          "binding_box exceeds C_cert.hi")


def verify_g80_rows_and_pieces(data: dict, pi_iv: tuple[F, F]) -> dict:
    meta = data["meta"]
    check(meta["witness"]["name"] == "g80", "witness name must be g80")
    check(meta["witness"]["eps1"] == [4, 5], "eps1 must be 4/5")
    check(meta["witness"]["eta"] == [341, 2500], "eta must be 341/2500")
    check(meta["witness"]["tau"] == [1000, 1403], "tau must be 1000/1403")
    check(meta["witness"]["ret_k_coeffs"] == {"c11": [-3, 40], "c20": [-3, 40], "c0_xi": [-9, 20], "c32": [-7, 100]},
          "retained k-defender coefficients mismatch")

    e1 = F(4, 5)
    eta = F(341, 2500)
    p1 = F(1) / e1
    p2 = F(1) / eta
    # Verify exact net quadratic budgets -(p1 - c^2 p2) from Theorem 1 (2.2) are strictly positive (> 1):
    c11_f, c20_f, c0_f, c32_f = F(-3, 40), F(-3, 40), F(-9, 20), F(-7, 100)
    check(p1 - c11_f * c11_f * p2 == F(6595, 5456) > 1, "net_k1 exact budget mismatch")
    check(p1 - c20_f * c20_f * p2 == F(6595, 5456) > 1, "net_k2 exact budget mismatch")
    check(p1 - c0_f * c0_f - c32_f * c32_f * p2 == F(137979, 136400) > 1, "net_k3 exact budget mismatch")
    tau = F(1000, 1403)
    rho0 = F(886227, 1000000)

    sq2_lo, sq2_hi = sqrt_frac_iv(F(2))
    sq3_lo, sq3_hi = sqrt_frac_iv(F(3))
    sqpi_lo, _ = sqrt_frac_iv(pi_iv[0])
    _, sqpi_hi = sqrt_frac_iv(pi_iv[1])

    # Verify 4-atom primal witness law admissibility in L = (L1)-(L4):
    atoms = [F(1, 25), F(1, 1), F(3, 1), F(7, 1)]
    weights = [F(15625, 51504), F(9, 16), F(19, 148), F(1, 174)]
    check(all(w > 0 for w in weights), "4-atom weights must be positive")
    check(sum(weights) == 1, "4-atom sum(w) == 1")
    check(sum(w * x for w, x in zip(weights, atoms)) == 1, "4-atom E[U] == 1")
    check(sum(w * x * x for w, x in zip(weights, atoms)) == 2, "4-atom E[U^2] == 2")
    check(sum(w * x * x * x for w, x in zip(weights, atoms)) == 6, "4-atom E[U^3] == 6 == b_m3(2)")
    e_sqrt_hi = sum(w * sqrt_frac_iv(x)[1] for w, x in zip(weights, atoms))
    check(e_sqrt_hi < sqpi_lo / 2 < rho0, "4-atom E[sqrt(U)] < sqrt(pi)/2 < rho0_sharp failed")

    rows = data["g80_rows"]
    check(len(rows) == 24, "expected 24 g80 rows")
    verify_coupled_algebraic_lemma()

    found_binding_box = False
    max_Zret_upper = F(0)
    max_local9_upper = F(0)
    max_even6_qt = F(0)
    max_even6_ac = F(0)
    max_Ac_odd6 = F(0)
    min_mu5_eff = None

    for j, r in enumerate(rows):
        exp_tag, exp_tnum, exp_ints, exp_Ac = PINNED_G80_ROWS[j]
        check(r["tag"] == exp_tag and r["t_num"] == exp_tnum, f"row {j} tag/t_num mismatch")
        check(r["ints"] == exp_ints and r["A_coup"] == exp_Ac, f"row {j} ints/A_coup mismatch")

        l = F(exp_ints[0], 1000000)
        beta = F(exp_ints[1], 1000000)
        bA = F(exp_ints[2], 1000000)
        bB = F(exp_ints[3], 1000000)
        nu5 = F(exp_ints[4], 1000000)
        k_q = p1 - (bA * bA + bB * bB) * p2
        check(k_q > 1, f"row {exp_tag} k_q > 1 failed")

        # Algebraic root-uniqueness premises:
        alp = -bA
        gamB_lo, gamB_hi = (-bB) / sq2_hi, (-bB) / sq2_lo
        a0 = 1 - alp
        a2_hi = alp + gamB_hi
        d2_lo = alp - gamB_hi
        c0_lo = l - 2 * beta + sq3_lo * nu5
        c0_hi = l - 2 * beta + sq3_hi * nu5
        c1_lo = beta - sq3_hi * nu5
        c2_lo = nu5 / (2 * sq3_hi)
        check(alp > 0 and gamB_lo > 0, f"row {exp_tag} alp, gamB > 0")
        check(a0 > F(17, 20) and d2_lo > F(3, 200), f"row {exp_tag} a0, d2 bounds")
        check(c0_lo > F(2, 5) and c1_lo > F(1, 25) and c2_lo > 0, f"row {exp_tag} g(T) positivity")
        check(3 * a0 * c1_lo - a2_hi * c0_hi > F(1, 20), f"row {exp_tag} psi'(r) monotonicity")

        # Law cap, rigorous law-cap enclosure G_plus_iv = [G_plus_lo, G_plus_hi] (G_plus_lo = max(S5_gauss_lo, G_4atom_lo) <= G_j^+), & 4-atom primal witness check:
        C_cert = iv_from_json(r["C_cert"])
        G_plus_iv = iv_from_json(r["G_plus_iv"])
        check(C_cert[1] - C_cert[0] < F(3, 100), f"row {exp_tag} C_cert 4-atom bracket width >= 0.03")
        if j >= 12:
            check(G_plus_iv[1] - G_plus_iv[0] < F(25, 1000000),
                  f"row {exp_tag} peak-band G_plus_iv width >= 2.5e-5: {G_plus_iv[1] - G_plus_iv[0]}")
        pw = r["primal_4atom"]
        sig_w = F(pw["sig"][0], pw["sig"][1])
        nu_w = F(pw["nu"][0], pw["nu"][1])
        check(len(pw["psi_atoms"]) == 4, "4 psi_atoms required")
        psi_at = [iv_from_json(x) for x in pw["psi_atoms"]]
        G_lb = sum(w * pa[0] for w, pa in zip(weights, psi_at)) - k_q * sig_w * sig_w - nu_w * nu_w * p2
        C_lb = 2 * beta * beta * p1 + G_lb
        check(C_cert[0] <= C_lb <= C_cert[1], f"row {exp_tag} primal 4-atom C_lb bracket mismatch")

        # Verify closed-form F(nu_plain) - F(nu5) = (nu_plain - nu5)^2 / eta:
        F_nu5 = iv_from_json(r["F_nu5"])
        F_plain = iv_from_json(r["F_nu_plain"])
        nu_plain_lo = eta * (sqpi_lo / 2) * (sq3_lo / 8)
        nu_plain_hi = eta * (sqpi_hi / 2) * (sq3_hi / 8)
        diff_lo = max(F(0), nu_plain_lo - nu5)
        diff_hi = max(abs(nu_plain_lo - nu5), abs(nu_plain_hi - nu5))
        closed_gain_lo = diff_lo * diff_lo * p2
        closed_gain_hi = diff_hi * diff_hi * p2
        obs_gain = iv_sub(F_plain, F_nu5)
        # Intervals must overlap with zero slack!
        check(obs_gain[0] <= closed_gain_hi and closed_gain_lo <= obs_gain[1],
              f"row {exp_tag} closed-form zero-content gain mismatch")

        if "binding_box" in r:
            check(exp_tag == "0.8500", "expected binding_box on peak row 0.8500")
            verify_binding_box_polymaj(exp_ints, r["binding_box"], C_cert)
            found_binding_box = True

        # Pure-cost checks:
        pc = r["pure_cost"]
        Z0 = iv_from_json(pc["Z0"])
        Zret = iv_from_json(pc["Z_ret"])
        if j <= 8:
            check(Z0[0] > 1, f"row {exp_tag} expected plain Z0 > 1")
        else:
            check(Z0[1] < 1, f"row {exp_tag} expected plain Z0 < 1")
        check(Zret[1] < Z0[0], f"row {exp_tag} expected retained Z_ret < Z0 strictly")
        if j >= 7:
            check(Zret[1] < 1, f"row {exp_tag} Z_ret < 1 failed: {Zret[1]}")
            if Zret[1] > max_Zret_upper:
                max_Zret_upper = Zret[1]

        s_tail_lo = dyadic_to_frac(pc["s_tail_lo_dy"])
        t9_hi = dyadic_to_frac(pc["tail_9_hi_dy"])
        t6e_hi = dyadic_to_frac(pc["tail_6_even_hi_dy"])
        t6_hi = dyadic_to_frac(pc["tail_6_hi_dy"])
        loc9 = dyadic_to_frac(pc["local9_hi_dy"])
        e6_qt = dyadic_to_frac(pc["even6_qt_hi_dy"])
        e6_ac = dyadic_to_frac(pc["even6_acoup_hi_dy"])
        od6_hi = dyadic_to_frac(pc["odd6_over_p2_hi_dy"])
        Ac_od6 = dyadic_to_frac(pc["Acoup_times_odd6_hi_dy"])
        mu5_lo = dyadic_to_frac(pc["mu5_eff_lo_dy"])
        A_coup = F(exp_Ac[0], exp_Ac[1])

        check(s_tail_lo > 18 and t9_hi < F(1, 2) and t6e_hi < F(1, 10) and t6_hi < F(1, 10),
              f"row {exp_tag} tail bounds")
        check(t9_hi <= loc9, f"row {exp_tag} local9 < tail_9_hi")
        if j >= 7:
            check(loc9 < 1, f"row {exp_tag} local9 < 1 failed: {loc9}")
            if loc9 > max_local9_upper:
                max_local9_upper = loc9
        check(t6e_hi <= e6_qt < F(3, 4), f"row {exp_tag} even6_qt < 3/4 failed: {e6_qt}")
        check(t6e_hi <= e6_ac < F(17, 20), f"row {exp_tag} even6_acoup < 17/20 failed: {e6_ac}")
        check(A_coup * od6_hi <= Ac_od6 < 1, f"row {exp_tag} A_coup * odd6 < 1 failed: {Ac_od6}")
        min_req_mu5 = F(1, 4) if j <= 4 else F(3, 2)
        check(mu5_lo <= p2 * (1 - Ac_od6) and mu5_lo > min_req_mu5, f"row {exp_tag} mu5_eff_lo check failed")
        check(pc["n_slabs"] >= 72, f"row {exp_tag} n_slabs >= 72")

        max_even6_qt = max(max_even6_qt, e6_qt)
        max_even6_ac = max(max_even6_ac, e6_ac)
        max_Ac_odd6 = max(max_Ac_odd6, Ac_od6)
        if min_mu5_eff is None or mu5_lo < min_mu5_eff:
            min_mu5_eff = mu5_lo

    check(found_binding_box, "missing binding_box export on peak row 0.8500")

    # Verify all 27 contiguous pieces covering [528000/10^6, 886227/10^6]:
    pieces = data["g80_pieces"]
    check(len(pieces) == 27, "expected 27 g80 pieces")
    min_room_lo = None
    max_zc_share_hi = F(0)
    violated_4atom_ids = []
    violated_law_ids = []
    breaks_seen = set()

    for p_idx, pc in enumerate(pieces):
        exp_id, exp_a, exp_b, exp_ridx = PINNED_G80_PIECES[p_idx]
        check(pc["id"] == exp_id and pc["a_1e6"] == exp_a and pc["b_1e6"] == exp_b and pc["row_idx"] == exp_ridx,
              f"piece {exp_id} spec mismatch")
        if p_idx > 0:
            check(exp_a == PINNED_G80_PIECES[p_idx - 1][2], f"piece {exp_id} contiguity broken")
        breaks_seen.add(exp_a)
        breaks_seen.add(exp_b)

        r = rows[exp_ridx]
        l = F(r["ints"][0], 1000000)
        beta = F(r["ints"][1], 1000000)
        C_cert = iv_from_json(r["C_cert"])
        G_plus_iv = iv_from_json(r["G_plus_iv"])
        C_law_lo = 2 * beta * beta * p1 + G_plus_iv[0]
        ta = F(exp_a, 1000000)
        tb = F(exp_b, 1000000)
        pa_hi = ta * ta - 2 * l * ta + C_cert[1]
        pb_hi = tb * tb - 2 * l * tb + C_cert[1]
        worst_V_hi = max(pa_hi, pb_hi)
        worst_V_law_lo = max(ta * ta - 2 * l * ta + C_law_lo, tb * tb - 2 * l * tb + C_law_lo)
        room_law_hi = tau - worst_V_law_lo

        V_hi_iv = iv_from_json(pc["V_hi"])
        room_iv = iv_from_json(pc["room"])
        check(worst_V_hi <= V_hi_iv[1] and V_hi_iv[1] < tau, f"piece {exp_id} V_hi < 1000/1403 failed")
        exact_room_lo = tau - V_hi_iv[1]
        check(room_iv[0] <= exact_room_lo and room_iv[0] > F(40, 1000000),
              f"piece {exp_id} room_lo > 40e-6 failed: {room_iv[0]}")
        if min_room_lo is None or room_iv[0] < min_room_lo:
            min_room_lo = room_iv[0]

        zc_gain = iv_from_json(pc["zc_gain"])
        zc_sh = iv_from_json(pc["zc_share"])
        if exp_ridx < 23:
            check(zc_sh[1] < F(7, 20), f"piece {exp_id} zero-content share < 7/20 failed")
            if zc_sh[1] > max_zc_share_hi:
                max_zc_share_hi = zc_sh[1]
        if zc_gain[0] > room_iv[1]:
            check(pc["fund_full_violated"] is True, f"piece {exp_id} fund_full_violated flag wrong")
            violated_4atom_ids.append(exp_id)
        if zc_gain[0] > room_law_hi:
            violated_law_ids.append(exp_id)

    check({528000, 600000, 649000, 886227}.issubset(breaks_seen),
          "required break points {0.528, 0.600, 0.649, 0.886227} missing")
    check(violated_law_ids == list(range(12, 23)),
          f"expected exact naive fundFull room violation on P12..P22, got {violated_law_ids}")
    check(violated_4atom_ids == [12, 13, 14, 15, 20, 21, 22],
          f"unexpected 4-atom fund_full_violated set: {violated_4atom_ids}")

    return {
        "min_room_lo": min_room_lo,
        "max_Zret_upper": max_Zret_upper,
        "max_local9_upper": max_local9_upper,
        "max_even6_qt": max_even6_qt,
        "max_even6_ac": max_even6_ac,
        "max_Ac_odd6": max_Ac_odd6,
        "min_mu5_eff": min_mu5_eff,
        "max_zc_share_hi": max_zc_share_hi,
    }


# ============================================================================
# 6. Gate 5: Symbolic SOS Identity & Threshold Replay of Second-Order 5-Shell Stage-0 Samples (Refs #922)
# ============================================================================

def verify_symbolic_sos_identity() -> None:
    """Verify the exact 4-term dependency-free Slice-Gram SOS polynomial identity in
    Q[n, h, b, y, z][C22, C11, C31, C20] (S0RG Theorem 3):
      N_tot * chi - 42 * (C22*u4 + C11*u2 + C31*v4 + C20*v2)
        == lam1*(n + b - 3*y + z) + lam2*(n - b) + lam3*(z - y) + lam4*(n + h - 2*z)."""
    def eval_both(n: F, h: F, b: F, y: F, z: F, C22: F, C11: F, C31: F, C20: F) -> tuple[F, F]:
        u2 = 16 * n + 4 * h + 16 * z
        u4 = 16 * n + 4 * h + 16 * b + 96 * y - 32 * z
        v2 = 32 * b
        v4 = 96 * y
        chi = 32 * n + 8 * h + 32 * b + 96 * y
        N_tot = 25 * C22 + 9 * C11 + 24 * C31 + 8 * C20
        lhs = N_tot * chi - 42 * (C22 * u4 + C11 * u2 + C31 * v4 + C20 * v2)

        lam1 = 112 * C22 + 672 * C31 - 448 * C20
        lam2 = -16 * C22 - 288 * C11 - 96 * C31 + 640 * C20
        lam3 = 1296 * C22 - 864 * C11 - 288 * C31 + 576 * C20
        lam4 = 32 * C22 - 96 * C11 + 192 * C31 + 64 * C20
        rhs = lam1 * (n + b - 3 * y + z) + lam2 * (n - b) + lam3 * (z - y) + lam4 * (n + h - 2 * z)
        return (lhs, rhs)

    # Check equality on all 4x5 = 20 basis monomials (exact coefficient-by-coefficient proof!):
    for ic in range(4):
        C = [F(1 if m == ic else 0) for m in range(4)]
        for iv in range(5):
            V5 = [F(1 if k == iv else 0) for k in range(5)]
            lhs, rhs = eval_both(*V5, *C)
            check(lhs == rhs, f"SOS basis identity mismatch at C_{ic}, V_{iv}: {lhs} != {rhs}")

    # Check vanishing at unit e_{2,1}(y_1): (n, h, b, y, z) = (1/4, 1/4, 1/4, 1/4, 1/4) -> (chi,u4,u2,v4,v2)=(42,25,9,24,8):
    lhs_e21, rhs_e21 = eval_both(F(1, 4), F(1, 4), F(1, 4), F(1, 4), F(1, 4), F(7), F(-3), F(11), F(5))
    check(lhs_e21 == 0 and rhs_e21 == 0, "SOS identity must vanish at e_{2,1}(y_1)")


def replay_radon_c0_sample(sp: dict) -> tuple[tuple[F, F], tuple[F, F]]:
    p1 = F(sp["eps1"][1], sp["eps1"][0])
    p2 = F(sp["eta"][1], sp["eta"][0])
    rd = sp["radon_c0"]

    kap_D = iv_from_json(rd["kap_D"])
    g1 = [iv_from_json(x) for x in rd["g1"]]
    m2 = [iv_from_json(x) for x in rd["m2"]]
    P = [iv_from_json(x) for x in rd["P"]]
    Q = [iv_from_json(x) for x in rd["Q"]]
    check(kap_D[0] > 0, f"{sp['id']}: kap_D > 0 failed")

    half = (F(1, 2), F(1, 2))
    two = (F(2), F(2))
    four = (F(4), F(4))
    p1_iv = (p1, p1)
    p2_iv = (p2, p2)

    M22_re = iv_sub(p2_iv, iv_mul(half, iv_sub(P[0], Q[0])))
    M22_im = iv_sub(p2_iv, iv_mul(half, iv_add(P[0], Q[0])))
    C22 = iv_div(iv_sq(g1[0]), iv_mul(four, M22_re))

    K11_aa = iv_sub(p2_iv, iv_mul(half, iv_sub(P[2], Q[2])))
    M11_im = iv_sub(p2_iv, iv_mul(half, iv_add(P[2], Q[2])))
    K11_dd = iv_add(p1_iv, iv_mul(half, iv_sub(P[0], Q[0])))
    K11_ad = iv_mul(half, iv_sub(P[1], Q[1]))
    M11_sc = iv_add(K11_aa, iv_div(iv_sq(K11_ad), K11_dd))
    C11_pl = iv_div(iv_sq(g1[1]), iv_mul(four, K11_aa))
    C11_rt = iv_sub(
        iv_div(iv_sq(iv_sub(g1[1], iv_div(iv_mul(K11_ad, g1[0]), K11_dd))), iv_mul(four, M11_sc)),
        iv_div(iv_sq(g1[0]), iv_mul(four, K11_dd)),
    )

    M31 = iv_sub(p2_iv, iv_mul(half, P[0]))
    C31 = iv_div(iv_sq(m2[0]), iv_mul(four, M31))

    A00 = iv_sub(p2_iv, iv_mul(half, P[2]))
    A11 = iv_sub(p2_iv, iv_mul(half, P[3]))
    A01 = iv_mul(half, Q[5])
    detA = iv_sub(iv_mul(A00, A11), iv_sq(A01))
    D22 = iv_add(p1_iv, iv_mul(half, P[0]))
    B0 = iv_mul(half, P[1])
    B1 = (-iv_mul(half, Q[4])[1], -iv_mul(half, Q[4])[0])
    M00 = iv_add(A00, iv_div(iv_sq(B0), D22))
    M11 = iv_add(A11, iv_div(iv_sq(B1), D22))
    M01 = iv_add(A01, iv_div(iv_mul(B0, B1), D22))
    detM = iv_sub(iv_mul(M00, M11), iv_sq(M01))

    num_pl = iv_sub(iv_add(iv_mul(A11, iv_sq(m2[1])), iv_mul(A00, iv_sq(m2[2]))),
                    iv_mul(two, iv_mul(A01, iv_mul(m2[1], m2[2]))))
    C20_pl = iv_div(num_pl, iv_mul(four, detA))

    l0 = iv_sub(m2[1], iv_div(iv_mul(B0, m2[0]), D22))
    l1 = iv_sub(m2[2], iv_div(iv_mul(B1, m2[0]), D22))
    num_rt = iv_sub(iv_add(iv_mul(M11, iv_sq(l0)), iv_mul(M00, iv_sq(l1))),
                    iv_mul(two, iv_mul(M01, iv_mul(l0, l1))))
    C20_rt = iv_sub(iv_div(num_rt, iv_mul(four, detM)), iv_div(iv_sq(m2[0]), iv_mul(four, D22)))

    margins = [M22_re, M22_im, K11_aa, M11_im, K11_dd, M11_sc, M31, A00, A11, detA, D22, M00, M11, detM]
    check(min(x[0] for x in margins) > F(1, 2), f"{sp['id']}: concavity margin <= 1/2")

    def lin4(c22, c11, c31, c20, w0, w1, w2, w3):
        acc = (F(0), F(0))
        for w, iv in ((w0, c22), (w1, c11), (w2, c31), (w3, c20)):
            acc = iv_add(acc, iv_mul((F(w), F(w)), iv))
        return acc

    N_pl = lin4(C22, C11_pl, C31, C20_pl, 25, 9, 24, 8)
    N_rt = lin4(C22, C11_rt, C31, C20_rt, 25, 9, 24, 8)
    plain_iv = iv_div(N_pl, iv_mul((F(42), F(42)), kap_D))
    ret_iv = iv_div(N_rt, iv_mul((F(42), F(42)), kap_D))

    lam1 = lin4(C22, C11_rt, C31, C20_rt, 112, 0, 672, -448)
    lam2 = lin4(C22, C11_rt, C31, C20_rt, -16, -288, -96, 640)
    lam3 = lin4(C22, C11_rt, C31, C20_rt, 1296, -864, -288, 576)
    lam4 = lin4(C22, C11_rt, C31, C20_rt, 32, -96, 192, 64)
    check(min(lam1[0], lam2[0], lam3[0], lam4[0]) > 0, f"{sp['id']}: SOS multiplier <= 0")
    check(ret_iv[1] < F(7, 20), f"{sp['id']}: c->0+ retained all-dim sup >= 7/20")

    rec_plain = iv_from_json(rd["plain_e21"])
    rec_ret = iv_from_json(rd["ret_sup_all_dim"])
    # Replayed Fraction intervals must overlap receipt intervals:
    check(plain_iv[0] <= rec_plain[1] and rec_plain[0] <= plain_iv[1], f"{sp['id']}: plain_e21 replay mismatch")
    check(ret_iv[0] <= rec_ret[1] and rec_ret[0] <= ret_iv[1], f"{sp['id']}: ret_sup replay mismatch")
    return (plain_iv, ret_iv)


def verify_stage0_samples(data: dict) -> dict:
    verify_symbolic_sos_identity()
    samples = data["stage0_samples"]
    check(len(samples) == 8, "expected 8 Stage-0 samples")
    expected_ids = ["g80_0.80", "g80_0.85", "g81_0.80", "g81_0.85",
                    "g82_0.80", "g82_0.85", "g83_0.80", "g83_0.85"]
    exp_grid = [(c, sm) for c in ([1, 10], [3, 10], [3, 5], [1, 1])
                for sm in ([1, 2], [9, 10], [1, 1], [11, 10])]

    summary = {}
    for idx, sp in enumerate(samples):
        sid = sp["id"]
        check(sid == expected_ids[idx], f"Stage-0 sample id mismatch: {sid}")
        plain_c0, ret_c0 = replay_radon_c0_sample(sp)
        if sp["game"] == "g83":
            check(plain_c0[0] > F(7, 20), f"{sid}: expected plain c->0+ e21 share > 7/20 on g83")

        fg = sp["finite_gate"]
        pts = fg["pts"]
        check(len(pts) == 16, f"{sid}: expected 16 finite gate points")
        max_m0 = None
        max_m1 = None
        max_m2 = None
        for q, pt in enumerate(pts):
            check([pt["c"], pt["sm"]] == list(exp_grid[q]), f"{sid} gate point {q} grid mismatch")
            denom = iv_from_json(pt["denom"])
            check(denom[0] > 0, f"{sid} gate point {q} denom <= 0")
            m0_hi = dyadic_to_frac(pt["M0_hi_dy"])
            m1 = iv_from_json(pt["M1"])
            m2 = iv_from_json(pt["M2"])
            check(m2[1] <= m1[1] + F(1, 10**9), f"{sid} gate point {q}: adding k-defenders increased saddle")
            if sp["game"] == "g80":
                check(m1[1] < 0 and m2[1] < 0, f"{sid} gate point {q}: expected M1, M2 < 0 on g80")
            elif sp["game"] == "g81":
                check(m1[1] < F(1, 100) and m2[1] < F(1, 100), f"{sid} gate point {q}: expected M1, M2 < 1/100 on g81")
            else:
                check(m1[1] < F(7, 20) and m2[1] < F(1, 5), f"{sid} gate point {q}: M1 < 7/20 or M2 < 1/5 failed")
            max_m0 = m0_hi if max_m0 is None else max(max_m0, m0_hi)
            max_m1 = m1[1] if max_m1 is None else max(max_m1, m1[1])
            max_m2 = m2[1] if max_m2 is None else max(max_m2, m2[1])

        check(max_m1 <= dyadic_to_frac(fg["max_M1_hi_dy"]), f"{sid}: max_M1_hi_dy mismatch")
        check(max_m2 <= dyadic_to_frac(fg["max_M2_hi_dy"]), f"{sid}: max_M2_hi_dy mismatch")
        summary[sid] = (plain_c0[1], ret_c0[1], max_m0, max_m1, max_m2)
    return summary


# ============================================================================
# 7. Top-Level Verification Entrypoint
# ============================================================================

def run_all_checks(
    data: dict,
    cpp_src: str,
    repo_root: Path,
    result_size_bytes: int,
    *,
    audit_self_files: tuple[Path, ...] = (),
) -> dict:
    for py_path in audit_self_files:
        if py_path.exists():
            audit_python_source(py_path.read_text(encoding="utf-8"), py_path.name)

    check(result_size_bytes < 300_000, f"result.json exceeds 300 KB cap: {result_size_bytes} bytes")
    audit_cpp_source(cpp_src)

    cpp_sha = hashlib.sha256(cpp_src.encode("utf-8")).hexdigest()
    check(data["meta"]["source_sha256"] == cpp_sha,
          f"certify_h8.cpp SHA-256 mismatch: receipt={data['meta']['source_sha256']} != actual={cpp_sha}")
    check(data["meta"]["agent_id"] == "gemini-41f5", "agent_id mismatch")

    verify_lean_bindings(repo_root, data["meta"])
    pi_iv = verify_pi_and_sharp_radius(data["meta"])
    verify_six_subspace_orthogonality()
    g80_summary = verify_g80_rows_and_pieces(data, pi_iv)
    s0_summary = verify_stage0_samples(data)
    return {"g80": g80_summary, "stage0": s0_summary}


def load_json_exact(path: Path) -> tuple[dict, int]:
    raw_bytes = path.read_bytes()
    text = raw_bytes.decode("utf-8")
    return (json.loads(text, parse_float=F, parse_int=int), len(raw_bytes))


def main() -> int:
    here = Path(__file__).resolve().parent
    repo_root = here.parents[3]
    parser = argparse.ArgumentParser(description="Pure-Fraction verifier for g80 H8 & Stage-0 certificate")
    parser.add_argument("--result", type=Path, default=here / "result.json")
    parser.add_argument("--cpp", type=Path, default=here / "certify_h8.cpp")
    parser.add_argument("--quiet", action="store_true")
    args = parser.parse_args()

    data, nbytes = load_json_exact(args.result)
    cpp_src = args.cpp.read_text(encoding="utf-8")
    self_files = (Path(__file__).resolve(), here / "test_controls.py")
    out = run_all_checks(data, cpp_src, repo_root, nbytes, audit_self_files=self_files)

    if not args.quiet:
        g = out["g80"]
        print("[verify.py] ALL EXACT RATIONAL, SYMBOLIC, AND CERTIFICATE CHECKS PASSED.")
        print(f"  receipt size          : {nbytes} bytes (< 300000)")
        print(f"  27-piece min room     : {fmt_dec(g['min_room_lo'], 7)} (below 1000/1403)")
        print(f"  max Z_ret (0.80..886) : {fmt_dec(g['max_Zret_upper'], 6, upper=True)} (< 1 on 17 rows)")
        print(f"  max local9 (0.80..886): {fmt_dec(g['max_local9_upper'], 6, upper=True)} (< 1 on 17 rows)")
        print(f"  max even6 qt (1/2)    : {fmt_dec(g['max_even6_qt'], 6, upper=True)} (< 0.75 on all 24 rows)")
        print(f"  max even6 a_coup      : {fmt_dec(g['max_even6_ac'], 6, upper=True)} (< 0.85 on all 24 rows)")
        print(f"  max A_coup * odd6/p2  : {fmt_dec(g['max_Ac_odd6'], 6, upper=True)} (< 1 on all 24 rows)")
        print(f"  min mu5_eff_lo        : {fmt_dec(g['min_mu5_eff'], 6)} (> 0.25 on 0.66..0.76, > 1.50 on 0.78..0.886)")
        print(f"  max zero-content sh   : {fmt_dec(g['max_zc_share_hi'], 6, upper=True)} (< 0.35)")
        for sid, vals in out["stage0"].items():
            print(f"  Stage-0 {sid:8s} : c0_ret<={fmt_dec(vals[1], 5, upper=True)} | "
                  f"finite M0<={fmt_dec(vals[2], 5, upper=True)} "
                  f"M1<={fmt_dec(vals[3], 5, upper=True)} "
                  f"M2<={fmt_dec(vals[4], 5, upper=True)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
