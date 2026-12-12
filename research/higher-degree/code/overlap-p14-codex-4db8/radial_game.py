#!/usr/bin/env python3
"""Radial costs for the whole cubic. Agent-ID: codex-4db8, #1289.

Run python3 -IB radial_game.py with python-flint. No numerical optimizer is needed.
"""

from functools import lru_cache
import json
from pathlib import Path
import runpy
import sys
from types import SimpleNamespace

from flint import arb as R, arb_mat as Matrix, ctx, fmpq as Q

HERE = Path(__file__).resolve().parent
SHARED = HERE.parent / "shared-codex-6832"
# Execute under a separate module name. The older checks import their own replay.
sys.path.insert(0, str(SHARED))
old = SimpleNamespace(**runpy.run_path(str(SHARED / "replay.py")))
g = old.g
H, C, EPS, ETA = old.H, old.C, old.eps, old.eta
w = Q(567, 1000)
e, j = (1 - w) * old.E + w * EPS, w * ETA
CAP = Q(7128963, 10**7)
LOWER = Q(1402728559539, 10**12)
T0 = Q(69, 100)
DEN = 1000
SCALE = 10**8
P = Q(142, 1000)
FEE = Q(208, 100000)


def require(ok, message="radial certificate rejected"):
    if not ok:
        raise ArithmeticError(message)


def projection():
    # Bound x^4 - d (1+x^2)(x-k)^2 on x >= k.
    from math import comb

    k, d = Q(23, 100), Q(683, 1000)
    coeff = [-d * k * k, 2 * d * k, -d * (1 + k * k), 2 * d * k, 1 - d]

    def shifted(a, h):
        return [
            sum(coeff[m] * comb(m, i) * a ** (m - i) * h**i for m in range(i, 5))
            for i in range(5)
        ]

    for u in range(23, 101):
        a = shifted(Q(u, 100), Q(1, 100))
        for i in range(5):
            require(sum(a[l] * Q(comb(i, l), comb(4, l)) for l in range(i + 1)) >= 0)
    require(min(shifted(Q(101, 100), Q(1))) >= 0)
    # The tangent to the normal squared excess at variance 2/25.
    price = Q(198, 1000)
    require(R.pi().sqrt() * (-R(3) / 2).exp() / 2 < R(price))
    s = (R(2) / 25).sqrt()
    u = R(k) / s
    phi = (-(u**2) / 2).exp() / (2 * R.pi()).sqrt()
    tail = (u / R(2).sqrt()).erfc() / 2
    require(R(price) * (1 - 2 * R(d) * tail) < R(P))
    require(R(price) * 2 * R(d * k) * (s * phi - R(k) * tail) < R(FEE))


def tail(r):
    # Integral of r^m against the radial law above this knot, m=0,...,11.
    a = r * r
    ex = (-a).exp()
    v = [ex, r * ex + R.pi().sqrt() * r.erfc() / 2]
    for m in range(2, 12):
        v.append(r**m * ex + m * v[m - 2] / 2)
    return v


@lru_cache(None)
def hats():
    # Integrals of the continuous linear hat functions times r^m.
    end = 5 * DEN
    v = [[R(0)] * 11 for _ in range(end + 1)]
    left = tail(R(0))
    for k in range(end):
        right = tail(R(k + 1) / DEN)
        m = [a - b for a, b in zip(left, right, strict=True)]
        for d in range(11):
            a = (k + 1) * m[d] - DEN * m[d + 1]
            v[k][d] += a
            v[k + 1][d] += m[d] - a
        left = right
    require(all(x > 0 for row in v for x in row))
    return v, left


