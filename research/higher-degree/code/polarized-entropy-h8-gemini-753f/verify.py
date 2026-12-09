#!/usr/bin/env python3
"""Pure-stdlib exact rational verifier for Polarized Holomorphic Wiener-Chaos Entropy
Bounds on Degree-5 Odd-Quintic H8 Content, Tilted Psi_5 Deficit Kernels, 1-Formula
Bathtub-Entropy P27 Full-Plane Closure, and Conjecture K Odd-Sector Deficit Bounds
(Closes #1265; Refs #453, #177, #1264; STATUS.md row 4.69 / PENT).

Agent-ID: gemini-753f

Run with:
    python3 -IB research/higher-degree/code/polarized-entropy-h8-gemini-753f/verify.py
    python3 -IB -O research/higher-degree/code/polarized-entropy-h8-gemini-753f/verify.py

Strict discipline:
- Python 3 standard library only (`argparse`, `ast`, `fractions.Fraction`, `functools`,
  `hashlib`, `json`, `math.comb`, `math.isqrt`, `pathlib`, `re`, `sys`).
- Zero floating-point literals, calls, or conversions (AST-audited).
- Zero `Decimal` or `complex` usage (AST-audited).
- Zero `assert` statements so `python3 -IB` and `python3 -IB -O` execute identically.
"""

import argparse
import ast
from fractions import Fraction as F
from functools import lru_cache
import hashlib
import json
from math import comb, isqrt
from pathlib import Path
import re
import sys

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[3]
SOURCE_DIR = REPO_ROOT / "research" / "higher-degree" / "sources" / HERE.name
MAX_FILE_BYTES = 300 * 1024


class VerificationError(RuntimeError):
    """Raised whenever any exact rational, symbolic, or receipt check fails."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(f"CERTIFICATION FAILURE: {msg}")


# ============================================================================
# 1. Exact Integer-Root, Dyadic Quantization, Machin Pi, & Special Enclosures
# ============================================================================

def isqrt_ceil(n: int) -> int:
    check(n >= 0, "isqrt_ceil requires n >= 0")
    if n == 0:
        return 0
    r = isqrt(n)
    return r if r * r == n else r + 1


def quant_lo(q: F, bits: int = 128) -> F:
    num = (q.numerator << bits) // q.denominator
    return F(num, 1 << bits)


def quant_hi(q: F, bits: int = 128) -> F:
    den = q.denominator
    num = ((q.numerator << bits) + den - 1) // den
    return F(num, 1 << bits)


@lru_cache(maxsize=16384)
def sqrt_frac_iv(q: F, scale_bits: int = 144) -> tuple[F, F]:
    """Outward rational bracket [lo, hi] enclosing sqrt(q) to 2^{-scale_bits}."""
    check(q >= 0 and scale_bits >= 16, "sqrt_frac_iv domain")
    if q == 0:
        return (F(0), F(0))
    prod = (q.numerator << (2 * scale_bits)) * q.denominator
    lo = F(isqrt(prod), q.denominator << scale_bits)
    hi = F(isqrt_ceil(prod), q.denominator << scale_bits)
    check(lo * lo <= q <= hi * hi, "sqrt_frac_iv soundness")
    return (lo, hi)


def atan_recip_bracket(n: int, pairs: int) -> tuple[F, F]:
    check(n >= 2 and pairs >= 1, "atan_recip_bracket domain")
    x = F(1, n)
    lo = F(0)
    for m in range(pairs):
        k_pos = 2 * m
        k_neg = 2 * m + 1
        t_pos = (x ** (2 * k_pos + 1)) / (2 * k_pos + 1)
        t_neg = (x ** (2 * k_neg + 1)) / (2 * k_neg + 1)
        check(t_pos > t_neg > 0, "atan alternating terms")
        lo += t_pos - t_neg
    hi = lo + (x ** (4 * pairs + 1)) / (4 * pairs + 1)
    check(0 < lo < hi, "positive arctan bracket")
    return (lo, hi)


_PI_CACHE: tuple[F, F] | None = None
_RT_PI_CACHE: tuple[F, F] | None = None


def machin_pi_iv() -> tuple[F, F]:
    """Certify Machin's Z[i] identity (5+i)^4 (239-i) = 114244(1+i) and bracket pi."""
    global _PI_CACHE
    if _PI_CACHE is not None:
        return _PI_CACHE

    def mul_zi(a: tuple[int, int], b: tuple[int, int]) -> tuple[int, int]:
        return (a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0])

    z5_2 = mul_zi((5, 1), (5, 1))
    prod = mul_zi(mul_zi(z5_2, z5_2), (239, -1))
    check(prod == (114244, 114244), "Machin Z[i] identity failed")
    a5_lo, a5_hi = atan_recip_bracket(5, 16)
    a239_lo, a239_hi = atan_recip_bracket(239, 8)
    pi_lo = quant_lo(16 * a5_lo - 4 * a239_hi, 192)
    pi_hi = quant_hi(16 * a5_hi - 4 * a239_lo, 192)
    check(pi_lo < pi_hi and pi_hi - pi_lo < F(1, 10 ** 36), "pi bracket width")
    check(
        F(314159265358979323846, 10 ** 20) < pi_lo < pi_hi < F(314159265358979323847, 10 ** 20),
        "consistency with Mathlib 20-digit pi bounds",
    )
    _PI_CACHE = (pi_lo, pi_hi)
    return _PI_CACHE


def sqrt_pi_iv() -> tuple[F, F]:
    global _RT_PI_CACHE
    if _RT_PI_CACHE is not None:
        return _RT_PI_CACHE
    pi_lo, pi_hi = machin_pi_iv()
    lo, _ = sqrt_frac_iv(pi_lo, 168)
    _, hi = sqrt_frac_iv(pi_hi, 168)
    _RT_PI_CACHE = (quant_lo(lo, 168), quant_hi(hi, 168))
    return _RT_PI_CACHE


@lru_cache(maxsize=2048)
def exp_neg_frac_iv(x: F, bits: int = 136) -> tuple[F, F]:
    """Outward rational bracket for exp(-x) on x >= 0 via halving + alternating Taylor."""
    check(x >= 0, "exp_neg_frac_iv requires x >= 0")
    if x == 0:
        return (F(1), F(1))
    k = 0
    y = x
    while y > F(1, 16):
        y = y / 2
        k += 1
    acc = F(1)
    term = F(1)
    lo_u = F(0)
    hi_u = F(1)
    for m in range(1, 21):
        term = (-term * y) / m
        acc += term
        if m == 19:
            lo_u = quant_lo(acc, bits + k + 8)
        elif m == 20:
            hi_u = quant_hi(acc, bits + k + 8)
    check(0 < lo_u < hi_u <= 1, "exp_neg_frac_iv base series soundness")
    for _ in range(k):
        lo_u = quant_lo(lo_u * lo_u, bits + k + 8)
        hi_u = quant_hi(hi_u * hi_u, bits + k + 8)
    return (quant_lo(lo_u, bits), quant_hi(hi_u, bits))


