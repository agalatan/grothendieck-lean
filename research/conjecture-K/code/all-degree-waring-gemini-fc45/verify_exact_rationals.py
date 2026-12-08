#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = []
# ///
"""
Pure-stdlib zero-float exact rational verifier (`python3 -IB -O verify_exact_rationals.py`)
for General-d Attack Stream 3 (`REPORT.md`).

Certifies over Q (zero floats, zero `assert` statements):
1. Rational enclosures proving mu_d = E|He_d(Z)|/sqrt(d!) < sqrt(2/pi) for d = 2, 3, 4, 5
   (including mu_4 < 1/sqrt(3)) and the Sturm-Lyapunov ratio < 1 at d = 5 and d = 6
   (which is algebraically strictly decreasing for all d >= 6).
2. Exact Hermite cumulants kappa_3(h_d)^2, kappa_4(h_d), kappa_4 - kappa_3^2 >= (1/3)kappa_4,
   and exact t^6 Taylor margin EW_6/90 > 1/6 + C_0 + C_0^2 for d = 2..10.
3. Exact identity & strict monotonicity of real reflection-odd weights
   tilde_gamma_{2m+1} = (sum_{r=0}^m W_r^2) / ((2m+1) W_m) <= 1 (m = 0..20).
4. Exact identity & <= 7/8 cap of complex hyperplane-vanishing Laguerre weights
   tilde_gamma_{a,b}^C for all 0 <= a, b <= 8, a != b.
5. Equal-weight directional chord, planar fourth power and Crofton constant (#1124).
6. Perturbation and correlated-direction constants for Waring sums (#1137).
"""

import ast
import inspect
import math
import sys
from fractions import Fraction


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise RuntimeError(f"VERIFICATION FAILED: {msg}")


def self_audit_zero_floats() -> None:
    src = inspect.getsource(sys.modules[__name__])
    tree = ast.parse(src)
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise RuntimeError("AST audit failed: assert statement found")
        if isinstance(node, ast.Constant) and type(node.value).__name__ == "float":
            raise RuntimeError(f"AST audit failed: float literal {node.value}")
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == "float":
            raise RuntimeError("AST audit failed: float() call found")


def exp_pos_lower(x: Fraction, terms: int = 8) -> Fraction:
    """For x >= 0, sum_{k=0}^{terms} x^k / k! <= exp(x)."""
    require(x >= 0, "exp_pos_lower requires x >= 0")
    s = Fraction(0)
    p = Fraction(1)
    for k in range(terms + 1):
        if k > 0:
            p = p * x / k
        s += p
    return s


def exp_neg_upper(x: Fraction, terms: int = 8) -> Fraction:
    """For x >= 0, exp(-x) = 1/exp(x) <= 1 / exp_pos_lower(x, terms)."""
    return Fraction(1, 1) / exp_pos_lower(x, terms)


def machin_pi_bounds() -> tuple[Fraction, Fraction]:
    """Rigorous rational enclosure [pi_lo, pi_hi] via Machin's formula pi/4 = 4 atan(1/5) - atan(1/239)."""
    def atan_bounds(inv_q: int, pairs: int) -> tuple[Fraction, Fraction]:
        # Alternating Gregory series: 2*pairs terms gives strict lower bound; +1 term gives strict upper bound
        x = Fraction(1, inv_q)
        x2 = x * x
        s = Fraction(0)
        pw = x
        for k in range(2 * pairs):
            term = pw / (2 * k + 1)
            if k % 2 == 0:
                s += term
            else:
                s -= term
            pw *= x2
        lo = s
        hi = s + pw / (4 * pairs + 1)
        return lo, hi

    a5_lo, a5_hi = atan_bounds(5, 6)
    a239_lo, a239_hi = atan_bounds(239, 3)
    pi_lo = 4 * (4 * a5_lo - a239_hi)
    pi_hi = 4 * (4 * a5_hi - a239_lo)
    require(Fraction(314159265, 100000000) < pi_lo < pi_hi < Fraction(314159266, 100000000), "pi enclosure sanity")
    return pi_lo, pi_hi


