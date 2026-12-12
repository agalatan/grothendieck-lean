# research/upper-channels/code/fine-reflected-gemini-753f/check_prefix.py
"""Direct unrounded integer multiplication and binomial expansion check for the reflected prefix."""

from array import array
import json
from math import comb
from pathlib import Path
import sys
from flint import arb, fmpq as Q, fmpz_mat

HERE = Path(__file__).resolve().parent
DATA = json.loads((HERE / "map.json").read_text())
NREF = 10000
R_DEN = 20000
K = 40
B = 1 << 58


def require(ok, msg="failed certificate comparison"):
    if not ok:
        raise ArithmeticError(msg)


def read_words(path, size, signed):
    with open(path, "rb") as f:
        raw = array("Q")
        raw.fromfile(f, 2 * size)
        require(not f.read(1), "unexpected trailing bytes")
    out = []
    for i in range(size):
        x = raw[2 * i] + (raw[2 * i + 1] << 64)
        out.append(x - (1 << 128) if signed and x >= (1 << 127) else x)
    return out


def block(stream, h):
    buf = array("q")
    buf.fromfile(stream, 160 * h)
    require(len(buf) == 160 * h, "truncated binary block")
    return fmpz_mat(h, 160, buf.tolist())


def direct(root, nref=NREF, n_rates=None):
    if n_rates is None:
        n_rates = len(DATA["r"])
    with (root / "radial").open("rb") as stream:
        radial = []
        for _ in range(84):
            radial.append(block(stream, K))
            stream.seek(8 * 160 * (nref - K), 1)
        require(not stream.read(1), "unexpected trailing radial data")
    energy = {}
    with (root / "cells").open("rb") as stream:
        stream.seek(8 * (3 + n_rates))
        for m in range(-40, 42):
            a, b = abs(m), abs(1 - m)
            for _ in range(2):
                V = radial[a] * block(stream, 160) * radial[42 + b].transpose()
                for i in range(K):
                    for j in range(K - i - (a + b - 1) // 2):
                        key = 2 * i + a, 2 * j + b
                        energy[key] = energy.get(key, 0) + int(V[i, j]) ** 2
        require(not stream.read(1), "unexpected trailing cells data")
    return energy


def expand(energy, r, s, k_cut=K, r_den=R_DEN):
    def terms(n, u, count):
        return [
            comb(n, j) * u ** (n - j) * (u - r_den) ** j
            for j in range(min(count, n + 1))
        ]

    total = [0] * k_cut
    for (a, b), v in energy.items():
        k = (a + b - 1) // 2
        if k >= k_cut:
            continue
        ve = v * ((-1) ** a) * (r_den ** (2 * k_cut - 1 - a - b))
        for i, x in enumerate(terms(a, r, k_cut - k)):
            for j, y in enumerate(terms(b, s, k_cut - k - i)):
                total[k + i + j] += ve * x * y
    return [Q(z, B**6 * r_den ** (2 * k_cut - 1)) for z in total]


def verify_prefix(root, data=DATA, nref=NREF):
    rates = data["r"]
    require(len(rates) >= 1, "empty reflected rate list")
    energy = direct(root, nref=nref, n_rates=len(rates))
    values = read_words(root / "signed", nref * len(rates), True)
    for j, s in enumerate(rates):
        before = expand(energy, data["first"], s)
        delta = sum(
            abs(x - Q(values[j * nref + i], 2**90)) for i, x in enumerate(before)
        )
        print("Binomial prefix", s, arb(delta), flush=True)
        require(delta < Q(1, 10**15), f"prefix mismatch at rate {s}")


if __name__ == "__main__":
    verify_prefix(Path(sys.argv[1]))