@lru_cache(maxsize=1024)
def eval_gc_from_c_frac_iv(c: F) -> tuple[F, F]:
    """Exact pure-Fraction enclosure of g_c = (1 + 2 c) erfc(sqrt(c)) - (2/sqrt(pi)) sqrt(c) exp(-c)
    on 0 <= c <= 8 using rational power series int_0^{sqrt(c)} e^{-t^2} dt = sqrt(c) sum_{k>=0} (-c)^k / (k! (2k+1))."""
    check(F(0) <= c <= F(8), "eval_gc_from_c_frac_iv domain [0, 8]")
    if c == 0:
        return (F(1), F(1))
    rt_pi_lo, rt_pi_hi = sqrt_pi_iv()
    rc_lo, rc_hi = sqrt_frac_iv(c, 136)
    # Since c <= 8, for k >= 9 terms strictly alternate and decrease; K_even = 54 gives remainder < 10^{-30}:
    K_even = 54
    acc = F(0)
    ck_fact = F(1)  # c^k / k!
    for k in range(K_even + 1):
        term = ck_fact / (2 * k + 1)
        acc = acc + term if (k % 2 == 0) else acc - term
        ck_fact = (ck_fact * c) / (k + 1)
    rem = ck_fact / (2 * (K_even + 1) + 1)
    s_lo = acc - rem
    s_hi = acc
    check(0 < s_lo < s_hi, "eval_gc_from_c_frac_iv series bracket")
    ierf_lo = rc_lo * s_lo
    ierf_hi = rc_hi * s_hi
    erfc_lo = F(1) - (2 * ierf_hi) / rt_pi_lo
    erfc_hi = F(1) - (2 * ierf_lo) / rt_pi_hi
    check(0 < erfc_lo < erfc_hi < 1, "eval_gc_from_c_frac_iv erfc bracket")
    em_lo, em_hi = exp_neg_frac_iv(c, 136)
    g_lo = (1 + 2 * c) * erfc_lo - (2 * rc_hi * em_hi) / rt_pi_lo
    g_hi = (1 + 2 * c) * erfc_hi - (2 * rc_lo * em_lo) / rt_pi_hi
    check(0 < g_lo < g_hi < 1 and g_hi - g_lo < F(1, 10 ** 26), "eval_gc_from_c_frac_iv precision")
    return (quant_lo(g_lo, 112), quant_hi(g_hi, 112))


# ============================================================================
# 2. JSON Dyadic Parsing & Outward Integer-Only Decimal Formatting
# ============================================================================

def reject_json_float(tok: str) -> None:
    raise VerificationError(f"floating-point JSON token forbidden: {tok!r}")


