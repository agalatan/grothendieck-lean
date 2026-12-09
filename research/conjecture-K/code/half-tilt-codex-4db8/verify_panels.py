"""Exact independent replay of the small-amplitude panel checker.

Agent-ID: codex-4db8, task #1245.
Run python3 -IB verify_panels.py --all for all 369 profile/slab pairs.
Run python3 -IB verify_panels.py BAND SLAB ROW for one zero-based case.

Reads the Lean rows and generator constants. Regenerates every dyadic leaf,
checks its geometric hypotheses and interpolation coefficients exactly,
and tests the two Schur complements at all ten Bernstein controls. The
moment arithmetic uses integer midpoint/radius enclosures at 128 bits.
This checker provides arithmetic evidence. The analytic implication and
the link between the Fourier fields and the matrices require Lean proofs.
"""

import itertools
import math
import re
import sys
import time
from fractions import Fraction as Q
from pathlib import Path
from functools import lru_cache as memo
from collections import defaultdict

ROOT = next(
    p for p in Path(__file__).resolve().parents if (p / "tools" / "gen_cap_tables.py").is_file()
)
SOURCES = ROOT / "Grothe" / "LowerAnalytic"
sys.path.insert(0, str(ROOT / "tools"))
import gen_cap_tables as g

if not __debug__:
    raise RuntimeError("Assertions required")


def lean_data():
    rows = (SOURCES / "HalfTiltFamily.lean").read_text()
    frame = (
        (SOURCES / "HalfTiltSectorCoordinates.lean")
        .read_text()
        .split("def frame ", 1)[1]
        .split("def pair ", 1)[0]
    )
    axes = [tuple(map(Q, l.split(","))) for l in re.findall("⟨([^⟩]+)⟩", frame)]
    assert len(axes) == 3 and all(len(a) == 7 for a in axes)
    profiles = []
    for name, m in zip(("six", "seven", "peak"), axes):
        fields = (
            rows.split("def TiltRow." + name + " :", 1)[1]
            .split("⟨", 1)[1]
            .split("⟩", 1)[0]
            .split(",")
        )
        l, b, rho = (Q(fields[i].strip()) for i in [0, 1, 3])
        profiles.append((l - 2 * b, b, rho, *m))
    gen = (SOURCES / "HalfTiltSectorPanelGenerator.lean").read_text().split("def slabs :", 1)[1]
    bands = [
        (Q(l), Q(h), int(n), Q(c), Q(r))
        for l, h, n, c, r in re.findall(r"band ([\d.]+) ([\d.]+) (\d+) ([\d.]+) ([\d.]+)", gen)
    ]
    assert len(bands) == 10 and sum(row[2] for row in bands) == 123
    return profiles, bands


profile_data, panels = lean_data()
bits = 128
P = 1 << bits
Z = (0, 0)


def iv(lo, hi):
    """A dyadic enclosure (midpoint, radius), both scaled by 2^128."""
    assert lo <= hi
    a = math.floor(lo * P)
    b = math.ceil(hi * P)
    return (a + b) // 2, (b - a + 1) // 2


def pt(q):
    return iv(q, q)


def add(a, b):
    return a[0] + b[0], a[1] + b[1]


def neg(a):
    return -a[0], a[1]


def mul(a, b):
    x, y = a
    z, t = b
    c = x * z
    d = abs(x) * t + abs(z) * y + y * t
    return c >> bits, (d + (c % P) + P - 1) >> bits


def rat(a, q):
    z = q.numerator
    d = q.denominator
    return (a[0] * z) // d, (a[1] * abs(z) + (a[0] * z) % d + d - 1) // d


def root(q):
    D = 1 << 36
    return Q(math.isqrt(math.floor(q * D * D)), D)


@memo(None)
def unit(q):
    q = q % 1
    return g.unit_ball(q.denominator, q.numerator)


@memo(None)
def angle(j, N):
    # theta in [-pi + j pi/N, -pi + (j+1)pi/N] and its conjugate
    l, r = Q(j, 2 * N), Q(j + 1, 2 * N)
    A = [pt(Q(1, N))]
    for m in range(1, 13):
        x, y = g.ang_from(2 * N, m, unit(m * l), unit(m * r))[0]
        A.append(iv(2 * x, 2 * y))
    return A, min(Q(1), unit(l)[0] + unit(l)[2]), max(-Q(1), unit(r)[0] - unit(r)[2])


