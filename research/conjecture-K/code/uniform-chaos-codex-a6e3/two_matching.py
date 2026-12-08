"""Arithmetic for TWO_MATCHING.md, BALANCED.md and WARING.md, #1065, codex-a6e3.

From the repository root run python3 -IB -O
research/conjecture-K/code/uniform-chaos-codex-a6e3/two_matching.py
No third-party packages. As in overlap.py, the tangent addition check
and alternating series enclose pi using Machin's identity.
"""

from fractions import Fraction as Q
from math import comb, factorial, isqrt


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def constants():
    def atan(x, k):
        return sum((-1)**i * x**(2*i+1) / (2*i+1) for i in range(k+1))

    x, y = Q(1, 5), Q(1, 239)
    z = x
    for _ in range(2):
        require(0 < z < 1, "angle before doubling")
        z = 2*z/(1-z*z)
    require((z-y)/(1+z*y) == 1, "Machin identity")
    lo = 16*atan(x, 3) - 4*atan(y, 2)
    hi = 16*atan(x, 4) - 4*atan(y, 1)
    require(Q(3141, 1000) < lo < hi < Q(355, 113), "pi")
    require(Q(".79788")**2 < 2/hi < 2/lo < Q(".798")**2, "c")
    # B_5/B_0 at t=1/2 by even cosine moments, and the dominant-axis ball.
    ratio = Q(2, 3)**5*sum(Q(comb(5, 2*j)*comb(2*j, j), 16**j) for j in range(3))
    require(ratio == Q(101, 324), "Waring weight")
    require(Q(4, 3)*(Q(1, 3)+Q(2, 3)*ratio)**2 < (2/hi)**2, "Waring ball")
    require(Q(5407, 6561) < Q(".908")**2, "projection")
    # Sum through 1/5! and dominate the tail from 1/6! geometrically.
    e_upper = sum(Q(1, factorial(i)) for i in range(6)) + Q(7, 6*factorial(6))
    require(e_upper < Q(11, 4) < Q(5, 3)**2, "Mehler bounds")
    require(1+(Q(7, 4)+Q(64, 9))/2+Q(8, 3)*Q(5, 3) < 10, "current lower bound")
    require((Q(46, 5)-Q(10, 3))**2 > Q(33, 4)**2/2, "curl projection")
    require(Q(10, 3)**2+Q(46, 5)**2 < 96, "current upper bound")
    require(Q(96, 14**2) < 1-Q(5, 14)-Q(10, 14**2), "phase contradiction")
    require(2*14**2 == 392 and Q(".79788")/(4*392+8) > Q(1, 2000), "cover gap")
    require((Q(".908")+Q(".216")/96)**2 * Q(3, 4) < Q(".7978")**2,
            "six coordinates")
    require((Q(".908")+Q(".162")/Q("97.5"))*Q(".877") == Q(".7978")-Q(109, 4062500),
            "star and triangle")
    require(Q(".7978")+Q(1, 2000*100) < Q(".79788"), "common gap")
    require(2*Q(".79788")-Q(1, 2000) > 1, "squared headroom")
    require(sum(Q(18)**i/factorial(i) for i in range(30)) > 40000000,
            "exponential tail")


def primitive(x, k):
    # Even Taylor truncation of exp(-x^2/2), times x^k, integrated from zero.
    return sum((-1)**n*x**(k+2*n+1)/(2**n*factorial(n)*(k+2*n+1))
               for n in range(101))


def triangle():
    cells, scale = 40, 10**22

    def rows(k):
        vals = [primitive(Q(6*i, cells), k) for i in range(cells+1)]
        return [1+int(scale*(b-a)) for a, b in zip(vals, vals[1:])]

    s0, s2, s6 = map(rows, (0, 2, 6))
    left = right = 0
    for i in range(cells):
        for j in range(cells):
            # Cell integrals for 1, x^2, y^4/15 with scale^2 and without 2/pi.
            p = s0[i]*s2[j]
            a = s2[i]*s2[j]
            b = Q(s0[i]*s6[j], 15)
            require(min(p, a, b) > 0, "positive cell data")
            t = Q(1+isqrt(int(scale**2*(11*a+9*b)/(20*p))), scale)
            left += 1+int((t*p+a/t)/scale)
            right += 1+int((t*p+b/t)/scale)
    require(Q(max(left, right), scale)/Q("3.141") < Q(".8765"),
            "both tangent endpoints")
    require(Q(6*3+1, 3)/40000000 < Q(1, 2000)**2, "tail probability")
    print("Triangle tangent numerators at scale", scale, left, right)