def moments(params, mass, L, B, D):
    require(len(params) == 17 and min(params) > 0 and mass >= 0)
    knots = [*range(0, 2401, 200), 2800, 3300, 4000, 5000]
    require(DEN == 1000 and len(params) == len(knots))
    c5 = R(D) / R(12).sqrt()
    c3 = R(B) - 6 * c5
    c1 = R(L - 2 * B) + 6 * c5
    # F = c1 r + c3 r^3 + c5 r^5. Pay the chord error on both diagonals.
    v, last = hats()
    total = 2 * (last[0] + abs(c1) * last[1] + abs(c3) * last[3] + abs(c5) * last[5])
    rx, ry = last[:11], last[:11]
    l = 0
    for i, hat in enumerate(v):
        if i > knots[l + 1]:
            l += 1
        left, right = knots[l : l + 2]
        y = R((right - i) * params[l] + (i - left) * params[l + 1]) / (right - left)
        r = R(i) / DEN
        f = r * (c1 + r * r * (c3 + r * r * c5))
        s = r + R(1) / DEN
        pad = (6 * abs(c3) * s + 20 * abs(c5) * s**3) / (8 * DEN**2)
        x = y + f**2 / (4 * y) + pad
        y += pad / 2
        total += x * hat[0]
        ix, iy = 1 / (x + R(mass)), 1 / (y + R(mass))
        for d in range(11):
            rx[d] += ix * hat[d]
            ry[d] += iy * hat[d]
    return total, rx, ry


def positive(a):
    # Enclose all leading minors of a symmetric matrix.
    n = a.nrows()
    for k in range(1, n + 1):
        m = Matrix([[a[i, h] for h in range(k)] for i in range(k)])
        require(m.det() > 0, ("nonpositive pivot", k, m.det()))


def blocks(rx, ry):
    root = R(2).sqrt()
    one = [R(1)]
    r = [0, R(1)]
    T = [0, 0, 1 / root]
    z = [-R(1), 0, R(1)]
    rl = [0, -root, 0, 1 / root]
    rl5 = [0, 6, 0, -6, 0, 1]
    L2 = [R(1), 0, -R(2), 0, R(1) / 2]

    def normal(v):
        return [R(x) / R(6).sqrt() for x in v]

    rl5 = [R(x) / R(12).sqrt() for x in rl5]

    def gram(basis, signs=None):
        def cell(i, h):
            def moment(d):
                if signs == "x":
                    return rx[d]
                if signs is None:
                    return ry[d]
                return (rx[d] + signs[i] * signs[h] * ry[d]) / 2

            return sum(
                a * b * moment(k + l)
                for k, a in enumerate(basis[i])
                for l, b in enumerate(basis[h])
            )

        ran = range(len(basis))
        m = Matrix([[cell(i, h) for h in ran] for i in ran])
        positive(m)
        return m.inv()

    return (
        gram([one, z, T], [1, 1, -1]),
        gram([r, rl]),
        gram([r, rl], "x"),
        gram([r, rl, normal([0, 0, 0, 1])], [1, 1, -1]),
        gram([rl, r, rl5]),
        gram([z, T, one, L2, normal([0, 0, -3, 0, 1])], [1, -1, 1, 1, -1]),
    )


def diagonal(*entries):
    return Matrix(
        [
            [R(x) if h == l else 0 for h in range(len(entries))]
            for l, x in enumerate(entries)
        ]
    )


def up(x):
    return Q((x.upper().fmpq() * 10**13).ceil(), 10**13)


def polynomial(valid, value):
    z = value(Q(0), Q(0))

    def coeff(x, y):
        a, b = value(x, y), value(-x, -y)
        return up((a - b) / 2), up((a + b) / 2 - z)

    return valid, up(z), *coeff(Q(1), Q(0)), *coeff(Q(0), Q(1))


def game(weight):
    require(0 < weight < 1)
    return (1 - weight) * old.E + weight * EPS, weight * ETA


