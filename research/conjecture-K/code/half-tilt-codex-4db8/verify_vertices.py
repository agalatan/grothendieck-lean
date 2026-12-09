"""Independent exact interval verification of shifted vertex certificates.

Agent-ID: codex-4db8, task #1245.
Run python3 -IB verify_vertices.py --all for every generated vertex.
Run python3 -IB verify_vertices.py --row six --index 0 for one vertex.
Use --directory DIR to read alternate generated Lean data files.

The mesh, candidate prices and both Schur complements are regenerated
from the Lean records. All tests use rationals or outward dyadic intervals.
The grouping of interval operations differs from the Lean checker.
This replay checks the vertices. The interpolation guard is separate.
"""

import argparse
import ast
import itertools
from fractions import Fraction as Q
from functools import lru_cache as memo
from pathlib import Path
import math
import re
import sys

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "tools/gen_cap_tables.py").is_file())
CODE = ROOT / "research/conjecture-K/code/half-tilt-codex-4db8"
sys.path[:0] = [str(HERE), str(CODE)]
import verify_panels as v
from verify_panels import P, Z, add, iv, mul, neg, pt, rat, sum_iv
from vertex_suggest import band_pairs

if not __debug__:
    raise RuntimeError("Assertions required")

SOURCES = ROOT / "Grothe/LowerAnalytic"
NAMES = ("six", "seven", "peak")
template_src = (
    (SOURCES / "HalfTiltSectorPanelData.lean").read_text().split("Array Template := #[", 1)[1]
)
templates = [
    tuple(map(Q, t.split(","))) for t in re.findall("⟨([^⟨⟩]+)⟩", template_src.split("]", 1)[0])
]


def parse(data):
    mark = data.split("⟨", 1)[1].split("⟩", 1)[0]
    w, s, rest = mark.split(",", 2)
    return (Q(w), Q(s), *ast.literal_eval("(" + rest + ")"))


def mesh(kr, ka, lo=Q(0), hi=Q(6)):
    off = sum(4 * lo >= k for k in (9, 12, 15, 18))
    nr = 1 << max(4 if 4 * lo < 3 else 3, kr - off)
    if 6 < (hi - lo) * nr:
        mid = (hi + lo) / 2
        yield from mesh(kr, ka, lo, mid)
        yield from mesh(kr, ka, mid, hi)
    else:
        na = 1 << max(1, ka - off - int(8 * hi <= 3))
        assert 2 <= na <= 2048
        yield lo, hi, na


@memo(None)
def radial(lo, hi):
    if (hi - lo) * 64 <= 6:
        return v.radial(lo, hi)
    mid = (lo + hi) / 2
    return tuple(map(add, radial(lo, mid), radial(mid, hi)))


def point_pair(x, y):
    """Cover x/y at 128 bits, rounding the two endpoints outward."""
    assert y > 0
    q, r = divmod(x * P, y)
    return q, int(r != 0)


@memo(None)
def angles(n):
    return tuple(zip(*(v.angle(j, n)[0] for j in range(n))))


def moments(a, w, s, kr, ka, template):
    cells = 0
    bands = []
    for lo, hi, n in mesh(kr, ka):
        cols = zip(*band_pairs(a, w, s, template, lo, hi, n))
        weights = [tuple(point_pair(x, y) for x, y in col) for col in cols]
        assert len(weights) == 6 and all(len(col) == n for col in weights)
        bands.append((radial(lo, hi), weights, angles(n)))
        cells += n

    @memo(None)
    def angular(i, k):
        return tuple((R, sum_iv(map(mul, W[i], A[k]))) for R, W, A in bands)

    @memo(None)
    def moment(i, p, k):
        assert 0 <= i < 6 and abs(k) <= min(12, p) and p <= 36 and (p - k) % 2 == 0
        y = sum_iv(mul(R[p], t) for R, t in angular(i, abs(k)))
        return add(y, iv(*v.g.tail_enc(Q(6), p))) if i == k == 0 else y

    return cells, moment


