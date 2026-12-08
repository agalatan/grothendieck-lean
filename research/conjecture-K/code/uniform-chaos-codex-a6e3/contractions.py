"""Exact checks for the Stein product, four factors and lower modes.

Agent-ID: codex-a6e3 · #1059. No dependencies outside Python 3.10+.
The scalar checks certify constants. The finite tensor cases exercise
normalizations, slot counts and projections, not the general proof.
"""

from fractions import Fraction as Q
from math import comb as C, factorial as f


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def constants():
    # Partial contractions, generating function at 2/5.
    t = Q(2, 5)
    u, v = (1 + t) / t, 1 + t + t / (1 + t)
    require(u == Q(7, 2) and v == Q(59, 35), "coefficient estimate")
    require(u * v**2 < 10 and 1 / v < Q(3, 5), "partial sum")
    require(Q(9, 25) / (1 - Q(9, 25)) == Q(3, 4)**2, "geometric tail")
    require(Q(6, 5)**2 * Q(2, 5) < 1, "decreasing polynomial error")
    e = (1 + Q(9, 8) * 25) * Q(2, 5)**5 / 256
    require(e == Q(233, 200000) and 2 + e < Q(17, 12)**2, "product error")
    require(e + 2 * Q(17, 12) * Q(3, 64) + Q(3, 64)**2 < Q(1, 7), "product")
    require(Q(2, 3) * Q(3, 131072) == Q(1, 256)**2, "X threshold")

    # Four factors. The ratios are largest at the initial orders.
    require(Q(4, 3 * 4) == Q(1, 3), "R ratio at i=2")
    t = Q(1, 3)
    require(t * (1 + t) / (1 - t)**3 == Q(3, 2), "second geometric moment")
    z = Q(C(10, 5), 4**5)
    require(z == Q(63, 256), "central binomial at d=5")
    require(Q(9, 8)**2 + Q(27, 2)**2 * z**3 < 4, "joint Cauchy bound")
    require(2**5 > 5**2 and Q(6, 5)**2 < 2, "one full contraction")
    require(Q(1, 5) / (1 - Q(1, 5))**2 == Q(5, 16) < Q(1, 3), "first moment")
    require(2 * Q(1, 14) == Q(1, 7) and 14**2 == 196, "four-factor cutoff")
    require(Q(5**4, 196 * 64**5) > max(Q(36, 484**5), Q(11, 395**5)),
            "improves both matching terms at d=5 and hence at larger d")

    require(Q(3**2, 8) <= Q(9, 8)**2, "one full residual")
    require(Q(18, 8) * Q(6, 128) * 9 < 1 and Q(9, 8) + Q(1, 2) <= 2,
            "two full residuals")
    require(Q(5, 3)**3 == Q(125, 27) and 20 * Q(3, 5)**2 == Q(36, 5),
            "large cumulant bound")
    for m in range(1, 13):
        d = 5*m + 1
        wick = Q(f(d) * f(d-1)**2, f(m+1) * f(m)**14)
        require(wick == Q(d, m+1) * Q(f(5*m), f(m)**5)**3 >= Q(125**(d-1), d**12),
                ("Hermite diagram", m))

    # Recovery and gap for the lower-mode test.
    require(4 * Q(2, 3) * Q(22, 7) < 9 and 1728 == 3 * 3 * 192, "off-center norm")
    require(25 * Q(9, 16)**5 < 14 * 1728 and Q(6, 5)**2 * Q(9, 16) < 1,
            "mixed fourth moment")
    require(Q(6, 4**4 + 10 * 4**2 + 15) > Q(1, 72), "positive square")
    require(192**2 - 1 > 2 * 72 and Q(1, 72) - Q(4, 3 * 192) == Q(1, 144),
            "middle-dominated case")
    require(Q(79, 100 * 3 * 144 * 9) > Q(1, 10**5), "absolute gap")
    print("PASS product estimate, four-factor range and lower-mode cutoff")


