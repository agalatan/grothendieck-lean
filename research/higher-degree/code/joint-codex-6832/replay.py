# research/higher-degree/code/joint-codex-6832/replay.py
"""Scalar cap for the fixed 51 percent mixture. Agent-ID: codex-6832, #1351."""

from collections import Counter
import json
from multiprocessing import get_context
from pathlib import Path
import sys
from flint import arb, fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import inputs
from inputs import prism, require

g = prism.gates
stein = g.stein
H, C, E, eps, eta = g.H, g.C, prism.E, g.eps, g.eta
w = Q(51, 100)
e, j = (1 - w) * E + w * eps, w * eta
cap = Q(712919842, 10**9)
lower = Q(1402682238713, 10**12)
orbit = HERE.parent / "orbit-codex-0ee5"


def prices():
    records = []
    for path in (g.HERE, orbit, HERE, stein.HERE):
        for rec in json.loads((path / "tests.json").read_text()):
            if path != stein.HERE or rec["row"] == 3:
                records.append(rec)
    return {i: dict(terms) for i, terms in g.trials(records).items()}


def rectangle(item, costs, nodes, tt, uu):
    mode, i, s, h, z, l, *choice = item
    require(all(type(x) is int for x in item[1:]))
    require(1 <= i <= 3 and 1 <= h <= 3 and 0 <= l <= 20 and min(s, z) >= 0)
    s, z, l = Q(s, 1000), Q(z, 1000), Q(l, 20)
    P = l * costs[i][s] + (1 - l) * costs[h][z]
    M = [l * x + (1 - l) * y for x, y in zip(g.gate(i, s), g.gate(h, z), strict=True)]
    require(len(M) == 11)
    # A and o price the identity row and the additional estimate respectively.
    o = Q(0)
    residual = j
    if mode == "ellipse":
        o = (j - C * e / H) / (inputs.KAPPA - C * eps / H)
        residual -= o * inputs.KAPPA
        A = (e - o * eps) / H
        require(A * C == residual)
    else:
        if mode == "node":
            o = (w - Q(35, 100)) / (1 - Q(35, 100))
            residual -= o * eta
        else:
            require(mode == "row")
        A = (e - o * eps - residual) / (H - C)
    delta = residual - A * C
    require(0 < A <= 1 and 0 <= o <= w and delta >= 0 and e - o * eps == A * H + delta)
    h0, h2 = prism.cover.h0, prism.cover.h2
    constant = Q(0)
    if mode == "node":
        require(
            A <= 1 - o and len(choice) == 2 and choice[0] >= 0 and choice[1] in (0, 1)
        )
        v0, G, b0, c2, a5 = nodes[choice[1]]
        tau = Q(choice[0], 1000)
        t0 = Q(69, 100)
        require(0 < o <= w and h0 < 0 < h2 and max(tt) <= t0)
        # Keep the linear and constant terms of the two quintic squares.
        for pos, k in [(9, -65846), (10, -37758)]:
            beta = Q(k, 10**6)
            M[pos] -= o * eps * v0 * beta / A
            constant -= o * (eps * v0 * beta) ** 2 / eta
    else:
        require(not choice)
    L, B, K, v, offset = g.schur(M, (j + delta) / A)
    require(K >= 0 and 0 < j < 1)

    def bound(t, u):
        val = (
            j
            + (1 - j) * t * t
            - 2 * A * L * t
            + A * (P + offset + K * u * u - 2 * v * u)
        )
        b = A * B
        q = e + j
        if mode == "ellipse":
            val += o * (inputs.ELLIPSE - inputs.BETA * t)
            b += o * inputs.CUBIC / 2
        if mode == "node":
            p = 1 / eps
            # Coefficient of D5. Its sign lets us substitute a lower bound for W.
            a = 2 * o * (h0 * (t0 - t) - p * tau * h2)
            require(a <= 0)
            val += constant + a * (eta * (Q(3, 4) * t - inputs.ABS) - a5)
            val += o * (
                G
                - t0 * t0
                + 2 * b0 * (t0 - t)
                + eps * (u - v0) ** 2
                + p * (tau * tau - 2 * tau * c2)
                - eta * (1 - t * t)
            )
            b += a * eta / 8
            lo, hi = prism.cover.rt
            require(0 < lo and lo**2 < 2 < hi**2)
            # -2 b z - sqrt(2) o tau z after linearizing the square.
            b = max(abs(b + o * tau * root / 2) for root in (lo, hi))
            q -= o * (eps + eta)
        require(q > 0)
        return val + 2 * b * b / q

    return max(bound(t, u) for t in tt for u in uu)


