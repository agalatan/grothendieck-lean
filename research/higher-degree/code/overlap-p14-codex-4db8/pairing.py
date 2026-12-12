"""Local changes of the pairing in TILTED (1). Agent-ID: codex-4db8 (#1289).

Standalone replay with python3 -IB pairing.py and python-flint.
See PAIRING.md for the relaxation and the proof of the error bounds.
"""

from math import comb

from flint import acb as C, arb as R, ctx

ctx.prec = 96
sq2, sq6, sq12 = [R(j).sqrt() for j in (2, 6, 12)]
p, P = R(5) / 4, R(2500) / 341
n2 = p - P * (R(75) / 1000) ** 2
n3 = p - (R(45) / 100) ** 2 - P * (R(7) / 100) ** 2
ell, be, bA, bB, nu = [R(x) / 10**6 for x in (635202, 64727, -42775, -25520, 4240)]
b0 = R(2) / 5


def profile(T):
    return ell + be * (T - 2) + nu * (T * T - 6 * T + 6) / sq12


q = b0 * profile(b0**2) / (1 + bA - (bA + bB / sq2) * b0**2)
# In each X row the last two entries are w. The Y row is (omega, Im eta_1, ...).
rows = [
    [-11, 0, 1, 0, -4, -1, -28, -16],
    [-138, -36, -38, -17, -12, 30, 627, 288],
    [218, 147, -28, -38, -10, 3, 14, -16, 4],
]
x0, x1, coeff = [[R(j) / 1000 for j in row] for row in rows]


def plus(row, q=q):
    u, v, r, s, j, k, w, d = row
    a = (207 * w + 44 * d) / 1000
    e = (104 * w + 5 * d) / 1000
    f = (8 * w + 106 * d) / 1000
    val = sum(
        (P - R(m) / 100) * x * x
        for m, x in zip((460, 305, 275, 275, 265, 305), row[:6])
    )
    val += (-100 * u * r - 120 * v * s + 60 * u * k - 145 * r * k) / 50
    val += 104 * (p * (w * w + d * d) - a * a - P * (e * e + f * f)) / 100
    val -= (286 * w * w + 302 * w * d + 177 * d * d) / 1000
    val += 2 * 60 * (w - sq2 * d) ** 2 / (100 * 3 * 76)
    for m, n, den, cap in [(1213, -3512, 28, 8393), (787, -3221, 135, 3362)]:
        val += ((m * w + n * d) / 10000) ** 2 * (
            (q * q * 100 / den).min(R(1)) - R(cap) / 10000
        )
    val += q * (826 * w + 970 * d) / 10000 + 19 * q * q / 1000
    return val, (u, v, r, s, j, k, w, d, a, e, f)


def minus(row):
    o, a, h, c, d, e, f, g, j = row
    val = 104 * sum(z * z for z in row[1:]) / 100 + a * a / (70 * n2)
    val += 4 * o * o / 1000 + (
        527 * o * h + 318 * c * e - 907 * c * j - 1265 * e * j - 1800 * d * f
        - 660 * c * d + 278 * c * f + 1793 * e * f + 733 * d * j
    ) / 5000
    exact = val
    major = val
    for m, n in [(88802, 683), (129406, 789)]:
        r = R(n) / 1000
        exact += m * ((r * r + o * o).sqrt() - r) / 100000
        major += m * o * o / (200000 * r)
    return exact, major


C0, X0 = plus(x0)
C1, X1 = plus(x1)
D1, D2 = minus(coeff)
m0, m1, m2, m3, m4, m5, m6, m7, m8 = [
    v / u for v, u in zip(coeff, [R(1), n2.sqrt(), n3.sqrt()] + [P.sqrt()] * 6)
]


