# research/higher-degree/code/shared-codex-6832/interaction.py
"""Two antipodal lower bounds for the tilted comparison. codex-6832, #1357."""

from flint import arb as A, acb as C, ctx


def require(test):
    if not test:
        raise ArithmeticError("uncertified interaction")


def excess(row):
    u, x, y, w = [A(i) / 1000 for i in row]
    require(0 < w <= A(3) / 4)
    ell, beta, nu = [A(i) / 10**6 for i in [635202, 64727, 4240]]
    a, e, f = [(A(s) * x + t * y) / 1000 for s, t in [(207, 44), (104, 5), (8, 106)]]
    P = A(2500) / 341
    two = A(2).sqrt()
    E = A(5) / 4 * (x * x + y * y) - a * a - P * (e * e + f * f)
    F = A(104) / 100 * E - (286 * x * x + 302 * x * y + 177 * y * y) / 1000
    F += A(12) / 2280 * (x - two * y) ** 2
    F -= (
        A(8393) / 10000 * ((1213 * x - 3512 * y) / 10000) ** 2
        + A(3362) / 10000 * ((787 * x - 3221 * y) / 10000) ** 2
    )
    plus = (P - A(46) / 10) * u * u + F
    minus = w * w / 250 + sum(
        A(d) / 100000 * ((w * w + (A(t) / 1000) ** 2).sqrt() - A(t) / 1000)
        for d, t in [(88802, 683), (129406, 789)]
    )
    n, den = 256, 64
    base = A.pi() / n
    angles = [C(0, 2 * i * base).exp() * base.sin() / base for i in range(n)]

    def primitive(k, j):
        return ((A(j) / den) ** 2).gamma_lower(1 + A(k) / 2)

    total = A(0)
    # Radial moments already include the mass of each annulus.
    for j in range(6 * den):
        m = [primitive(k, j + 1) - primitive(k, j) for k in range(6)]
        W = (
            (ell + u) * m[1]
            + beta * (m[3] - 2 * m[1])
            + nu * (m[5] - 6 * m[3] + 6 * m[1]) / A(12).sqrt()
        )
        c = x * (m[2] - m[0]) + a * m[0] + e * (m[4] - 4 * m[2] + 2 * m[0]) / 2
        d = y * m[2] / two + f * (m[4] - 3 * m[2]) / A(6).sqrt()
        B = C(0, w * (m[1] + (m[3] - 2 * m[1]) / (20 * two)))
        for v in angles:
            X = c * v.conjugate() + d * v

            def H(z, b):
                return abs(z + b) + abs(z - b) - 2 * z.real

            total += (H(W + X, B) + H(W - X, 0)).max(H(W - X, B) + H(W + X, 0))
    bound = total / (2 * n) - plus - minus / 2
    print("Matching excess", row, bound, flush=True)
    require(bound > 0)
    return bound


def main():
    ctx.prec = 168
    require(excess((-100, 280, 190, 740)) > A(98156) / 10**7)
    require(excess((-103, 274, 172, 750)) > A(100524) / 10**7)
    row = (-61, 165, 71, 544)
    v = excess(row)
    u, x, y, w = [A(i) / 1000 for i in row]
    factor = A.pi() / ((x * x + y * y).sqrt() * w * w)
    reserve = (u * u + x * x + y * y + w * w / 2) / 200
    require(v > A(45532) / 10**7)
    require(factor * v > A(269) / 1000)
    require(factor * (v + reserve) > A(3234) / 10000)
    print(
        "PASS  Radial norm",
        factor * v,
        "with reserve",
        factor * (v + reserve),
        flush=True,
    )


if __name__ == "__main__":
    main()