def low():
    require(arb.pi() / 4 < arb(g.PI4) and arb.pi().sqrt() / 2 < arb(stein.MU))
    start, stop, umax = Q(3, 10), Q(69, 100), Q(84, 100)
    require(
        j + (1 - j) * start**2 + (e - j) * g.PI4 < cap and start**2 + umax**2 > g.PI4
    )
    require(stop == g.end)
    inputs.visible()
    nodes = inputs.displaced()
    costs = prices()
    plan = iter(json.loads((HERE / "plan.json").read_text()))
    stats = []

    def visit(a, b, c, d):
        entry = next(plan)
        if entry == "outside":
            require(a * a + c * c > g.PI4)
        elif entry == "t":
            visit(a, (a + b) / 2, c, d)
            visit((a + b) / 2, b, c, d)
        elif entry == "u":
            visit(a, b, c, (c + d) / 2)
            visit(a, b, (c + d) / 2, d)
        else:
            require(isinstance(entry, list))
            val = rectangle(entry, costs, nodes, (a, b), (c, d))
            require(val < cap, (entry, a, b, c, d, prism.show(val)))
            stats.append((val, entry[0]))

    visit(start, stop, Q(0), umax)
    sentinel = object()
    require(next(plan, sentinel) is sentinel)
    print(
        "Rectangles",
        Counter(tag for _, tag in stats),
        "maximum",
        prism.show(max(stats)[0]),
        flush=True,
    )
    inputs.elliptic()


def middle():
    # The same frozen nodes and cubic cover as Prism, with a tighter cubic test.
    cover, old = prism.cover, prism.old
    pure = Q(713098, 10**6)
    require(prism.five == Q(1000, 1403) - Q(1, 10**5))
    require(prism.mixed == Q(71301, 10**5) and prism.switch == Q(3, 4))
    share = (4 * w - 1) / 3
    require(0 < share < 1 and (1 - share) / 4 + share == w)
    require((1 - share) * prism.mixed + share * prism.five < cap)
    require((1 - w) * pure + w * prism.five < cap)
    data = [
        tuple(map(int, s.split()))
        for s in (cover.HERE / "supports.txt").read_text().splitlines()
    ]
    with get_context("fork").Pool(4) as pool:
        trials = pool.map(prism.visible.verify, data)
    cover.middle(
        trials,
        cover.frozen(),
        [],
        left=g.end,
        right=prism.switch,
        limit=prism.mixed,
        cubic=E,
        weight=Q(1, 4),
    )
    log = []
    old.middle(E, Q(0), pure, prism.switch, Q(81, 100), log)
    for i in range(len(old.supports.DATA)):
        if any(
            isinstance(z, tuple) and z[5:11] == old.supports.profile(i) for z in log
        ):
            old.supports.check(i)


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions in inherited checks")
    require(E == Q(7564, 10000) and eps == Q(4, 5) and eta == Q(341, 2500))
    require((e, j) == (Q(778636, 10**6), Q(69564, 10**6)))
    low()
    middle()
    prism.peaks.run(
        path=orbit / "peaks.txt",
        rate=E,
        weight=w,
        cap_limit=cap,
        start=835000,
        last=238,
        refine=True,
    )
    require(0 < cap and lower < 1 / cap)
    print("PASS  K >", prism.show(lower), "reciprocal", prism.show(1 / cap), flush=True)


if __name__ == "__main__":
    main()
