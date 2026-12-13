#!/usr/bin/env python3
"""Edge certificate of the 0.7210 theorem (Sections 5 and 6 of the paper).
Constants gamma = 0.72101, L = 0.75, A = 0.628 and the H table of Section 6.
The check uses exact rational arithmetic and product Bernstein polynomials.
It imports the shared constants and the estimate for pi from verify.py.
The verify.py and audit.py entry points also invoke this certificate.
"""
from fractions import Fraction as Q
from math import comb
from verify import (
    alpha,
    c,
    J,
    retain,
    loss,
    boost,
    intercept,
    gradient,
    fixed,
    pi0,
    pad,
    poly,
    add,
    mul,
    compose,
    split,
    require,
)

g, L, A, target = map(Q, [".72101", ".75", ".628", ".721"])
mcut = Q(".45")
points = [
    (Q(t), Q(h))
    for t, h in [
        ("-1", ".49"),
        (".58", ".49"),
        (".64", ".503"),
        (".70", ".5175"),
        (".78", ".539"),
        (".86", ".565"),
        (".98", ".628"),
        ("1", ".628"),
    ]
]


def minus(p, q):
    return add(p, mul(-1, q))


def bern(p, lo, hi):
    u = compose(poly(p), [lo, hi - lo])
    n = len(u) - 1
    return [sum(u[k] * Q(comb(i, k), comb(n, k)) for k in range(i + 1)) for i in range(n + 1)]


def check(label, polys, lo, hi, ml=Q(0), mh=Q(1)):
    # polys[k] is the coefficient of m^k, a polynomial in t.
    n = max(len(poly(p)) for p in polys)
    rows = [bern(poly(p) + [Q(0)] * (n - len(poly(p))), lo, hi) for p in polys]
    stack = [([bern(list(row), ml, mh) for row in zip(*rows)], 0)]
    count, bound = 0, Q(1)
    while stack:
        table, depth = stack.pop()
        least = min(map(min, table))
        if least > 0:
            count += 1
            bound = min(least, bound)
            continue
        if depth > 34:
            raise ArithmeticError((label, lo, hi, ml, mh, least))
        # Skip a constant coordinate. Otherwise transpose after splitting
        # so that the next step refines the other variable.
        if len(table[0]) == 1:
            require(len(table) > 1)
            table = list(zip(*table))
        for child in zip(*(split(row) for row in table)):
            stack.append((list(zip(*child)), depth + 1))
    return count, bound


def lin(x, y, left, right):
    slope = (y - x) / (right - left)
    return [x - slope * left, slope]


def verify_refinement():
    # 4 times the constant term of the local vertex quadratic in v.
    P = mul(4, [(1 - c) * alpha - g, g - L, L])
    B = [2 * c - 2 * g + L, -2 * L]
    num = minus(mul(B, B), mul(L, P))
    nchecked, bound = 0, Q(1)

    def record(*args):
        nonlocal nchecked, bound
        n, b = check(*args)
        nchecked += n
        bound = min(bound, b)

    record("positive denominator", [P], 0, Q(1, 2))
    record("price", [minus(mul(A, P), num)], 0, Q(1, 2))
    require(0 < A < L and 0 < fixed and 0 < mcut < 1)
    require(points[0][0] == -1 and points[-1][0] == 1)
    require(points[-2][0] == Q(".98") and 400 * A < 4000)
    require(A < 1 and 2 * A < 50 * Q(1, 8) and J + 4000 * (1 + 10 * J) < 200000)
    # Endpoints imply the linear interpolation by concavity in t.
    for t, h in points[:-1]:
        record("cap", [minus(mul(h, [1, -1 - t], P), mul([1, -2], num))], 0, Q(1, 2))
    require(points[-1][1] == points[-2][1] == A)
    # J theta times the signed angular surplus.
    coeffs = []
    a = pi0 / 4
    for i in range(8):
        coeffs += [Q(0), a]
        a *= Q((2 * i + 1) ** 2, 4 * (i + 1) * (i + 2))
    E = mul(J * retain, add(1, coeffs, mul(-alpha, [1, 1])))
    Em = mul(J * retain * (1 - alpha), [1, 1])
    U = [Q(1, 2) + pad, Q(1, 2)]
    V = [Q(1, 2) + pad, -Q(1, 2)]
    for (p, h), (q, k) in zip(points, points[1:]):
        require(p < q)
        H = lin(h, k, p, q)
        D = lin(A * A / h, A * A / k, p, q)
        require(0 < h <= k <= A)
        # Interpolating both quantities gives H D >= A^2.
        cuts = sorted({p, q} | {x for x in [Q("-.31"), Q(0), Q(".31")] if p < x < q})
        for lo, hi in zip(cuts, cuts[1:]):
            center = Q("-.62") if hi <= Q("-.31") else Q(".62") if lo >= Q(".31") else Q(0)
            kappa = [Q(7, 11) * (1 - center**2 / 3), Q(7, 11) * 2 * center / 3]
            charge = [alpha - 1 + loss / 4, alpha - loss / 4]
            R = add(mul(boost, kappa), mul(2 * loss, charge))
            W = add(4 * c, Em if hi <= 0 else E)
            T = add(R, -loss * gradient)
            record("first monotonicity", [add(mul(2, T), -3 * loss * intercept)], lo, hi)
            # P1 pays the average of both caps for every product.
            C0 = minus(W, mul(Q(1, 2), add(A, H)))
            C1 = mul(Q(-1, 2), add(mul(A, U), D))
            D1 = add(mul(2, U), -3)
            P1 = [
                add(mul(2, C0), -J * loss * intercept),
                add(mul(2, C1), mul(C0, D1), mul(J, T), mul(-J * loss * intercept, U)),
                mul(C1, D1),
            ]
            record("P1", P1, lo, hi)
            # P2 uses the cap H+D m until .45 for nonnegative angles.
            N = add(R, mul(loss * gradient, [Q(".5"), Q("-.5")]), mul(-fixed, U))
            record("threshold", [add(mul(mcut, N), -fixed)], lo, hi)
            for small in (True, False):
                a0, a1 = (H, D) if small and lo >= 0 else (A, mul(A, U))
                Q0 = minus(W, a0)
                Q1 = mul(-1, a1)
                if small:
                    # At m0 = fixed/N, no gain is needed.
                    record("threshold payment", [add(mul(N, Q0), mul(fixed, Q1))], lo, hi)
                for m in ([mcut] if small else [mcut, Q(1)]):
                    rem = add(
                        mul(add(Q0, mul(m, Q1)), add(1, mul(m, V))), mul(J, add(mul(m, N), -fixed))
                    )
                    record("P2", [rem], lo, hi)
    require((1 - c) * alpha * Q(1, 10**22) + 100000 * Q(3, 2 * 10**11) + Q(1, 10**6) < g - target)
    print("Refined certificate:", nchecked, "Bernstein pieces, lower bound", bound)
    print("PASS  refined ideal ratio >=", g, " finite-precision target", target)


if __name__ == "__main__":
    verify_refinement()
