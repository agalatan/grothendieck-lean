# research/higher-degree/code/coupled-codex-0ee5/verify.py
"""Angularly weighted cubics and a retained displacement cost. codex-0ee5, #1363."""

from functools import lru_cache
import json
from pathlib import Path
import re
import sys

from flint import fmpq as Q, arb as R, arb_mat as Matrix, ctx

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "overlap-p14-codex-4db8"))
from radial_game import old as shared, moments, blocks, positive, diagonal, up
from inputs import prism, require

sys.path.insert(0, str(HERE.parent / "law-codex-6832"))
sys.path.insert(0, str(HERE))
import curvature
import projection
import node

g, joint = shared.g, shared.joint
H, C, E, eps, eta = g.H, g.C, prism.E, g.eps, g.eta
w = Q(3, 5)
e, j = (1 - w) * E + w * eps, w * eta
cap = Q(7128826, 10**7)
lower = Q(1402755516827, 10**12)
bands = (0, 200, 300, 400, 500, 600, 6500)


def groups(folder):
    # A test gives a majorant for *every* law. Its training cell only chooses a mesh.
    stein = g.stein
    for path in (g.HERE, joint.orbit, joint.HERE, stein.HERE):
        for rec in json.loads((path / "tests.json").read_text()):
            i = rec["row"]
            if path == stein.HERE and i != 3:
                continue
            yield i, rec["sigma"], stein.source, rec["tests"]
    for i in [2, 3]:
        data = json.loads((folder / f"fibre-{i}.json").read_text())
        for s, trial in data["data"].items():
            parts = [
                dict(knots=data["knots"], cell=[0, bands[-1]], poly=p, values=v)
                for p, v in trial
            ]
            yield i, int(s), curvature.source, parts


def prices(folder):
    stein = g.stein
    require(stein.PAD == Q(1, 10**11) and stein.SCALE == 10**14)
    require(bands[0] == 0 and bands[-1] ** 2 > 42 * 10**6)
    require(all(a < b for a, b in zip(bands, bands[1:])))
    mesh = {
        0,
        80,
        140,
        180,
        220,
        260,
        320,
        400,
        460,
        620,
        850,
        1200,
        1900,
        3000,
        5000,
        *bands,
    }
    out = [
        {(i, 0): stein.source(i)[6][0] + stein.PAD for i in (1, 2, 3)}
        for _ in bands[1:]
    ]
    majorants = {}
    for i, n, source, parts in groups(folder):
        require(i in (1, 2, 3) and type(n) is int and n > 0)
        polys = majorants.setdefault((i, n), [])
        for part in parts:
            stein.validate(i, Q(n, 1000), part, row_source=source)
            mesh.update(part["cell"])
            a0, a1, a2, a4, a6, d = (Q(k, stein.SCALE) for k in part["poly"])
            require(a1 >= 0 and a6 >= 0 and d > 0)
            polys.append(
                (
                    a0 + stein.MU * a1 + a2 + 2 * a4 + 6 * a6,
                    a4 + 9 * a6 + d / 3,
                    Q(4045313, 100000) * a6,
                )
            )
    # Each polynomial is convex in chi=x^2. The same test must pay both endpoints.
    for table, lo, hi in zip(out, bands[:-1], bands[1:], strict=True):
        points = sorted(Q(x, 1000) for x in mesh if lo <= x <= hi)
        for key, polys in majorants.items():

            def segment(x, y):
                return min(
                    a + max(x * x * (b + c * x), y * y * (b + c * y))
                    for a, b, c in polys
                )

            table[key] = (
                max(segment(x, y) for x, y in zip(points, points[1:])) + stein.PAD
            )
    return out


@lru_cache(None)
def odd(i):
    # Recover the 2-by-2 gate too, including row one.
    raw = (
        (g.stein.G / "RowGateData.lean")
        .read_text()
        .split("def rowGates")[1]
        .splitlines()[i]
    )
    coefficients = [
        Q(int(x), int(y)) for x, y in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", raw)
    ]
    require(len(coefficients) == 6 and coefficients[:3] == g.stein.row(i)[0][:3])
    return coefficients[3:]


def insert(mat, form, perm):
    for i, row in enumerate(perm):
        for j, col in enumerate(perm):
            mat[row, col] += form[i, j]


