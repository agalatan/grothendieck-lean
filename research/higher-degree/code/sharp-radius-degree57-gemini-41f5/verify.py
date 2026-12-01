#!/usr/bin/env python3
"""Exact rational certification of degree-5 and degree-7 cutoffs at the Lean sharp cubic radius.

Agent-ID: gemini-41f5 (Issue #1024; refs #453, #458, #628, #784).

Run with:
    python3 -IB -O research/higher-degree/code/sharp-radius-degree57-gemini-41f5/verify.py

Strict discipline:
- Python 3 standard library only (`fractions.Fraction`, `math.comb`, `math.isqrt`, `ast`,
  `pathlib`, `re`, `sys`).
- Zero floating-point literals, calls, or conversions (`float` is AST-forbidden).
- Zero `assert` statements (`assert` is AST-forbidden so `python3 -IB -O` runs identically).
- Every displayed cutoff is accompanied by an exact negative control one step past the cutoff.
"""

import ast
from fractions import Fraction as F
from math import comb, isqrt
from pathlib import Path
import re
import sys


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise ArithmeticError(f"CERTIFICATION FAILURE: {msg}")


def fmt_dec(q: F, digits: int = 8) -> str:
    """Format a Fraction as a truncated signed decimal string using exact integer division only."""
    sign = "-" if q < 0 else ""
    q_abs = -q if q < 0 else q
    scaled = (q_abs.numerator * (10 ** digits)) // q_abs.denominator
    whole, frac = divmod(scaled, 10 ** digits)
    return f"{sign}{whole}.{frac:0{digits}d}"


REPO_ROOT = Path(__file__).resolve().parents[4]
CODE_DIR = Path(__file__).resolve().parent

# Lean constants bound directly to source files in Gate 0:
EPSH = F(25, 31)
MASSC = 2 * F(47, 1953) + F(1, 2)
MASSS = F(3798855002922010337121170986221578569, 22939068096000000000000000000000000000)
C6 = F(4045313, 100000)
CARRIER = F(431, 500)
SHIFT_STD = F(21, 200)

# The seven canonical degree-5 games (name, e, eta, target B, Lean 4.18(a) 8-dec numerator):
GAMES = (
    ("gC",  F(39, 50),      F(779, 10000),  F(500, 701),   32630364),
    ("g80", F(4, 5),        F(341, 2500),   F(1000, 1403), 29867153),
    ("g81", F(81, 100),     F(819, 5000),   F(1000, 1403), 28103186),
    ("g82", F(41, 50),      F(97, 500),     F(1000, 1403), 25913157),
    ("g83", F(83, 100),     F(2241, 10000), F(1000, 1403), 23159934),
    ("g84", F(21, 25),      F(319, 1250),   F(1000, 1403), 19508135),
    ("gA",  F(8493, 10000), F(2827, 10000), F(1000, 1403), 14825860),
)

FORBIDDEN_NAMES = frozenset({"float", "Decimal"})
FORBIDDEN_MODULES = frozenset({"decimal", "numpy", "scipy", "sympy", "mpmath"})
FORBIDDEN_MATH_ATTRS = frozenset({"pi", "sqrt", "atan", "sin", "cos", "exp", "log", "erf"})


def check_source_ast(src: str, label: str) -> None:
    """AST hygiene check: reject float literals, float/Decimal calls, math floats, and asserts."""
    tree = ast.parse(src, filename=label)
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise ArithmeticError(f"AST hygiene failure in {label}:{node.lineno}: assert statement")
        if isinstance(node, ast.Constant) and type(node.value).__name__ in ("float", "complex"):
            raise ArithmeticError(
                f"AST hygiene failure in {label}:{node.lineno}: floating-point/complex literal"
            )
        if isinstance(node, ast.Name) and node.id in FORBIDDEN_NAMES:
            raise ArithmeticError(
                f"AST hygiene failure in {label}:{node.lineno}: forbidden identifier {node.id}"
            )
        if isinstance(node, ast.Import):
            for alias in node.names:
                root_mod = alias.name.split(".")[0]
                require(
                    root_mod not in FORBIDDEN_MODULES,
                    f"forbidden import {alias.name} in {label}:{node.lineno}",
                )
                if root_mod == "math":
                    raise ArithmeticError(
                        f"AST hygiene failure in {label}:{node.lineno}: import from math selectively"
                    )
        if isinstance(node, ast.ImportFrom):
            mod = (node.module or "").split(".")[0]
            require(
                mod not in FORBIDDEN_MODULES,
                f"forbidden from-import {node.module} in {label}:{node.lineno}",
            )
            if mod == "math":
                for alias in node.names:
                    require(
                        alias.name not in FORBIDDEN_MATH_ATTRS and alias.name != "*",
                        f"forbidden math.{alias.name} in {label}:{node.lineno}",
                    )