def point_ops(a, w, T):
    aa, bb, rho, ea, eb, ec = a[:6]

    # X multiplies the test monomial by the conjugate translated field.
    # U multiplies it by the squared modulus. The six weights are in the
    # order of Vertex.columns, beginning with 1/L and A-1/L.
    def mix(*pairs):
        @memo(None)
        def val(p, k):
            return sum_iv(rat(f(p, k), c) for c, f in pairs)

        return val

    def X(f, sign=-1):
        @memo(None)
        def val(p, k):
            return sum_iv(
                (rat(f(p, k), w), rat(f(p + 1, k + sign), aa), rat(f(p + 3, k + sign), bb))
            )

        return val

    def U(f):
        return X(X(f), 1)

    t0, t1, t2, t3, t4, t5 = [lambda p, k, i=i: T(i, p, k) for i in range(6)]
    G = mix((1, U(t0)), (1, t0), (1, t1))(0, 0)
    L = X(mix((2, t0), (1, t2), (-1, U(t3))))
    B = mix((Q(1, 2), t4), (-1, t3))
    kappa = (math.isqrt(P**2 // 2), 1)
    H = [
        add(rat(L(0, 0), -ea / 2), rat(L(2, 0), ea)),
        sum_iv((rat(L(0, 0), (ec * rho - eb) / 2), rat(L(2, 0), eb), rat(mul(L(2, 2), kappa), ec))),
        Z,
        Z,
    ]
    K = [
        mix((1, t0), (1, U(B))),
        X(X(B)),
        X(mix((-1, t3), (Q(3, 4), U(t5)))),
        mix((Q(1, 4), X(X(X(t5))))),
    ]
    return G, H, [lambda p, k, f=f: (f(p, k),) for f in K]


def shift(n, entries):
    it = iter(entries)
    half = n // 2
    H = {
        (k, i, j): Q(next(it, 0), 1 << 28)
        for k in range(4)
        for i in range(n)
        for j in range(n)
        if (k // 2 + i // half + j // half) % 2 == 0 and (n == 4 or i < j)
    }

    def delta(k, i, j):
        if n == 4:
            avg = sum(H.get(t, Q(0)) for t in itertools.permutations((k, i, j))) / 6
        else:
            avg = H.get((k, j, i), Q(0))
        return H.get((k, i, j), Q(0)) - avg

    return delta


def schur(M, C, s, gap, lin, eta, entries):
    assert eta > 0
    r = range(len(M))
    delta = shift(len(M), entries)
    # The even shift removes the fully symmetric part of the tensor.
    # With two odd slots only the antisymmetric correction is allowed.
    F = [
        [
            [
                sum_iv((rat(C[k][i][j], s * s), lin[k] if i == j else Z, pt(delta(k, i, j))))
                for j in r
            ]
            for i in r
        ]
        for k in range(4)
    ]
    gram = [[sum_iv(mul(A[l][i], A[l][j]) for l in r for A in F) for j in r] for i in r]
    B = [
        [
            sum_iv(
                (
                    neg(rat(M[i][j], s * s)),
                    neg(rat(gram[i][j], Q(1, 2) / eta)),
                    add(gap, pt(-eta / 2)) if i == j else Z,
                )
            )
            for j in r
        ]
        for i in r
    ]
    assert all(B[i][j] == B[j][i] for i in r for j in r)
    return v.psd(B)


def check(row, data):
    if isinstance(data, str):
        data = parse(data)
    w, s, kr, ka, tid, p, q, r, ue, he, uo, ho = data
    assert w >= 0
    a = v.profile_data[row]
    cells, T = moments(a, w, s, kr, ka, templates[tid])
    G, H, K = point_ops(a, w, T)
    gap = add(pt(Q(p, 1 << 36)), neg(G))
    lin = [add(rat(t, s), pt(Q(-b, 1 << 36))) for t, b in zip(H, (q, r, 0, 0))]
    # K already contains point values, encoded as constant polynomials.
    # All ten Bernstein controls coincide. The shared Fourier routine
    # supplies the first factor of s for cubic terms. schur multiplies
    # both the quadratic and cubic arrays by s² before shifting.
    blocks = v.apply(K, Q(0), Q(0), a, s)
    ok = [
        schur(*block[0], s, gap, lin, Q(u, 1 << 28), h)
        for block, u, h in zip(blocks, (ue, uo), (he, ho))
    ]
    return cells, *ok


def records(path):
    """Read every price tuple. Reject any unrecognized or truncated record."""
    text = re.sub(r"--[^\n]*", "", path.read_text())
    tuples = re.findall(r"⟨([^⟨⟩]+)⟩", text)
    if not tuples or text.count("⟨") != len(tuples) or text.count("⟩") != len(tuples):
        raise ValueError(f"{path}: missing or incomplete vertex records")
    for record in tuples:
        data = parse(f"⟨{record}⟩")
        if len(data) != 12:
            raise ValueError(f"{path}: unexpected vertex data")
        yield data


def chunks(directory, row):
    files = sorted(directory.glob(f"*Panel{NAMES[row].title()}Data[0-9]*.lean"))
    if not files:
        raise FileNotFoundError(f"No {NAMES[row]} data in {directory}")
    aggregate = files[0].with_name(re.sub(r"\d+\.lean$", ".lean", files[0].name))
    block_names = re.findall(rf"\b{NAMES[row]}Block\d+\b", aggregate.read_text())
    expected = [f"{NAMES[row]}Block{i:02d}" for i in range(len(files))]
    if block_names != expected:
        raise ValueError(f"{aggregate}: block order or coverage mismatch")
    for i, file in enumerate(files):
        if int(re.search(r"(\d+)\.lean$", file.name)[1]) != i:
            raise ValueError(f"Missing chunk before {file}")
        head, sep, body = file.read_text().partition(f"def {expected[i]} : Array Data :=")
        provided = re.findall(rf"def ({NAMES[row]}V\d+) : Array Data", head)
        names = re.findall(rf"\b{NAMES[row]}V\d+\b", body)
        if not sep or not names or provided != names:
            raise ValueError(f"{file}: chunk order or coverage mismatch")
        yield file


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--all", action="store_true", help="check all three rows")
    source.add_argument("--row", choices=NAMES, help="check a single row")
    parser.add_argument("--directory", type=Path, default=SOURCES)
    parser.add_argument("--index", type=int, help="zero-based vertex number within one row")
    parser.add_argument("--file", type=Path, help="read one Lean data file for the selected row")
    args = parser.parse_args()
    if args.all and (args.index is not None or args.file):
        parser.error("--index and --file require --row")
    failures = 0
    for row in (range(3) if args.all else [NAMES.index(args.row)]):
        files = [args.file] if args.file else chunks(args.directory, row)
        count = leaves = seen = 0
        for file in files:
            for data in records(file):
                index = seen
                seen += 1
                if args.index is not None and index != args.index:
                    continue
                count += 1
                try:
                    num, even, odd = check(row, data)
                    leaves += num
                    if not even or not odd:
                        raise ValueError(f"even={even} odd={odd}")
                except (AssertionError, ArithmeticError, ValueError, IndexError) as exc:
                    failures += 1
                    print(
                        f"FAILED {NAMES[row]}[{index}] w={data[0]} s={data[1]}: {exc!r}", flush=True
                    )
        if not count:
            parser.error(f"index {args.index} out of range for {NAMES[row]}")
        print(f"{NAMES[row]}: {count} vertices, {leaves} leaves, {2*count} Schur tests", flush=True)
    if failures:
        raise SystemExit(f"{failures} failed vertices")
    print("All selected vertices passed.")


if __name__ == "__main__":
    main()
