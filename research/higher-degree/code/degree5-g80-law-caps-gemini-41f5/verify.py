#!/usr/bin/env python3
"""Pure-stdlib exact rational verifier for g80 = (1, -4/5, 341/2500) sharp-radius
law-layer caps (H4_j) and (E1)-(E3) envelope at tau = 1000/1403 (Refs #453, #625).

Agent-ID: gemini-41f5

Run with:
    python3 -IB -O research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/verify.py

Strict discipline:
- Python 3 standard library only (`argparse`, `ast`, `fractions.Fraction`, `hashlib`,
  `json`, `math.comb`, `math.isqrt`, `pathlib`, `re`, `subprocess`, `sys`, `tempfile`).
- Zero floating-point literals, calls, or conversions (AST-audited).
- Zero `Decimal` or `complex` usage (AST-audited).
- Zero `assert` statements so `python3 -IB` and `python3 -IB -O` execute identically.
"""

import argparse
import ast
from fractions import Fraction as F
import hashlib
import json
from math import comb, isqrt
from pathlib import Path
import re
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[3]
MAX_FILE_BYTES = 300 * 1024


class VerificationError(RuntimeError):
    """Raised whenever any exact rational, symbolic, or receipt check fails."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(f"CERTIFICATION FAILURE: {msg}")


# ============================================================================
# 1. Exact Integer-Root, Machin Pi, & Rational Interval Helpers
# ============================================================================

def isqrt_ceil(n: int) -> int:
    check(n >= 0, "isqrt_ceil requires n >= 0")
    if n == 0:
        return 0
    r = isqrt(n)
    return r if r * r == n else r + 1


def sqrt_frac_iv(q: F, scale_bits: int = 160) -> tuple[F, F]:
    """Outward rational bracket [lo, hi] enclosing sqrt(q) to 2^{-scale_bits}."""
    check(q >= 0 and scale_bits >= 16, "sqrt_frac_iv domain")
    if q == 0:
        return (F(0), F(0))
    num_scaled = q.numerator << (2 * scale_bits)
    den = q.denominator
    prod = num_scaled * den
    lo_i = isqrt(prod)
    hi_i = isqrt_ceil(prod)
    lo = F(lo_i, den << scale_bits)
    hi = F(hi_i, den << scale_bits)
    check(lo * lo <= q <= hi * hi, "sqrt_frac_iv soundness")
    return (lo, hi)


def atan_recip_bracket(n: int, pairs: int) -> tuple[F, F]:
    """Alternating-series rational bracket for arctan(1/n) using 2*pairs terms."""
    check(n >= 2 and pairs >= 1, "atan_recip_bracket domain")
    x = F(1, n)
    lo = F(0)
    for m in range(pairs):
        k_pos = 2 * m
        k_neg = 2 * m + 1
        t_pos = (x ** (2 * k_pos + 1)) / (2 * k_pos + 1)
        t_neg = (x ** (2 * k_neg + 1)) / (2 * k_neg + 1)
        check(t_pos > t_neg > 0, "strictly decreasing alternating terms")
        lo += t_pos - t_neg
    next_pos = (x ** (4 * pairs + 1)) / (4 * pairs + 1)
    hi = lo + next_pos
    check(0 < lo < hi, "positive arctan bracket")
    return (lo, hi)


def machin_pi_iv() -> tuple[F, F]:
    """Certify Machin's Z[i] identity (5+i)^4 (239-i) = 114244(1+i) and bracket pi."""
    def mul_zi(a: tuple[int, int], b: tuple[int, int]) -> tuple[int, int]:
        return (a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0])

    z5_2 = mul_zi((5, 1), (5, 1))
    z5_4 = mul_zi(z5_2, z5_2)
    prod = mul_zi(z5_4, (239, -1))
    check(prod == (114244, 114244), "Machin Z[i] identity failed")
    a5_lo, a5_hi = atan_recip_bracket(5, 14)
    a239_lo, a239_hi = atan_recip_bracket(239, 7)
    pi_lo = 16 * a5_lo - 4 * a239_hi
    pi_hi = 16 * a5_hi - 4 * a239_lo
    check(pi_lo < pi_hi and pi_hi - pi_lo < F(1, 10 ** 32), "pi bracket width < 10^-32")
    check(
        F(314159265358979323846, 10 ** 20) < pi_lo < pi_hi < F(314159265358979323847, 10 ** 20),
        "consistency with Mathlib 20-digit pi bounds",
    )
    return (pi_lo, pi_hi)


def asin_frac_iv(u: F, terms: int = 28) -> tuple[F, F]:
    """Outward rational bracket for arcsin(u) on u in [0, 1]."""
    check(F(0) <= u <= F(1), "asin_frac_iv domain [0, 1]")
    pi_lo, pi_hi = machin_pi_iv()
    if u == 0:
        return (F(0), F(0))
    if u == 1:
        return (pi_lo / 2, pi_hi / 2)

    def series_small(x: F) -> tuple[F, F]:
        # Valid for 0 <= x <= 3/4: sum_{k>=0} (2k choose k) / (4^k (2k+1)) x^{2k+1}
        x2 = x * x
        check(x2 <= F(9, 16), "series_small requires x <= 3/4")
        acc = F(0)
        p = x
        binom_div_4k = F(1)
        for k in range(terms):
            if k > 0:
                binom_div_4k = binom_div_4k * F(2 * k - 1, 2 * k)
            acc += binom_div_4k * p / (2 * k + 1)
            p *= x2
        # Geometric tail bound for k >= terms: term_terms / (1 - x^2)
        next_coef = binom_div_4k * F(2 * terms - 1, 2 * terms) / (2 * terms + 1)
        rem_hi = (next_coef * p) / (1 - x2)
        return (acc, acc + rem_hi)

    if u <= F(7, 10):
        return series_small(u)
    # Identity arcsin(u) = pi/2 - 2 * arcsin(sqrt((1 - u) / 2)):
    w_lo, w_hi = sqrt_frac_iv((1 - u) / 2, 160)
    s_lo, _ = series_small(w_lo)
    _, s_hi = series_small(w_hi)
    return (max(F(0), pi_lo / 2 - 2 * s_hi), pi_hi / 2 - 2 * s_lo)


def dyadic_to_frac(dy: list) -> F:
    check(isinstance(dy, list) and len(dy) == 3, "dyadic must be [sign, mant, exp2]")
    sign, mant, exp2 = dy
    check(
        isinstance(sign, int) and not isinstance(sign, bool)
        and isinstance(mant, int) and not isinstance(mant, bool)
        and isinstance(exp2, int) and not isinstance(exp2, bool),
        "dyadic entries must be integers",
    )
    check(sign in (0, 1) and mant >= 0, "dyadic sign/mant invalid")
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


def parse_strict_rat(s: str) -> F:
    check(isinstance(s, str) and re.fullmatch(r"-?\d+/\d+", s) is not None, f"bad rational string: {s!r}")
    num_s, den_s = s.split("/")
    den = int(den_s)
    check(den > 0, f"non-positive denominator in {s!r}")
    return F(int(num_s), den)


def fmt_dec(q: F, digits: int = 8, *, signed: bool = False, ceiling: bool = False) -> str:
    """Format a Fraction as a decimal string using exact integer arithmetic only."""
    scale = 10 ** digits
    if q >= 0:
        n = (q.numerator * scale + q.denominator - 1) // q.denominator if ceiling else (q.numerator * scale) // q.denominator
        prefix = "+" if signed else ""
        return f"{prefix}{n // scale}.{str(n % scale).zfill(digits)}"
    aq = -q
    n = (aq.numerator * scale) // aq.denominator if ceiling else (aq.numerator * scale + aq.denominator - 1) // aq.denominator
    return f"-{n // scale}.{str(n % scale).zfill(digits)}"


# ============================================================================
# 2. Pinned Mathematical Specifications (g80, Lean Constants, 24/25 Rows, 27/28 Pieces)
# ============================================================================

EPS1 = F(4, 5)
ETA = F(341, 2500)
TAU = F(1000, 1403)
C6_LEAN = F(4045313, 100000)
RHO_STAR_RAT = F(88622692545276, 10 ** 14)
RHO_886227 = F(886227, 10 ** 6)
RHO_2287 = F(2287, 2500)

# Lean MassNodes / Clipping constants for (E1):
EPSH = F(25, 31)
MASSC = 2 * F(47, 1953) + F(1, 2)
MASSS = F(3798855002922010337121170986221578569, 22939068096000000000000000000000000000)
CARRIER = F(431, 500)
SHIFT_STD = F(21, 200)
SHIFT_G80_OPT = F(14, 125)

