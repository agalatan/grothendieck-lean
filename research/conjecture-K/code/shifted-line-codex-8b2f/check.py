"""Exact shifted-line endpoint checks, #1167, codex-8b2f. Standard library only."""

from fractions import Fraction as Q
from math import factorial, isqrt

D = 8192                    # mesh 1/D on [0,8]
S = 10**30                  # integer endpoints in units of 1/S


def require(test, label):
    if not test:
        raise ArithmeticError(label)


def ceildiv(a, b):
    return -((-a) // b)


def scaled_root(x):
    return isqrt(x.numerator * S**2 // x.denominator)


def pi_bounds():
    def atan(b):
        lo = sum(Q((-1)**i, (2*i + 1)*b**(2*i+1)) for i in range(12))
        return lo, lo + Q(1, 25*b**25)

    a, b = atan(5)
    c, d = atan(239)
    lo = Q(3141592653589793, 10**15)
    hi = lo + Q(1, 10**15)
    require(lo < 16*a - 4*d < 16*b - 4*c < hi, "Machin bounds")
    return lo, hi


def exp_seed(x):
    """Integer enclosure for S exp(-x) by consecutive alternating sums."""
    require(0 < x < 1, "alternating series")
    lo = S * sum((-x)**i / factorial(i) for i in range(4))
    hi = lo + S*x**4 / 24
    return lo.numerator // lo.denominator, ceildiv(hi.numerator, hi.denominator)


def weights():
    """Consecutive Gaussian weights have ratios exp(-(i+1)/D^2)."""
    l, u = exp_seed(Q(1, 8*D**2))
    r, s = exp_seed(Q(1, D**2))
    rl, ru = r, s
    for _ in range(8*D):
        yield l, u
        l, u = l*rl // S, ceildiv(u*ru, S)
        rl, ru = rl*r // S, ceildiv(ru*s, S)


def radicand(a, b):
    """At x = j/(2D), floor(S sqrt(a+b*x^2)) by integer arithmetic."""
    v = b / (2*D)**2
    p = a.numerator * v.denominator * S**2
    q = v.numerator * a.denominator * S**2
    r = a.denominator * v.denominator
    return lambda j2: isqrt((p + q*j2) // r)


def integrate(t, pi_lo, pi_hi):
    """Enclose L/c, with c = sqrt(2/pi), by the midpoint rule on [0,8]."""
    a, b_lo, b_hi = 1-t, 2*t/pi_hi, 2*t/pi_lo
    require(Q(1, 4) < a < 1 and 0 < b_lo < b_hi < Q(1, 2), "derivative bounds")
    lower, upper = radicand(a, b_lo), radicand(a, b_hi)
    jl = ju = 0
    for i, (wl, wu) in enumerate(weights()):
        j2 = (2*i+1)**2
        jl += wl*lower(j2)
        ju += wu*(upper(j2) + 1)

    # Integral of (x^3+x^2+3x+2) exp(-x^2/2) is 5 + 3 sqrt(pi/2).
    require(pi_hi/2 < Q(3, 2)**2 and 5 + 3*Q(3, 2) < 10, "curvature")
    # Local Taylor remainder is at most mesh^2/8 times the integral of
    # |f''|. The tail is at most 2 exp(-32) < 2/2^32.
    error = Q(10, 8*D**2) + Q(2, 2**32)
    return Q(jl, D*S**2) - error, Q(ju, D*S**2) + error


def check_constants(t, pl, ph):
    k, delta = Q(4125, 8464), Q(1, 60000)
    require(t == Q(92, 125) and k == (1-t)/t**2, "t and K")
    lam_lo, lam_hi = (pl/2 - 1)*k, (ph/2 - 1)*k
    require(Q(1, 4) < lam_lo < lam_hi < lam_hi + delta < Q(3, 10), "lambda")
    require(2*(1-t) > 2*t/pl, "radial sign hypothesis")
    require(t**2 < Q(3, 5) and 1 + Q(3, 10) < Q(6, 5)**2, "gap factors")
    print("Shifted-line constants and radial sign hypothesis passed")


def check_shift_credit(cl, cu, ph):
    """Integrate W and 1/W and bound the affine expression at both ends."""
    root = radicand(Q(1), Q(2))
    ju = ml = mu = 0
    for i, (wl, wu) in enumerate(weights()):
        w = root((2*i+1)**2)
        ju += wu*(w+1)
        ml += wl*(S**2 // (w+1))
        mu += wu*ceildiv(S**2, w)
    require(10 + 6*Q(3, 2) <= 19 and ph/2 < Q(3, 2)**2, "curvature for W and 1/W")
    err = Q(19, 8*D**2) + Q(3, 2**32)
    j = Q(1604508, 10**6)
    m0_lo, m0_hi = Q(705756, 10**6), Q(705758, 10**6)
    require(cu*(Q(ju, D*S**2)+err) < j, "upper bound on E W")
    require(m0_lo < cl*(Q(ml, D*S**2)-err), "lower bound on E[1/W]")
    require(cu*(Q(mu, D*S**2)+err) < m0_hi, "upper bound on E[1/W]")
    m1 = (j-m0_lo)/2
    require(m1 == Q(449376, 10**6), "upper bound on first Hermite multiplier")
    a = Q(323, 1000)
    require(j*((1-a)*m0_hi + a*m1) < Q(999523, 10**6), "zero shift")
    require(j*(a+(1-a)*ph/2)*m1 < Q(999654, 10**6), "largest shift")
    require(Q(999654, 10**6) < (1-Q(1, 6000))**2, "normalized deficit")
    print("Shift credit passed for p >= 323/1000 + eta/c^2")


def check_two_directions(pl, ph):
    """The five-term example distinguishes (7) from each single-line test."""
    root, p, b = Q(31, 40), Q(29, 100), Q(41, 100)
    require(root**2 > Q(3, 5) and ph < Q(355, 113), "product bounds")
    zero, one, two = Q(3, 2)*root, Q(9, 10), Q(9, 10)*root
    upper = zero*(1+Q(355, 226))/100 + 2*p*one + two*Q(2, 5)*Q(355, 226)
    require(upper < Q(991, 1000), "two-direction comparison")
    require(Q(4125, 8464)*(1-b)**2 < b, "quadratic test misses example")
    require(2*(pl/2-1)*b > (1-b)**2 and p < Q(323, 1000), "other line tests")
    print("Two-direction squared ratio below 991/1000")


def verify(label, bounds, low, high):
    lo, hi = bounds
    require(low < lo <= hi < high, label)
    print(f"{low} < {label} < {high}")


def main():
    pl, ph = pi_bounds()
    cl = Q(scaled_root(2/ph), S)
    cu = Q(scaled_root(2/pl) + 1, S)
    t = Q(92, 125)
    check_constants(t, pl, ph)
    a, b = integrate(t, pl, ph)
    require(b < 1, "orient interval at 92/125")
    gap, adjacent = Q(1695, 10**8), Q(39387, 10**8)
    verify("c - L(92/125)", (cl*(1-b), cu*(1-a)), gap, Q(1699, 10**8))
    a, b = integrate(Q(735, 1000), pl, ph)
    require(1 < a, "orient adjacent interval")
    verify("L(735/1000) - c", (cl*(a-1), cu*(b-1)), adjacent, Q(39391, 10**8))
    check_shift_credit(cl, cu, ph)
    check_two_directions(pl, ph)


if __name__ == "__main__":
    main()