@memo(None)
def radial(l, h):
    assert 0 <= l < h <= 6 and (h - l) * (h + l) / 2 + (h - l) ** 2 / 4 <= 1
    arr = g.rad_enc_list(l, h)
    L, H = g.exp_neg_enc(l * l), g.exp_neg_enc(h * h)
    for p in range(17, 37):
        arr.append(tuple(l**p * L[i] - h**p * H[1 - i] + Q(p, 2) * arr[p - 2][i] for i in [0, 1]))
    return [iv(*h) for h in arr]


def cap(t):
    return (356 + t * (1351 + t * (950 + 417 * t))) / 1000


def tables(aa, bb, a, b, cut, ratio, s, ext):
    """Regenerate the tree and integrate its twelve weights on reflected panels."""
    cells = 0
    raw = defaultdict(lambda: [[Z] * 13 for i in range(12)])

    def L(z):
        return z * (aa + bb * z * z)

    def visit(zl, zh, j, N, depth):
        nonlocal cells
        A, cl, ch = angle(j, N)
        lo = L(zl)
        hi = L(zh)
        dx = max(0, lo - b, a - hi)
        lower = dx**2 + 2 * lo * a * (1 - cl)
        upper = max(hi - a, b - lo) ** 2 + 2 * hi * b * (1 - ch)
        l = root(lower)
        h = root(upper) + Q(1, 1 << 36)
        span = root(b * hi) * g.PI_HI / N
        dw = (b - a) / 2
        if depth < 14 and not (
            max(l, cut) >= h * ratio
            or h < cut
            or ((h - l < 3 * dw) and hi - lo < dw)
            or (h < 6 * cut and 10 * (hi - lo) < 7 * cut)
            or (hi - lo + span <= cut * Q(3, 5))
        ):
            if hi - lo >= span:
                zm = (zl + zh) / 2
                visit(zl, zm, j, N, depth + 1)
                visit(zm, zh, j, N, depth + 1)
            else:
                visit(zl, zh, 2 * j, 2 * N, depth + 1)
                visit(zl, zh, 2 * j + 1, 2 * N, depth + 1)
            return
        cells += 1
        Dlo = l * l + s * s * cap(zl * zl)
        Dhi = h * h + s * s * cap(zh * zh)
        g0 = Q(0) if l <= cut or ext else 2 / (Dlo + Dhi)
        l = max(cut, l)
        h = max(l, h)
        m = (l + h) / 2
        # The independent boolean acceptance test in Slab.test and Tree.momentOK.
        assert 0 <= j < N and 2 <= N <= 2048 and 0 <= zl < zh <= 6
        assert 0 < l <= m and 0 <= g0 and g0 * (upper + s * s * cap(zh * zh)) <= 2
        assert l * l <= lower or (l == cut and g0 == 0)
        c = (2 * m + l) / (2 * l * m**3 * (l + m) ** 2)
        co = [Q(3, 2) / m + c * m**4, -1 / (2 * m**3) - 2 * c * m**2, c]
        # Check the value at l, the value and derivative at m, and the
        # limiting second-order coefficient when the points coincide.
        assert co[0] + l * l * (co[1] + l * l * co[2]) == 1 / l
        assert co[0] + m * m * (co[1] + m * m * co[2]) == 1 / m
        assert co[1] + 2 * m * m * co[2] == -1 / (2 * m**3)
        if l == m:
            assert co[2] == Q(3, 8) / m**5
        for e in range(1 if g0 == 0 else 4):
            for k in range(3):
                wt = pt(co[k] * g0**e)
                T = raw[zl, zh][3 * e + k]
                for f in range(13):
                    T[f] = add(T[f], mul(wt, A[f]))

    # Match the six radial and three angular bisections at the root.
    for i in range(64):
        for j in range(8):
            visit(Q(6 * i, 64), Q(6 * (i + 1), 64), j, 8, 0)
    result = defaultdict(lambda: Z)
    for (l, h), block in raw.items():
        R = radial(l, h)
        for i, C in enumerate(block):
            if ext and i >= 3:
                continue
            for f, coef in enumerate(C):
                if coef == Z:
                    continue
                for p in range(f, 37, 2):
                    result[i, p, f] = add(result[i, p, f], mul(coef, R[p]))
    # Tail price exactly v on |z|>=6. Translation w<=10 and L(6)>11.
    assert b <= 10 and L(Q(6)) > 11
    for p in range(0, 7, 2):
        result[0, p, 0] = add(result[0, p, 0], iv(*g.tail_enc(Q(6), p)))
    return result, cells, len(raw)