# All 25 rational g80 rows: (tag, in_27_cover, run_stein, [l_1e6, beta_1e6, bA_1e6, bB_1e6, nu5_1e6])
# Deleting index 1 ("0.6800") yields the exact 24 active rows of board #12 (`sector-h8`).
PINNED_G80_25_ROWS = [
    ("0.6600", True,  True,  [591927,  67619, -52119, -30561,  4775]),
    ("0.6800", False, True,  [615852,  74678, -55412, -32306,  5732]),
    ("0.7000", True,  True,  [640510,  82216, -58798, -34086,  6827]),
    ("0.7200", True,  True,  [665915,  90240, -62275, -35902,  8076]),
    ("0.7400", True,  True,  [692094,  98761, -65846, -37758,  9488]),
    ("0.7600", True,  False, [719080, 107787, -69517, -39655, 11078]),
    ("0.7800", True,  False, [746877, 117329, -73289, -41602, 12857]),
    ("0.7900", True,  False, [761084, 122299, -75210, -42593, 13821]),
    ("0.8000", True,  False, [775503, 127400, -77163, -43602, 14840]),
    ("0.8100", True,  False, [790129, 132638, -79142, -44622, 15913]),
    ("0.8200", True,  False, [804967, 138013, -81155, -45661, 17043]),
    ("0.8300", True,  False, [820028, 143523, -83211, -46721, 18236]),
    ("0.8400", True,  False, [835281, 149179, -85281, -47798, 19487]),
    ("0.8425", True,  False, [839136, 150619, -85812, -48072, 19810]),
    ("0.8450", True,  False, [842992, 152059, -86344, -48346, 20138]),
    ("0.8475", True,  False, [846873, 153512, -86871, -48621, 20471]),
    ("0.8500", True,  False, [850748, 154978, -87396, -48897, 20804]),
    ("0.8525", True,  False, [854653, 156455, -87929, -49177, 21143]),
    ("0.8550", True,  False, [858557, 157933, -88462, -49456, 21487]),
    ("0.8600", True,  False, [866425, 160923, -89567, -50019, 22190]),
    ("0.8650", True,  False, [874335, 163953, -90649, -50589, 22909]),
    ("0.8700", True,  False, [882296, 167021, -91756, -51166, 23646]),
    ("0.8750", True,  False, [890308, 170127, -92864, -51748, 24401]),
    ("0.8800", True,  False, [898376, 173273, -93998, -52337, 25175]),
    ("0.8860", True,  False, [908023, 177340, -94778, -52697, 26172]),
]

# Canonical 27-piece cover P01..P27 of board #12 (`sector-h8`), indexed into the 24 active rows:
PINNED_27_PIECES = [
    ( 1, 528000, 565000, "0.6600"),
    ( 2, 565000, 600000, "0.7000"),
    ( 3, 600000, 625000, "0.7000"),
    ( 4, 625000, 649000, "0.7200"),
    ( 5, 649000, 670000, "0.7400"),
    ( 6, 670000, 690000, "0.7400"),
    ( 7, 690000, 710000, "0.7600"),
    ( 8, 710000, 730000, "0.7800"),
    ( 9, 730000, 750000, "0.7900"),
    (10, 750000, 770000, "0.8000"),
    (11, 770000, 790000, "0.8100"),
    (12, 790000, 814821, "0.8200"),
    (13, 814821, 824892, "0.8200"),
    (14, 824892, 834936, "0.8300"),
    (15, 834936, 841205, "0.8400"),
    (16, 841205, 843712, "0.8425"),
    (17, 843712, 846219, "0.8450"),
    (18, 846219, 848723, "0.8475"),
    (19, 848723, 851232, "0.8500"),
    (20, 851232, 853737, "0.8525"),
    (21, 853737, 857495, "0.8550"),
    (22, 857495, 862498, "0.8600"),
    (23, 862498, 867501, "0.8650"),
    (24, 867501, 872505, "0.8700"),
    (25, 872505, 877504, "0.8750"),
    (26, 877504, 882990, "0.8800"),
    (27, 882990, 886227, "0.8860"),
]

# Auxiliary 28-piece cover from g80_rational_cover.json (including 0.6800 on [0.565, 0.600]):
PINNED_28_PIECES = [
    ( 1, 528000, 565000, "0.6600"),
    ( 2, 565000, 600000, "0.6800"),
    ( 3, 600000, 625000, "0.7000"),
    ( 4, 625000, 649000, "0.7200"),
    ( 5, 649000, 670000, "0.7400"),
    ( 6, 670000, 690000, "0.7400"),
    ( 7, 690000, 710000, "0.7600"),
    ( 8, 710000, 730000, "0.7800"),
    ( 9, 730000, 750000, "0.7900"),
    (10, 750000, 770000, "0.8000"),
    (11, 770000, 790000, "0.8100"),
    (12, 790000, 810000, "0.8200"),
    (13, 810000, 814821, "0.8100"),
    (14, 814821, 824892, "0.8200"),
    (15, 824892, 834936, "0.8300"),
    (16, 834936, 841205, "0.8400"),
    (17, 841205, 843712, "0.8425"),
    (18, 843712, 846219, "0.8450"),
    (19, 846219, 848723, "0.8475"),
    (20, 848723, 851232, "0.8500"),
    (21, 851232, 853737, "0.8525"),
    (22, 853737, 857495, "0.8550"),
    (23, 857495, 862498, "0.8600"),
    (24, 862498, 867501, "0.8650"),
    (25, 867501, 872505, "0.8700"),
    (26, 872505, 877504, "0.8750"),
    (27, 877504, 882990, "0.8800"),
    (28, 882990, 886227, "0.8860"),
]


# ============================================================================
# 3. Gate 0: AST Source Audit, C++ Zero-libm Audit, & Lean File Bindings
# ============================================================================

def audit_python_source(src: str, label: str) -> None:
    tree = ast.parse(src, filename=label)
    banned_names = {"fl" + "oat", "Dec" + "imal", "com" + "plex"}
    banned_mods = {"dec" + "imal", "numpy", "scipy", "sympy", "mpmath", "ctypes"}
    allowed_math = {"comb", "isqrt"}
    for node in ast.walk(tree):
        check(not isinstance(node, ast.Assert), f"{label}:{getattr(node, 'lineno', 0)}: assert statement forbidden")
        if isinstance(node, ast.Constant):
            check(
                isinstance(node.value, (str, bytes, int, type(None), type(...))),
                f"{label}:{node.lineno}: non-exact literal {node.value!r} forbidden",
            )
        elif isinstance(node, ast.Name):
            check(node.id not in banned_names, f"{label}:{node.lineno}: banned identifier {node.id}")
        elif isinstance(node, ast.Attribute):
            check(node.attr not in banned_names, f"{label}:{node.lineno}: banned attribute {node.attr}")
        elif isinstance(node, ast.Import):
            for alias in node.names:
                root_mod = alias.name.split(".")[0]
                check(root_mod not in banned_mods, f"{label}:{node.lineno}: banned module {alias.name}")
                check(root_mod != "math", f"{label}:{node.lineno}: import selectively from math")
        elif isinstance(node, ast.ImportFrom):
            root_mod = (node.module or "").split(".")[0]
            check(root_mod not in banned_mods, f"{label}:{node.lineno}: banned from-import {node.module}")
            if root_mod == "math":
                for alias in node.names:
                    check(alias.name in allowed_math, f"{label}:{node.lineno}: disallowed math.{alias.name}")


def strip_cpp_comments_and_strings(cpp_src: str) -> str:
    pattern = re.compile(
        r'//[^\n]*|/\*[\s\S]*?\*/|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'',
        re.MULTILINE,
    )
    return pattern.sub(" ", cpp_src)


def audit_cpp_zero_libm(cpp_src: str) -> None:
    check("<cmath>" not in cpp_src and "math.h" not in cpp_src, "C++ source must not include cmath or math.h")
    cleaned = strip_cpp_comments_and_strings(cpp_src)
    check(re.search(r"#\s*include\s*<\s*(?:cmath|math\.h)\s*>", cleaned) is None, "forbidden math header")
    for req_tok in ("#include <cfenv>", "FE_UPWARD", "std::fesetround", "std::fegetround"):
        check(req_tok in cleaned, f"C++ certifier missing required directed-rounding token: {req_tok}")
    for req_flag in ("-ffp-contract=off", "-frounding-math"):
        check(req_flag in cpp_src, f"C++ build header missing required flag: {req_flag}")

    forbidden_libm = (
        "sqrt", "sqrtf", "sqrtl", "cbrt", "hypot",
        "sin", "sinf", "cos", "cosf", "tan", "tanf",
        "asin", "asinf", "acos", "acosf", "atan", "atanf", "atan2",
        "sinh", "cosh", "tanh", "asinh", "acosh", "atanh",
        "exp", "expf", "exp2", "expm1", "log", "logf", "log2", "log10", "log1p",
        "pow", "powf", "erf", "erfc", "tgamma", "lgamma",
        "ldexp", "frexp", "scalbn", "scalbln", "ilogb", "logb",
        "fma", "fabs", "floor", "ceil", "round", "lround", "llround",
        "trunc", "nearbyint", "rint", "fmod", "remainder", "remquo",
        "copysign", "nextafter", "nexttoward", "fdim", "isnan", "isinf", "isfinite",
    )
    for fn in forbidden_libm:
        check(
            re.search(rf"\bstd::{fn}\b|\b{fn}\s*\(", cleaned) is None,
            f"forbidden libm call `{fn}` found in C++ code",
        )