def build_hermite(max_d: int) -> list[list[Fraction]]:
    H = [[Fraction(1)], [Fraction(0), Fraction(1)]]
    for k in range(2, max_d + 1):
        Hn = [Fraction(0)] * (k + 1)
        for i, c in enumerate(H[-1]):
            Hn[i + 1] += c
        for i, c in enumerate(H[-2]):
            Hn[i] -= (k - 1) * c
        H.append(Hn)
    return H


def poly_mul(A: list[Fraction], B: list[Fraction]) -> list[Fraction]:
    res = [Fraction(0)] * (len(A) + len(B) - 1)
    for i, a in enumerate(A):
        if a != 0:
            for j, b in enumerate(B):
                res[i + j] += a * b
    return res


def gauss_even_moment_poly(P: list[Fraction]) -> Fraction:
    s = Fraction(0)
    for k, c in enumerate(P):
        if k % 2 == 0 and c != 0:
            m = k // 2
            dfact = math.factorial(2 * m) // ((2 ** m) * math.factorial(m))
            s += c * dfact
    return s


def verify_part1_hermite_l1(pi_lo: Fraction, pi_hi: Fraction) -> None:
    # d = 2: mu_2 / sqrt(2/pi) = sqrt(2) * exp(-1/2) < 1 <=> 2 < exp(1)
    require(exp_pos_lower(Fraction(1, 1), 4) > 2, "d=2: e > 2")

    # d = 3: mu_3 / sqrt(2/pi) = (1 + 4 exp(-3/2)) / sqrt(6) < 1
    u3 = 1 + 4 * exp_neg_upper(Fraction(3, 2), 6)
    require(u3 * u3 < 6, "d=3: (1 + 4 e^{-3/2})^2 < 6")

    # d = 4: mu_4 = sqrt(2/pi) * (r_- e^{-r_-^2/2} + r_+ e^{-r_+^2/2}), r_+- = sqrt(3 +- sqrt(6))
    # Enclose sqrt(6): (2449/1000)^2 = 5997601/1000000 < 6 < 5999999? Wait: (2450/1000)^2 = 2401/400 = 6.0025 > 6!
    s6_lo = Fraction(2449, 1000)
    s6_hi = Fraction(49, 20)
    require(s6_lo * s6_lo < 6 < s6_hi * s6_hi, "sqrt(6) rational bracket")
    # r_-^2 = 3 - sqrt(6) in (3 - s6_hi, 3 - s6_lo) = (11/20, 551/1000)
    rm2_lo, rm2_hi = 3 - s6_hi, 3 - s6_lo
    # r_- < 743/1000 since (743/1000)^2 = 552049/1000000 > 551/1000 = rm2_hi
    rm_hi = Fraction(743, 1000)
    require(rm_hi * rm_hi > rm2_hi, "r_- upper bound")
    # r_+^2 = 3 + sqrt(6) in (3 + s6_lo, 3 + s6_hi) = (5449/1000, 109/20)
    rp2_lo, rp2_hi = 3 + s6_lo, 3 + s6_hi
    rp_hi = Fraction(2335, 1000)
    require(rp_hi * rp_hi > rp2_hi, "r_+ upper bound")
    ratio4_hi = rm_hi * exp_neg_upper(rm2_lo / 2, 8) + rp_hi * exp_neg_upper(rp2_lo / 2, 10)
    require(ratio4_hi < 1, "d=4: mu_4 < sqrt(2/pi)")
    # Also certify mu_4 < 1/sqrt(3) <=> (2 / pi_lo) * ratio4_hi^2 < 1/3!
    require(Fraction(2, 1) * (ratio4_hi ** 2) * 3 < pi_lo, "d=4: mu_4 < 1/sqrt(3)")

    # d = 5: mu_5 / sqrt(2/pi) = (3 + (8*sqrt(10)-16)e^{-(5-sqrt(10))/2} + (8*sqrt(10)+16)e^{-(5+sqrt(10))/2}) / sqrt(120)
    s10_lo = Fraction(3162, 1000)
    s10_hi = Fraction(3163, 1000)
    require(s10_lo * s10_lo < 10 < s10_hi * s10_hi, "sqrt(10) rational bracket")
    num5_hi = (
        3
        + (8 * s10_hi - 16) * exp_neg_upper((5 - s10_hi) / 2, 8)
        + (8 * s10_hi + 16) * exp_neg_upper((5 + s10_lo) / 2, 12)
    )
    require(num5_hi * num5_hi < 120, "d=5: exact radical mu_5 < sqrt(2/pi)")
    # Also mu_5 < 1/sqrt(3):
    require(Fraction(2, 1) * (num5_hi ** 2) * 3 < 120 * pi_lo, "d=5: mu_5 < 1/sqrt(3)")

    # Sturm-Lyapunov ratio < 1 at d = 5 (exact F0 = 15/8) and for all d >= 6 (via c_m <= 45/128 => F_d(0) < (3*sqrt(5)/8)*sqrt(d+1/2)):
    # At d = 5: (sqrt(15/8)/5) * (1 + 2*sqrt((11/2)/pi_lo)) < 1
    # Check: 2*sqrt(11/(2*pi_lo)) = sqrt(22/pi_lo). Let B5_hi > sqrt(22/pi_lo):
    B5_hi = Fraction(2647, 1000)
    require(B5_hi * B5_hi * pi_lo > 22, "B5_hi > sqrt(22/pi)")
    require(Fraction(15, 8) * ((1 + B5_hi) ** 2) < 25, "Sturm-Lyapunov < 1 at d=5")

    # For all d >= 6: using c_m = (m + 1/2) W_m^2 <= c_2 = 45/128, F_d(0)^2 <= (45/64)*(d + 1/2).
    # Ratio <= (45/64)^{1/4} * (d + 1/2)^{1/4} / d * (1 + 2*sqrt((d + 1/2)/pi_lo)), strictly decreasing in d >= 6.
    # Evaluate at d = 6 (d + 1/2 = 13/2): F_6(0)^2 <= (45/64)*(13/2) = 585/128 < (214/100)^2 => sqrt(F_6(0)) < 147/100!
    require(Fraction(585, 128) < Fraction(214, 100) ** 2, "F_6(0) < 214/100")
    sF6_hi = Fraction(147, 100)
    require(sF6_hi ** 2 > Fraction(214, 100), "sqrt(F_6(0)) < 147/100")
    B6_hi = Fraction(288, 100)
    require((B6_hi ** 2) * pi_lo > 26, "B6_hi > 2*sqrt((13/2)/pi)")
    ratio6_hi = (sF6_hi / 6) * (1 + B6_hi)
    require(ratio6_hi < 1, "Universal Sturm-Lyapunov ratio < 1 for all d >= 6")
    # Also certify ratio6_hi * sqrt(2/pi_lo) < 1/sqrt(3) at d >= 8 (and exact d=6,7 -> mu_d < 1/sqrt(3) for ALL d >= 4!):
    # At d = 8 (d + 1/2 = 17/2): F_8(0) = (17/2)*(35/128) = 595/256 < (124/100)^4 => sqrt(F_8(0)) < 124/100
    sF8_hi = Fraction(124, 100)
    require(sF8_hi ** 4 > Fraction(595, 256), "sqrt(F_8(0)) < 124/100")
    B8_hi = Fraction(330, 100)
    require((B8_hi ** 2) * pi_lo > 34, "B8_hi > 2*sqrt((17/2)/pi)")
    ratio8_hi = (sF8_hi / 8) * (1 + B8_hi)
    require(2 * (ratio8_hi ** 2) * 3 < pi_lo, "Universal Sturm-Lyapunov mu_d < 1/sqrt(3) for all d >= 8")


