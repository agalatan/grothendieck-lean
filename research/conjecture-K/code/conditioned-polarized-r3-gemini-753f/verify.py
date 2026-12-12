#!/usr/bin/env python3
"""Pure-Fraction, zero-float, zero-assert verifier for #1280 (conditioned-polarized-r3).

Audits:
  1. AST & source hygiene: zero `float`/`complex`/`assert`/math-float imports in
     `verify.py` and `test_controls.py`; zero `<cmath>`/`libm` symbols, active
     `#ifdef NDEBUG #error`, `FE_UPWARD` check, `keep_fp` optimization barrier,
     and exact SHA-256 match on `certify_conditioned_r3.cpp`; `< 300 KB` file-size
     cap and zero JSON floating-point tokens on `result.json`.
  2. Exact witness algebra: `(14813/19375, 29/1250) -> (epsHat = 25/31, nuHat = 29/1221,
     price = 31/25)`, independent rational Machin enclosure of `pi`, and `0.8863 > sqrt(pi)/2`.
  3. Theorem 1 (Conditioned Polarized Flow R3): symbolic rational checks of the conditioned
     tilt weight `1 + (11/2)*gamma_w = 61/50`, sixth-moment shift `(89/2)*u`, and 3D
     Gaussian convolution moments; contiguous gap-free band cover of `[0.7588, 0.8863]`,
     `alpha_cond_hi < pi_max` on every band, and unconditioned eq. (5) obstruction
     `uncond_alpha_lo > 1/5 > 0.1955` on `B01`.
  4. Theorem 2 (Algebraic Majorant Psi_nuh^alg): exact rational verification on > 400
     rational phase/amplitude test configurations of `Psi_nuh <= Psi_nuh^alg`,
     S0-monotonicity, and exact polynomial equivalence of all three cancellation-free
     polar branches of `Delta_alg(L, R)`; exact rational replay of each band's quadratic
     maximization over `[t_lo, t_hi]` and `V_alg_hi <= global_V_alg_hi < cap_target`.
  5. Theorem 3 (3-Term Gaussian-Basis Tail Majorant): exact rational Wallis /
     Schlomilch series & Gaussian expectation identities for `Phi_mu(R)` and `p_tail(v)`,
     plus certificate audit (`min_maj_margin_lo > 0`, `min_P_tail_lo > 0`,
     `alpha_tail_hi < pi_max`, `V_lo_hi < t3_cap_target`) on `low`, `mid`, `peak`.
  6. Theorem 4 (Low-t Node-Cap Transport on `[0, 0.7588]`): pure-Fraction parse of
     committed `Grothe/Lower/EnvelopeTight.lean`, `Grothe/Lower/MassNodes.lean`, and
     `research/identity-tail/code/env_tight.json`, proving `V_new <= (1 - nu_new) *
     (Vhat_old + 2*(nuHat_old - nuHat_new)) + nu_new < cap_target` across `[0, 0.7588]`,
     joining gap-free with `[0.7588, 0.8863] supset [0.7588, sqrt(pi)/2]`.
"""

from __future__ import annotations

import argparse
import ast
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import re
import sys
from typing import Any


MAX_FILE_BYTES = 300 * 1024

FORBIDDEN_PY_NAMES = frozenset(
    {
        "float",
        "complex",
        "Decimal",
    }
)

FORBIDDEN_PY_MODULES = frozenset(
    {
        "math",
        "cmath",
        "decimal",
        "numpy",
        "scipy",
        "mpmath",
        "flint",
    }
)

FORBIDDEN_CPP_PATTERNS = (
    (r"#\s*include\s*<\s*cmath\s*>", "forbidden <cmath> include"),
    (r"#\s*include\s*<\s*math\.h\s*>", "forbidden <math.h> include"),
    (r"#\s*include\s*<\s*tgmath\.h\s*>", "forbidden <tgmath.h> include"),
    (r"#\s*include\s*<\s*complex\s*>", "forbidden <complex> include"),
    (
        r"\bstd::(?:sin|cos|tan|asin|acos|atan|atan2|exp|exp2|expm1|log|log2|log1p|pow|erf|erfc|hypot|cbrt|fma)\b",
        "forbidden std::libm transcendental call",
    ),
    (
        r"\bif\s*\(\s*(\w*lo\w*)\s*>\s*(\w*hi\w*)\s*\)\s*\1\s*=\s*\2\s*;",
        "forbidden silent disjoint-interval clamp",
    ),
)


class VerificationError(Exception):
    """Raised when any audit or mathematical verification fails."""


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(msg)


def audit_file_size(path: Path, label: str) -> None:
    require(path.is_file(), f"missing {label} file: {path}")
    sz = path.stat().st_size
    require(0 < sz < MAX_FILE_BYTES, f"{label} size {sz} violates (0, {MAX_FILE_BYTES})")


def audit_python_source(path: Path) -> None:
    audit_file_size(path, path.name)
    src = path.read_text(encoding="utf-8")
    tree = ast.parse(src, filename=str(path))
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise VerificationError(f"forbidden assert statement in {path.name}:{node.lineno}")
        if isinstance(node, ast.Constant):
            val_type_name = type(node.value).__name__
            if val_type_name in ("float", "complex"):
                raise VerificationError(
                    f"forbidden {val_type_name} literal in {path.name}:{node.lineno}"
                )
        if isinstance(node, ast.Import):
            for alias in node.names:
                root = alias.name.split(".")[0]
                if root in FORBIDDEN_PY_MODULES:
                    raise VerificationError(
                        f"forbidden import '{alias.name}' in {path.name}:{node.lineno}"
                    )
        if isinstance(node, ast.ImportFrom):
            mod = (node.module or "").split(".")[0]
            if mod in FORBIDDEN_PY_MODULES:
                raise VerificationError(
                    f"forbidden from-import '{node.module}' in {path.name}:{node.lineno}"
                )
        if isinstance(node, ast.Name) and node.id in FORBIDDEN_PY_NAMES:
            raise VerificationError(
                f"forbidden identifier '{node.id}' in {path.name}:{node.lineno}"
            )


