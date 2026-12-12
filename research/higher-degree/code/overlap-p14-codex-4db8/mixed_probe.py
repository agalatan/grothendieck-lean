"""One mixed probe for the proposed .60 row, omega = 0. Agent-ID: codex-4db8.

Refs #1289 (claude-b9ee, ENLARGED §5, first trial G at half M_IA).
Use the *centered* form of CONDITIONAL.md (1), including U(w) in the
first variation. The obstruction is specific to these G, M and clipping
parameters. It says nothing about alternative prices or the g80 goal.
Run with python3 -IB mixed_probe.py and python-flint.
"""

from flint import arb as R, ctx

ctx.prec = 100
sq2 = R(2).sqrt()
sq6 = R(6).sqrt()
sq12 = R(12).sqrt()
q = R(655) / 1000
ell, be, bA, bB, nu = [R(x) / 10**6 for x in (635202, 64727, -42775, -25520, 4240)]

# Six real even coefficients followed by the two mixed ones.
u, v, r, s, j, k, w, d = [R(x) / 1000 for x in (-82, -37, -24, -22, -16, 17, 143, 151)]

# The last three entries of (I; G) w and the complete quadratic price.
a, b, c = [(x * w + y * d) / 10000 for x, y in [(1890, 1143), (656, 19), (960, 1034)]]
P = R(2500) / 341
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
cost += (
    5 * (w * w + d * d) / 4
    - a * a
    - P * (b * b + c * c)
    - (1890 * w * w + 3478 * w * d + 2780 * d * d) / 20000
)
for f, g, cap, den in [(2892, 2231, 425, 48), (2851, 2129, 369, 60)]:
    cost += ((f * w + g * d) / 10000) ** 2 * (
        (q * q * 100 / den).min(R(1)) - R(cap) / 1000
    )


def box(x, y):
    xx, yy = x * x, y * y
    T = xx + yy
    L = (T - 2) / sq2
    L5 = (T * T - 6 * T + 6) / sq12
    z2 = xx - yy
    F = ell + be * (T - 2) + nu * L5
    U = x * F + q * (1 - bA * (T - 1) - bB * z2 / sq2)
    V = y * (F - 2 * q * bB * x / sq2)
    J = k * L5
    K = d / sq2 + c * (T - 3) / sq6
    X = (
        x * (u + v + (r + s) * L + J + j * (xx - 3 * yy) / sq6)
        + w * (T - 1)
        + a
        + b * ((T - 2) ** 2 / 2 - 1)
        + z2 * K
    )
    Y = y * (u - v + (r - s) * L + J + j * (3 * xx - yy) / sq6 + 2 * x * K)
    # At zeros we can always use nonnegativity by the supporting line.
    F = U * U + V * V
    if not F > 0:
        return R(0)
    # Twice the centered remainder = 2(sqrt(B^2+C^2)-B)/|W|.
    B = F + X * U + Y * V
    C = X * V - Y * U
    # Nondecreasing in |C| and nonincreasing in B.
    B = B.upper()
    C = abs(C).lower().max(R(0))
    return (2 * ((B * B + C * C).sqrt() - B) / F.upper().sqrt()).lower().max(R(0))


def trial(n):
    # Use the square [-3,3]^2 and zero elsewhere. Real coefficients give
    # reflection symmetry. Each cell has side 1/n and exact Gaussian mass
    # given by the product of two differences of erf divided by four.
    xs = [R(2 * i + 1, 1) / (2 * n) for i in range(-3 * n, 3 * n)]
    es = [(R(i) / n).erf() for i in range(-3 * n, 3 * n + 1)]
    ps = [(y - x) / 2 for x, y in zip(es, es[1:])]
    total = R(0)
    for i, x in enumerate(xs):
        total += ps[i] * sum(ps[j] * box(x, xs[j]) for j in range(3 * n, 6 * n))
    return 2 * total - cost


if __name__ == "__main__":
    gap = trial(128)
    print("quadratic price", cost)
    print("lower bound on excess", gap)
    if not gap > R(17) / 10000:
        raise ArithmeticError("finite mixed probe inconclusive")
