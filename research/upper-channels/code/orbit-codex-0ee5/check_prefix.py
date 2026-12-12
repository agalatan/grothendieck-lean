# research/upper-channels/code/orbit-codex-0ee5/check_prefix.py
"""Regression against direct integer multiplication and binomial expansion."""

from array import array
from math import comb
from pathlib import Path
import sys
from flint import fmpz_mat, fmpq as Q, arb

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sections import DATA, NREF, basis
from verify import read

K = 40
B = basis.B


def block(stream, h):
    data = array("q")
    data.fromfile(stream, 160 * h)
    return fmpz_mat(h, 160, data.tolist())


def direct(root):
    # Keep the dyadic inputs. Drop all intermediate rounding and clipping.
    with (root / "radial").open("rb") as stream:
        radial = []
        for _ in range(84):
            radial.append(block(stream, K))
            stream.seek(8 * 160 * (NREF - K), 1)
    energy = {}
    with (root / "cells").open("rb") as stream:
        stream.seek(8 * (3 + len(DATA["r"])))
        for m in range(-40, 42):
            a, b = abs(m), abs(1 - m)
            for _ in range(2):
                V = radial[a] * block(stream, 160) * radial[42 + b].transpose()
                for i in range(K):
                    for j in range(K - i - (a + b - 1) // 2):
                        key = 2 * i + a, 2 * j + b
                        energy[key] = energy.get(key, 0) + int(V[i, j]) ** 2
        assert not stream.read(1)
    return energy


def expand(energy, r, s):
    def terms(n, u, count):
        return [
            comb(n, j) * u ** (n - j) * (u - 1000) ** j
            for j in range(min(count, n + 1))
        ]

    total = [0] * K
    for (a, b), v in energy.items():
        k = (a + b - 1) // 2
        v *= (-1) ** a * 1000 ** (2 * K - 1 - a - b)
        for i, x in enumerate(terms(a, r, K - k)):
            for j, y in enumerate(terms(b, s, K - k - i)):
                total[k + i + j] += v * x * y
    return [Q(z, B**6 * 1000 ** (2 * K - 1)) for z in total]


if __name__ == "__main__":
    root = Path(sys.argv[1])
    energy = direct(root)
    values = list(read(root / "signed", NREF * len(DATA["r"]), True))
    for j, s in enumerate(DATA["r"]):
        before = expand(energy, DATA["first"], s)
        delta = sum(
            abs(x - Q(values[j * NREF + i], 2**90)) for i, x in enumerate(before)
        )
        print("Binomial prefix", s, arb(delta), flush=True)
        assert delta < Q(1, 10**15)
