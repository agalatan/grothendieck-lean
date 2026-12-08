"""Exact scalar checks for FOUR_FACTORS.md, sections 1–3, and its lower-mode corollary.

Agent-ID: codex-8b2f · #1070. Run with Python 3, no dependencies.
The tensor estimates and passage to weighted chaos are on paper.
"""

from fractions import Fraction as Q
from math import comb, factorial


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def triple():
    # Normalized Wick coefficient squared, checked on a finite sample.
    for m in range(1, 21):
        for n in range(1, 21):
            for p in range(max(1, abs(m - n)), m + n + 1):
                a, b, c = m + n - p, n + p - m, p + m - n
                w = comb(2*m, a) * comb(2*n, b) * comb(2*p, c)
                require(w * (factorial(a) * factorial(b) * factorial(c))**2
                        == factorial(2*m) * factorial(2*n) * factorial(2*p),
                        ("Wick triangle", m, n, p))
    # Central binomial induction: (2m+2)^2(3m+1) - (2m+1)^2(3m+4) = m.
    # Check the cubic polynomial identity at four distinct points.
    for m in range(4):
        require((2*m + 2)**2 * (3*m + 1) - (2*m + 1)**2 * (3*m + 4) == m,
                "central binomial induction")
    t = Q(1, 4)
    moments = (t / (1-t), t / (1-t)**2,
               t * (1+t) / (1-t)**3, t * (1+4*t+t*t) / (1-t)**4)
    require(moments == (Q(1, 3), Q(4, 9), Q(20, 27), Q(44, 27)), "moments")

    def cauchy(d, r):
        if d < 7:
            return (sum(t**k * k**r for k in range(1, d))
                    * sum(t**k * k**r * Q(3*d+1, 3*(d-k)+1) for k in range(1, d)))
        # Use 4 in the denominator of 3k/max(4,22-3k) for k >= 6.
        weighted = moments[r] + Q(3, 4) * moments[r+1]
        weighted += sum(t**k * k**r * 3*k * (Q(1, 22-3*k) - Q(1, 4))
                        for k in range(1, 6))
        return moments[r] * weighted

    for d in (5, 6, 7):
        require(9**4 * cauchy(d, 0) * cauchy(d, 2)**2 < Q(16, 3)**4,
                ("three lower modes", d))


def top():
    # The first pair of decrements contributes (d-1)/(2(2d-1)) < 1/4.
    # Every later ratio is at most i/(2 sqrt((i+1)(i+2))) < 1/2.
    for d in (5, 6):
        require(2*(2*d-1) - 4*(d-1) == 2, "first pair")
    for i in (0, 1, 2):
        require((i+1)*(i+2) - i**2 == 3*i+2, "later steps")
    require(9 * Q(20, 27) == Q(20, 3), "two splits")
    t = Q(8, 45)
    require(t**2 > Q(1, 32) and t / (1-t)**2 == Q(360, 1369) < Q(4, 15),
            "one full geometric moment")
    # Raise to the fourth power. Both ratios decrease with d from d = 5.
    require(Q(6, 5)**4 * Q(19, 16)**3 < 4, "one full, ratio")
    require(Q(12, 5)**4 * 5**4 * 16**3 / (8**2 * 4**5) == 6**4, "one full, start")
    require(Q(19, 16)**3 < 16, "two full, ratio")
    t = Q(1, 2)
    for d, total in [(5, t+4*t*t), (7, t+4*t*t+9*t**3), (8, t*(1+t)/(1-t)**3)]:
        require((Q(81, 4) * total / 2**d)**4 * (3*d+1)**3 < 8**4,
                ("two full", d))


def joint():
    # Tangents to sqrt(1-y) and sqrt(y) at y = 0 and y = (2/5)^2.
    r = Q(2, 5)
    a, b = Q(16, 3) + Q(20, 3) * r / 2, -Q(8, 3) + Q(20, 3) / (2*r)
    require((a, b) == (Q(20, 3), Q(17, 3)), "tangents")
    terms = (a, b-2*a+6+4*r, a-2*b-3+4/r-4*r, b-4/r)
    require(tuple(15*x for x in terms) == (100, -1, 11, -65), "cubic")
    require(11**2 < 4 * 65, "quadratic")
    require((7*Q(20, 3))**2 == Q(19600, 9)
            and Q(196 * 9 * 8**2, 19600) == Q(144, 25) > 1, "cutoff and minimum gain")
    # LOWER_MODES.md uses 9^d sqrt(rho_d) / (1728 * 2^d) <= 1.
    require(Q(3 * 5**2 * 8, 140*1728) * Q(9, 16)**5 < 1, "lower modes, start")
    require(Q(6, 5)**8 * Q(19, 16)**3 * Q(9, 16)**4 < 1, "lower modes, ratio")


if __name__ == "__main__":
    triple()
    top()
    joint()
    print("PASS four-factor constants and cutoff for d >= 5, Wick triangle sample")
