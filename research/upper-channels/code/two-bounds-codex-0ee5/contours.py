# research/upper-channels/code/two-bounds-codex-0ee5/contours.py
"""Projection of phase and three contours for the new map."""

from math import comb
from flint import acb, acb_poly, arb, fmpq as Q, ctx
from energies import DATA, BITS, coefficients

ctx.prec = 160


def require(test, reason=None):
    if not test:
        raise ValueError(reason)


def residual(edges, cr, j, bits):
    # The m=1 angular coefficient is in position 17+1.
    n = len(edges) - 1
    require(
        edges[0] == 0
        and edges[-1] == 1536
        and all(u < v for u, v in zip(edges, edges[1:]))
    )
    c = cr[18]
    require(len(c) == n * n)
    a = [(-arb(2 * j) * arb(Q(x, 256)) ** 2).exp() for x in edges]
    p = [x - y for x, y in zip(a, a[1:])]
    val = sum(p[k] * sum(c[n * k + h] * p[h] for h in range(n)) for k in range(n))
    return 2 * (1 - val / 2 ** (4 * bits))


def sq(x):
    return x.real**2 + x.imag**2


def contractive(a, b, c):
    # Operator norm of the symmetric 2x2 matrix with entries a,b,c.
    x = 1 - sq(a) - sq(b)
    y = 1 - sq(c) - sq(b)
    return x > 0 and x * y > sq(a.conjugate() * b + b.conjugate() * c)


def test(j, M, k, ct, st, a, b, c):
    # R reduced to the active coordinates. g=1-2j.
    g = 1 - 2 * j
    u = 1 - j
    x = ct * a + st * b
    y = ct * b + st * c
    if k == 1:
        z = ct * x + st * y
        return (
            all(sq(g + sign * 2 * j * z) < 1 for sign in (-1, 1))
            and M * (2 * j) * (u + j * sq(z)) > 1
        )
    if k == 2:
        # I - (I - 2j Sigma)^* (I - 2j Sigma), Sigma of size 3.
        p, q = 2 * j * x, 2 * j * y
        A = 1 - g * g - sq(p) - sq(q)
        B = 1 - g * g - sq(p)
        C = 1 - g * g - sq(q)
        X = 2 * g * p.real
        Y = 2 * g * q.real
        Z = -p.conjugate() * q
        det = A * B * C - A * sq(Z) - B * Y**2 - C * X**2 + 2 * X * Y * Z.real
        return (
            A > 0
            and A * B > X**2
            and det > 0
            and M**2 * (2 * j) ** 3 * u * (u + j * (sq(x) + sq(y))) ** 2 > 1
        )
    require(k == 3)
    for sign in (-1, 1):
        m = sign * 2 * j
        if not contractive(g + m * a, m * b, g + m * c):
            return False
    det = u * u + u * j * (sq(a) + 2 * sq(b) + sq(c)) + j * j * sq(a * c - b * b)
    return M * (2 * j) ** 2 * det > 1


def channel(
    edges,
    cr,
    aux=None,
    *,
    main=None,
    data=DATA,
    last=(102610, 210),
    order=503,
    mixed=(103370, 210)
):
    if aux is None:
        ct, st, h, se, ce, d = data["cell_params"]
        nums = main if main is not None else (data["p_ints"], data["q_ints"])
        bits = BITS
        j = Q(42, 100)
        deg, rad = 73, Q(112, 100)
        bounds = [(105900, 165), mixed, last]
    else:
        ct, st, h, se, ce, d = (
            13736459,
            4282500,
            14388541,
            15924976,
            7243593,
            17494985,
        )
        nums = aux
        bits = 16
        j = Q(19, 100)
        deg, rad = 15, Q(108, 100)
        bounds = [(103470, 300), (103200, 550), (103000, 950)]
    require(ct**2 + st**2 == h**2 and se**2 + ce**2 == d**2)
    ct, st, se = arb(Q(ct, h)), arb(Q(st, h)), arb(Q(se, d))
    a = ct * ct + st * st * se
    b = ct * st * (1 - se)
    c = st * st + ct * ct * se

    polys = [[Q(x, 10**15) for x in row] for row in nums]
    require(all(sum(map(abs, p)) <= 1 for p in polys) and polys[1][0] == 0)
    P, Qp = [acb_poly(p) for p in polys]
    diff = residual(edges, cr, j, bits)
    ph = 1 - arb.pi() / 4 * sum(
        Q(comb(2 * k, k) ** 2, 16**k * (k + 1)) for k in range((deg + 1) // 2)
    )
    print("Cayley", "squared errors", diff, ph, flush=True)
    require(diff > 0 and ph > 0 and ph <= 2 * j)
    # P has unweighted norm <= 1/sqrt(2j), D <= 2, U <= 1.
    mass = max(
        [Q(1)]
        + [sum(abs(v) * rad ** (2 * k + 1) for k, v in enumerate(p)) for p in polys]
    )
    low = arb(mass**deg / rad**order) * 6 / arb(2 * j).sqrt()
    tail = low
    for k, (rr, mm) in enumerate(bounds, 1):
        r = arb(Q(rr, 100000))
        M = arb(Q(mm, 100))
        # Taylor in the angle, centred at a point ball to avoid interval wrapping.
        Dp, Dq = [
            acb_poly([(2 * n + 1) * v for n, v in enumerate(poly)]) for poly in polys
        ]
        Ap, Aq = [
            sum(
                abs(arb(v)) * (2 * n + 1) ** 2 * r ** (2 * n + 1)
                for n, v in enumerate(poly)
            )
            for poly in polys
        ]

        def leaf(v, h):
            si, co = (arb(Q(2 * v + 1, 4 * h)) * arb.pi()).sin_cos()
            t = r * acb(co, si)
            delta = arb.pi() / (4 * h)

            def value(poly, deriv, acc):
                z = t * poly(t * t)
                dz = acb(0, 1) * t * deriv(t * t)
                rem = acc * delta**2 / 2
                return z + acb(
                    arb(0, abs(dz.real) * delta + rem),
                    arb(0, abs(dz.imag) * delta + rem),
                )

            p = value(P, Dp, Ap)
            q = value(Qp, Dq, Aq)
            return test(
                arb(j),
                M,
                k,
                ct,
                st,
                a * a * p + b * b * q,
                b * (a * p + c * q),
                b * b * p + c * c * q,
            )

        def walk(v, h):
            if leaf(v, h):
                return 1
            require(h < 2**32, (k, v, h))
            return walk(2 * v, 2 * h) + walk(2 * v + 1, 2 * h)

        count = walk(0, 1)
        add = (
            M
            * [ph, 2 * (diff * ph).sqrt(), diff][k - 1]
            / (r**order * (1 - r ** (-4)).sqrt())
        )
        print("  block", k, "arcs", count, "tail", add, flush=True)
        tail += add
    print("  polynomial", low, "total", tail, flush=True)
    return int((10**15 * tail).upper().ceil().unique_fmpz())


if __name__ == "__main__":
    print(channel(*coefficients()))