def check_lean_bindings() -> None:
    """Verify exact textual binding to Lean 4 definitions and theorems."""
    moment_src = (REPO_ROOT / "Grothe" / "Lower" / "Moment.lean").read_text(encoding="utf-8")
    require(
        re.search(r"def\s+C6\s*:\s*ℚ\s*:=\s*4045313\s*/\s*100000\b", moment_src) is not None,
        "Grothe/Lower/Moment.lean C6 = 4045313 / 100000 binding",
    )

    row_types_src = (REPO_ROOT / "Grothe" / "Lower" / "RowDataTypes.lean").read_text(
        encoding="utf-8"
    )
    require(
        re.search(r"def\s+ε\s*:\s*ℚ\s*:=\s*25\s*/\s*31\b", row_types_src) is not None,
        "Grothe/Lower/RowDataTypes.lean eps = 25 / 31 binding",
    )

    mass_src = (REPO_ROOT / "Grothe" / "Lower" / "MassNodes.lean").read_text(encoding="utf-8")
    require(
        re.search(
            r"def\s+massC\s*:\s*ℚ\s*:=\s*2\s*\*\s*\(47\s*/\s*1953\)\s*\+\s*1\s*/\s*2\b",
            mass_src,
        )
        is not None,
        "Grothe/Lower/MassNodes.lean massC binding",
    )
    require(
        re.search(
            r"def\s+massS\s*:\s*ℚ\s*:=\s*"
            r"3798855002922010337121170986221578569\s*/\s*"
            r"22939068096000000000000000000000000000\b",
            mass_src,
        )
        is not None,
        "Grothe/Lower/MassNodes.lean massS binding",
    )

    wcap_src = (
        REPO_ROOT / "Grothe" / "LowerAnalytic" / "WitnessCap.lean"
    ).read_text(encoding="utf-8")
    for thm in (
        "integral_norm_H21_lt_sqrt_pi_div_two",
        "integral_norm_H21_le_sqrt_pi_div_two",
        "norm_starProjection_H21_lt_sqrt_pi_div_two",
        "norm_starProjection_H21_le",
        "norm_QkOf_le_sqrt_pi_div_two",
    ):
        require(
            f"theorem {thm}" in wcap_src,
            f"WitnessCap.lean missing theorem {thm}",
        )

    pvd_src = (
        REPO_ROOT / "Grothe" / "LowerAnalytic" / "BufferedCubicRadius.lean"
    ).read_text(encoding="utf-8")
    for thm in (
        "norm_pres_lt_sqrt_pi_div_two",
        "Circular.buffered_first_moment_le_sqrt_pi_div_two",
        "buffered_norm_H21_le_sqrt_pi_div_two",
        "pres_sq_add_tOf_sq_le_pi_div_four",
        "circularSharedReduction_frame_sharp",
    ):
        require(
            f"theorem {thm}" in pvd_src,
            f"BufferedCubicRadius.lean missing theorem {thm}",
        )

    red_src = (
        REPO_ROOT / "Grothe" / "LowerAnalytic" / "Reduction.lean"
    ).read_text(encoding="utf-8")
    require(
        "theorem circularReductionHyp_of_nodeCaps_sharp" in red_src,
        "Reduction.lean missing theorem circularReductionHyp_of_nodeCaps_sharp",
    )