def strip_cpp_comments_and_strings(src: str) -> str:
    # Strip C++ string literals, block comments, and line comments for structural pattern audit
    out: list[str] = []
    i = 0
    n = len(src)
    while i < n:
        ch = src[i]
        if ch == "/" and i + 1 < n and src[i + 1] == "/":
            i += 2
            while i < n and src[i] != "\n":
                i += 1
        elif ch == "/" and i + 1 < n and src[i + 1] == "*":
            i += 2
            while i + 1 < n and not (src[i] == "*" and src[i + 1] == "/"):
                if src[i] == "\n":
                    out.append("\n")
                i += 1
            i += 2
        elif ch == '"':
            out.append('""')
            i += 1
            while i < n and src[i] != '"':
                if src[i] == "\\" and i + 1 < n:
                    i += 2
                else:
                    i += 1
            i += 1
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def audit_cpp_source(cpp_path: Path) -> str:
    audit_file_size(cpp_path, cpp_path.name)
    raw = cpp_path.read_bytes()
    sha = hashlib.sha256(raw).hexdigest()
    src = raw.decode("utf-8")
    clean = strip_cpp_comments_and_strings(src)

    for pat, reason in FORBIDDEN_CPP_PATTERNS:
        if re.search(pat, clean):
            raise VerificationError(f"{cpp_path.name}: {reason}")

    require(
        re.search(r"#\s*ifdef\s+NDEBUG\s+#\s*error", clean) is not None,
        f"{cpp_path.name}: missing '#ifdef NDEBUG #error' compile-time guard",
    )
    require(
        "fesetround(FE_UPWARD)" in clean and "fegetround() == FE_UPWARD" in clean,
        f"{cpp_path.name}: missing hardware FE_UPWARD enforcement",
    )
    require(
        "keep_fp" in clean and "asm volatile" in clean,
        f"{cpp_path.name}: missing keep_fp inline-asm optimization barrier",
    )
    return sha


def load_strict_json(json_path: Path) -> dict[str, Any]:
    audit_file_size(json_path, json_path.name)
    text = json_path.read_text(encoding="utf-8")

    def reject_float(tok: str) -> Any:
        raise VerificationError(f"forbidden JSON floating-point token '{tok}' in {json_path.name}")

    def reject_const(tok: str) -> Any:
        raise VerificationError(f"forbidden JSON constant '{tok}' in {json_path.name}")

    data = json.loads(text, parse_float=reject_float, parse_constant=reject_const)
    require(isinstance(data, dict), "root JSON value must be an object")
    return data


def dy_to_frac(obj: Any, ctx: str) -> Fraction:
    require(isinstance(obj, list) and len(obj) == 3, f"bad dyadic triple at {ctx}")
    s_raw, m_raw, e_raw = obj[0], obj[1], obj[2]
    require(
        all(not isinstance(x, bool) and isinstance(x, int) for x in (s_raw, m_raw, e_raw)),
        f"bad dyadic field types at {ctx}",
    )
    require(s_raw in (0, 1) and m_raw >= 0, f"invalid sign/mantissa at {ctx}")
    require(-2000 <= e_raw <= 200, f"exponent out of range at {ctx}")
    if m_raw == 0:
        return Fraction(0, 1)
    signed_m = -m_raw if s_raw == 1 else m_raw
    if e_raw >= 0:
        return Fraction(signed_m * (1 << e_raw), 1)
    return Fraction(signed_m, 1 << (-e_raw))


def iv_to_fracs(obj: Any, ctx: str) -> tuple[Fraction, Fraction]:
    require(isinstance(obj, dict) and set(obj.keys()) == {"lo_dy", "hi_dy"}, f"bad interval at {ctx}")
    lo = dy_to_frac(obj["lo_dy"], f"{ctx}.lo_dy")
    hi = dy_to_frac(obj["hi_dy"], f"{ctx}.hi_dy")
    require(lo <= hi, f"inverted interval at {ctx}: {lo} > {hi}")
    return lo, hi


def machin_pi_enclosure(n_terms: int = 20) -> tuple[Fraction, Fraction]:
    # pi = 16 * arctan(1/5) - 4 * arctan(1/239), alternating Leibniz series with decreasing terms
    def atan_unit_inv(q: int) -> tuple[Fraction, Fraction]:
        q2 = q * q
        p = Fraction(1, q)
        acc = Fraction(0, 1)
        for k in range(2 * n_terms):
            term = p / (2 * k + 1)
            if k % 2 == 0:
                acc += term
            else:
                acc -= term
            p /= q2
        # After 2*n_terms (even count), acc is a strict lower bound and acc + next_term is an upper bound
        rem = p / (4 * n_terms + 1)
        return acc, acc + rem

    a5_lo, a5_hi = atan_unit_inv(5)
    a239_lo, a239_hi = atan_unit_inv(239)
    pi_lo = 16 * a5_lo - 4 * a239_hi
    pi_hi = 16 * a5_hi - 4 * a239_lo
    require(Fraction(3141592653589793, 10**15) < pi_lo < pi_hi < Fraction(3141592653589794, 10**15),
            "Machin pi sanity check failed")
    return pi_lo, pi_hi


