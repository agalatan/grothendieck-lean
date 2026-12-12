# research/higher-degree/code/shared-codex-6832/replay.py
"""Scalar cap from a weighted-chaos deficit and conditional prices. codex-6832, #1357."""

from collections import Counter
import importlib.util
import json
from multiprocessing import get_context
from pathlib import Path
import sys
from flint import arb as R, fmpq as Q

HERE = Path(__file__).resolve().parent
joint_dir = HERE.parent / "joint-codex-6832"
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(joint_dir))
spec = importlib.util.spec_from_file_location("joint", joint_dir / "replay.py")
joint = importlib.util.module_from_spec(spec)
spec.loader.exec_module(joint)
from inputs import prism, require, KAPPA, ELLIPSE, BETA, CUBIC, displaced, elliptic
import defect, peakhull

g = prism.gates
H, C, E, eps, eta = g.H, g.C, prism.E, g.eps, g.eta
w = Q(5164, 10000)
e, j = (1 - w) * E + w * eps, w * eta
cap = Q(7129158, 10**7)
lower = Q(1402690191464, 10**12)
WPRICE = Q(945, 1000)
GAIN = Q(1236, 10**6)


def visible():
    # Integrate the square on each T interval, then use Cauchy-Schwarz.
    a = 1 / R(12).sqrt()
    D = [1 + R(24) / 100 - 6 * a, -R(12) / 100 + 6 * a, -a]
    q = [R(0) for _ in range(6)]
    for i, r in enumerate(D):
        for k, s in enumerate(D):
            q[i + k + 1] += r * s
    q[0] += R(8) ** 2 / 10000
    q[1] += R(2 * 8 * 27) / 10000
    q[2] += R(27 * 27 + 12 * 12 // 2) / 10000

    def moments(x):
        m = [(-x).exp()]
        for i in range(1, 6):
            m.append(i * m[-1] + x**i * m[0])
        return m

    old = moments(R(0))
    total = R(0)
    for k in range(1, 2402):
        new = moments(R(k) / 100) if k <= 2400 else [R(0)] * 6
        vals = [x - y for x, y in zip(old, new, strict=True)]
        square = sum(x * y for x, y in zip(vals, q, strict=True))
        require(vals[0] > 0 and square > 0)
        total += (vals[0] * square).sqrt()
        old = new
    require(total < R(WPRICE))
    print("Visible and remote price", total, flush=True)


def rectangle(item, costs, nodes, tt, uu, *, w=w, gain=GAIN):
    e, j = (1 - w) * E + w * eps, w * eta
    mode, i, s, h, z, l, *choice = item
    require(all(type(x) is int for x in item[1:]))
    require(1 <= i <= 3 and 1 <= h <= 3 and 0 <= l <= 20 and min(s, z) >= 0)
    s, z, l = Q(s, 1000), Q(z, 1000), Q(l, 20)
    P = l * costs[i][s] + (1 - l) * costs[h][z]
    M = [l * x + (1 - l) * y for x, y in zip(g.gate(i, s), g.gate(h, z), strict=True)]
    require(len(M) == 11)
    o = Q(0)
    residual = j
    if mode == "ellipse":
        o = (j - C * e / H) / (KAPPA - C * eps / H)
        residual -= o * KAPPA
        A = (e - o * eps) / H
        require(A * C == residual)
    else:
        if mode == "node":
            require(
                len(choice) == 3
                and 0 <= choice[0] < 1000
                and 0 <= choice[2] < len(nodes)
            )
            lam = Q(choice[0], 1000)
            o = (w - lam) / (1 - lam)
            residual -= o * eta
        else:
            require(mode == "row")
        A = (e - o * eps - residual) / (H - C)
    delta = residual - A * C
    require(0 < A <= 1 and 0 <= o <= w and delta >= 0 and e - o * eps == A * H + delta)
    h0, h2 = prism.cover.h0, prism.cover.h2
    constant = Q(0)
    if mode == "node":
        require(A <= 1 - o and o > 0 and h0 < 0 < h2)
        v0, G, b0, c2, a5 = nodes[choice[2]]
        t0 = Q(69, 100)
        t1 = Q(605, 1000)
        p = 1 / eps
        tau1 = Q(choice[1], 1000)
        a = 2 * o * (h0 * (t0 - t1) - p * tau1 * h2)
        require(a <= 0 and max(tt) <= t0)
        # Affine square test makes the coefficient of W constant.
        for pos, k, d in [(9, -65846, 27), (10, -37758, -12)]:
            beta = Q(k, 10**6)
            M[pos] -= (o * eps * v0 * beta + a * eta * Q(d, 200)) / A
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
            val += o * (ELLIPSE - gain - BETA * t)
            b += o * CUBIC / 2
        if mode == "node":
            tau = tau1 + h0 * (t1 - t) / (p * h2)
            require(tau >= 0 and 2 * o * (h0 * (t0 - t) - p * tau * h2) == a)
            val += constant + a * (eta * (t + Q(35, 100) * u - WPRICE) - a5)
            val += o * (
                G
                - t0 * t0
                + 2 * b0 * (t0 - t)
                + eps * (u - v0) ** 2
                + p * (tau * tau - 2 * tau * c2)
                - eta * (1 - t * t)
            )
            b += a * eta * Q(6, 100)
            lo, hi = prism.cover.rt
            require(0 < lo and lo**2 < 2 < hi**2)
            b = max(abs(b + o * tau * root / 2) for root in (lo, hi))
            q -= o * (eps + eta)
        require(q > 0)
        return val + 2 * b * b / q

    return max(bound(t, u) for t in tt for u in uu)


def low(
    *,
    w=w,
    cap=cap,
    plan_path=HERE / "plan.json",
    row_prices=joint.prices,
    node_prices=displaced,
    both_coefficients=False
):
    require(0 < w < 1)
    e, j = (1 - w) * E + w * eps, w * eta
    require(R.pi() / 4 < R(g.PI4) and R.pi().sqrt() / 2 < R(g.stein.MU))
    start, stop, umax = Q(3, 10), Q(69, 100), Q(84, 100)
    require(
        j + (1 - j) * start**2 + (e - j) * g.PI4 < cap and start**2 + umax**2 > g.PI4
    )
    require(stop == g.end)
    visible()
    gain = Q(defect.correction(both_coefficients=both_coefficients), 10**6)
    nodes = node_prices()
    costs = row_prices()
    plan = iter(json.loads(plan_path.read_text()))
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
            val = rectangle(entry, costs, nodes, (a, b), (c, d), w=w, gain=gain)
            require(val < cap, (entry, a, b, c, d, prism.show(val)))
            stats.append((val, entry[0]))

    visit(start, stop, Q(0), umax)
    sentinel = object()
    require(next(plan, sentinel) is sentinel)
    print(
        "Small rectangles",
        Counter(tag for _, tag in stats),
        "maximum",
        prism.show(max(stats)[0]),
        flush=True,
    )
    require(gain == (Q(1307, 10**6) if both_coefficients else GAIN))
    elliptic()
    return max(stats)[0]


def middle(*, w=w, cap=cap):
    cover, old = prism.cover, prism.old
    pure, mixed = Q(713090, 10**6), Q(713004, 10**6)
    require(prism.five == Q(1000, 1403) - Q(1, 10**5) and prism.switch == Q(3, 4))
    share = (4 * w - 1) / 3
    require(0 < share < 1 and (1 - share) / 4 + share == w)
    require((1 - share) * mixed + share * prism.five < cap)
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
        limit=mixed,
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
    require((e, j) == (Q(4868219, 6250000), Q(440231, 6250000)))
    low()
    middle()
    peakhull.run(joint.orbit / "peaks.txt", w, cap)
    require(0 < cap and lower < 1 / cap)
    print("PASS  K >", prism.show(lower), "reciprocal", prism.show(1 / cap), flush=True)


if __name__ == "__main__":
    main()
