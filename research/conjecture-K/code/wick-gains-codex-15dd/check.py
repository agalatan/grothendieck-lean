#!/usr/bin/env python3
"""Exact arithmetic for the four Wick costs and both Gaussian cutoffs.

Agent-ID: codex-15dd · #1080. From the repository root run
python3 -IB -O research/conjecture-K/code/wick-gains-codex-15dd/check.py

For D = 3d+1 and K = 8^d/(d² D^(3/4)), the four costs in units of K s^(3/2)
are bounded by A t³ + B x t² + C x² t + E x³, where x² + t² = 2/3.
The tensor inequalities, Stein estimate and weighted limit are paper arguments.
Only integer and rational operations are used here. No third-party packages.
"""

from fractions import Fraction as Q
from math import comb, factorial, isqrt


# First order, last order (None for the tail), four coefficient bounds
# in thousandths and target constant in |C| <= kappa K s^(3/2).
ROWS = [
    (5, 5, (665, 550, 313, 110), Q(5, 12)),
    (6, 7, (565, 600, 230, 76), Q(3, 8)),
    (8, 10, (486, 626, 91, 27), Q(1, 3)),
    (11, 49, (445, 708, 20, 5), Q(1, 3)),
    (50, None, (448, 776, 1, 1), Q(1, 3)),
]


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def split_costs(d, A, B):
    """Hilbert-Schmidt bounds with the exact triangle coefficients."""
    tri, split = Q(0), Q(0)
    for i in range(1, d):
        m = d-i
        for j in range(1, d):
            n = d-j
            if i+j <= d:
                r2 = Q(factorial(2*m)*factorial(2*n),
                       (factorial(d)*factorial(d-i-j))**2)
                split += (i*j)**2 * r2 * Q(d**2, m*n)
            # Every ordered triple enters, with the three slots averaged.
            for ell in range(1, d):
                p = d-ell
                if 2*max(m,n,p) > m+n+p:
                    continue
                count = comb(2*m, m+n-p)*comb(2*n, n+p-m)*comb(2*p, p+m-n)
                tri += Q(count*(i*j+j*ell+ell*i)**2*d**3, 9*m*n*p)
    split *= comb(2*d, d)-2
    for total, bound, label in [(tri, A, "triangle"), (split, B, "two splits")]:
        check((total/64**d)**2 * (3*d+1)**3 < bound**4, (label, d))


def tail_split(A, B):
    """Upper bound moments of the two infinite geometric sums for d >= 50."""
    for m in range(4):
        check((2*m + 2)**2 * (3*m + 1) - (2*m + 1)**2 * (3*m + 4) == m,
              "central binomial induction")
    # Up to k=49 use (50/(50-k))^power. Beyond, use (k+1)^power.
    # Since r+power <= 4, successive terms from k=50 decrease by at least 1/2.
    check(Q(51, 50)**4 / 4 < Q(1, 2), "geometric tail ratio")

    def H(r, power):
        return (sum(Q(k**r, 4**k) * Q(50, 50-k)**power for k in range(1, 50))
                + 2 * Q(50**r * 51**power, 4**50))

    h0, h1, h2 = (H(r, 2) for r in range(3))
    check((h0*h2**2 + 2*h1**2*h2)/3 < A**2, "triangle tail")
    check(H(2, 1) < B, "two splits tail")


def root_up(n):
    """Round sqrt(n) upward to a multiple of 10^(-6)."""
    return Q(isqrt(n * 10**12) + 1, 10**6)