def trial(item, table, nodes):
    ref, rows, params, *tags = item
    require(len(tags) <= 1)
    mode = tags[0] if tags else None
    require(type(ref) is int and all(type(x) is int for x in params))
    lam, tc = Q(ref, 10**6), g.end
    require(0 < lam <= tc)
    scale = 10**8
    index = params[0]
    cp, N, tau, L, B, *curve = [Q(x, scale) for x in params[1:]]
    require(0 <= index < len(nodes) and min(cp, N, tau) >= 0 and N < w)
    v0, G, b0, c2, a5, aa = nodes[index]
    bb = Q(7, 1000) if index == 3 else Q(0)
    h0, h2 = prism.cover.h0, prism.cover.h2
    require(h0 < 0 < h2)
    slope = -eps * h0 / h2
    valid = lam - tau / slope if N else Q(0)
    D0 = 2 * N * eta * (h0 * (tc - lam) - tau * h2 / eps)
    require(D0 <= 0)
    D = D0 + 2 * N * bb * a5 / eta

    A = cost = Q(0)
    coeff = [Q(0)] * 14
    for i, n, num in rows:
        require(
            all(type(v) is int for v in (i, n, num))
            and 1 <= i <= 3
            and min(n, num) >= 0
        )
        alpha = Q(num, scale)
        A += alpha
        cost += alpha * table[i, n]
        data = (*g.gate(i, Q(n, 1000)), *odd(i))
        coeff = [x + alpha * y for x, y in zip(coeff, data, strict=True)]
    ell, beta, a, b, c, d, f, k, y0, y1, y2, o, q, l = coeff
    M = Matrix([[a, b, c], [b, d, f], [c, f, k]])
    O = Matrix([[o, q], [q, l]])
    e0, jk = e - N * eps, j - N * eta
    jh = jk - N * bb
    m, p, h = jh - A * C, 1 - N - A, e0 - N * aa - A * H
    require(min(e0, jk, jh) > 0 and min(m, p) >= 0)
    price, rx, ry = moments(curve, m, L, B, D)
    rem, imag, real, hol, pure, mix = blocks(rx, ry)
    ci, cr, cd, cl, cv, fee = projection.weights(lam, mode)
    require(min(ci, cr, cd, cl, cv, fee) >= 0)
    root = R(2).sqrt()
    # Keep both odd gate surpluses in kside. The visible coordinates are reversed.
    positive(imag + diagonal(cp * ci - h - A * H, jk) + O)
    positive(real + diagonal(cp * cr - h - A * H, jk) + O)
    positive(hol + diagonal(cp * cd - h, jk, jk))
    insert(pure, O, [1, 0])
    positive(pure + diagonal(cp * cv - h - A * H, p + A, jk))
    if cv:
        # Only the imaginary visible block has the extra projection.
        pure_real = blocks(rx, rx)[4]
        insert(pure_real, O, [1, 0])
        positive(pure_real + diagonal(-h - A * H, p + A, jk))
    insert(mix, M, [2, 0, 1])
    v = Matrix([[1], [-root], [0], [0], [0]])
    mix += v * v.transpose() * R(cp * cl)
    positive(mix + diagonal(-e0 + N * aa, -e0 + N * aa, 1 - N, jk, jk))

    # The retained cubic cost excludes the remote cubic, and jk+N*eta=j.
    remote = rem + M + diagonal(cp - e0 + A * H, j, j)
    xx = Matrix([[remote[r, s] for s in [1, 2]] for r in [1, 2]])
    positive(xx)
    inverse = xx.inv()
    d1, d2 = [eps * v0 * Q(x, 10**6) for x in (65846, 37758)]
    base = R(jh + cost + cp * (lam**2 + 2 * fee * lam) - D0 * a5 / eta)
    base += R(cp) * R.pi() / 4 + price
    base += R(N * (G - tc**2 + 2 * b0 * tc - (d1**2 + d2**2) / eta))

    def tpart(t):
        theta = tau + slope * (t - lam)
        require(2 * N * eta * (h0 * (tc - t) - theta * h2 / eps) == D0)
        linear = 2 * ell + 2 * cp * lam + L + 2 * N * b0
        z = R(2 * beta + B) + root * R(N * theta)
        return R(
            (1 - jh) * t * t - linear * t + N * theta * (theta - 2 * c2) / eps
        ) + z**2 / R(2 * (e0 + jh))

    def upart(u):
        v = Matrix(
            [
                [R(y1 + N * d1) + remote[1, 0] * R(u)],
                [R(y2 + N * d2) + remote[2, 0] * R(u)],
            ]
        )
        return (
            R(A * H * u**2 - 2 * y0 * u + N * eps * (u - v0) ** 2)
            - remote[0, 0] * R(u**2)
            + (v.transpose() * inverse * v)[0, 0]
        )

    poly = [valid, up(base + tpart(Q(0)) + upart(Q(0)))]
    for fn in (tpart, upart):
        lo, mid, hi = map(fn, (Q(-1), Q(0), Q(1)))
        poly.extend([up((hi - lo) / 2), up((hi + lo) / 2 - mid)])
    return poly