def atan_recip_bracket(n: int, pairs: int) -> tuple[F, F]:
    """Rigorous alternating-series bracket for arctan(1/n) using 2*pairs terms."""
    require(n >= 2 and pairs >= 1, "atan_recip_bracket domain")
    x = F(1, n)
    lo = F(0)
    for m in range(pairs):
        k_pos = 2 * m
        k_neg = 2 * m + 1
        t_pos = (x ** (2 * k_pos + 1)) / (2 * k_pos + 1)
        t_neg = (x ** (2 * k_neg + 1)) / (2 * k_neg + 1)
        require(t_pos > t_neg > 0, "strictly decreasing alternating terms")
        lo += t_pos - t_neg
    next_pos = (x ** (4 * pairs + 1)) / (4 * pairs + 1)
    hi = lo + next_pos
    require(0 < lo < hi, "positive arctan bracket")
    return lo, hi


def mul_zi(a: tuple[int, int], b: tuple[int, int]) -> tuple[int, int]:
    """Exact multiplication in Z[i]."""
    return (a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0])


def machin_pi_bracket() -> tuple[F, F]:
    """Certify Machin's identity (5+i)^4 (239-i) = 114244 (1+i) in Z[i] and bracket pi."""
    z5 = (5, 1)
    z5_2 = mul_zi(z5, z5)
    z5_4 = mul_zi(z5_2, z5_2)
    prod = mul_zi(z5_4, (239, -1))
    require(prod == (114244, 114244) and prod[0] > 0, "Machin identity in Z[i]")
    a5_lo, a5_hi = atan_recip_bracket(5, 12)
    a239_lo, a239_hi = atan_recip_bracket(239, 6)
    pi_lo = 16 * a5_lo - 4 * a239_hi
    pi_hi = 16 * a5_hi - 4 * a239_lo
    require(pi_lo < pi_hi, "nonempty pi bracket")
    require(pi_hi - pi_lo < F(1, 10 ** 27), "pi bracket width < 10^-27")
    # Consistency with Mathlib's Real.pi_gt_d20 / Real.pi_lt_d20:
    d20_lo = F(314159265358979323846, 10 ** 20)
    d20_hi = F(314159265358979323847, 10 ** 20)
    require(d20_lo < pi_lo < pi_hi < d20_hi, "consistency with Mathlib 20-digit pi bounds")
    return pi_lo, pi_hi


