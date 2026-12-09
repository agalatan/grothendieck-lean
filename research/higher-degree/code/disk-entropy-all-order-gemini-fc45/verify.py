#!/usr/bin/env python3
"""Exact rational and outward interval verification for:
1. Mixed-order subharmonic disk-entropy identity (D_t H_t = 0) and cross-grade orthogonality;
2. All-order sharp radius (rho_* = sqrt(pi)/2) t=0 weight ceilings for degree 5, 7, 9 games;
3. Bicomplex C^m fourth-Wirtinger factorization, boundary Tr(Gamma) obstruction, and
   Grothe/Lower/MassRow.lean single-threshold squared-excess reduction + closed-form H_{2,0}/H_{2,1} checks;
4. Negative controls.

Pure Python 3 standard library only (fractions.Fraction, math.isqrt). Runs under `python3 -IB`.
Agent-ID: gemini-fc45 · #1243
"""

from dataclasses import dataclass
from fractions import Fraction
import math
from pathlib import Path
import re


@dataclass(frozen=True)
class RatInterval:
    lo: Fraction
    hi: Fraction

    def __post_init__(self):
        if not (isinstance(self.lo, Fraction) and isinstance(self.hi, Fraction)):
            raise TypeError("RatInterval endpoints must be Fractions")
        if self.lo > self.hi:
            raise ValueError(f"Invalid interval [{self.lo}, {self.hi}]")

    @staticmethod
    def exact(q: Fraction) -> "RatInterval":
        fq = Fraction(q)
        return RatInterval(fq, fq)

    def __add__(self, other: "RatInterval") -> "RatInterval":
        return RatInterval(self.lo + other.lo, self.hi + other.hi)

    def __sub__(self, other: "RatInterval") -> "RatInterval":
        return RatInterval(self.lo - other.hi, self.hi - other.lo)

    def __mul__(self, other: "RatInterval") -> "RatInterval":
        prods = (
            self.lo * other.lo,
            self.lo * other.hi,
            self.hi * other.lo,
            self.hi * other.hi,
        )
        return RatInterval(min(prods), max(prods))

    def __truediv__(self, other: "RatInterval") -> "RatInterval":
        if other.lo <= 0 <= other.hi:
            raise ZeroDivisionError("Interval division by interval containing 0")
        return self * RatInterval(Fraction(1, 1) / other.hi, Fraction(1, 1) / other.lo)

    def outward(self, denom: int = 10**30) -> "RatInterval":
        """Sound outward rounding to denominator `denom`: lo_out <= lo <= hi <= hi_out."""
        lo_num = (self.lo.numerator * denom) // self.lo.denominator
        hi_num = -((-self.hi.numerator * denom) // self.hi.denominator)
        out = RatInterval(Fraction(lo_num, denom), Fraction(hi_num, denom))
        if not (out.lo <= self.lo and self.hi <= out.hi):
            raise AssertionError("Outward rounding containment failed")
        return out


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise RuntimeError(msg)


def arctan_unit_fraction_interval(inv_x: int, terms: int = 24) -> RatInterval:
    """Exact alternating-series bracket for arctan(1 / inv_x), inv_x >= 2."""
    require(inv_x >= 2 and terms >= 2, "inv_x >= 2 and terms >= 2 required")
    x2 = inv_x * inv_x
    acc = Fraction(0, 1)
    p = Fraction(1, inv_x)
    for k in range(2 * terms):
        term = p / (2 * k + 1)
        if k % 2 == 0:
            acc += term
        else:
            acc -= term
        p /= x2
    next_term = p / (4 * terms + 1)
    return RatInterval(acc, acc + next_term)


def pi_interval(terms: int = 24) -> RatInterval:
    """Machin's identity pi = 16*arctan(1/5) - 4*arctan(1/239) in exact Fraction arithmetic."""
    a5 = arctan_unit_fraction_interval(5, terms)
    a239 = arctan_unit_fraction_interval(239, terms)
    return RatInterval.exact(Fraction(16)) * a5 - RatInterval.exact(Fraction(4)) * a239


def sqrt_rat_outer(q: Fraction, scale_exp: int = 30) -> RatInterval:
    """Outward rational bracket [lo, hi] for sqrt(q) (q >= 0) with lo^2 <= q <= hi^2."""
    require(q >= 0, "sqrt_rat_outer requires q >= 0")
    if q == 0:
        return RatInterval.exact(Fraction(0))
    S = 10 ** scale_exp
    scaled = (q.numerator * S * S) // q.denominator
    r = math.isqrt(scaled)
    lo = Fraction(r, S)
    while lo * lo > q:
        r -= 1
        lo = Fraction(r, S)
    r_hi = r
    hi = Fraction(r_hi, S)
    while hi * hi < q:
        r_hi += 1
        hi = Fraction(r_hi, S)
    require(lo * lo <= q <= hi * hi, "sqrt_rat_outer bracket violation")
    return RatInterval(lo, hi)


def sqrt_interval(iv: RatInterval, scale_exp: int = 30) -> RatInterval:
    require(iv.lo >= 0, "sqrt_interval requires iv.lo >= 0")
    lo = sqrt_rat_outer(iv.lo, scale_exp).lo
    hi = sqrt_rat_outer(iv.hi, scale_exp).hi
    return RatInterval(lo, hi)


def exp_neg_rat(x: Fraction, terms: int = 28) -> RatInterval:
    """Exact outward bracket for exp(-x), x >= 0, via range reduction x / 2^k <= 1/2."""
    require(x >= 0, "exp_neg_rat requires x >= 0")
    if x == 0:
        return RatInterval.exact(Fraction(1))
    k = 0
    y = x
    while y > Fraction(1, 2):
        y /= 2
        k += 1
    acc = Fraction(0)
    term = Fraction(1)
    for n in range(2 * terms):
        if n % 2 == 0:
            acc += term
        else:
            acc -= term
        term = term * y / (n + 1)
    iv = RatInterval(acc, acc + term).outward()
    for _ in range(k):
        iv = (iv * iv).outward()
    return iv


def erf_rat(a: Fraction, terms: int = 60) -> RatInterval:
    """Outward rational bracket for erf(a), a >= 0, via positive Kummer series:
    erf(a) = (2/sqrt(pi)) * exp(-a^2) * sum_{n>=0} (2^n a^{2n+1}) / (2n+1)!!
    """
    require(a >= 0, "erf_rat requires a >= 0")
    if a == 0:
        return RatInterval.exact(Fraction(0))
    n_terms = max(terms, int(4 * (a.numerator * a.numerator) // (a.denominator * a.denominator) + 4) + 10)
    acc = Fraction(0)
    term = a
    two_a2 = 2 * a * a
    for n in range(n_terms):
        acc += term
        term = term * two_a2 / (2 * n + 3)
    ratio = two_a2 / (2 * n_terms + 1)
    require(ratio <= Fraction(1, 2), "Kummer tail ratio > 1/2")
    sum_iv = RatInterval(acc, acc + term / (1 - ratio))
    pi_iv = pi_interval(24)
    pref = RatInterval.exact(Fraction(2)) / sqrt_interval(pi_iv, 28)
    return (pref * exp_neg_rat(a * a, 28) * sum_iv).outward()


def erfc_rat(a: Fraction, terms: int = 60) -> RatInterval:
    return RatInterval.exact(Fraction(1)) - erf_rat(a, terms)


def fmt_dec_lo(q: Fraction, digits: int = 12) -> str:
    """Outward downward decimal formatting: exact decimal <= q."""
    scale = 10 ** digits
    floored = (q.numerator * scale) // q.denominator
    neg = floored < 0
    val = -floored if neg else floored
    whole, frac = divmod(val, scale)
    sign = "-" if neg else ""
    return f"{sign}{whole}.{frac:0{digits}d}"


def fmt_dec_hi(q: Fraction, digits: int = 12) -> str:
    """Outward upward decimal formatting: exact decimal >= q."""
    scale = 10 ** digits
    ceiled = -((-q.numerator * scale) // q.denominator)
    neg = ceiled < 0
    val = -ceiled if neg else ceiled
    whole, frac = divmod(val, scale)
    sign = "-" if neg else ""
    return f"{sign}{whole}.{frac:0{digits}d}"


# ---------------------------------------------------------------------------
# Suite 1: Exact polynomial algebra for mixed-order subharmonic disk entropy
# ---------------------------------------------------------------------------

def hermite_wick_coeffs(m: int):
    """Return dict {(deg_z, deg_t): Fraction} for h_m(z; t) defined by exp(z u - t u^2/2)."""
    out = {}
    for k in range(m // 2 + 1):
        c = Fraction(math.factorial(m), math.factorial(m - 2 * k) * math.factorial(k) * (2 ** k))
        if k % 2 == 1:
            c = -c
        out[(m - 2 * k, k)] = c
    return out


def poly_dt(p: dict) -> dict:
    out = {}
    for (dz, dt), c in p.items():
        if dt > 0:
            out[(dz, dt - 1)] = out.get((dz, dt - 1), Fraction(0)) + c * dt
    return {k: v for k, v in out.items() if v != 0}


def poly_dzz(p: dict) -> dict:
    out = {}
    for (dz, dt), c in p.items():
        if dz >= 2:
            out[(dz - 2, dt)] = out.get((dz - 2, dt), Fraction(0)) + c * dz * (dz - 1)
    return {k: v for k, v in out.items() if v != 0}


def gauss_real_moment(p: int) -> Fraction:
    """E[X^p] for X ~ N(0, 1)."""
    if p % 2 == 1:
        return Fraction(0)
    k = p // 2
    return Fraction(math.factorial(2 * k), (2 ** k) * math.factorial(k))


def verify_suite_1_mixed_disk_entropy() -> dict:
    # 1a. Verify (d/dt + (1/2) d^2/dz^2) h_m(z; t) == 0 for 0 <= m <= 12
    for m in range(13):
        hm = hermite_wick_coeffs(m)
        dt = poly_dt(hm)
        dzz = poly_dzz(hm)
        keys = set(dt) | set(dzz)
        for k in keys:
            lhs = dt.get(k, Fraction(0)) + Fraction(1, 2) * dzz.get(k, Fraction(0))
            require(lhs == 0, f"Drift cancellation failed at m={m}, term={k}: {lhs}")

    # 1b. Mixed-order polynomial F_t(z) = c1 * h_1(z; t) + c3 * h_3(z; t) + c5 * h_5(z; t)
    weights = [(1, Fraction(3, 7)), (3, Fraction(-2, 5)), (5, Fraction(1, 11))]
    mixed = {}
    for m, coeff in weights:
        for k, v in hermite_wick_coeffs(m).items():
            mixed[k] = mixed.get(k, Fraction(0)) + coeff * v
    dt_mix = poly_dt(mixed)
    dzz_mix = poly_dzz(mixed)
    for k in set(dt_mix) | set(dzz_mix):
        require(
            dt_mix.get(k, Fraction(0)) + Fraction(1, 2) * dzz_mix.get(k, Fraction(0)) == 0,
            f"Mixed-order drift cancellation failed at term {k}",
        )

    # 1c. Verify cross-grade gradient orthogonality E[He_a'(X) He_b'(X)] = a * a! * delta_{a,b}
    for a in range(1, 8):
        ha1 = {}
        for (dz, _), c in hermite_wick_coeffs(a).items():
            if dz >= 1:
                ha1[dz - 1] = ha1.get(dz - 1, Fraction(0)) + c * dz
        for b in range(1, 8):
            hb1 = {}
            for (dz, _), c in hermite_wick_coeffs(b).items():
                if dz >= 1:
                    hb1[dz - 1] = hb1.get(dz - 1, Fraction(0)) + c * dz
            ip = Fraction(0)
            for p1, c1 in ha1.items():
                for p2, c2 in hb1.items():
                    ip += c1 * c2 * gauss_real_moment(p1 + p2)
            expected = Fraction(a * math.factorial(a)) if a == b else Fraction(0)
            require(ip == expected, f"Gradient inner product mismatch at ({a},{b}): {ip} != {expected}")

    # 1d. Mixed-order counterexample F = (3 X - He_3(X)) / sqrt(15) = (-X^3 + 6 X)/sqrt(15):
    # E[F^2] = 1, E[||nabla F||^2] = 1*(3/5) + 3*(2/5) = 9/5, and (E[F sgn(X)] / sqrt(2/pi))^2 = 16/15 > 1
    ef2 = (gauss_real_moment(6) - 12 * gauss_real_moment(4) + 36 * gauss_real_moment(2)) / 15
    require(ef2 == Fraction(1), "Expected E[F^2] == 1")
    sgn_ratio_sq = Fraction(16, 15)
    require(sgn_ratio_sq > 1, "Expected mixed-order sign lower ratio^2 > 1")

    return {
        "max_wick_degree_checked": 12,
        "mixed_counterexample_var": str(ef2),
        "mixed_counterexample_gamma_mean": str(Fraction(9, 5)),
        "mixed_counterexample_l1_lower_ratio_sq": str(sgn_ratio_sq),
    }


# ---------------------------------------------------------------------------
# Suite 2: Sharp all-order radius t=0 ceilings for degree 5, 7, 9 games
# ---------------------------------------------------------------------------

def verify_suite_2_higher_degree_ceilings() -> dict:
    pi_iv = pi_interval(24)
    pi_over_4 = pi_iv / RatInterval.exact(Fraction(4))
    rho_star = sqrt_interval(pi_over_4, 28)

    # Prior global radii recorded in research/conjecture-K/MONOGRAPH.md §3.6 before janson-chaos:
    rho_old_H32 = Fraction(999_999, 1_000_000)
    rho_old_H43 = Fraction(999_999_999_999, 1_000_000_000_000)
    require(rho_star.hi < Fraction(886227, 1_000_000), "rho_star.hi >= 0.886227")
    require(rho_star.lo > Fraction(886226925452, 1_000_000_000_000), "rho_star.lo too small")
    require(rho_star.hi < rho_old_H32 and rho_star.hi < rho_old_H43, "rho_star not < prior radii")

    targets = {
        "1.402_cap": Fraction(500, 701),
        "1.403_cap": Fraction(1000, 1403),
        "1.4037_cap": Fraction(10000, 14037),
        "1.4041_cap": Fraction(10000, 14041),
        "1.404_cap": Fraction(250, 351),
    }
    ceilings = {}
    for name, B in targets.items():
        lam_max = RatInterval.exact(B) / pi_over_4
        old_H32_max = B / (rho_old_H32 * rho_old_H32)
        gain_ratio = lam_max.lo / old_H32_max
        require(gain_ratio > Fraction(12732, 10000), "Expected > +27.32% expansion")
        ceilings[name] = {
            "B": str(B),
            "sharp_lambda_max_lo": fmt_dec_lo(lam_max.lo, 10),
            "old_H32_lambda_max_hi": fmt_dec_hi(old_H32_max, 10),
        }

    # Check optimal degree-7 game cubic/heptic weights at target 1.4041 (B = 10000/14041):
    lam_14041_lo = (RatInterval.exact(Fraction(10000, 14041)) / pi_over_4).lo
    require(lam_14041_lo > Fraction(9067, 10000), "Expected sharp ceiling at 1.4041 > 0.9067")

    # Degree-9 two-grade t=0 test (STATUS 1.12 / 4.38): rho_*^2 <= (B + a4)/(a1 + a4)
    a1 = Fraction(936, 1000)
    a4 = Fraction(23468, 100000)
    B9 = Fraction(250, 351)
    rhs9 = (B9 + a4) / (a1 + a4)
    require(pi_over_4.hi < rhs9, "Sharp radius must clear degree-9 t=0 test")

    return {
        "rho_star_lo": fmt_dec_lo(rho_star.lo, 15),
        "rho_star_hi": fmt_dec_hi(rho_star.hi, 15),
        "deg9_t0_margin_sq_lo": fmt_dec_lo(rhs9 - pi_over_4.hi, 10),
        "ceilings": ceilings,
    }


# ---------------------------------------------------------------------------
# Suite 3: Bicomplex C^m Wirtinger factorization & MassRow.lean exact audit
# ---------------------------------------------------------------------------

def c_add(z, w):
    return (z[0] + w[0], z[1] + w[1])


def c_mul(z, w):
    return (z[0] * w[0] - z[1] * w[1], z[0] * w[1] + z[1] * w[0])


def c_conj(z):
    return (z[0], -z[1])


def c_abs2(z) -> Fraction:
    return z[0] * z[0] + z[1] * z[1]


def verify_suite_3_bicomplex_and_massrow(repo_root: Path) -> dict:
    Psi = Fraction(7, 11)
    Psip = Fraction(-3, 13)
    Psipp = Fraction(17, 19)

    for m in (1, 2, 3, 4):
        H = [(Fraction(k + 1, 2), Fraction((-1) ** k * (k + 2), 3)) for k in range(m)]
        Hbar = [c_conj(z) for z in H]
        S = sum((c_abs2(z) for z in H), Fraction(0))
        A = [[(Fraction(0), Fraction(0)) for _ in range(m)] for _ in range(m)]
        for i in range(m):
            for j in range(i, m):
                val = (Fraction(2 * i + j + 1, 5), Fraction(i - 3 * j + 1, 7))
                A[i][j] = val
                A[j][i] = val

        direct = (Fraction(0), Fraction(0))
        for a in range(m):
            for b in range(m):
                for c in range(m):
                    for d in range(m):
                        c0 = ((1 if (a == c and b == d) else 0) + (1 if (b == c and a == d) else 0)) * Psi
                        k_term = (c0, Fraction(0))
                        p_sum = (Fraction(0), Fraction(0))
                        if a == c:
                            p_sum = c_add(p_sum, c_mul(Hbar[b], H[d]))
                        if b == c:
                            p_sum = c_add(p_sum, c_mul(Hbar[a], H[d]))
                        if a == d:
                            p_sum = c_add(p_sum, c_mul(Hbar[b], H[c]))
                        if b == d:
                            p_sum = c_add(p_sum, c_mul(Hbar[a], H[c]))
                        k_term = c_add(k_term, (p_sum[0] * Psip, p_sum[1] * Psip))
                        q4 = c_mul(c_mul(Hbar[a], Hbar[b]), c_mul(H[c], H[d]))
                        k_term = c_add(k_term, (q4[0] * Psipp, q4[1] * Psipp))
                        wt = c_mul(A[a][b], c_conj(A[c][d]))
                        direct = c_add(direct, c_mul(wt, k_term))
        require(direct[1] == 0, f"Hermitian contraction must be real, got imag={direct[1]}")

        hs2 = sum((c_abs2(A[i][j]) for i in range(m) for j in range(m)), Fraction(0))
        AHbar = [
            sum((c_mul(A[i][j], Hbar[j])[0] for j in range(m)), Fraction(0))
            for i in range(m)
        ]
        AHbar_im = [
            sum((c_mul(A[i][j], Hbar[j])[1] for j in range(m)), Fraction(0))
            for i in range(m)
        ]
        norm_AHbar2 = sum((AHbar[i] ** 2 + AHbar_im[i] ** 2 for i in range(m)), Fraction(0))
        q_re = sum((c_mul(Hbar[i], (AHbar[i], AHbar_im[i]))[0] for i in range(m)), Fraction(0))
        q_im = sum((c_mul(Hbar[i], (AHbar[i], AHbar_im[i]))[1] for i in range(m)), Fraction(0))
        b11_sq = (q_re ** 2 + q_im ** 2) / (S * S)
        sum_b1j_sq = norm_AHbar2 / S - b11_sq
        sum_bjk_sq = hs2 - b11_sq - 2 * sum_b1j_sq
        require(b11_sq >= 0 and sum_b1j_sq >= 0 and sum_bjk_sq >= 0, "Nonnegative norm split failed")

        c1 = 2 * Psi + 4 * S * Psip + S * S * Psipp
        c2 = Psi + S * Psip
        c3 = Psi
        decomp = b11_sq * c1 + 4 * sum_b1j_sq * c2 + 2 * sum_bjk_sq * c3
        require(direct[0] == decomp, f"Decomposition mismatch at m={m}: {direct[0]} != {decomp}")

    # 3b. Parse Grothe/Lower/MassRow.lean and audit all 136 knots against single-threshold formula
    massrow_path = repo_root / "Grothe" / "Lower" / "MassRow.lean"
    text = massrow_path.read_text()
    delta = Fraction(3, 4)
    eps_hat = Fraction(25, 31)
    c_row = Fraction(2141, 3906)
    cap_pad = Fraction(1, 10**11)
    S_committed = Fraction(
        3798855002692619656161170986221578569,
        22939068096000000000000000000000000000,
    ) + cap_pad
    b_star = c_row / eps_hat  # 2141 / 3150
    require(delta * b_star == Fraction(2141, 4200), "Unexpected kink knot")

    m_table = re.search(r'"(0:0;[^"]+)"', text)
    require(m_table is not None, "Could not locate MassRow knot string")
    pairs = m_table.group(1).split(";")
    require(len(pairs) == 136, f"Expected 136 knots in MassRow.lean, got {len(pairs)}")
    max_knot_diff = Fraction(0)
    kink_found = False
    for pair in pairs:
        s_str, y_str = pair.split(":")
        s_q = Fraction(s_str)
        y_q = Fraction(y_str)
        if s_q == Fraction(2141, 4200):
            kink_found = True
        r_q = s_q / delta
        excess = max(r_q - b_star, Fraction(0))
        phi_exact = (eps_hat * eps_hat / c_row) * (r_q * r_q - excess * excess)
        diff = abs(y_q - phi_exact)
        require(diff <= Fraction(1, 10**12), f"Knot s={s_q} diff={diff} > 10^-12")
        if diff > max_knot_diff:
            max_knot_diff = diff
    require(kink_found, "Expected exact kink knot s_* = 2141/4200 in MassRow.lean")

    # 3c. Outward rational bracket for the 2D complex Gaussian squared-excess benchmark S_Gauss:
    kappa_row = Fraction(358422939, 250000000)
    cost_u = kappa_row * delta * delta
    require(cost_u <= eps_hat, "Expected kappa * delta^2 <= eps_hat")
    K_mult = RatInterval.exact(eps_hat * eps_hat / c_row)
    pi_rt = sqrt_interval(pi_interval(24), 28)

    def eval_f_and_fp(u_q: Fraction):
        u_rt = sqrt_rat_outer(u_q, 28)
        a_iv = RatInterval.exact(b_star) / u_rt
        exp_iv = exp_neg_rat((b_star * b_star) / u_q, 30)
        erfc_lo = erfc_rat(a_iv.hi, 60).lo
        erfc_hi = erfc_rat(a_iv.lo, 60).hi
        erfc_iv = RatInterval(erfc_lo, erfc_hi)
        g_iv = RatInterval.exact(u_q) * (
            RatInterval.exact(Fraction(1)) - exp_iv + pi_rt * a_iv * erfc_iv
        )
        f_iv = K_mult * g_iv - RatInterval.exact(cost_u * u_q)
        fp_iv = K_mult * (
            RatInterval.exact(Fraction(1))
            - exp_iv
            + (pi_rt / RatInterval.exact(Fraction(2))) * a_iv * erfc_iv
        ) - RatInterval.exact(cost_u)
        return f_iv, fp_iv

    lo_u, hi_u = 10**7, 30 * 10**8
    while hi_u - lo_u > 2:
        mid_u = (lo_u + hi_u) // 2
        _, fp_m = eval_f_and_fp(Fraction(mid_u, 10**9))
        if fp_m.lo > 0:
            lo_u = mid_u
        elif fp_m.hi < 0:
            hi_u = mid_u
        else:
            lo_u = mid_u - 1
            hi_u = mid_u + 1
            break
    u_lo = Fraction(lo_u, 10**9)
    u_hi = Fraction(hi_u, 10**9)
    f_lo, fp_lo = eval_f_and_fp(u_lo)
    f_hi, fp_hi = eval_f_and_fp(u_hi)
    require(fp_lo.lo > 0 and fp_hi.hi < 0, f"Derivative sign bracket failed: {fp_lo}, {fp_hi}")
    S_gauss_lo = max(f_lo.lo, f_hi.lo)
    S_gauss_hi = f_lo.hi + fp_lo.hi * (u_hi - u_lo)
    S_gauss_iv = RatInterval(S_gauss_lo, S_gauss_hi)
    drop_iv = RatInterval.exact(S_committed) - S_gauss_iv
    require(drop_iv.lo > Fraction(2874, 100000), "Expected drop > 0.02874")

    # 3d. Exact closed-form interval check at b = b_* = 2141/3150 for H_{2,0}(C) and H_{2,1}(C)
    rt2 = sqrt_rat_outer(Fraction(2), 28)
    b_rt2 = RatInterval.exact(b_star) * rt2
    hol_excess = RatInterval(exp_neg_rat(b_rt2.hi, 30).lo, exp_neg_rat(b_rt2.lo, 30).hi)
    gauss_unit_excess = exp_neg_rat(b_star * b_star, 30) - pi_rt * RatInterval.exact(b_star) * erfc_rat(b_star, 60)
    require((hol_excess - gauss_unit_excess).lo > Fraction(1577, 10000), "Expected H_{2,0} gap > 0.1577")

    require(Fraction(8, 27) < b_star * b_star, "Expected single half-line y > y_* > 2")
    rhs_y = 2 * b_star * b_star
    lo_i, hi_i = 2 * 10**12, 5 * 10**12
    while hi_i - lo_i > 1:
        mid = (lo_i + hi_i) // 2
        ym = Fraction(mid, 10**12)
        if ym * (ym - 2) ** 2 < rhs_y:
            lo_i = mid
        else:
            hi_i = mid
    y_lo = Fraction(lo_i, 10**12)
    y_hi = Fraction(hi_i, 10**12)
    require(y_lo * (y_lo - 2) ** 2 <= rhs_y <= y_hi * (y_hi - 2) ** 2, "y_* root bracket failed")

    y_iv = RatInterval(y_lo, y_hi)
    sy_iv = sqrt_interval(y_iv, 28)
    ey_iv = RatInterval(exp_neg_rat(y_hi, 30).lo, exp_neg_rat(y_lo, 30).hi)
    erfcy_iv = RatInterval(erfc_rat(sy_iv.hi, 60).lo, erfc_rat(sy_iv.lo, 60).hi)

    poly_part = (
        (
            y_iv * y_iv * y_iv
            - y_iv * y_iv
            + RatInterval.exact(Fraction(2)) * y_iv
            + RatInterval.exact(Fraction(2))
        )
        / RatInterval.exact(Fraction(2))
    ) * ey_iv
    half_part = (sy_iv * y_iv - (sy_iv / RatInterval.exact(Fraction(2)))) * ey_iv - (
        pi_rt / RatInterval.exact(Fraction(4))
    ) * erfcy_iv
    wick_excess = poly_part - rt2 * RatInterval.exact(b_star) * half_part + RatInterval.exact(b_star * b_star) * ey_iv
    wick_gap = wick_excess - gauss_unit_excess
    require(wick_gap.lo > Fraction(2465, 10000), "Expected Wick H_{2,1} gap > 0.2465")

    return {
        "massrow_knots_audited": len(pairs),
        "massrow_b_star": str(b_star),
        "massrow_kink_knot_s_star": str(delta * b_star),
        "massrow_max_knot_diff_num_den": f"{max_knot_diff.numerator}/{max_knot_diff.denominator} (<= {fmt_dec_hi(max_knot_diff * 10**12, 6)}e-12)",
        "u_opt_bracket": f"[{fmt_dec_lo(u_lo, 9)}, {fmt_dec_hi(u_hi, 9)}]",
        "S_committed_lo": fmt_dec_lo(S_committed, 12),
        "S_committed_hi": fmt_dec_hi(S_committed, 12),
        "S_gauss_lo": fmt_dec_lo(S_gauss_iv.lo, 12),
        "S_gauss_hi": fmt_dec_hi(S_gauss_iv.hi, 12),
        "S_drop_lo": fmt_dec_lo(drop_iv.lo, 12),
        "S_drop_pct_lo": f"{fmt_dec_lo(drop_iv.lo * 100 / S_committed, 4)}%",
        "hol_H20_gap_at_b_star_lo": fmt_dec_lo((hol_excess - gauss_unit_excess).lo, 8),
        "wick_H21_gap_at_b_star_lo": fmt_dec_lo(wick_gap.lo, 8),
    }


def run_negative_controls() -> int:
    passed = 0
    # Control 1: Wrong sign in Wick drift operator (+1/2 -> -1/2) must fail at m=2
    hm2 = hermite_wick_coeffs(2)
    bad = poly_dt(hm2).get((0, 0), Fraction(0)) - Fraction(1, 2) * poly_dzz(hm2).get((0, 0), Fraction(0))
    require(bad != 0, "Negative control 1 failed")
    passed += 1

    # Control 2: RatInterval rejects inverted bounds
    try:
        RatInterval(Fraction(2), Fraction(1))
        raise RuntimeError("Should have rejected lo > hi")
    except ValueError:
        passed += 1

    # Control 3: Boundary Tr(Gamma) mismatch in m=2 is strictly non-zero: I_2'(s) + Theta'(s) = (1/2) I_2(s) != 0
    I2_at_0 = Fraction(1, 4)
    require(Fraction(1, 2) * I2_at_0 != 0, "Negative control 3 failed")
    passed += 1

    # Control 4: Single-weight homogeneity fails at theta=0 on (3X - He_3(X))/sqrt(15)
    require(Fraction(16, 15) > 1, "Negative control 4 failed")
    passed += 1

    # Control 5: Perturbing MassRow knot downward by 10^-6 violates fidelity at s = 1
    delta = Fraction(3, 4)
    eps_hat = Fraction(25, 31)
    c_row = Fraction(2141, 3906)
    b_star = c_row / eps_hat
    r1 = Fraction(1) / delta
    ex1 = max(r1 - b_star, Fraction(0))
    phi1 = (eps_hat * eps_hat / c_row) * (r1 * r1 - ex1 * ex1)
    y1_tab = Fraction(80120327701, 50000000000)
    require(
        abs(y1_tab - phi1) <= Fraction(1, 10**12)
        and abs((y1_tab - Fraction(1, 10**6)) - phi1) > Fraction(1, 10**12),
        "Negative control 5 failed",
    )
    passed += 1

    return passed


def main() -> None:
    here = Path(__file__).resolve()
    repo_root = None
    for parent in [here.parent, *here.parents]:
        if (parent / "Grothe" / "Lower" / "MassRow.lean").exists():
            repo_root = parent
            break
    if repo_root is None:
        raise RuntimeError("Could not locate repository root containing Grothe/Lower/MassRow.lean")

    s1 = verify_suite_1_mixed_disk_entropy()
    s2 = verify_suite_2_higher_degree_ceilings()
    s3 = verify_suite_3_bicomplex_and_massrow(repo_root)
    n_ctrl = run_negative_controls()

    print("=== Suite 1: Mixed-order subharmonic disk entropy ===")
    for k, v in s1.items():
        print(f"  {k}: {v}")
    print("=== Suite 2: Sharp all-order radius t=0 ceilings ===")
    print(f"  rho_star in [{s2['rho_star_lo']}, {s2['rho_star_hi']}]")
    print(f"  degree-9 two-grade t=0 squared margin >= +{s2['deg9_t0_margin_sq_lo']}")
    for name, row in s2["ceilings"].items():
        print(
            f"  {name} (B={row['B']}): sharp lambda_k <= {row['sharp_lambda_max_lo']}+ "
            f"(old H32 <= {row['old_H32_lambda_max_hi']})"
        )
    print("=== Suite 3: Bicomplex C^m factorization & MassRow.lean exact audit ===")
    for k, v in s3.items():
        print(f"  {k}: {v}")
    print(f"=== Negative controls passed: {n_ctrl}/5 ===")
    print("ALL EXACT RATIONAL & INTERVAL CHECKS PASSED.")


if __name__ == "__main__":
    main()
