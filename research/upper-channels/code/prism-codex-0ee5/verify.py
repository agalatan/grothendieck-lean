# research/upper-channels/code/prism-codex-0ee5/verify.py
"""Bound the transfer denominator with separate covariances on both maps."""

from array import array
from math import comb, factorial
from pathlib import Path
import sys
from flint import fmpz_poly, arb, ctx, fmpq as Q

sys.path.insert(0, str(Path(__file__).resolve().parent))
from basis import bridge, DATA, HERE, N, B

ctx.prec = 160
D = 10**15
ORDER = 2 * N + 1
ERR = Q(2, 10**9)


def read(path, size, signed):
    with open(path, "rb") as f:
        data = array("Q")
        data.fromfile(f, 2 * size)
        assert not f.read(1)
    for i in range(size):
        x = data[2 * i] + (data[2 * i + 1] << 64)
        yield x - (1 << 128) if signed and x >= 1 << 127 else x


def main_head(path, data=DATA):
    p, q = data["p_ints"].copy(), data["q_ints"].copy()
    assert sum(map(abs, p)) <= D and sum(map(abs, q)) <= D and q.pop(0) == 0
    p[0] -= D
    q[0] += D
    # P = t (1+p/D), Q = -t^3 (1-q/D). Use total perturbation order <= h.
    h = 13
    beta = 2 * N * max(Q(sum(map(abs, p)), D), Q(sum(map(abs, q)), 3 * D))
    assert beta < 1 and 4 * beta ** (h + 1) / factorial(h + 1) < Q(1, 10**13)
    counts = [min(2 * k + 2, N - k) for k in range(N)]
    weights = read(path, sum(counts), False)
    choose = [[comb(i, j) for j in range(h + 1)] for i in range(2 * N)]
    moments = [[[0] * N for j in range(h + 1 - i)] for i in range(h + 1)]
    mass = 0
    for k, count in enumerate(counts):
        for v in range(count):
            w = next(weights)
            if k == 0:
                yield Q(w, B * B)
            mass += w
            if not w:
                continue
            n = k + v
            u = 2 * k + 1 - v
            if v % 2:
                w = -w
            for i, t in enumerate(choose[u]):
                if not t:
                    break
                z = t * w
                for row, b in zip(moments[i], choose[v]):
                    if not b:
                        break
                    row[n] += z * b
    assert mass < 2 * B * B
    print(
        "Main head mass",
        arb(Q(mass, B * B)),
        "perturbation budget",
        arb(beta),
        flush=True,
    )
    x, y = fmpz_poly(p), -fmpz_poly(q)
    total = fmpz_poly([])
    for i, rows in enumerate(moments):
        for j, r in enumerate(rows):
            total += ((x**i) * (y**j) * fmpz_poly(r)).truncate(N) * D ** (h - i - j)
    den = B * B * D**h
    for k in range(N):
        yield Q(total[k], den)


def reflected_tail():
    rho = Q(100605, 100000)
    for r in [DATA["first"], *DATA["r"]]:
        a, b = Q(r, 1000) * rho, Q(1000 - r, 1000) * rho**3
        assert 0 < b < a and a - b < 1 and a - 9 * b - 4 * a * b >= 0
    return arb(Q(64, 9)) / (arb(rho) ** ORDER * (1 - arb(rho) ** (-4)).sqrt())


def check_errors():
    assert N <= 1600
    # See the norm calculation in the proof. Upper bounds are in units of 1/B.
    assert 500**2 >= N * 160 and B == 2**58
    a = 500 * 160 + 2 * 160 + 500
    mode = a + 161 * 500 + N
    assert mode < 170000
    rot = 18 * (N + 1) ** 2
    eps = Q(6 * mode + 4 * N + 4 * rot + 4 * N * N, B)
    assert 3 * eps + Q(1, 10**13) < ERR
    eps_r = Q(13 * mode, B)
    assert 3 * eps_r + Q(82 * N * N + 8 * N**3, 2**90) < ERR


def check(energy, signed):
    check_errors()
    w = DATA["w_ints"]
    assert sum(w) == D and min(w) > 0 and len(w) == 2 + len(DATA["r"])
    edges, cr = bridge.coefficients(HERE / "sines.txt")
    tail = Q(
        bridge.channel(
            edges, cr, data=DATA, last=(100353, 225), mixed=(100496, 220), order=ORDER
        ),
        D,
    )
    rt = reflected_tail()
    aux, p, q, at = bridge.helpers()[0]
    prev = bridge.head(aux, p, q)
    total = [prev[2 * i + 1] * w[0] if i <= 250 else arb(0) for i in range(N)]
    bounds = arb(at) * w[0] + arb(tail + ERR) * w[1] + (rt + arb(ERR)) * sum(w[2:])
    print("Main tail", arb(tail), "reflected tail", rt, flush=True)
    main = main_head(energy)
    # Independent first-moment check, with the transform error allowance.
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
    vals = read(signed, N * len(DATA["r"]), True)
    for weight in w[2:]:
        for i in range(N):
            total[i] += arb(Q(next(vals), 2**90)) * weight
    a = total[0] / D
    loss = sum(map(abs, total[1:])) / D
    cost = bounds / D
    slope = a - loss - cost
    assert a > arb(Q(712079240090849692, 10**18))
    assert loss < arb(Q(120926303727, 10**18))
    assert cost < arb(Q(335191126889, 10**18))
    assert slope > arb(Q(712078783973419076, 10**18))
    assert 1 / slope < arb(Q(1404338989599, 10**12))
    print("PASS  K < 1.404338989599", flush=True)
    print("Linear", a, "nonlinear through", ORDER - 2, loss, flush=True)
    print(
        "Tail and transform errors",
        cost,
        "slope",
        slope,
        "upper",
        1 / slope,
        flush=True,
    )


if __name__ == "__main__":
    check(*sys.argv[1:])
