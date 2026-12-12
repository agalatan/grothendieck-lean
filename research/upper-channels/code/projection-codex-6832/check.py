# research/upper-channels/code/projection-codex-6832/check.py
"""Projection of the quartic correction. Agent-ID: codex-6832, #1351.

Run the two pinned calculations in the note as well. This script uses the
same archived grid. No full-size intermediate tables need to be retained.
"""

from functools import lru_cache
from math import comb
from pathlib import Path
import subprocess
import sys
import tempfile

from flint import arb, ctx, fmpq as Q, fmpz_mat

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
CODE = HERE.parent.relative_to(ROOT)
BASE = "7474f9bff9b344f2f84f661892b22205eeda0de4"
DEG = 811
N = (DEG + 1) // 2
RATE = Q(84, 100)
D = 2**88
B = 2**58
S = 10**18


def require(test):
    if not test:
        raise ArithmeticError("failed certificate comparison")


def project(sec):
    import contours

    basis = sec.basis
    require(basis.B == B and DEG == 2 * N - 1)
    edges, cr = basis.bridge.coefficients(sec.HERE / "sines.txt")
    h = len(edges) - 1
    require(h == 160 and len(cr) == 36)
    diff = contours.residual(edges, cr, RATE / 2, 22)
    require(0 < diff < arb(Q(141, 10**6)))

    @lru_cache(None)
    def table(a):
        row = basis.radial((a, edges, N, RATE))
        require(len(row) == h * N)
        return fmpz_mat(N, h, row.tolist())

    # Subtract certified energies in the angular characters (m,1-m).
    # m=1 alone sees the phase and is deliberately omitted here.
    credit = 0
    err = h * (2 * B + h) * D
    for m in range(-4, 7):
        if m == 1:
            continue
        row = cr[17 + m]
        require(len(row) == h * h and max(map(abs, row)) <= D)
        a, b = abs(m), abs(1 - m)
        v = table(a) * fmpz_mat(h, h, row) * table(b).transpose()
        n = (DEG - a - b) // 2 + 1
        require(0 < n <= N)
        credit += sum(
            max(0, abs(int(v[i, k])) - err) ** 2 for i in range(n) for k in range(n - i)
        )
    ctx.prec = 160
    d = diff - arb(Q(credit, (D * B**2) ** 2))
    phase = 1 - arb.pi() / 4 * sum(
        Q(comb(2 * k, k) ** 2, 16**k * (k + 1)) for k in range(N)
    )
    require(d > 0 and phase > 0)
    print("Correction before and after projection", diff, d, "phase", phase)
    return d, phase


def check(sec):
    d, phase = project(sec)

    # The three operator inequalities are the ones replayed in Orbit.
    def tail(rr, mm):
        r = arb(Q(rr, 100000))
        return arb(Q(mm, 100)) * r ** (-2901) / (1 - r ** (-4)).sqrt()

    prices = [
        phase * tail(105900, 165),
        2 * (phase * d).sqrt() * tail(100496, 220),
        d * tail(100343, 225),
    ]
    r = Q(108, 100)
    mass = max(
        [Q(1)]
        + [
            sum(
                Q(abs(v), 10**15) * r ** (2 * i + 1)
                for i, v in enumerate(sec.DATA[key])
            )
            for key in ("p_ints", "q_ints")
        ]
    )
    require(1 + Q(141, 10**6) < (Q(6, 5) * RATE) ** 2)
    require(2 * Q(6, 5) + Q(6, 5) ** 2 < 4)
    prices.append(arb(mass) ** DEG * 4 / arb(r) ** 2901)
    print("Quartic prices", *prices, "sum", sum(prices))
    w = sec.DATA["w_ints"]
    require(
        w
        == [
            32847049053,
            785674343941729,
            38199557623944,
            109471777028776,
            66621474356498,
        ]
    )
    require(sum(w) == 10**15)
    aux, main, refl = (Q(v, 10**15) for v in [w[0], w[1], sum(w[2:])])
    err = Q(2, 10**9)
    cost = (
        aux * Q(28585964, 10**15)
        + main * (Q(24531328200, S) + err)
        + refl * (Q(32454158188, S) + err)
    )
    slope = arb(Q(712082661404448021 - 250050921633, S)) - cost
    floor = Q(712082383124325205, S)
    require(d < arb(Q(23830, 10**9)))
    require(sum(prices) < arb(Q(24531328200, S)))
    require(cost < Q(28229201183, S))
    require(0 < floor and slope > arb(floor) and 1 / floor < Q(1404331891505, 10**12))
    print("Cost", cost, "slope", slope, "reciprocal", 1 / slope)
    print("PASS  K < 1.404331891505")


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions in the radial and cell checks")
    ctx.prec = 160
    with tempfile.TemporaryDirectory() as tmp:
        # Keep the imports relative to the old source tree, as in Orbit.
        names = [
            "tools/gen_upper_bivar.py",
            "Grothe/Upper/Rounding/Data/CayleyTCellData.lean",
        ]
        blob = subprocess.check_output(["git", "archive", BASE, *names], cwd=ROOT)
        subprocess.run(["tar", "-xf", "-", "-C", tmp], input=blob, check=True)
        for tag in ("two-bounds", "beyond", "bridge", "prism", "orbit"):
            folder = CODE / (tag + "-codex-0ee5")
            dest = Path(tmp) / folder
            dest.mkdir(parents=True)
            for item in (ROOT / folder).iterdir():
                if item.suffix in (".py", ".txt", ".json"):
                    (dest / item.name).write_bytes(item.read_bytes())
        sys.path.insert(0, str(Path(tmp) / CODE / "orbit-codex-0ee5"))
        import sections

        check(sections)


if __name__ == "__main__":
    main()
