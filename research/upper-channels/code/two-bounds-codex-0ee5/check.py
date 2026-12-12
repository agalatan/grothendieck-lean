# research/upper-channels/code/two-bounds-codex-0ee5/check.py
"""Bound the inverse transfer slope. Run with python -IB on a POSIX host."""

from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from flint import fmpq as Q, arb, arb_poly, ctx
from energies import g, ROOT, DATA, coefficients, transform
from contours import channel

SRC = ROOT / "Grothe/Upper/Bivariate"
S = 10**15
ctx.prec = 160


def helpers():
    text = (SRC / "Parameters.lean").read_text()
    assert f"def d15Q : ℚ := {S}" in text

    def poly(name):
        lit = text.split(f"def new{name} : List ℚ := [")[1].split("]")[0]
        return [
            int(v.strip().replace(" / d15Q", "")) for v in lit.split(",") if v.strip()
        ]

    for key, n, d in [
        ("ct", 13736459, 14388541),
        ("st", 4282500, 14388541),
        ("se", 15924976, 17494985),
        ("ce", 7243593, 17494985),
    ]:
        assert f"def {key}CayleyQ : ℚ := {n} / {d}" in text
    tails = []
    for i in [0, 2, 3]:
        cap = text.split("def newTailCap")[1].split(f"⟨{i}, _⟩ => ")[1].splitlines()[0]
        tails.append(Q(*map(int, cap.split(" / "))))
    assert tails == [Q(n, S) for n in [12698035565, 2, 2]]
    raw = (SRC / "CayleySmoothedTable.lean").read_text()
    old = []
    for part in raw.split("private def cayleyTCellRow_")[1:]:
        index, rest = part.split(" : RowI :=", 1)
        v = int(index)
        assert v == len(old) and rest.lstrip().startswith(f"({v},")
        old.append(
            (
                v,
                [
                    (int(d), (int(lo), int(hi)))
                    for d, lo, hi in re.findall(
                        r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", rest
                    )
                ],
            )
        )
    text_w = (
        (SRC / "WideTigerOverlap.lean")
        .read_text()
        .split("def wideTigMuList : List Ival :=")[1]
        .split("] : List (List Ival)")[0]
    )
    ti = [
        (
            0,
            [
                (2 * i + 1, (int(lo), int(hi)))
                for i, (lo, hi) in enumerate(
                    re.findall(r"⟨(-?\d+),\s*(-?\d+)⟩", text_w)
                )
            ],
        )
    ]
    assert len(old) == 168
    edges, cr, _ = g._parse_cayley_tcell_data(
        ROOT / "Grothe/Upper/Rounding/Data/CayleyTCellData.lean"
    )
    assert channel(edges, cr, (poly("P0"), poly("Q0"))) <= 28585964
    return [
        (old, poly("P0"), poly("Q0"), Q(28585964, S)),
        (ti, poly("P2"), [], tails[1]),
        (ti, poly("P3"), [], tails[2]),
    ]


def power_table(x, n):
    assert sum(map(abs, x)) <= S
    f = arb_poly([a for t in x for a in (0, Q(t, S))])
    powers = [arb_poly([1])]
    for _ in range(n):
        powers.append((powers[-1] * f).truncate(502))
    return powers


def head(rows, p, q):
    assert not q or q[0] == 0
    assert len(rows) == (168 if q else 1)
    X, Y = power_table(p, 501), power_table(q, len(rows) - 1)
    f = arb_poly()
    for i, (v, row) in enumerate(rows):
        assert v == i and [u for u, _ in row] == list(range(1 - v % 2, 502 - 3 * v, 2))
        a = arb_poly()
        for u, (lo, hi) in row:
            assert lo <= hi
            a += X[u] * arb(Q(lo + hi, 2**129), Q(hi - lo, 2**129))
        f += (a * Y[v]).truncate(502)
    return f


def check_linear(edges, cr, rows, *, data=DATA):
    """Check both first moments directly against the two degree-one energy entries."""
    r = [arb(Q(a, 256)) for a in edges]
    mass = [(-x * x).exp() for x in r]
    radial = [arb.pi().sqrt() * x.erf() / 2 - x * y for x, y in zip(r, mass)]
    p = [a - b for a, b in zip(mass, mass[1:])]
    m = [b - a for a, b in zip(radial, radial[1:])]
    x = (
        sum(
            m[i] * sum(p[j] * cr[18][160 * i + j] for j in range(160))
            for i in range(160)
        )
        / 2**88
    )
    y = (
        sum(
            p[i] * sum(m[j] * cr[17][160 * i + j] for j in range(160))
            for i in range(160)
        )
        / 2**88
    )
    a, b, h, d, _, g = data["cell_params"]
    for i, val in enumerate([(a * x - b * d * y / g) / h, (b * x + a * d * y / g) / h]):
        lo, hi = rows[i][1][0][1]
        assert arb(Q(lo, 2**128)) <= val * val and val * val <= arb(Q(hi, 2**128))
    print("Both degree-one energies verified by direct integration", flush=True)


def check(rows, tail):
    assert tail <= 2813077
    a, b, c = helpers()
    entries = [a, (rows, DATA["p_ints"], DATA["q_ints"], Q(2813077, S)), b, c]
    w = DATA["w_ints"]
    assert len(w) == 4 and min(w) > 0 and sum(w) == S
    f = arb_poly()
    penalty = Q(0)
    for (table, p, q, t), weight in zip(entries, w):
        f += head(table, p, q) * arb(Q(weight, S))
        penalty += t * Q(weight, S)
    assert all(f[j].is_zero() for j in range(0, 502, 2))
    remainder = sum(abs(f[j]) for j in range(3, 502, 2))
    slope = f[1] - remainder - arb(penalty)
    print("linear", f[1], "nonlinear head", remainder)
    print("weighted tails", penalty, "slope", slope, "upper", 1 / slope)
    assert f[1] > arb(Q(712010747720714267, 10**18))
    assert remainder < arb(Q(194603002076, 10**18))
    assert penalty == Q(634352451558811537561, 250000000000000000000000000000)
    assert slope > arb(Q(71201055058030238, 10**17))
    assert Q(10**17, 71201055058030238) < Q(1404473570210, 10**12)
    print("PASS  K < 1.404473570210")


if __name__ == "__main__":
    edges, cr = coefficients()
    tail = channel(edges, cr)
    rows = transform(edges, cr)
    check_linear(edges, cr, rows)
    check(rows, tail)