def radial(item, costs, node, *, weight=w, penalty=P, fee=FEE, odd=None):
    """The original projection and block tests are the defaults. See #1378 for alternatives."""
    e, j = game(weight)
    ref, rows, params = item
    require(type(ref) is int and all(type(x) is int for x in params))
    t0 = Q(ref, 10**6)
    require(0 < t0 <= T0)
    unused, cp, N, tau, L, B, *curve = [Q(v, SCALE) for v in params]
    require(unused == 0 and cp >= 0 and 0 <= N < weight and tau >= 0)
    require(fee >= 0 and t0 + 2 * penalty > 0)
    v0, G, b0, c2, a5 = node
    h0, h2 = old.prism.cover.h0, old.prism.cover.h2
    require(h0 < 0 < h2)
    slope = -EPS * h0 / h2
    valid = max(Q(0), t0 - tau / slope) if N else Q(0)
    D = 2 * N * ETA * (h0 * (T0 - t0) - tau * h2 / EPS)
    require(D <= 0)
    A = cost = Q(0)
    data = [Q(0)] * 11
    for i, k, a in rows:
        require(
            all(type(x) is int for x in (i, k, a)) and 1 <= i <= 3 and min(k, a) >= 0
        )
        alpha, s = Q(a, SCALE), Q(k, 1000)
        A += alpha
        cost += alpha * costs[i][s]
        data = [x + alpha * y for x, y in zip(data, g.gate(i, s), strict=True)]
    ell, beta, a, b, c, d, f, g2, y0, y1, y2 = data
    H0 = e - N * EPS
    j0 = j - N * ETA
    h = H0 - A * H
    mass = j0 - A * C
    p = 1 - N - A
    require(mass >= 0 and p >= 0 and j0 > 0 and H0 > 0)
    price, rx, ry = moments(curve, mass, L, B, D)
    remote, imag, real, hol, pure, mix = blocks(rx, ry)
    if odd is not None:
        # Keep the two forms from hA2 and hB2 in KSide.kside. The visible
        # basis lists the cubic first, whereas the Lean gate lists it second.
        a0, b0_gate, c0 = odd(rows)
        gain = Matrix([[a0 - A * H, b0_gate], [b0_gate, c0]])
        real += gain
        imag += gain
        pure += Matrix([[c0 - A * H, b0_gate, 0], [b0_gate, a0 + A, 0], [0, 0, 0]])
    positive(imag + diagonal(cp - h, j0))
    positive(real + diagonal(cp * t0 / (t0 + 2 * penalty) - h, j0))
    positive(hol + diagonal(cp * t0 / (t0 + penalty) - h, j0, j0))
    positive(pure + diagonal(-h, p, j0))
    root = R(2).sqrt()
    mix += diagonal(-H0, -H0, 1 - N, j0, j0)
    M = Matrix([[a, b, c], [b, d, f], [c, f, g2]])
    for i, k in enumerate([2, 0, 1]):
        for n, l in enumerate([2, 0, 1]):
            mix[k, l] += M[i, n]
    for i, x in enumerate([1, -root]):
        for n, y in enumerate([1, -root]):
            mix[i, n] += R(cp / (3 + 2 * penalty / t0)) * x * y
    positive(mix)

    # Eliminate X after adding the fibre and node prices.
    R0 = remote + M + diagonal(cp - h, j, j)
    Rxx = Matrix([[R0[i, k] for k in (1, 2)] for i in (1, 2)])
    positive(Rxx)
    inv = Rxx.inv()
    d1, d2 = [Q(k, 10**6) * EPS * v0 for k in (65846, 37758)]

    def value(t, u):
        theta = tau + slope * (t - t0)
        v = R(j0 + (1 - j0) * t * t + cost - 2 * ell * t + A * H * u * u)
        v += R(cp) * (R.pi() / 4 + R(t0 * t0 - 2 * t0 * t + 2 * fee * t0))
        v += price - R(L * t)
        # Compare with the original displaced expression at W=z=X=0.
        const = (
            N
            * (
                G
                - T0 * T0
                + 2 * b0 * (T0 - t)
                + EPS * (u - v0) ** 2
                - (d1 * d1 + d2 * d2) / ETA
                + (theta**2 - 2 * theta * c2) / EPS
            )
            - D * a5 / ETA
        )
        require(D == 2 * N * ETA * (h0 * (T0 - t) - theta * h2 / EPS))
        require(
            const
            == N
            * (
                G
                - T0 * T0
                + 2 * (b0 - h0 * a5) * (T0 - t)
                + EPS * (u - v0) ** 2
                - (d1 * d1 + d2 * d2) / ETA
                + (theta**2 - 2 * theta * (c2 - h2 * a5)) / EPS
            )
        )
        v += R(const)
        v += (R(2 * beta + B) + root * R(N * theta)) ** 2 / (2 * R(H0 + j0))
        x = Matrix(
            [[R(y1 + N * d1) + R0[1, 0] * R(u)], [R(y2 + N * d2) + R0[2, 0] * R(u)]]
        )
        return v - R0[0, 0] * R(u * u) - R(2 * y0 * u) + (x.transpose() * inv * x)[0, 0]

    return polynomial(valid, value)


