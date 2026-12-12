# research/upper-channels/code/beyond-codex-0ee5/certify.py
"""Exact phase update and signed Hermite coefficients of the reflected channel."""

from pathlib import Path
import json
from math import prod
from multiprocessing import get_context
import sys
from flint import fmpq as Q, arb, arb_poly, ctx

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "two-bounds-codex-0ee5"))
import check as prev
from energies import ROOT, g, coefficients, transform

ctx.prec = 160
DATA = json.loads((HERE / "map.json").read_text())
S = 10**15
N, M = 112, 144


def differences(path):
    lines = path.read_text().splitlines()
    assert len(lines) == 7 * N
    out = []
    for block in range(7):
        a = []
        for i in range(N):
            row = list(map(int, lines[block * N + i].split()))
            assert len(row) == M
            partial = 0
            for j, v in enumerate(row):
                partial += v
                a.append(partial + (a[(i - 1) * M + j] if i else 0))
        out.append(a)
    return zip(*out)


def multiply(a, b):
    # Laurent coefficients in increasing order, with implicit offset.
    re = [0] * (len(a) + len(b) - 1)
    im = re.copy()
    for i, (x, y) in enumerate(a):
        if not (x or y):
            continue
        for j, (u, v) in enumerate(b):
            re[i + j] += x * u - y * v
            im[i + j] += x * v + y * u
    return list(zip(re, im))


def phase_cells(path, bits):
    wt = g._parse_wide_tiger_data(
        ROOT / "Grothe/Upper/Rounding/Data/WideTigerData.lean"
    )
    u, v = wt["u1"], wt["u2"]
    assert (wt["n_modes"], wt["m_center"], len(u), len(v)) == (64, 31, N + 1, M + 1)
    assert max(u + v) <= 6 * 256
    assert all(len(a) == M * N for a in wt["cre"] + wt["cim"])
    B = 2**bits
    re = [[] for _ in range(82)]
    im = [[] for _ in range(82)]
    for j, row in enumerate(differences(path)):
        assert abs(row[0]) + 2 * sum(map(abs, row[1:])) <= B
        # U = i B theta, X = exp(i(alpha-beta)).
        U = [(0, 0)] * 7
        U[3] = 0, row[0]
        for k in range(1, 4):
            x, y = row[2 * k - 1 : 2 * k + 1]
            U[3 + k], U[3 - k] = (-y, x), (y, x)
        V = multiply(U, U)
        U[3] = B, row[0]
        V[6] = 2 * B * B + V[6][0], V[6][1]
        z = [(a[j], b[j]) for a, b in zip(wt["cre"], wt["cim"])]
        new = multiply(multiply(U, V), z)
        assert len(new) == 82
        for i, (x, y) in enumerate(new):
            re[i].append(x)
            im[i].append(y)
    assert len(re[0]) == N * M
    print("All phase cells verified", flush=True)
    return u, v, re, im


def reflected(*, path=HERE / "phase.txt", bits=DATA["bits"]):
    u, v, re, im = phase_cells(path, bits)
    # Modes -40,...,41. Each input midpoint has denominator 2^192.
    amax = 41
    g._MP_STATE.update(
        wt_m_center=40,
        wt_n1=N,
        wt_n2=M,
        wt_cre=re,
        wt_cim=im,
        wt_mids1=g._lag_mids_dyad256(u, amax),
        wt_mids2=g._lag_mids_dyad256(v, amax),
        wt_rf=[
            [prod(range(n + 1, n + 1 + a)) for n in range(251)] for a in range(amax + 1)
        ],
        wt_sh_dot=192 + 32 + 3 * bits + 1,
    )
    with get_context("fork").Pool(4) as pool:
        parts = pool.map(g._widetig_mode_worker, range(82))
    ans = [tuple(map(sum, zip(*col))) for col in zip(*parts)]
    assert len(ans) == 251 and sum(max(abs(a), abs(b)) for a, b in ans) < 2**128
    print("Signed Hermite head", ans[:2], flush=True)
    return [(0, [(2 * i + 1, t) for i, t in enumerate(ans)])]


def reflected_tail(r):
    # j=1/4. The maximum over either sign is on the real axis.
    rho = Q(106, 100)
    a, b = Q(r, 1000) * rho, Q(1000 - r, 1000) * rho**3
    assert 0 < b < a and a - b < 1 and a - 9 * b - 4 * a * b >= 0
    return arb(Q(64, 9)) / (arb(rho) ** 503 * (1 - arb(rho) ** (-4)).sqrt())


def certify(rows, tail, mu):
    p, q = DATA["p_ints"], DATA["q_ints"]
    w = DATA["w_ints"]
    assert sum(w) == S and len(w) == 2 + len(DATA["r"]) and min(w) > 0
    assert tail <= 2813105
    entries = [prev.helpers()[0], (rows, p, q, Q(2813105, S))]
    for r in DATA["r"]:
        entries.append((mu, [r * 10**12, (r - 1000) * 10**12], [], reflected_tail(r)))
    f = arb_poly()
    penalty = arb(0)
    for (table, p, q, t), weight in zip(entries, w):
        f += prev.head(table, p, q) * arb(Q(weight, S))
        penalty += arb(t) * Q(weight, S)
    assert all(f[j].is_zero() for j in range(0, 502, 2))
    remainder = sum(abs(f[j]) for j in range(3, 502, 2))
    slope = f[1] - remainder - penalty
    print("linear", f[1], "nonlinear head", remainder)
    print("weighted tails", penalty, "slope", slope, "upper", 1 / slope)
    assert f[1] > arb(Q(712011817219727385, 10**18))
    assert remainder < arb(Q(6237599049, 10**18))
    assert penalty < arb(Q(2533365804, 10**18))
    assert slope > arb(Q(712011808448762532, 10**18))
    assert 1 / slope < arb(Q(1404471089010, 10**12))
    print("PASS  K < 1.404471089010")


if __name__ == "__main__":
    edges, cr = coefficients()
    tail = prev.channel(edges, cr, main=(DATA["p_ints"], DATA["q_ints"]))
    mu = reflected()
    rows = transform(edges, cr)
    prev.check_linear(edges, cr, rows)
    certify(rows, tail, mu)