def verify_lean_bindings() -> None:
    moment_src = (REPO_ROOT / "Grothe" / "Lower" / "Moment.lean").read_text(encoding="utf-8")
    check(
        re.search(r"def\s+C6\s*:\s*ℚ\s*:=\s*4045313\s*/\s*100000\b", moment_src) is not None
        and "6 + 9 * x ^ 2 + C6 * x ^ 3" in moment_src,
        "Grothe/Lower/Moment.lean C6 = 4045313/100000 binding failed",
    )

    stein_src = (REPO_ROOT / "Grothe" / "Lower" / "Stein.lean").read_text(encoding="utf-8")
    check("SteinInputs" in stein_src and "cut_of_inputs" in stein_src, "Grothe/Lower/Stein.lean binding failed")

    mass_src = (REPO_ROOT / "Grothe" / "Lower" / "MassNodes.lean").read_text(encoding="utf-8")
    check(
        re.search(r"def\s+massC\s*:\s*ℚ\s*:=\s*2\s*\*\s*\(47\s*/\s*1953\)\s*\+\s*1\s*/\s*2\b", mass_src) is not None,
        "Grothe/Lower/MassNodes.lean massC binding failed",
    )
    check(
        re.search(
            r"def\s+massS\s*:\s*ℚ\s*:=\s*3798855002922010337121170986221578569\s*/\s*22939068096000000000000000000000000000\b",
            mass_src,
        )
        is not None,
        "Grothe/Lower/MassNodes.lean massS binding failed",
    )

    wcap_src = (REPO_ROOT / "Grothe" / "LowerAnalytic" / "WitnessCap.lean").read_text(encoding="utf-8")
    for thm in (
        "integral_norm_H21_lt_sqrt_pi_div_two",
        "integral_norm_H21_le_sqrt_pi_div_two",
        "norm_starProjection_H21_le",
        "norm_QkOf_le_sqrt_pi_div_two",
    ):
        check(f"theorem {thm}" in wcap_src, f"WitnessCap.lean missing theorem {thm}")

    pvd_src = (REPO_ROOT / "Grothe" / "LowerAnalytic" / "BufferedCubicRadius.lean").read_text(encoding="utf-8")
    for thm in (
        "Circular.buffered_first_moment_le_sqrt_pi_div_two",
        "buffered_norm_H21_le_sqrt_pi_div_two",
        "pres_sq_add_tOf_sq_le_pi_div_four",
    ):
        check(f"theorem {thm}" in pvd_src, f"BufferedCubicRadius.lean missing theorem {thm}")


# ============================================================================
# 4. Gate 1 & Gate 2: Sharp Radius, Primal Witnesses, Box Replays, & Stein Covers
# ============================================================================

def verify_primal_witness(
    pw: dict,
    row_ints: list[int],
    rho_lo_strict: F,
    tag: str,
) -> tuple[F, F, F, F]:
    """Verify exact-rational multi-atom witness in L(sqrt(pi)/2) = (L1)-(L4) and return
    (exact_primal_C_lo, m2, m3, er)."""
    ell = F(row_ints[0], 10 ** 6)
    beta = F(row_ints[1], 10 ** 6)
    bA = F(row_ints[2], 10 ** 6)
    bB = F(row_ints[3], 10 ** 6)
    _ = ell
    kap = F(1) / EPS1 - (bA * bA + bB * bB) / ETA
    two_b2 = (2 * beta * beta) / EPS1

    sig = parse_strict_rat(pw["sig"])
    nu = parse_strict_rat(pw["nu"])
    check(sig >= 0, f"{tag}: primal sigma < 0")
    atoms = pw["atoms"]
    check(isinstance(atoms, list) and len(atoms) >= 2, f"{tag}: expected >= 2 atoms")

    sum_p = F(0)
    m1 = F(0)
    m2 = F(0)
    m3 = F(0)
    er = F(0)
    sum_psi_lo = F(0)
    prev_r = None

    for a in atoms:
        rk = parse_strict_rat(a["r"])
        pk = parse_strict_rat(a["p"])
        psi_lo, psi_hi = iv_from_json(a["psi_iv"])
        check(rk >= 0 and pk > 0 and psi_lo >= 0 and psi_lo <= psi_hi, f"{tag}: invalid atom {a}")
        if prev_r is not None:
            check(prev_r < rk, f"{tag}: atom radii must be strictly increasing")
        prev_r = rk
        uk = rk * rk
        sum_p += pk
        er += pk * rk
        m1 += pk * uk
        m2 += pk * uk * uk
        m3 += pk * uk * uk * uk
        sum_psi_lo += pk * psi_lo

    check(sum_p == F(1), f"{tag}: sum p_k != 1 ({sum_p})")
    check(m1 == F(1), f"{tag}: (L1) E[U] != 1 ({m1})")
    check(F(2) <= m2 <= F(44), f"{tag}: (L2) E[U^2] out of [2, 44] ({m2})")
    # Exact rational squaring test for (L3): m3 <= 9*m2 - 12 + C6*(m2 - 2)^(3/2)
    base_l3 = 9 * m2 - 12
    if m3 > base_l3:
        s_ex = m2 - 2
        check(s_ex > 0, f"{tag}: (L3) excess at m2 == 2")
        check((m3 - base_l3) ** 2 <= (C6_LEAN * C6_LEAN) * (s_ex ** 3), f"{tag}: (L3) violated")
    # Strict sharp-radius test (L4): E[sqrt(U)] <= rho_lo_strict < sqrt(pi)/2!
    check(er < rho_lo_strict, f"{tag}: (L4) E[sqrt(U)] >= sqrt(pi)/2 lower bracket")

    g_lb_exact = sum_psi_lo - kap * sig * sig - (nu * nu) / ETA
    c_lb_exact = two_b2 + g_lb_exact
    return (c_lb_exact, m2, m3, er)


def replay_box_ub_exact(
    poly0: tuple[F, F, F, F, F],
    poly1: tuple[F, F, F, F, F],
    nu0: F,
    nu1: F,
    sa: F,
    sb: F,
    xa: F,
    xb: F,
    kap: F,
    rho: F,
    m0_st: F = F(0),
    m1_st: F = F(0),
) -> F:
    """Pure-Fraction replay of `certify_box_bound_full` across all 16 sigma subintervals x 2 x-endpoints."""
    check(F(0) <= sa <= sb and F(0) <= xa <= xb and nu0 <= nu1, "invalid box coordinates")
    k_nu = ((nu1 - nu0) ** 2) / ETA
    pen0 = (nu0 * nu0) / ETA
    pen1 = (nu1 * nu1) / ETA

    def sub_ub(poly: tuple[F, F, F, F, F], pen: F, mst: F, u0: F, u1: F, xe: F) -> F:
        a0, a1, a2, a4, a6 = poly
        c0 = a0 - pen
        c1 = a1 * rho
        c2 = a2 - kap
        c4 = a4 * (2 + xe * xe) + mst * (xe * xe) / 24
        c6 = a6 * (6 + 9 * xe * xe + C6_LEAN * (xe ** 3))
        um = (u0 + u1) / 2
        du = (u1 - u0) / 2
        fm = c0 + c1 * um + c2 * (um ** 2) + c4 * (um ** 4) + c6 * (um ** 6)
        dm = c1 + 2 * c2 * um + 4 * c4 * (um ** 3) + 6 * c6 * (um ** 5)
        s2_lo, s2_hi = u0 * u0, u1 * u1
        # Exact upper bound on (1/2) F''(s) = c2 + 6*c4*s^2 + 15*c6*s^4 on [u0, u1]:
        hf2_hi = (
            c2
            + (6 * c4 * s2_hi if c4 >= 0 else 6 * c4 * s2_lo)
            + (15 * c6 * s2_hi * s2_hi if c6 >= 0 else 15 * c6 * s2_lo * s2_lo)
        )
        # Intersect direct interval evaluation on [u0, u1] with centered Taylor-2 bound:
        t2_ub = fm + abs(dm) * du + max(F(0), hf2_hi) * du * du
        iv_ub = (
            c0
            + (c1 * u1 if c1 >= 0 else c1 * u0)
            + (c2 * s2_hi if c2 >= 0 else c2 * s2_lo)
            + (c4 * s2_hi * s2_hi if c4 >= 0 else c4 * s2_lo * s2_lo)
            + (c6 * (s2_hi ** 3) if c6 >= 0 else c6 * (s2_lo ** 3))
        )
        return min(t2_ub, iv_ub)

    hs = (sb - sa) / 16
    best = None
    for xe in (xa, xb):
        for k in range(16):
            u0 = sa + k * hs
            u1 = sa + (k + 1) * hs
            v0 = sub_ub(poly0, pen0, m0_st, u0, u1, xe)
            if nu0 == nu1 or k_nu == 0:
                val = v0
            else:
                v1 = sub_ub(poly1, pen1, m1_st, u0, u1, xe)
                diff = v1 - v0
                if diff <= -k_nu:
                    val = v0
                elif diff >= k_nu:
                    val = v1
                else:
                    val = max(v0, v1, (v0 + v1) / 2 + k_nu / 4 + (diff * diff) / (4 * k_nu))
            if best is None or val > best:
                best = val
    check(best is not None, "empty grid in replay_box_ub_exact")
    return best