def ordinary(costs, *, weight=w):
    e, j = game(weight)
    A = (e - j) / (H - C)
    delta = j - A * C
    require(0 < A < 1 and delta > 0)
    for i, records in costs.items():
        for s, price in records.items():
            l, b, k, v, r = g.schur(g.gate(i, s), (j + delta) / A)
            yield (
                Q(0),
                j + A * (price + r) + 2 * (A * b) ** 2 / (e + j),
                -2 * A * l,
                1 - j,
                -2 * A * v,
                A * k,
            )


def cover(polys, *, weight=w, cap=CAP):
    e, j = game(weight)

    def maximum(a, b, c, d):
        v = max(c * a + d * a * a, c * b + d * b * b)
        if d < 0 and a < -c / (2 * d) < b:
            v = -c * c / (4 * d)
        return v

    def visit(a, b, c, d, depth):
        if a * a + c * c > g.PI4:
            return 0, Q(0)
        prices = [
            z + maximum(a, b, r, s) + maximum(c, d, x, y)
            for valid, z, r, s, x, y in polys
            if valid <= a
        ]
        v = min(prices)
        if v < cap:
            return 1, v
        require(depth < 40, ("uncovered", a, b, c, d, v))
        if b - a > d - c:
            m = (a + b) / 2
            left, right = visit(a, m, c, d, depth + 1), visit(m, b, c, d, depth + 1)
        else:
            m = (c + d) / 2
            left, right = visit(a, b, c, m, depth + 1), visit(a, b, m, d, depth + 1)
        return left[0] + right[0], max(left[1], right[1])

    start, upper = Q(44, 100), Q(8, 10)
    r = Q(431, 500)
    require(0 < e - j and 1 - j > (e - j) * r * r)
    require(j + (1 - j) * start**2 + (e - j) * (g.PI4 - r * r * start**2) < cap)
    require(R.pi() / 4 < R(g.PI4) and start**2 + upper**2 > g.PI4)
    count, top = visit(start, T0, Q(0), upper, 0)
    print("Covered rectangles", count, "maximum", old.prism.show(top), flush=True)


def low():
    projection()
    node = old.displaced()[1]
    costs = old.joint.prices()
    plan = json.loads((HERE / "radial_game.json").read_text())
    with ctx.workprec(160):
        polys = [radial(v, costs, node) for v in plan]
    print("Radial trials", len(polys), flush=True)
    cover(polys + list(ordinary(costs)))


def main():
    require(__debug__, "run without -O for the inherited checkers")
    require(
        (H, C, old.E, EPS, ETA)
        == (Q(25, 31), Q(94, 1953), Q(7564, 10000), Q(4, 5), Q(341, 2500))
    )
    require((e, j) == (Q(7811212, 10**7), Q(773388, 10**7)))
    require(0 < LOWER < 1 / CAP)
    low()
    # The intermediate prices are unchanged from Shared section 3.
    high = old.prism.five
    share = (4 * w - 1) / 3
    require(high == Q(1000, 1403) - Q(1, 100000) and 0 < share < w < 1)
    require((1 - share) * Q(713004, 10**6) + share * high < CAP)
    require((1 - w) * Q(713090, 10**6) + w * high < CAP)
    old.peakhull.run(old.joint.orbit / "peaks.txt", w, CAP)
    print("PASS  K >", old.prism.show(LOWER), flush=True)


if __name__ == "__main__":
    main()