# A table T(p,h) is a polynomial in w, each coefficient an interval for
# the integral against |z|^p exp(i h arg z). Bounded signed frequencies
# use complex conjugation symmetry.
def plus(*polys):
    out = [Z] * max(map(len, polys))
    for p in polys:
        for i, t in enumerate(p):
            out[i] = add(out[i], t)
    return tuple(out)


def scale(p, q):
    return tuple(rat(x, q) for x in p)


def ops(M, aa, bb, s):
    """X shifts by the conjugate of the translated field, U by its norm squared.

    Return the four moment operators for |d|², d², d² conjugate(d), d³.
    Each acts on Fourier monomials r^p exp(i h theta).
    """

    def base(i):
        def T(p, h):
            assert abs(h) <= 12 and abs(h) <= p <= 36 and (p - h) % 2 == 0
            return (M[i, p, abs(h)],)

        return T

    def combine(*pairs):
        @memo(None)
        def result(p, h):
            return plus(*(scale(F(p, h), q) for q, F in pairs))

        return result

    def X(F, sg=-1):
        @memo(None)
        def result(p, h):
            return plus((Z,) + F(p, h), scale(F(p + 1, h + sg), aa), scale(F(p + 3, h + sg), bb))

        return result

    def U(F):
        return X(X(F), 1)

    def V(F):
        @memo(None)
        def result(p, h):
            return plus(
                *(
                    scale(F(p + 2 * i, h), s * s * Q(q, 1000))
                    for i, q in enumerate([356, 1351, 950, 417])
                )
            )

        return result

    A, G, K, L = (
        combine((1, base(3 * j)), (1, U(base(3 * j + 1))), (1, U(U(base(3 * j + 2)))))
        for j in range(4)
    )
    B = combine((-2, G), (1, U(K)), (1, V(K)))
    D = combine((2, K), (-1, U(L)))
    return [
        combine((1, A), (Q(1, 2), U(B))),
        combine((Q(1, 2), X(X(B)))),
        X(combine((-1, G), (Q(3, 4), U(D)))),
        combine((Q(1, 4), X(X(X(D))))),
    ]


def bern(poly, a, b, n=9):
    # normalized coefficient at index j of w^k, a<=w<=b
    assert len(poly) <= n + 1
    return tuple(
        sum_iv(rat(c, bcoef(a, b, n, k, j)) for k, c in enumerate(poly)) for j in range(n + 1)
    )


def sum_iv(L):
    ans = Z
    for x in L:
        ans = add(ans, x)
    return ans


@memo(None)
def bcoef(a, b, n, k, j):
    return sum(
        a ** (k - r) * b**r * math.comb(k, r) * math.comb(n - k, j - r)
        for r in range(k + 1)
        if 0 <= j - r <= n - k
    ) / math.comb(n, j)


