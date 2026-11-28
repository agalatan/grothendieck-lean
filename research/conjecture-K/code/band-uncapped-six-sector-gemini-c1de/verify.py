#!/usr/bin/env python3
"""Zero-float, zero-assert exact rational verifier for Band-Uncapped Six-Sector Closure (#918).

Agent-ID: gemini-c1de. Closes #918, Refs #826, #436, #177.
Python 3 standard library only (`python3 -IB` and `python3 -IB -O` execute identical checks).
Zero floating-point literals, types, or operations; zero `assert` statements.

Verifies:
  1. Source & upstream integrity: SHA-256 and compile-time `#ifdef NDEBUG` guard of
     `certify_kernels_half_tilt.cpp`, plus SHA-256 and exact parameter matching against
     `profile-caps.json` (STATUS 3.3), `central_94_125_certificate.json` (STATUS 8.13(ii)),
     `all_sector_transfer_cert.json` (STATUS 7.5.13/KAST), and `cert_{peak,row7,row6}.json`
     (STATUS 7.5.17/KUOS).
  2. Exact rational continuum audit of `cert_kernels.json` across `peak`, `row7`, `row6`:
     - Binary64 outward-rounding regression controls (`tenth`, `inv24`).
     - Independent 220-bit rational cross-check of origin moments `(j(0), k_A(0), k_B(0))` via
       `J_0(a_i, b_i)` and centered ratio positivity `k_B^(i)(0) / k_A^(i)(0) > rho_i` (STATUS 7.1.6).
     - Strict dyadic v-node ordering `0 = v_0 < ... < v_M = 25`, positivity, monotone overlap,
       and exact rational convex-wedge upper bounds on `k_B^(i)(v) - rho_i k_A^(i)(v)` (using
       complete monotonicity of `k_A, k_B`, STATUS 2.7):
         * `peak`: `0 <= k_B - (5053/10000) k_A < 7/1000`   => `||e^(peak)(q)||_2 <= (7/2000) sqrt(u)`
           (independent Arb-free re-proof of STATUS 7.1.4 & 7.1.6)
         * `row7`: `0 <= k_B - (5067/10000) k_A < 22/3125`  => `||e^(row7)(q)||_2 <= (11/3125) sqrt(u)`
           (24.1x sharper than 0.084839 sqrt(u) in KUOS)
         * `row6`: `0 <= k_B - (1273/2500) k_A < 7/1000`    => `||e^(row6)(q)||_2 <= (7/2000) sqrt(u)`
           (24.2x sharper than 0.084966 sqrt(u) in KUOS)
     - Convex-wedge & monotone continuum bounds on `h_{1/2}^(i)(v) = (1/2) j^(i)(v) - k_A^(i)(v)`
       across `[0, inf)` and global centered linear bounds (STATUS 11.30 at `s_A = 1/2`):
         * `peak`: `||c_{1/2}^(peak)(q)||_2 <= (167/1000) sqrt(u) = 0.167 sqrt(u)`
         * `row7`: `||c_{1/2}^(row7)(q)||_2 <= (17/100) sqrt(u) = 0.170 sqrt(u)`
         * `row6`: `||c_{1/2}^(row6)(q)||_2 <= (173/1000) sqrt(u) = 0.173 sqrt(u)`
  3. Zero-float Gaussian-probe Fenchel-Young uniform content bounds (`Pi_1 q = 0`):
     - `peak`: `||c_{1/2}^(peak)(q)||_2 < 129/5000 = 0.0258` and tilt-shift
       `||(1/10) Pi_1[q (j_0 - j(|q|^2))]||_2 < 29/5000 = 0.0058` across `0 <= u <= 463/10000 = 0.0463`
     - `row7`: `||c_{1/2}^(row7)(q)||_2 < 3/100 = 0.030` across `0 <= u <= 54531/10^6`
     - `row6`: `||c_{1/2}^(row6)(q)||_2 < 33/1000 = 0.033` across `0 <= u <= 15833/250000 = 0.063332`
  4. Orthogonal `(R, U)` decomposition & Band-Uncapped Peak Closure + Consumer Extensions
     (resting on `7.5.17` Theorem 2, KUOS, **P + C, author only**):
     - Exact polynomial identity `r_B = (rho_i R + U)/(1 + rho_i^2)` in KUOS Theorem 2, yielding
       `Lambda_hat_i(G) <= Lambda_i(q) + 2 sqrt((a_{q,i}^2 + b_{q,i}^2) d_i V) - c_{iso,i} d_i V`.
     - Sharp Peak all-`(V, W)` quadratic slope `kappa_uncap < 1185/10000 = 0.1185` (37.9% below KUOS's
       0.190325) and Jensen high-energy closure `Lambda_hat(G) < S` across ALL `u >= 2/5 = 0.40`
       and ALL `(V, W) in [0, inf)^2` (lowering KUOS's 121/200 = 0.605 by 33.9%).
     - Complete removal of `u + V <= 0.080051` across 100% of the Peak band `0 <= u <= 463/10000 = 0.0463`
       (resting on KUOS Theorem 2, **author only**, plus reviewed KAST, exempt-box-free `11.61` on
       `[11/500, 463/10000] subset [2/125, 463/10000]`, `3.3`, and `3.14` [C]): direct `3.3` + affine
       Fenchel-Young (`||c_{1/2}|| < 201/12500`) certifies `Lambda_hat(G) < S - 0.00869` on the low-energy
       exterior `0 <= u <= 11/500, V >= 0.080051 - u` (and `< S` up to `u <= 211/5000 = 0.0422`, plus
       `V >= 19/500 = 0.038` across `0 <= u <= 0.0463`), while exempt-box-free `11.61` + `29/5000`
       tilt-shift Fenchel-Young certifies `Lambda_hat(G) < S - 0.000817` on `11/500 <= u <= 0.0463,
       V >= 0.080051 - u` (and `< S` across ALL `V >= 3/100 = 0.030`, paired with KUOS Cor. 2(b) on
       `[0, 11/500]`), extending `7.5.13/KAST` and `7.5.16` to all `(V, W) in [0, inf)^2` across
       `0 <= u <= 0.0463`.
     - Three-profile extension of `8.13a` (`eps = 94/125`, cap `713245/10^6`) to
       `[2097/2500, 1727/2000] = [0.8388, 0.8635]` using the unscaled Peak profile `mu = 1` on
       `[0.8388, 0.8525]` (clearance `> 4.3035e-6`, preserving min 3-slab clearance `> 2.3606e-6`;
       plus single-slab `mu = 4001/4000 = 1.00025` on `[16775/20000, 8529/10000] = [0.83875, 0.8529]`
       with clearance `> 0.3838e-6`).
     - Off-peak all-`(V, W)` low-`u`, high-`u`, and large-`V` six-sector closures on `row7` and `row6`
       below `713245/10^6` and `500/701` directly from certified `phi_i'(v) = j^(i)(v)` envelopes.
"""

import argparse
from fractions import Fraction as F
import hashlib
import json
from math import comb, factorial, isqrt
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True