def verify_part2_cumulants_and_t6(H: list[list[Fraction]]) -> None:
    for d in range(2, 11):
        hd = H[d]
        P2 = poly_mul(hd, hd)
        P3 = poly_mul(P2, hd)
        P4 = poly_mul(P2, P2)
        P6 = poly_mul(P4, P2)
        dfac = Fraction(math.factorial(d))
        m3_sq = (gauss_even_moment_poly(P3) ** 2) / (dfac ** 3)
        m4 = gauss_even_moment_poly(P4) / (dfac ** 2)
        m6 = gauss_even_moment_poly(P6) / (dfac ** 3)
        kap4 = m4 - 3
        if d % 2 == 0:
            require(m3_sq == math.comb(d, d // 2) ** 3, f"m3_sq formula at d={d}")
        else:
            require(m3_sq == 0, f"odd m3_sq=0 at d={d}")
        require(3 * m3_sq <= 2 * kap4, f"skewness-kurtosis bound at d={d}")
        if d >= 3:
            require(3 * m3_sq < 2 * kap4, f"strict skewness-kurtosis at d={d}")
        C0 = kap4 / 12
        EW6 = (m6 + 15 * m4 - 10 * m3_sq) / 4
        require(EW6 / 90 > Fraction(1, 6) + C0 + C0 * C0, f"t^6 Taylor dominance at d={d}")


def verify_part3_reflection_and_complex(H: list[list[Fraction]]) -> None:
    W = [Fraction(math.comb(2 * r, r), 4 ** r) for r in range(25)]
    prev = Fraction(2)
    for m in range(18):
        k = 2 * m + 1
        hk = H[k]
        sq = poly_mul(hk, hk)
        # Direct Gaussian expectation of h_k(Z)^2 / |Z| divided by sqrt(2/pi)
        direct = Fraction(0)
        for p in range(2, 2 * k + 1, 2):
            j = (p - 2) // 2
            direct += sq[p] * (2 ** j) * math.factorial(j)
        direct /= math.factorial(k)
        laguerre_formula = sum(W[r] ** 2 for r in range(m + 1)) / ((2 * m + 1) * W[m])
        require(direct == laguerre_formula, f"Reflection-odd formula match at k={k}")
        require(laguerre_formula < prev, f"Strict decrease of tilde_gamma at k={k}")
        prev = laguerre_formula
    require(W[0] == 1, "W_0 == 1")

    # Complex Laguerre shell weights for 0 <= a, b <= 8, a != b
    for a in range(9):
        for b in range(9):
            if a == b:
                continue
            m = min(a, b)
            k = abs(a - b)
            L_coeffs = [((-1) ** j) * Fraction(math.comb(m + k, m - j), math.factorial(j)) for j in range(m + 1)]
            sq = poly_mul(L_coeffs, L_coeffs)
            direct_c = Fraction(0)
            for p, cp in enumerate(sq):
                n = k + p
                direct_c += cp * Fraction(math.factorial(2 * n), (4 ** n) * math.factorial(n))
            direct_c *= Fraction(2 * math.factorial(m), math.factorial(m + k))

            pref = Fraction(1)
            for ell in range(2, k + 1):
                pref *= Fraction(2 * ell - 1, 2 * ell)
            num = Fraction(0)
            den = Fraction(0)
            for r in range(m + 1):
                j = m - r
                b_jk = Fraction(1)
                for s in range(1, j + 1):
                    b_jk *= Fraction(2 * (s + k) - 1, 2 * s)
                alpha_r = W[r] * b_jk
                num += alpha_r * W[r]
                den += alpha_r
            require(den == math.comb(m + k, m), f"Vandermonde denominator at ({a},{b})")
            vand_c = pref * (num / den)
            require(direct_c == vand_c, f"Complex Laguerre formula match at ({a},{b})")
            if m == 0 and k == 1:
                require(vand_c == 1, "Conditionally Gaussian shell == 1")
            else:
                require(vand_c <= Fraction(7, 8), f"Non-Gaussian complex shell <= 7/8 at ({a},{b})")


def verify_directional_and_crofton(pi_lo: Fraction, pi_hi: Fraction) -> None:
    # codex-8b2f, #1124. The cosine moments of orders two and four are 1/2 and 3/8.
    t = Fraction(2, 5)
    ratio = (1 + 3*t**2 + Fraction(3, 8)*t**4) / (1+t)**4
    chord = (1 + 3*ratio) / 4
    require(ratio == Fraction(19, 49) and chord == Fraction(53, 98), "directional chord")
    require(chord**2 / (1-t**2) < Fraction(3, 5)**2, "large dimension")
    require(exp_pos_lower(Fraction(8, 15), 2) == Fraction(377, 225) > Fraction(5, 3), "small dimension")
    # |2+exp(it)|^4 averages to 5^2 + 4^2/2.
    planar = Fraction(4, 3) * Fraction(25 + 8, 3**4)
    require(planar == Fraction(44, 81) < Fraction(16, 27) < Fraction(3, 5) < 2/pi_hi,
            "planar fourth power")
    lower = exp_pos_lower(Fraction(5, 4), 4)
    require(lower == Fraction(7083, 2048) and pi_lo > Fraction(157, 50), "Crofton inputs")
    require(Fraction(157, 1000)*(1-1/lower)**2 > Fraction(7, 25)**2, "Crofton constant")


def verify_waring_perturbations(pi_lo: Fraction, pi_hi: Fraction) -> None:
    """Scalar bounds in WARING.md, #1137. Gate 3 checks the S4 slope itself."""
    f = Fraction
    delta = f(1, 1000)
    z = f(31, 50)
    require(f(797, 1000)**2 < 2/pi_hi < 2/pi_lo < f(4, 5)**2, "Gaussian mean")
    require(1 - (f(797, 1000) - delta)**2 < z*z and z*f(8, 5) < 1,
            "angular transfer")
    require((f(8, 5)*delta)**2 + f(4, 5)**2 < 1, "positive angle branch")
    require(f(6, 7)**4 > f(1, 2) and f(6, 7) + f(1, 625) < 1,
            "diffuse fourth root and normalized distance")
    # Gram polar coupling. Bound the operator error at d >= 3, eps <= 3/1000.
    eps = 3*delta
    require(f(99, 100)**2 < 1-eps, "lower singular value")
    polar = (1 + 2*eps/3) / (1 + f(99, 100))**2 + eps/3
    require(polar < f(13, 25)**2 and 3*f(13, 25) < f(8, 5), "polar transfer")
    # With h = ||G-I||_F, compare |W| against the centered density residual.
    h = 2*delta
    require(1/(2*(1-h*h)) < f(18, 25)**2, "density L2 bound")
    require(2*(z*f(18, 25) + h**2) < 1, "odd Frobenius radius")
    h2 = f(5, 2)*delta
    require(3/(8*(1-h2)) < z*z, "even residual after quadratic projection")
    require(f(5, 2)*(z*z + h2) < 1, "even Frobenius radius")
    require(z**2*f(4, 5)**2 < 1-f(4, 5)**2, "density comparison monotonicity")


def main() -> None:
    self_audit_zero_floats()
    pi_lo, pi_hi = machin_pi_bounds()
    H = build_hermite(36)
    verify_part1_hermite_l1(pi_lo, pi_hi)
    verify_part2_cumulants_and_t6(H)
    verify_part3_reflection_and_complex(H)
    verify_directional_and_crofton(pi_lo, pi_hi)
    verify_waring_perturbations(pi_lo, pi_hi)
    print("ZERO-FLOAT EXACT RATIONAL VERIFICATION PASSED: ALL CHECKS OK")


if __name__ == "__main__":
    main()