def evaluate(x, y, check=False, omit=False):
    """The four centered integrands with their Gaussian density."""
    xx, yy = x * x, y * y
    T = xx + yy
    l = (T - 2) / sq2
    l5 = (T * T - 6 * T + 6) / sq12
    l2 = (T - 2) ** 2 / 2 - 1
    z2, t3 = xx - yy, (T - 3) / sq6
    base = profile(T)
    U = x * base + q * (1 - bA * (T - 1) - bB * z2 / sq2)
    V = y * (base - 2 * q * bB * x / sq2)
    mass = (-T).exp() / R.pi()
    H = m0 * (1 + l / 20) + m2 * (l + R(45) / 100 + 7 * l5 / 100)
    B = m1 * (1 + 75 * l / 1000)
    # The minus coefficients are purely imaginary, so multiply by i.
    A = -(y * (H - B) + 2 * x * y * ((m4 - m7) / sq2 + m6 * t3))
    D = x * (H + B) + m3 + z2 * ((m4 + m7) / sq2 + m6 * t3) + m5 * (T - 1) + m8 * l2
    W2 = U * U + V * V
    if check and not W2.real > 0:
        return None
    if not omit:
        W = W2.sqrt()
    vals = []
    for u, v, r, s, j, k, w, d, a, e, f in (X0, X1):
        K = d / sq2 + f * t3
        X = (
            x * (u + v + (r + s) * l + k * l5 + j * (xx - 3 * yy) / sq6)
            + w * (T - 1) + a + e * l2 + z2 * K
        )
        Y = y * (u - v + (r - s) * l + k * l5 + j * (3 * xx - yy) / sq6 + 2 * x * K)
        if omit:
            vals.extend([mass * (4 * (abs(X) + abs(Y)) + 2 * (abs(A) + abs(D)))] * 2)
            continue
        F, G = U + X, V + Y
        z = F * F + G * G
        zp = (F + A) ** 2 + (G + D) ** 2
        zm = (F - A) ** 2 + (G - D) ** 2
        if check and not (z.real > 0 and zp.real > 0 and zm.real > 0):
            return None
        tangent = 2 * (F * U + G * V) / W
        vals.extend([mass * (2 * z.sqrt() - tangent), mass * (zp.sqrt() + zm.sqrt() - tangent)])
    return vals


def replay(n=6, depth=16):
    rule = [R.legendre_p_root(n, j, weight=True) for j in range(n)]
    factor = R(2) / ((2 * n + 1) * comb(2 * n, n) ** 2)
    fixed = [R(0) for _ in range(4)]
    omitted = [R(0) for _ in range(4)]
    counts = [0, 0, 0]
    gain = R(0)

    def visit(x, y, h, level):
        nonlocal gain
        if not level:
            counts[2] += 1
            bound = evaluate(x + R(0, h), y + R(0, h), omit=True)
            for i, t in enumerate(bound):
                omitted[i] += 8 * h * h * t.upper()
            return
        delta = C(R(0, 3 * h), R(0, 2 * h))
        lim = evaluate(x + delta, y + delta, check=True)
        if lim is None:
            e = h / 2
            for i in [-e, e]:
                for j in [-e, e]:
                    visit(x + i, y + j, e, level - 1)
            return
        cell = [R(0, (8 * h * h * factor * abs(t)).upper()) for t in lim]
        for xi, wi in rule:
            for yj, wj in rule:
                t = evaluate(x + xi * h, y + yj * h)
                weight = 2 * h * h * wi * wj
                for i in range(4):
                    cell[i] += weight * t[i]
        for i in range(4):
            fixed[i] += cell[i]
        a, b = cell[0] + cell[3], cell[1] + cell[2]
        choose = int(b.lower() > a.lower())
        counts[choose] += 1
        gain += (a, b)[choose]

    for x in (R(-3), R(3)):
        visit(x, R(3), R(3), depth)
    print("straight, crossed, omitted panels", *counts)
    return gain, fixed, omitted


def certify(gain, fixed, omitted):
    """Include the Gaussian tail in all four upper bounds."""
    if len(fixed) != 4 or len(omitted) != 4 or not all(t >= 0 for t in omitted):
        raise ArithmeticError("expected four fixed integrals and nonnegative omissions")
    # Triangle bound for the L2 norms using the unit columns in MIXED_PROBE.
    x_bound = max(sum(abs(t) for t in row) for row in (X0, X1))
    y_bound = (
        105 * abs(m0) / 100 + 1075 * abs(m1) / 1000 + 152 * abs(m2) / 100
        + sum(abs(t) for t in (m3, m4, m5, m6, m7, m8))
    )
    tail = (4 * x_bound + 2 * y_bound) * R(-18).exp()
    if not (x_bound < 2 and y_bound < 1 and tail < R(2) / 10**7):
        raise ArithmeticError("tail")
    if not (0 < b0 < R(15) / 16 and abs(coeff[0]) < R(3) / 4 and D1 < D2):
        raise ArithmeticError("profile or price order")
    for row in (x0, x1):
        if not sum(t * t for t in row + coeff) < (R(4) / 5) ** 2:
            raise ArithmeticError("coefficient radius")
    prices = (C0, C0 + D1, C1, C1 + D1)
    margins = [price - a - b - tail for price, a, b in zip(prices, fixed, omitted)]
    if not all(m > R(8) / 10000 for m in margins):
        raise ArithmeticError("a fixed pairing is not certified")
    excess = (gain - C0 - C1 - D2) / 2
    if not excess > R(15) / 10000:
        raise ArithmeticError("local matching excess is not certified")
    return margins, excess


if __name__ == "__main__":
    margins, excess = certify(*replay())
    print("fixed margins bounded below by", *(t.lower().str(7) for t in margins))
    print("local excess bounded below by", excess.lower().str(7))