def check_t0_caps(pi_lo: F, pi_hi: F) -> dict[str, tuple[F, F]]:
    """Certify degree-7 (1.12, 1.4, 1.5) and degree-5 (4.12, 4.52(i)) t=0 caps at rho* = sqrt(pi)/2."""
    out: dict[str, tuple[F, F]] = {}
    targets = (
        ("1.402",    F(701, 500),       90815944),
        ("1.403",    F(1403, 1000),     90751214),
        ("1.404",    F(1404, 1000),     90686577),
        ("1.404113", F(1404113, 10**6), 90679278),
        ("1.40412",  F(140412, 10**5),  90678826),
        ("1.404125", F(1404125, 10**6), 90678504),
    )
    scale = 10 ** 8
    for label, k_star, expected_n8 in targets:
        cap_lo = F(4) / (pi_hi * k_star)
        cap_hi = F(4) / (pi_lo * k_star)
        c8 = F(expected_n8, scale)
        c8_next = F(expected_n8 + 1, scale)
        require(c8 < cap_lo <= cap_hi < c8_next, f"t=0 cap bracket at K*={label}")
        # Positive check at c8: c8 * (pi/4) < 1 / k_star; negative control at c8_next: > 1 / k_star
        require(c8 * (pi_hi / 4) < F(1) / k_star, f"t=0 cap pass at K*={label}")
        require(c8_next * (pi_lo / 4) > F(1) / k_star, f"t=0 cap negative control at K*={label}")
        out[label] = (cap_lo, cap_hi)

    # Degree-7 unconstrained (1.4: lam1 = 0.906596) and pool-selected (1.12: eps = 0.9067):
    lam_deg7_free = F(906596, 10 ** 6)
    lam_deg7_pool = F(9067, 10 ** 4)
    require(lam_deg7_free < lam_deg7_pool < out["1.404125"][0], "deg-7 0.906596 & 0.9067 clear 1.404125")

    # Maximum K* cleared by 0.906596 (> 1.40441778, fails at 1.40441779) and 0.9067 (> 1.40425669):
    for lam, k_n8 in ((lam_deg7_free, 140441778), (lam_deg7_pool, 140425669)):
        k_pass = F(k_n8, scale)
        k_fail = F(k_n8 + 1, scale)
        require(lam * (pi_hi / 4) < F(1) / k_pass, f"deg-7 max K* pass for {lam}")
        require(lam * (pi_lo / 4) > F(1) / k_fail, f"deg-7 max K* control for {lam}")

    # Degree-7 explicit positive-tail game of 1.5:
    # lambda = (1, -0.90861, 0.55426, -0.26737), nu = +0.00923.
    # On the cubic-only (P_{4,3} k = 0) odd slice g = -f (h = 0, ||k||^2 = 1) of 1.12/4.12
    # (and on the diffuse odd graded space of 4.37): V <= (e + nu)*(pi/4) - nu < 1 / 1.404125.
    # On general C^n, the odd payoff carries +(c + nu)||P_{4,3} k||^2 = +0.27660||P_{4,3} k||^2,
    # and general-C^n N_7^0 remains open per STATUS.md 4.36(ii)-4.37.
    e_tail7, c_tail7, nu_tail7 = F(90861, 10 ** 5), F(26737, 10 ** 5), F(923, 10 ** 5)
    require(c_tail7 + nu_tail7 == F(2766, 10 ** 4) > 0, "deg-7 1.5 seventh-chaos odd sign check")
    v_tail7_hi = (e_tail7 + nu_tail7) * (pi_hi / 4) - nu_tail7
    v_tail7_lo = (e_tail7 + nu_tail7) * (pi_lo / 4) - nu_tail7
    require(v_tail7_hi < F(10 ** 6, 1404125), "deg-7 cubic-only odd-slice 1.5 clears 1.404125")
    require(v_tail7_hi < F(10 ** 8, 140520517), "deg-7 cubic-only odd-slice 1.5 max K* pass")
    require(v_tail7_lo > F(10 ** 8, 140520518), "deg-7 cubic-only odd-slice 1.5 max K* control")

    # Degree-5 t = 0 radius test (4.52(i)): clears both free untailed (0.8493) and free tailed (0.8650).
    # On the odd slice g = -f (h = 0, ||k||^2 = 1) of 1.11 (e = 0.8650, b = 0.3414, nu = -0.0162),
    # 1 - nu = 1.0162 > 0 and b - nu = 0.3576 > 0 make all non-cubic odd channels <= 0, giving
    # V(f, -f) <= (e + nu)*(pi/4) - nu < 1000/1403 unconditionally on g = -f.
    require(F(8493, 10000) < F(8650, 10000) < out["1.403"][0], "deg-5 0.8493 & 0.8650 clear 1.403")
    e_tail5, b_tail5, nu_tail5 = F(8650, 10000), F(3414, 10000), F(-162, 10000)
    require(1 - nu_tail5 > 0 and b_tail5 - nu_tail5 > 0, "deg-5 1.11 non-cubic odd channel signs")
    v_tail5_hi = (e_tail5 + nu_tail5) * (pi_hi / 4) - nu_tail5
    require(v_tail5_hi < F(1000, 1403), "deg-5 negative-tail game (1.11) clears 1.403 on g = -f")
    return out


def direct_418a_interval(e: F, eta: F, t: F, pi_lo: F, pi_hi: F) -> tuple[F, F]:
    """Exact interval enclosure [lo, hi] for (1 - eta)*t^2 + e*(pi/4) + eta^2/(pi*e)."""
    require(0 < pi_lo < pi_hi, "ordered positive pi bracket")
    require(e > 0 and 0 < eta < 1, "direct_418a parameter signs")
    lo = (1 - eta) * t * t + e * (pi_lo / 4) + (eta * eta) / (pi_hi * e)
    hi = (1 - eta) * t * t + e * (pi_hi / 4) + (eta * eta) / (pi_lo * e)
    return lo, hi