def large_coordinate():
    # Cellwise Cauchy, using the same Taylor upper primitive as triangle().
    cells, scale = 150, 10**14
    rows = []
    for k in (0, 2):
        vals = [primitive(Q(6*i, cells), k) for i in range(cells+1)]
        rows.append([1+int(scale*(b-a)) for a, b in zip(vals, vals[1:])])

    def atom(p, t):
        terms = [1+isqrt(int(a*((1-p)*a+p*(1+t)*b)))
                 for a, b in zip(*rows)]
        return Q(sum(terms), scale)+Q(7, 40000000)

    root, b = Q(".90781"), Q(".108")
    require(Q(9, 10)**2 < Q(5407, 6561) < root**2, "uniform constant")
    require(18*b/Q("4.5") < Q(9, 20), "absorb remaining cost")
    require(Q(1, 4)*Q(3, 7)*(1+Q(3, 7)) >
            Q(3, 16)*Q(16, 49)*Q(5, 4), "decreasing distortion")
    # Only the last row, at d=50, assumes matching number at most two.
    for tilted, rows_d in [
            (False, [(5, ".88"), (7, ".87"), (12, ".86"), (20, ".85")]),
            (True, [(5, ".85"), (7, ".84"), (12, ".82"), (20, ".815"),
                    (25, ".81"), (50, ".78")])]:
        for d, p in rows_d:
            p = Q(p)
            t = p/(1+p) if tilted else Q(0)
            r = (1-p)**2/(2*(2-p)) if d == 50 else Q(0)
            z = t/(2+t)
            lower = 2*sum(z**i/i for i in range(1, 12, 2))
            target = sum((p*lower+r)**i/factorial(i) for i in range(8))
            upper = atom(p, t)*(root+b*(Q(1, 2)+18*r)/(d-Q(1, 2)))
            require(upper**2 < target, "large coordinate")
            print("Large coordinate", "tilted" if tilted else "ordinary", d, p)
    p = Q(".78")
    require(p*(1+2*p)/(1+p+p**2) > Q(".82"), "beta endpoint")
    require(Q(".798")*atom(Q(".82"), 0) < Q(".887"), "L endpoint")
    require(Q(2, 3)*Q(".113")/(Q(".82")*Q(".887")) > Q(1, 10), "log slope")
    require((1-1/(2-p)**2)/4 < Q(1, 10), "cost slope")


def residual():
    # Bound E|G|^(19/10) by x=t^10 up to x=(6/5)^10, then Mills at 6.
    require(Q(6, 5)**10 > 6, "tail starts beyond 6")
    u = Q(".798")*(sum((-1)**n*10*Q(6, 5)**(29+20*n)
                        / (2**n*factorial(n)*(29+20*n)) for n in range(101))
                   + Q(37, 6*40000000))
    require(0 < u and u**20 < Q(".496"), "fractional moment")

    # Each row requires 18*2000^k*d^(3+k)*r^d < 1 for every d >= start.
    for start, growth, k, mu in [(100, Q("1.14"), 1, Q(2000, 3141)),
                                  (200, Q("1.33"), 1, Q(2000, 3141)),
                                  (50000, 2, 19, Q(".496"))]:
        r = growth*mu
        require(r*Q(start+1, start)**(3+k) < 1, "successive ratio")
        require(18*2000**k*start**(3+k)*r**start < 1, "initial value")
        print("Triple codegree <=", growth, "^d from d =", start)


if __name__ == "__main__":
    constants()
    triangle()
    large_coordinate()
    residual()
    print("PASS two-coordinate gap and matching-number-two cutoffs")