def verify_sample_plain_box(tag: str, row_ints: list[int], wb: dict, c_cert_star: F) -> None:
    bA = F(row_ints[2], 10 ** 6)
    bB = F(row_ints[3], 10 ** 6)
    beta = F(row_ints[1], 10 ** 6)
    kap = F(1) / EPS1 - (bA * bA + bB * bB) / ETA
    two_b2 = (2 * beta * beta) / EPS1
    _, ls_sq_hi = sqrt_frac_iv(1 + bA * bA + bB * bB, 128)
    ls_true_hi = 2 * ls_sq_hi

    nu0 = dyadic_to_frac(wb["nu0_dy"])
    nu1 = dyadic_to_frac(wb["nu1_dy"])
    sa = dyadic_to_frac(wb["sa_dy"])
    sb = dyadic_to_frac(wb["sb_dy"])
    xa = dyadic_to_frac(wb["xa_dy"])
    xb = dyadic_to_frac(wb["xb_dy"])
    sr = dyadic_to_frac(wb["SR_dy"])
    ls_hi = dyadic_to_frac(wb["Ls_hi_dy"])
    ub_c = dyadic_to_frac(wb["ub_C_dy"])
    check(sr in (F(6), F(30)), f"{tag}: unexpected SR={sr}")
    check(ls_hi >= ls_true_hi - F(1, 10 ** 15), f"{tag}: Ls_hi < 2*sqrt(1+bA^2+bB^2)")

    p0 = tuple(dyadic_to_frac(x) for x in wb["p0_dy"])
    p1 = tuple(dyadic_to_frac(x) for x in wb["p1_dy"])
    for lbl, poly in (("p0", p0), ("p1", p1)):
        a0, a1, a2, a4, a6 = poly
        _ = a0
        check(a1 >= 0 and a6 >= 0, f"{tag} {lbl}: a1, a6 >= 0 failed")
        check(a4 + 5 * (sr ** 2) * a6 >= 0, f"{tag} {lbl}: ray 4th-deriv condition failed")
        check(a4 + 15 * (sr ** 2) * a6 >= 0, f"{tag} {lbl}: ray convexity failed")
        check(a2 + 6 * (sr ** 2) * a4 + 15 * (sr ** 4) * a6 >= 0, f"{tag} {lbl}: ray 2nd-deriv failed")
        check(
            a1 + 2 * sr * a2 + 4 * (sr ** 3) * a4 + 6 * (sr ** 5) * a6 >= ls_true_hi - F(1, 10 ** 14),
            f"{tag} {lbl}: ray slope >= Ls failed",
        )

    ub_frac = replay_box_ub_exact(p0, p1, nu0, nu1, sa, sb, xa, xb, kap, RHO_STAR_RAT) + two_b2
    check(ub_frac <= ub_c + F(1, 10 ** 13), f"{tag}: pure-Fraction box replay exceeded C++ ub_C")
    check(ub_c <= c_cert_star, f"{tag}: sample_plain_box ub_C > C_cert_star")


def eval_psi_stein_frac_lo(
    s_val: F,
    c_val: F,
    y_vec: list[F],
    w_vec: list[F],
    m_val: F,
    pi_lo: F,
    pi_hi: F,
) -> F:
    """Pure-Fraction lower bound on Psi_W(s_val; c_val) using rational arcsin & isqrt."""
    check(len(y_vec) == len(w_vec) == 32 and y_vec[0] == 0 and m_val > 0, "Stein profile spec")
    k_last = len(y_vec) - 1
    v_at = [F(0)]
    for j in range(k_last):
        dy = y_vec[j + 1] - y_vec[j]
        check(dy > 0, "Stein knots must be strictly increasing")
        v_at.append(v_at[-1] + F(1, 2) * (w_vec[j] + w_vec[j + 1]) * dy)

    pcs: list[tuple[F, F, F]] = []
    for j in range(k_last):
        dy = y_vec[j + 1] - y_vec[j]
        bet = (w_vec[j + 1] - w_vec[j]) / dy
        alp = w_vec[j] - bet * y_vec[j]
        gam = v_at[j] - alp * y_vec[j] - F(1, 2) * bet * (y_vec[j] ** 2)
        pcs.append((alp, bet, gam))
    pcs.append((w_vec[k_last], F(0), v_at[k_last] - w_vec[k_last] * y_vec[k_last]))

    if s_val == 0:
        return -F(1, 2) * c_val * w_vec[0] - (w_vec[0] ** 2) / (2 * m_val)

    def prim_iv(u: F) -> tuple[tuple[F, F], tuple[F, F], tuple[F, F], tuple[F, F]]:
        if u == 0:
            z = (F(0), F(0))
            return (z, (F(1), F(1)), z, z)
        if u == 1:
            as_iv = (pi_lo / 2, pi_hi / 2)
            r_iv = (F(0), F(0))
            i2_iv = (pi_lo / 4, pi_hi / 4)
            i3_iv = (F(2, 3), F(2, 3))
            return (as_iv, r_iv, i2_iv, i3_iv)
        as_iv = asin_frac_iv(u)
        r_iv = sqrt_frac_iv(1 - u * u, 160)
        i2_lo = max(F(0), F(1, 2) * (as_iv[0] - u * r_iv[1]))
        i2_hi = F(1, 2) * (as_iv[1] - u * r_iv[0])
        u2 = u * u
        num3 = (u2 * u2) * (3 + u2)
        i3_lo = num3 / (3 * (2 + (2 + u2) * r_iv[1]))
        i3_hi = num3 / (3 * (2 + (2 + u2) * r_iv[0]))
        return (as_iv, r_iv, (i2_lo, i2_hi), (i3_lo, i3_hi))

    inv2m = F(1) / (2 * m_val)
    invm = F(1) / m_val
    s2 = s_val * s_val
    s3 = s2 * s_val
    prev = prim_iv(F(0))
    tot_lo = F(0)
    tot_hi = F(0)

    for j in range(k_last + 1):
        if s_val <= y_vec[j]:
            break
        ub = F(1) if (j == k_last or s_val <= y_vec[j + 1]) else (y_vec[j + 1] / s_val)
        cur = prim_iv(ub)
        di0 = (max(F(0), cur[0][0] - prev[0][1]), cur[0][1] - prev[0][0])
        di1 = (max(F(0), prev[1][0] - cur[1][1]), prev[1][1] - cur[1][0])
        di2 = (max(F(0), cur[2][0] - prev[2][1]), cur[2][1] - prev[2][0])
        di3 = (max(F(0), cur[3][0] - prev[3][1]), cur[3][1] - prev[3][0])

        alp, bet, gam = pcs[j]
        terms = (
            (-F(1, 2) * c_val * alp - inv2m * alp * alp, di0),
            ((gam - F(1, 2) * c_val * bet - invm * alp * bet) * s_val, di1),
            ((alp - inv2m * bet * bet) * s2, di2),
            (F(1, 2) * bet * s3, di3),
        )
        for coef, (d_lo, d_hi) in terms:
            if coef >= 0:
                tot_lo += coef * d_lo
                tot_hi += coef * d_hi
            else:
                tot_lo += coef * d_hi
                tot_hi += coef * d_lo
        prev = cur

    two_over_pi_lo = F(2) / pi_hi
    two_over_pi_hi = F(2) / pi_lo
    return two_over_pi_lo * tot_lo if tot_lo >= 0 else two_over_pi_hi * tot_lo


def verify_sample_stein_box(
    row_ints: list[int],
    ws: dict,
    c_cert_stein: F,
    c_lb_plain: F,
    pi_lo: F,
    pi_hi: F,
) -> None:
    bA = F(row_ints[2], 10 ** 6)
    bB = F(row_ints[3], 10 ** 6)
    beta = F(row_ints[1], 10 ** 6)
    kap = F(1) / EPS1 - (bA * bA + bB * bB) / ETA
    two_b2 = (2 * beta * beta) / EPS1

    nu0 = dyadic_to_frac(ws["nu0_dy"])
    nu1 = dyadic_to_frac(ws["nu1_dy"])
    sa = dyadic_to_frac(ws["sa_dy"])
    sb = dyadic_to_frac(ws["sb_dy"])
    xa = dyadic_to_frac(ws["xa_dy"])
    xb = dyadic_to_frac(ws["xb_dy"])
    ub_c = dyadic_to_frac(ws["ub_C_dy"])
    m0 = dyadic_to_frac(ws["M0_dy"])
    m1 = dyadic_to_frac(ws["M1_dy"])
    a0_base0 = dyadic_to_frac(ws["a0_base0_dy"])
    a2_rest0 = dyadic_to_frac(ws["a2_rest0_dy"])
    d_a2_0 = dyadic_to_frac(ws["d_a2_0_dy"])
    psi_s0_hi = dyadic_to_frac(ws["psi_s0_hi_dy"])
    psi_s05_hi = dyadic_to_frac(ws["psi_s05_hi_dy"])
    y0 = [dyadic_to_frac(v) for v in ws["y0_dy"]]
    w0 = [dyadic_to_frac(v) for v in ws["w0_dy"]]
    p0 = tuple(dyadic_to_frac(v) for v in ws["p0_dy"])
    p1 = tuple(dyadic_to_frac(v) for v in ws["p1_dy"])

    check(m0 > 0 and m1 > 0, "Stein M0, M1 > 0")
    check(ub_c <= c_cert_stein < c_lb_plain, "sample_stein_box ub_C <= C_cert_stein < C_lb_plain")

    # 1. Pure-Fraction pointwise majorant check at s = 0 and s = 1/2 using rational arcsin:
    c_lo = sa * sa
    intercept = a0_base0 + d_a2_0 * c_lo
    psi_w_0 = eval_psi_stein_frac_lo(F(0), c_lo, y0, w0, m0, pi_lo, pi_hi)
    check(intercept + psi_w_0 >= psi_s0_hi - F(1, 10 ** 12), "Stein majorant failed at s = 0")

    s_half = F(1, 2)
    psi_w_half = eval_psi_stein_frac_lo(s_half, c_lo, y0, w0, m0, pi_lo, pi_hi)
    p_rest_half = (
        p0[1] * s_half
        + a2_rest0 * (s_half ** 2)
        + p0[3] * (s_half ** 4)
        + p0[4] * (s_half ** 6)
    )
    check(
        intercept + p_rest_half + psi_w_half >= psi_s05_hi - F(1, 10 ** 12),
        "Stein majorant failed pure-Fraction arcsin check at s = 1/2",
    )

    # 2. Stein tail ray positivity at s = 30:
    s30 = F(30)
    check(p0[4] > 0 and p1[4] > 0, "Stein a6 > 0")
    check(4 * p0[3] * s30 + 20 * p0[4] * (s30 ** 3) >= 0, "Stein tail ray 3rd derivative >= 0")
    check(p0[3] + 15 * p0[4] * (s30 ** 2) >= 0, "Stein tail ray 4th derivative >= 0")

    # 3. Pure-Fraction 16-subinterval Stein box upper bound replay:
    ub_st_frac = replay_box_ub_exact(p0, p1, nu0, nu1, sa, sb, xa, xb, kap, RHO_STAR_RAT, m0, m1) + two_b2
    check(ub_st_frac <= ub_c + F(1, 10 ** 13), "pure-Fraction Stein box replay exceeded C++ ub_C")
    check(ub_st_frac < c_lb_plain, "pure-Fraction Stein box replay strictly beats plain primal witness")