def finite_full_costs(d, C, E):
    """One and two full contractions, retaining all ordered splits."""
    # A_l <= (l/d) X^(3/2) H_l. The smaller of the two blocks is b.
    H = {}
    for ell in range(1, (d-1)//2 + 1):
        H[ell] = Q(0)
        for a in range(ell, d-ell+1):
            b = min(a, d-a)
            H[ell] += root_up(comb(d-2*ell, a-ell) * comb(b+ell, ell) * comb(b, ell))

    # S = sum_k k² d/(d-k) (sum_l l H_l R_kl)². The slot conditions are
    # k > l and k+l <= d, with c_0 = d-k-l edges between the two neighbors.
    S = Q(0)
    for k in range(2, d):
        row = Q(0)
        for ell, h in H.items():
            if k > ell and k + ell <= d:
                c0 = d-k-ell
                R = root_up(comb(2*d-2*k, c0) * comb(d-2*ell, c0))
                row += ell*h*R
        S += Q(d,d-k)*(k*row)**2
    U = sum(ell**2 * h**2 for ell, h in H.items())
    # Raise 4 D^(3/4) sqrt(S)/8^d and 2 D^(3/4) U/8^d to the fourth power.
    D = 3*d+1
    check((16*S / 8**(2*d))**2 * D**3 < C**4, ("one full", d))
    check((2*U / 8**d)**4 * D**3 < E**4, ("two full", d))


def tail_full_costs(C, E):
    """For d >= 50 use geometric sums, then monotonicity of the two bounds."""
    z = Q(8, 45)
    check(z*z > Q(1, 32) and 3*z / (1-z)**2 < Q(4, 5), "one full geometric moment")
    z = Q(1, 2)
    check(Q(18, 8)*z*(1+z) / (1-z)**3 == Q(27, 2), "two full geometric moment")
    d = 50
    D = 3*d+1
    check(Q(4*d, 5)**4 * d**2 * D**3 / (8**2 * 4**d) < C**4, "one full tail start")
    check(Q(27, 2)**4 * D**3 / 16**d < E**4, "two full tail start")
    # The successive fourth-power ratios decrease since both (d+1)/d
    # and D_{d+1}/D_d decrease.
    check(Q(d+1, d)**6 * Q(D+3, D)**3 < 4, "one full tail ratio")
    check(Q(D+3, D)**3 < 16, "two full tail ratio")


def joint_cost(A, B, C, E, kappa, *, tail):
    # z = x/t. The derivative of P(z)/(1+z²)^(3/2) has the sign of
    # (1+z²)P'(z)-3zP(z). This cubic decreases strictly on [0,infinity).
    def P(z):
        return A + B*z + C*z**2 + E*z**3

    def sign(z):
        return B + (2*C-3*A)*z + (3*E-2*B)*z**2 - C*z**3

    lo, hi = Q(0), Q(1)
    check(2*C < 3*A and 3*E < 2*B and C > 0, "decreasing derivative numerator")
    check(sign(lo) > 0 > sign(hi), "maximum bracket")
    for _ in range(20):
        mid = (lo+hi)/2
        if sign(mid) > 0:
            lo = mid
        else:
            hi = mid
    check(Q(2, 3)**3 * P(hi)**2 < kappa**2 * (1+lo**2)**3 and E < kappa,
          "joint cost including t=0")
    if tail:
        check(Q(607, 1000)**2 < P(lo)**2 / (1 + hi**2)**3
              < P(hi)**2 / (1 + lo**2)**3 < Q(608, 1000)**2
              and Q(612, 1000)**2 < kappa**2 * Q(3, 2)**3,
              "last row margin, #1109")


def positive_concave(poly, label):
    """Check positivity on [0,1/4] for a polynomial of degree at most four."""
    # The second differences at -1, 0, 1 recover the three coefficients
    # of degree >= 2. Bound the second derivative on the entire interval.
    left, mid, right = (poly(j-1) - 2*poly(j) + poly(j+1) for j in (-1, 0, 1))
    c4 = (left - 2*mid + right) / 24
    c3 = (right - left) / 12
    c2 = mid / 2 - c4
    check(2*c2 + Q(3, 2)*max(c3, 0) + Q(3, 4)*max(c4, 0) < 0, (label, "concavity"))
    check(min(poly(0), poly(Q(1, 4))) > 0, (label, "endpoints"))


def cutoffs():
    # t = 1/(d-1), w = (4/3) kappa K sqrt(s), p = b²/V, x = s/(3V).
    # At x >= 1+t+(1-t)p the lower bound for 3 Delta/V is increasing in x.
    a, r, g, e = Q(643, 2000), Q(29, 100), Q(27, 130), Q(437, 1228500)
    slope = Q(2, 15)
    check(slope > 9*r*Q(7, 40)/8 and g > slope and a > e, "monotonicity and signs")

    def general(t):
        return Q(3, 70) + Q(1, 9)*t

    def unskewed(t):
        return (1 + 3*Q(t))/10

    def quadratic(t, w):
        # At minimum x subtract e and square both sides. The resulting
        # polynomial in p has coefficients alpha, beta, gamma in descending order.
        u, v = a-e+slope*t, g-slope*t
        return (v*v, 2*u*v-r*r*(2+Q(9, 4)*w*(1-t)), u*u-r*r*(1+Q(9, 4)*w*(1+t)))

    def discriminant_margin(t):
        alpha, beta, gamma = quadratic(t, general(t))
        return 4*alpha*gamma - beta**2

    end = Q(1, 4)
    check(general(end) < unskewed(end) == Q(7, 40), "maximum w")
    positive_concave(discriminant_margin, "general cutoff")
    positive_concave(lambda t: quadratic(t, unskewed(t))[2], "zero third moment")
    # sqrt(2/pi) > 797/1000 by pi < 22/7. Use V >= s/9.
    check(Q(797, 1000)**2 < Q(7, 11) and Q(797, 1000)*e/27 > Q(1, 100000),
          "absolute deficit")
    old = Q(3, 140)
    check((Q(9, 5)*unskewed(end)/old)**2 == Q(21609, 100), "order-five gain")
    check((Q(9, 4)*general(0)/old)**2 == Q(81, 4), "gain for d >= 8")
    # For the lower-mode criterion, bound K sqrt(s) by 9/4 * 7/40.
    check(Q(9, 4)*Q(7, 40)*25*8*Q(9, 16)**5 < 1728, "lower-mode start")
    check(Q(6, 5)**8 * Q(19, 16)**3 * Q(9, 16)**4 < 1, "lower-mode ratio")


if __name__ == "__main__":
    start = 5
    for first, last, costs, kappa in ROWS:
        check(first == start, "no gaps")
        A, B, C, E = (Q(v, 1000) for v in costs)
        if last is None:
            check(first == 50, "tail starts at 50")
            tail_split(A, B)
            tail_full_costs(C, E)
        else:
            for d in range(first, last+1):
                split_costs(d, A, B)
                finite_full_costs(d, C, E)
            start = last+1
        joint_cost(A, B, C, E, kappa, tail=last is None)
    check(ROWS[-1][1] is None, "infinite tail")
    print("PASS four weighted Wick costs for orders 5 through 49 and the infinite tail")
    cutoffs()
    print("PASS both all-order cutoffs, absolute deficit and lower-mode transfer")