def slots():
    for d in range(3, 41):
        h = (d - 1) // 2
        if d >= 5:
            require(sum(Q(l*l, 2**(d+l)) for l in range(1, h+1)) <= Q(6, 128),
                    ("truncated second moment", d))
        for k in range(1, h + 1):
            require(Q(C(d, k), C(h, k)) <= C(2*k+2, k) <= 4*C(2*k, k),
                    ("lower-mode ratio", d, k))
            m = d - k
            for a in range((d + 1) // 2, m + 1):
                b = d - a
                lhs = Q(C(d, k) * C(m, a) * C(m, b), C(d, a))**2
                lhs *= Q(C(2*m, m), C(2*m, d) * C(d, a-k))
                rhs = C(d-2*k, a-k) * C(b+k, k) * C(b, k)
                require(lhs == rhs <= 2**(2*d-k-(a-b)), ("triangle", d, k, a))
        for k in range(1, d):
            i = 2 * (d-k)
            for l in range(1, d-k+1):
                j, c = 2 * (d-l), d-k-l
                r2 = Q(f(i) * f(j), (f(d) * f(c))**2)
                require(r2 * 3**(k+l) <= C(2*d, d)**2, ("R", d, k, l))
                if k == l:
                    require(i == d + c and r2 == C(i, d)**2, ("two full", d, i))
                if k > l:
                    a = i - c
                    require(0 < a < d and j > d, "one full split")
                    require(r2 * Q(C(d, a), C(j, d)) == C(i, c) * C(j-d, c),
                            ("one full coefficient", d, k, l))
    print("PASS slot coefficients through order 40")


def dot(u, v):
    return sum(a * v.get(key, 0) * f(key[0]) * f(key[1]) for key, a in u.items())


def square(u):
    # Independent evaluation in the tensor-product Hermite basis.
    out = {}
    for (a, b), x in u.items():
        for (c, e), y in u.items():
            for r in range(min(a, c) + 1):
                for s in range(min(b, e) + 1):
                    ij = a + c - 2*r, b + e - 2*s
                    coeff = f(r) * C(a, r) * C(c, r) * f(s) * C(b, s) * C(e, s)
                    out[ij] = out.get(ij, 0) + x * y * coeff
    return out


def binary_tensor(d, t):
    # The value of a symmetric entry with a ones among its indices is t[a].
    norm = sum(C(d, a) * x*x for a, x in enumerate(t))
    purity = {}
    for k in range(1, d+1):
        m = d-k
        purity[k] = Q(sum(C(m, a) * C(m, b) *
                          sum(C(k, r) * t[a+r] * t[b+r] for r in range(k+1))**2
                          for a in range(m+1) for b in range(m+1)), norm**2)
    R = {}
    for i in range(1, d+1):
        R[i] = {}
        for r in range(d-i+1):
            deriv = {(a, i-a): C(i, a) * t[a+r] for a in range(i+1)}
            for key, v in square(deriv).items():
                R[i][key] = R[i].get(key, 0) + Q(v*C(d-i, r), f(i)*norm)
        require(R[i].pop((0, 0)) == 1, ("derivative mean", d, i))
    energy = {k: dot({ij: v for ij, v in R[d].items() if sum(ij) == 2*k}, R[d])
              for k in range(1, d+1)}
    for i in R:
        for j in range(i, d+1):
            value = dot(R[i], R[j])
            spectral = sum(Q(C(i, k)*C(j, k), C(d, k)**2) * energy[k] for k in range(1, i+1))
            cut = sum(C(i, k)*C(j, k) * purity[k] for k in range(1, i+1))
            cut += C(j, i) * purity[i]
            cut += sum(Q(C(i, k)*C(j, k)*C(i+j-2*k, i-k), C(d, k)**2 * C(2*d-2*k, d-k))
                       * energy[d-k] for k in range(1, i))
            require(value == spectral >= cut, ("mixed covariance", d, i, j))
    s = sum(energy.values()) - 2
    T = R[d-1]
    V = dot(T, T)
    kernel = {(a, d-a): C(d, a) * t[a] for a in range(d+1)}
    b2 = Q(dot(kernel, T)**2, f(d) * norm)
    cumulant = dot(R[d], square(T)) - 2*b2
    require((cumulant*d*d)**2 <= 4 * 64**d * s * V**2, ("mixed cumulant", d))


if __name__ == "__main__":
    constants()
    slots()
    for degree in range(5, 10):
        binary_tensor(degree, [1] + [0]*degree)
        binary_tensor(degree, [((7*a + 3*a*a + degree) % 11)-5 for a in range(degree+1)])
    print("PASS all derivative pairs and mixed cumulants on binary tensors, d=5 through 9")