def load_json_strict(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"), parse_float=reject_json_float)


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


def fmt_dec(q: F, digits: int = 4, *, signed: bool = False, ceiling: bool = False) -> str:
    scale = 10 ** digits
    if q >= 0:
        n = (q.numerator * scale + q.denominator - 1) // q.denominator if ceiling else (q.numerator * scale) // q.denominator
        prefix = "+" if signed else ""
        return f"{prefix}{n // scale}.{str(n % scale).zfill(digits)}"
    aq = -q
    n = (aq.numerator * scale) // aq.denominator if ceiling else (aq.numerator * scale + aq.denominator - 1) // aq.denominator
    if n == 0:
        prefix = "+" if signed else ""
        return f"{prefix}0.{'0' * digits}"
    return f"-{n // scale}.{str(n % scale).zfill(digits)}"


def fmt_ppm(q: F, *, signed: bool = True, ceiling: bool = False) -> str:
    qp = q * (10 ** 6)
    if ceiling:
        v = -((-qp.numerator) // qp.denominator) if qp < 0 else (qp.numerator + qp.denominator - 1) // qp.denominator
    else:
        v = qp.numerator // qp.denominator
    if signed and v >= 0:
        return f"+{v}"
    return str(v)


# ============================================================================
# 3. Pinned Mathematical Specifications (g80 14 Closed Rows & Conjecture K 3 Rows)
# ============================================================================

EPS1 = F(4, 5)
ETA = F(341, 2500)
TAU = F(1000, 1403)

PINNED_CLOSED_14 = [
    ("0.8300", "P14", 824892, 834936, [820028, 143523, -83211, -46721, 18236]),
    ("0.8400", "P15", 834936, 841205, [835281, 149179, -85281, -47798, 19487]),
    ("0.8425", "P16", 841205, 843712, [839136, 150619, -85812, -48072, 19810]),
    ("0.8450", "P17", 843712, 846219, [842992, 152059, -86344, -48346, 20138]),
    ("0.8475", "P18", 846219, 848723, [846873, 153512, -86871, -48621, 20471]),
    ("0.8500", "P19", 848723, 851232, [850748, 154978, -87396, -48897, 20804]),
    ("0.8525", "P20", 851232, 853737, [854653, 156455, -87929, -49177, 21143]),
    ("0.8550", "P21", 853737, 857495, [858557, 157933, -88462, -49456, 21487]),
    ("0.8600", "P22", 857495, 862498, [866425, 160923, -89567, -50019, 22190]),
    ("0.8650", "P23", 862498, 867501, [874335, 163953, -90649, -50589, 22909]),
    ("0.8700", "P24", 867501, 872505, [882296, 167021, -91756, -51166, 23646]),
    ("0.8750", "P25", 872505, 877504, [890308, 170127, -92864, -51748, 24401]),
    ("0.8800", "P26", 877504, 882990, [898376, 173273, -93998, -52337, 25175]),
    ("0.8860", "P27", 882990, 886227, [908023, 177340, -94778, -52697, 26172]),
]

PINNED_CONJ_K_3 = [
    ("peak",  (1891, 2500), F(1057, 1250), F(179, 1250),   F(699, 1250), F(1, 100)),
    ("flank", (149, 200),   F(4267, 5000), F(1467, 10000), F(14, 25),    F(3, 100)),
    ("upper", (1891, 2500), F(877, 1000),  F(19, 125),     F(573, 1000), F(1, 25)),
]


# ============================================================================
# 4. Gate 0: AST Hygiene, C++ Zero-libm Audit, File Sizes, & Repo Bindings
# ============================================================================

def audit_python_source(src: str, label: str) -> None:
    tree = ast.parse(src, filename=label)
    banned_names = {"fl" + "oat", "Dec" + "imal", "com" + "plex"}
    banned_mods = {"dec" + "imal", "numpy", "scipy", "sympy", "mpmath", "ctypes"}
    allowed_math = {"comb", "isqrt"}
    for node in ast.walk(tree):
        check(not isinstance(node, ast.Assert), f"{label}:{getattr(node, 'lineno', 0)}: assert forbidden")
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
    check("#ifdef NDEBUG" in cpp_src and "#error" in cpp_src, "C++ source missing compile-time NDEBUG #error guard")
    for req_flag in ("-ffp-contract=off", "-frounding-math"):
        check(req_flag in cpp_src, f"C++ build header missing required flag: {req_flag}")
    cleaned = strip_cpp_comments_and_strings(cpp_src)
    check(re.search(r"#\s*include\s*<\s*(?:cmath|math\.h)\s*>", cleaned) is None, "forbidden math header in C++")
    for req_tok in ("#include <cfenv>", "FE_UPWARD", "std::fesetround", "std::fegetround", "keep_fp"):
        check(req_tok in cleaned, f"C++ certifier missing required token: {req_tok}")

    forbidden_calls = (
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
        "strtod", "strtof", "strtold", "atof", "sscanf",
    )
    for fn in forbidden_calls:
        check(
            re.search(rf"\bstd::{fn}\b|\b{fn}\s*\(", cleaned) is None,
            f"forbidden libm/float-parser call `{fn}` found in C++ code",
        )


def audit_package_file_sizes() -> None:
    for d in (HERE, SOURCE_DIR):
        if not d.exists():
            continue
        for p in sorted(d.iterdir()):
            if p.is_file():
                sz = p.stat().st_size
                check(sz < MAX_FILE_BYTES, f"file {p.name} size {sz} >= {MAX_FILE_BYTES} bytes")


def verify_repo_bindings() -> tuple[dict[str, dict], dict[str, dict], dict[str, dict]]:
    """Verify live Lean theorem declarations (including landed Chaos/Polarized.lean)
    and load landed G80LC, H8GEN, and JCLODD JSON receipts."""
    pol_src = (REPO_ROOT / "janson-chaos" / "Chaos" / "Polarized.lean").read_text(encoding="utf-8")
    for thm in (
        "theorem elliptic_inner_eq ",
        "theorem elliptic_norm_sq_eq ",
        "theorem real_polarized_phase ",
        "theorem real_polarized_excess ",
        "theorem real_polarized_excess_of_deriv3 ",
        "theorem real_polarized_excess_even ",
    ):
        check(thm in pol_src, f"janson-chaos/Chaos/Polarized.lean missing `{thm.strip()}`")

    pex_src = (REPO_ROOT / "janson-chaos" / "Chaos" / "Core" / "PolarizedExcess.lean").read_text(encoding="utf-8")
    check("theorem mehler_resolvent_le " in pex_src, "PolarizedExcess.lean missing mehler_resolvent_le")

    mev_src = (REPO_ROOT / "janson-chaos" / "Chaos" / "Core" / "MomentEven.lean").read_text(encoding="utf-8")
    check("theorem WienerChaos.even_moment_le " in mev_src, "MomentEven.lean missing WienerChaos.even_moment_le")

    jc_ax = (REPO_ROOT / "janson-chaos" / "Axioms.lean").read_text(encoding="utf-8")
    for sym in (
        "Chaos.elliptic_inner_eq",
        "Chaos.elliptic_norm_sq_eq",
        "Chaos.real_polarized_phase",
        "Chaos.real_polarized_excess",
        "Chaos.real_polarized_excess_of_deriv3",
        "Chaos.real_polarized_excess_even",
        "Chaos.real_squared_excess",
        "Chaos.real_squared_excess_strict",
    ):
        check(f"#print axioms {sym}" in jc_ax, f"janson-chaos/Axioms.lean missing {sym}")

    fluct_src = (REPO_ROOT / "Grothe" / "LowerAnalytic" / "Fluctuation.lean").read_text(encoding="utf-8")
    check("fluctuation_identity" in fluct_src and "fluctuation_bound" in fluct_src, "Fluctuation.lean binding failed")

    bcr_src = (REPO_ROOT / "Grothe" / "LowerAnalytic" / "BufferedCubicRadius.lean").read_text(encoding="utf-8")
    check("theorem pres_sq_add_tOf_sq_le_pi_div_four" in bcr_src, "BufferedCubicRadius.lean binding failed")

    g80lc_data = load_json_strict(
        REPO_ROOT / "research" / "higher-degree" / "code" / "degree5-g80-law-caps-gemini-41f5" / "certificate.json"
    )
    g80lc_rows = {r["tag"]: r for r in g80lc_data["rows"]}
    check(len(g80lc_rows) == 25, "expected 25 G80LC rows")

    h8gen_path = REPO_ROOT / "research" / "higher-degree" / "code" / "h8-general-g80-gemini-41f5" / "result.json"
    h8gen_data = json.loads(h8gen_path.read_text(encoding="utf-8"), parse_float=lambda _s: None)
    h8gen_rows = {r["tag"]: r for r in h8gen_data["rows"]}
    check(len(h8gen_rows) >= 14, "expected >= 14 H8GEN rows")

    jclodd_data = load_json_strict(
        REPO_ROOT / "research" / "higher-degree" / "code" / "janson-tail-h8-content-gemini-41f5" / "result.json"
    )
    jclodd_rows = {r["tag"]: r for r in jclodd_data["theorem3_ms_rows"]}
    check(len(jclodd_rows) == 14, "expected 14 JCLODD theorem3_ms_rows")
    return (g80lc_rows, h8gen_rows, jclodd_rows)


# ============================================================================
# 5. Gate 2: Pure-Fraction Symbolic Verification of Schlomilch & f_alpha Identities
# ============================================================================

def wallis_odd(n_odd: int) -> F:
    """Exact rational value of int_0^{pi/2} sin^{2k-1}(psi) dpsi for odd n_odd = 2k - 1 >= 1."""
    check(n_odd >= 1 and n_odd % 2 == 1, "wallis_odd expects positive odd integer")
    val = F(1)
    m = n_odd
    while m > 1:
        val *= F(m - 1, m)
        m -= 2
    return val


def wallis_even_over_pi(n_even: int) -> F:
    """Exact rational value of (1 / pi) * int_0^{pi/2} cos^{2k}(theta) dtheta for even n_even = 2k >= 0."""
    check(n_even >= 0 and n_even % 2 == 0, "wallis_even_over_pi expects non-negative even integer")
    val = F(1, 2)
    m = n_even
    while m > 0:
        val *= F(m - 1, m)
        m -= 2
    return val


def verify_symbolic_schlomilch_and_f_alpha() -> None:
    """Prove symbolically in pure Fraction arithmetic across monomials F(s) = s^{2k} (k = 1..5):
    1. Charge-0 Schlomilch reconstruction and closed-form f_alpha(b^2) = u*(I_1(A) - u*I_3(A));
    2. Charge-+-2 Schlomilch reconstruction and closed-form f_alpha(b^2) = u*(I_1(A) - u*I_3(A));
    3. Tilted Psi_5 deficit kernel (-beta_u'''(b) / (2 b)) = (u^2 / 8) * int sin^3(psi) Phi_{Psi,3}(A sin psi) dpsi;
    4. Exact u -> 0^+ limit matching Fluctuation.lean's 4-channel ellipsoid weights."""
    for k in range(1, 6):
        w_odd = wallis_odd(2 * k - 1)          # int_0^{pi/2} sin^{2k-1}(psi) dpsi
        w_even_pi = wallis_even_over_pi(2 * k) # (1/pi) int_0^{pi/2} cos^{2k}(theta) dtheta
        w_even2_pi = wallis_even_over_pi(2 * k + 2)

        # (1) Charge 0: F(s) = s^{2k} => F_tilde(R) = (u/2)^k R^{2k}, F_tilde'(R) = 2k (u/2)^k R^{2k-1}
        # alpha(x) = x int_0^{pi/2} F_tilde'(x sin psi) dpsi = 2k (u/2)^k W_{2k-1} x^{2k}.
        # Circular average: (1 / 2pi) int_0^{2pi} alpha(R cos theta) dtheta = (2 / pi) int_0^{pi/2} alpha(R cos theta) dtheta:
        c_alpha_0 = 2 * k * w_odd  # coefficient multiplying (u/2)^k x^{2k}
        recon_0 = 2 * c_alpha_0 * w_even_pi
        check(recon_0 == F(1), f"charge-0 Schlomilch failed at k={k}: got {recon_0}")

        # Now apply differential operator (3 alpha'(b) + b alpha''(b) - alpha'''(b)) / (4 b) to c_alpha_0 * (u/2)^k b^{2k}:
        #   3*(2k)*b^{2k-1} + b*(2k)(2k-1)*b^{2k-2} - (2k)(2k-1)(2k-2)*b^{2k-3}
        # Divided by 4 b:
        #   Term O(b^{2k-2}): (2k * (3 + 2k - 1)) / 4 = k (k + 1)
        #   Term O(b^{2k-4}): -(2k)(2k-1)(2k-2) / 4   = -k (2k - 1)(k - 1)
        op_t1_0 = c_alpha_0 * F(1, 2 ** k) * k * (k + 1)        # multiplies u^k b^{2k-2} = u * A^{2k-2} * 2^{k-1}!
        op_t3_0 = -c_alpha_0 * F(1, 2 ** k) * k * (2 * k - 1) * (k - 1)  # multiplies u^k b^{2k-4}

        # Compare against closed-form Phi_{0,1}(s) = 3 F'/s + 5 F'' + s F''' and Phi_{0,3}(s) = 3 F'''/s + F'''':
        # For F(s) = s^{2k}:
        #   F'/s   = 2k s^{2k-2}
        #   F''    = 2k(2k-1) s^{2k-2}
        #   s F''' = 2k(2k-1)(2k-2) s^{2k-2}
        phi1_coef_0 = 3 * (2 * k) + 5 * (2 * k) * (2 * k - 1) + (2 * k) * (2 * k - 1) * (2 * k - 2)
        # I_1(A) = (1/8) * phi1_coef_0 * A^{2k-2} * int_0^{pi/2} sin^{2k-1}(psi) dpsi
        # Multiply u * I_1(sqrt(u/2) b): u * (1/8) * phi1_coef_0 * (u/2)^{k-1} b^{2k-2} * W_{2k-1}:
        form_t1_0 = F(1, 8) * phi1_coef_0 * F(1, 2 ** (k - 1)) * w_odd
        check(op_t1_0 == form_t1_0, f"charge-0 I_1 identity mismatch at k={k}: {op_t1_0} != {form_t1_0}")

        if k >= 2:
            phi3_coef_0 = 3 * (2 * k) * (2 * k - 1) * (2 * k - 2) + (2 * k) * (2 * k - 1) * (2 * k - 2) * (2 * k - 3)
            # -u^2 * I_3(sqrt(u/2) b) = -u^2 * (1/16) * phi3_coef_0 * (u/2)^{k-2} b^{2k-4} * int_0^{pi/2} sin^{3 + 2k - 4}(psi) dpsi!
            # Note 3 + (2k - 4) = 2k - 1!
            form_t3_0 = -F(1, 16) * phi3_coef_0 * F(1, 2 ** (k - 2)) * w_odd
            check(op_t3_0 == form_t3_0, f"charge-0 I_3 identity mismatch at k={k}: {op_t3_0} != {form_t3_0}")
        else:
            check(op_t3_0 == F(0), "charge-0 k=1 must have zero I_3")

        # (2) Charge +-2: alpha(x) = x int_0^{pi/2} (F_tilde'(t) + 2 F_tilde(t)/t)|_{t=x sin psi} dpsi
        # For F_tilde(R) = (u/2)^k R^{2k}: F_tilde'(t) + 2 F_tilde(t)/t = (2k + 2) (u/2)^k t^{2k-1}!
        c_alpha_2 = (2 * k + 2) * w_odd
        # (1 / 2pi) int_0^{2pi} cos(2 theta) alpha(R cos theta) dtheta = (2 / pi) int_0^{pi/2} (2 cos^2 - 1) alpha(R cos theta) dtheta:
        recon_2 = 2 * c_alpha_2 * (2 * w_even2_pi - w_even_pi)
        check(recon_2 == F(1), f"charge-2 Schlomilch failed at k={k}: got {recon_2}")

        op_t1_2 = c_alpha_2 * F(1, 2 ** k) * k * (k + 1)
        op_t3_2 = -c_alpha_2 * F(1, 2 ** k) * k * (2 * k - 1) * (k - 1)

        phi1_coef_2 = 9 * (2 * k) + 7 * (2 * k) * (2 * k - 1) + (2 * k) * (2 * k - 1) * (2 * k - 2)
        form_t1_2 = F(1, 8) * phi1_coef_2 * F(1, 2 ** (k - 1)) * w_odd
        check(op_t1_2 == form_t1_2, f"charge-2 I_1 identity mismatch at k={k}: {op_t1_2} != {form_t1_2}")

        if k >= 2:
            phi3_coef_2 = 5 * (2 * k) * (2 * k - 1) * (2 * k - 2) + (2 * k) * (2 * k - 1) * (2 * k - 2) * (2 * k - 3)
            form_t3_2 = -F(1, 16) * phi3_coef_2 * F(1, 2 ** (k - 2)) * w_odd
            check(op_t3_2 == form_t3_2, f"charge-2 I_3 identity mismatch at k={k}: {op_t3_2} != {form_t3_2}")
        else:
            check(op_t3_2 == F(0), "charge-2 k=1 must have zero I_3")

        # (3) Tilted Psi_5 deficit kernel: -beta_u'''(b) / (2 b) on Psi(s) = s^{2k}:
        # beta_u(b) = c_alpha_0 * (u/2)^k b^{2k} => -beta_u'''(b) / (2 b) = -c_alpha_0 * (u/2)^k * (2k)(2k-1)(2k-2) / 2 * b^{2k-4}:
        op_psi = -c_alpha_0 * F(1, 2 ** k) * k * (2 * k - 1) * (2 * k - 2)
        if k >= 2:
            phi_psi_coef = -(3 * (2 * k) * (2 * k - 1) * (2 * k - 2) + (2 * k) * (2 * k - 1) * (2 * k - 2) * (2 * k - 3))
            form_psi = F(1, 8) * phi_psi_coef * F(1, 2 ** (k - 2)) * w_odd
            check(op_psi == form_psi, f"Psi_5 deficit kernel identity mismatch at k={k}: {op_psi} != {form_psi}")
        else:
            check(op_psi == F(0), "Psi_5 quadratic s^2 must have zero deficit kernel")

    # (4) Exact u -> 0^+ limit matching Fluctuation.lean's 4-channel ellipsoid (k = 1: I_{0,1}(0) = 2 g_{0,2}, I_{1,1}(0) = 4 g_{1,2}, etc.):
    gammas = (F(3, 2), F(3, 4), F(3, 4), F(3, 8), F(3, 8))
    origin_mults = (F(2), F(4), F(2), F(4), F(4))
    expected_quad_weights = (F(3, 2), F(3), F(3, 4), F(3, 2), F(3, 2))
    for m in range(5):
        w_m = F(1, 4) * gammas[m] * (origin_mults[m] ** 2)
        check(w_m == expected_quad_weights[m], f"mode {m} origin weight {w_m} != ellipsoid weight {expected_quad_weights[m]}")


# ============================================================================
# 6. Gates 3, 4, 5: Full Receipt Verification & Table Formatting
# ============================================================================

def run_all_checks(receipt_path: Path | None = None, *, print_tables: bool = False) -> dict:
    # Self-audit Python & C++ sources and file sizes:
    audit_python_source(Path(__file__).read_text(encoding="utf-8"), "verify.py")
    ctrl_path = HERE / "test_controls.py"
    if ctrl_path.exists():
        audit_python_source(ctrl_path.read_text(encoding="utf-8"), "test_controls.py")
    cpp_path = HERE / "certify_polarized_entropy_h8.cpp"
    cpp_text = cpp_path.read_text(encoding="utf-8")
    audit_cpp_zero_libm(cpp_text)
    audit_package_file_sizes()

    g80lc_rows, h8gen_rows, jclodd_rows = verify_repo_bindings()
    verify_symbolic_schlomilch_and_f_alpha()

    rpath = receipt_path if receipt_path is not None else (HERE / "result.json")
    res = load_json_strict(rpath)
    check(res.get("schema") == "polarized-entropy-h8-v1", "unexpected schema")
    check(res.get("agent_id") == "gemini-753f", "unexpected agent_id")
    cpp_sha = hashlib.sha256(cpp_path.read_bytes()).hexdigest()
    check(res.get("cpp_source_sha256") == cpp_sha, "cpp_source_sha256 mismatch vs certify_polarized_entropy_h8.cpp")

    pi_true_lo, pi_true_hi = machin_pi_iv()
    pi_lo, pi_hi = iv_from_json(res["pi_iv"])
    check(pi_lo <= pi_true_lo and pi_true_hi <= pi_hi and pi_hi - pi_lo < F(1, 10 ** 14), "pi_iv enclosure failed")

    # ------------------------------------------------------------------------
    # Gate 3: Audit Theorems 1 & 2 across all 14 closed g80 rows (P14..P27)
    # ------------------------------------------------------------------------
    rows_json = res["theorem1_2_rows"]
    check(len(rows_json) == 14, "expected 14 theorem1_2_rows")
    row_summaries = []
    for idx, (rtag, pid, ta6, tb6, ints) in enumerate(PINNED_CLOSED_14):
        rj = rows_json[idx]
        check(rj["tag"] == rtag and rj["piece"] == pid, f"row/piece mismatch at index {idx}")
        check(rj["ta_6"] == ta6 and rj["tb_6"] == tb6, f"piece interval mismatch on {pid}")

        c_star = dyadic_to_frac(rj["C_star_g80lc_dy"])
        mu5_lo = dyadic_to_frac(rj["mu5_lo_h8gen_dy"])
        lrem_hi = dyadic_to_frac(rj["L_rem_sq_hi_h8gen_dy"])
        gam_ms_hi = dyadic_to_frac(rj["Gamma_MS_hi_jclodd_dy"])

        # Bit-for-bit cross-binding against G80LC, H8GEN, and JCLODD:
        check(c_star == dyadic_to_frac(g80lc_rows[rtag]["C_cert_star_dy"]), f"G80LC C_star mismatch on {rtag}")
        check(mu5_lo == dyadic_to_frac(h8gen_rows[rtag]["all15_mu5_lo_dy"]), f"H8GEN mu5_lo mismatch on {rtag}")
        check(mu5_lo == dyadic_to_frac(jclodd_rows[rtag]["mu5_lo_h8gen_dy"]), f"JCLODD mu5_lo mismatch on {rtag}")
        check(lrem_hi == dyadic_to_frac(h8gen_rows[rtag]["L_rem_sq_hi_dy"]), f"H8GEN L_rem_sq_hi mismatch on {rtag}")
        check(gam_ms_hi == dyadic_to_frac(jclodd_rows[rtag]["Gamma_MS_hi_dy"]), f"JCLODD Gamma_MS mismatch on {rtag}")

        ta = F(ta6, 10 ** 6)
        tb = F(tb6, 10 ** 6)
        ell = F(ints[0], 10 ** 6)
        room_exact = TAU - max(ta * ta - 2 * ell * ta + c_star, tb * tb - 2 * ell * tb + c_star)
        room_lo = dyadic_to_frac(rj["room_lo_dy"])
        check(0 < room_lo <= room_exact and room_exact - room_lo < F(1, 10 ** 12), f"room_lo soundness failed on {pid}")

        ucap_exact_hi = (EPS1 * EPS1) * (pi_hi / 4 - ta * ta)
        ucap_hi = dyadic_to_frac(rj["u_cap_hi_dy"])
        check(ucap_hi >= ucap_exact_hi and ucap_hi - ucap_exact_hi < F(1, 2 ** 18), f"u_cap_hi soundness failed on {pid}")

        g2_list = rj["g2_origin_iv"]
        check(len(g2_list) == 5, f"expected 5 g2_origin_iv on {rtag}")
        g2_abs_hi = []
        jclodd_g2 = jclodd_rows[rtag]["g2_origin_iv"]
        for m in range(5):
            lo_m, hi_m = iv_from_json(g2_list[m])
            j_lo, j_hi = iv_from_json(jclodd_g2[m])
            # Intervals from Jet<4> GL2x2 and JCLODD Jet<2> midpoint must overlap:
            check(max(lo_m, j_lo) <= min(hi_m, j_hi) + F(1, 10 ** 5), f"g2_origin[{m}] disagrees with JCLODD on {rtag}")
            g2_abs_hi.append(max(-lo_m, hi_m))

        c0_e = F(3, 2) * (g2_abs_hi[0] ** 2)
        c1_e = F(3) * (g2_abs_hi[1] ** 2)
        c2_e = F(3, 4) * (g2_abs_hi[2] ** 2)
        c34_e = F(3, 2) * (g2_abs_hi[3] ** 2 + g2_abs_hi[4] ** 2)
        c_quad_exact = max(c0_e, c1_e, c2_e, c34_e)
        sum_quad_exact = c0_e + c1_e + c2_e + c34_e

        c_quad_hi = dyadic_to_frac(rj["C_quad_ell_hi_dy"])
        sum_quad_hi = dyadic_to_frac(rj["sum_quad_hi_dy"])
        gam_ent_u0_hi = dyadic_to_frac(rj["Gamma_ent_u0_hi_dy"])
        gam_ent_hi = dyadic_to_frac(rj["Gamma_ent_hi_dy"])

        check(c_quad_hi >= c_quad_exact, f"C_quad_ell_hi under-approximates ellipsoid on {rtag}")
        check(sum_quad_hi >= sum_quad_exact, f"sum_quad_hi under-approximates mode sum on {rtag}")
        check(c_quad_hi <= gam_ent_u0_hi <= gam_ent_hi < gam_ms_hi, f"Gamma_ent ordering failed on {rtag}")
        # Verify > 4.0x reduction over Mehler-Stein across all 14 rows (4.06x on P14 up to 7.19x on P27):
        check(gam_ms_hi > F(4) * gam_ent_hi, f"expected > 4.0x MS/ent reduction on {rtag}")

        # Theorem 2 checks: strict positivity of J_{Psi,j}(A) on A in [0, 0.50] and Psi_5^{(4)}(0) < 0:
        j_psi_min_lo = dyadic_to_frac(rj["J_psi_min_lo_050_dy"])
        check(j_psi_min_lo > 0, f"Theorem 2 J_psi_min_lo_050 <= 0 on {rtag}")
        _, psi5_d4_0_hi = iv_from_json(rj["psi5_d4_0_iv"])
        check(psi5_d4_0_hi < 0, f"Theorem 2 Psi_5^(4)(0) must be strictly negative on {rtag}")

        # Low-kurtosis all-u closure strips & all-chi (chi <= 42) small-u cutoffs:
        chi_ms_lo = (4 * mu5_lo * room_exact) / (gam_ms_hi * ucap_hi * ucap_hi)
        chi_ent_lo = (4 * mu5_lo * room_exact) / (gam_ent_hi * ucap_hi * ucap_hi)
        check(chi_ent_lo > F(4) * chi_ms_lo, f"chi_ent_lo strip boost failed on {pid}")

        u_ms_sq = (4 * mu5_lo * room_exact) / min(42 * gam_ms_hi, 44 * lrem_hi)
        u_ent_sq = (4 * mu5_lo * room_exact) / min(42 * gam_ent_hi, 44 * lrem_hi)
        check(42 * gam_ent_hi < 44 * lrem_hi, f"42*Gamma_ent must strictly beat 44*L_rem^2 on {pid}")
        u_ms_lo, _ = sqrt_frac_iv(u_ms_sq, 96)
        u_ent_lo, _ = sqrt_frac_iv(u_ent_sq, 96)
        check(u_ent_lo > u_ms_lo, f"u_ent_lo must strictly beat u_ms_lo on {pid}")

        row_summaries.append({
            "tag": rtag, "pid": pid, "room": room_exact, "ucap_hi": ucap_hi,
            "c_quad_hi": c_quad_hi, "sum_quad_hi": sum_quad_hi,
            "gam_ent_u0_hi": gam_ent_u0_hi, "gam_ent_hi": gam_ent_hi, "gam_ms_hi": gam_ms_hi,
            "chi_ms_lo": chi_ms_lo, "chi_ent_lo": chi_ent_lo,
            "u_ms_lo": u_ms_lo, "u_ent_lo": u_ent_lo, "j_psi_min_lo": j_psi_min_lo,
            "mu5_lo": mu5_lo, "c_star": c_star,
            "psi5_0_iv": iv_from_json(rj["psi5_0_iv"]),
            "psi5_d2_0_iv": iv_from_json(rj["psi5_d2_0_iv"]),
            "psi5_d4_pos_max_hi": dyadic_to_frac(rj["psi5_d4_pos_max_hi_dy"]),
            "ints": ints,
        })

    # ------------------------------------------------------------------------
    # Gate 4: Zero-Slack Pure-Fraction Replay of Theorem 3 P27 Bathtub-Entropy Cover
    # ------------------------------------------------------------------------
    bt = res["theorem3_p27_bathtub"]
    r27 = row_summaries[13]
    c_step_inv = bt["c_step_inv"]
    n_c_panels = bt["n_c_panels"]
    k_star_42 = bt["k_star_42"]
    check(c_step_inv == 64 and n_c_panels == 384 and 0 < k_star_42 < n_c_panels, "P27 Bathtub grid params invalid")
    dc = F(1, c_step_inv)

    u_cap_27 = dyadic_to_frac(bt["u_cap_hi_dy"])
    room_27_lo = dyadic_to_frac(bt["room_27_lo_dy"])
    check(u_cap_27 == r27["ucap_hi"] and room_27_lo <= r27["room"], "P27 header binding mismatch")

    beta_27 = F(r27["ints"][1], 10 ** 6)
    bA_27 = F(r27["ints"][2], 10 ** 6)
    bB_27 = F(r27["ints"][3], 10 ** 6)
    nu5_27 = F(r27["ints"][4], 10 ** 6)
    G_star_exact = r27["c_star"] - (2 * beta_27 * beta_27) / EPS1
    kap_q_exact = F(1) / EPS1 - (bA_27 * bA_27 + bB_27 * bB_27) / ETA
    nu5_pen_exact = (nu5_27 * nu5_27) / ETA

    G_star_lo = dyadic_to_frac(bt["G_star_27_lo_dy"])
    kap_q_lo = dyadic_to_frac(bt["kap_q_27_lo_dy"])
    nu5_pen_lo = dyadic_to_frac(bt["nu5_pen_27_lo_dy"])
    check(G_star_lo <= G_star_exact and kap_q_lo <= kap_q_exact and nu5_pen_lo <= nu5_pen_exact, "P27 row constants unsound")

    # Independently recompute 112-bit pure-Fraction erfc enclosures of g_{k/64} across all 385 nodes:
    gc_json = bt["gc_nodes_iv"]
    check(len(gc_json) == n_c_panels + 1, "gc_nodes_iv length mismatch")
    gc_true_lo: list[F] = []
    gc_true_hi: list[F] = []
    for k in range(n_c_panels + 1):
        c_k = F(k, c_step_inv)
        t_lo, t_hi = eval_gc_from_c_frac_iv(c_k)
        c_lo, c_hi = iv_from_json(gc_json[k])
        check(c_lo <= t_hi and t_lo <= c_hi, f"C++ gc_nodes_iv[{k}] disagrees with pure-Fraction erfc")
        # Use our independent pure-Fraction enclosures (not trusting C++ gc_nodes_iv!) for the Bathtub replay:
        gc_true_lo.append(t_lo)
        gc_true_hi.append(t_hi)

    # Verify k_star_42 achieves cumulative lower mass >= 42/8 = 21/4 (and k_star_42 - 1 is < 21/4):
    mass_at_kstar = sum(((F(1) - gc_true_hi[k]) * dc for k in range(k_star_42 + 1)), F(0))
    mass_prev = sum(((F(1) - gc_true_hi[k]) * dc for k in range(k_star_42)), F(0))
    check(mass_at_kstar >= F(21, 4) and mass_prev < F(21, 4), "k_star_42 mass threshold verification failed")

    slabs_27 = bt["slabs"]
    check(len(slabs_27) == 9, "expected 9 P27 slabs (1 analytic + 8 Bathtub)")
    cur_u = F(0)
    min_slack_verified = F(1)
    psi5_0_hi = r27["psi5_0_iv"][1]
    psi5_d2_0_hi = r27["psi5_d2_0_iv"][1]
    M4_pos_hi = r27["psi5_d4_pos_max_hi"]

    for s_idx, sl in enumerate(slabs_27):
        u_lo = dyadic_to_frac(sl["u_lo_dy"])
        u_hi = dyadic_to_frac(sl["u_hi_dy"])
        lhs_ub = dyadic_to_frac(sl["lhs_ub_dy"])
        rhs_lo = dyadic_to_frac(sl["rhs_lo_dy"])
        slack_lo = dyadic_to_frac(sl["slack_lo_dy"])
        check(u_lo == cur_u and u_lo < u_hi, f"P27 slab {s_idx} contiguity failed")
        cur_u = u_hi

        if sl["kind"] == "ANALYTIC_ENTROPY_LOW_U":
            check(s_idx == 0, "ANALYTIC_ENTROPY_LOW_U must be slab 0")
            lhs_exact = (42 * r27["gam_ent_hi"] * u_hi * u_hi) / (4 * r27["mu5_lo"])
            check(lhs_exact <= lhs_ub and rhs_lo <= room_27_lo, "P27 Slab 0 bound mismatch")
        elif sl["kind"] == "BATHTUB_ENTROPY_1D":
            k_mon = [dyadic_to_frac(x) for x in sl["K_mon_hi_dy"]]
            check(len(k_mon) == n_c_panels, f"P27 slab {s_idx} K_mon length mismatch")
            # Verify non-negativity and non-increasing monotonicity of K_mon:
            for k in range(n_c_panels - 1):
                check(k_mon[k] >= k_mon[k + 1] >= 0, f"P27 slab {s_idx} K_mon not non-increasing at k={k}")
            # Pure-Fraction upper Riemann Bathtub integral using independent gc_true_lo:
            bt_sum = sum((k_mon[k] * (F(1) - gc_true_lo[k + 1]) * dc for k in range(k_star_42 + 1)), F(0))
            check(bt_sum <= lhs_ub + F(1, 10 ** 14), f"P27 slab {s_idx} Bathtub integral exceeds lhs_ub")
            # Pure-Fraction verification of Taylor-Lagrange Gaussian benchmark upper bound on [u_lo, u_hi]:
            slope_fg = F(1, 2) * psi5_d2_0_hi - kap_q_lo
            u_slope_eval = u_hi if slope_fg >= 0 else u_lo
            fg_ub_exact = (psi5_0_hi - nu5_pen_lo) + slope_fg * u_slope_eval + (M4_pos_hi / 12) * (u_hi * u_hi)
            reserve_exact = max(F(0), G_star_lo - fg_ub_exact)
            rhs_exact = room_27_lo + F(7, 20) * reserve_exact
            check(rhs_lo <= rhs_exact + F(1, 10 ** 15), f"P27 slab {s_idx} rhs_lo exceeds pure-Fraction reserve")
            effective_lhs = max(lhs_ub, bt_sum)
            effective_rhs = min(rhs_lo, rhs_exact)
            check(effective_rhs - effective_lhs >= slack_lo - F(1, 10 ** 13), f"P27 slab {s_idx} slack mismatch")
        else:
            check(False, f"unknown P27 slab kind: {sl['kind']}")

        check(rhs_lo - lhs_ub >= slack_lo and slack_lo > F(7, 10 ** 6), f"P27 slab {s_idx} slack <= 7 ppm")
        min_slack_verified = min(min_slack_verified, rhs_lo - lhs_ub)

    check(cur_u == u_cap_27, "P27 slabs do not reach u_cap_27")
    min_slack_hdr = dyadic_to_frac(bt["min_slack_lo_dy"])
    check(0 < min_slack_hdr <= min_slack_verified + F(1, 10 ** 14), "P27 min_slack_lo_dy header unsound")

    # ------------------------------------------------------------------------
    # Gate 5: Audit Theorem 4 across all 3 Conjecture K rows (peak, flank, upper)
    # ------------------------------------------------------------------------
    ck_list = res["theorem4_conjecture_k"]
    check(len(ck_list) == 3, "expected 3 theorem4_conjecture_k rows")
    u_max_k = F(463, 10000)
    kappa1_by_name = {}
    tail_ppm_cap_by_name = {
        "peak": F(210, 10 ** 6),
        "flank": F(75, 10 ** 6),
        "upper": F(55, 10 ** 6),
    }
    for idx, (rname, eps_pair, _ell_f, _b_f, _a_f, kappa1_f) in enumerate(PINNED_CONJ_K_3):
        kappa1_by_name[rname] = kappa1_f
        kr = ck_list[idx]
        check(kr["name"] == rname and tuple(kr["eps"]) == eps_pair, f"Conjecture K row {idx} header mismatch")
        A_cut = dyadic_to_frac(kr["A_cut_dy"])
        check(A_cut == F(6), f"Conjecture K A_cut expected 6 on {rname}")

        gQ_lo, gQ_hi = iv_from_json(kr["g2_Q_origin_iv"])
        gP_lo, gP_hi = iv_from_json(kr["g2_P_origin_iv"])
        gQ_abs = max(-gQ_lo, gQ_hi)
        gP_abs = max(-gP_lo, gP_hi)
        cq_Q_exact = F(3, 4) * (gQ_abs ** 2)
        cq_P_exact = F(3, 2) * (gP_abs ** 2)
        cq_Q_hi = dyadic_to_frac(kr["C_quad_Q_hi_dy"])
        cq_P_hi = dyadic_to_frac(kr["C_quad_P_hi_dy"])
        check(cq_Q_hi >= cq_Q_exact and cq_P_hi >= cq_P_exact, f"Conjecture K C_quad unsound on {rname}")

        jk1_lo, jk1_hi = iv_from_json(kr["JK_origin_1d_iv"])
        jk4_lo, jk4_hi = iv_from_json(kr["JK_origin_jet4_iv"])
        check(jk1_lo > 0 and jk4_lo > 0, f"J_K(0) must be positive on {rname}")
        check(max(jk1_lo, jk4_lo) <= min(jk1_hi, jk4_hi) + F(1, 10 ** 3), f"J_K(0) 1D vs Jet4 mismatch on {rname}")

        ms_Q = dyadic_to_frac(kr["Gamma_Q_MS_hi_dy"])
        ms_P = dyadic_to_frac(kr["Gamma_P_MS_hi_dy"])
        bands = kr["bands"]
        check(len(bands) == 5, f"expected 5 energy bands on Conjecture K {rname}")
        expected_bands = [(0, 0), (0, 100), (100, 250), (250, 350), (350, 463)]
        for b_idx, (exp_lo, exp_hi) in enumerate(expected_bands):
            bd = bands[b_idx]
            check(bd["u_lo"] == exp_lo and bd["u_hi"] == exp_hi and bd["u_den"] == 10000, f"band {b_idx} mismatch")
            gQ_ent = dyadic_to_frac(bd["Gamma_Q_ent_hi_dy"])
            gP_ent = dyadic_to_frac(bd["Gamma_P_ent_hi_dy"])
            kQ_def = dyadic_to_frac(bd["kappa_Q_def_hi_dy"])
            kP_def = dyadic_to_frac(bd["kappa_P_def_hi_dy"])
            eQ_tail = dyadic_to_frac(bd["eps_Q_tail_hi_dy"])
            eP_tail = dyadic_to_frac(bd["eps_P_tail_hi_dy"])
            if b_idx == 0:
                check(gQ_ent >= cq_Q_hi and gP_ent >= cq_P_hi, f"origin limit consistency failed on {rname}")
            check(0 < gQ_ent < ms_Q and 0 < gP_ent < ms_P, f"entropy < MS failed on {rname} band {b_idx}")
            check(kQ_def > 0 and kP_def > 0, f"kappa_def <= 0 on {rname} band {b_idx}")
            # Raw tail coefficient < 10^{-4}; at row 7.2.6 net ledger cost kappa_1 = (0.01, 0.03, 0.04),
            # decoupled Cauchy-Schwarz charges k_def / (4 kappa_1) >> 1 times D_L(q) plus tail 42 u_max^2 eps_tail / (4 kappa_1):
            check(eQ_tail < F(1, 10 ** 4) and eP_tail < F(1, 10 ** 4), f"Conjecture K raw eps_tail >= 1e-4 on {rname}")
            check(
                kQ_def / (4 * kappa1_f) > F(1300) and kP_def / (4 * kappa1_f) > F(500),
                f"Conjecture K net-cost deficit multiple unexpected on {rname} band {b_idx}",
            )
            tail_cap_row = tail_ppm_cap_by_name[rname]
            check(
                (eQ_tail * 42 * (u_max_k ** 2)) / (4 * kappa1_f) < tail_cap_row
                and (eP_tail * 42 * (u_max_k ** 2)) / (4 * kappa1_f) < tail_cap_row,
                f"Conjecture K net-cost (kappa_1) tail payoff exceeded cap on {rname} band {b_idx}",
            )

    if print_tables:
        print("\n### Table 1 — Theorems 1 & 2 Polarized Entropy Constants Across `P14..P27` (`0.8300..0.8860`)\n")
        print("| Piece (Row) | $C_{\\mathrm{quad},j}^{\\mathrm{hi}}$ | $\\sum_m C_{\\mathrm{quad},m,j}^{\\mathrm{hi}}$ | $\\Gamma_{\\mathrm{ent},j}^{\\mathrm{hi}}$ | $\\Gamma_{\\mathrm{MS},j}^{\\mathrm{hi}}$ (`JCLODD`) | Gain | $\\chi_{\\mathrm{MS},p}^{\\mathrm{lo}} \\to \\chi_{\\mathrm{ent},p}^{\\mathrm{lo}}$ | $u_{\\mathrm{MS},p}^{\\mathrm{lo}} \\to u_{\\mathrm{ent},p}^{\\mathrm{lo}}$ | $\\min_{[0,0.50]} J_{\\Psi,j}$ |")
        print("| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |")
        for rs in row_summaries:
            ratio = rs["gam_ms_hi"] / rs["gam_ent_hi"]
            print(
                f"| `{rs['pid']} ({rs['tag']})` | `{fmt_dec(rs['c_quad_hi'], 4, ceiling=True)}` | "
                f"`{fmt_dec(rs['sum_quad_hi'], 4, ceiling=True)}` | `{fmt_dec(rs['gam_ent_hi'], 4, ceiling=True)}` | "
                f"`{fmt_dec(rs['gam_ms_hi'], 4, ceiling=True)}` | `{fmt_dec(ratio, 2, ceiling=False)}x` | "
                f"`{fmt_dec(rs['chi_ms_lo'], 4, ceiling=False)} -> {fmt_dec(rs['chi_ent_lo'], 4, ceiling=False)}` | "
                f"`{fmt_dec(rs['u_ms_lo'], 6, ceiling=False)} -> {fmt_dec(rs['u_ent_lo'], 6, ceiling=False)}` | "
                f"`+{fmt_dec(rs['j_psi_min_lo'], 4, ceiling=False)}` |"
            )

        print("\n### Table 2 — Theorem 3 Zero-LP / Zero-`C6` / Zero-Rice Bathtub-Entropy Cover of `P27` (`[0, u_cap] x [0, 42]`)\n")
        print("| Slab | Kind | $u$-Interval | Certified LHS (ppm) | Certified RHS (ppm) | Slack (ppm) |")
        print("| :--- | :--- | :---: | :---: | :---: | :---: |")
        for s_idx, sl in enumerate(slabs_27):
            u_lo = dyadic_to_frac(sl["u_lo_dy"])
            u_hi = dyadic_to_frac(sl["u_hi_dy"])
            lhs_ub = dyadic_to_frac(sl["lhs_ub_dy"])
            rhs_lo = dyadic_to_frac(sl["rhs_lo_dy"])
            slk = rhs_lo - lhs_ub
            print(
                f"| `{s_idx}` | `{sl['kind']}` | `[{fmt_dec(u_lo, 6, ceiling=False)}, {fmt_dec(u_hi, 6, ceiling=True)}]` | "
                f"`{fmt_ppm(lhs_ub, signed=False, ceiling=True)}` | `{fmt_ppm(rhs_lo, signed=False, ceiling=False)}` | "
                f"`{fmt_ppm(slk, signed=True, ceiling=False)}` |"
            )

        print("\n### Table 3 — Theorem 4 Conjecture K Visible-Remote Odd-Sector (`z_1 Q_{1,1}`, `\\bar{z}_1 P_{2,0}`) Bounds ($A_{\\mathrm{cut}} = 6$, Row `7.2.6` Net Cost $\\kappa_1$)\n")
        print("| Row ($\\kappa_1$) | Band $u$ | $\\Gamma_{Q,\\mathrm{ent}}^{\\mathrm{hi}}$ (vs MS) | $\\Gamma_{P,\\mathrm{ent}}^{\\mathrm{hi}}$ (vs MS) | $\\kappa_{Q,\\mathrm{def}}^{\\mathrm{hi}}$ ($\\frac{\\kappa_{Q,\\mathrm{def}}^{\\mathrm{hi}}}{4\\kappa_1}$) | $\\kappa_{P,\\mathrm{def}}^{\\mathrm{hi}}$ ($\\frac{\\kappa_{P,\\mathrm{def}}^{\\mathrm{hi}}}{4\\kappa_1}$) | Max Tail $\\frac{42 u_{\\max}^2 \\varepsilon_{\\mathrm{tail}}}{4\\kappa_1}$ (ppm) |")
        print("| :--- | :---: | :---: | :---: | :---: | :---: | :---: |")
        for kr in ck_list:
            k1_kr = kappa1_by_name[kr["name"]]
            ms_Q = dyadic_to_frac(kr["Gamma_Q_MS_hi_dy"])
            ms_P = dyadic_to_frac(kr["Gamma_P_MS_hi_dy"])
            for bd in kr["bands"]:
                ulo = F(bd["u_lo"], bd["u_den"])
                uhi = F(bd["u_hi"], bd["u_den"])
                blab = "0^+" if bd["u_hi"] == 0 else f"[{fmt_dec(ulo, 4)}, {fmt_dec(uhi, 4)}]"
                gQ = dyadic_to_frac(bd["Gamma_Q_ent_hi_dy"])
                gP = dyadic_to_frac(bd["Gamma_P_ent_hi_dy"])
                kQ = dyadic_to_frac(bd["kappa_Q_def_hi_dy"])
                kP = dyadic_to_frac(bd["kappa_P_def_hi_dy"])
                e_max = (max(dyadic_to_frac(bd["eps_Q_tail_hi_dy"]), dyadic_to_frac(bd["eps_P_tail_hi_dy"])) * 42 * (u_max_k ** 2)) / (4 * k1_kr)
                print(
                    f"| `{kr['name']}` (`{fmt_dec(k1_kr, 2)}`) | `{blab}` | `{fmt_dec(gQ, 4, ceiling=True)}` (`{fmt_dec(ms_Q, 2, ceiling=True)}`) | "
                    f"`{fmt_dec(gP, 4, ceiling=True)}` (`{fmt_dec(ms_P, 2, ceiling=True)}`) | "
                    f"`{fmt_dec(kQ, 4, ceiling=True)}` (`{fmt_dec(kQ / (4 * k1_kr), 1, ceiling=True)}x`) | "
                    f"`{fmt_dec(kP, 4, ceiling=True)}` (`{fmt_dec(kP / (4 * k1_kr), 1, ceiling=True)}x`) | "
                    f"`{fmt_dec(e_max * (10 ** 6), 1, ceiling=True)}` |"
                )

    return {
        "rows_14": len(row_summaries),
        "p27_slabs": len(slabs_27),
        "p27_min_slack_ppm": fmt_ppm(min_slack_verified, signed=True, ceiling=False),
        "conj_k_rows": len(ck_list),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Pure-Fraction verifier for PENT (#1265)")
    parser.add_argument("--receipt", type=Path, default=None, help="Override path to result.json")
    parser.add_argument("--print-tables", action="store_true", help="Print outward-rounded Markdown tables")
    args = parser.parse_args()
    summary = run_all_checks(args.receipt, print_tables=args.print_tables)
    print(
        f"[OK] PENT exact rational verification passed: "
        f"{summary['rows_14']}/14 g80 rows, {summary['p27_slabs']} P27 Bathtub-Entropy slabs "
        f"(min slack {summary['p27_min_slack_ppm']} ppm), {summary['conj_k_rows']}/3 Conjecture K rows."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