def apply(K, a, b, profile, s):
    """Transform the ten real frame axes and symmetrize the cubic response.

    With two odd coordinates the even index can occur in three slots. With
    no odd coordinates each of those slots is used with weight one third.
    """
    aa, bb, rho, ea, eb, ec, oa, ob, oc, od = profile
    # κ=1/√2, in fixed point.
    kp = math.isqrt(P**2 // 2)
    k = (kp, 1)
    base = pt((ec * rho - eb) / 2)
    F = [
        [(0, 0, pt(-ea / 2)), (2, 0, pt(ea))],
        [(0, 0, base), (2, 0, pt(eb)), (2, 2, rat(k, ec))],
        [(0, 0, pt(-ea / 2)), (2, 0, pt(ea))],
        [(0, 0, neg(base)), (2, 0, pt(-eb)), (2, 2, rat(k, ec))],
        [(1, 1, pt(oa))],
        [(1, 1, add(pt(ob), rat(k, -2 * oc))), (3, 1, rat(k, oc))],
        [(1, -1, pt(od))],
    ]
    F.extend(F[4:7])
    imag = [0, 0, 1, 1, 0, 0, 0, 1, 1, 1]

    @memo(None)
    def integrate(h, inds):
        conj = h in [0, 2]
        phase = sum(imag[i] for i in inds) - 2 * (imag[inds[-1]] if conj else 0)
        assert phase % 2 == 0
        ans = []
        for ts in itertools.product(*(F[i] for i in inds)):
            m = sum(t[1] for t in ts) - (2 * ts[-1][1] if conj else 0)
            p = sum(t[0] for t in ts)
            wt = pt((-1) ** ((phase % 4) // 2))
            for t in ts:
                wt = mul(wt, t[2])
            ans.append(tuple(mul(c, wt) for c in K[h](p, m)))
        return plus(*ans)

    def block(idx):
        M = {}
        C = {}
        for i, j in itertools.combinations_with_replacement(idx, 2):
            if (imag[i] + imag[j]) % 2 == 0:
                M[i, j] = M[j, i] = bern(plus(integrate(0, (i, j)), integrate(1, (i, j))), a, b)
            for e in range(4):
                if (imag[i] + imag[j] + imag[e]) % 2:
                    continue
                triple = tuple(sorted([i, j, e]))
                pol = plus(
                    *(
                        integrate(2, tuple(sorted(pair)) + (l,))
                        for l, *pair in [triple, triple[1:] + triple[:1], triple[2:] + triple[:2]]
                    ),
                    scale(integrate(3, triple), 3)
                )
                C[e, i, j] = C[e, j, i] = bern(scale(pol, s / (3 if i < 4 else 1)), a, b)

        def get(D, t, j):
            return D[t][j] if t in D else Z

        return [
            (
                [[get(M, (i, j), l) for j in idx] for i in idx],
                [[[get(C, (e, i, j), l) for j in idx] for i in idx] for e in range(4)],
            )
            for l in range(10)
        ]

    return [block(range(4)), block(range(4, 10))]


def psd(A):
    # Symmetric interval matrix. Pay the radii by diagonal dominance, then
    # use a fraction-free Schur complement with strict pivots.
    n = len(A)
    B = [
        [A[i][j][0] - (sum(x[1] for x in A[i]) if i == j else 0) for j in range(n)]
        for i in range(n)
    ]
    while B:
        n = len(B)
        if B[0][0] <= 0:
            return False
        B = [[B[0][0] * B[i][j] - B[i][0] * B[0][j] for j in range(1, n)] for i in range(1, n)]
    return True


def verify(data, cut):
    """Complete the square against the four response matrices at each control."""
    worst = 0
    for group in data:
        for M, C in group:
            r = range(len(M))
            T = [[sum_iv(mul(A[i][k], A[k][j]) for k in r for A in C) for j in r] for i in r]
            worst = max(worst, max(sum(y[1] for y in row) for row in M + T))
            for nu in [1, 5, 10, 20, 25, 30, 35, 40, 50, 60, 80, 100, 120, 150, 200, 300, 400]:
                v = Q(nu, 1000)
                q = 1 - 2 * cut - v / 2
                B = [
                    [
                        add(
                            add(pt(q if i == j else 0), neg(M[i][j])),
                            neg(rat(T[i][j], Q(1, 2) / v)),
                        )
                        for j in r
                    ]
                    for i in r
                ]
                if psd(B):
                    break
            else:
                print("FAILED", len(r), "worst radius", Q(worst, P), flush=True)
                return False
    return worst


def check(band, index, row):
    l, h, N, cut, ratio = panels[band]
    assert 0 <= index < N and 0 <= row < 3 and 0 <= band < len(panels)
    a = l + index * (h - l) / N
    b = a + (h - l) / N
    ext = a >= Q("2.6")
    profile = profile_data[row]
    s = Q("4.8") if ext else Q("0.05")
    M, cells, rows = tables(*profile[:2], a, b, cut, ratio, s, ext)
    K = ops(M, *profile[:2], s)
    data = apply(K, a, b, profile, s)
    worst = verify(data, cut)
    assert worst is not False, (band, index, row)
    return cells, rows, worst


def all_slabs():
    start = time.perf_counter()
    n = cells = rows = worst = 0
    endpoint = 0
    for k, (l, h, N, cut, ratio) in enumerate(panels):
        assert l == endpoint and l < h and N > 0 and cut > 0
        assert h <= Q("2.6") or l >= Q("2.6")
        for i in range(N):
            for row in range(3):
                nc, nr, w = check(k, i, row)
                n += 1
                cells += nc
                rows += nr
                worst = max(worst, w)
        endpoint = h
        print("completed", n, "through", h, "leaves", cells, "annuli", rows, flush=True)
    assert endpoint == 10 and n == 369
    print("Accepted", n, "profile/slab pairs. Largest input radius", Q(worst, P))
    print("Seconds", round(time.perf_counter() - start, 1))


if __name__ == "__main__":
    if sys.argv[1:] == ["--all"]:
        all_slabs()
    elif len(sys.argv) == 4:
        print("Accepted. Leaves, annuli, scaled radius", check(*map(int, sys.argv[1:])))
    else:
        print("Accepted. Leaves, annuli, scaled radius", check(3, 11, 0))
