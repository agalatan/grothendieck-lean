# research/upper-channels/code/bridge-codex-0ee5/bridge.py
"""Quartic disk map with sixth-order radial defect. Run with python -IB."""

from pathlib import Path
import json
import sys
from flint import fmpq as Q, arb, arb_poly, ctx

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "beyond-codex-0ee5"))
import certify as phase
from energies import read_cells, transform, D
from check import check_linear, head, helpers, channel, S

ctx.prec = 160
DATA = json.loads((HERE / "map.json").read_text())


def coefficients(path=HERE / "sines.txt"):
    edges, cells = read_cells(path)
    cr = [[0] * len(cells) for _ in range(36)]
    for i, sine in enumerate(cells):
        assert len(sine) == 4 and 10 * sum(map(abs, sine)) <= D
        # U = i D theta. All coefficients are divisible by 5.
        u = [-5 * x for x in reversed(sine)] + [0] + [5 * x for x in sine]
        cr[18][i] = D**4
        power = [1]
        for k, a in enumerate([10, 10, 6, 2], 1):
            v = [0] * (len(power) + 8)
            for j, x in enumerate(power):
                for l, y in enumerate(u):
                    v[j + l] += x * y
            power = v
            for j, x in enumerate(power):
                assert x % 5 == 0
                cr[18 - 4 * k + j][i] += (x // 5) * a * D ** (4 - k)
    return edges, cr


def evaluate(rows, tail, mu):
    w = DATA["w_ints"]
    assert sum(w) == S and len(w) == 4 and min(w) > 0
    assert DATA["r"] == [950, 951]
    entries = [helpers()[0], (rows, DATA["p_ints"], DATA["q_ints"], Q(tail, S))]
    for r in DATA["r"]:
        p = [r * 10**12, (r - 1000) * 10**12]
        entries.append((mu, p, [], phase.reflected_tail(r)))
    f = arb_poly()
    penalty = arb(0)
    for (table, p, q, t), weight in zip(entries, w):
        f += head(table, p, q) * arb(Q(weight, S))
        penalty += arb(t) * Q(weight, S)
    assert all(f[j].is_zero() for j in range(0, 502, 2))
    remainder = sum(abs(f[j]) for j in range(3, 502, 2))
    slope = f[1] - remainder - penalty
    print("linear", f[1], "nonlinear head", remainder)
    print("weighted tails", penalty, "slope", slope, "upper", 1 / slope)
    assert tail <= 14375152
    assert f[1] > arb(Q(712015520806073509, 10**18))
    assert remainder < arb(Q(4741503868, 10**18))
    assert penalty < arb(Q(12808473264, 10**18))
    assert slope > arb(Q(712015503256096377, 10**18))
    assert 1 / slope < arb(Q(1404463800897, 10**12))
    print("PASS  K < 1.404463800897")


if __name__ == "__main__":
    edges, cr = coefficients()
    tail = channel(edges, cr, data=DATA, last=(102305, 230))
    mu = phase.reflected(path=HERE / "phase.txt", bits=DATA["bits"])
    rows = transform(edges, cr, data=DATA)
    check_linear(edges, cr, rows, data=DATA)
    evaluate(rows, tail, mu)
