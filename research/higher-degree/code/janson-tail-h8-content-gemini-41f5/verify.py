#!/usr/bin/env python3
"""Pure-stdlib exact rational verifier for Janson radial squared-excess law caps (Jc),
k = 5 complexWick quintic projection/Rice caps, and Mehler-Stein + fourth-cumulant
ellipsoid non-junta H8 odd-quintic content analysis on g80 (Refs #453, #922;
STATUS.md row 4.67 / JCLODD).

Agent-ID: gemini-41f5

Run with:
    python3 -IB research/higher-degree/code/janson-tail-h8-content-gemini-41f5/verify.py
    python3 -IB -O research/higher-degree/code/janson-tail-h8-content-gemini-41f5/verify.py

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
from functools import lru_cache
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


@lru_cache(maxsize=65536)
def sqrt_frac_iv(q: F, scale_bits: int = 160) -> tuple[F, F]:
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
    lo, _ = sqrt_frac_iv(pi_lo, 176)
    _, hi = sqrt_frac_iv(pi_hi, 176)
    _RT_PI_CACHE = (quant_lo(lo, 176), quant_hi(hi, 176))
    return _RT_PI_CACHE


@lru_cache(maxsize=8192)
def exp_neg_frac_iv(x: F, bits: int = 168) -> tuple[F, F]:
    """Outward rational bracket for exp(-x) on x >= 0 via halving + alternating Taylor."""
    check(x >= 0, "exp_neg_frac_iv requires x >= 0")
    if x == 0:
        return (F(1), F(1))
    k = 0
    y = x
    while y > F(1, 16):
        y = y / 2
        k += 1
    # Alternating strictly decreasing series sum_{m=0}^{24} (-y)^m / m! on 0 < y <= 1/16:
    acc = F(1)
    term = F(1)
    lo_u = F(0)
    hi_u = F(1)
    for m in range(1, 25):
        term = (-term * y) / m
        acc += term
        if m == 23:
            lo_u = quant_lo(acc, bits + k + 8)
        elif m == 24:
            hi_u = quant_hi(acc, bits + k + 8)
    check(0 < lo_u < hi_u <= 1, "exp_neg_frac_iv base series soundness")
    for _ in range(k):
        lo_u = quant_lo(lo_u * lo_u, bits + k + 8)
        hi_u = quant_hi(hi_u * hi_u, bits + k + 8)
    return (quant_lo(lo_u, bits), quant_hi(hi_u, bits))


@lru_cache(maxsize=1024)
def eval_gc_frac_iv(r: F) -> tuple[F, F]:
    """Exact pure-Fraction enclosure of g_{r^2} = (1 + 2 r^2) erfc(r) - (2/sqrt(pi)) r exp(-r^2)
    on 0 <= r <= 5 using 140-term alternating erf Taylor series (strictly alternating for k >= 25)."""
    check(F(0) <= r <= F(5), "eval_gc_frac_iv domain [0, 5]")
    if r == 0:
        return (F(1), F(1))
    rt_pi_lo, rt_pi_hi = sqrt_pi_iv()
    r2 = r * r
    # Let I_erf = int_0^r exp(-t^2) dt = sum_{k>=0} (-1)^k r^{2k+1} / (k! (2k+1)).
    # Since r^2 <= 25, for k >= 26 the terms strictly decrease in magnitude!
    K_even = 140
    acc = F(0)
    rk_pow = r  # r^{2k+1} / k!
    for k in range(K_even + 1):
        term = rk_pow / (2 * k + 1)
        acc = acc + term if (k % 2 == 0) else acc - term
        rk_pow = (rk_pow * r2) / (k + 1)
    rem = rk_pow / (2 * (K_even + 1) + 1)
    # Since K_even is even, partial sum `acc` is an UPPER bound and `acc - rem` is a LOWER bound on I_erf:
    ierf_lo = acc - rem
    ierf_hi = acc
    check(0 < ierf_lo < ierf_hi, "eval_gc_frac_iv ierf bracket")
    # erfc(r) = 1 - (2 / sqrt(pi)) * I_erf:
    erfc_lo = F(1) - (2 * ierf_hi) / rt_pi_lo
    erfc_hi = F(1) - (2 * ierf_lo) / rt_pi_hi
    check(0 < erfc_lo < erfc_hi < 1, "eval_gc_frac_iv erfc bracket")
    em_lo, em_hi = exp_neg_frac_iv(r2, 176)
    g_lo = (1 + 2 * r2) * erfc_lo - (2 * r * em_hi) / rt_pi_lo
    g_hi = (1 + 2 * r2) * erfc_hi - (2 * r * em_lo) / rt_pi_hi
    check(0 < g_lo < g_hi < 1 and g_hi - g_lo < F(1, 10 ** 32), "eval_gc_frac_iv precision")
    return (quant_lo(g_lo, 160), quant_hi(g_hi, 160))


@lru_cache(maxsize=65536)
def eval_phi_c_frac_iv(U: F, c: F, terms: int = 34) -> tuple[F, F]:
    """All-positive pure-Fraction series enclosure of Phi_c(U) for U >= 0, c > 0."""
    check(U >= 0 and c > 0, "eval_phi_c_frac_iv domain")
    if U <= c:
        return (F(0), F(0))
    pi_lo, pi_hi = machin_pi_iv()
    Umc = U - c
    if U <= 2 * c:
        w = Umc / U  # in (0, 1/2]
        t_lo, t_hi = sqrt_frac_iv(w, 88)
        t5_lo = quant_lo((t_lo ** 5), 96)
        t5_hi = quant_hi((t_hi ** 5), 96)
        binom = F(1)
        wk_lo = F(1)
        wk_hi = F(1)
        s_lo = F(0)
        s_hi = F(0)
        w_lo = quant_lo(w, 96)
        w_hi = quant_hi(w, 96)
        for k in range(terms):
            coef = binom / ((2 * k + 3) * (2 * k + 5))
            s_lo = quant_lo(s_lo + coef * wk_lo, 96)
            s_hi = quant_hi(s_hi + coef * wk_hi, 96)
            binom = binom * F(2 * k + 3, 2 * k + 2)
            wk_lo = quant_lo(wk_lo * w_lo, 96)
            wk_hi = quant_hi(wk_hi * w_hi, 96)
        rem_hi = 2 * (binom / ((2 * terms + 3) * (2 * terms + 5))) * wk_hi
        lo = quant_lo(((8 * U) / pi_hi) * t5_lo * s_lo, 96)
        hi = min(Umc, quant_hi(((8 * U) / pi_lo) * t5_hi * (s_hi + rem_hi), 96))
        check(0 <= lo <= hi <= Umc, "eval_phi_c_frac_iv near-cut soundness")
        return (lo, hi)

    q = c / U  # in (0, 1/2)
    x_lo, x_hi = sqrt_frac_iv(q, 88)
    binom = F(1)
    qk_lo = F(1)
    qk_hi = F(1)
    as_lo = F(0)
    as_hi = F(0)
    q_lo = quant_lo(q, 96)
    q_hi = quant_hi(q, 96)
    for k in range(terms):
        coef = binom / (2 * k + 1)
        as_lo = quant_lo(as_lo + coef * qk_lo, 96)
        as_hi = quant_hi(as_hi + coef * qk_hi, 96)
        binom = binom * F(2 * k + 1, 2 * k + 2)
        qk_lo = quant_lo(qk_lo * q_lo, 96)
        qk_hi = quant_hi(qk_hi * q_hi, 96)
    rem_hi = 2 * (binom / (2 * terms + 1)) * qk_hi
    asin_lo = x_lo * as_lo
    asin_hi = x_hi * (as_hi + rem_hi)
    acos_lo = max(F(0), pi_lo / 2 - asin_hi)
    acos_hi = pi_hi / 2 - asin_lo
    rad_lo, rad_hi = sqrt_frac_iv(c * Umc, 88)
    lo = max(F(0), quant_lo((2 / pi_hi) * ((U + 2 * c) * acos_lo - 3 * rad_hi), 96))
    hi = min(Umc, quant_hi((2 / pi_lo) * ((U + 2 * c) * acos_hi - 3 * rad_lo), 96))
    check(0 <= lo <= hi <= Umc, "eval_phi_c_frac_iv large-U soundness")
    return (lo, hi)


@lru_cache(maxsize=4096)
def eval_kummer_frac_iv(x: F) -> tuple[tuple[F, F], tuple[F, F]]:
    """160-bit pure-Fraction enclosure of Kummer (rho_K(x), rho_K'(x)) on x in [0, 75]."""
    check(F(0) <= x <= F(75), "eval_kummer_frac_iv domain [0, 75]")
    rt_pi_lo, rt_pi_hi = sqrt_pi_iv()
    if x == 0:
        return ((rt_pi_lo / 2, rt_pi_hi / 2), (rt_pi_lo / 4, rt_pi_hi / 4))
    x_ceil = (x.numerator + x.denominator - 1) // x.denominator
    terms = max(90, 4 * x_ceil + 50)
    check(F(2 * terms + 1, 2 * terms * terms) * x <= F(1, 3), "Kummer tail ratio")
    ex_lo, ex_hi = exp_neg_frac_iv(x, 168)
    s0_lo = s0_hi = s1_lo = s1_hi = t_lo = t_hi = F(1)
    for m in range(1, terms):
        fac = F(2 * m + 1, 2 * m * m) * x
        t_lo = quant_lo(t_lo * fac, 168)
        t_hi = quant_hi(t_hi * fac, 168)
        s0_lo += t_lo
        s0_hi += t_hi
        s1_lo += quant_lo(t_lo / (m + 1), 168)
        s1_hi += quant_hi(t_hi / (m + 1), 168)
    next_hi = quant_hi(t_hi * F(2 * terms + 1, 2 * terms * terms) * x, 168)
    rem0 = F(3, 2) * next_hi
    rem1 = rem0 / (terms + 1)
    rho_lo = quant_lo((rt_pi_lo / 2) * ex_lo * s0_lo, 152)
    rho_hi = quant_hi((rt_pi_hi / 2) * ex_hi * (s0_hi + rem0), 152)
    rhop_lo = quant_lo((rt_pi_lo / 4) * ex_lo * s1_lo, 152)
    rhop_hi = quant_hi((rt_pi_hi / 4) * ex_hi * (s1_hi + rem1), 152)
    check(0 < rho_lo <= rho_hi and 0 < rhop_lo <= rhop_hi, "Kummer positive enclosure")
    return ((rho_lo, rho_hi), (rhop_lo, rhop_hi))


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


def fmt_dec(q: F, digits: int = 6, *, signed: bool = False, ceiling: bool = False) -> str:
    """Outward decimal formatter using exact integer division only (ceiling=True rounds toward +inf,
    ceiling=False rounds toward -inf)."""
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
    """Format q * 10^6 in integer ppm (outward: ceiling=False floors toward -inf, ceiling=True ceils toward +inf)."""
    qp = q * (10 ** 6)
    if ceiling:
        v = -((-qp.numerator) // qp.denominator) if qp < 0 else (qp.numerator + qp.denominator - 1) // qp.denominator
    else:
        v = qp.numerator // qp.denominator
    if signed and v >= 0:
        return f"+{v}"
    return str(v)


# ============================================================================
# 3. Pinned Mathematical Specifications (g80, 27 Law Rows, 30 Pieces, 7 Games)
# ============================================================================

EPS1 = F(4, 5)
ETA = F(341, 2500)
TAU = F(1000, 1403)
C6_LEAN = F(4045313, 100000)
RHO_STAR_RAT = F(88622692545276, 10 ** 14)

PINNED_JC_P16 = [1, 2, 4, 6, 8, 12, 16, 20, 24, 32, 40, 44, 56, 80]

PINNED_LAW_27 = [
    ("0.6250", [555000,  42000, -46500, -27500,  2200], True),
    ("0.6400", [575000,  48000, -49000, -29000,  3000], False),
    ("0.6600", [591927,  67619, -52119, -30561,  4775], True),
    ("0.6800", [615852,  74678, -55412, -32306,  5732], False),
    ("0.7000", [640510,  82216, -58798, -34086,  6827], False),
    ("0.7200", [665915,  90240, -62275, -35902,  8076], False),
    ("0.7400", [692094,  98761, -65846, -37758,  9488], True),
    ("0.7600", [719080, 107787, -69517, -39655, 11078], False),
    ("0.7800", [746877, 117329, -73289, -41602, 12857], False),
    ("0.7900", [761084, 122299, -75210, -42593, 13821], False),
    ("0.8000", [775503, 127400, -77163, -43602, 14840], False),
    ("0.8100", [790129, 132638, -79142, -44622, 15913], False),
    ("0.8200", [804967, 138013, -81155, -45661, 17043], False),
    ("0.8300", [820028, 143523, -83211, -46721, 18236], False),
    ("0.8400", [835281, 149179, -85281, -47798, 19487], False),
    ("0.8425", [839136, 150619, -85812, -48072, 19810], False),
    ("0.8450", [842992, 152059, -86344, -48346, 20138], False),
    ("0.8475", [846873, 153512, -86871, -48621, 20471], False),
    ("0.8500", [850748, 154978, -87396, -48897, 20804], True),
    ("0.8525", [854653, 156455, -87929, -49177, 21143], False),
    ("0.8550", [858557, 157933, -88462, -49456, 21487], False),
    ("0.8600", [866425, 160923, -89567, -50019, 22190], False),
    ("0.8650", [874335, 163953, -90649, -50589, 22909], False),
    ("0.8700", [882296, 167021, -91756, -51166, 23646], False),
    ("0.8750", [890308, 170127, -92864, -51748, 24401], False),
    ("0.8800", [898376, 173273, -93998, -52337, 25175], False),
    ("0.8860", [908023, 177340, -94778, -52697, 26172], False),
]

# 30-piece contiguous rational-row cover of [51/125, 886227/10^6] = [0.408000, 0.886227]:
PINNED_30_PIECES = [
    ("B1",  408000, 445000, "0.6250"),
    ("B2",  445000, 485000, "0.6400"),
    ("B3",  485000, 528000, "0.6600"),
    ("P01", 528000, 565000, "0.6600"),
    ("P02", 565000, 600000, "0.7000"),
    ("P03", 600000, 625000, "0.7000"),
    ("P04", 625000, 649000, "0.7200"),
    ("P05", 649000, 670000, "0.7400"),
    ("P06", 670000, 690000, "0.7400"),
    ("P07", 690000, 710000, "0.7600"),
    ("P08", 710000, 730000, "0.7800"),
    ("P09", 730000, 750000, "0.7900"),
    ("P10", 750000, 770000, "0.8000"),
    ("P11", 770000, 790000, "0.8100"),
    ("P12", 790000, 814821, "0.8200"),
    ("P13", 814821, 824892, "0.8200"),
    ("P14", 824892, 834936, "0.8300"),
    ("P15", 834936, 841205, "0.8400"),
    ("P16", 841205, 843712, "0.8425"),
    ("P17", 843712, 846219, "0.8450"),
    ("P18", 846219, 848723, "0.8475"),
    ("P19", 848723, 851232, "0.8500"),
    ("P20", 851232, 853737, "0.8525"),
    ("P21", 853737, 857495, "0.8550"),
    ("P22", 857495, 862498, "0.8600"),
    ("P23", 862498, 867501, "0.8650"),
    ("P24", 867501, 872505, "0.8700"),
    ("P25", 872505, 877504, "0.8750"),
    ("P26", 877504, 882990, "0.8800"),
    ("P27", 882990, 886227, "0.8860"),
]

# 7 canonical degree-5 witness games from SR57 / D5GATE (name, eps1, eta, tau_target, t_sym_old_6, t_sym_new_6):
PINNED_7_GAMES = [
    ("gC",  F(39, 50),      F(779, 10000),  F(500, 701),   830086, 840935),
    ("g80", F(4, 5),        F(341, 2500),   F(1000, 1403), 816939, 837427),
    ("g81", F(81, 100),     F(819, 5000),   F(1000, 1403), 810241, 835780),
    ("g82", F(41, 50),      F(97, 500),     F(1000, 1403), 802259, 833831),
    ("g83", F(83, 100),     F(2241, 10000), F(1000, 1403), 793596, 831732),
    ("g84", F(21, 25),      F(319, 1250),   F(1000, 1403), 783796, 829378),
    ("gA",  F(8493, 10000), F(2827, 10000), F(1000, 1403), 774307, 827121),
]


# ============================================================================
# 4. Gate 0: AST Hygiene, C++17 Zero-libm Static Audit, GL2 Sim, & Live Bindings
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
    for req_tok in ("#include <cfenv>", "FE_UPWARD", "std::fesetround", "std::fegetround", "keep_fp", "check_gl2_nodes"):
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


def simulate_check_gl2_nodes_pure_fraction() -> None:
    """Pure-Fraction IEEE-754 binary64 simulation verifying Sterbenz exactness and
    the C++ check_gl2_nodes guard."""
    def check_gl2_sim(a: F, b: F, q0: tuple[F, F], q1: tuple[F, F]) -> bool:
        return a >= 0 and b > a and q0[0] >= a and q0[1] <= b and q1[0] >= a and q1[1] <= b

    inv_rt3_lo, inv_rt3_hi = sqrt_frac_iv(F(1, 3), 53)
    for a, b in ((F(0), F(1, 64)), (F(3, 16), F(4, 16)), (F(7), F(15, 2))):
        # For dyadic a, b >= 0 with b = a + 2^{-m}, b - a and 0.5*(a + b) are exact binary64 dyadics!
        m = (a + b) / 2
        h = (b - a) / 2
        q0 = (m - h * inv_rt3_hi, m - h * inv_rt3_lo)
        q1 = (m + h * inv_rt3_lo, m + h * inv_rt3_hi)
        check(check_gl2_sim(a, b, q0, q1), f"valid GL2 panel [{a}, {b}] rejected")
    # Negative controls: collapsed or out-of-panel node MUST be rejected:
    check(not check_gl2_sim(F(1), F(1), (F(1), F(1)), (F(1), F(1))), "collapsed GL2 panel not rejected")
    check(not check_gl2_sim(F(1), F(2), (F(99, 100), F(101, 100)), (F(3, 2), F(3, 2))), "left-breach GL2 node not rejected")


def audit_package_file_sizes() -> None:
    for d in (HERE, SOURCE_DIR):
        if not d.exists():
            continue
        for p in sorted(d.iterdir()):
            if p.is_file():
                sz = p.stat().st_size
                check(sz < MAX_FILE_BYTES, f"file {p.name} size {sz} >= {MAX_FILE_BYTES} bytes")


def verify_repo_bindings() -> tuple[dict[str, dict], dict[str, dict]]:
    """Verify live Lean theorem declarations and load landed G80LC / H8GEN receipts."""
    jc_mom = (REPO_ROOT / "janson-chaos" / "Chaos" / "Moments.lean").read_text(encoding="utf-8")
    check("theorem real_squared_excess " in jc_mom, "janson-chaos/Chaos/Moments.lean missing real_squared_excess")
    check("theorem real_squared_excess_strict " in jc_mom, "janson-chaos/Chaos/Moments.lean missing real_squared_excess_strict")

    jc_main = (REPO_ROOT / "janson-chaos" / "Chaos" / "MainResult.lean").read_text(encoding="utf-8")
    check("theorem complexWick_l1_le " in jc_main, "janson-chaos/Chaos/MainResult.lean missing complexWick_l1_le")

    jc_ax = (REPO_ROOT / "janson-chaos" / "Axioms.lean").read_text(encoding="utf-8")
    for sym in ("Chaos.real_squared_excess", "Chaos.real_squared_excess_strict", "Chaos.pair_l1_le", "Chaos.complexWick_l1_le"):
        check(f"#print axioms {sym}" in jc_ax, f"janson-chaos/Axioms.lean missing {sym}")

    moment_src = (REPO_ROOT / "Grothe" / "Lower" / "Moment.lean").read_text(encoding="utf-8")
    check(
        re.search(r"def\s+C6\s*:\s*ℚ\s*:=\s*4045313\s*/\s*100000\b", moment_src) is not None
        and "6 + 9 * x ^ 2 + C6 * x ^ 3" in moment_src,
        "Grothe/Lower/Moment.lean C6 = 4045313/100000 binding failed",
    )

    fluct_src = (REPO_ROOT / "Grothe" / "LowerAnalytic" / "Fluctuation.lean").read_text(encoding="utf-8")
    check("fluctuation_identity" in fluct_src and "fluctuation_bound" in fluct_src, "Fluctuation.lean binding failed")

    wcap_src = (REPO_ROOT / "Grothe" / "LowerAnalytic" / "WitnessCap.lean").read_text(encoding="utf-8")
    check("theorem integral_norm_H21_le_sqrt_pi_div_two" in wcap_src, "WitnessCap.lean binding failed")

    bcr_src = (REPO_ROOT / "Grothe" / "LowerAnalytic" / "BufferedCubicRadius.lean").read_text(encoding="utf-8")
    check("theorem pres_sq_add_tOf_sq_le_pi_div_four" in bcr_src, "BufferedCubicRadius.lean binding failed")

    g80lc_path = REPO_ROOT / "research" / "higher-degree" / "code" / "degree5-g80-law-caps-gemini-41f5" / "certificate.json"
    g80lc_data = load_json_strict(g80lc_path)
    g80lc_rows = {r["tag"]: r for r in g80lc_data["rows"]}
    check(len(g80lc_rows) == 25, "expected 25 G80LC rows")

    h8gen_path = REPO_ROOT / "research" / "higher-degree" / "code" / "h8-general-g80-gemini-41f5" / "result.json"
    h8gen_data = json.loads(h8gen_path.read_text(encoding="utf-8"), parse_float=lambda _s: None)
    h8gen_rows = {r["tag"]: r for r in h8gen_data["rows"]}
    check(len(h8gen_rows) >= 14, "expected >= 14 H8GEN rows")
    return (g80lc_rows, h8gen_rows)


# ============================================================================
# 5. Gate 1: Theorem 1 — Circular Radial Squared-Excess `(Jc)` & 30-Piece Cover
# ============================================================================

def replay_jc_box_pure_fraction(
    ints: list[int],
    sb: dict,
    gc_lo_bank: list[F],
    c_bank: list[F],
    check_full_nodes: bool,
    shared_s_nodes: list[F] | None = None,
) -> F:
    """Zero-slack pure-Fraction replay of a 4-corner coordinatewise-convexity (Jc) binding cell
    (all 4 point-sigma corner majorants, SR = 30 tail derivatives, optional full node-panel
    continuum majorization across all 4 corners, and iterated quadratic-chord rectangle supremum)."""
    beta = F(ints[1], 10 ** 6)
    bA = F(ints[2], 10 ** 6)
    bB = F(ints[3], 10 ** 6)
    kap_exact = F(1) / EPS1 - (bA * bA + bB * bB) / ETA
    two_b2_eps1 = (2 * beta * beta) / EPS1

    nu0 = dyadic_to_frac(sb["nu0_dy"])
    nu1 = dyadic_to_frac(sb["nu1_dy"])
    sa = dyadic_to_frac(sb["sa_dy"])
    sb_hi = dyadic_to_frac(sb["sb_dy"])
    xa = dyadic_to_frac(sb["xa_dy"])
    xb = dyadic_to_frac(sb["xb_dy"])
    SR = dyadic_to_frac(sb["SR_dy"])
    Ls_hi = dyadic_to_frac(sb["Ls_hi_dy"])
    ub_C = dyadic_to_frac(sb["ub_C_dy"])
    check(0 <= sa <= sb_hi and 0 <= xa <= xb and nu0 <= nu1 and SR == 30, "sample_jc_box domain")

    # Verify Ls_hi >= |1 + bA| + |bA| + |bB|/sqrt(2):
    rt2_lo, _ = sqrt_frac_iv(F(2), 128)
    Ls_true_lo = abs(F(1) + bA) + abs(bA) + abs(bB) / rt2_lo
    check(Ls_hi >= Ls_true_lo - F(1, 10 ** 14), "sample_jc_box Ls_hi under-approximates row Lipschitz slope")

    corners_spec = (
        ("jm0", sa, 0),
        ("jm0_b", sb_hi, 0),
        ("jm1", sa, 1),
        ("jm1_b", sb_hi, 1),
    )
    maj_list = []
    for prefix, sig_corner, slice_idx in corners_spec:
        sig_a_jm = dyadic_to_frac(sb[f"{prefix}_sig_a_dy"])
        a0_eff_dy = dyadic_to_frac(sb[f"{prefix}_a0_eff_dy"])
        p_obj = sb[f"{prefix}_poly"]
        a0 = dyadic_to_frac(p_obj["a0"])
        a1 = dyadic_to_frac(p_obj["a1"])
        a2 = dyadic_to_frac(p_obj["a2"])
        a4 = dyadic_to_frac(p_obj["a4"])
        a6 = dyadic_to_frac(p_obj["a6"])
        mu = [dyadic_to_frac(x) for x in sb[f"{prefix}_mu"]]
        check(len(mu) == 14 and a1 >= 0 and a6 >= 0, f"{prefix} sign/length check")
        check(all(m >= 0 for m in mu), f"{prefix} negative (Jc) multiplier")
        sum_mu = sum(mu, F(0))
        if sum_mu > 0:
            check(0 < sig_a_jm == sig_corner, f"{prefix} sig_a_jm must equal corner sigma {sig_corner}")
            a2_tail = a2 - sum_mu / (sig_a_jm * sig_a_jm)
        else:
            a2_tail = a2

        # Exact a0_eff lower check: a0 - sum_m mu_m * g_{c_m} <= a0_eff_dy:
        gc_credit = sum((mu[m] * gc_lo_bank[m] for m in range(14)), F(0))
        check(a0 - gc_credit <= a0_eff_dy, f"{prefix} a0_eff_dy under-approximates a0 - sum mu*g_c")

        # Exact SR = 30 tail derivative positivity checks (with a2_tail!):
        SR2 = SR * SR
        check(a4 + 5 * SR2 * a6 >= 0, f"{prefix} tail d4 < 0")
        check(a4 + 15 * SR2 * a6 >= 0, f"{prefix} tail d3 < 0")
        check(a2_tail + 6 * SR2 * a4 + 15 * SR2 * SR2 * a6 >= 0, f"{prefix} tail d2 < 0")
        check(a1 + 2 * SR * a2_tail + 4 * SR * SR2 * a4 + 6 * SR * SR2 * SR2 * a6 >= Ls_hi, f"{prefix} tail slope < Ls_hi")
        maj_list.append((a0, a1, a2, a4, a6, sig_a_jm, mu, a0_eff_dy, sig_corner, slice_idx))

    if check_full_nodes:
        s_nodes = [dyadic_to_frac(x) for x in sb["s_nodes_dy"]] if "s_nodes_dy" in sb else (shared_s_nodes or [])
        caps_pair = [
            [dyadic_to_frac(x) for x in sb["caps0_hi_dy"]],
            [dyadic_to_frac(x) for x in sb["caps1_hi_dy"]],
        ]
        M = len(s_nodes)
        check(M > 500 and s_nodes[0] == 0 and s_nodes[-1] == SR, "exported s_nodes_dy structure")
        for idx_m, (a0, a1, a2, a4, a6, sig_a_jm, mu, _a0_eff, _sig_c, slice_idx) in enumerate(maj_list):
            caps_hi = caps_pair[slice_idx]
            check(len(caps_hi) == M, "caps_hi length mismatch")
            active = [(m, mu[m], c_bank[m]) for m in range(14) if mu[m] > 0]
            inv_sa2 = (F(1) / (sig_a_jm * sig_a_jm)) if active else F(0)
            q_lo = []
            p2_at = []
            for i in range(M):
                si = s_nodes[i]
                s2 = si * si
                s4 = s2 * s2
                pv = a0 + a1 * si + a2 * s2 + a4 * s4 + a6 * s2 * s4
                if active and si > 0:
                    u_arg = s2 * inv_sa2
                    for _m, mu_v, c_v in active:
                        if u_arg > c_v:
                            _, phi_hi = eval_phi_c_frac_iv(u_arg, c_v)
                            pv -= mu_v * phi_hi
                q_lo.append(pv)
                p2_at.append(2 * a2 + 12 * a4 * s2 + 30 * a6 * s4)
            for i in range(M - 1):
                ds = s_nodes[i + 1] - s_nodes[i]
                check(ds > 0, "non-increasing s_nodes")
                m_pos = max(F(0), p2_at[i], p2_at[i + 1])
                curv = (ds * ds * m_pos) / 8
                check(q_lo[i] + F(1, 1 << 46) >= caps_hi[i] + curv, f"panel {i} left majorization failed on corner {idx_m}")
                check(q_lo[i + 1] + F(1, 1 << 46) >= caps_hi[i + 1] + curv, f"panel {i} right majorization failed on corner {idx_m}")

    # Exact 4-corner coordinatewise-convexity rectangle supremum in pure Fraction:
    K_sig = kap_exact * ((sb_hi - sa) ** 2)
    K_nu = ((nu1 - nu0) ** 2) / ETA
    pens = [(nu0 * nu0) / ETA, (nu1 * nu1) / ETA]

    def max_quad_frac(u0: F, u1: F, K_val: F) -> F:
        if K_val == 0:
            return max(u0, u1)
        check(K_val > 0, "max_quad_frac requires K >= 0")
        diff = u1 - u0
        if diff <= -K_val:
            return u0
        if diff >= K_val:
            return u1
        return max(u0, u1, (u0 + u1) / 2 + K_val / 4 + (diff * diff) / (4 * K_val))

    def eval_corner_net(jm_tuple: tuple) -> F:
        _a0, a1, a2, a4, a6, _sig_a_jm, _mu, a0_eff, sg, sl_i = jm_tuple
        sg2 = sg * sg
        sg4 = sg2 * sg2
        sg6 = sg4 * sg2
        base = a0_eff - pens[sl_i] + a1 * RHO_STAR_RAT * sg + (a2 - kap_exact) * sg2
        best_x = None
        for xe in (xa, xb):
            x2 = xe * xe
            m2 = 2 + x2
            m3 = 6 + 9 * x2 + C6_LEAN * x2 * xe
            val = base + a4 * m2 * sg4 + a6 * m3 * sg6
            if best_x is None or val > best_x:
                best_x = val
        check(best_x is not None, "eval_corner_net empty")
        return best_x if best_x is not None else F(0)

    u0a = eval_corner_net(maj_list[0])
    u0b = eval_corner_net(maj_list[1])
    u1a = eval_corner_net(maj_list[2])
    u1b = eval_corner_net(maj_list[3])
    v0 = max_quad_frac(u0a, u0b, K_sig)
    v1 = max_quad_frac(u1a, u1b, K_sig)
    worst_g = max_quad_frac(v0, v1, K_nu)

    box_C_frac = two_b2_eps1 + worst_g
    check(box_C_frac <= ub_C + F(1, 1 << 47), f"pure-Fraction box replay {box_C_frac} exceeds ub_C {ub_C}")
    return box_C_frac


def verify_theorem1(res: dict, g80lc_rows: dict[str, dict]) -> dict:
    pi_lo, pi_hi = machin_pi_iv()
    rt_pi_lo, rt_pi_hi = sqrt_pi_iv()
    pi_cpp_lo, pi_cpp_hi = iv_from_json(res["pi_iv"])
    check(pi_cpp_lo <= pi_hi and pi_lo <= pi_cpp_hi, "C++ pi_iv disagrees with Machin pi")
    check(pi_cpp_hi - pi_cpp_lo < F(1, 10 ** 14), "C++ pi_iv too wide")
    check(
        res["rho_star_rat_num"] == 88622692545276 and res["rho_star_rat_den"] == 10 ** 14,
        "rho_star_rat mismatch",
    )
    check(RHO_STAR_RAT > rt_pi_hi / 2, "rho_star_rat must strictly upper-bound sqrt(pi)/2")

    # 1. Verify all 14 (Jc) circular radial cuts and g_{c_m}:
    jc_cuts = res["jc_cuts"]
    check(len(jc_cuts) == 14, "expected 14 jc_cuts")
    gc_lo_bank: list[F] = []
    c_bank: list[F] = []
    for m, p16 in enumerate(PINNED_JC_P16):
        entry = jc_cuts[m]
        check(
            entry["r_num"] == p16 and entry["r_den"] == 16
            and entry["c_num"] == p16 * p16 and entry["c_den"] == 256,
            f"jc_cuts[{m}] rational threshold mismatch",
        )
        r_f = F(p16, 16)
        c_f = F(p16 * p16, 256)
        gf_lo, gf_hi = eval_gc_frac_iv(r_f)
        gc_cpp_lo, gc_cpp_hi = iv_from_json(entry["gc_iv"])
        check(gc_cpp_lo <= gf_hi and gf_lo <= gc_cpp_hi, f"gc_iv[{m}] disagrees with pure-Fraction erfc formula")
        check(gc_cpp_hi - gc_cpp_lo < F(1, 10 ** 12), f"gc_iv[{m}] width >= 1e-12")
        # Soundness direction for dual subtraction -mu_m * g_{c_m}: C++ uses gc_cpp_lo <= true g_{c_m} <= gf_hi:
        check(gc_cpp_lo <= gf_hi, f"gc_cpp_lo[{m}] unsoundly exceeds true g_c")
        if m > 0:
            check(gc_cpp_hi < dyadic_to_frac(jc_cuts[m - 1]["gc_iv"]["lo_dy"]), "gc_ivs not strictly decreasing")
        gc_lo_bank.append(gf_lo)
        c_bank.append(c_f)

    # 2. Pure-Fraction verification of the exact L^1(dc) conservation law & 4-atom witness exclusion:
    # Symbolic check: int_0^{a^2/2} (a^2 - 2 a sqrt(2c) + 2c) dc = a^4*(1/2 - 2/3 + 1/4) = a^4 / 12,
    # and (1/(2 pi)) int_0^{2 pi} (2 cos^2 theta)^2 dtheta = 4 * (3/8) = 3/2 => (1/12)*(3/2) = 1/8!
    check(F(1, 2) - F(2, 3) + F(1, 4) == F(1, 12) and F(1, 12) * F(3, 2) == F(1, 8), "L^1(dc) 1/8 constant")
    # Explicit 4-atom rational law in L(sqrt(pi)/2):
    r4 = [F(1, 4), F(1), F(7, 4), F(11, 4)]
    p4 = [F(1129, 3375), F(135523, 259875), F(125, 891), F(262, 70875)]
    u4 = [r * r for r in r4]
    check(sum(p4) == 1, "4-atom probabilities sum to 1")
    check(sum(p * u for p, u in zip(p4, u4)) == 1, "4-atom E[U] == 1")
    check(sum(p * u * u for p, u in zip(p4, u4)) == F(41, 20), "4-atom E[U^2] == 41/20 (chi = 1/20)")
    check(sum(p * (u ** 3) for p, u in zip(p4, u4)) == F(123, 20), "4-atom E[U^3] == 123/20 <= 6 + 9*chi + C6*chi^(3/2)")
    check(sum(p * r for p, r in zip(p4, r4)) < rt_pi_lo / 2, "4-atom E[sqrt(U)] < sqrt(pi)/2")
    # Yet at cut c = 9/4 (m = 8, r = 3/2 = 24/16): (Jc) requires E[Phi_{9/4}(U)] >= g_{9/4}, whereas the 4-atom witness breaches it by > +1,022 ppm!
    e_phi94_hi = F(0)
    for p, u in zip(p4, u4):
        _, ph_hi = eval_phi_c_frac_iv(u, F(9, 4))
        e_phi94_hi += p * ph_hi
    g94_lo, _ = eval_gc_frac_iv(F(3, 2))
    jc_4atom_violation = g94_lo - e_phi94_hi
    check(jc_4atom_violation > F(1, 1000), "(Jc) c=9/4 must strictly exclude the (L1)-(L4)-feasible 4-atom witness")

    # Also verify the 3-atom high-tail rational witness r in {0, 17/16, 39/8} (breaching plain (L1)-(L4) on B1 & B2):
    r3 = [F(0), F(17, 16), F(39, 8)]
    p3 = [F(26267, 146523), F(1369088, 1674755), F(9536, 2938065)]
    u3 = [r * r for r in r3]
    check(sum(p3) == 1 and all(p > 0 for p in p3), "3-atom probabilities invalid")
    check(sum(p * u for p, u in zip(p3, u3)) == 1, "3-atom E[U] == 1")
    check(sum(p * u * u for p, u in zip(p3, u3)) == F(23, 8), "3-atom E[U^2] == 23/8 in [2, 44]")
    m3_3 = sum(p * (u ** 3) for p, u in zip(p3, u3))
    check((m3_3 - (9 * F(23, 8) - 12)) ** 2 <= (C6_LEAN ** 2) * (F(7, 8) ** 3), "3-atom E[U^3] Moment.lean bound")
    check(sum(p * r for p, r in zip(p3, r3)) == F(1132648, 1280695) < rt_pi_lo / 2, "3-atom E[sqrt(U)] < sqrt(pi)/2")
    e_phi916_hi = F(0)
    for p, u in zip(p3, u3):
        _, ph_hi = eval_phi_c_frac_iv(u, F(9, 16))
        e_phi916_hi += p * ph_hi
    g916_lo, _ = eval_gc_frac_iv(F(3, 4))
    check(g916_lo - e_phi916_hi > F(38, 1000), "(Jc) c=9/16 must strictly exclude the 3-atom B1/B2 breach witness")

    # 3. Audit all 27 continuum law rows + pure-Fraction box & node replays:
    shared_s_nodes = [dyadic_to_frac(x) for x in res["law_s_nodes_dy"]]
    check(len(shared_s_nodes) > 500 and shared_s_nodes[0] == 0, "law_s_nodes_dy header check")
    law_rows = res["theorem1_law_rows"]
    check(len(law_rows) == 27, "expected 27 theorem1_law_rows")
    row_by_tag: dict[str, dict] = {}
    max_gauss_gap = F(0)
    for idx, (tag, ints_pin, exp_full) in enumerate(PINNED_LAW_27):
        r = law_rows[idx]
        check(r["tag"] == tag and r["ints"] == ints_pin, f"law row {idx} spec mismatch")
        cg_lo, cg_hi = iv_from_json(r["C_gauss_iv"])
        c_plain_lb = dyadic_to_frac(r["C_plain_lb_dy"])
        c_plain = dyadic_to_frac(r["C_plain_star_dy"])
        c_jc = dyadic_to_frac(r["C_jc_star_dy"])
        check(c_plain_lb <= c_plain + F(1, 10 ** 12), f"C_plain_lb > C_plain_star on {tag}")
        check(cg_lo <= c_jc + F(1, 10 ** 12), f"C_jc < C_gauss_lo on {tag}")
        gap_gauss = c_jc - cg_lo
        check(gap_gauss <= F(65, 10 ** 6), f"C_jc - C_gauss_lo > 65 ppm on {tag}: {fmt_ppm(gap_gauss)} ppm")
        if gap_gauss > max_gauss_gap:
            max_gauss_gap = gap_gauss
        check(c_jc <= c_plain + F(1, 10 ** 12), f"C_jc > C_plain on {tag}")

        # Cross-check live G80LC receipt on 0.6600..0.8860:
        c_g80lc_plain = None
        c_g80lc_stein = None
        if tag in g80lc_rows:
            gr = g80lc_rows[tag]
            check(gr["ints"] == ints_pin, f"G80LC ints mismatch on {tag}")
            c_g80lc_plain = dyadic_to_frac(gr["C_cert_star_dy"])
            if gr.get("has_stein", False):
                c_g80lc_stein = dyadic_to_frac(gr["C_cert_stein_dy"])
                # Verify 1D (Jc) strictly beats G80LC 2D Stein on 0.6600..0.7400!
                check(c_jc < c_g80lc_stein - F(500, 10 ** 6), f"C_jc did not beat G80LC Stein by >500 ppm on {tag}")

        sb = r["sample_jc_box"]
        has_nodes = "caps0_hi_dy" in sb and "caps1_hi_dy" in sb
        check(has_nodes == exp_full, f"export_full_nodes mismatch on {tag}")
        ub_C = dyadic_to_frac(sb["ub_C_dy"])
        check(ub_C <= c_jc, f"sample_jc_box ub_C > C_jc_star on {tag}")
        replay_jc_box_pure_fraction(ints_pin, sb, gc_lo_bank, c_bank, exp_full, shared_s_nodes)

        row_by_tag[tag] = {
            "tag": tag,
            "ints": ints_pin,
            "cg_lo": cg_lo,
            "cg_hi": cg_hi,
            "c_plain_lb": c_plain_lb,
            "c_plain": c_plain,
            "c_jc": c_jc,
            "c_g80lc_plain": c_g80lc_plain,
            "c_g80lc_stein": c_g80lc_stein,
            "n_jc_boxes": r["n_jc_boxes"],
        }

    # 4. Verify 30-piece contiguous rational-row cover of [51/125, 886227/10^6]:
    check(F(PINNED_30_PIECES[0][1], 10 ** 6) == F(51, 125), "30-piece cover must start at MIDTH2 51/125 = 0.408")
    check(F(PINNED_30_PIECES[-1][2], 10 ** 6) == F(886227, 10 ** 6) > rt_pi_hi / 2, "30-piece cover must exceed sqrt(pi)/2")
    piece_rows = []
    min_room_30 = F(10 ** 9)
    for k, (pid, ta6, tb6, rtag) in enumerate(PINNED_30_PIECES):
        if k > 0:
            check(ta6 == PINNED_30_PIECES[k - 1][2], f"non-contiguous piece {pid}")
        check(ta6 < tb6, f"empty piece {pid}")
        ta = F(ta6, 10 ** 6)
        tb = F(tb6, 10 ** 6)
        ro = row_by_tag[rtag]
        ell = F(ro["ints"][0], 10 ** 6)
        # Convex quadratic t^2 - 2 ell t + C achieves maximum over [ta, tb] at an endpoint:
        q_base = max(ta * ta - 2 * ell * ta, tb * tb - 2 * ell * tb)
        room_plain_hi = TAU - (q_base + ro["c_plain_lb"])
        room_plain = TAU - (q_base + ro["c_plain"])
        c_prev_best = ro["c_g80lc_stein"] if ro["c_g80lc_stein"] is not None else (
            ro["c_g80lc_plain"] if ro["c_g80lc_plain"] is not None else ro["c_plain"]
        )
        room_prev = TAU - (q_base + c_prev_best)
        room_jc = TAU - (q_base + ro["c_jc"])
        if pid in ("B1", "B2"):
            check(room_plain_hi < 0, f"{pid} expected primal (L1)-(L4) breach (< 0), got {room_plain_hi}")
            check(room_jc > F(2450, 10 ** 6), f"{pid} expected (Jc) rescue > +2450 ppm")
        if k < 11:
            check(room_jc > F(2100, 10 ** 6), f"low-t piece {pid} (Jc) room <= 2100 ppm: {room_jc}")
        check(room_jc > F(42, 10 ** 6), f"30-piece (Jc) cover room <= 42 ppm on {pid}: {room_jc}")
        if room_jc < min_room_30:
            min_room_30 = room_jc
        piece_rows.append({
            "pid": pid, "ta": ta, "tb": tb, "rtag": rtag,
            "room_plain": room_plain, "room_prev": room_prev, "room_jc": room_jc,
        })

    return {
        "row_by_tag": row_by_tag,
        "piece_rows": piece_rows,
        "max_gauss_gap": max_gauss_gap,
        "min_room_30": min_room_30,
        "jc_4atom_violation": jc_4atom_violation,
        "gc_lo_bank": gc_lo_bank,
        "c_bank": c_bank,
    }


# ============================================================================
# 6. Gate 2: Theorem 2 — Analytical k = 5 complexWick Energy & Rice Caps
# ============================================================================

def verify_theorem2() -> list[dict]:
    """Pure-Fraction verification of Theorem 2 quintic energy/Rice caps and cutoffs across 7 canonical games."""
    pi_lo, pi_hi = machin_pi_iv()
    out = []
    for name, eps1, eta, tau_g, t_old6, t_new6 in PINNED_7_GAMES:
        check(F(0) < eta < F(1) and eps1 > F(0), f"{name} invalid game signs")
        # 1. Uniform payoff reduction from replacing Parseval ||P_{3,2}^rem h||_2^2 <= 1 - t^2
        #    by Theorem 2(2) Rice cap ||P_{3,2}^rem h||_2^2 <= pi/4 - t^2:
        sym_t0_hi = (eta * pi_hi) / 4
        gain_t0_lo = eta * (F(1) - pi_hi / 4)
        check(gain_t0_lo > F(16000, 10 ** 6), f"{name} t=0 quintic gain too small")

        # 2. Zero-cubic-k (P_{2,1} k = 0, e.g. symmetric f = g) purely-remote quintic payoff at amplitude t:
        #    V_5(f, g) = ||P_{1,0} h||^2 - eps1 ||P_{2,1} h||^2 + eta ||P_{3,2} h||^2 - ||P_{1,0} k||^2 - eta ||P_{3,2} k||^2
        #             <= t^2 + eta * ||P_{3,2}^rem h||_2^2.
        #    Old Parseval envelope: Phi_old(t) = (1 - eta)*t^2 + eta
        #    New k = 5 Rice envelope: Phi_new(t) = (1 - eta)*t^2 + eta * (pi / 4)
        #    Both are strictly increasing on [0, sqrt(pi)/2] since 1 - eta > 0!
        def phi_old_val(t: F) -> F:
            return (F(1) - eta) * t * t + eta

        def phi_new_hi(t: F) -> F:
            check(t * t <= pi_lo / 4, f"{name} t^2 exceeds pi/4")
            return (F(1) - eta) * t * t + (eta * pi_hi) / 4

        def phi_new_lo(t: F) -> F:
            return (F(1) - eta) * t * t + (eta * pi_lo) / 4

        t_old = F(t_old6, 10 ** 6)
        t_new = F(t_new6, 10 ** 6)
        # Verify Phi(t_cut) <= tau_g on [0, t_cut] AND 1-ppm sharpness Phi(t_cut + 10^-6) > tau_g!
        check(phi_old_val(t_old) <= tau_g, f"{name} phi_old(t_old) > tau")
        check(phi_old_val(t_old + F(1, 10 ** 6)) > tau_g, f"{name} t_old not sharp to 1 ppm")
        check(phi_new_hi(t_new) <= tau_g, f"{name} phi_new_hi(t_new) > tau")
        check(phi_new_lo(t_new + F(1, 10 ** 6)) > tau_g, f"{name} t_new not sharp to 1 ppm")
        check(t_new - t_old > F(10800, 10 ** 6), f"{name} cutoff improvement too small")

        out.append({
            "name": name, "eps1": eps1, "eta": eta, "tau": tau_g,
            "sym_t0_hi": sym_t0_hi, "gain_t0_lo": gain_t0_lo,
            "t_old": t_old, "t_new": t_new, "shift": t_new - t_old,
        })
    return out


# ============================================================================
# 7. Gate 3: Theorem 3 — Ellipsoid, Mehler-Stein, P27 Full Cover, & C^3 Witnesses
# ============================================================================

def verify_symbolic_ellipsoid_and_bstar_duality() -> None:
    """Symbolic pure-Fraction proofs of:
      (i)  (2/3)||P_{2,2}(|q|^2)||_2^2 + (4/3)||P_{1,1}(|q|^2)||_2^2
         + (1/3)||P_{3,1}(q^2)||_2^2 + (2/3)||P_{2,0}(q^2)||_2^2 == chi * u^2
           on 3 independent cubics in H_{2,1}(C^2) (including R_mon with chi = 10, P_{3,1} = P_{2,0} = 0);
      (ii) O(2)-invariance and completion-of-squares duality
           sup_{||D||_B <= 1} Tr(H D) == sqrt((4||H||_F^2 - (Tr H)^2) / 8)."""

    # Represent polynomials in (y1, conj(y1), y2, conj(y2)) as dict[(a1, b1, a2, b2) -> (re, im) in Q^2]:
    PolyC = dict[tuple[int, int, int, int], tuple[F, F]]

    def c_add(x: tuple[F, F], y: tuple[F, F]) -> tuple[F, F]:
        return (x[0] + y[0], x[1] + y[1])

    def c_mul(x: tuple[F, F], y: tuple[F, F]) -> tuple[F, F]:
        return (x[0] * y[0] - x[1] * y[1], x[0] * y[1] + x[1] * y[0])

    def p_mul(p: PolyC, q: PolyC) -> PolyC:
        r: PolyC = {}
        for k1, v1 in p.items():
            for k2, v2 in q.items():
                key = (k1[0] + k2[0], k1[1] + k2[1], k1[2] + k2[2], k1[3] + k2[3])
                nv = c_add(r.get(key, (F(0), F(0))), c_mul(v1, v2))
                if nv != (F(0), F(0)):
                    r[key] = nv
                elif key in r:
                    del r[key]
        return r

    def p_conj(p: PolyC) -> PolyC:
        return {(k[1], k[0], k[3], k[2]): (v[0], -v[1]) for k, v in p.items()}

    def p_scale(p: PolyC, c: F) -> PolyC:
        return {k: (v[0] * c, v[1] * c) for k, v in p.items() if c != 0}

    def p_add(p: PolyC, q: PolyC) -> PolyC:
        r = dict(p)
        for k, v in q.items():
            nv = c_add(r.get(k, (F(0), F(0))), v)
            if nv != (F(0), F(0)):
                r[k] = nv
            elif k in r:
                del r[k]
        return r

    fact = [1, 1, 2, 6, 24, 120, 720]

    def g_expect(p: PolyC) -> tuple[F, F]:
        # Under standard complex Gaussian CN(0, I_2), E[y1^a1 conj(y1)^b1 y2^a2 conj(y2)^b2] = a1! a2! iff a1==b1 and a2==b2!
        re_s, im_s = F(0), F(0)
        for (a1, b1, a2, b2), (vr, vi) in p.items():
            if a1 == b1 and a2 == b2:
                w = F(fact[a1] * fact[a2])
                re_s += vr * w
                im_s += vi * w
        return (re_s, im_s)

    def l2_inner(p: PolyC, q: PolyC) -> tuple[F, F]:
        return g_expect(p_mul(p, p_conj(q)))

    def l2_norm_sq(p: PolyC) -> F:
        re_s, im_s = l2_inner(p, p)
        check(im_s == 0 and re_s >= 0, "L2 norm_sq real nonneg")
        return re_s

    # Orthonormal bases of H_{2,2}(C^2), H_{1,1}(C^2), H_{3,1}(C^2), H_{2,0}(C^2) (storing squared-norm-normalized rational polynomials + norm_sq):
    # Even cleaner: for orthogonal basis {b_i}, ||Proj_V(f)||_2^2 = sum_i |<f, b_i>|^2 / ||b_i||_2^2 (zero square roots needed!!):
    # 1. H_{1,1}(C^2) (dim = 4): |y1|^2 - 1, |y2|^2 - 1, y1 conj(y2), y2 conj(y1)
    h11_basis: list[PolyC] = [
        {(1, 1, 0, 0): (F(1), F(0)), (0, 0, 0, 0): (F(-1), F(0))},
        {(0, 0, 1, 1): (F(1), F(0)), (0, 0, 0, 0): (F(-1), F(0))},
        {(1, 0, 0, 1): (F(1), F(0))},
        {(0, 1, 1, 0): (F(1), F(0))},
    ]
    # 2. H_{2,2}(C^2) (dim = 9):
    #    (|y1|^4 - 4|y1|^2 + 2), (|y2|^4 - 4|y2|^2 + 2), (|y1|^2 - 1)(|y2|^2 - 1),
    #    (|y1|^2 - 2) y1 conj(y2), (|y1|^2 - 2) y2 conj(y1),
    #    (|y2|^2 - 2) y1 conj(y2), (|y2|^2 - 2) y2 conj(y1),
    #    y1^2 conj(y2)^2, y2^2 conj(y1)^2
    h22_basis: list[PolyC] = [
        {(2, 2, 0, 0): (F(1), F(0)), (1, 1, 0, 0): (F(-4), F(0)), (0, 0, 0, 0): (F(2), F(0))},
        {(0, 0, 2, 2): (F(1), F(0)), (0, 0, 1, 1): (F(-4), F(0)), (0, 0, 0, 0): (F(2), F(0))},
        p_mul(h11_basis[0], h11_basis[1]),
        {(2, 1, 0, 1): (F(1), F(0)), (1, 0, 0, 1): (F(-2), F(0))},
        {(1, 2, 1, 0): (F(1), F(0)), (0, 1, 1, 0): (F(-2), F(0))},
        {(1, 0, 1, 2): (F(1), F(0)), (1, 0, 0, 1): (F(-2), F(0))},
        {(0, 1, 2, 1): (F(1), F(0)), (0, 1, 1, 0): (F(-2), F(0))},
        {(2, 0, 0, 2): (F(1), F(0))},
        {(0, 2, 2, 0): (F(1), F(0))},
    ]
    # 3. H_{2,0}(C^2) (dim = 3): y1^2, y1 y2, y2^2
    h20_basis: list[PolyC] = [
        {(2, 0, 0, 0): (F(1), F(0))},
        {(1, 0, 1, 0): (F(1), F(0))},
        {(0, 0, 2, 0): (F(1), F(0))},
    ]
    # 4. H_{3,1}(C^2) (dim = 8):
    #    (|y1|^2 - 3) y1^2, (|y2|^2 - 3) y2^2,
    #    (|y1|^2 - 2) y1 y2, (|y2|^2 - 2) y1 y2,
    #    (|y2|^2 - 1) y1^2, (|y1|^2 - 1) y2^2,
    #    y1^3 conj(y2), y2^3 conj(y1)
    h31_basis: list[PolyC] = [
        {(3, 1, 0, 0): (F(1), F(0)), (2, 0, 0, 0): (F(-3), F(0))},
        {(0, 0, 3, 1): (F(1), F(0)), (0, 0, 2, 0): (F(-3), F(0))},
        {(2, 1, 1, 0): (F(1), F(0)), (1, 0, 1, 0): (F(-2), F(0))},
        {(1, 0, 2, 1): (F(1), F(0)), (1, 0, 1, 0): (F(-2), F(0))},
        {(2, 0, 1, 1): (F(1), F(0)), (2, 0, 0, 0): (F(-1), F(0))},
        {(1, 1, 2, 0): (F(1), F(0)), (0, 0, 2, 0): (F(-1), F(0))},
        {(3, 0, 0, 1): (F(1), F(0))},
        {(0, 1, 3, 0): (F(1), F(0))},
    ]

    for name_b, bas in (("H11", h11_basis), ("H22", h22_basis), ("H20", h20_basis), ("H31", h31_basis)):
        for i in range(len(bas)):
            check(g_expect(bas[i]) == (F(0), F(0)) and l2_norm_sq(bas[i]) > 0, f"{name_b}[{i}] mean/norm")
            for j in range(i + 1, len(bas)):
                check(l2_inner(bas[i], bas[j]) == (F(0), F(0)), f"{name_b}[{i},{j}] not orthogonal")

    def proj_norm_sq(f: PolyC, bas: list[PolyC]) -> F:
        tot = F(0)
        for b in bas:
            ip_r, ip_i = l2_inner(f, b)
            tot += (ip_r * ip_r + ip_i * ip_i) / l2_norm_sq(b)
        return tot

    # Unnormalized rational test cubics (avoiding 1/sqrt(2); u = E[|q|^2] is exact rational!):
    # q_A = (|y1|^2 - 2) y1 (u = 2, chi = 42)
    q_A: PolyC = {(2, 1, 0, 0): (F(1), F(0)), (1, 0, 0, 0): (F(-2), F(0))}
    # q_B = y1^2 conj(y2) (= sqrt(2) * R_mon, u = 2, chi = 10, P_{3,1}(q_B^2) == P_{2,0}(q_B^2) == 0!)
    q_B: PolyC = {(2, 0, 0, 1): (F(1), F(0))}
    # q_C = 3 q_A + (4 + 2i) q_B (asymmetric 2-mode cubic with complex phase!)
    q_C: PolyC = p_add(p_scale(q_A, F(3)), p_mul(q_B, {(0, 0, 0, 0): (F(4), F(2))}))

    for label, q_poly, exp_chi in (("q_A(1-mode)", q_A, F(42)), ("q_B(R_mon)", q_B, F(10)), ("q_C(mixed)", q_C, None)):
        u_val = l2_norm_sq(q_poly)
        check(u_val > 0, f"{label} u > 0")
        abs_q2 = p_mul(q_poly, p_conj(q_poly))
        q_sq = p_mul(q_poly, q_poly)
        e_u2, e_u2_im = g_expect(p_mul(abs_q2, abs_q2))
        check(e_u2_im == 0, f"{label} E[|q|^4] real")
        chi_u2 = e_u2 - 2 * u_val * u_val
        if exp_chi is not None:
            check(chi_u2 == exp_chi * u_val * u_val, f"{label} chi mismatch: got {chi_u2 / (u_val * u_val)}")
        n_22 = proj_norm_sq(abs_q2, h22_basis)
        n_11 = proj_norm_sq(abs_q2, h11_basis)
        n_31 = proj_norm_sq(q_sq, h31_basis)
        n_20 = proj_norm_sq(q_sq, h20_basis)
        # Verify Wiener-Ito Bessel inequalities (with strict sixth-chaos remainder ||P_{3,3}(|q|^2)||_2^2 = e_u2 - (u^2 + n_11 + n_22) > 0):
        check(u_val * u_val + n_11 + n_22 < e_u2, f"{label} |q|^2 sixth-chaos Bessel check failed")
        check(n_20 + n_31 <= l2_norm_sq(q_sq), f"{label} q^2 Bessel inequality failed")
        lhs_ell = F(2, 3) * n_22 + F(4, 3) * n_11 + F(1, 3) * n_31 + F(2, 3) * n_20
        check(lhs_ell <= chi_u2, f"{label} 4-channel fourth-moment ellipsoid breached: {lhs_ell} > {chi_u2}")
        if label == "q_A(1-mode)":
            check(lhs_ell == chi_u2, "1-mode cubic must saturate the 4-channel ellipsoid with equality")
        if label == "q_B(R_mon)":
            check(n_31 == 0 and n_20 == 0, "R_mon = y1^2 conj(y2)/sqrt(2) must have identically zero H6 content P_{3,1}(q^2) = P_{2,0}(q^2) = 0")

    # (ii) Symbolic verification of O(2)-invariance and ||H||_{B^*}^2 = (4||H||_F^2 - (Tr H)^2) / 8:
    # Write D in Sym_2(R) in coordinates s = d11 + d22, a = d11 - d22, b = 2 d12:
    #   ||D||_B^2 = 2 s^2 + a^2 + b^2,   Tr(H D) = ((h11 + h22)/2) s + ((h11 - h22)/2) a + h12 b
    #   => sup_{2 s^2 + a^2 + b^2 <= 1} Tr(H D)^2 = (1/2)*((h11+h22)/2)^2 + ((h11-h22)/2)^2 + h12^2
    #                                            = (3 h11^2 - 2 h11 h22 + 3 h22^2 + 8 h12^2) / 8
    #                                            = (4*(h11^2 + h22^2 + 2 h12^2) - (h11 + h22)^2) / 8!
    for h11, h22, h12 in ((F(5, 3), F(-7, 4), F(11, 5)), (F(3), F(3), F(0)), (F(2), F(-2), F(4))):
        bstar_sq_1 = F(1, 2) * ((h11 + h22) / 2) ** 2 + ((h11 - h22) / 2) ** 2 + h12 * h12
        bstar_sq_2 = (3 * h11 * h11 - 2 * h11 * h22 + 3 * h22 * h22 + 8 * h12 * h12) / 8
        frob_sq = h11 * h11 + h22 * h22 + 2 * h12 * h12
        tr_h = h11 + h22
        bstar_sq_3 = (4 * frob_sq - tr_h * tr_h) / 8
        check(bstar_sq_1 == bstar_sq_2 == bstar_sq_3, "||H||_{B^*} completion-of-squares algebraic identity")
        # Rotate H by Pythagorean O(2) rotation R (cos = 3/5, sin = 4/5):
        c, s = F(3, 5), F(4, 5)
        r11 = c * c * h11 - 2 * c * s * h12 + s * s * h22
        r22 = s * s * h11 + 2 * c * s * h12 + c * c * h22
        r12 = c * s * (h11 - h22) + (c * c - s * s) * h12
        bstar_rot = (3 * r11 * r11 - 2 * r11 * r22 + 3 * r22 * r22 + 8 * r12 * r12) / 8
        check(bstar_rot == bstar_sq_2, "||H||_{B^*} O(2)-invariance failed")


def verify_2d_exact_partition(
    certs: list[dict],
    u_max: F,
    chi_max: F,
) -> None:
    """Event-grid exact 2D rectangle partition audit: proves [0, u_max] x [0, chi_max] is covered
    with ZERO overlaps and ZERO holes."""
    rects = []
    u_coords = {F(0), u_max}
    c_coords = {F(0), chi_max}
    area_sum = F(0)
    for idx, c in enumerate(certs):
        u0 = dyadic_to_frac(c["u_lo_dy"])
        u1 = dyadic_to_frac(c["u_hi_dy"])
        c0 = dyadic_to_frac(c["chi_lo_dy"])
        c1 = dyadic_to_frac(c["chi_hi_dy"])
        check(F(0) <= u0 < u1 <= u_max and F(0) <= c0 < c1 <= chi_max, f"P27 cert[{idx}] bounds out of domain")
        rects.append((u0, u1, c0, c1))
        u_coords.add(u0)
        u_coords.add(u1)
        c_coords.add(c0)
        c_coords.add(c1)
        area_sum += (u1 - u0) * (c1 - c0)
    check(area_sum == u_max * chi_max, f"P27 2D cover area sum {area_sum} != {u_max * chi_max}")
    us = sorted(u_coords)
    cs = sorted(c_coords)
    for i in range(len(us) - 1):
        ua, ub = us[i], us[i + 1]
        for j in range(len(cs) - 1):
            ca, cb = cs[j], cs[j + 1]
            hits = sum(
                1 for (ru0, ru1, rc0, rc1) in rects
                if ru0 <= ua and ub <= ru1 and rc0 <= ca and cb <= rc1
            )
            check(hits == 1, f"2D elementary slab [{ua},{ub}]x[{ca},{cb}] covered {hits} != 1 times")


def verify_theorem3(
    res: dict,
    g80lc_rows: dict[str, dict],
    h8gen_rows: dict[str, dict],
    gc_lo_bank: list[F],
    c_bank: list[F],
) -> dict:
    verify_symbolic_ellipsoid_and_bstar_duality()
    pi_lo, pi_hi = machin_pi_iv()
    rt_pi_lo, rt_pi_hi = sqrt_pi_iv()

    # 1. Audit all 14 closed rows 0.8300..0.8860 (C_quad, Gamma_MS, positive low-chi strips on P14..P27):
    ms_rows = res["theorem3_ms_rows"]
    check(len(ms_rows) == 14, "expected 14 theorem3_ms_rows")
    expected_tags = [t for (t, _i, _e) in PINNED_LAW_27[13:]]
    ms_by_tag: dict[str, dict] = {}
    for idx, tag in enumerate(expected_tags):
        mr = ms_rows[idx]
        check(mr["tag"] == tag, f"ms_rows[{idx}] tag mismatch")
        c_star = dyadic_to_frac(mr["C_star_g80lc_dy"])
        mu5_lo = dyadic_to_frac(mr["mu5_lo_h8gen_dy"])
        lrem_hi = dyadic_to_frac(mr["L_rem_sq_hi_h8gen_dy"])
        check(c_star == dyadic_to_frac(g80lc_rows[tag]["C_cert_star_dy"]), f"live G80LC C_star mismatch on {tag}")
        check(mu5_lo == dyadic_to_frac(h8gen_rows[tag]["all15_mu5_lo_dy"]), f"live H8GEN mu5_lo mismatch on {tag}")
        check(lrem_hi == dyadic_to_frac(h8gen_rows[tag]["L_rem_sq_hi_dy"]), f"live H8GEN L_rem_sq mismatch on {tag}")

        g2_ivs = [iv_from_json(x) for x in mr["g2_origin_iv"]]
        h_star = [dyadic_to_frac(x) for x in mr["H_hess_star_hi_dy"]]
        check(len(g2_ivs) == 5 and len(h_star) == 5, f"5-mode lengths on {tag}")
        g2_abs_hi = [max(-lo, hi) for (lo, hi) in g2_ivs]
        g2_abs_lo = [F(0) if (lo <= 0 <= hi) else min(abs(lo), abs(hi)) for (lo, hi) in g2_ivs]
        for m in range(5):
            check(h_star[m] >= 2 * g2_abs_lo[m], f"H_hess_star[{m}] < 2|g_{{m,2}}| at origin on {tag}")
        c_quad_lo_req = max(
            F(3, 2) * (g2_abs_lo[0] ** 2),
            F(3) * (g2_abs_lo[1] ** 2),
            F(3, 4) * (g2_abs_lo[2] ** 2),
            F(3, 2) * ((g2_abs_lo[3] ** 2) + (g2_abs_lo[4] ** 2)),
        )
        c_quad_hi = dyadic_to_frac(mr["C_quad_ell_hi_dy"])
        check(c_quad_hi >= c_quad_lo_req and F(4) < c_quad_hi < F(7), f"C_quad_ell_hi invalid on {tag}")

        gam_ms_exact = (
            F(3, 2) * (h_star[0] ** 2 + h_star[1] ** 2)
            + F(3, 8) * (h_star[2] ** 2 + h_star[3] ** 2 + h_star[4] ** 2)
        )
        gam_ms_hi = dyadic_to_frac(mr["Gamma_MS_hi_dy"])
        check(gam_ms_hi >= gam_ms_exact, f"Gamma_MS_hi under-approximates formula on {tag}")
        ms_by_tag[tag] = {
            "tag": tag, "c_star": c_star, "mu5_lo": mu5_lo, "lrem_hi": lrem_hi,
            "c_quad_hi": c_quad_hi, "gam_ms_hi": gam_ms_hi, "h_star": h_star,
            "g2_abs_hi": g2_abs_hi,
        }

    # Compute certified all-energy low-kurtosis closure strip chi_MS_lo > 0 and small-u cutoff boost across P14..P27:
    law_ints_map = {t: ints for (t, ints, _e) in PINNED_LAW_27}
    p14_27_strips = []
    for pid, ta6, tb6, rtag in PINNED_30_PIECES[16:]:
        ta, tb = F(ta6, 10 ** 6), F(tb6, 10 ** 6)
        ell = F(law_ints_map[rtag][0], 10 ** 6)
        mr = ms_by_tag[rtag]
        room_p = TAU - max(ta * ta - 2 * ell * ta + mr["c_star"], tb * tb - 2 * ell * tb + mr["c_star"])
        check(room_p > 0, f"{pid} positive G80LC room")
        ucap_hi = (EPS1 * EPS1) * (pi_hi / 4 - ta * ta)
        chi_ms_lo = (4 * mr["mu5_lo"] * room_p) / (mr["gam_ms_hi"] * ucap_hi * ucap_hi)
        check(chi_ms_lo > 0, f"{pid} chi_ms_lo must be strictly positive")
        # All-chi (chi <= 42) small-u cutoff comparison: H8GEN DF (44 * L_rem^2) vs MS (min(42*Gamma_MS, 44*L_rem^2)):
        u_df_sq = (4 * mr["mu5_lo"] * room_p) / (44 * mr["lrem_hi"])
        u_ms_sq = (4 * mr["mu5_lo"] * room_p) / min(42 * mr["gam_ms_hi"], 44 * mr["lrem_hi"])
        u_df_lo, _ = sqrt_frac_iv(u_df_sq, 96)
        u_ms_lo, _ = sqrt_frac_iv(u_ms_sq, 96)
        p14_27_strips.append({
            "pid": pid, "rtag": rtag, "room_p": room_p, "ucap_hi": ucap_hi,
            "chi_ms_lo": chi_ms_lo, "u_df_lo": u_df_lo, "u_ms_lo": u_ms_lo,
        })

    # 2. Verify all 25 Kummer Rice tangents in pure Fraction:
    kt_json = res["kummer_tangents_25"]
    check(len(kt_json) == 25, "expected 25 kummer_tangents_25")
    kummer_tangs: list[tuple[F, F, F]] = []
    for k, kt in enumerate(kt_json):
        xk = F(kt["x_num"], kt["x_den"])
        a_hi = dyadic_to_frac(kt["a_hi_dy"])
        b_hi = dyadic_to_frac(kt["b_hi_dy"])
        (rho_lo, _rho_hi), (rhop_lo, rhop_hi_chk) = eval_kummer_frac_iv(xk)
        a_true_lo = rho_lo - xk * rhop_hi_chk
        check(a_hi >= a_true_lo and b_hi >= rhop_lo, f"Kummer tangent {k} at x={xk} under-approximates concave envelope")
        kummer_tangs.append((xk, a_hi, b_hi))

    # 3. Verify Gap-Free 2D Continuum Full-Plane Cover of P27 ([0, u_cap_hi(a_27)] x [0, 42]):
    p27 = res["theorem3_p27_full_cover"]
    u_cap_27 = dyadic_to_frac(p27["u_cap_hi_dy"])
    room_27_lo = dyadic_to_frac(p27["room_27_lo_dy"])
    min_slack_27 = dyadic_to_frac(p27["min_slack_lo_dy"])
    check(p27["U0_tail"] == 512, "P27 U0_tail == 512")

    ta27, tb27 = F(882990, 10 ** 6), F(886227, 10 ** 6)
    ints27 = law_ints_map["0.8860"]
    ell27, beta27, bA27, bB27, nu5_27 = (F(v, 10 ** 6) for v in ints27)
    ms27 = ms_by_tag["0.8860"]
    check(u_cap_27 >= (EPS1 * EPS1) * (pi_hi / 4 - ta27 * ta27), "P27 u_cap_hi_dy too small")
    room_27_true = TAU - max(ta27 * ta27 - 2 * ell27 * ta27 + ms27["c_star"], tb27 * tb27 - 2 * ell27 * tb27 + ms27["c_star"])
    check(F(0) < room_27_lo <= room_27_true, "P27 room_27_lo_dy unsound")
    check(min_slack_27 > F(70, 10 ** 6), "P27 min_slack_lo <= 70 ppm")

    certs27 = p27["certs"]
    check(len(certs27) == 66, "expected 66 P27 cells (2 analytic + 64 JC_RICE_1D)")
    verify_2d_exact_partition(certs27, u_cap_27, F(42))

    # Reconstruct P27 s-grid [0, 2.0] (1,089 nodes) and 96 odd_slabs for 100% pure-Fraction panel replay:
    psi5_1089 = [dyadic_to_frac(x) for x in p27["psi5_nodes_1089_hi_dy"]]
    check(len(psi5_1089) == 1089, "expected 1089 P27 psi5 nodes on [0, 2.0]")
    s_nodes_1089 = (
        [F(k, 1024) for k in range(513)]
        + [F(k, 512) for k in range(257, 641)]
        + [F(k, 256) for k in range(321, 513)]
    )
    check(len(s_nodes_1089) == 1089 and s_nodes_1089[-1] == F(2), "s_nodes_1089 structure")
    odd_slabs_96 = [
        (dyadic_to_frac(o["s_lo_dy"]), dyadic_to_frac(o["s_hi_dy"]), dyadic_to_frac(o["sum_f2_hi_dy"]))
        for o in p27["odd_slabs_96"]
    ]
    check(len(odd_slabs_96) == 96 and odd_slabs_96[0][0] == 0 and odd_slabs_96[-1][1] > F(29, 20), "odd_slabs_96 cover")
    for k_os in range(95):
        check(odd_slabs_96[k_os][1] >= odd_slabs_96[k_os + 1][0], f"gap in odd_slabs_96 at {k_os}")

    def lookup_psi5_1089_hi(sb_hi_v: F) -> F:
        check(0 <= sb_hi_v <= F(2), "P27 s out of [0, 2]")
        if sb_hi_v <= F(1, 2):
            ku = min(511, int((sb_hi_v * 1024).numerator // (sb_hi_v * 1024).denominator))
        elif sb_hi_v <= F(5, 4):
            ku = 512 + min(383, int(((sb_hi_v - F(1, 2)) * 512).numerator // ((sb_hi_v - F(1, 2)) * 512).denominator))
        else:
            ku = 896 + min(191, int(((sb_hi_v - F(5, 4)) * 256).numerator // ((sb_hi_v - F(5, 4)) * 256).denominator))
        while ku + 1 < 1088 and s_nodes_1089[ku + 1] < sb_hi_v:
            ku += 1
        while ku > 0 and s_nodes_1089[ku] > sb_hi_v:
            ku -= 1
        check(s_nodes_1089[ku] <= sb_hi_v <= s_nodes_1089[ku + 1], "ku bracket")
        lam = (sb_hi_v - s_nodes_1089[ku]) / (s_nodes_1089[ku + 1] - s_nodes_1089[ku])
        u0 = psi5_1089[ku]
        u1 = max(u0, psi5_1089[ku + 1])
        return u0 + lam * (u1 - u0)

    def enclose_p27_f_frac_hi(sa_lo: F, sb_hi_v: F) -> F:
        # Convex non-decreasing secant upper bound on Psi_5(s; nu5_27) at sb_hi_v <= 2:
        check(0 <= sa_lo <= sb_hi_v <= F(2), "P27 s out of [0, 2]")
        psi_hi = lookup_psi5_1089_hi(sb_hi_v)
        mx_odd = F(0)
        hit = False
        for slo, shi, sf2 in odd_slabs_96:
            if shi >= sa_lo and slo <= sb_hi_v:
                if sf2 > mx_odd:
                    mx_odd = sf2
                hit = True
        check(hit, "odd_slabs_96 miss")
        return F(7, 20) * psi_hi + mx_odd / (4 * ms27["mu5_lo"])

    # Precompute 289 U-grid endpoints (288 panels on [0, 512]) and Phi_{c_m}(U_p) upper bounds ONCE:
    U_edges = (
        [F(k, 16) for k in range(65)]
        + [F(k, 4) for k in range(17, 65)]
        + [F(k) for k in range(17, 65)]
        + [F(2 * k) for k in range(33, 129)]
        + [F(8 * k) for k in range(33, 65)]
    )
    check(len(U_edges) == 289 and U_edges[0] == 0 and U_edges[-1] == 512, "P27 U_edges")
    sqrt_U_lo = [sqrt_frac_iv(u, 80)[0] for u in U_edges]
    phi_grid_hi = []
    for u in U_edges:
        row_ph = []
        for c_v in c_bank:
            _, ph_hi = eval_phi_c_frac_iv(u, c_v)
            row_ph.append(ph_hi)
        phi_grid_hi.append(row_ph)

    G_star_27 = ms27["c_star"] - (2 * beta27 * beta27) / EPS1
    kq_27 = F(5, 4) - (bA27 * bA27 + bB27 * bB27) / ETA
    rt2_lo_27, _ = sqrt_frac_iv(F(2), 128)
    Ls_27_hi = (F(1) + bA27) + (-bA27) + (-bB27) / rt2_lo_27
    U0 = F(512)
    _, kt_last_a, kt_last_b = kummer_tangs[-1]

    # Cache F_pan_hi and F_tail per unique (u_lo, u_hi) slab (16 unique u-slabs):
    u_slab_cache: dict[tuple[F, F], tuple[list[F], F, F]] = {}
    worst_slack_seen = F(10 ** 9)

    for idx_c, c in enumerate(certs27):
        kind = c["kind"]
        ua = dyadic_to_frac(c["u_lo_dy"])
        ub = dyadic_to_frac(c["u_hi_dy"])
        ca = dyadic_to_frac(c["chi_lo_dy"])
        cb = dyadic_to_frac(c["chi_hi_dy"])
        dual_ub = dyadic_to_frac(c["dual_ub_dy"])
        rhs_lo = dyadic_to_frac(c["rhs_lo_dy"])
        slack_lo = dyadic_to_frac(c["slack_lo_dy"])
        check(slack_lo >= min_slack_27 and slack_lo <= rhs_lo - dual_ub, f"P27 cert[{idx_c}] slack accounting")
        if slack_lo < worst_slack_seen:
            worst_slack_seen = slack_lo

        if kind == "ANALYTIC_MS_LOW_CHI":
            check(ua == 0 and ub == u_cap_27 and ca == 0 and cb == 2, "Cell 0 box")
            ub_req = (ms27["gam_ms_hi"] * cb * ub * ub) / (4 * ms27["mu5_lo"])
            check(dual_ub >= ub_req and rhs_lo <= room_27_lo, "Cell 0 analytic MS bound")
        elif kind == "ANALYTIC_DF_LOW_U":
            check(ua == 0 and ca == 2 and cb == 42, "Cell 1 box")
            coef_req = min(cb * ms27["gam_ms_hi"], (cb + 2) * ms27["lrem_hi"])
            ub_req = (coef_req * ub * ub) / (4 * ms27["mu5_lo"])
            check(dual_ub >= ub_req and rhs_lo <= room_27_lo, "Cell 1 analytic DF bound")
        else:
            check(kind == "JC_RICE_1D", f"unknown P27 cert kind {kind}")
            if (ua, ub) not in u_slab_cache:
                f_pans = []
                for p in range(288):
                    sa_l, _ = sqrt_frac_iv(ua * U_edges[p], 72)
                    _, sb_h = sqrt_frac_iv(ub * U_edges[p + 1], 72)
                    f_pans.append(enclose_p27_f_frac_hi(sa_l, sb_h))
                _, sb_u0 = sqrt_frac_iv(ub * U0, 72)
                psi_u0_hi = lookup_psi5_1089_hi(sb_u0)
                f_tail_u0 = F(7, 20) * psi_u0_hi + F(4) / ms27["mu5_lo"]
                _, rt_ub = sqrt_frac_iv(ub, 80)
                f_tail_slp = (F(7, 20) * Ls_27_hi * rt_ub) / (2 * sqrt_U_lo[-1])
                u_slab_cache[(ua, ub)] = (f_pans, f_tail_u0, f_tail_slp)

            f_pans, f_tail_u0, f_tail_slp = u_slab_cache[(ua, ub)]
            c0 = dyadic_to_frac(c["c0_dy"])
            c1 = dyadic_to_frac(c["c1_dy"])
            c2p = dyadic_to_frac(c["c2_pos_dy"])
            c2n = dyadic_to_frac(c["c2_neg_dy"])
            a3 = dyadic_to_frac(c["a3_dy"])
            b_rho = dyadic_to_frac(c["b_rho_dy"])
            lam_r = F(c["rice_lam"][0], c["rice_lam"][1])
            gam_r = dyadic_to_frac(c["rice_gamma_dy"])
            mu_jc = [dyadic_to_frac(x) for x in c["mu_jc"]]
            check(
                c2p >= 0 and c2n >= 0 and a3 > 0 and b_rho >= 0 and lam_r > 0 and gam_r >= 0
                and len(mu_jc) == 14 and all(m >= 0 for m in mu_jc),
                f"P27 cert[{idx_c}] dual sign check",
            )
            Aa = ua / (EPS1 * EPS1)
            Ab = ub / (EPS1 * EPS1)
            x_scale = lam_r * lam_r * Ab
            rice_rhs_lo = ta27 + lam_r * Aa
            rhs_true = room_27_lo + F(7, 20) * (G_star_27 + kq_27 * ua + (nu5_27 * nu5_27) / ETA)
            check(rhs_lo <= rhs_true + F(1, 1 << 48), f"P27 cert[{idx_c}] rhs_lo unsound")

            # Verify U >= 512 tail curvature, slope, and value:
            sum_mu = sum(mu_jc, F(0))
            check(c2p - c2n + 3 * a3 * U0 >= 0, f"P27 cert[{idx_c}] tail curvature < 0")
            check(
                c1 + 2 * (c2p - c2n) * U0 + 3 * a3 * U0 * U0 - sum_mu - gam_r * kt_last_b * x_scale >= f_tail_slp,
                f"P27 cert[{idx_c}] tail slope < F_tail_slp",
            )
            tail_val = (
                c0 + c1 * U0 + (c2p - c2n) * U0 * U0 + a3 * (U0 ** 3) + sqrt_U_lo[-1] * b_rho
                - gam_r * (kt_last_a + kt_last_b * x_scale * U0)
                - sum((mu_jc[m] * (U0 - c_bank[m]) for m in range(14) if mu_jc[m] > 0), F(0))
            )
            check(tail_val + F(1, 1 << 44) >= f_tail_u0, f"P27 cert[{idx_c}] U0 tail value < F_tail_u0")

            # Verify all 288 panels [U_p, U_q] in pure Fraction:
            active_m = [m for m in range(14) if mu_jc[m] > 0]
            for p in range(288):
                Up, Uq = U_edges[p], U_edges[p + 1]
                h = (Uq - Up) / 2
                h2 = h * h
                u3p = 3 * Uq * h2
                # Pick tangent minimizing a_k + b_k * x_scale * Um:
                Um = (Up + Uq) / 2
                best_k = min(range(25), key=lambda kk: kummer_tangs[kk][1] + kummer_tangs[kk][2] * x_scale * Um)
                _, ak, bk = kummer_tangs[best_k]
                for ep_idx, Uv in ((p, Up), (p + 1, Uq)):
                    U2 = Uv * Uv
                    mv = (
                        c0 + c1 * Uv + c2p * (U2 - h2) - c2n * U2
                        + a3 * max(F(0), U2 * Uv - u3p)
                        + b_rho * sqrt_U_lo[ep_idx]
                        - gam_r * (ak + bk * x_scale * Uv)
                    )
                    for m in active_m:
                        mv -= mu_jc[m] * phi_grid_hi[ep_idx][m]
                    check(mv + F(1, 1 << 42) >= f_pans[p], f"P27 cert[{idx_c}] panel {p} majorization failed")

            # Verify dual objective upper bound:
            _, rt_cb = sqrt_frac_iv(cb, 80)
            m3_hi = 6 + 9 * cb + C6_LEAN * cb * rt_cb
            obj_true_hi = (
                c0 + c1 + c2p * (2 + cb) - c2n * (2 + ca)
                + a3 * m3_hi + b_rho * (rt_pi_hi / 2) - gam_r * rice_rhs_lo
                - sum((mu_jc[m] * gc_lo_bank[m] for m in active_m), F(0))
            )
            check(dual_ub + F(1, 1 << 46) >= obj_true_hi, f"P27 cert[{idx_c}] dual_ub < obj_true_hi")

    check(worst_slack_seen == min_slack_27, "P27 min_slack_lo_dy mismatch")

    # 4. Audit explicit C^3 unimodular monomial witnesses across P14..P23:
    mono_list = res["theorem3_c3_monomial_witnesses"]
    check(len(mono_list) == 10, "expected 10 C^3 monomial witnesses on P14..P23")
    mono_rows = []
    for idx_w, (pid, ta6, tb6, rtag) in enumerate(PINNED_30_PIECES[16:26]):
        mw = mono_list[idx_w]
        check(
            mw["piece"] == pid and mw["row"] == rtag and mw["ta_6"] == ta6 and mw["tb_6"] == tb6,
            f"monomial witness {idx_w} piece/row mismatch",
        )
        ta, tb = F(ta6, 10 ** 6), F(tb6, 10 ** 6)
        t_lo, t_hi = iv_from_json(mw["t_vis_iv"])
        u_lo, u_hi = iv_from_json(mw["u_rem_iv"])
        ucap_lo = dyadic_to_frac(mw["u_cap_lo_dy"])
        bud_hi = dyadic_to_frac(mw["budget_35_hi_dy"])
        gain_lo = dyadic_to_frac(mw["gain_cert_lo_dy"])
        breach_lo = dyadic_to_frac(mw["breach_lo_dy"])

        check(ta < t_lo <= t_hi < tb, f"C^3 witness {pid} t_vis [{t_lo}, {t_hi}] not strictly inside ({ta}, {tb})")
        check(F(0) < u_lo <= u_hi < ucap_lo <= (EPS1 * EPS1) * (pi_lo / 4 - ta * ta), f"C^3 witness {pid} u_rem Rice cap check")
        check(F(150, 10 ** 6) < breach_lo <= gain_lo - bud_hi, f"C^3 witness {pid} breach accounting")
        mono_rows.append({
            "pid": pid, "rtag": rtag, "gam_1024": mw["gam_1024"],
            "t_lo": t_lo, "t_hi": t_hi, "u_hi": u_hi, "ucap_lo": ucap_lo,
            "bud_hi": bud_hi, "gain_lo": gain_lo, "breach_lo": breach_lo,
        })

    return {
        "ms_by_tag": ms_by_tag,
        "p14_27_strips": p14_27_strips,
        "min_slack_27": min_slack_27,
        "u_cap_27": u_cap_27,
        "room_27_lo": room_27_lo,
        "mono_rows": mono_rows,
    }


# ============================================================================
# 8. Deterministic Outward-Rounded Markdown Table Printer (`--print-tables`)
# ============================================================================

def print_markdown_tables(t1: dict, t2: list[dict], t3: dict) -> None:
    print("### Table 1 — 27-Row Continuum `(Jc)` Law Caps vs Plain `(L1)–(L4)`, `G80LC` Stein, & Gaussian Benchmark\n")
    print("| Row | $C_{\\mathrm{gauss}}$ (mid) | $C_{\\mathrm{plain}}$ (`(L1)–(L4)`) | `G80LC` 2D Stein | $C_{\\mathrm{Jc}}^\\star$ (`1D (Jc)`) | Gain vs prev (ppm) | Gap to $C_{\\mathrm{gauss}}$ (ppm) | Boxes |")
    print("| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |")
    for tag, _ints, _exp in PINNED_LAW_27:
        ro = t1["row_by_tag"][tag]
        cg_mid = (ro["cg_lo"] + ro["cg_hi"]) / 2
        prev_c = ro["c_g80lc_stein"] if ro["c_g80lc_stein"] is not None else (
            ro["c_g80lc_plain"] if ro["c_g80lc_plain"] is not None else ro["c_plain"]
        )
        st_str = fmt_dec(ro["c_g80lc_stein"], 6, ceiling=True) if ro["c_g80lc_stein"] is not None else "—"
        gain = prev_c - ro["c_jc"]
        gap = ro["c_jc"] - ro["cg_lo"]
        print(
            f"| `{tag}` | `{fmt_dec(cg_mid, 6)}` | `{fmt_dec(ro['c_plain'], 6, ceiling=True)}` | "
            f"`{st_str}` | `{fmt_dec(ro['c_jc'], 6, ceiling=True)}` | "
            f"`{fmt_ppm(gain, signed=True, ceiling=False)}` | `{fmt_ppm(gap, signed=True, ceiling=True)}` | `{ro['n_jc_boxes']}` |"
        )

    print("\n### Table 2 — Key Low-Amplitude Pieces of the 30-Piece Contiguous `[51/125, 886227/10^6]` `(Jc)` Law Cover\n")
    print("| Piece | Interval $[a_p, b_p]$ | Row | Plain `(L1)–(L4)` room (ppm) | Prev best room (ppm) | `1D (Jc)` room (ppm) |")
    print("| :--- | :---: | :---: | :---: | :---: | :---: |")
    for pr in t1["piece_rows"][:12]:
        print(
            f"| `{pr['pid']}` | `[{fmt_dec(pr['ta'], 6)}, {fmt_dec(pr['tb'], 6)}]` | `{pr['rtag']}` | "
            f"`{fmt_ppm(pr['room_plain'], signed=True, ceiling=False)}` | "
            f"`{fmt_ppm(pr['room_prev'], signed=True, ceiling=False)}` | "
            f"`{fmt_ppm(pr['room_jc'], signed=True, ceiling=False)}` |"
        )

    print("\n### Table 3 — Theorem 2 `Chaos.complexWick_l1_le` ($k = 5$) Symmetric Payoff Tightening & Purely-Remote Cutoffs\n")
    print("| Game | $(\\varepsilon_1, \\eta, \\tau)$ | $t = 0$ gain $\\eta(1 - \\pi/4)$ (ppm) | Old $t_{\\mathrm{sym}}^{\\mathrm{old}}$ | Upgraded $t_{\\mathrm{sym}}^{\\mathrm{new}}$ | Cutoff gain (ppm) |")
    print("| :--- | :---: | :---: | :---: | :---: | :---: |")
    for gr in t2:
        print(
            f"| `{gr['name']}` | `({gr['eps1']}, {gr['eta']}, {gr['tau']})` | "
            f"`{fmt_ppm(gr['gain_t0_lo'], signed=True, ceiling=False)}` | "
            f"`{fmt_dec(gr['t_old'], 6)}` | `{fmt_dec(gr['t_new'], 6)}` | "
            f"`{fmt_ppm(gr['shift'], signed=True, ceiling=False)}` |"
        )

    print("\n### Table 4 — Theorem 3A Mehler–Stein & Fourth-Cumulant Ellipsoid Constants Across `P14..P27` (`0.8300..0.8860`)\n")
    print("| Piece (Row) | `G80LC` room (ppm) | $C_{\\mathrm{quad},j}^{\\mathrm{hi}}$ | $\\Gamma_{\\mathrm{MS},j}^{\\mathrm{hi}}$ | $44 L_{\\mathrm{rem},j}^2$ (`H8GEN`) | All-$u$ strip $\\chi_{\\mathrm{MS},p}^{\\mathrm{lo}}$ | All-$\\chi$ $u_{\\mathrm{MS},p}^{\\mathrm{lo}}$ (vs `H8GEN`) |")
    print("| :--- | :---: | :---: | :---: | :---: | :---: | :---: |")
    for sr in t3["p14_27_strips"]:
        mr = t3["ms_by_tag"][sr["rtag"]]
        print(
            f"| `{sr['pid']} ({sr['rtag']})` | `{fmt_ppm(sr['room_p'], signed=True, ceiling=False)}` | "
            f"`{fmt_dec(mr['c_quad_hi'], 4, ceiling=True)}` | `{fmt_dec(mr['gam_ms_hi'], 4, ceiling=True)}` | "
            f"`{fmt_dec(44 * mr['lrem_hi'], 2, ceiling=True)}` | "
            f"`{fmt_dec(sr['chi_ms_lo'], 5, ceiling=False)}` | "
            f"`{fmt_dec(sr['u_ms_lo'], 6, ceiling=False)}` (`{fmt_dec(sr['u_df_lo'], 6, ceiling=False)}`) |"
        )

    print("\n### Table 5 — Theorem 3C Certified $\\mathbb{C}^3$ Unimodular Monomial Obstruction Across `P14..P23` ($\\chi = 10$, Zero `H6` Content)\n")
    print("| Piece (Row) | $\\gamma_p$ | Certified $t_{\\mathrm{vis}}(\\gamma_p)$ | $u_{\\mathrm{rem}}^{\\mathrm{hi}} / u_{\\mathrm{cap}}^{\\mathrm{lo}}$ | `room + 0.35 D` budget (ppm) | Odd-`H8` gain (ppm) | Certified breach (ppm) |")
    print("| :--- | :---: | :---: | :---: | :---: | :---: | :---: |")
    for mw in t3["mono_rows"]:
        ratio = mw["u_hi"] / mw["ucap_lo"]
        print(
            f"| `{mw['pid']} ({mw['rtag']})` | `{mw['gam_1024']}/1024` | "
            f"`[{fmt_dec(mw['t_lo'], 6, ceiling=False)}, {fmt_dec(mw['t_hi'], 6, ceiling=True)}]` | "
            f"`{fmt_dec(ratio, 3, ceiling=True)}` | "
            f"`{fmt_ppm(mw['bud_hi'], signed=True, ceiling=True)}` | "
            f"`{fmt_ppm(mw['gain_lo'], signed=True, ceiling=False)}` | "
            f"`{fmt_ppm(mw['breach_lo'], signed=True, ceiling=False)}` |"
        )


# ============================================================================
# 9. Optional Live C++17 Compile, `nm -u`, & `--falsify` Replay (`--replay-cpp`)
# ============================================================================

def run_cpp_replay(cpp_path: Path, threads: int, full_rerun: bool) -> None:
    with tempfile.TemporaryDirectory(prefix="jclodd_audit_") as tmpd:
        bin_path = Path(tmpd) / "certify_janson_h8"
        ndebug_bin = Path(tmpd) / "certify_ndebug"
        # 1. Verify -DNDEBUG fails at compile time:
        nd = subprocess.run(
            ["c++", "-std=c++17", "-DNDEBUG", str(cpp_path), "-o", str(ndebug_bin)],
            capture_output=True, text=True,
        )
        check(nd.returncode != 0, "C++ certifier unexpectedly compiled with -DNDEBUG")

        # 2. Compile production binary with -Werror:
        subprocess.run(
            [
                "c++", "-std=c++17", "-O3", "-ffp-contract=off", "-frounding-math",
                "-pthread", "-Wall", "-Wextra", "-Werror", str(cpp_path), "-o", str(bin_path),
            ],
            check=True,
        )

        # 3. Audit undefined symbols via nm -u:
        nm_out = subprocess.run(["nm", "-u", str(bin_path)], capture_output=True, text=True, check=True).stdout
        banned_syms = (
            "sqrt", "exp", "log", "sin", "cos", "tan", "asin", "acos", "atan",
            "pow", "erf", "erfc", "ldexp", "frexp", "fabs", "floor", "ceil", "strtod", "atof",
        )
        for line in nm_out.splitlines():
            sym = line.strip().lstrip("_")
            for bs in banned_syms:
                check(sym != bs and not sym.startswith(bs + "$"), f"banned symbol `{sym}` in nm -u output")

        # 4. Run all 6 live --falsify negative controls:
        falsify_expects = [
            ("bad_fe_round", "FE_UPWARD"),
            ("bad_gc_inflate", "gc_ivs"),
            ("bad_jc_tail", "bad_jc_tail"),
            ("bad_jc_cap", "bad_jc_cap"),
            ("bad_p27_room", "room_27_lo"),
            ("bad_monomial_nobreach", "falsify_nobreach"),
        ]
        for mode, token in falsify_expects:
            proc = subprocess.run([str(bin_path), "--falsify", mode], capture_output=True, text=True)
            combined = proc.stdout + "\n" + proc.stderr
            check(proc.returncode != 0 and token in combined, f"--falsify {mode} failed to trigger `{token}`")

        if full_rerun:
            out_js = Path(tmpd) / "replayed_result.json"
            subprocess.run(
                [str(bin_path), "--threads", str(threads), "--cpp", str(cpp_path), "--out", str(out_js)],
                check=True,
            )
            check(out_js.exists() and out_js.stat().st_size < MAX_FILE_BYTES, "replayed JSON missing or >= 300 KB")


def run_all_checks(json_path: Path | None = None, *, print_tables: bool = False) -> dict:
    # Gate 0:
    audit_python_source(Path(__file__).read_text(encoding="utf-8"), "verify.py")
    tc_path = HERE / "test_controls.py"
    if tc_path.exists():
        audit_python_source(tc_path.read_text(encoding="utf-8"), "test_controls.py")
    audit_package_file_sizes()
    simulate_check_gl2_nodes_pure_fraction()

    cpp_path = HERE / "certify_janson_h8.cpp"
    cpp_bytes = cpp_path.read_bytes()
    audit_cpp_zero_libm(cpp_bytes.decode("utf-8"))
    cpp_sha = hashlib.sha256(cpp_bytes).hexdigest()

    target_json = json_path if json_path is not None else (HERE / "result.json")
    res = load_json_strict(target_json)
    check(res.get("schema") == "janson_tail_h8_content_v1", "unexpected schema")
    check(res.get("agent_id") == "gemini-41f5", "unexpected agent_id")
    check(res.get("cpp_source_sha256") == cpp_sha, "cpp_source_sha256 mismatch vs certify_janson_h8.cpp")

    g80lc_rows, h8gen_rows = verify_repo_bindings()
    t1 = verify_theorem1(res, g80lc_rows)
    t2 = verify_theorem2()
    t3 = verify_theorem3(res, g80lc_rows, h8gen_rows, t1["gc_lo_bank"], t1["c_bank"])

    if print_tables:
        print_markdown_tables(t1, t2, t3)
    return {"t1": t1, "t2": t2, "t3": t3}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Pure-Fraction verifier for JCLODD (STATUS.md row 4.67).")
    ap.add_argument("--json", type=Path, default=None, help="Path to result.json receipt.")
    ap.add_argument("--print-tables", action="store_true", help="Print outward-rounded Markdown tables.")
    ap.add_argument("--replay-cpp", action="store_true", help="Compile C++, audit nm -u, and run --falsify controls.")
    ap.add_argument("--full-rerun", action="store_true", help="With --replay-cpp, also regenerate result.json.")
    ap.add_argument("--threads", type=int, default=4, help="Worker threads for --full-rerun.")
    args = ap.parse_args(argv)

    info = run_all_checks(args.json, print_tables=args.print_tables)
    if args.replay_cpp:
        run_cpp_replay(HERE / "certify_janson_h8.cpp", args.threads, args.full_rerun)

    t1, t3 = info["t1"], info["t3"]
    print(
        f"[VERIFIED] JCLODD (Agent-ID: gemini-41f5): "
        f"27/27 (Jc) law rows (max C_gauss gap = {fmt_ppm(t1['max_gauss_gap'], signed=True, ceiling=True)} ppm), "
        f"30/30 [51/125, 886227/10^6] pieces (min room = {fmt_ppm(t1['min_room_30'], signed=True, ceiling=False)} ppm), "
        f"7/7 Thm2 k=5 cutoffs, 14/14 Thm3A MS/ellipsoid rows, "
        f"66/66 P27 full-plane cells (min slack = {fmt_ppm(t3['min_slack_27'], signed=True, ceiling=False)} ppm), "
        f"10/10 C^3 monomial witnesses."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