# ============================================================================
# 5. Gate 3: (E1)-(E3) Envelopes, Piece Covers, Zero-Content Shift, & Drivers
# ============================================================================

def verify_e1_small_t_g80(pi_lo: F, pi_hi: F) -> dict[str, F]:
    """Certify (E1) small-t regimes on g80 at rho_* = sqrt(pi)/2 with 10^-8 negative controls."""
    scale8 = 10 ** 8
    nu_carrier = CARRIER * CARRIER

    # 1. Theorem 4.18(a) (`Degree5SmallT.lean`): V <= (1 - eta)*t^2 + eps1*(pi/4) + eta^2/(pi*eps1)
    n8_418a = 29867153
    t_418a = F(n8_418a, scale8)
    t_418a_fail = F(n8_418a + 1, scale8)
    v_418a_hi = (1 - ETA) * (t_418a ** 2) + EPS1 * (pi_hi / 4) + (ETA ** 2) / (pi_lo * EPS1)
    v_418a_fail_lo = (1 - ETA) * (t_418a_fail ** 2) + EPS1 * (pi_lo / 4) + (ETA ** 2) / (pi_hi * EPS1)
    check(v_418a_hi < TAU < v_418a_fail_lo, "g80 4.18(a) cutoff 29867153/10^8 check failed")

    # 2. Theorem 4.18(e) Parseval:
    n8_pars = 38586975
    t_pars = F(n8_pars, scale8)
    t_pars_fail = F(n8_pars + 1, scale8)
    w_p = EPS1 - ETA
    check(ETA + w_p * (pi_hi / 4 - nu_carrier * (t_pars ** 2)) + (1 - ETA) * (t_pars ** 2) < TAU, "g80 Parseval pass")
    check(ETA + w_p * (pi_lo / 4 - nu_carrier * (t_pars_fail ** 2)) + (1 - ETA) * (t_pars_fail ** 2) > TAU, "g80 Parseval control")

    # 3. Theorem 4.18(e) Lean MassNodes.lean:
    n8_mass = 39251814
    t_mass = F(n8_mass, scale8)
    t_mass_fail = F(n8_mass + 1, scale8)
    w_m = EPS1 - ETA * EPSH / MASSC
    off_m = ETA * (1 + MASSS / MASSC)
    check(off_m + w_m * (pi_hi / 4 - nu_carrier * (t_mass ** 2)) + (1 - ETA) * (t_mass ** 2) < TAU, "g80 MassNodes pass")
    check(off_m + w_m * (pi_lo / 4 - nu_carrier * (t_mass_fail ** 2)) + (1 - ETA) * (t_mass_fail ** 2) > TAU, "g80 MassNodes control")

    # 4. Theorem 4.18(e) CLIPPING.md Bernstein sixth-moment at shift = 14/125:
    n8_sixth = 39611117
    t_sixth = F(n8_sixth, scale8)
    t_sixth_fail = F(n8_sixth + 1, scale8)
    tangent = F(83177, 50000)
    s_fail = F(38369, 50000)
    shift = SHIFT_G80_OPT
    x_hi = pi_hi / 4 - nu_carrier * (t_sixth ** 2)
    z0 = (1 + shift) * (1 + shift) * x_hi
    upper_p = ETA + (1 - ETA) * (t_sixth ** 2) + (EPS1 - ETA) * x_hi
    need = (upper_p - TAU) / ETA + shift * shift * x_hi
    _, r_up = sqrt_frac_iv(need, 128)
    if r_up * r_up == need:
        r_up += F(1, 1 << 128)
    d0 = 2 * z0 - 1 - r_up * (2 + tangent * tangent) / (2 * tangent)
    d1 = z0 - r_up / (2 * tangent)
    check(d0 > 0 and d1 > 0, "g80 sixth-moment d0, d1 > 0")
    co = [d0 * d0 - 6 * r_up * r_up * z0, F(0), 2 * d0 * d1 - 9 * r_up * r_up * z0, -C6_LEAN * r_up * r_up * z0, d1 * d1]
    for j in range(5):
        tj = sum(co[k] * comb(k, j) * (4 ** (k - j)) for k in range(j, 5))
        check(tj > 0, f"g80 sixth-moment Taylor j={j} at v=4")

    def bern_pos(b: list[F], depth: int = 0) -> int:
        if min(b) > 0:
            return 1
        check(depth < 20, "Bernstein depth exceeded")
        lvls = [b]
        while len(lvls[-1]) > 1:
            cur = lvls[-1]
            lvls.append([(x + y) / 2 for x, y in zip(cur, cur[1:])])
        return bern_pos([lv[0] for lv in lvls], depth + 1) + bern_pos([lv[-1] for lv in reversed(lvls)], depth + 1)

    bern = [sum(co[k] * (4 ** k) * F(comb(j, k), comb(4, k)) for k in range(j + 1)) for j in range(5)]
    check(bern_pos(bern) >= 1, "g80 Bernstein sixth-moment pass")

    # Negative control at t_sixth_fail = 39611118/10^8:
    x_lo = pi_lo / 4 - nu_carrier * (t_sixth_fail ** 2)
    z0_lo = (1 + shift) * (1 + shift) * x_lo
    s_lo_root, _ = sqrt_frac_iv(s_fail, 128)
    m_lo = 6 + 9 * s_fail + C6_LEAN * s_fail * s_lo_root
    d_a, _ = sqrt_frac_iv(z0_lo * m_lo, 128)
    d_b, _ = sqrt_frac_iv(2 + s_fail, 128)
    saving_hi = ((z0_lo * (2 + s_fail) - 1) ** 2) / ((d_a + d_b) ** 2) - shift * shift * x_lo
    maj_lo = ETA + (1 - ETA) * (t_sixth_fail ** 2) + (EPS1 - ETA) * x_lo - ETA * saving_hi
    check(maj_lo > TAU, "g80 Bernstein sixth-moment negative control")

    return {
        "t1_418a": t_418a,
        "t_parseval": t_pars,
        "t_mass": t_mass,
        "t_sixth": t_sixth,
    }


def verify_piece_partition(
    pieces_spec: list[tuple[int, int, int, str]],
    rows_by_tag: dict[str, dict],
    cap_key: str,
    label: str,
) -> tuple[F, int, list[tuple[int, int, int, str, F, F]]]:
    """Certify contiguity and exact piece rooms tau - max(p_j(a_p), p_j(b_p)) > 0."""
    min_room = None
    worst_pid = -1
    breaks_seen: set[int] = set()
    details: list[tuple[int, int, int, str, F, F]] = []

    for idx, (pid, a_i, b_i, rtag) in enumerate(pieces_spec):
        check(pid == idx + 1 and a_i < b_i, f"{label}: piece {pid} ordering invalid")
        if idx > 0:
            check(a_i == pieces_spec[idx - 1][2], f"{label}: contiguity broken at P{pid:02d}")
        breaks_seen.add(a_i)
        breaks_seen.add(b_i)

        r = rows_by_tag[rtag]
        ell = F(r["ints"][0], 10 ** 6)
        c_val = r[cap_key]
        ta = F(a_i, 10 ** 6)
        tb = F(b_i, 10 ** 6)
        v_hi = max(ta * ta - 2 * ell * ta + c_val, tb * tb - 2 * ell * tb + c_val)
        room = TAU - v_hi
        check(v_hi < TAU and room > 0, f"{label}: P{pid:02d} ({rtag}) failed tau = 1000/1403 (room={fmt_dec(room, 8)})")
        details.append((pid, a_i, b_i, rtag, v_hi, room))
        if min_room is None or room < min_room:
            min_room = room
            worst_pid = pid

    check(pieces_spec[0][1] == 528000 and pieces_spec[-1][2] == 886227, f"{label}: outer endpoints mismatch")
    check({528000, 600000, 649000, 886227}.issubset(breaks_seen), f"{label}: missing required sector breakpoints")
    check(min_room is not None and min_room > F(40, 10 ** 6), f"{label}: min_room <= 40e-6 ({min_room})")
    return (min_room, worst_pid, details)


