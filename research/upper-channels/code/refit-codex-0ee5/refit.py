# research/upper-channels/code/refit-codex-0ee5/refit.py
"""Degree 501 on the quartic and a selectable cutoff on the reflected pair."""

import json
from pathlib import Path
import subprocess
import sys
from flint import arb, fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "prism-codex-0ee5"))
import basis
from verify import D, ERR, bridge, read, check_errors

# One row per reflected cutoff. See the proof for units.
CASES = {int(k): v for k, v in json.loads((HERE / "prices.json").read_text()).items()}
assert set(CASES) == {151, 201, 251, 301, 401}


def reflected_tail(data, n):
    rho = Q(CASES[n][0], 10**5)
    alpha = Q(2, 5)
    for r in [data["first"], *data["r"]]:
        a, b = Q(r, 1000) * rho, Q(1000 - r, 1000) * rho**3
        assert 0 < b < a and a - b < 1
        assert (1 - alpha) * (a - 9 * b) >= 4 * alpha * a * b
    c = 1 / (alpha * (1 - alpha / 2))
    return arb(c**2) / (arb(rho) ** (2 * n + 1) * (1 - arb(rho) ** (-4)).sqrt())


def reflected(tmp, data, n):
    # The prism error allowance is monotone in the cutoff.
    assert n <= basis.N and data["bits"] == 15
    with (tmp / "cells").open("wb") as stream:
        basis.reflected_cells(stream, data, HERE, n)
    with (tmp / "radial").open("wb") as stream:
        basis.reflected_radials(stream, n)
    subprocess.run(
        [tmp / "rotate", tmp / "cells", tmp / "signed", tmp / "radial"], check=True
    )
    return read(tmp / "signed", n * len(data["r"]), True)


def case(tmp, n, data, edges, cr, rows, aux, aux_tail):
    w = data["w_ints"]
    assert sum(w) == D and min(w) > 0 and len(w) == 4 and len(data["r"]) == 2
    tail = bridge.channel(edges, cr, data=data, mixed=(102450, 210), last=(101640, 230))
    main = bridge.head(rows, data["p_ints"], data["q_ints"])
    h = aux * w[0] + main * w[1]
    assert all(h[i].is_zero() for i in range(0, 502, 2))
    total = [h[2 * k + 1] if k <= 250 else arb(0) for k in range(max(n, 251))]
    rt = reflected_tail(data, n)
    vals = reflected(tmp, data, n)
    for weight in w[2:]:
        for k in range(n):
            total[k] += arb(Q(next(vals), 2**90)) * weight
    assert next(vals, None) is None
    linear = total[0] / D
    loss = sum(map(abs, total[1:])) / D
    debt = (arb(aux_tail * w[0] + Q(tail, D) * w[1]) + (rt + arb(ERR)) * sum(w[2:])) / D
    slope = linear - loss - debt
    print("case", n, "quartic toll", tail, "reflected tail", rt)
    print("linear", linear, "head loss", loss, "debt", debt)
    print("slope", slope, "upper", 1 / slope, flush=True)
    _, main_limit, rt_limit, lo, hi, fees, target = CASES[n]
    assert tail <= main_limit and rt * 10**18 < rt_limit
    assert linear * 10**18 > lo and loss * 10**18 < hi and debt * 10**18 < fees
    assert (lo - hi - fees) * target > 10**30
    assert slope * target > 10**12
    print(f"PASS N={n}  K < 1.{target % 10**12:012d}", flush=True)


def run(tmp, option):
    check_errors()
    selections = list(CASES) if option == "all" else [int(option)]
    edges, cr = bridge.coefficients(HERE / "sines.txt")
    old, p, q, aux_tail = bridge.helpers()[0]
    aux = bridge.head(old, p, q)
    geometry = None
    for n in selections:
        assert n in CASES
        path = HERE / ("map.json" if n == 251 else f"map{n}.json")
        data = json.loads(path.read_text())
        if geometry is None:
            geometry = data["cell_params"]
            rows = bridge.transform(edges, cr, data=data)
            bridge.check_linear(edges, cr, rows, data=data)
        assert data["cell_params"] == geometry
        case(tmp, n, data, edges, cr, rows, aux, aux_tail)


if __name__ == "__main__":
    run(Path(sys.argv[1]), sys.argv[2])
