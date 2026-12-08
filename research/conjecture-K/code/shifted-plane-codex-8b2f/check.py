"""Exact replay for janson-chaos/SHIFTED_PLANE.md, #1156, codex-8b2f."""

from fractions import Fraction as Q
from math import comb, factorial, isqrt


def require(test, label):
    if not test:
        raise ArithmeticError(label)


def atan_bounds(b):
    """Six and seven terms of atan(1/b)."""
    lo = sum(Q((-1)**j, (2*j + 1) * b**(2*j + 1)) for j in range(6))
    return lo, lo + Q(1, 13 * b**13)


def roots(q):
    scale = 10**8
    n = isqrt(q.numerator * scale**2 // q.denominator)
    lo, hi = Q(n, scale), Q(n + 1, scale)
    require(lo**2 <= q < hi**2, "root bounds")
    return lo, hi


def envelope(t, pi_lo, pi_hi):
    """Bound J = sqrt(h) + exp(z) (sqrt(t/2) - sqrt(h) S(z))."""
    h = 1 - t
    a, b = roots(h)
    l, r = roots(t/2)
    y, z = h*pi_lo/(2*t), h*pi_hi/(2*t)
    require(0 < y < z < 1, "series range")
    s_lo = sum((-z)**j / ((2*j + 1)*factorial(j)) for j in range(8))
    s_hi = sum((-y)**j / ((2*j + 1)*factorial(j)) for j in range(9))
    e_lo = sum(y**j / factorial(j) for j in range(10))
    e_hi = sum(z**j / factorial(j) for j in range(10))
    e_hi += z**10 / (factorial(10) * (1 - z/11))
    require(0 < s_lo < s_hi and 0 < l - b*s_hi, "positive factors")
    return a + e_lo*(l - b*s_hi), b + e_hi*(r - a*s_lo)


def check_constants():
    a, b = atan_bounds(5)
    c, d = atan_bounds(239)
    pi_lo, pi_hi = Q(333, 106), Q(355, 113)
    require(pi_lo < 16*a - 4*d < 16*b - 4*c < pi_hi, "Machin bounds")
    t, cap = Q(803, 1000), Q(79783, 100000)
    h = 1 - t
    z = h*pi_hi/(2*t)
    root_lo, _ = roots(h)
    cutoff = root_lo * (1 + (Q(3, 2) + z)/(2*(Q(1, 4) + 2*z + z**2)))
    _, upper = envelope(t, pi_lo, pi_hi)
    require(upper < cap < Q(4, 5) < cutoff, "J and radial comparison")
    require((cap + Q(1, 20000))**2 < 2/pi_hi, "uniform Gaussian gap")
    lower, _ = envelope(Q(802, 1000), pi_lo, pi_hi)
    require(lower**2 > 2/pi_lo, "adjacent threshold")
    print("803/1000: J < 79783/100000 < sqrt(2/pi), radial cutoff > 4/5")
    print("802/1000: J > sqrt(2/pi)")


def check_modes():
    """Sanity check only. Integrate the expanded Laguerre square termwise."""
    for m in range(7):
        for ell in range(7):
            coeff = [Q((-1)**j * comb(m + ell, m - j), factorial(j))
                     for j in range(m + 1)]
            for x in (Q(1, 7), Q(1, 2), Q(4, 5), Q(1)):
                direct = Q(factorial(m), factorial(m + ell)) * sum(
                    a*b*factorial(i + j + ell)*x**(i + j + ell)
                    for i, a in enumerate(coeff) for j, b in enumerate(coeff))
                collision = sum(
                    comb(m, k)*comb(m + ell, k)*x**(2*m + ell - 2*k)*(1-x)**(2*k)
                    for k in range(m + 1))
                require(direct == collision, (m, ell, x))
                bound = x**2 + (1-x)**2 if m else x if ell else 1
                require(direct <= bound, ("mode bound", m, ell, x))
    print("196 exact Laguerre checks passed (finite sanity check)")


if __name__ == "__main__":
    check_constants()
    check_modes()