def compute_lower_hull_envelope(
    row_triples: list[tuple[str, F, F]],
    t_left: F,
    t_right: F,
) -> tuple[F, list[tuple[str, F, F, F]]]:
    """Exact lower-hull envelope min_j (t^2 - 2*ell_j*t + C_j) on [t_left, t_right]."""
    check(t_left < t_right and len(row_triples) >= 2, "invalid lower-hull domain")
    for i in range(len(row_triples) - 1):
        check(row_triples[i][1] < row_triples[i + 1][1], "ell_j must be strictly increasing")

    hull: list[int] = []
    crossings: list[F] = []
    for idx, (_, ell_i, c_i) in enumerate(row_triples):
        while hull:
            j = hull[-1]
            _, ell_j, c_j = row_triples[j]
            t_cross = (c_i - c_j) / (2 * (ell_i - ell_j))
            if crossings and t_cross <= crossings[-1]:
                hull.pop()
                crossings.pop()
            else:
                crossings.append(t_cross)
                break
        hull.append(idx)

    segs: list[tuple[str, F, F, F]] = []
    env_max = F(0)
    for k, r_idx in enumerate(hull):
        a = t_left if k == 0 else max(t_left, crossings[k - 1])
        b = t_right if k + 1 == len(hull) else min(t_right, crossings[k])
        if a >= b:
            continue
        rtag, ell_r, c_r = row_triples[r_idx]
        for _, ell_o, c_o in row_triples:
            check(-2 * ell_r * a + c_r <= -2 * ell_o * a + c_o, f"hull optimality failed at left of {rtag}")
            check(-2 * ell_r * b + c_r <= -2 * ell_o * b + c_o, f"hull optimality failed at right of {rtag}")
        seg_max = max(a * a - 2 * ell_r * a + c_r, b * b - 2 * ell_r * b + c_r)
        segs.append((rtag, a, b, seg_max))
        if seg_max > env_max:
            env_max = seg_max

    check(segs and segs[0][1] == t_left and segs[-1][2] == t_right, "hull cover incomplete")
    for i in range(len(segs) - 1):
        check(segs[i][2] == segs[i + 1][1], "hull contiguity failed")
    return (env_max, segs)