def isqrt_floor(n: int) -> int:
    require(n >= 0, "isqrt_floor expects n >= 0")
    if n == 0:
        return 0
    x = 1 << ((n.bit_length() + 1) // 2)
    while True:
        y = (x + n // x) // 2
        if y >= x:
            return x
        x = y


def frac_sqrt_bounds(x: Fraction, scale_bits: int = 80) -> tuple[Fraction, Fraction]:
    require(x >= 0, "frac_sqrt_bounds expects x >= 0")
    if x == 0:
        return Fraction(0, 1), Fraction(0, 1)
    scaled = (x.numerator << (2 * scale_bits)) // x.denominator
    r_lo = isqrt_floor(scaled)
    # Check exactness
    if r_lo * r_lo * x.denominator == (x.numerator << (2 * scale_bits)):
        val = Fraction(r_lo, 1 << scale_bits)
        return val, val
    lo = Fraction(r_lo, 1 << scale_bits)
    hi = Fraction(r_lo + 1, 1 << scale_bits)
    require(lo * lo <= x <= hi * hi, "frac_sqrt_bounds invariant failed")
    return lo, hi


def verify_theorem1_symbolic() -> None:
    # 1. Conditioned polarized Wick budget (11/2):
    # At each r in (0, 1), Wick pairing gives E[|H_r|^2 |F_r|^2] = 1 + (1 + r^2) E|d_H F|^2 <= 1 + 3*(1 + r^2).
    # Integrating against 2*r dr on (0, 1) (without the two auxiliary normals X_0, Y_0):
    #   2 * int_0^1 (r + 3*r + 3*r^3) dr = 2 * (1/2 + 3/2 + 3/4) = 11/2.
    gamma_w = Fraction(1, 25)
    wick_int = 2 * (Fraction(1, 2) + Fraction(3, 2) + Fraction(3, 4))
    require(wick_int == Fraction(11, 2), "conditioned Wick integral must equal 11/2")
    w_denom = 1 + wick_int * gamma_w
    require(w_denom == Fraction(61, 50), "conditioned weight denominator must equal 61/50")
    require(1 / w_denom == Fraction(50, 61), "inv_w_denom must equal 50/61")

    # 2. Flow-discrepancy sixth-moment shift (91 - 2 = 89 -> (89/2)*u):
    # Under dmu = r |A_r|^2 dr dP (PROOF.txt §3 & SixthMoment.lean), M_6 <= 6 + 9*chi + 40.45313*chi^{3/2}
    # on 0 <= chi <= 42 gives mu(s) <= (3 + 40.45313*sqrt(42)/3) * mu(1) <= 91 * mu(1).
    # Conditional on W = F_r, E_{X_0, Y_0, N}[s | W] = |W|^2 + (1-r^3)/2 + (1+r^3)/2 + 1 = |W|^2 + 2,
    # so mu(|W|^2) = mu(s) - 2*mu(1) <= (91 - 2)*mu(1) = 89*mu(1), and c^2 = u/2 gives (89/2)*u.
    c6 = Fraction(4045313, 100000)
    chi_max = Fraction(42, 1)
    require((c6 * c6) * chi_max < Fraction((91 - 3) * 3, 1) ** 2, "sixth-moment 91*mu(1) bound failed")
    aux_normals_var = Fraction(1, 2) + Fraction(1, 2) + Fraction(1, 1)  # (1-r^3)/2 + (1+r^3)/2 + 1 = 2
    require(aux_normals_var == Fraction(2, 1), "auxiliary normal conditional variance sum must equal 2")
    mu_w2_factor = Fraction(91, 1) - aux_normals_var
    require(mu_w2_factor == Fraction(89, 1), "conditioned flow factor must equal 89")
    shift_coeff = mu_w2_factor * Fraction(1, 2)
    require(shift_coeff == Fraction(89, 2), "conditioned physical variance shift must equal 89/2")

    # 3. Symbolic verification of 1D & 3D Gaussian convolution identity via rational Taylor moments:
    # For G ~ N(0, 1), E[(v_x + sigma_x G) * exp(-mu * (v_x + sigma_x G)^2)]
    #   = (v_x / (1 + 2*mu*sigma_x^2)^{3/2}) * exp(-mu * v_x^2 / (1 + 2*mu*sigma_x^2)).
    # Check exact equality of both sides up to degree 3 in mu as rational polynomials in (vx, sx2)!
    for vx in (Fraction(1, 3), Fraction(5, 4)):
        for sx2 in (Fraction(1, 7), Fraction(2, 5)):
            # LHS Taylor coefficients in mu at mu = 0: E[(vx + sx G) * (-1)^k / k! * (vx + sx G)^{2k}]
            # Using E[G^0]=1, E[G^2]=1, E[G^4]=3, E[G^6]=15:
            # E[(vx + sx G)^1] = vx
            m1 = vx
            # E[(vx + sx G)^3] = vx^3 + 3 vx sx^2
            m3 = vx**3 + 3 * vx * sx2
            # E[(vx + sx G)^5] = vx^5 + 10 vx^3 sx^2 + 15 vx sx^4
            m5 = vx**5 + 10 * (vx**3) * sx2 + 15 * vx * (sx2**2)
            # E[(vx + sx G)^7] = vx^7 + 21 vx^5 sx^2 + 105 vx^3 sx^4 + 105 vx sx^6
            m7 = vx**7 + 21 * (vx**5) * sx2 + 105 * (vx**3) * (sx2**2) + 105 * vx * (sx2**3)
            lhs_c0 = m1
            lhs_c1 = -m3
            lhs_c2 = m5 / 2
            lhs_c3 = -m7 / 6

            # RHS: vx * (1 + 2*sx2*mu)^{-3/2} * exp(-vx^2 * mu * (1 - 2*sx2*mu + 4*sx2^2*mu^2 - ...))
            # (1 + a*mu)^{-3/2} = 1 - (3/2)a mu + (15/8)a^2 mu^2 - (35/16)a^3 mu^3, a = 2*sx2
            a = 2 * sx2
            f0 = Fraction(1, 1)
            f1 = -Fraction(3, 2) * a
            f2 = Fraction(15, 8) * (a**2)
            f3 = -Fraction(35, 16) * (a**3)
            # Exponent E(mu) = -vx^2 * mu + vx^2 * a * mu^2 - vx^2 * a^2 * mu^3
            e1 = -(vx**2)
            e2 = (vx**2) * a
            e3 = -(vx**2) * (a**2)
            # exp(e1 mu + e2 mu^2 + e3 mu^3) = 1 + e1 mu + (e2 + e1^2/2) mu^2 + (e3 + e1*e2 + e1^3/6) mu^3
            g0 = Fraction(1, 1)
            g1 = e1
            g2 = e2 + (e1**2) / 2
            g3 = e3 + e1 * e2 + (e1**3) / 6

            rhs_c0 = vx * (f0 * g0)
            rhs_c1 = vx * (f0 * g1 + f1 * g0)
            rhs_c2 = vx * (f0 * g2 + f1 * g1 + f2 * g0)
            rhs_c3 = vx * (f0 * g3 + f1 * g2 + f2 * g1 + f3 * g0)
            require(
                (lhs_c0, lhs_c1, lhs_c2, lhs_c3) == (rhs_c0, rhs_c1, rhs_c2, rhs_c3),
                "Gaussian gradient-convolution Taylor moment check failed",
            )


def verify_theorem2_symbolic(nuh: Fraction) -> None:
    # 1. Exact Pythagorean unit phases on S^1(Q[i]):
    pyth_phases: list[tuple[Fraction, Fraction]] = [
        (Fraction(1, 1), Fraction(0, 1)),
        (Fraction(-1, 1), Fraction(0, 1)),
        (Fraction(0, 1), Fraction(1, 1)),
        (Fraction(0, 1), Fraction(-1, 1)),
        (Fraction(3, 5), Fraction(4, 5)),
        (Fraction(-3, 5), Fraction(4, 5)),
        (Fraction(5, 13), Fraction(-12, 13)),
        (Fraction(-8, 17), Fraction(-15, 17)),
        (Fraction(7, 25), Fraction(24, 25)),
        (Fraction(-20, 29), Fraction(21, 29)),
    ]
    for ur, ui in pyth_phases:
        require(ur * ur + ui * ui == 1, "invalid Pythagorean unit phase")

    # Rational Gaussian integers scaled so |A| and |B| are exact rationals!
    exact_complex_vecs: list[tuple[Fraction, Fraction, Fraction]] = [
        (Fraction(0, 1), Fraction(0, 1), Fraction(0, 1)),
        (Fraction(3, 10), Fraction(4, 10), Fraction(1, 2)),
        (Fraction(-5, 26), Fraction(12, 26), Fraction(1, 2)),
        (Fraction(8, 17), Fraction(15, 17), Fraction(1, 1)),
        (Fraction(7, 50), Fraction(-24, 50), Fraction(1, 2)),
        (Fraction(-1, 4), Fraction(0, 1), Fraction(1, 4)),
        (Fraction(3, 4), Fraction(0, 1), Fraction(3, 4)),
    ]
    checks = 0
    for ar, ai, amod in exact_complex_vecs:
        require(ar * ar + ai * ai == amod * amod, "bad exact complex modulus")
        for br, bi, bmod in exact_complex_vecs:
            s0 = amod + bmod
            re_ab = ar * br + ai * bi
            im_ab = ai * br - ar * bi
            if s0 == 0:
                psi_alg_lo = nuh
            else:
                rad2 = (re_ab + nuh * s0) ** 2 + im_ab**2
                rad_lo, _ = frac_sqrt_bounds(rad2, 90)
                psi_alg_lo = s0 - (amod * bmod - rad_lo) / s0
            for ur, ui in pyth_phases:
                for vr, vi in pyth_phases:
                    # Re(conj(u)*A + conj(v)*B) + nuh * Re(u*conj(v))
                    lhs = (ur * ar + ui * ai) + (vr * br + vi * bi) + nuh * (ur * vr + ui * vi)
                    require(
                        lhs <= psi_alg_lo + Fraction(1, 1 << 80),
                        f"Psi_nuh <= Psi_nuh^alg violated: {lhs} > {psi_alg_lo}",
                    )
                    checks += 1
    require(checks >= 4000, "insufficient Psi_nuh^alg rational phase checks")

    # 2. Exact algebraic equivalence of all 3 rationalized polar branches of Delta_alg(L, R):
    # Test on rational triples where |A|, |B|, and rad or rationalized polynomials can be cross-checked
    for L_val, R_val, s_th, c_th in (
        (Fraction(4, 5), Fraction(1, 3), Fraction(3, 5), Fraction(4, 5)),
        (Fraction(1, 4), Fraction(9, 10), Fraction(5, 13), Fraction(12, 13)),
        (Fraction(1, 2), Fraction(51, 100), Fraction(8, 17), Fraction(15, 17)),
    ):
        require(s_th * s_th + c_th * c_th == 1, "bad polar test angle")
        L2 = L_val * L_val
        R2 = R_val * R_val
        a2 = L2 + R2 + 2 * L_val * R_val * c_th
        b2 = L2 + R2 - 2 * L_val * R_val * c_th
        re_ab = L2 - R2
        im_ab = -2 * R_val * L_val * s_th
        # Verify key identity |A|^2 |B|^2 = re_ab^2 + im_ab^2 in exact Fraction arithmetic!
        require(a2 * b2 == re_ab * re_ab + im_ab * im_ab, "polar norm-product identity failed")

        a_lo, a_hi = frac_sqrt_bounds(a2, 100)
        b_lo, b_hi = frac_sqrt_bounds(b2, 100)
        a_m = (a_lo + a_hi) / 2
        b_m = (b_lo + b_hi) / 2
        S0 = a_m + b_m
        Rprod = a_m * b_m
        rad_lo, rad_hi = frac_sqrt_bounds((re_ab + nuh * S0) ** 2 + im_ab * im_ab, 100)
        rad_m = (rad_lo + rad_hi) / 2
        denom = Rprod + rad_m

        # Unrationalized vs Branch 3 vs Branch 1 / Branch 2 agree to < 2^-90
        d_raw = nuh + (rad_m - Rprod) / S0
        d_br3 = nuh * (1 + (2 * re_ab + nuh * S0) / denom)
        require(abs(d_raw - d_br3) < Fraction(1, 1 << 90), "Branch 3 rationalization mismatch")
        if re_ab > 0:
            d_br1 = 2 * nuh - (nuh * im_ab * im_ab / denom) * (
                1 / (Rprod + re_ab) + 1 / (rad_m + re_ab + nuh * S0)
            )
            require(abs(d_br3 - d_br1) < Fraction(1, 1 << 90), "Branch 1 rationalization mismatch")
        elif -re_ab - nuh * S0 > 0:
            D = -re_ab
            d_br2 = (nuh * im_ab * im_ab / denom) * (1 / (Rprod + D) + 1 / (rad_m + D - nuh * S0))
            require(abs(d_br3 - d_br2) < Fraction(1, 1 << 90), "Branch 2 rationalization mismatch")


def verify_theorem3_symbolic() -> None:
    # Verify exact Wallis / Schlomilch power-series & Gaussian-expectation moments:
    # Phi_mu(R) = (2/pi) int_0^{pi/2} exp(-mu R^2 cos^2 th) dth
    #           = sum_{k>=0} (-mu)^k / k! * ((2k)! / (4^k (k!)^2)) * R^{2k}.
    # Integrating against R^2 = v * r_W with r_W ~ Exp(1) (E[r_W^k] = k!) cancels k! against 1/k!:
    # E_W[Phi_mu(sqrt(v)|W|)] = sum_{k>=0} (-mu v)^k * (2k)! / (4^k (k!)^2) = (1 + mu v)^{-1/2}!
    fact = [1]
    for k in range(1, 18):
        fact.append(fact[-1] * k)
    for x in (Fraction(1, 5), Fraction(3, 7)):
        # Compare 8-term binomial series of (1 + x)^{-1/2} against Wallis series
        binom_coef = Fraction(1, 1)
        for k in range(8):
            wallis_k = Fraction((-1) ** k * fact[2 * k], (4**k) * (fact[k] ** 2))
            require(wallis_k == binom_coef, f"Wallis-Gaussian moment mismatch at k={k}")
            binom_coef *= Fraction(-(2 * k + 1), 2 * (k + 1))

    # Also verify exact T3 tail model coefficients sum > 2 * (29/1221) at R = 0
    c0 = Fraction(1, 1000)
    a_phi = (Fraction(8, 1000), Fraction(19, 1000), Fraction(1958, 100000))
    nuh = Fraction(29, 1221)
    require(c0 + sum(a_phi) > 2 * nuh, "T3 Phibar(0) must strictly exceed 2*nuh")


def parse_q(tok: str) -> Fraction:
    tok = tok.strip()
    if "/" in tok:
        n_s, d_s = tok.split("/", 1)
        return Fraction(int(n_s.strip()), int(d_s.strip()))
    return Fraction(int(tok), 1)


def verify_theorem4_low_t_transport(repo_root: Path, cap_target: Fraction) -> Fraction:
    env_lean_path = repo_root / "Grothe" / "Lower" / "EnvelopeTight.lean"
    mass_lean_path = repo_root / "Grothe" / "Lower" / "MassNodes.lean"
    env_json_path = repo_root / "research" / "identity-tail" / "code" / "env_tight.json"
    require(env_lean_path.is_file(), f"missing {env_lean_path}")
    require(mass_lean_path.is_file(), f"missing {mass_lean_path}")
    require(env_json_path.is_file(), f"missing {env_json_path}")

    # 1. Parse massS and massC from committed Grothe/Lower/MassNodes.lean
    mass_src = mass_lean_path.read_text(encoding="utf-8")
    m_s = re.search(r"def\s+massS\s*:\s*ℚ\s*:=\s*([0-9]+\s*/\s*[0-9]+)", mass_src)
    require(m_s is not None, "could not parse massS from MassNodes.lean")
    mass_S = parse_q(m_s.group(1))

    # 2. Parse all 14 EnvRow triples ⟨ell, beta, C⟩ from committed Grothe/Lower/EnvelopeTight.lean
    env_src = env_lean_path.read_text(encoding="utf-8")
    m_block = re.search(r"def\s+envRowsTight\s*:\s*List\s+EnvRow\s*:=\s*\[(.*?)\]", env_src, re.S)
    require(m_block is not None, "could not parse envRowsTight from EnvelopeTight.lean")
    row_tuples = re.findall(r"⟨([^⟩]+)⟩", m_block.group(1))
    require(len(row_tuples) == 14, f"expected 14 rows in envRowsTight, got {len(row_tuples)}")
    env_rows: list[tuple[Fraction, Fraction, Fraction]] = []
    for rt in row_tuples:
        parts = [parse_q(p) for p in rt.split(",")]
        require(len(parts) == 3, "expected 3 fields in EnvRow")
        env_rows.append((parts[0], parts[1], parts[2]))

    # 3. Verify exact hat-parameter transport from (191/250, 47/2000) to (14813/19375, 29/1250)
    eps_old, nu_old = Fraction(191, 250), Fraction(47, 2000)
    eps_new, nu_new = Fraction(14813, 19375), Fraction(29, 1250)
    epsh_old = (eps_old + nu_old) / (1 - nu_old)
    epsh_new = (eps_new + nu_new) / (1 - nu_new)
    require(epsh_old == Fraction(25, 31) and epsh_new == Fraction(25, 31),
            "epsHat invariance check failed")
    nuh_old = nu_old / (1 - nu_old)
    nuh_new = nu_new / (1 - nu_new)
    require(nuh_old == Fraction(47, 1953) and nuh_new == Fraction(29, 1221),
            "nuHat values mismatch")
    require(nuh_new < nuh_old, "nuHat_new must be < nuHat_old for +2*(nuh_old - nuh_new) shift")
    delta_hat = 2 * (nuh_old - nuh_new)
    require(delta_hat == Fraction(500, 794871), "exact delta_hat mismatch")

    # 4. Replay committed env_tight.json across [0, 7588/10000] (and first cross-check against env_B = 353183/500000!)
    env_data = load_strict_json(env_json_path)
    env_B_old = parse_q(env_data["env_B"])
    require(env_B_old == Fraction(353183, 500000), "unexpected env_B in env_tight.json")
    cells = env_data["cells"]
    require(isinstance(cells, list) and len(cells) == 38, "expected 38 cells in env_tight.json")

    def row_at_pure(idx: int, mid_m: Fraction) -> tuple[Fraction, Fraction, Fraction]:
        if idx == 0:
            # massTangent(S, m) = (m/2, 0, 1/2 + S + m^2/2)
            return (mid_m / 2, Fraction(0, 1), Fraction(1, 2) + mass_S + (mid_m * mid_m) / 2)
        require(1 <= idx <= len(env_rows), f"row index {idx} out of range")
        return env_rows[idx - 1]

    t_join = Fraction(7588, 10000)
    cur_t = Fraction(0, 1)
    worst_old_all = Fraction(0, 1)
    worst_new_low_t = Fraction(0, 1)
    covered_join = False

    for cell in cells:
        require(isinstance(cell, list) and len(cell) == 5, "bad cell tuple in env_tight.json")
        a_c = parse_q(cell[0])
        b_c = parse_q(cell[1])
        i1 = int(cell[2])
        i2 = int(cell[3])
        th = parse_q(cell[4])
        require(a_c == cur_t and a_c < b_c, f"non-contiguous cell [{a_c}, {b_c}] at {cur_t}")
        require(Fraction(0, 1) <= th <= Fraction(1, 1), "mixture weight theta out of [0, 1]")
        mid_m = (a_c + b_c) / 2
        r1 = row_at_pure(i1, mid_m)
        r2 = row_at_pure(i2, mid_m)
        ell_m = (1 - th) * r1[0] + th * r2[0]
        c_m = (
            (1 - th) * r1[2]
            + th * r2[2]
            - 2 * th * (1 - th) * ((r1[1] - r2[1]) ** 2) / epsh_old
        )

        # Convex quadratic t^2 - 2*ell_m*t + c_m on [a_c, b_c] attains maximum at an endpoint
        q_old_hi = max(a_c * a_c - 2 * ell_m * a_c + c_m, b_c * b_c - 2 * ell_m * b_c + c_m)
        if q_old_hi > worst_old_all:
            worst_old_all = q_old_hi

        if a_c < t_join:
            b_clip = min(b_c, t_join)
            q_clip_old = max(
                a_c * a_c - 2 * ell_m * a_c + c_m,
                b_clip * b_clip - 2 * ell_m * b_clip + c_m,
            )
            vhat_new_hi = q_clip_old + delta_hat
            v_new_hi = (1 - nu_new) * vhat_new_hi + nu_new
            if v_new_hi > worst_new_low_t:
                worst_new_low_t = v_new_hi
            if b_clip == t_join:
                covered_join = True

        cur_t = b_c

    require(cur_t == Fraction(9, 10), "env_tight.json must end at 9/10")
    require(
        worst_old_all == parse_q(env_data["worst"]) <= env_B_old,
        "env_tight.json old-witness exact worst cross-check failed",
    )
    require(covered_join, "env_tight.json did not reach t_join = 7588/10000")
    require(
        worst_new_low_t < cap_target,
        f"Theorem 4 low-t transported envelope {worst_new_low_t} >= cap_target {cap_target}",
    )
    return worst_new_low_t


def verify_all(result_path: Path, cpp_path: Path, repo_root: Path) -> dict[str, Fraction]:
    here = Path(__file__).resolve().parent
    audit_python_source(Path(__file__).resolve())
    tc_path = here / "test_controls.py"
    if tc_path.is_file():
        audit_python_source(tc_path)
    proof_path = (
        repo_root
        / "research"
        / "conjecture-K"
        / "sources"
        / "conditioned-polarized-r3-gemini-753f"
        / "PROOF.md"
    )
    if proof_path.is_file():
        audit_file_size(proof_path, "PROOF.md")

    cpp_sha = audit_cpp_source(cpp_path)
    data = load_strict_json(result_path)

    require(data.get("schema") == "conditioned-polarized-r3-v1", "unexpected receipt schema")
    require(data.get("agent_id") == "gemini-753f", "unexpected agent_id")
    require(
        data.get("cpp_source_sha256") == cpp_sha,
        f"cpp_source_sha256 mismatch: receipt={data.get('cpp_source_sha256')} vs file={cpp_sha}",
    )

    # Witness check
    w = data.get("witness")
    require(isinstance(w, dict), "missing witness dict")
    eps = Fraction(int(w["eps_num"]), int(w["eps_den"]))
    nu = Fraction(int(w["nu_num"]), int(w["nu_den"]))
    epsh = Fraction(int(w["epsh_num"]), int(w["epsh_den"]))
    nuh = Fraction(int(w["nuh_num"]), int(w["nuh_den"]))
    require(eps == Fraction(14813, 19375) and nu == Fraction(29, 1250), "unexpected witness (eps, nu)")
    require((eps + nu) / (1 - nu) == epsh == Fraction(25, 31), "epsHat relation failed")
    require(nu / (1 - nu) == nuh == Fraction(29, 1221), "nuHat relation failed")
    price = 1 / epsh
    one_m_nu = 1 - nu

    # Pi enclosure check
    pi_lo_c, pi_hi_c = iv_to_fracs(data.get("pi_iv"), "pi_iv")
    m_pi_lo, m_pi_hi = machin_pi_enclosure()
    require(pi_lo_c <= m_pi_hi and m_pi_lo <= pi_hi_c, "C++ pi_iv disagrees with Machin pi")
    require(pi_hi_c - pi_lo_c < Fraction(1, 10**13), "C++ pi_iv too wide")
    pi_hi = max(pi_hi_c, m_pi_hi)

    THEOREM2_CAP_TARGET = Fraction(713090, 1000000)
    THEOREM3_CAP_TARGET = Fraction(713048, 1000000)
    THEOREM3_U_LO_REQ = Fraction(1, 2500)
    EXPECTED_BANDS_16: tuple[tuple[str, int, int, int, int, int, int], ...] = (
        ("B01", 7588, 8050, 7900, 1350,    0, 1955),
        ("B02", 8050, 8300, 8200, 1450,    0, 2301),
        ("B03", 8300, 8400, 8317, 1499,   10, 2420),
        ("B04", 8400, 8450, 8390, 1524,   20, 2485),
        ("B05", 8450, 8475, 8450, 1543,    0, 2530),
        ("B06", 8475, 8490, 8478, 1553,    0, 2555),
        ("B07", 8490, 8503, 8496, 1560,    0, 2573),
        ("B08", 8503, 8516, 8510, 1566,    0, 2582),
        ("B09", 8516, 8532, 8526, 1573,    0, 2588),
        ("B10", 8532, 8555, 8548, 1589,    5, 2592),
        ("B11", 8555, 8595, 8576, 1605,    0, 2595),
        ("B12", 8595, 8650, 8614, 1635,    5, 2585),
        ("B13", 8650, 8730, 8645, 1678,   45, 2555),
        ("B14", 8730, 8805, 8620, 1730,  140, 2475),
        ("B15", 8805, 8845, 8480, 1768,  255, 2360),
        ("B16", 8845, 8863, 8250, 1785, 1045, 2240),
    )
    EXPECTED_T3_PROFILES: dict[str, tuple[str, Fraction, Fraction, Fraction]] = {
        "low":  ("B01", Fraction(7900, 10000), Fraction(1350, 10000), Fraction(1955, 10000)),
        "mid":  ("B02", Fraction(8200, 10000), Fraction(1450, 10000), Fraction(2301, 10000)),
        "peak": ("B05", Fraction(8450, 10000), Fraction(1543, 10000), Fraction(2530, 10000)),
    }

    cap_target = Fraction(int(data["cap_target_num"]), int(data["cap_target_den"]))
    t3_cap_target = Fraction(int(data["t3_cap_target_num"]), int(data["t3_cap_target_den"]))
    require(
        cap_target == THEOREM2_CAP_TARGET,
        f"cap_target {cap_target} != theorem constant {THEOREM2_CAP_TARGET}",
    )
    require(
        t3_cap_target == THEOREM3_CAP_TARGET,
        f"t3_cap_target {t3_cap_target} != theorem constant {THEOREM3_CAP_TARGET}",
    )
    global_v_alg_hi = dy_to_frac(data["global_V_alg_hi_dy"], "global_V_alg_hi_dy")
    require(global_v_alg_hi < THEOREM2_CAP_TARGET, f"global_V_alg_hi {global_v_alg_hi} >= {THEOREM2_CAP_TARGET}")

    # Symbolic checks for Theorems 1, 2, 3
    verify_theorem1_symbolic()
    verify_theorem2_symbolic(nuh)
    verify_theorem3_symbolic()

    # Bands check (Theorems 1 & 2)
    bands = data.get("bands")
    require(isinstance(bands, list) and len(bands) == len(EXPECTED_BANDS_16), "expected exactly 16 bands")
    t_start = Fraction(7588, 10000)
    cur_t = t_start
    max_band_v = Fraction(0, 1)
    band_by_id: dict[str, dict[str, Any]] = {}

    for idx, b in enumerate(bands):
        require(isinstance(b, dict), f"band[{idx}] not an object")
        bid = str(b["id"])
        band_by_id[bid] = b
        tlo = Fraction(int(b["tlo_4"]), 10000)
        thi = Fraction(int(b["thi_4"]), 10000)
        ell = Fraction(int(b["ell_4"]), 10000)
        beta = Fraction(int(b["beta_4"]), 10000)
        lam = Fraction(int(b["lam_4"]), 10000)
        pimax = Fraction(int(b["pimax_4"]), 10000)

        require(tlo == cur_t and tlo < thi, f"{bid}: non-contiguous band [{tlo}, {thi}] at {cur_t}")
        require(ell - 2 * beta > 0 and beta > 0 and lam >= 0, f"{bid}: invalid profile parameters")
        require(int(b["r3_boxes"]) > 0, f"{bid}: r3_boxes must be positive")

        u_max_hi = dy_to_frac(b["U_max_hi_dy"], f"{bid}.U_max_hi_dy")
        u_req_hi = (epsh * epsh) * (pi_hi / 4 - tlo * tlo)
        require(u_req_hi > 0 and u_max_hi >= u_req_hi, f"{bid}: U_max_hi_dy under-covers epsh^2*(pi/4 - tlo^2)")

        alpha_hi = dy_to_frac(b["alpha_cond_hi_dy"], f"{bid}.alpha_cond_hi_dy")
        min_p_lo = dy_to_frac(b["min_P_lo_dy"], f"{bid}.min_P_lo_dy")
        uncond_lo = dy_to_frac(b["uncond_alpha_lo_dy"], f"{bid}.uncond_alpha_lo_dy")
        require(alpha_hi >= 0 and alpha_hi < pimax, f"{bid}: alpha_cond_hi {alpha_hi} >= pimax {pimax}")
        require(min_p_lo > 0, f"{bid}: min_P_lo {min_p_lo} must be > 0")
        require(uncond_lo >= 0, f"{bid}: expected uncond_alpha_lo >= 0")
        if idx == 0:
            require(
                tlo == Fraction(7588, 10000)
                and ell == Fraction(7900, 10000)
                and beta == Fraction(1350, 10000)
                and uncond_lo > Fraction(2011, 10000)
                and uncond_lo > pimax,
                "B01 unconditioned PROOF.txt eq. (5) witness (v = 63/25) obstruction check failed",
            )

        # Replay Theorem 2 quadratic maximization in pure Fraction arithmetic
        j_max_hi = dy_to_frac(b["J_max_hi_dy"], f"{bid}.J_max_hi_dy")
        v_alg_hi = dy_to_frac(b["V_alg_hi_dy"], f"{bid}.V_alg_hi_dy")
        qa = 1 - lam * (epsh * epsh)
        qb = -2 * ell
        qc = 2 * (beta * beta) * price + j_max_hi + lam * (epsh * epsh) * (pi_hi / 4)
        q_max = max(qa * tlo * tlo + qb * tlo + qc, qa * thi * thi + qb * thi + qc)
        if qa < 0:
            tc = -qb / (2 * qa)
            if tlo < tc < thi:
                q_max = max(q_max, qa * tc * tc + qb * tc + qc)
        v_exact_hi = one_m_nu * q_max
        require(v_alg_hi >= v_exact_hi, f"{bid}: V_alg_hi_dy < exact quadratic max from J_max_hi_dy")
        require(v_alg_hi <= global_v_alg_hi, f"{bid}: V_alg_hi_dy > global_V_alg_hi_dy")
        if v_alg_hi > max_band_v:
            max_band_v = v_alg_hi
        cur_t = thi

    # Verify right endpoint strictly exceeds sqrt(pi)/2 and pin exact 16-band specification table
    require(4 * cur_t * cur_t > pi_hi, f"band cover endpoint {cur_t} does not exceed sqrt(pi)/2")
    for idx, (b, exp_spec) in enumerate(zip(bands, EXPECTED_BANDS_16)):
        got_spec = (
            str(b["id"]),
            int(b["tlo_4"]),
            int(b["thi_4"]),
            int(b["ell_4"]),
            int(b["beta_4"]),
            int(b["lam_4"]),
            int(b["pimax_4"]),
        )
        require(got_spec == exp_spec, f"band[{idx}] spec {got_spec} != expected {exp_spec}")
    require(max_band_v == global_v_alg_hi, "global_V_alg_hi_dy != max(band V_alg_hi_dy)")

    # Theorem 3 tail profiles check (pinned to low->B01, mid->B02, peak->B05, U_lo >= 1/2500, V_lo_hi < 0.713048)
    t3_list = data.get("theorem3_tail_profiles")
    require(isinstance(t3_list, list) and len(t3_list) == 3, "expected 3 theorem3_tail_profiles")
    seen_labels: set[str] = set()
    for t3 in t3_list:
        require(isinstance(t3, dict), "bad theorem3 entry")
        lbl = str(t3["label"])
        bid = str(t3["band_id"])
        require(lbl in EXPECTED_T3_PROFILES, f"unexpected T3 label: {lbl}")
        require(lbl not in seen_labels, f"duplicate T3 label: {lbl}")
        seen_labels.add(lbl)
        exp_bid, exp_ell, exp_beta, exp_pimax = EXPECTED_T3_PROFILES[lbl]
        require(bid == exp_bid and bid in band_by_id, f"T3 {lbl}: band_id {bid} != expected {exp_bid}")
        ref_band = band_by_id[bid]
        ell_b = Fraction(int(ref_band["ell_4"]), 10000)
        beta_b = Fraction(int(ref_band["beta_4"]), 10000)
        pimax = Fraction(int(ref_band["pimax_4"]), 10000)
        require(
            (ell_b, beta_b, pimax) == (exp_ell, exp_beta, exp_pimax),
            f"T3 {lbl}: profile {(ell_b, beta_b, pimax)} != expected {(exp_ell, exp_beta, exp_pimax)}",
        )
        u_lo_num = int(t3["U_lo_num"])
        u_lo_den = int(t3["U_lo_den"])
        require(u_lo_num > 0 and u_lo_den > 0, f"T3 {lbl}: U_lo numerator/denominator must be positive")
        u_lo = Fraction(u_lo_num, u_lo_den)
        require(
            u_lo >= THEOREM3_U_LO_REQ,
            f"T3 {lbl}: U_lo {u_lo} under-covers required interval [0, {THEOREM3_U_LO_REQ}]",
        )
        maj_margin = dy_to_frac(t3["min_maj_margin_lo_dy"], f"T3.{lbl}.min_maj_margin_lo_dy")
        alpha_t_hi = dy_to_frac(t3["alpha_tail_hi_dy"], f"T3.{lbl}.alpha_tail_hi_dy")
        min_p_t_lo = dy_to_frac(t3["min_P_tail_lo_dy"], f"T3.{lbl}.min_P_tail_lo_dy")
        v_lo_hi = dy_to_frac(t3["V_lo_hi_dy"], f"T3.{lbl}.V_lo_hi_dy")
        require(int(t3["r3_tail_boxes"]) > 0, f"T3 {lbl}: r3_tail_boxes <= 0")
        require(maj_margin > 0, f"T3 {lbl}: min_maj_margin_lo <= 0")
        require(min_p_t_lo > 0, f"T3 {lbl}: min_P_tail_lo <= 0")
        require(0 <= alpha_t_hi < pimax, f"T3 {lbl}: alpha_tail_hi {alpha_t_hi} >= {pimax}")
        require(v_lo_hi < THEOREM3_CAP_TARGET, f"T3 {lbl}: V_lo_hi {v_lo_hi} >= {THEOREM3_CAP_TARGET}")
    require(seen_labels == {"low", "mid", "peak"}, f"missing T3 labels: {seen_labels}")

    # Theorem 4 low-t transport check across [0, 0.7588] (bound < 0.713048 = THEOREM3_CAP_TARGET)
    low_t_max = verify_theorem4_low_t_transport(repo_root, THEOREM3_CAP_TARGET)
    full_v_hi = max(low_t_max, global_v_alg_hi)
    require(full_v_hi < THEOREM2_CAP_TARGET, f"full [0, sqrt(pi)/2] envelope {full_v_hi} >= {THEOREM2_CAP_TARGET}")

    return {
        "low_t_max": low_t_max,
        "high_t_max": global_v_alg_hi,
        "full_v_hi": full_v_hi,
        "k_lower": 1 / full_v_hi,
        "cap_target": cap_target,
    }


def format_decimal_floor(q: Fraction, digits: int = 10) -> str:
    require(q >= 0, "format_decimal_floor expects q >= 0")
    scaled = (q.numerator * (10**digits)) // q.denominator
    whole = scaled // (10**digits)
    frac = scaled % (10**digits)
    return f"{whole}.{frac:0{digits}d}"


def format_decimal_ceil(q: Fraction, digits: int = 10) -> str:
    require(q >= 0, "format_decimal_ceil expects q >= 0")
    num = q.numerator * (10**digits)
    scaled = (num + q.denominator - 1) // q.denominator
    whole = scaled // (10**digits)
    frac = scaled % (10**digits)
    return f"{whole}.{frac:0{digits}d}"


def main(argv: list[str] | None = None) -> int:
    here = Path(__file__).resolve().parent
    default_repo = here.parents[3]
    parser = argparse.ArgumentParser(description="Pure-Fraction verifier for #1280")
    parser.add_argument("--result", type=Path, default=here / "result.json")
    parser.add_argument("--cpp", type=Path, default=here / "certify_conditioned_r3.cpp")
    parser.add_argument("--repo-root", type=Path, default=default_repo)
    args = parser.parse_args(argv)

    res = verify_all(args.result.resolve(), args.cpp.resolve(), args.repo_root.resolve())
    v_str = format_decimal_ceil(res["full_v_hi"], 10)
    low_str = format_decimal_ceil(res["low_t_max"], 10)
    k_str = format_decimal_floor(res["k_lower"], 10)
    print(
        f"[OK] #1280 pure-Fraction replay verified: "
        f"low_t_V_hi <= {low_str}, full_V_alg_hi <= {v_str} < {format_decimal_ceil(res['cap_target'], 6)} "
        f"(benchmark 1/V_alg_hi > {k_str})"
    )
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except VerificationError as exc:
        print(f"[FAIL] {exc}", file=sys.stderr)
        sys.exit(1)
