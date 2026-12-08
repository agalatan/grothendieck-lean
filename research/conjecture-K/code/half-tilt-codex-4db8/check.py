"""codex-4db8. Exact half-tilt kernel certificate. Python 3, no dependencies."""

from fractions import Fraction as Q
from bisect import bisect_right
from math import factorial

ROWS = [(5592000, 1432000, 5053), (5514887, 1395547, 5067), (5436152, 1346442, 5092)]
S = 10**18


def grid(stop, step, ratio, start=0):
    while start < stop:
        yield start
        start += max(step, start // ratio)
    yield stop


def exp_step(n):
    x = Q(-n, 1000000)
    lo = sum(x**j / factorial(j) for j in range(10))
    return lo, lo + x**10 / factorial(10)


def table(a, b):
    # Every entry is monotone. Indices 0,1 increase, all others decrease.
    steps = {}
    out = []
    xs = []
    el = eh = S * S
    old = 0
    for n in grid(50000000, 750, 440):
        t = Q(n, 10**6)
        if n - old not in steps:
            steps[n - old] = exp_step(n - old)
        lo, hi = steps[n - old]
        el = el * lo.numerator // lo.denominator
        eh = -((-eh * hi.numerator) // hi.denominator)
        old = n
        A, B = a + b * t, a + 3 * b * t
        d = 1 / (A * B)
        th = 1 + b / A + 3 * b / B
        m = th * (2 * th - 1) + (b / A) ** 2 + (3 * b / B) ** 2
        e = Q(el, S * S)
        j = ((1 - (1 + t) * e) / t**2 if n else Q(1, 2)) + 2 * b * e / B
        # The difference eh-el divided by S² is tiny even after division by t².
        assert (eh - el) * (1 + t) * (1 / t**2 + 1 if n else 1) < S
        vals = [t, B / A, d, th, m, e * d * d, j / A**4, b / A, a * b / A**2]
        out.append(tuple(int(val * S) for val in vals))
        xs.append(int(t * A * A * S))
    return xs, out


def integrate(v0, v1, xs, tbl, ys, rho, upper):
    # Coordinates v and y scaled by 10^9. All interval endpoints for
    # radial data scaled by S. Enclose +/- parts of both kernels at u=0,U.
    p = 0
    res = [0] * 8
    for y0, y1 in zip(ys, ys[1:]):
        l = bisect_right(xs, v0 * 10**9 + y0 * y0 - 1) - 1
        h = bisect_right(xs, v1 * 10**9 + y1 * y1)
        assert h < len(xs)
        low, high = tbl[max(0, l)], tbl[h]
        t, r, d, g, m, f, j, b, z = low
        T, R, D, G, M, F, J, B, Z = high
        # t,r increase. All other coordinates decrease. Round out by
        # 100 units to cover endpoint errors and the elementary divisions.
        T += 100
        R += 100
        d += 100
        g += 100
        m += 100
        f += 100
        j += 100
        b += 100
        z += 100
        D = max(0, D - 100)
        G -= 100
        M -= 100
        F = max(0, F - 100)
        J = max(0, J - 100)
        B -= 100
        Z -= 100
        dy = y1 - y0
        p += 2 * G * F * dy
        for idx, u in ((0, 0), (4, upper)):
            # p=A base, q=B base before division by sqrt(2), n=negative shared tilt.
            # Use positive and negative sums separately. Quantities scaled by S^3.
            al = 1000 * S * (S * S + G * (S + r) // 2 - z * S) + u * D * (
                (3 * G - S) * S + M * S // 2
            )
            ah = 1000 * S * (S * S + (g * (S + R) + 1) // 2 - Z * S) + u * d * (
                (3 * g - S) * S + m * S // 2
            )
            bl = 1000 * S * (S * S + 3 * r * S // 2) + u * D * (
                (3 * G - S) * S + (G + 2 * B) * r
            )
            bh = 1000 * S * (S * S + 3 * R * S // 2) + u * d * (
                (3 * g - S) * S + (g + 2 * b) * R
            )
            nl = t * (1000 * S * G + u * D * M)
            nh = T * (1000 * S * g + u * d * m)
            assert min(al, bl) >= 0
            # 2F ~ e^{-t}/J^2 integrated over the full real y-axis.
            # J' integral uses only positive y. Upper and lower bounds round outwards.
            jl = 500 * S**3 * J
            jh = 500 * S**3 * j
            res[idx] += (2 * (F * al - f * nh) - jh) * dy
            res[idx + 1] += (2 * (f * ah - F * nl) - jl) * dy
            # sqrt(2) in (1.41421,1.41422); bound its reciprocal by 0.707106..7.
            cl = F * (1000 * S * G + u * D * M) * S
            ch = f * (1000 * S * g + u * d * m) * S
            res[idx + 2] += (
                2 * (707106 * F * bl - 707107 * f * nh) - 100 * rho * (jh + ch)
            ) * dy
            res[idx + 3] += (
                2 * (707107 * f * bh - 707106 * F * nl) - 100 * rho * (jl + cl)
            ) * dy
    den = 1000 * S**4 * 10**9
    tail = Q(4, 10**6)
    return Q(p, S * S * 10**9), [
        (
            max(abs(Q(res[i], den)), abs(Q(res[i + 1], den))) + tail,
            max(abs(Q(res[i + 2], den * 10**6)), abs(Q(res[i + 3], den * 10**6)))
            + tail,
        )
        for i in [0, 4]
    ]


def check_tails(a, b):
    """Bounds at t=7 suffice by monotonicity of the radial factors."""
    assert a > Q(".54") and b > 0
    assert 7 * (a + 7 * b) ** 2 < 18
    assert 39 * (a + 39 * b) ** 2 < 40**2
    assert 50 * (a + 50 * b) ** 2 > 18 + 40**2
    A, B = a + 7 * b, a + 21 * b
    d = 1 / (A * B)
    theta = 1 + b / A + 3 * b / B
    m = theta * (2 * theta - 1) + (b / A) ** 2 + (3 * b / B) ** 2
    assert d <= Q(".202") and theta <= Q("1.23") and m <= Q("1.83")
    assert a * b / A**2 <= Q(".04") and b / A <= Q(".1") and Q(".072") * d <= Q(".015")
    assert 2 * Q(22, 7) * (a + 3 * b) ** 2 < Q("2.5") ** 2
    # Each affine majorant divided by t is largest at the left endpoint.
    term = Q("1.23") * 7 + Q(".015") * Q("1.83") * 7
    first = Q("3.5") + term + Q(".015") * Q("3.61")
    second = Q(".708") * (Q("5.5") + term + Q(".015") * 7)
    second += Q(".255") * (Q("1.23") + Q(".015") * Q("1.83"))
    assert Q(".202") * max(first, second) <= Q(".36") * 7
    assert Q(".36") * d * 39 * Q("2.5") / 10**8 + Q(1, 6 * 40**3) < Q(4, 10**6)
    assert Q(".36") * d * 7 * Q("2.5") / 90 + Q(1, 8 * 18 * 4) < Q(".016")


def check(row, upper, alpha, beta, intercept, slope, mean):
    assert 0 < upper <= 72 and isinstance(upper, int)
    u = Q(upper, 1000)
    assert u * 91 / 2 <= mean < 18 and intercept + u * Q(15, 4) * slope <= 1
    assert min(alpha, beta, intercept, slope) > 0
    assert 3 * Q(22, 7) / 16 * 2 * Q(16, 1000) ** 2 < beta * (
        intercept + 18 * slope
    ) * (1 - mean / 18)
    a, b, rho = row
    check_tails(Q(a, 10**7), Q(b, 10**7))
    assert 0 < rho <= 5100
    xs, tbl = table(Q(a, 10**7), Q(b, 10**7))
    ys = list(grid(40 * 10**9, 1800000, 150))
    vs = list(grid(18 * 10**9, 850000, 85))
    worst = (0, 0)
    for v0, v1 in zip(vs, vs[1:]):
        p, k = integrate(v0, v1, xs, tbl, ys, rho, upper)
        vl, vh = Q(v0, 10**9), Q(v1, 10**9)
        w = intercept + vl * slope
        gap = vl - mean
        rhs = alpha * p + beta * (3 if gap >= 0 else Q(22, 7)) * gap
        assert rhs > 0, (v0, rhs)
        for A, B in k:
            lhs = Q(3, 16) * vh * (A * A + B * B) / w
            worst = max(worst, (lhs / rhs, v0))
    print(
        row, "energy in thousandths", upper,
        len(vs) - 1,
        "boxes, maximum ratio rounded up in millionths",
        -(-(10**6) * worst[0] // 1),
        "near v*10^9 =",
        worst[1],
        flush=True,
    )
    assert worst[0] < 1


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O")
    assert 2 * 707106**2 < 10**12 < 2 * 707107**2
    assert 4045313**2 * 42 < (88 * 3 * 100000) ** 2
    assert sum(Q(7, 2) ** n / factorial(n) for n in range(10)) > 30
    assert sum(Q(39, 2) ** n / factorial(n) for n in range(32)) > 10**8
    for row, cost, reserve, cap in zip(
        ROWS, (24, 23, 22), (13, 10, 6), (46300, 54531, 63332), strict=True
    ):
        k = Q(cost, 100) * (1 + Q(row[2], 10000) ** 2)
        assert 1 - Q(".26") / k > Q(reserve, 100)
        assert Q(cap, 10**6) <= Q(".064")
    # Extended Row 6 for the global comparison in #1241.
    assert Q(".274") < Q(".22") * (1 + Q(".5092")**2)
    check(ROWS[2], 72, Q(".274"), Q(".00045"), Q(".963"), Q(".135"), Q("3.28"))
    for row in reversed(ROWS):
        check(row, 64, Q(".26"), Q(".001"), Q(".95"), Q(".2"), Q("2.92"))
