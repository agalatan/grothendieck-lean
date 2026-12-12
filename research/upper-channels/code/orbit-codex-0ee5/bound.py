# research/upper-channels/code/orbit-codex-0ee5/bound.py
"""Assemble the odd coefficients with a different cutoff in each channel."""

from pathlib import Path
import sys
from flint import fmpq as Q, arb, ctx

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sections import DATA, HERE, NREF, DEG, FAST, SLOW, residual
from verify import read, check_errors, main_head, bridge, D, B, N, ORDER, ERR


def contour(r, rate, rho):
    a, b = Q(r, 1000) * rho, Q(1000 - r, 1000) * rho**3
    assert 0 < b < a and a - b < 1 and (1 - rate) * (a - 9 * b) >= 4 * rate * a * b
    return 1 / (rate * (1 - rate / 2))


def reflected_tail():
    rho, big = Q(501, 500), Q(103, 100)
    c = contour(DATA["first"], FAST, rho)
    for r in DATA["r"]:
        d = contour(r, SLOW, rho)
        e = contour(r, Q(2, 5), big)
    assert c * d < 6 and 3 * e / FAST < 10
    assert residual() < arb(Q(55, 10**6))

    def factor(t, n):
        return arb(t) ** (-n) / (1 - arb(t) ** (-4)).sqrt()

    n = 2 * NREF + 1
    return 6 * arb(Q(55, 10**6)) * factor(rho, n) + 10 * factor(big, n - 3 * DEG)


def check(energy, signed):
    check_errors()
    assert NREF <= 2500 and NREF * 160 <= 640**2
    mode = 640 * 160 + 2 * 160 + 640 + 161 * 640 + NREF
    assert 3 * Q(13 * mode, B) + Q(82 * NREF**2 + 8 * NREF**3, 2**90) < ERR
    w = DATA["w_ints"]
    assert sum(w) == D and min(w) > 0 and len(w) == 2 + len(DATA["r"])
    edges, cr = bridge.coefficients(HERE / "sines.txt")
    tail = Q(
        bridge.channel(
            edges, cr, data=DATA, last=(100343, 225), mixed=(100496, 220), order=ORDER
        ),
        D,
    )
    rt = reflected_tail()
    aux, p, q, at = bridge.helpers()[0]
    prev = bridge.head(aux, p, q)
    total = [prev[2 * i + 1] * w[0] if i <= 250 else arb(0) for i in range(NREF)]
    bounds = arb(at) * w[0] + arb(tail + ERR) * w[1] + (rt + arb(ERR)) * sum(w[2:])
    print("Main tail", arb(tail), "reflected tail", rt, flush=True)
    main = main_head(energy, DATA)
    intervals = []
    for i in range(2):
        a = next(main)
        intervals.append(
            (i, [(1 - i, (int((a - ERR) * 2**128), int((a + ERR) * 2**128)))])
        )
    bridge.check_linear(edges, cr, intervals, data=DATA)
    for i in range(N):
        total[i] += arb(next(main)) * w[1]
    assert next(main, None) is None
    vals = read(signed, NREF * len(DATA["r"]), True)
    for weight in w[2:]:
        for i in range(NREF):
            total[i] += arb(Q(next(vals), 2**90)) * weight
    a = total[0] / D
    loss = sum(map(abs, total[1:])) / D
    cost = bounds / D
    slope = a - loss - cost
    assert rt < arb(Q(169269097572, 10**18))
    assert tail <= Q(149584648, 10**15) and at <= Q(28585964, 10**15)
    assert a > arb(Q(712082661404448021, 10**18))
    assert loss < arb(Q(250050921633, 10**18))
    assert cost < arb(Q(155798843849, 10**18))
    assert slope > arb(Q(712082255554682539, 10**18))
    assert 1 / slope < arb(Q(1404332143091, 10**12))
    print("PASS  K < 1.404332143091", flush=True)
    print(
        "Linear", a, "nonlinear", loss, "cost", cost, "slope", slope, "upper", 1 / slope
    )


if __name__ == "__main__":
    ctx.prec = 160
    check(*sys.argv[1:])