def check_418a_cutoffs(pi_lo: F, pi_hi: F) -> None:
    """Certify Theorem 4.18(a) cutoffs at 10^-8 (and 10^-4 for gC) with negative controls."""
    scale8 = 10 ** 8
    for name, e, eta, target, n8 in GAMES:
        t_pass = F(n8, scale8)
        t_fail = F(n8 + 1, scale8)
        _, hi_pass = direct_418a_interval(e, eta, t_pass, pi_lo, pi_hi)
        lo_fail, _ = direct_418a_interval(e, eta, t_fail, pi_lo, pi_hi)
        require(hi_pass < target, f"4.18(a) pass failed for {name} at {t_pass}")
        require(lo_fail > target, f"4.18(a) negative control failed for {name} at {t_fail}")

    # Four-decimal check for gC (t <= 3263/10000, failing at 3264/10000):
    _, hi_3263 = direct_418a_interval(F(39, 50), F(779, 10000), F(3263, 10000), pi_lo, pi_hi)
    lo_3264, _ = direct_418a_interval(F(39, 50), F(779, 10000), F(3264, 10000), pi_lo, pi_hi)
    require(hi_3263 < F(500, 701) < lo_3264, "4.18(a) 4-decimal bracket 0.3263/0.3264 for gC")


def sqrt_up(x: F, scale: int = 10 ** 18) -> F:
    require(x >= 0 and scale >= 1, "sqrt_up domain")
    n = isqrt((x.numerator * scale * scale) // x.denominator)
    res = F(n + 1, scale)
    require(res * res > x, "sqrt_up strict upper bound")
    return res


def sqrt_lo(x: F, scale: int = 10 ** 18) -> F:
    require(x >= 0 and scale >= 1, "sqrt_lo domain")
    n = isqrt((x.numerator * scale * scale) // x.denominator)
    res = F(n, scale)
    require(res * res <= x, "sqrt_lo lower bound")
    return res


def bernstein_subdivide_positive(b: list[F], depth: int = 0) -> int:
    """Certify positivity of a degree-4 polynomial on [0, 4] via de Casteljau subdivision."""
    if min(b) > 0:
        return 1
    require(depth < 20, "Bernstein quartic subdivision exceeded depth 20")
    levels = [b]
    while len(levels[-1]) > 1:
        cur = levels[-1]
        levels.append([(x + y) / 2 for x, y in zip(cur, cur[1:])])
    left_ctrl = [lvl[0] for lvl in levels]
    right_ctrl = [lvl[-1] for lvl in reversed(levels)]
    return (
        bernstein_subdivide_positive(left_ctrl, depth + 1)
        + bernstein_subdivide_positive(right_ctrl, depth + 1)
    )


def certify_clipping_sixth(
    e: F, eta: F, target: F, shift: F, nu_lo: F, pi_hi: F, t: F, tangent: F
) -> int:
    """Certify V < target on [0, t] via CLIPPING.md sixth-moment quartic positivity."""
    require(shift > 0 and tangent > 0 and nu_lo > 0, "clipping positive parameters")
    # Monotonicity in hypothetical cubic energy x and in t^2 (CLIPPING.md lines 19-21):
    require(e - eta - eta * (1 + 2 * shift) > 0, "F_R increasing in cubic energy x")
    require(1 - eta > (e - eta + eta * shift * shift) * nu_lo, "majorant increasing in t^2")
    x_hi = pi_hi / 4 - nu_lo * t * t
    z0 = (1 + shift) * (1 + shift) * x_hi
    require(0 < x_hi < 1 and 2 * z0 > 1, "admissible (x_0, z_0) regime")
    upper_parseval = eta + (1 - eta) * t * t + (e - eta) * x_hi
    require(upper_parseval > target, "plain Parseval already suffices here")
    need = (upper_parseval - target) / eta + shift * shift * x_hi
    r = sqrt_up(need)
    d0 = 2 * z0 - 1 - r * (2 + tangent * tangent) / (2 * tangent)
    d1 = z0 - r / (2 * tangent)
    require(d0 > 0 and d1 > 0, "positive unsquared linear coefficients (A, B)")
    co = [
        d0 * d0 - 6 * r * r * z0,
        F(0),
        2 * d0 * d1 - 9 * r * r * z0,
        -C6 * r * r * z0,
        d1 * d1,
    ]
    # Positivity on [4, infinity) via all 5 Taylor coefficients at v = 4:
    for j in range(5):
        taylor_j = sum(co[k] * comb(k, j) * (4 ** (k - j)) for k in range(j, 5))
        require(taylor_j > 0, f"quartic Taylor coefficient j={j} at v=4 must be positive")
    # Positivity on [0, 4] in the degree-4 Bernstein basis:
    bern = [
        sum(co[k] * (4 ** k) * F(comb(j, k), comb(4, k)) for k in range(j + 1))
        for j in range(5)
    ]
    return bernstein_subdivide_positive(bern)


def fails_clipping_sixth_majorant(
    e: F, eta: F, target: F, shift: F, nu_hi: F, pi_lo: F, t: F, s: F
) -> bool:
    """Verify that at (t, s) the Cauchy-Schwarz sixth-moment majorant strictly exceeds target."""
    require(s >= 0, "fourth-excess s >= 0")
    x_lo = pi_lo / 4 - nu_hi * t * t
    z0 = (1 + shift) * (1 + shift) * x_lo
    require(x_lo > 0 and 2 * z0 > 1, "control (x_lo, z0) regime")
    m_lo = 6 + 9 * s + C6 * s * sqrt_lo(s)
    den_lo = sqrt_lo(z0 * m_lo) + sqrt_lo(2 + s)
    require(den_lo > 0, "positive control denominator")
    saving_hi = ((z0 * (2 + s) - 1) ** 2) / (den_lo * den_lo) - shift * shift * x_lo
    majorant_lo = eta + (1 - eta) * t * t + (e - eta) * x_lo - eta * saving_hi
    return majorant_lo > target


def check_linear_ellipse_cutoff(
    e: F, eta: F, target: F, weight: F, offset: F, nu_lo: F, nu_hi: F,
    pi_lo: F, pi_hi: F, expected_n: int, scale: int, label: str
) -> None:
    """Certify V <= offset + weight*(pi/4 - nu*t^2) + (1 - eta)*t^2 < target up to expected_n/scale."""
    require(0 < pi_lo < pi_hi and nu_lo <= nu_hi, f"ordered brackets for {label}")
    slope_hi = 1 - eta - weight * nu_lo
    slope_lo = 1 - eta - weight * nu_hi
    require(weight > 0 and slope_hi > 0 and slope_lo > 0, f"positive slopes for {label}")
    int_hi = offset + weight * (pi_hi / 4)
    int_lo = offset + weight * (pi_lo / 4)
    t_pass = F(expected_n, scale)
    t_fail = F(expected_n + 1, scale)
    val_pass_hi = int_hi + slope_hi * t_pass * t_pass
    val_fail_lo = int_lo + slope_lo * t_fail * t_fail
    require(val_pass_hi < target, f"{label} pass failed at {t_pass}")
    require(val_fail_lo > target, f"{label} negative control failed at {t_fail}")


def check_418e_cutoffs(pi_lo: F, pi_hi: F) -> dict[str, int]:
    """Certify 4.18(e) Parseval, Bernstein sixth-moment, and MassNodes cutoffs across games."""
    scale8 = 10 ** 8
    nu = CARRIER * CARRIER

    # (a) Parseval cutoffs (gC..g83 pass; g84 and gA already exceed 1000/1403 at t = 0):
    parseval_expected = {
        "gC": 45785645,
        "g80": 38586975,
        "g81": 34113512,
        "g82": 28196366,
        "g83": 19813402,
        "g84": None,
        "gA": None,
    }
    for name, e, eta, target, _ in GAMES:
        exp_n = parseval_expected[name]
        if exp_n is not None:
            check_linear_ellipse_cutoff(
                e, eta, target, e - eta, eta, nu, nu, pi_lo, pi_hi, exp_n, scale8,
                f"4.18(e) Parseval {name}",
            )
        else:
            t0_lo = eta + (e - eta) * (pi_lo / 4)
            require(t0_lo > target, f"4.18(e) Parseval t=0 obstruction check for {name}")

    # (b) MassNodes.lean cutoffs (all 7 games have positive cutoffs!):
    mass_expected = {
        "gC": 45678124,
        "g80": 39251814,
        "g81": 35661390,
        "g82": 31395329,
        "g83": 26333331,
        "g84": 19766060,
        "gA": 10403221,
    }
    for name, e, eta, target, _ in GAMES:
        w_m = e - eta * EPSH / MASSC
        off_m = eta * (1 + MASSS / MASSC)
        check_linear_ellipse_cutoff(
            e, eta, target, w_m, off_m, nu, nu, pi_lo, pi_hi,
            mass_expected[name], scale8, f"4.18(e) MassNodes {name}",
        )

    # (c) CLIPPING.md Bernstein sixth-moment cutoffs at shift = 21/200 (plus g80 at 14/125):
    sixth_rows = (
        ("gC",  F(39, 50),  F(779, 10000),  F(500, 701),   SHIFT_STD,   46112719, F(707107, 500000),   F(0)),
        ("g80", F(4, 5),    F(341, 2500),   F(1000, 1403), SHIFT_STD,   39609318, F(1648457, 1000000), F(717409, 1000000)),
        ("g80*",F(4, 5),    F(341, 2500),   F(1000, 1403), F(14, 125),  39611117, F(83177, 50000),     F(38369, 50000)),
        ("g81", F(81, 100), F(819, 5000),   F(1000, 1403), SHIFT_STD,   35705912, F(843019, 500000),   F(210681, 250000)),
        ("g82", F(41, 50),  F(97, 500),     F(1000, 1403), SHIFT_STD,   30785055, F(430937, 250000),   F(971307, 1000000)),
        ("g83", F(83, 100), F(2241, 10000), F(1000, 1403), SHIFT_STD,   24421493, F(879883, 500000),   F(137097, 125000)),
        ("g84", F(21, 25),  F(319, 1250),   F(1000, 1403), SHIFT_STD,   14568941, F(1795337, 1000000), F(305809, 250000)),
    )
    leaves_by_row: dict[str, int] = {}
    for label, e, eta, target, shift, n8, tangent, s_fail in sixth_rows:
        t_pass = F(n8, scale8)
        t_fail = F(n8 + 1, scale8)
        leaves = certify_clipping_sixth(e, eta, target, shift, nu, pi_hi, t_pass, tangent)
        require(leaves >= 1, f"Bernstein leaves >= 1 for {label}")
        require(
            fails_clipping_sixth_majorant(e, eta, target, shift, nu, pi_lo, t_fail, s_fail),
            f"4.18(e) sixth-moment negative control failed for {label} at {t_fail}",
        )
        leaves_by_row[label] = leaves

    # Headline check: gC sixth-moment cutoff > 0.461 > 0.46052 (4.18s) with zero author-only inputs:
    require(F(46112719, scale8) > F(461, 1000) > F(46052, 100000), "gC sixth-moment > 0.461")
    return leaves_by_row


def check_418j_and_446(pi_lo: F, pi_hi: F) -> None:
    """Certify 4.18j purely-remote mid-t bound and 4.46 spiked-lift cutoffs at rho* = sqrt(pi)/2."""
    e_c, eta_c, target_c = F(39, 50), F(779, 10000), F(500, 701)
    one = F(1)

    # 4.18j purely remote (||pres||^2 + t^2 <= pi/4 from BufferedCubicRadius.pres_sq_add_tOf_sq_le_pi_div_four):
    # Check 4-decimal (0.6176), 6-decimal (0.617688), and 8-decimal (0.61768891) at < 500/701:
    check_linear_ellipse_cutoff(
        e_c, eta_c, target_c, e_c - eta_c, eta_c, one, one, pi_lo, pi_hi,
        6176, 10 ** 4, "4.18j purely-remote 4-dec",
    )
    check_linear_ellipse_cutoff(
        e_c, eta_c, target_c, e_c - eta_c, eta_c, one, one, pi_lo, pi_hi,
        617688, 10 ** 6, "4.18j purely-remote 6-dec",
    )
    check_linear_ellipse_cutoff(
        e_c, eta_c, target_c, e_c - eta_c, eta_c, one, one, pi_lo, pi_hi,
        61768891, 10 ** 8, "4.18j purely-remote 8-dec",
    )
    # Also with KBRS's 10^-3 reserve (< 500/701 - 1/1000): reaches 0.61395918 > 0.610!
    check_linear_ellipse_cutoff(
        e_c, eta_c, target_c - F(1, 1000), e_c - eta_c, eta_c, one, one, pi_lo, pi_hi,
        61399848, 10 ** 8, "4.18j purely-remote with 10^-3 reserve",
    )
    # Finite-dimensional tightness point from 4.18j (t = 618/1000, A = 2017/5000):
    t_tight, a_tight = F(618, 1000), F(2017, 5000)
    require(t_tight * t_tight + a_tight < pi_lo / 4, "tightness point inside t^2 + A < pi/4")
    rhs_tight = (1 - eta_c) * t_tight * t_tight + eta_c + (e_c - eta_c) * a_tight
    require(rhs_tight > target_c, "scalar relaxation exceeds 500/701 at (0.618, 0.4034)")

    # 4.46 spiked linear lift ((2/pi) t^2 + ||P_{2,1} k||^2 <= pi/4):
    nu_lo_446, nu_hi_446 = F(2) / pi_hi, F(2) / pi_lo
    check_linear_ellipse_cutoff(
        e_c, eta_c, target_c, e_c - eta_c, eta_c, nu_lo_446, nu_hi_446,
        pi_lo, pi_hi, 4203, 10 ** 4, "4.46 (A) 4-dec",
    )
    check_linear_ellipse_cutoff(
        e_c, eta_c, target_c, e_c - eta_c, eta_c, nu_lo_446, nu_hi_446,
        pi_lo, pi_hi, 42031536, 10 ** 8, "4.46 (A) 8-dec",
    )
    w_m = e_c - eta_c * EPSH / MASSC
    off_m = eta_c * (1 + MASSS / MASSC)
    check_linear_ellipse_cutoff(
        e_c, eta_c, target_c, w_m, off_m, nu_lo_446, nu_hi_446,
        pi_lo, pi_hi, 4230, 10 ** 4, "4.46 (B) 4-dec",
    )
    check_linear_ellipse_cutoff(
        e_c, eta_c, target_c, w_m, off_m, nu_lo_446, nu_hi_446,
        pi_lo, pi_hi, 42309568, 10 ** 8, "4.46 (B) 8-dec",
    )


def run_all(verbose: bool = True) -> None:
    for script_name in ("verify.py", "test_controls.py"):
        p = CODE_DIR / script_name
        if p.exists():
            check_source_ast(p.read_text(encoding="utf-8"), script_name)
    check_lean_bindings()
    pi_lo, pi_hi = machin_pi_bracket()
    t0_caps = check_t0_caps(pi_lo, pi_hi)
    check_418a_cutoffs(pi_lo, pi_hi)
    leaves = check_418e_cutoffs(pi_lo, pi_hi)
    check_418j_and_446(pi_lo, pi_hi)
    if verbose:
        print(f"[Gate 0] AST zero-float/zero-assert check & Lean 4 source bindings: PASS")
        print(f"[Gate 1] Machin Z[i] & pi bracket: [{fmt_dec(pi_lo, 20)}, {fmt_dec(pi_hi, 20)}]")
        print(
            f"[Gate 2] t=0 caps (4/pi)/K*: "
            f"1.402->{fmt_dec(t0_caps['1.402'][0], 8)}, "
            f"1.403->{fmt_dec(t0_caps['1.403'][0], 8)}, "
            f"1.404125->{fmt_dec(t0_caps['1.404125'][0], 8)} (> 0.9067 > 0.906596)"
        )
        print(
            "[Gate 3] 4.18(a) Gaussian-buffer 8-dec cutoffs: "
            + ", ".join(f"{name}=0.{n8:08d}" for name, _, _, _, n8 in GAMES)
        )
        print(
            "[Gate 4] 4.18(e) elliptic cutoffs certified (gC sixth-moment 0.46112719 > 0.461 "
            f"in {leaves['gC']} Bernstein leaves; g80 MassNodes 0.39251814, sixth-moment "
            f"0.39609318 / 0.39611117)"
        )
        print(
            "[Gate 5] 4.18j purely-remote mid-t: 0.617688 / 0.61768891 (0.61399848 with 10^-3 "
            "reserve); 4.46: (A) 0.4203 / 0.42031536, (B) 0.4230 / 0.42309568"
        )
        print("ALL GATES PASSED (zero floats, zero asserts, negative controls verified).")


if __name__ == "__main__":
    run_all(verbose=True)
    sys.exit(0)