class VerificationError(RuntimeError):
    """Raised whenever any exact rational, symbolic, or certificate check fails."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(msg)


def fmt_dec(q: F, digits: int = 8) -> str:
    """Truncate toward -infinity for certified lower bounds (guaranteed F(result) <= q)."""
    q = F(q)
    unit = 10**digits
    if q >= 0:
        scaled = (q.numerator * unit) // q.denominator
        return f"{scaled // unit}.{str(scaled % unit).zfill(digits)}"
    aq = -q
    scaled = (aq.numerator * unit + aq.denominator - 1) // aq.denominator
    return f"-{scaled // unit}.{str(scaled % unit).zfill(digits)}"


def fmt_dec_up(q: F, digits: int = 8) -> str:
    """Round toward +infinity for certified upper bounds (guaranteed F(result) >= q)."""
    q = F(q)
    unit = 10**digits
    if q >= 0:
        scaled = (q.numerator * unit + q.denominator - 1) // q.denominator
        return f"{scaled // unit}.{str(scaled % unit).zfill(digits)}"
    aq = -q
    scaled = (aq.numerator * unit) // aq.denominator
    if scaled == 0:
        return f"0.{'0' * digits}"
    return f"-{scaled // unit}.{str(scaled % unit).zfill(digits)}"


def parse_hex(s: str) -> F:
    """Pure integer parser for IEEE-754 hexfloats and exact rational strings (zero float)."""
    check(isinstance(s, str), f"parse_hex expects str, got {type(s)!r}")
    t = s.strip()
    check(len(t) > 0, "empty numeric string")
    sign = -1 if t.startswith("-") else 1
    if t[0] in "+-":
        t = t[1:]
    if t.startswith(("0x", "0X")):
        body = t[2:]
        check("p" in body or "P" in body, f"hexfloat missing exponent: {s!r}")
        mant_str, exp_str = body.lower().split("p", 1)
        exp = int(exp_str, 10)
        if "." in mant_str:
            ip, fp = mant_str.split(".", 1)
        else:
            ip, fp = mant_str, ""
        digits_hex = ip + fp
        check(len(digits_hex) > 0, f"empty hex mantissa: {s!r}")
        mant = int(digits_hex, 16)
        if mant == 0:
            return F(0)
        shift = exp - 4 * len(fp)
        val = F(mant << shift, 1) if shift >= 0 else F(mant, 1 << (-shift))
        return -val if sign < 0 else val
    check("." not in t and "e" not in t.lower(), f"decimal float string forbidden: {s!r}")
    val = F(t)
    return -val if sign < 0 else val


def parse_iv(pair) -> tuple[F, F]:
    check(isinstance(pair, list) and len(pair) == 2, f"expected 2-element interval list, got {pair!r}")
    lo, hi = parse_hex(pair[0]), parse_hex(pair[1])
    check(lo <= hi, f"inverted interval [{fmt_dec(lo)}, {fmt_dec_up(hi)}]")
    return lo, hi


def rat_sqrt_lo(q: F, scale: int = 10**10) -> F:
    q = F(q)
    check(q >= 0, "rat_sqrt_lo negative input")
    if q == 0:
        return F(0)
    r = isqrt((q.numerator * scale * scale) // q.denominator)
    out = F(r, scale)
    check(out * out <= q, "rat_sqrt_lo internal failure")
    return out


def rat_sqrt_hi(q: F, scale: int = 10**10) -> F:
    q = F(q)
    check(q >= 0, "rat_sqrt_hi negative input")
    if q == 0:
        return F(0)
    q_int, rem = divmod(q.numerator * scale * scale, q.denominator)
    r = isqrt(q_int)
    if r * r < q_int or rem > 0:
        r += 1
    out = F(r, scale)
    check(out * out >= q, "rat_sqrt_hi internal failure")
    return out


# ============================================================================
# 1. 220-Bit Outward-Rounded Dyadic Rational Interval Arithmetic (Zero Float)
# ============================================================================
BITS = 220
SCALE = 1 << BITS


class Iv:
    __slots__ = ("lo", "hi")

    def __init__(self, lo, hi=None):
        lo_q = F(lo)
        hi_q = F(lo_q if hi is None else hi)
        check(lo_q <= hi_q, f"Inverted Iv [{fmt_dec(lo_q)}, {fmt_dec_up(hi_q)}]")
        self.lo = F((lo_q * SCALE).__floor__(), SCALE)
        self.hi = F((hi_q * SCALE).__ceil__(), SCALE)

    @staticmethod
    def lift(x):
        return x if isinstance(x, Iv) else Iv(x)

    def __add__(self, x):
        x = self.lift(x)
        return Iv(self.lo + x.lo, self.hi + x.hi)

    __radd__ = __add__

    def __neg__(self):
        return Iv(-self.hi, -self.lo)

    def __sub__(self, x):
        return self + (-self.lift(x))

    def __rsub__(self, x):
        return self.lift(x) + (-self)

    def __mul__(self, x):
        x = self.lift(x)
        ends = (self.lo * x.lo, self.lo * x.hi, self.hi * x.lo, self.hi * x.hi)
        return Iv(min(ends), max(ends))

    __rmul__ = __mul__

    def __truediv__(self, x):
        x = self.lift(x)
        check(x.lo > 0 or x.hi < 0, f"Iv division by 0: [{fmt_dec(x.lo)}, {fmt_dec_up(x.hi)}]")
        return self * Iv(F(1) / x.hi, F(1) / x.lo)

    def __rtruediv__(self, x):
        return self.lift(x) / self

    def sqrt(self):
        check(self.lo >= 0, f"sqrt of negative Iv lo={fmt_dec(self.lo)}")
        low = isqrt((self.lo.numerator << (2 * BITS)) // self.lo.denominator)
        num_scaled = self.hi.numerator << (2 * BITS)
        q_int, rem = divmod(num_scaled, self.hi.denominator)
        high = isqrt(q_int)
        if high * high < q_int or rem > 0:
            high += 1
        return Iv(F(low, SCALE), F(high, SCALE))


def atan_recip(n: int) -> Iv:
    cnt = 160
    q = F(1, n)
    tot = sum(F((-1) ** k, 2 * k + 1) * (q ** (2 * k + 1)) for k in range(cnt))
    return Iv(tot, tot + (q ** (2 * cnt + 1)) / F(2 * cnt + 1))


PI = 16 * atan_recip(5) - 4 * atan_recip(239)
SQRT_PI = PI.sqrt()
SQRT_2 = Iv(2).sqrt()


def exp_pos(r: F, cnt: int = 180) -> Iv:
    r = F(r)
    check(0 <= r < cnt // 2, f"exp_pos out of range: {fmt_dec(r)}")
    tot = sum((r**k) / F(factorial(k)) for k in range(cnt))
    first = (r**cnt) / F(factorial(cnt))
    return Iv(tot, tot + first / (1 - r / F(cnt + 1)))


def exp_neg_iv(x: F, cnt: int = 180) -> Iv:
    x = F(x)
    check(x >= 0, "exp_neg_iv expects x >= 0")
    return F(1) / exp_pos(x, cnt=cnt)


def j0_iv(a: F, b: F) -> Iv:
    """220-bit outward enclosure of J_0(a, b) = int_0^inf T^{-1/2} e^{-T} (a + b T)^{-1} dT."""
    a, b = F(a), F(b)
    check(a > 0 and b > 0, "j0_iv expects a, b > 0")
    r = a / b
    cnt = 180
    check(r < 12, "j0_iv expects a/b < 12")
    tot = sum(((-r) ** k) / F(factorial(k) * (2 * k + 1)) for k in range(cnt))
    nxt = (r**cnt) / F(factorial(cnt) * (2 * cnt + 1))
    erf_s = Iv(tot, tot + nxt)
    return exp_pos(r) * (PI / (b * Iv(r).sqrt()) - 2 * SQRT_PI * erf_s / b)


def bernstein_1d(poly: list[F], a: F, b: F) -> list[F]:
    n = len(poly) - 1
    d = b - a
    shifted = [
        sum(poly[j] * comb(j, i) * (a ** (j - i)) * (d**i) for j in range(i, n + 1))
        for i in range(n + 1)
    ]
    return [sum(shifted[j] * F(comb(k, j), comb(n, j)) for j in range(k + 1)) for k in range(n + 1)]


# ============================================================================
# 2. Target Specifications & Pinned Upstream Hashes
# ============================================================================
PROFILE_CAPS_SHA256 = "01c2e2a7b4af452ce8729ec47cb0cd2c3aa7e1368c6b58336270c2a19b349514"
CENTRAL_94_125_SHA256 = "444cc60ae60049aa9fa24fc24a20ee108988982ccc7e3cbc1eeb19bc9abdd3c8"
KAST_CERT_SHA256 = "c0464da7a116c1f7cb459191227185f8e3c631d0ca7f4ad9594750e82bb90f47"
KUOS_PEAK_SHA256 = "f3a3629dc45ed19cd7a6739d6b1b55da70e440f3fc06fa550603287ac9c1da4f"
KUOS_ROW7_SHA256 = "68014a21038f1fa5b94c232c1d5768aaebad1dbb9d50c92fa6d76d3aff73967e"
KUOS_ROW6_SHA256 = "56ba36f186ffd058ef6041b987d7e789a45b61ad3644ab9728f801f68801c805"

TARGETS = {
    "peak": {
        "a": F(699, 1250),
        "b": F(179, 1250),
        "p": F(2500, 1891),
        "rho": F(5053, 10000),
        "c_iso": F(6, 25),
        "align_cap": F(7, 1000),
        "err_coeff": F(7, 2000),
        "c12_lin_cap": F(167, 1000),
        "fy_shift": F(-3, 100),
        "fy_lam": F(2, 5),
        "u_band": F(463, 10000),
        "fy_cap": F(129, 5000),
    },
    "row7": {
        "row_idx0": 6,
        "lo": F(831, 1000),
        "hi": F(21, 25),
        "a": F(5514887, 10000000),
        "b": F(1395547, 10000000),
        "p": F(125, 94),
        "rho": F(5067, 10000),
        "c_iso": F(23, 100),
        "align_cap": F(704, 100000),
        "err_coeff": F(88, 25000),
        "c12_lin_cap": F(17, 100),
        "fy_shift": F(0),
        "fy_lam": F(17, 50),
        "u_band": F(54531, 1000000),
        "fy_cap": F(3, 100),
    },
    "row6": {
        "row_idx0": 5,
        "lo": F(411, 500),
        "hi": F(831, 1000),
        "a": F(679519, 1250000),
        "b": F(673221, 5000000),
        "p": F(125, 94),
        "rho": F(1273, 2500),
        "c_iso": F(11, 50),
        "align_cap": F(7, 1000),
        "err_coeff": F(7, 2000),
        "c12_lin_cap": F(173, 1000),
        "fy_shift": F(0),
        "fy_lam": F(17, 50),
        "u_band": F(63332, 1000000),
        "fy_cap": F(33, 1000),
    },
}


# ============================================================================
# 3. Continuum Kernel Enclosures & Gaussian-Probe Fenchel-Young Bounds
# ============================================================================
def cell_wedge_diff_exact(nodes: list, i: int, w_pos: F, pos_slot: int, w_neg: F, neg_slot: int) -> F:
    """Exact rational upper bound on w_pos * f_pos(v) - w_neg * f_neg(v) over [v_i, v_{i+1}]
    for nonnegative, nonincreasing, convex functions f_pos, f_neg (STATUS 2.7).
    """
    check(w_pos > 0 and w_neg > 0, "cell_wedge_diff_exact expects positive weights")
    v0 = nodes[i][0]
    v1 = nodes[i + 1][0]
    dv = v1 - v0
    check(dv > 0, "non-positive dv in cell_wedge_diff_exact")
    P0 = w_pos * nodes[i][pos_slot][1]
    P1 = w_pos * nodes[i + 1][pos_slot][1]
    N0_lo = nodes[i][neg_slot][0]
    N1_lo = nodes[i + 1][neg_slot][0]
    mono_hi = P0 - w_neg * N1_lo
    if i == 0 or i + 2 >= len(nodes):
        return mono_hi

    vp = nodes[i - 1][0]
    vn = nodes[i + 2][0]
    dv_prev = v0 - vp
    dv_next = vn - v1
    check(dv_prev > 0 and dv_next > 0, "non-positive neighbor dv")

    d1 = dv * max(F(0), nodes[i - 1][neg_slot][1] - N0_lo) / dv_prev
    d2 = dv * max(F(0), N1_lo - nodes[i + 2][neg_slot][1]) / dv_next

    q10 = P0 - w_neg * N0_lo
    q11 = P1 - w_neg * (N0_lo - d1)
    q20 = P0 - w_neg * (N1_lo + d2)
    q21 = P1 - w_neg * N1_lo

    end_max = max(min(q10, q20), min(q11, q21))
    D0 = q10 - q20
    D1 = q21 - q11
    if (D0 > 0 and D1 > 0) or (D0 < 0 and D1 < 0):
        aD0, aD1 = abs(D0), abs(D1)
        cross = (aD1 * q10 + aD0 * q11) / (aD0 + aD1)
        end_max = max(end_max, cross)
    return min(mono_hi, end_max)


def cell_wedge_align_exact(nodes: list, i: int, rho: F) -> F:
    """Exact rational upper bound on k_B(v) - rho * k_A(v) over [v_i, v_{i+1}] by convexity & monotonicity."""
    return cell_wedge_diff_exact(nodes, i, F(1), 3, rho, 2)


def build_exp_grid(n_T: int = 1800, T_max: int = 18) -> tuple[list[F], list[tuple[int, int, int]]]:
    """Precompute outward Exp(1) slab probabilities on [0, T_max] with step h = T_max / n_T."""
    h = F(T_max, n_T)
    check(h == F(1, 100), "expected step 1/100")
    eh = exp_neg_iv(h)
    # Power Iv(eh.lo, eh.hi) up to n_T in 220-bit rational arithmetic:
    e_ivs = [Iv(F(1))]
    cur = Iv(F(1))
    for _ in range(n_T):
        cur = cur * eh
        e_ivs.append(cur)

    # Return outward integer-scaled slab weights w_q >= e^{-(q-1)h} - e^{-qh} at scale 10^16:
    W_SCALE = 10**16
    T_SCALE = 10**10
    weights_hi = []
    t_grid = []
    for q in range(1, n_T + 1):
        prob_hi = e_ivs[q - 1].hi - e_ivs[q].lo
        check(prob_hi > 0, "non-positive Exp(1) slab probability")
        w_int = (prob_hi.numerator * W_SCALE + prob_hi.denominator - 1) // prob_hi.denominator
        weights_hi.append(w_int)
        t_val = F(q, 100)
        sq_t_int = isqrt((t_val.numerator * (T_SCALE * T_SCALE)) // t_val.denominator)
        if sq_t_int * sq_t_int * t_val.denominator < t_val.numerator * (T_SCALE * T_SCALE):
            sq_t_int += 1
        t_grid.append((q, sq_t_int, w_int))  # T = q/100, sqrt(T)_hi = sq_t_int / 10^10
    return weights_hi, t_grid


def verify_fenchel_young_target(
    name: str,
    sp: dict,
    cell_H: list[tuple[F, F, F]],
    H_tail: F,
    H_global_max: F,
    t_grid: list[tuple[int, int, int]],
) -> dict:
    """Zero-float Gaussian-probe Fenchel-Young verification on [0, u_band]."""
    lam = sp["fy_lam"]
    u_band = sp["u_band"]
    fy_cap = sp["fy_cap"]
    T_max = F(18)

    # 1. Verify tail rho >= 5 (v >= 25) is strictly <= 0 across ALL T in [0, 18]:
    #    Unconstrained vertex rho_* = sqrt(T)*H_tail/(2*lam) <= sqrt(18)*H_tail/(2*lam) < 5,
    #    and at rho = 5: 5*sqrt(18)*H_tail - 25*lam < 0!
    sqrt18_hi = rat_sqrt_hi(T_max, 10**10)
    check(sqrt18_hi * H_tail < 10 * lam, f"{name}: FY tail vertex >= 5 on T <= 18")
    check(5 * sqrt18_hi * H_tail - 25 * lam < 0, f"{name}: FY tail rho >= 5 positive on T <= 18")

    # 2. Coalesce adjacent fine cells into ~90 macro-cells on [0, 25] for fast integer evaluation:
    #    Any coarsening only increases max_v H(v), so the resulting upper bound is 100% sound!
    grouped: list[tuple[F, F, F]] = []
    idx = 0
    nc = len(cell_H)
    while idx < nc:
        vl, vh, hm = cell_H[idx]
        while idx + 1 < nc and (vh - vl) < F(1, 64) and cell_H[idx + 1][1] <= F(2):
            idx += 1
            vh = cell_H[idx][1]
            hm = max(hm, cell_H[idx][2])
        grouped.append((vl, vh, hm))
        idx += 1

    # Convert grouped cells to outward integer representation at scale S = 10^10:
    # For cell [vl, vh] with H_m <= H_int / S:
    #   sup_{rho in [sqrt(vl), sqrt(vh)]} {sqrt(T)*H_m*rho - lam*rho^2}:
    #   - If T * H_m^2 < 4 * lam^2 * vl:  bounded above by sqrt(T)_hi * H_hi * r_lo_hi - lam * vl
    #   - If T * H_m^2 > 4 * lam^2 * vh:  bounded above by sqrt(T)_hi * H_hi * r_hi_hi - lam * vh
    #   - Otherwise (vertex in cell):     bounded above by T * H_hi^2 / (4 * lam)
    S = 10**10
    S2 = S * S
    lam_num, lam_den = lam.numerator, lam.denominator
    # Common integer scale S2 = 10^20 for U_i(T):
    int_cells = []
    for vl, vh, hm in grouped:
        if hm == 0:
            continue
        h_int = (hm.numerator * S + hm.denominator - 1) // hm.denominator
        r_lo_hi = isqrt((vl.numerator * S2 + vl.denominator - 1) // vl.denominator)
        if r_lo_hi * r_lo_hi * vl.denominator < vl.numerator * S2:
            r_lo_hi += 1
        r_hi_hi = isqrt((vh.numerator * S2 + vh.denominator - 1) // vh.denominator)
        if r_hi_hi * r_hi_hi * vh.denominator < vh.numerator * S2:
            r_hi_hi += 1
        # Lower/upper T thresholds (comparing q/100 * (h_int/S)^2 vs 4 * lam^2 * v):
        # q_lo_cut: T <= 4 * lam^2 * vl / hm_hi^2  <=>  q * h_int^2 * lam_den^2 * vl.den < 400 * lam_num^2 * vl.num * S2
        # Vertex value at T = q/100: (q/100) * (h_int/S)^2 / (4 * lam) in units of 1/S2 (ceil):
        vtx_unit_num = h_int * h_int * lam_den
        vtx_unit_den = 400 * lam_num
        lam_vl_floor = (lam_num * vl.numerator * S2) // (lam_den * vl.denominator)
        lam_vh_floor = (lam_num * vh.numerator * S2) // (lam_den * vh.denominator)
        t_cut_lo_num = 400 * lam_num * lam_num * vl.numerator * S2
        t_cut_lo_den = h_int * h_int * lam_den * lam_den * vl.denominator
        t_cut_hi_num = 400 * lam_num * lam_num * vh.numerator * S2
        t_cut_hi_den = h_int * h_int * lam_den * lam_den * vh.denominator
        int_cells.append(
            (
                h_int,
                r_lo_hi,
                r_hi_hi,
                lam_vl_floor,
                lam_vh_floor,
                vtx_unit_num,
                vtx_unit_den,
                t_cut_lo_num,
                t_cut_lo_den,
                t_cut_hi_num,
                t_cut_hi_den,
            )
        )

    W_SCALE = 10**16
    integral_num = 0  # in units of 1 / (S2 * W_SCALE)
    for q, sq_t_int, w_int in t_grid:
        best = 0
        for (
            h_int,
            r_lo_hi,
            r_hi_hi,
            lam_vl_floor,
            lam_vh_floor,
            vtx_unit_num,
            vtx_unit_den,
            t_cut_lo_num,
            t_cut_lo_den,
            t_cut_hi_num,
            t_cut_hi_den,
        ) in int_cells:
            if q * t_cut_lo_den < t_cut_lo_num:
                # Vertex left of vl => max at rho = sqrt(vl):
                # (sq_t_int / S) * (h_int / S) * (r_lo_hi / S) = sq_t_int * h_int * r_lo_hi / S^3 -> ceil to 1/S2:
                lin = (sq_t_int * h_int * r_lo_hi + S - 1) // S
                val = lin - lam_vl_floor
            elif q * t_cut_hi_den > t_cut_hi_num:
                lin = (sq_t_int * h_int * r_hi_hi + S - 1) // S
                val = lin - lam_vh_floor
            else:
                val = (q * vtx_unit_num + vtx_unit_den - 1) // vtx_unit_den
            if val > best:
                best = val
        integral_num += best * w_int

    main_int_hi = F(integral_num, S2 * W_SCALE)
    # T >= 18 tail: int_18^inf (H_global_max^2 / (4*lam)) * T * e^{-T} dT = (H_global_max^2 / (4*lam)) * 19 * e^{-18}
    e18_hi = exp_neg_iv(T_max).hi
    tail_T_hi = (H_global_max * H_global_max / (4 * lam)) * F(19) * e18_hi
    dual_const_hi = main_int_hi + tail_T_hi
    total_fy_hi = lam * u_band + dual_const_hi
    check(
        total_fy_hi < fy_cap,
        f"{name}: Fenchel-Young bound {fmt_dec_up(total_fy_hi)} >= cap {fmt_dec(fy_cap)}",
    )
    return {
        "lambda": f"{lam.numerator}/{lam.denominator}",
        "u_band": f"{u_band.numerator}/{u_band.denominator}",
        "dual_const_hi": fmt_dec_up(dual_const_hi, 8),
        "c12_band_hi": fmt_dec_up(total_fy_hi, 8),
        "c12_band_cap": f"{fy_cap.numerator}/{fy_cap.denominator}",
    }


def verify_target_kernels(name: str, sp: dict, tdata: dict, t_grid: list[tuple[int, int, int]]) -> tuple[dict, list]:
    a, b, rho = sp["a"], sp["b"], sp["rho"]
    check(parse_hex(tdata.get("a", "")) == a, f"{name}: parameter a mismatch")
    check(parse_hex(tdata.get("b", "")) == b, f"{name}: parameter b mismatch")
    check(parse_hex(tdata.get("rho", "")) == rho, f"{name}: parameter rho mismatch")

    raw_nodes = tdata.get("nodes")
    check(isinstance(raw_nodes, list) and len(raw_nodes) >= 50, f"{name}: malformed nodes list")

    nodes = []
    prev_v = None
    for idx, nd in enumerate(raw_nodes):
        check(isinstance(nd, list) and len(nd) == 4, f"{name}.nodes[{idx}]: expected 4-tuple")
        v = parse_hex(nd[0])
        j_iv = parse_iv(nd[1])
        kA_iv = parse_iv(nd[2])
        kB_iv = parse_iv(nd[3])
        if idx == 0:
            check(v == F(0), f"{name}: first node v={v} != 0")
        else:
            check(v > prev_v, f"{name}.nodes[{idx}]: non-increasing v ({v} <= {prev_v})")
        check(j_iv[0] > 0 and kA_iv[0] > 0 and kB_iv[0] > 0, f"{name}.nodes[{idx}]: non-positive kernel bound")
        prev_v = v
        nodes.append((v, j_iv, kA_iv, kB_iv))

    check(nodes[-1][0] == F(25), f"{name}: last node v={nodes[-1][0]} != 25")

    # 1. Cross-check v = 0 node against independent 220-bit rational J_0(a, b) moments & 7.1.6 ratio:
    j0_220 = j0_iv(a, b)
    j1_220 = (SQRT_PI - a * j0_220) / b
    j_z = j0_220 / 2
    kA_z = (j0_220 - j1_220) / 2
    kB_z = j1_220 / (2 * SQRT_2)
    ratio_z = kB_z / kA_z
    check(ratio_z.lo > rho, f"{name}: k_B(0)/k_A(0) <= rho ({fmt_dec(ratio_z.lo)} <= {fmt_dec(rho)})")

    _, j_n0, kA_n0, kB_n0 = nodes[0]
    check(max(j_n0[0], j_z.lo) <= min(j_n0[1], j_z.hi), f"{name}: v=0 j(0) disagrees with 220-bit J_0/2")
    check(max(kA_n0[0], kA_z.lo) <= min(kA_n0[1], kA_z.hi), f"{name}: v=0 k_A(0) disagrees with 220-bit")
    check(max(kB_n0[0], kB_z.lo) <= min(kB_n0[1], kB_z.hi), f"{name}: v=0 k_B(0) disagrees with 220-bit")
    check(j_n0[1] - j_n0[0] < F(3, 10**5) and kA_n0[1] - kA_n0[0] < F(3, 10**5), f"{name}: loose v=0 enclosure")

    # 2. Monotonicity consistency, convex-wedge alignment, and h_{1/2} range across [0, 25] + [25, inf):
    max_align = F(0)
    h12_min = -nodes[-1][2][1]          # tail [25, inf): h_{1/2}(v) >= -k_A(25).hi
    h12_max = F(1, 2) * nodes[-1][1][1]  # tail [25, inf): h_{1/2}(v) <= (1/2) j(25).hi
    fy_shift = sp["fy_shift"]
    H_tail = max(abs(h12_min - fy_shift), abs(h12_max - fy_shift))
    H_global_max = H_tail
    cell_H: list[tuple[F, F, F]] = []

    for i in range(len(nodes) - 1):
        v0, j0, a0, b0 = nodes[i]
        v1, j1, a1, b1 = nodes[i + 1]
        # Nonincreasing overlap check: f(v_{i+1}).lo <= f(v_i).hi
        check(j1[0] <= j0[1], f"{name}: j monotonicity violated at cell {i}")
        check(a1[0] <= a0[1], f"{name}: k_A monotonicity violated at cell {i}")
        check(b1[0] <= b0[1], f"{name}: k_B monotonicity violated at cell {i}")

        whi = cell_wedge_align_exact(nodes, i, rho)
        if whi > max_align:
            max_align = whi

        # Convex-wedge & monotone brackets for h_{1/2}(v) = (1/2) j(v) - k_A(v) on [v_i, v_{i+1}]:
        h_hi = cell_wedge_diff_exact(nodes, i, F(1, 2), 1, F(1), 2)
        h_lo = -cell_wedge_diff_exact(nodes, i, F(1), 2, F(1, 2), 1)
        if h_lo < h12_min:
            h12_min = h_lo
        if h_hi > h12_max:
            h12_max = h_hi
        hm = max(abs(h_lo - fy_shift), abs(h_hi - fy_shift))
        if hm > H_global_max:
            H_global_max = hm
        cell_H.append((v0, v1, hm))

    tail_align = nodes[-1][3][1]
    if tail_align > max_align:
        max_align = tail_align
    check(max_align < sp["align_cap"], f"{name}: alignment {fmt_dec_up(max_align)} >= cap {fmt_dec(sp['align_cap'])}")
    check(F(1, 2) * sp["align_cap"] == sp["err_coeff"], f"{name}: err_coeff != align_cap / 2")

    c12_lin_hi = F(1, 2) * (h12_max - h12_min)
    check(
        c12_lin_hi < sp["c12_lin_cap"],
        f"{name}: c12 linear coeff {fmt_dec_up(c12_lin_hi)} >= cap {fmt_dec(sp['c12_lin_cap'])}",
    )

    fy_res = verify_fenchel_young_target(name, sp, cell_H, H_tail, H_global_max, t_grid)

    return (
        {
            "node_count": len(nodes),
            "kB0_over_kA0_lo": fmt_dec(ratio_z.lo, 8),
            "max_wedge_align_hi": fmt_dec_up(max_align, 8),
            "align_cap": f"{sp['align_cap'].numerator}/{sp['align_cap'].denominator}",
            "centered_err_coeff": f"{sp['err_coeff'].numerator}/{sp['err_coeff'].denominator}",
            "h12_range": [fmt_dec(h12_min, 6), fmt_dec_up(h12_max, 6)],
            "c12_lin_hi": fmt_dec_up(c12_lin_hi, 6),
            "c12_lin_cap": f"{sp['c12_lin_cap'].numerator}/{sp['c12_lin_cap'].denominator}",
            "fenchel_young": fy_res,
        },
        nodes,
    )


# ============================================================================
# 4. Theorem 2: Orthogonal (R, U) Decomposition, Uncapped Peak Band, & Consumers
# ============================================================================
def verify_orthogonal_ru_identity() -> None:
    """Exact polynomial verification over Q of the orthogonal (R, U) shell reduction in KUOS Thm 2."""
    for name, sp in TARGETS.items():
        rho = sp["rho"]
        c_iso = sp["c_iso"]
        d = 1 + rho * rho
        # Test across independent rational vectors (r_A, r_B, c12, e) in C^4:
        samples = [
            (F(3, 7), F(-2, 5), F(4, 11), F(1, 3), F(5, 13), F(-3, 8), F(-2, 9), F(7, 17)),
            (F(1), F(0), F(0), F(0), F(1, 5), F(0), F(0), F(1, 7)),
            (F(0), F(0), F(1), F(0), F(0), F(1, 3), F(1, 11), F(-1, 6)),
        ]
        for rAr, rAi, rBr, rBi, cr, ci, er, ei in samples:
            Rr, Ri = rAr + rho * rBr, rAi + rho * rBi
            Ur, Ui = rBr - rho * rAr, rBi - rho * rAi
            V = rAr * rAr + rAi * rAi + rBr * rBr + rBi * rBi
            R2 = Rr * Rr + Ri * Ri
            U2 = Ur * Ur + Ui * Ui
            check(R2 + U2 == d * V, f"{name}: |R|^2 + |U|^2 != (1 + rho^2) V")
            check(rBr == (rho * Rr + Ur) / d and rBi == (rho * Ri + Ui) / d, f"{name}: r_B != (rho R + U)/d")
            # Linear pairing 2 Re<R, c12> + 2 Re<r_B, e> == 2 Re<R, c12 + (rho/d) e> + 2 Re<U, (1/d) e>:
            lhs = 2 * (Rr * cr + Ri * ci) + 2 * (rBr * er + rBi * ei)
            ar, ai = cr + (rho / d) * er, ci + (rho / d) * ei
            br, bi = er / d, ei / d
            rhs = 2 * (Rr * ar + Ri * ai) + 2 * (Ur * br + Ui * bi)
            check(lhs == rhs, f"{name}: orthogonal (R, U) linear pairing identity failed")
            # Cauchy-Schwarz in R^2: lhs^2 <= 4 * (|a|^2 + |b|^2) * (|R|^2 + |U|^2) = 4*(|a|^2 + |b|^2)*d*V
            a2_p_b2 = ar * ar + ai * ai + br * br + bi * bi
            check(lhs * lhs <= 4 * a2_p_b2 * d * V, f"{name}: orthogonal Cauchy-Schwarz failed")
            # Also |a| <= |c12| + (rho/d)|e| so |a|^2 + |b|^2 <= (|c12| + (rho/d)|e|)^2 + |e|^2/d^2:
            # Verify polynomial difference when <c12, e> <= |c12||e|:
            c2 = cr * cr + ci * ci
            e2 = er * er + ei * ei
            ce = cr * er + ci * ei
            check(a2_p_b2 == c2 + 2 * (rho / d) * ce + e2 / d, f"{name}: |a|^2 + |b|^2 norm expansion failed")
            check(c_iso * (R2 + U2) == c_iso * d * V, f"{name}: shell penalty identity failed")


def verify_peak_band_uncapped_and_consumers(repo_root: Path, nodes_by_target: dict, t_grid: list[tuple[int, int, int]]) -> dict:
    """Verify Theorem 2: complete removal of u + V <= 0.080051 on Peak band, u >= 0.40, 8.13a, and Rows 6-7."""
    verify_orthogonal_ru_identity()

    # 1. Verify SHA-256 of all upstream certificates:
    caps_path = repo_root / "research/conjecture-K/code/audit-2026-11-15-codex-a7c4/remote_stein_original/profile-caps.json"
    cent_path = repo_root / "research/conjecture-K/code/exterior-94-125-gemini-9a4e/central_94_125_certificate.json"
    kast_path = repo_root / "research/conjecture-K/code/all-sector-transfer-gemini-c1de/all_sector_transfer_cert.json"
    kuos_dir = repo_root / "research/conjecture-K/code/uncapped-offpeak-six-sector-gemini-c1de"

    check(hashlib.sha256(caps_path.read_bytes()).hexdigest() == PROFILE_CAPS_SHA256, "profile-caps.json SHA-256")
    check(hashlib.sha256(cent_path.read_bytes()).hexdigest() == CENTRAL_94_125_SHA256, "central_94_125 SHA-256")
    check(hashlib.sha256(kast_path.read_bytes()).hexdigest() == KAST_CERT_SHA256, "KAST cert SHA-256")
    check(hashlib.sha256((kuos_dir / "cert_peak.json").read_bytes()).hexdigest() == KUOS_PEAK_SHA256, "KUOS peak SHA-256")
    check(hashlib.sha256((kuos_dir / "cert_row7.json").read_bytes()).hexdigest() == KUOS_ROW7_SHA256, "KUOS row7 SHA-256")
    check(hashlib.sha256((kuos_dir / "cert_row6.json").read_bytes()).hexdigest() == KUOS_ROW6_SHA256, "KUOS row6 SHA-256")

    caps = json.loads(caps_path.read_text(encoding="utf-8"), parse_float=F)
    cent = json.loads(cent_path.read_text(encoding="utf-8"), parse_float=F)
    kast_cert = json.loads(kast_path.read_text(encoding="utf-8"), parse_float=F)

    sp_pk = TARGETS["peak"]
    p0 = sp_pk["p"]
    rho0 = sp_pk["rho"]
    d0 = 1 + rho0 * rho0
    sqrt_d0 = Iv(d0).sqrt()
    c_iso0 = sp_pk["c_iso"]
    c_shell0 = c_iso0 * d0  # (6/25)*(1 + rho_0^2)

    S_LO = F(13739535256614, 10**13)
    S_HI = F(13739535256616, 10**13)
    LAMBDA_REM_CAP = F(1373953883, 10**9)  # STATUS 3.3 all-energy remote cap

    # 2. Sharp Peak orthogonal-(R, U) global quadratic slope kappa_uncap < 1185/10000 = 0.1185
    #    and Jensen high-energy closure across ALL u >= 2/5 = 0.40, ALL (V, W) in [0, inf)^2:
    c12_lin0 = sp_pk["c12_lin_cap"]  # 167/1000
    err_lin0 = sp_pk["err_coeff"]    # 7/2000
    a_lin0 = c12_lin0 + (rho0 / d0) * err_lin0
    b_lin0 = err_lin0 / d0
    ab2_lin0 = a_lin0 * a_lin0 + b_lin0 * b_lin0
    kappa_uncap = ab2_lin0 / c_iso0
    check(kappa_uncap < F(1185, 10000), f"Peak kappa_uncap={fmt_dec_up(kappa_uncap)} >= 0.1185")

    u_hi_cut = F(2, 5)
    p_net = p0 - kappa_uncap
    cells_caps = caps["cells"]
    last_b = F(0)
    for cell in cells_caps:
        ca, cb = F(cell["interval"][0]), F(cell["interval"][1])
        check(ca == last_b and cb > ca, "profile-caps.json cell discontinuity")
        last_b = cb
        P = [F(c) for c in cell["coefficients"]]
        check(len(P) == 4 and P[3] > 0, "invalid profile cap cubic")
        if cb <= u_hi_cut:
            continue
        ul = max(ca, u_hi_cut)
        b_ctrl = bernstein_1d([P[0], P[1] - p_net, P[2], P[3]], ul, cb)
        check(max(b_ctrl) < S_LO, f"Peak high-u >= 2/5 failed on [{fmt_dec(ul)}, {fmt_dec(cb)}]")
    check(last_b == F(2), "profile-caps.json did not end at 2")
    c0_tail, c1_tail = F(caps["tail"][0]), F(caps["tail"][1])
    check(c1_tail - p_net < 0 and c0_tail + 2 * (c1_tail - p_net) < S_LO, "Peak high-u >= 2 affine tail failed")

    # 3. THEOREM 2(a): Complete Removal of u + V <= 0.080051 Across 0 <= u <= 0.0463 (resting on KUOS Thm 2, author only)!
    #    Step 3.1: Certify tilt-shift Fenchel-Young ||(1/10) Pi_1[q (j_0 - j(|q|^2))]||_2 < 29/5000 = 0.0058
    #    directly from `peak` nodes in `cert_kernels.json` (k = 7/1000, lam = 3/25 = 0.12):
    pk_nodes = nodes_by_target["peak"]
    j0_lo, j0_hi = pk_nodes[0][1]
    dh_shift = F(7, 1000)
    dh_cap = F(29, 5000)
    dh_cell_H = []
    for k in range(len(pk_nodes) - 1):
        vl, vh = pk_nodes[k][0], pk_nodes[k + 1][0]
        dhl = max(F(0), F(1, 10) * (j0_lo - pk_nodes[k][1][1]))
        dhh = F(1, 10) * (j0_hi - pk_nodes[k + 1][1][0])
        dh_cell_H.append((vl, vh, max(abs(dhl - dh_shift), abs(dhh - dh_shift))))
    dht_lo = max(F(0), F(1, 10) * (j0_lo - pk_nodes[-1][1][1]))
    dht_hi = F(1, 10) * j0_hi
    dh_Ht = max(abs(dht_lo - dh_shift), abs(dht_hi - dh_shift))
    dh_Hm = max([dh_Ht] + [x[2] for x in dh_cell_H])
    dh_fy = verify_fenchel_young_target(
        "peak_tilt_shift",
        {"fy_shift": dh_shift, "fy_lam": F(3, 25), "u_band": sp_pk["u_band"], "fy_cap": dh_cap},
        dh_cell_H,
        dh_Ht,
        dh_Hm,
        t_grid,
    )

    u_band = sp_pk["u_band"]
    V_tot_cap = F(80051, 10**6)
    V_min_band = V_tot_cap - u_band
    check(V_min_band == F(33751, 10**6), "V_min_band != 33751/10^6")
    e_band_hi = err_lin0 * rat_sqrt_hi(u_band, 10**12)

    # Step 3.2 (Pure 3.3 + direct Fenchel-Young, zero 11.61):
    #   (i) Across ALL 0 <= u <= 0.0463, closes V >= 19/500 = 0.038 (nearly halving KUOS's 181/2500 = 0.0724):
    c12_band = sp_pk["fy_cap"]  # 129/5000 = 0.0258
    aq_pure = c12_band + (rho0 / d0) * e_band_hi
    bq_pure = e_band_hi / d0
    ab2_pure = aq_pure * aq_pure + bq_pure * bq_pure
    V_cut_38 = F(19, 500)
    check(ab2_pure / (d0 * c_iso0 * c_iso0) < V_cut_38, "pure V=19/500 vertex check")
    inc_38_hi = 2 * rat_sqrt_hi(ab2_pure * d0 * V_cut_38, 10**12) - c_shell0 * V_cut_38
    check(LAMBDA_REM_CAP + inc_38_hi < S_LO, "pure 3.3 + FY closure on V >= 19/500 failed")

    #   (ii) Using affine Fenchel-Young ||c_{1/2}(q)||_2 <= dual_const_hi + (2/5)*u, pure 3.3 alone closes
    #        V >= 0.080051 - u across ALL 0 <= u <= 211/5000 = 0.0422, and on the low-energy exterior
    #        0 <= u <= u_low_split := 11/500 = 0.022 (V >= V_min_022 := 58051/10^6) certifies
    #        ||c_{1/2}(q)||_2 < 201/12500 and Lambda_hat(G) - S < -0.00869:
    u_low_split = F(11, 500)
    V_min_022 = V_tot_cap - u_low_split
    check(V_min_022 == F(58051, 10**6), "V_min_022 != 58051/10^6")
    c12_at_022 = c12_band - F(2, 5) * (u_band - u_low_split)
    check(c12_at_022 == F(201, 12500), "c12_at_022 != 201/12500")
    e_at_022 = err_lin0 * rat_sqrt_hi(u_low_split, 10**12)
    aq_022 = c12_at_022 + (rho0 / d0) * e_at_022
    bq_022 = e_at_022 / d0
    ab2_022 = aq_022 * aq_022 + bq_022 * bq_022
    check(ab2_022 / (d0 * c_iso0 * c_iso0) < V_min_022, "u <= 11/500 vertex check")
    exc_022_hi = (LAMBDA_REM_CAP - S_LO) + 2 * rat_sqrt_hi(ab2_022 * d0 * V_min_022, 10**12) - c_shell0 * V_min_022
    gap_below_S_low = -exc_022_hi
    check(
        gap_below_S_low > F(869, 10**5),
        f"low-energy u <= 11/500 uncapped margin {fmt_dec(gap_below_S_low)} <= 0.00869",
    )

    u_pure_band = F(211, 5000)
    V_min_422 = V_tot_cap - u_pure_band
    # Since dual_const_hi + (2/5)*u_band < 129/5000, at u <= u_pure_band: ||c_{1/2}|| < 129/5000 - (2/5)*(u_band - u_pure_band):
    c12_at_422 = c12_band - F(2, 5) * (u_band - u_pure_band)
    e_at_422 = err_lin0 * rat_sqrt_hi(u_pure_band, 10**12)
    aq_422 = c12_at_422 + (rho0 / d0) * e_at_422
    bq_422 = e_at_422 / d0
    ab2_422 = aq_422 * aq_422 + bq_422 * bq_422
    check(ab2_422 / (d0 * c_iso0 * c_iso0) < V_min_422, "u <= 0.0422 vertex check")
    inc_422_hi = 2 * rat_sqrt_hi(ab2_422 * d0 * V_min_422, 10**12) - c_shell0 * V_min_422
    check(LAMBDA_REM_CAP + inc_422_hi < S_LO, "pure 3.3 closure on 0 <= u <= 0.0422, V >= 0.080051 - u failed")

    # Step 3.3 (Complete 0 <= u <= 0.0463 Uncapped Closure — Exempt-Box-Free P + C + 3.14 [C]):
    #   - On u in [0, 11/500]: V >= 0.080051 - u >= 58051/10^6 has gap > 0.00869 from 3.3 + affine FY above,
    #     and ALL (V, W) in [0, inf)^2 satisfy Lambda_hat(G) < S_LO by KUOS Cor. 2(b).
    #   - On u in [11/500, 463/10000] subset [2/125, 463/10000]: 11.61 uses ONLY its 126 reviewed Stein boxes
    #     (ZERO exempt boxes): ||c_{3/5}(q)||_2 <= min(1/50, sqrt((7/25)*D_+(q) + 6e-6)).
    #     By Minkowski's inequality in (R, U), since (x + alpha)^2 + beta^2 <= (x + sqrt(alpha^2 + beta^2))^2 for x, alpha, beta >= 0:
    #       sqrt(a_q^2 + b_q^2) <= ||c_{3/5}(q)||_2 + sqrt((dh_cap + (rho_0/d_0)*||e||_2)^2 + ((1/d_0)*||e||_2)^2).
    #     Verify strict closure for ALL V >= V_cut_30 := 3/100 = 0.030 (and compute exact clearance at V_min_band = 0.033751):
    D_cap = (F(1, 2500) - F(6, 10**6)) / F(7, 25)
    check(D_cap == F(197, 140000), "D_cap != 197/140000")
    alpha_ru = dh_cap + (rho0 / d0) * e_band_hi
    beta_ru = e_band_hi / d0
    shift_and_err_ru_hi = rat_sqrt_hi(alpha_ru * alpha_ru + beta_ru * beta_ru, 10**12)
    A_d_neg_hi = sqrt_d0.hi * (rat_sqrt_hi(F(6, 10**6), 10**12) + shift_and_err_ru_hi)
    A_d_cap_hi = sqrt_d0.hi * (F(1, 50) + shift_and_err_ru_hi)

    for V_chk in (F(3, 100), V_min_band):
        sq_V_lo = rat_sqrt_lo(V_chk, 10**12)
        sq_V_hi = rat_sqrt_hi(V_chk, 10**12)
        # Vertex strictly below V_chk on both branches:
        check(A_d_neg_hi / c_shell0 < sq_V_lo and A_d_cap_hi / c_shell0 < sq_V_lo, "11.61 V vertex check failed")
        # Monotonicity f'(D) > 0 across D in [0, D_cap]: (7/25)*sqrt(d0*V) > 1/50
        check(F(7, 25) * sqrt_d0.lo * sq_V_lo > F(1, 50), "11.61 D-monotonicity failed")
        # D <= 0 branch:
        exc_neg = (LAMBDA_REM_CAP - S_LO) + 2 * A_d_neg_hi * sq_V_hi - c_shell0 * V_chk
        # D >= D_cap (and max over [0, D_cap] at D = D_cap) branch:
        exc_cap = -D_cap + 2 * A_d_cap_hi * sq_V_hi - c_shell0 * V_chk
        check(exc_neg < 0 and exc_cap < 0, f"11.61 uncapped closure failed at V={fmt_dec(V_chk)}")

    sq_Vm_hi = rat_sqrt_hi(V_min_band, 10**12)
    worst_at_V_min = max(
        (LAMBDA_REM_CAP - S_LO) + 2 * A_d_neg_hi * sq_Vm_hi - c_shell0 * V_min_band,
        -D_cap + 2 * A_d_cap_hi * sq_Vm_hi - c_shell0 * V_min_band,
    )
    gap_below_S_high = -worst_at_V_min
    check(
        gap_below_S_high > F(817, 10**6),
        f"Upper-band V >= 0.080051 - u margin {fmt_dec(gap_below_S_high)} <= 0.000817",
    )
    gap_below_S = min(gap_below_S_low, gap_below_S_high)
    check(gap_below_S > F(817, 10**6), f"Peak uncapped V >= 0.080051 - u margin {fmt_dec(gap_below_S)} <= 0.000817")

    # 4. THEOREM 2(b): Three-Profile Extension of 8.13a to [2097/2500, 1727/2000] = [0.8388, 0.8635]
    #    (Using the UNSCALED Peak profile mu = 1 on [0.8388, 0.8525], Clearance > 4.3035e-6;
    #     min 3-slab clearance > 2.3606e-6 preserved; plus single-slab mu = 4001/4000 down to 0.83875!)
    eps_94 = F(94, 125)
    target_245 = F(713245, 10**6)
    ell0 = F(1057, 1250)
    beta0 = F(179, 1250)
    pi_hi = F(31415926535897932385, 10**19)
    check(PI.hi < pi_hi, "PI_HI does not upper-bound pi")

    cover = kast_cert["covers"]["peak_signed"]
    u_edges = [F(x) for x in cover["u_edges"]]
    v_edges = [F(x) for x in cover["v_edges"]]
    check(u_edges[0] == 0 and v_edges[0] == 0 and u_edges[-1] == u_band and v_edges[-1] == V_tot_cap, "KAST edges")

    # Re-evaluate KAST sigma_lo and max_quad_on_iv in pure zero-float rational arithmetic:
    u_star_lo = F(403448, 10**7)
    u_star_hi = F(403449, 10**7)

    def sigma_lo_kast(ul: F, uh: F) -> F:
        lo = F(0)
        if uh <= F(1, 100):
            lo = max(lo, F(113, 100000))  # STATUS 7.2.11: sigma(u) > 1.13e-3 on [0, 0.01]
        elif uh <= F(2, 100):
            lo = max(lo, F(49, 100000))   # STATUS 7.2.11: sigma(u) > 4.9e-4 on [0, 0.02]
        elif uh <= F(25, 1000):
            lo = max(lo, F(27, 100000))   # STATUS 7.2.11: sigma(u) > 2.7e-4 on [0, 0.025]
        elif uh <= F(3, 100):
            lo = max(lo, F(1, 10000))     # STATUS 7.2.11: sigma(u) > 1.0e-4 on [0, 0.03]
        if ul >= F(551, 100000) and uh <= u_band:
            # STATUS 2.7c: sigma(u) >= (27/25)*(u - u_*)^2 on [0.00551, 0.0463]
            if uh <= u_star_lo:
                diff = u_star_lo - uh
            elif ul >= u_star_hi:
                diff = ul - u_star_hi
            else:
                diff = F(0)
            lo = max(lo, F(27, 25) * diff * diff)
        return lo

    def max_quad_iv(qa: F, qb: F, qc: F, xl: F, xh: F) -> F:
        best = max(qa * xl * xl + qb * xl + qc, qa * xh * xh + qb * xh + qc)
        if qa < 0:
            x_vtx = -qb / (2 * qa)
            if xl < x_vtx < xh:
                best = max(best, qc - (qb * qb) / (4 * qa))
        return best

    GAMMA_A = F(7, 25)
    ETA_A = F(6, 10**6)
    kast_cells = []
    for ul, uh, strip in zip(u_edges, u_edges[1:], cover["strips"]):
        sig = sigma_lo_kast(ul, uh)
        c_hi = min(F(1, 50), rat_sqrt_hi(F(139, 1000) ** 2 * uh, 10**8), rat_sqrt_hi(42 * F(2, 25) * uh * uh, 10**8))
        e_hi = rat_sqrt_hi(F(7, 2000) ** 2 * uh, 10**10)
        ca, cb_err = rho0 * e_hi / d0, e_hi / d0
        v_cells = [(vl, min(vh, V_tot_cap - ul)) for vl, vh in zip(v_edges, v_edges[1:]) if vl <= V_tot_cap - ul]
        check(len(v_cells) == len(strip["cells"]), "KAST strip length mismatch")
        for (vl, vh), datum in zip(v_cells, strip["cells"]):
            slope = 2 * (min(uh + vh, V_tot_cap) - u_band) / d0
            if datum[0] == 1:
                cands = [(F(datum[1], 10), F(datum[2], 10**6))]
            else:
                cands = [(F(0), F(datum[1], 10**6))]
                if len(datum) == 4:
                    cands.append((F(datum[2], 10), F(datum[3], 10**6)))
            bnds = []
            for k_mix, z_mult in cands:
                if ul < F(1, 200):
                    k_mix = F(0)
                check(0 <= k_mix <= 1, "bad k_mix")
                A_c, B_c = F(31, 100) - slope + z_mult, F(2, 25) - slope + z_mult
                if min(A_c, B_c) <= 0:
                    continue
                v_ext = vh if z_mult >= 0 else vl
                corr = max_quad_iv(1 / A_c - k_mix / GAMMA_A, 2 * ca / A_c, ca * ca / A_c + cb_err * cb_err / B_c + z_mult * d0 * v_ext, F(0), c_hi)
                bnds.append(-sig + k_mix * ETA_A / GAMMA_A + corr)
            check(len(bnds) > 0, "no positive KAST completion")
            kast_cells.append((ul, vl, min(bnds)))

    check(F(1, 4) * d0 < F(314, 1000) and F(49, 625) < F(314, 1000), "s_A=1/2 trial norm cap failed")

    def certify_uncapped_peak_slab(sl_lo: F, sl_hi: F, mu: F) -> tuple[F, F]:
        check(sl_lo < sl_hi and mu >= 1, "invalid slab endpoints or scale")
        check(sl_lo * sl_lo >= 3 * pi_hi / 14 and sl_hi * sl_hi < F(314, 100) / 4, "3.5a threshold failed")
        H_sl = ((eps_94 / mu) ** 2) * (pi_hi / 4 - sl_lo * sl_lo)
        check(H_sl <= u_band, f"H_sl={fmt_dec_up(H_sl)} > 0.0463")
        dp = mu / eps_94 - p0
        # Branch A (u + V <= 0.080051): trial mu * xi_{3/5}^*, ||xi_{3/5}^*||^2 < 0.452*(V + W):
        dv_kast = dp - (mu - 1) * F(452, 1000)
        # Branch B (V > 0.080051 - u): trial mu * xi_{1/2}^*, ||xi_{1/2}^*||^2 < 0.314*(V + W):
        dv_half = dp - (mu - 1) * F(314, 1000)
        check(dp >= 0 and dv_kast >= 0 and dv_half >= 0, "shell-price signs failed")
        m_a = max(bnd - dp * ul - dv_kast * vl for ul, vl, bnd in kast_cells if ul <= H_sl and vl + F(3, 4) * ul <= F(3, 2) * H_sl)
        # Branch B (u + V > 0.080051) is nonempty only when 7*H_sl/4 > 0.080051 (since u <= H_sl and (3/4)u + V <= (3/2)H_sl
        # imply u + V <= 7*H_sl/4); there u <= H_sl and V > V_tot_cap - u >= V_tot_cap - H_sl, giving unpriced trial <= S_HI - gap_below_S
        # plus price increment -dp*u - dv_half*V <= -dv_half*(V_tot_cap - H_sl):
        if F(7, 4) * H_sl > V_tot_cap:
            overall_m = max(m_a, -gap_below_S - dv_half * (V_tot_cap - H_sl))
        else:
            overall_m = m_a
        row_val = max(t * t - 2 * mu * ell0 * t for t in (sl_lo, sl_hi)) + 2 * ((mu * beta0) ** 2) / eps_94 + mu * (S_HI + overall_m)
        return H_sl, target_245 - row_val

    # Three-slab cover of [0.8388, 0.8635] (unscaled mu=1 on [0.8388, 0.8525] + 1.0106 + 1.0158):
    slabs_3 = [
        (F(2097, 2500), F(341, 400), F(1), F(43035, 10**10)),             # [0.8388, 0.8525], mu = 1, > 4.3035e-6
        (F(341, 400), F(8592, 10000), F(5053, 5000), F(23606, 10**10)),   # [0.8525, 0.8592], mu = 1.0106, > 2.3606e-6
        (F(8592, 10000), F(1727, 2000), F(5079, 5000), F(102803, 10**10)), # [0.8592, 0.8635], mu = 1.0158, > 10.2803e-6
    ]
    check(slabs_3[0][0] == F(2097, 2500) and slabs_3[-1][1] == F(1727, 2000), "3-slab outer endpoints")
    prev_hi = slabs_3[0][0]
    clearances_3 = []
    for idx_s, (slo, shi, smu, sfloor) in enumerate(slabs_3):
        check(slo == prev_hi, "3-slab gap")
        prev_hi = shi
        h_s, cl_s = certify_uncapped_peak_slab(slo, shi, smu)
        if idx_s == 0:
            # Witness that 7*H/4 > 0.080051 on [0.8388, 0.8525] (which blocked 8.13a below 0.8393!):
            check(F(7, 4) * h_s > V_tot_cap, "expected 7*H/4 > 0.080051 on slab 1")
        check(cl_s > sfloor, f"3-slab[{idx_s}] clearance {fmt_dec(cl_s)} <= {fmt_dec(sfloor)}")
        clearances_3.append(cl_s)
    clearance_3_min = min(clearances_3)

    # Also certify single-slab extension down to t = 16775/20000 = 0.83875 at mu = 4001/4000 = 1.00025:
    h_83875, clearance_83875 = certify_uncapped_peak_slab(F(16775, 20000), F(8529, 10000), F(4001, 4000))
    check(F(7, 4) * h_83875 > V_tot_cap and clearance_83875 > F(3838, 10**10), "single-slab [0.83875, 0.8529] failed")

    # 5. Off-Peak All-(V, W) Consumer Corollaries on Row 7 ([0.831, 0.840]) & Row 6 ([0.822, 0.831]):
    #    Using exact phi_i(0) = sqrt(pi)*(a_i + (3/2)*b_i) and phi_i'(v) = j^(i)(v) nonincreasing:
    #    phi_i(u) <= phi_i(0) + sum_{[v_m, v_{m+1}] subset [0, u]} j_m.hi * (min(u, v_{m+1}) - v_m)!
    rows_94 = cent["eps_94_125"]["rows"]
    cap_500_701 = F(500, 701)
    offpeak_res = {}
    for tname, u_low_245, u_low_701, u_hi_245, V_jensen_245, V_neg_inc in [
        ("row7", F(17, 5000), F(19, 5000), F(47, 100), F(17, 250), F(14, 250)),
        ("row6", F(17, 5000), F(19, 5000), F(51, 100), F(89, 1000), F(37, 500)),
    ]:
        sp = TARGETS[tname]
        rw = rows_94[sp["row_idx0"]]
        ell_i, beta_i, S_up_i = F(rw["ell"]), F(rw["beta"]), F(rw["S_upper_accepted"])
        lo_i, hi_i = F(rw["lo"]), F(rw["hi"])
        check(lo_i == sp["lo"] and hi_i == sp["hi"], f"{tname}: interval mismatch vs central_94_125")
        check(ell_i - 2 * beta_i == sp["a"] and beta_i == sp["b"], f"{tname}: (a, b) mismatch vs central_94_125")
        check(F(rw["remote_u_cap_exact"]) <= sp["u_band"], f"{tname}: remote_u_cap_exact > certified fy u_band")

        p_i, rho_i, c_iso_i = sp["p"], sp["rho"], sp["c_iso"]
        d_i = 1 + rho_i * rho_i
        c_shell_i = c_iso_i * d_i
        a_lin_i = sp["c12_lin_cap"] + (rho_i / d_i) * sp["err_coeff"]
        b_lin_i = sp["err_coeff"] / d_i
        kappa_i = (a_lin_i * a_lin_i + b_lin_i * b_lin_i) / c_iso_i

        # Exact concave upper envelope of phi_i(u) = 2 E|L_i + sqrt(u)| from certified j^(i)(v) nodes:
        nds = nodes_by_target[tname]
        phi0_hi = (SQRT_PI * (sp["a"] + F(3, 2) * sp["b"])).hi

        def phi_upper_from_j(u_val: F) -> F:
            acc = phi0_hi
            for k in range(len(nds) - 1):
                v0, j0, _a0, _b0 = nds[k]
                v1 = nds[k + 1][0]
                if v0 >= u_val:
                    break
                seg = min(u_val, v1) - v0
                acc += j0[1] * seg
            return acc

        row_quad_hi = max(t * t - 2 * ell_i * t for t in (lo_i, hi_i)) + 2 * beta_i * beta_i / eps_94
        allow_245 = target_245 - row_quad_hi
        allow_701 = cap_500_701 - row_quad_hi
        check(allow_245 > S_up_i, f"{tname}: benchmark exceeds .713245")

        # (a) Low-u all-(V, W) closure: on [0, u_cut], phi_i(u) - (p_i - kappa_i)*u:
        #     Check derivative at u_low: since j^(i) is decreasing and j^(i)(0) > p_i - kappa_i on [0, 0.01]:
        check(nds[3][1][0] > p_i - kappa_i, f"{tname}: phi'(u) - (p_i - kappa_i) not positive on [0, 3/256]")
        check(phi_upper_from_j(u_low_245) - (p_i - kappa_i) * u_low_245 < allow_245, f"{tname}: low-u .713245 failed")
        check(phi_upper_from_j(u_low_701) - (p_i - kappa_i) * u_low_701 < allow_701, f"{tname}: low-u 500/701 failed")

        # (b) High-u all-(V, W) closure on u >= u_hi_245:
        #     For u >= u_hi_245, j^(i)(u) <= j^(i)(u_hi_245) < p_i - kappa_i, so phi_i(u) - (p_i - kappa_i)*u is strictly decreasing!
        idx_hi = next(k for k in range(len(nds)) if nds[k][0] <= u_hi_245 < nds[min(k + 1, len(nds) - 1)][0])
        check(nds[idx_hi][1][1] < p_i - kappa_i, f"{tname}: slope at u_hi_245 not negative")
        check(phi_upper_from_j(u_hi_245) - (p_i - kappa_i) * u_hi_245 < allow_245, f"{tname}: high-u .713245 failed")

        # (c) Full response band 0 <= u <= u_cap,i: large shell energy V >= V_band_245 closes below .713245!
        #     Maximize phi_i(u) - p_i*u over [0, u_band] via piecewise-linear concave upper envelope of phi_i(u) - p_i*u:
        rem_band_max = phi0_hi
        cur_phi = phi0_hi
        for k in range(len(nds) - 1):
            v0, j0, _a0, _b0 = nds[k]
            v1 = nds[k + 1][0]
            if v0 >= sp["u_band"]:
                break
            u_end = min(sp["u_band"], v1)
            cur_phi += j0[1] * (u_end - v0)
            rem_band_max = max(rem_band_max, cur_phi - p_i * u_end)

        e_b_hi = sp["err_coeff"] * rat_sqrt_hi(sp["u_band"], 10**10)
        aq_i = sp["fy_cap"] + (rho_i / d_i) * e_b_hi
        bq_i = e_b_hi / d_i
        ab2_i = aq_i * aq_i + bq_i * bq_i
        check(ab2_i / (d_i * c_iso_i * c_iso_i) < V_neg_inc < V_jensen_245, f"{tname}: band V vertex check failed")
        inc_neg_i = 2 * rat_sqrt_hi(ab2_i * d_i * V_neg_inc, 10**10) - c_shell_i * V_neg_inc
        check(inc_neg_i < 0, f"{tname}: shell+odd increment not strictly negative at V={fmt_dec(V_neg_inc)}")
        inc_band_i = 2 * rat_sqrt_hi(ab2_i * d_i * V_jensen_245, 10**10) - c_shell_i * V_jensen_245
        check(rem_band_max + inc_band_i < allow_245, f"{tname}: Jensen band V >= V_jensen_245 .713245 failed")

        offpeak_res[tname] = {
            "kappa_uncap_hi": fmt_dec_up(kappa_i, 8),
            "low_u_all_VW_cap_713245": f"{u_low_245.numerator}/{u_low_245.denominator}",
            "low_u_all_VW_cap_500_701": f"{u_low_701.numerator}/{u_low_701.denominator}",
            "high_u_all_VW_cap_713245": f"{u_hi_245.numerator}/{u_hi_245.denominator}",
            "full_band_V_neg_increment": f"{V_neg_inc.numerator}/{V_neg_inc.denominator}",
            "full_band_V_jensen_cap_713245": f"{V_jensen_245.numerator}/{V_jensen_245.denominator}",
        }

    return {
        "peak_kappa_uncap_hi": fmt_dec_up(kappa_uncap, 8),
        "peak_high_u_all_VW_min": "2/5",
        "peak_tilt_shift_fy": dh_fy,
        "peak_band_exempt_free_V_min": "3/100",
        "peak_band_V_min_above_kast": "33751/1000000",
        "peak_band_gap_below_S_lo": fmt_dec(gap_below_S, 8),
        "peak_band_pure_3_3_V_min": "19/500",
        "peak_band_pure_3_3_u_max_at_kast_bdy": "211/5000",
        "consumer_8_13a_3slab_interval": "[2097/2500, 1727/2000]",
        "consumer_8_13a_slab1_mu1_clearance_millionths": fmt_dec(clearances_3[0] * 10**6, 6),
        "consumer_8_13a_3slab_min_clearance_millionths": fmt_dec(clearance_3_min * 10**6, 6),
        "consumer_8_13a_single_slab_83875_clearance_millionths": fmt_dec(clearance_83875 * 10**6, 6),
        "offpeak_rows_94_125": offpeak_res,
    }


# ============================================================================
# 5. Master Verification Entrypoint & CLI
# ============================================================================
def verify_bundle(code_dir: Path, repo_root: Path, check_cpp_hash: bool = True) -> dict:
    cpp_path = code_dir / "certify_kernels_half_tilt.cpp"
    check(cpp_path.is_file(), f"missing C++ source {cpp_path}")
    cpp_bytes = cpp_path.read_bytes()
    cpp_text = cpp_bytes.decode("utf-8")
    check("#ifdef NDEBUG" in cpp_text and "#error" in cpp_text, "missing compile-time #ifdef NDEBUG guard in C++")
    cpp_sha = hashlib.sha256(cpp_bytes).hexdigest()

    cert_path = code_dir / "cert_kernels.json"
    check(cert_path.is_file(), f"missing certificate {cert_path}")
    check(cert_path.stat().st_size < 300000, "cert_kernels.json exceeds 300,000 B limit")
    cdata = json.loads(cert_path.read_text(encoding="utf-8"), parse_float=F)

    if check_cpp_hash:
        check(cdata.get("cpp_sha256") == cpp_sha, "cert_kernels.json cpp_sha256 mismatch")
    check(cdata.get("format") == "abel-gaussian-kernels-v1", "cert_kernels.json bad format")
    check(cdata.get("self_tests_passed") is True, "cert_kernels.json self_tests_passed != True")

    rc = cdata.get("rounding_controls", {})
    t10_l, t10_h = parse_iv(rc.get("tenth"))
    i24_l, i24_h = parse_iv(rc.get("inv24"))
    check(t10_l < F(1, 10) <= t10_h, "rounding_controls.tenth fails outward enclosure of 1/10")
    check(i24_l <= F(1, 24) <= i24_h and i24_l < i24_h, "rounding_controls.inv24 fails outward enclosure of 1/24")

    _weights_hi, t_grid = build_exp_grid(1800, 18)
    tdict = cdata.get("targets", {})
    check(isinstance(tdict, dict) and set(tdict.keys()) == set(TARGETS.keys()), "targets keys mismatch")

    kernels_summary = {}
    nodes_by_target = {}
    for name, sp in TARGETS.items():
        ksum, nds = verify_target_kernels(name, sp, tdict[name], t_grid)
        kernels_summary[name] = ksum
        nodes_by_target[name] = nds

    thm2_summary = verify_peak_band_uncapped_and_consumers(repo_root, nodes_by_target, t_grid)

    return {
        "cpp_sha256": cpp_sha,
        "kernels": kernels_summary,
        "theorem2_uncapped_closures": thm2_summary,
    }


def main() -> None:
    here = Path(__file__).resolve().parent
    default_root = here.parents[3]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--code-dir", type=Path, default=here)
    parser.add_argument("--repo-root", type=Path, default=default_root)
    parser.add_argument("--replay-cpp", action="store_true")
    parser.add_argument("--quiet", action="store_true")
    args = parser.parse_args()

    if args.replay_cpp:
        cxx = shutil.which("clang++") or shutil.which("g++")
        check(cxx is not None, "no C++17 compiler (clang++ or g++) found for --replay-cpp")
        cpp_path = args.code_dir / "certify_kernels_half_tilt.cpp"
        cpp_sha = hashlib.sha256(cpp_path.read_bytes()).hexdigest()
        with tempfile.TemporaryDirectory() as td:
            td_path = Path(td)
            exe = td_path / "certify_kernels_half_tilt"
            subprocess.run(
                [
                    cxx,
                    "-O2",
                    "-ffp-contract=off",
                    "-frounding-math",
                    "-Wno-unknown-pragmas",
                    "-std=c++17",
                    "-pthread",
                    "-Wall",
                    "-Wextra",
                    "-Werror",
                    str(cpp_path),
                    "-o",
                    str(exe),
                ],
                check=True,
            )
            subprocess.run([str(exe), "--control-bad-rho"], check=True)
            out_json = td_path / "cert_kernels.json"
            subprocess.run([str(exe), "--out", str(out_json)], check=True)
            shutil.copy2(cpp_path, td_path / "certify_kernels_half_tilt.cpp")
            txt = out_json.read_text(encoding="utf-8")
            out_json.write_text('{"cpp_sha256":"' + cpp_sha + '",' + txt[1:], encoding="utf-8")
            summary = verify_bundle(td_path, args.repo_root, check_cpp_hash=True)
            if not args.quiet:
                print(json.dumps(summary, indent=2))
                print("FULL C++ REPLAY & ZERO-FLOAT AUDIT PASSED!")
            return

    summary = verify_bundle(args.code_dir, args.repo_root, check_cpp_hash=True)
    if not args.quiet:
        print(json.dumps(summary, indent=2))
        print("ALL CHECKS PASSED: Band-Uncapped Six-Sector Closure & Off-Peak Kernel Bounds certified!")


if __name__ == "__main__":
    main()
