# research/higher-degree/code/coupled-codex-0ee5/node.py
"""Cubic cost retained at the shifted comparison. codex-0ee5, #1363."""

import displaced as d
from inputs import require, prism
from flint import fmpq as Q, arb as R


def profile(head, left, u):
    # The law change alone is a signed integral. Bound its negative part.
    lines = (d.HERE / "t74.txt").read_text().splitlines()
    require(len(lines) == 33 and head[1] == 385 and len(left) == 11)
    z = u / Q(317, 1000) ** 2
    fee, loss, *a = left
    cost = Q(loss, 10**6)
    for line in lines:
        t = [Q(int(x), 10**11) for x in line.split()]
        require(len(t) == 22 and t[0] > 0)
        v = (1 - z) * t[1] + z * t[10]
        for i in range(3):
            v += ((a[i] + u * a[i + 3]) * t[19 + i] + a[i + 6] * abs(t[19 + i])) / 10**5
        cost += max(0, v) / (1 + t[0] * u)
    require(cost < Q(73, 10))
    print("Scalar profile bound", prism.show(cost), flush=True)


def extras():
    V, D = d.V, d.D
    d.select(V, R, d.need)
    grid = [
        (z.exp() / V.rt2, f, a, b, h, V.rt2 * w)
        for z, f, a, b, h, w in V.visible_grid()
    ]
    bands = (d.HERE / "displaced_bands.txt").read_text().splitlines()
    shifts = (d.HERE / "displaced_shifts.txt").read_text().splitlines()

    def trial(i, n, m, j, k, allowance, bounds):
        head, left, right = [
            list(map(int, row.split())) for row in bands[3 * i : 3 * i + 3]
        ]
        d.verify(head, [left, right])
        lo, hi, scale = head[:3]
        require(lo <= n <= hi and (n - lo) % 5 == 0 and scale == m)
        require(f"{n} 690 {m} {j} {k}" in shifts and left[0] == allowance)
        sig, r = Q(n, 1000), Q(m, 1000)
        fee = Q(allowance, 10**6)
        eps = prism.gates.eps
        if i == 12:
            rho, keep = Q(26, 100), Q(285, 10000)
            profile(head, left, sig**2)
            a, b, c = [Q(x, 10**6) for x in head[4:7]]
            cut = Q(21, 100)
            require(a > cut and (a - cut) * (c - cut) > b * b)
            eps, eta = prism.gates.eps, prism.gates.eta
            n1 = 1 / eps - Q(75, 1000) ** 2 / eta
            n3 = 1 / eps - Q(45, 100) ** 2 - Q(7, 100) ** 2 / eta
            require(keep < (r - Q(1105, 1000)) * min(n1, n3) * eps**2 / r)
            require(keep < rho * Q(96, 100) * cut * eps**2 / r and 0 < rho < 1)
            charge = (fee + rho * Q(73, 10)) / (1 - rho)
        else:
            keep, charge = Q(0), 42 * fee
        u, v, w, cost = d.displacement(m, j, k)
        s = R(sig)
        gap, y = d.row.saddle(D.gaussian(grid, s), s, R(69) / 100, R(r), R(0))
        rest = left[2:]
        for i, (offset, unit, shift) in enumerate(
            zip([-270, 82, 111], [86, 19, 20], [u, v, w], strict=True)
        ):
            z = (10 * y[i] + 10000 * shift - offset) / unit
            require(abs(100000 * z - rest[i] - s * s * rest[i + 3]) < rest[i + 6])
        G, b0, c2, a5 = [Q(x, 10**8) for x in bounds]
        require(V.target - gap / 10**6 + R(r) * cost < R(G))
        require(R(r) * (V.ell + y[0] / 1000 + R(28) / 100 * s * s + u) < R(b0))
        require(R(r) * (V.rt2 * V.beta + y[1] / 1000 - R(14) / 100 * s * s + v) > R(c2))
        require(R(r) * (V.nu + y[2] / 1000 - R(17) / 100 * s * s + w) < R(a5))
        charge *= r * sig**4 / 16
        if n == 385:
            true = R(r) * (V.nu + y[2] / 1000 - R(17) / 100 * s * s + w)
            require(0 < true < R(a5) and 2 * R(eta) * (R(a5) - true) < true**2)
            bb = Q(7, 1000)
            least = min(d.M)
            price = Q(head[3], 10**5) * Q(least.numerator, least.denominator)
            require(price > Q(23, 10))
            require(bb < rho * min(price, Q(305, 100)) * eta**2 / r)
            require(bb < (r - Q(1105, 1000)) * eta / r)
            return (r * sig / eps, G, b0, c2, a5, keep), charge
        G += charge
        return r * sig / eps, G, b0, c2, a5, keep

    return (
        trial(
            3, 300, 1105, -932887, 441894, 2771, (71264300, 71327000, 15688100, 1195900)
        ),
        trial(
            12,
            385,
            1168,
            -1529214,
            724365,
            2165,
            (71247340, 76496940, 16137300, 824690),
        ),
    )