def single_rows(table):
    a = (e - j) / (H - C)
    delta = j - a * C
    require(0 < a < 1 and delta > 0)
    for (i, n), price in table.items():
        ell, beta, k, v, r = g.schur(g.gate(i, Q(n, 1000)), (j + delta) / a)
        yield (
            Q(0),
            j + 2 * (a * beta) ** 2 / (e + j) + a * (price + r),
            -2 * a * ell,
            1 - j,
            -2 * a * v,
            a * k,
        )


def maximum(x, y, b, c):
    if c < 0 and x < -b / (2 * c) < y:
        return -b * b / (4 * c)
    return max(x * (b + c * x), y * (b + c * y))


def cover(forms):
    pending = [(Q(44, 100), g.end, Q(0), Q(4, 5), 0)]
    accepted = []
    while pending:
        a, b, c, d, depth = pending.pop()
        if a * a + c * c > g.PI4:
            continue
        price = min(
            z + maximum(a, b, f, h) + maximum(c, d, k, l)
            for valid, z, f, h, k, l in forms
            if valid <= a
        )
        if price < cap:
            accepted.append(price)
            continue
        require(
            depth < 50,
            ("uncovered", prism.show(a), prism.show(c), prism.show(price)),
        )
        if b - a > d - c:
            mid = (a + b) / 2
            pending.extend([(a, mid, c, d, depth + 1), (mid, b, c, d, depth + 1)])
        else:
            mid = (c + d) / 2
            pending.extend([(a, b, c, mid, depth + 1), (a, b, mid, d, depth + 1)])
    return len(accepted), max(accepted)


def nodes_by_band():
    small, (large, rate) = node.extras()
    nodes = [(*rec, Q(0)) for rec in shared.displaced()] + [small]
    require(len(nodes) == 3)
    for high in bands[1:]:
        active = nodes.copy()
        if high <= 600:
            v, G, *rest = large
            active.append((v, G + rate * Q(high, 1000) ** 2, *rest))
        yield active


def low(folder):
    r, t = Q(431, 500), Q(44, 100)
    require(0 < e - j and 1 - j > (e - j) * r * r)
    require(j + (1 - j) * t * t + (e - j) * (g.PI4 - r * r * t * t) < cap)
    require(R.pi() / 4 < R(g.PI4) and g.PI4 < t * t + Q(4, 5) ** 2)
    require(R.pi().sqrt() / 2 < R(g.stein.MU))
    projection.check()
    plans = json.loads((folder / "radial.json").read_text())
    for i, (items, table, active) in enumerate(
        zip(plans, prices(folder), nodes_by_band(), strict=True)
    ):
        with ctx.workprec(160):
            forms = [trial(item, table, active) for item in items]
        count, value = cover(forms + list(single_rows(table)))
        print(
            "Band",
            i,
            "radial",
            len(forms),
            "rectangles",
            count,
            "max",
            prism.show(value),
            flush=True,
        )


def middle(mixed_limit=Q(713, 1000)):
    require(prism.five == Q(1000, 1403) - Q(1, 100000) and prism.switch == Q(3, 4))
    # Replay the Prism algorithm with tighter stopping values on both intervals.
    old = prism.mixed, prism.pure
    try:
        prism.mixed, prism.pure = mixed_limit, Q(713072, 10**6)
        prism.middle(weight=w, cap=cap)
    finally:
        prism.mixed, prism.pure = old


def replay(folder, *, mixed_limit=Q(713, 1000), peak_test=None):
    if not __debug__:
        raise RuntimeError("Enable assertions in inherited checks")
    require(
        (H, C, E, eps, eta, g.end)
        == (Q(25, 31), Q(94, 1953), Q(7564, 10000), Q(4, 5), Q(341, 2500), Q(69, 100))
    )
    require(0 < cap and 0 < lower < 1 / cap)
    low(folder)
    middle(mixed_limit)
    peak = shared.peakhull.run(joint.orbit / "peaks.txt", w, cap, joint=peak_test)
    require(peak < cap)
    print("PASS  K >", prism.show(lower), "reciprocal", prism.show(1 / cap), flush=True)


def main():
    require((e, j) == (Q(78256, 100000), Q(8184, 100000)))
    if len(sys.argv) != 2:
        raise SystemExit("Pass the local directory produced by generate.py")
    replay(Path(sys.argv[1]))


if __name__ == "__main__":
    main()
