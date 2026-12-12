"""Mixed probe with arbitrary defenders at the proposed .60 row.

Agent-ID: codex-4db8 (#1289). Run with python3 -IB mixed_probe.py and
python-flint. See MIXED_PROBE.md for the precise support inequality,
dual tangent and Cauchy bound. No numerical optimization is used here.
"""

from flint import arb as R, acb as C, ctx
from math import comb

ctx.prec = 96
sq2 = R(2).sqrt()
sq6 = R(6).sqrt()
sq12 = R(12).sqrt()
P = R(2500) / 341

# Joint attack and the center of the three free test coefficients.
q = R(476) / 1000
ell, be, bA, bB, nu = [R(x) / 10**6 for x in (635202, 64727, -42775, -25520, 4240)]
u, v, r, s, j, k, w, d = [
    R(x) / 10000 for x in (-316, -164, -134, -131, -97, 141, 740, 740)
]
eta = [R(x) / 10000 for x in (1591, 1668, 305, -665, -394, -212, 262, -240, 172)]
a, b, c = [R(x) / 100000 for x in (-352, 454, 488)]

# Price before the optional clipping increment, with M = 0.
cost = (
    P * sum(x * x for x in [u, v, r, s, j, k])
    - (
        460 * u * u
        + 305 * v * v
        + 275 * r * r
        + 275 * s * s
        + 265 * j * j
        + 305 * k * k
    )
    / 100
    + (-100 * u * r - 120 * v * s + 60 * u * k - 145 * r * k) / 50
)
cost += sum(x * x for x in eta) + 5 * (w * w + d * d) / 4 - a * a - P * (b * b + c * c)
clip = R(0)
for f, g, cap, den in [(2892, 2231, 425, 48), (2851, 2129, 369, 60)]:
    clip += ((f * w + g * d) / 10000) ** 2 * (
        (q * q * 100 / den).min(R(1)) - R(cap) / 1000
    )

# F0 has coefficient .05 and F1 has .075. The minus price is identity.
n1 = (R(5) / 4 - P / 400).sqrt()
n2 = (R(5) / 4 - P * (R(75) / 1000) ** 2).sqrt()
n3 = (R(5) / 4 - (R(45) / 100) ** 2 - P * (R(7) / 100) ** 2).sqrt()
m0, m1, m2, m3, m4, m5, m6, m7, m8 = [
    x / y for x, y in zip(eta, [n1, n2, n3] + [P.sqrt()] * 6)
]


def evaluate(x, y, check):
    """Centered sum and half its three derivatives, with the density."""
    xx, yy = x * x, y * y
    T = xx + yy
    L = (T - 2) / sq2
    L5 = (T * T - 6 * T + 6) / sq12
    L2 = (T - 2) ** 2 / 2 - 1
    z2 = xx - yy
    F = ell + be * (T - 2) + nu * L5
    # Baseline W, even response X + iY and odd response A + iD.
    U = x * F + q * (1 - bA * (T - 1) - bB * z2 / sq2)
    V = y * (F - 2 * q * bB * x / sq2)
    J = k * L5
    T3 = (T - 3) / sq6
    K = d / sq2 + c * T3
    X = (
        x * (u + v + (r + s) * L + J + j * (xx - 3 * yy) / sq6)
        + w * (T - 1)
        + a
        + b * L2
        + z2 * K
    )
    Y = y * (u - v + (r - s) * L + J + j * (3 * xx - yy) / sq6 + 2 * x * K)
    H = m0 * (1 + L / 20) + m2 * (L + R(45) / 100 + 7 * L5 / 100)
    B = m1 * (1 + 75 * L / 1000)
    A = x * (H + B) + m3 + z2 * ((m4 + m7) / sq2 + m6 * T3) + m5 * (T - 1) + m8 * L2
    D = y * (H - B) + 2 * x * y * ((m4 - m7) / sq2 + m6 * T3)
    W2 = U * U + V * V
    F = U + X
    G = V + Y
    fp, gp, fm, gm = F + A, G + D, F - A, G - D
    plus = fp * fp + gp * gp
    minus = fm * fm + gm * gm
    # The extensions are polynomials in two independent arguments.
    # Use principal square roots only on the open right half-plane.
    if check and not (W2.real > 0 and plus.real > 0 and minus.real > 0):
        return None
    W, A, B = W2.sqrt(), plus.sqrt(), minus.sqrt()
    tx = fp / A + fm / B - 2 * U / W
    ty = gp / A + gm / B - 2 * V / W
    mass = (-T).exp() / R.pi()
    return [
        mass * f
        for f in (
            A + B - 2 * (F * U + G * V) / W,
            tx / 2,
            tx * L2 / 2,
            (tx * z2 + ty * 2 * x * y) * T3 / 2,
        )
    ]


def trial(n, depth):
    rule = [R.legendre_p_root(n, j, weight=True) for j in range(n)]
    # GL remainder per unit area, two axes, Cauchy radius twice the halfwidth.
    factor = R(2) / ((2 * n + 1) * comb(2 * n, n) ** 2)
    total = [R(0) for _ in range(4)]
    err = [R(0) for _ in range(4)]
    count = [0] * (depth + 1)

    def step(x, y, h, level):
        # Outside the retained panels, the whole centered sum is nonnegative.
        if level == 0:
            count[0] += 1
            return
        # Disks of radius 2h about every point of the real panel.
        delta = C(R(0, 3 * h), R(0, 2 * h))
        lim = evaluate(x + delta, y + delta, True)
        if lim is None:
            e = h / 2
            for i in [-e, e]:
                for j in [-e, e]:
                    step(x + i, y + j, e, level - 1)
            return
        count[level] += 1
        # The area 4h^2 is doubled for reflection across the real axis.
        for i in range(4):
            err[i] += 8 * h * h * factor * abs(lim[i]).upper()
        for xi, wi in rule:
            for yj, wj in rule:
                val = evaluate(x + xi * h, y + yj * h, False)
                ww = 2 * h * h * wi * wj
                for i in range(4):
                    total[i] += ww * val[i]

    for x in (R(-2), R(2)):
        step(x, R(2), R(2), depth)
    print("retained panels", sum(count[1:]), "omitted", count[0])
    print("Cauchy errors", *[x.str(7) for x in err])
    gain, g, h, k = [z + R(0, e.upper()) for z, e in zip(total, err)]
    # The lower bound survives minimization over all three coefficients.
    diff = gain - cost - clip - (g + a) ** 2 - ((h + P * b) ** 2 + (k + P * c) ** 2) / P
    print("price", cost.str(14), "clipping", clip.str(14))
    print("lower bound on excess after clipping", diff.lower().str(12))
    return diff


if __name__ == "__main__":
    if not (R(79) / 10**6 < clip < R(80) / 10**6):
        raise ArithmeticError("clipping increment")
    if not trial(6, 14) > R(91) / 10**6:
        raise ArithmeticError("universal mixed probe inconclusive")