def verify_all(cert_path: Path, *, print_tables: bool = False, replay_cpp: bool = False) -> dict:
    # --- Gate 0: AST, sizes, SHA-256, C++ zero-libm, Lean bindings ---
    this_path = HERE / "verify.py"
    ctrl_path = HERE / "test_controls.py"
    cpp_path = HERE / "certify_g80_law_caps.cpp"

    audit_python_source(this_path.read_text(encoding="utf-8"), "verify.py")
    if ctrl_path.is_file():
        audit_python_source(ctrl_path.read_text(encoding="utf-8"), "test_controls.py")
        check(ctrl_path.stat().st_size < MAX_FILE_BYTES, "test_controls.py >= 300 KB")

    for p in (this_path, cpp_path, cert_path):
        check(p.is_file(), f"missing required file: {p}")
        check(p.stat().st_size < MAX_FILE_BYTES, f"file exceeds 300 KB limit: {p.name} ({p.stat().st_size} bytes)")

    cpp_bytes = cpp_path.read_bytes()
    cpp_sha = hashlib.sha256(cpp_bytes).hexdigest()
    audit_cpp_zero_libm(cpp_bytes.decode("utf-8"))
    verify_lean_bindings()

    cert = json.loads(cert_path.read_text(encoding="utf-8"))
    check(cert.get("schema") == "degree5-g80-law-caps-v1", "unexpected schema")
    check(cert.get("agent_id") == "gemini-41f5", "unexpected agent_id")
    check(cert.get("cpp_sha256") == cpp_sha, "certificate.json cpp_sha256 mismatch vs certify_g80_law_caps.cpp")

    wmeta = cert.get("witness", {})
    check(wmeta.get("name") == "g80", "witness name mismatch")
    check(parse_strict_rat(wmeta.get("eps1", "")) == EPS1, "eps1 mismatch")
    check(parse_strict_rat(wmeta.get("eta", "")) == ETA, "eta mismatch")
    check(parse_strict_rat(wmeta.get("tau", "")) == TAU, "tau mismatch")
    check(parse_strict_rat(wmeta.get("C6_lean", "")) == C6_LEAN, "C6_lean mismatch")
    check(parse_strict_rat(wmeta.get("rho_star_rat", "")) == RHO_STAR_RAT, "rho_star_rat mismatch")
    check(parse_strict_rat(wmeta.get("rho_886227", "")) == RHO_886227, "rho_886227 mismatch")

    # --- Gate 1: Sharp cubic radius & Claim 1 outer cutoffs ---
    pi_lo, pi_hi = machin_pi_iv()
    sqpi_lo, _ = sqrt_frac_iv(pi_lo, 160)
    _, sqpi_hi = sqrt_frac_iv(pi_hi, 160)
    rho_star_lo = sqpi_lo / 2
    rho_star_hi = sqpi_hi / 2
    check(rho_star_hi < RHO_STAR_RAT < RHO_886227 < RHO_2287, "sharp radius ordering sqrt(pi)/2 < rho_star_rat < 0.886227 < 0.9148")
    check(RHO_STAR_RAT - rho_star_lo < F(1, 10 ** 13), "rho_star_rat 14-digit tightness")

    sq3_lo, sq3_hi = sqrt_frac_iv(F(3), 160)
    check(ETA < F(144, 1024), "outer nu cutoff 144/1024 > eta")
    check(F(415, 64) ** 2 > F(42), "outer fourth-excess X_MAX^2 > 42")

    # Row 0.8500 s=0, nu=0 closed-form / 1D / 2D overlap check:
    s0_san = cert["sanity_s0_row085_nu0"]
    s0_cf = iv_from_json(s0_san["closed_form_iv"])
    s0_1d = iv_from_json(s0_san["psi5_1d_iv"])
    s0_2d = iv_from_json(s0_san["psi5_2d_iv"])
    ell85 = F(850748, 10 ** 6)
    beta85 = F(154978, 10 ** 6)
    cf85_lo = sqpi_lo * (ell85 - beta85 / 2)
    cf85_hi = sqpi_hi * (ell85 - beta85 / 2)
    check(max(s0_cf[0], s0_1d[0], s0_2d[0], cf85_lo) <= min(s0_cf[1], s0_1d[1], s0_2d[1], cf85_hi),
          "Row 0.8500 s=0, nu=0 closed-form / 1D / 2D intervals must overlap")

    # --- Gate 2: All 25 rows, primal witnesses in L(sqrt(pi)/2), Stein covers, & box replays ---
    raw_rows = cert.get("rows", [])
    check(isinstance(raw_rows, list) and len(raw_rows) == 25, f"expected 25 rows, got {len(raw_rows)}")

    parsed_rows: dict[str, dict] = {}
    n_stein = 0
    n_plain_box = 0
    n_stein_box = 0
    max_primal_gap_peak = F(0)
    max_zc_share = F(0)

    nu_plain_lo = ETA * (sqpi_lo / 2) * (sq3_lo / 8)
    nu_plain_hi = ETA * (sqpi_hi / 2) * (sq3_hi / 8)

    for idx, (exp_tag, exp_in27, exp_stein, exp_ints) in enumerate(PINNED_G80_25_ROWS):
        r = raw_rows[idx]
        check(r["tag"] == exp_tag, f"row {idx} tag mismatch: {r['tag']} != {exp_tag}")
        check(r["in_27_cover"] is exp_in27, f"row {exp_tag} in_27_cover mismatch")
        check(r["ints"] == exp_ints, f"row {exp_tag} integer 5-tuple mismatch")

        ell = F(exp_ints[0], 10 ** 6)
        beta = F(exp_ints[1], 10 ** 6)
        bA = F(exp_ints[2], 10 ** 6)
        bB = F(exp_ints[3], 10 ** 6)
        nu5 = F(exp_ints[4], 10 ** 6)
        two_b2 = (2 * beta * beta) / EPS1
        kap = F(1) / EPS1 - (bA * bA + bB * bB) / ETA
        check(kap > F(1, 10), f"{exp_tag}: kappa_j > 1/10 failed")
        _, ls_sq_hi = sqrt_frac_iv(1 + bA * bA + bB * bB, 128)
        ls_hi = 2 * ls_sq_hi
        check((ls_hi * RHO_886227) / kap < F(13, 8), f"{exp_tag}: outer sigma cutoff exceeds 13/8")

        c_lb_dy = dyadic_to_frac(r["C_lb_dy"])
        c_star = dyadic_to_frac(r["C_cert_star_dy"])
        c_886 = dyadic_to_frac(r["C_cert_886227_dy"])
        g_star = dyadic_to_frac(r["G_cert_star_dy"])
        g_886 = dyadic_to_frac(r["G_cert_886227_dy"])
        s5_iv = iv_from_json(r["S5_gauss_iv"])
        cg_iv = iv_from_json(r["C_gauss_iv"])
        check(r["boxes_star"] >= 16 and r["boxes_886227"] >= 16, f"{exp_tag}: box counts < 16")

        c_lb_exact, m2_w, _, er_w = verify_primal_witness(r["primal_witness"], exp_ints, rho_star_lo, exp_tag)
        check(c_lb_dy <= c_lb_exact + F(1, 10 ** 14), f"{exp_tag}: C_lb_dy exceeds exact Fraction primal witness")
        check(c_lb_dy <= c_star <= c_886, f"{exp_tag}: C_lb <= C_cert_star <= C_cert_886227 violated")
        check(c_lb_exact <= c_star, f"{exp_tag}: exact primal witness exceeds C_cert_star")
        check(g_star >= c_star - two_b2 and g_886 >= c_886 - two_b2, f"{exp_tag}: G_cert >= C_cert - 2*beta^2/eps1 failed")
        check(cg_iv[0] <= c_star, f"{exp_tag}: C_gauss_lo > C_cert_star")
        if exp_ints[0] >= 835000:
            gap_pk = c_star - c_lb_dy
            check(gap_pk < F(30, 10 ** 6), f"{exp_tag}: peak primal-to-dual gap >= 30e-6 ({fmt_dec(gap_pk, 8)})")
            if gap_pk > max_primal_gap_peak:
                max_primal_gap_peak = gap_pk

        # Strictly positive law gap on low-t rows 0.6600..0.8000:
        if exp_ints[0] <= 775503:
            check(c_lb_exact > cg_iv[1], f"{exp_tag}: expected strict law gap C_lb > C_gauss_hi")
        check(F(2) < m2_w < F(44) and er_w < rho_star_lo, f"{exp_tag}: interior witness checks")

        # Closed-form zero-content functional F_j(nu) (`4.44` / `H8'_j` at u=0):
        # Verify g(T; nu) > 0 for all T >= 0 at both nu = nu5 and nu = nu_plain:
        for nu_test in (nu5, nu_plain_hi):
            check(ell - 2 * beta + sq3_lo * nu_test > 0, f"{exp_tag}: c0(nu) <= 0")
            check(beta - sq3_hi * nu_test > 0, f"{exp_tag}: c1(nu) <= 0")
        f_nu5_lo = sqpi_lo * (ell - beta / 2) + (sqpi_lo * sq3_lo / 8) * nu5 - (nu5 * nu5) / ETA
        f_nu5_hi = sqpi_hi * (ell - beta / 2) + (sqpi_hi * sq3_hi / 8) * nu5 - (nu5 * nu5) / ETA
        f_plain_lo = sqpi_lo * (ell - beta / 2) + (3 * pi_lo * ETA) / 256
        f_plain_hi = sqpi_hi * (ell - beta / 2) + (3 * pi_hi * ETA) / 256
        zc_gain_lo = (max(F(0), nu_plain_lo - nu5) ** 2) / ETA
        zc_gain_hi = (max(abs(nu_plain_lo - nu5), abs(nu_plain_hi - nu5)) ** 2) / ETA
        # Exact quadratic completion check:
        check(
            f_plain_lo - f_nu5_hi <= zc_gain_hi <= f_plain_hi - f_nu5_lo + F(1, 10 ** 25),
            f"{exp_tag}: F(nu_plain) - F(nu5) == (nu_plain - nu5)^2 / eta bracket check",
        )
        # H8'_j at u = 0 (eta_{h,j} = 0): sup_nu F_j(nu) = F_j(nu_plain) <= G_cert_star:
        check(f_plain_hi <= g_star, f"{exp_tag}: F_j(nu_plain) > G_cert_star")
        if idx < 24:
            tot_def_lo = g_star - f_nu5_hi
            check(tot_def_lo > 0, f"{exp_tag}: G_cert_star <= F(nu5)")
            zc_share_hi = zc_gain_hi / tot_def_lo
            check(zc_share_hi < F(7, 20), f"{exp_tag}: zero-content deficit share >= 0.35 ({fmt_dec(zc_share_hi, 6)})")
            if zc_share_hi > max_zc_share:
                max_zc_share = zc_share_hi
        else:
            zc_share_hi = F(0)

        c_eff = c_star
        c_stein = None
        g_stein = None
        if exp_stein:
            check(r.get("has_stein") is True, f"{exp_tag}: missing Stein cover")
            c_stein = dyadic_to_frac(r["C_cert_stein_dy"])
            g_stein = dyadic_to_frac(r["G_cert_stein_dy"])
            check(r["stein_used_boxes"] > 0 and r["boxes_stein"] >= 16, f"{exp_tag}: Stein box count invalid")
            check(cg_iv[0] <= c_stein < c_lb_dy <= c_lb_exact, f"{exp_tag}: Stein must strictly beat plain primal witness")
            check(g_stein >= c_stein - two_b2, f"{exp_tag}: G_cert_stein >= C_cert_stein - 2*beta^2/eps1 failed")
            c_eff = c_stein
            n_stein += 1
        else:
            check(r.get("has_stein") is False, f"{exp_tag}: unexpected Stein cover")

        if "sample_plain_box" in r:
            verify_sample_plain_box(exp_tag, exp_ints, r["sample_plain_box"], c_star)
            n_plain_box += 1
        if "sample_stein_box" in r:
            check(exp_stein and c_stein is not None, f"{exp_tag}: unexpected sample_stein_box")
            verify_sample_stein_box(exp_ints, r["sample_stein_box"], c_stein, c_lb_dy, pi_lo, pi_hi)
            n_stein_box += 1

        if exp_tag in ("0.6600", "0.7400", "0.8000", "0.8500"):
            ctrl = r.get("cpp_controls", {})
            if exp_tag != "0.8500":
                ub_rej = dyadic_to_frac(ctrl["C_gauss_reject_ub_dy"])
                check(ub_rej > cg_iv[1], f"{exp_tag}: C++ Gaussian-benchmark target rejection failed")
            if exp_tag in ("0.6600", "0.7400"):
                c_false = dyadic_to_frac(ctrl["C_false_rad_085_dy"])
                check(c_false < c_lb_dy, f"{exp_tag}: C++ false-radius 0.85 control failed")
            if exp_tag == "0.8500":
                check(ctrl.get("cap_corrupt_rejected") is True, "0.8500: cap_corrupt_rejected missing")
            if exp_tag == "0.6600":
                for k_st in ("stein_a0_corrupt_rejected", "stein_c_corrupt_rejected", "stein_ray_corrupt_rejected"):
                    check(ctrl.get(k_st) is True, f"0.6600: {k_st} missing")

        parsed_rows[exp_tag] = {
            "tag": exp_tag,
            "in_27": exp_in27,
            "ints": exp_ints,
            "C_lb": c_lb_dy,
            "C_lb_exact": c_lb_exact,
            "C_star": c_star,
            "C_886": c_886,
            "C_stein": c_stein,
            "C_eff": c_eff,
            "G_star": g_star,
            "G_886": g_886,
            "G_stein": g_stein,
            "S5_lo": s5_iv[0],
            "S5_hi": s5_iv[1],
            "Cg_lo": cg_iv[0],
            "Cg_hi": cg_iv[1],
            "zc_gain_lo": zc_gain_lo,
            "zc_gain_hi": zc_gain_hi,
            "zc_share_hi": zc_share_hi,
        }

    check(n_stein == 5 and n_plain_box == 3 and n_stein_box == 1, "expected 5 Stein covers, 3 plain boxes, 1 Stein box")

    # --- Gate 3: (E1)-(E3) Certification, Naive fundFull Refutation, & Explicit Drivers ---
    e1_cuts = verify_e1_small_t_g80(pi_lo, pi_hi)

    # 27-piece canonical cover (#12) under C_star, C_886, and C_eff (Stein on low-t):
    min_room_27_star, worst_p27_star, details_27_star = verify_piece_partition(
        PINNED_27_PIECES, parsed_rows, "C_star", "27-piece(#12, rho_star)"
    )
    min_room_27_886, worst_p27_886, _ = verify_piece_partition(
        PINNED_27_PIECES, parsed_rows, "C_886", "27-piece(#12, rho_886227)"
    )
    min_room_27_eff, _, _ = verify_piece_partition(
        PINNED_27_PIECES, parsed_rows, "C_eff", "27-piece(#12, Stein+plain)"
    )

    # 28-piece cover (g80_rational_cover.json) under C_star and C_886:
    min_room_28_star, worst_p28_star, _ = verify_piece_partition(
        PINNED_28_PIECES, parsed_rows, "C_star", "28-piece(handoff, rho_star)"
    )
    min_room_28_886, _, _ = verify_piece_partition(
        PINNED_28_PIECES, parsed_rows, "C_886", "28-piece(handoff, rho_886227)"
    )

    # Verify naive kappa_h = 0 `fundFull` violation across peak pieces P15..P22 of the 27-piece cover:
    fund_full_violated_pids: list[int] = []
    for pid, _, _, rtag, _, room_p in details_27_star:
        if parsed_rows[rtag]["zc_gain_lo"] > room_p:
            fund_full_violated_pids.append(pid)
    check(set(range(15, 23)).issubset(set(fund_full_violated_pids)),
          f"expected naive fundFull room violation on P15..P22, got {fund_full_violated_pids}")

    # Exact global 24-row & 25-row lower-hull envelopes on [0.528, 0.886227]:
    rows24_star = [(tg, F(d["ints"][0], 10 ** 6), d["C_star"]) for tg, d in parsed_rows.items() if d["in_27"]]
    rows25_star = [(tg, F(d["ints"][0], 10 ** 6), d["C_star"]) for tg, d in parsed_rows.items()]
    rows25_eff = [(tg, F(d["ints"][0], 10 ** 6), d["C_eff"]) for tg, d in parsed_rows.items()]
    rows25_lb = [(tg, F(d["ints"][0], 10 ** 6), d["C_lb"]) for tg, d in parsed_rows.items()]
    b24_star, segs24 = compute_lower_hull_envelope(rows24_star, F(528, 1000), RHO_886227)
    b25_star, segs25 = compute_lower_hull_envelope(rows25_star, F(528, 1000), RHO_886227)
    b25_eff, segs25_eff = compute_lower_hull_envelope(rows25_eff, F(528, 1000), RHO_886227)
    b25_lb, segs25_lb = compute_lower_hull_envelope(rows25_lb, F(528, 1000), RHO_886227)
    check(
        len(segs24) >= 23 and len(segs25) >= 24 and len(segs25_eff) >= 24 and len(segs25_lb) == 25,
        "lower-hull active segment count check failed",
    )
    check(b25_lb <= b25_eff <= b25_star <= b24_star < TAU, "exact lower-hull peak B_g80 < 1000/1403 failed")

    # 4 explicit unitary-projection driver pairs c in {29/100, 3/5, 13/10, 16/5} on g80:
    for c_q in (F(29, 100), F(3, 5), F(13, 10), F(16, 5)):
        a2 = F(1) / (1 + c_q * c_q)
        g2 = (c_q * c_q) * a2
        t_lo_d, _ = sqrt_frac_iv((pi_lo * a2) / 4, 128)
        _, t_hi_d = sqrt_frac_iv((pi_hi * a2) / 4, 128)
        bracket = a2 + EPS1 * g2 - (EPS1 / 8) * (a2 ** 3) + (3 * ETA / 64) * (a2 ** 2) * ((a2 ** 3) - 8 * g2)
        check(bracket > 0, "driver bracket > 0")
        v_hi_d = (pi_hi / 4) * bracket
        check(v_hi_d < TAU, f"driver pair c={c_q} exceeded tau = 1000/1403")
        for tg, d in parsed_rows.items():
            ell_r = F(d["ints"][0], 10 ** 6)
            row_lo = min(t_lo_d * t_lo_d - 2 * ell_r * t_hi_d, t_hi_d * t_hi_d - 2 * ell_r * t_hi_d) + d["C_eff"]
            check(v_hi_d < row_lo, f"explicit driver pair c={c_q} violated row {tg}")

    if replay_cpp:
        with tempfile.TemporaryDirectory() as tmpd:
            bin_p = Path(tmpd) / "certify_g80_law_caps"
            out_p = Path(tmpd) / "replay_85.json"
            subprocess.run(
                [
                    "c++", "-O3", "-std=c++17", "-ffp-contract=off", "-frounding-math",
                    "-pthread", "-Wall", "-Wextra", "-Werror", str(cpp_path), "-o", str(bin_p),
                ],
                check=True,
            )
            subprocess.run(
                [str(bin_p), "--cpp", str(cpp_path), "--out", str(out_p), "--threads", "4", "--only-row", "16"],
                check=True,
            )
            rep = json.loads(out_p.read_text(encoding="utf-8"))
            check(len(rep["rows"]) == 1 and rep["rows"][0]["tag"] == "0.8500", "C++ replay row 16 check")

    if print_tables:
        print("\n### Certified 25-Row Law-Layer Caps on `g80 = (1, -4/5, 341/2500)`\n")
        print("| Row | Active27 | `S_5` (Gauss hi) | `C_lb` (exact `L(sqrt(pi)/2)`) | `C_cert` (`rho_*`) | `C_cert` (`0.886227`) | `C_stein` (`(L1)-(L5)`) | `G_cert^+` (`rho_*`) |")
        print("|---|---:|---:|---:|---:|---:|---:|---:|")
        for tg, _, _, _ in PINNED_G80_25_ROWS:
            d = parsed_rows[tg]
            st_s = fmt_dec(d["C_stein"], 8, ceiling=True) if d["C_stein"] is not None else "—"
            print(
                f"| `{tg}` | {'yes' if d['in_27'] else 'aux'} | `{fmt_dec(d['S5_hi'], 8, ceiling=True)}` "
                f"| `{fmt_dec(d['C_lb'], 8)}` | `{fmt_dec(d['C_star'], 8, ceiling=True)}` "
                f"| `{fmt_dec(d['C_886'], 8, ceiling=True)}` | `{st_s}` | `{fmt_dec(d['G_star'], 8, ceiling=True)}` |"
            )
        print("\n### Certified 27-Piece Cover Rooms (`#12`) at `tau = 1000/1403`\n")
        print("| Piece | `[a_p, b_p]` | Row | `max_{[a_p, b_p]} p_j(t)` (`rho_*`) | Certified Room `tau - max p_j` | `Delta F_j` (`u=0` shift) |")
        print("|---:|---|---|---:|---:|---:|")
        for pid, a_i, b_i, rtag, v_hi, room in details_27_star:
            zc = parsed_rows[rtag]["zc_gain_lo"]
            print(
                f"| `P{pid:02d}` | `[{fmt_dec(F(a_i, 10**6), 6)}, {fmt_dec(F(b_i, 10**6), 6)}]` | `{rtag}` "
                f"| `{fmt_dec(v_hi, 8, ceiling=True)}` | `{fmt_dec(room, 8, signed=True)}` | `{fmt_dec(zc, 8)}` |"
            )

    return {
        "cpp_sha256": cpp_sha,
        "min_room_27_star": min_room_27_star,
        "worst_p27_star": worst_p27_star,
        "min_room_27_886": min_room_27_886,
        "worst_p27_886": worst_p27_886,
        "min_room_27_eff": min_room_27_eff,
        "min_room_28_star": min_room_28_star,
        "worst_p28_star": worst_p28_star,
        "min_room_28_886": min_room_28_886,
        "b24_star": b24_star,
        "b25_star": b25_star,
        "b25_eff": b25_eff,
        "max_primal_gap_peak": max_primal_gap_peak,
        "max_zc_share": max_zc_share,
        "e1_cuts": e1_cuts,
        "fund_full_violated_pids": fund_full_violated_pids,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Pure-Fraction verifier for g80 sharp-radius law caps.")
    parser.add_argument("--cert", type=Path, default=HERE / "certificate.json", help="Path to certificate.json")
    parser.add_argument("--print-tables", action="store_true", help="Print outward-rounded Markdown tables")
    parser.add_argument("--replay-cpp", action="store_true", help="Recompile and smoke-replay C++ certifier")
    args = parser.parse_args(argv)

    summary = verify_all(args.cert, print_tables=args.print_tables, replay_cpp=args.replay_cpp)
    print(
        "[PASS] degree5-g80-law-caps-gemini-41f5 verified in exact Fraction arithmetic:\n"
        f"  - C++ zero-libm & AST hygiene: PASS (sha256={summary['cpp_sha256'][:16]}...)\n"
        "  - 25 primal witnesses in L(sqrt(pi)/2), 55 covers (25 rho_*, 25 rho_0.886227, 5 Stein), & 4 box replays: PASS\n"
        f"  - Peak primal-to-dual gap (0.8400..0.8860): <= {fmt_dec(summary['max_primal_gap_peak'], 8, ceiling=True)}\n"
        f"  - (E1) small-t g80 cutoffs: 4.18(a)={fmt_dec(summary['e1_cuts']['t1_418a'], 8)}, "
        f"MassNodes={fmt_dec(summary['e1_cuts']['t_mass'], 8)}, sixth-moment={fmt_dec(summary['e1_cuts']['t_sixth'], 8)}\n"
        f"  - 27-piece (#12) min room at tau=1000/1403: {fmt_dec(summary['min_room_27_star'], 8, signed=True)} "
        f"(P{summary['worst_p27_star']:02d} at rho_*), {fmt_dec(summary['min_room_27_886'], 8, signed=True)} (at 0.886227)\n"
        f"  - 28-piece (handoff) min room at tau=1000/1403: {fmt_dec(summary['min_room_28_star'], 8, signed=True)} "
        f"(P{summary['worst_p28_star']:02d} at rho_*)\n"
        f"  - Global lower-hull peak B_g80: {fmt_dec(summary['b24_star'], 10, ceiling=True)} < {fmt_dec(TAU, 10)} "
        f"(room {fmt_dec(TAU - summary['b24_star'], 8, signed=True)})\n"
        f"  - Zero-content shift (4.44 / H8'_j): max share {fmt_dec(summary['max_zc_share'], 6, ceiling=True)} < 0.350000; "
        f"naive fundFull refuted on P{summary['fund_full_violated_pids'][0]:02d}..P{summary['fund_full_violated_pids'][-1]:02d}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
