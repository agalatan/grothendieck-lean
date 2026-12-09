"""Replay the three radial approximations and their angular panels for #1245.

Run with --check for an integer-only replay of the committed Lean tables.
Run with --reproduce to recompute the proposals using mpmath 1.3.0 and
compare them, or --write to regenerate both tables. In all modes the
acceptance tests use exact integers, without evaluating transcendental
functions. The Lean proof checks the same bounds independently.

All coefficient arrays start at degree zero. The radial proposal is a
Chebyshev series in z=4/(4+t(a+bt)^2). After factoring out z^(q/2), the
error is bounded by the relative ODE residual and its value at t=0.

For the angular integration use r=w/(2+sqrt(4+w*w)), u=r^2, T=1+u,
E=1-u, z=E^2/T^2, w=4r/E. The powers in the angular recurrence are
indexed from one here, corresponding to index zero in the Lean lists.

Agent-ID: codex-4db8.
"""

import argparse
import re
from pathlib import Path
from math import isqrt
from functools import lru_cache
from itertools import zip_longest

M = 10**7
rows = [(5436152, 1346442), (5514887, 1395547), (5592000, 1432000)]
weights = [(0, 0, 3), (1, 1, 3), (2, 0, 3), (3, 1, 5)]  # powers i,j in A^-i B^-j, and q=2*k+1
D = 1 << 60


def add(x, y):
    return [a + b for a, b in zip_longest(x, y, fillvalue=0)]


def scale(k, x):
    return [k * a for a in x]


def mul(x, y):
    if len(x) > len(y):
        return mul(y, x)
    v = [0] * (len(x) + len(y) - 1)
    for i, a in enumerate(x):
        for j, b in enumerate(y):
            v[i + j] += a * b
    return v


@lru_cache(None)
def propose(row, weight, n=65, c=4, N=160):
    import mpmath as mp

    mp.mp.dps = 35 + n
    a, b = [mp.mpf(v) / M for v in rows[row]]
    i, j, q = weights[weight]
    samples = []
    for r in range(N):
        theta = mp.pi * (2 * r + 1) / (2 * N)
        z = (1 + mp.cos(theta)) / 2
        y = c * (1 - z) / z
        t = mp.root(y / (b * b), 3)
        for _ in range(14):
            t -= (t * (a + b * t) ** 2 - y) / ((a + b * t) * (a + 3 * b * t))
        g = mp.exp(-t) / (a + b * t) ** i / (a + 3 * b * t) ** j / mp.sqrt(z) ** q
        samples.append((theta, g))
    # P = sum a_m T_m(2z-1).
    T = [1]
    U = [-1, 2]
    P = []
    for m in range(n + 1):
        a_m = (2 if m else 1) * mp.fsum(g * mp.cos(theta * m) for theta, g in samples) / N
        P = add(P, scale(a_m, T))
        T, U = U, add(mul([-2, 4], U), scale(-1, T))
    return [int(mp.nint(p * D)) for p in P]


def residual(row, weight, coef, c=4, bits=27):
    """Output E,R with E>0 and |R| <= E iff relative ODE residual <= 2^-bits."""
    a, b = rows[row]
    i, j, q = weights[weight]
    assert abs(sum(coef) * a ** (i + j) - D * M ** (i + j)) * (1 << bits) <= D * a ** (i + j)
    # z=Z/T, A=L/M, B=H/M; t*(A^2)+c=T/M^2.
    Z = int(c * M * M)
    assert Z == c * (M * M)
    L = [a, b]
    H = [a, 3 * b]
    U = mul(L, H)
    T = [Z] + mul(L, L)
    # λ = W/(2*T*U). Since λ>0, the barrier test uses no lower estimate.
    W = add(
        scale(2, mul(T, add(U, add(scale(i * b, H), scale(3 * j * b, L))))), scale(-q, mul(U, U))
    )
    assert min(W) >= 0 and 100 * W[0] > M**4
    # S=T^n ; K= D*S*P(z) ; J=D*S*z*P'(z).
    S = [1]
    K = [0]
    J = [0]
    for k in range(len(coef) - 1, -1, -1):
        K = add(scale(Z, K), scale(coef[k], S))
        J = add(scale(Z, J), scale(k * coef[k], S))
        if k:
            S = mul(T, S)
    E = scale(D, mul(W, S))
    R = scale(1 << bits, add(mul(W, K), scale(-2, mul(mul(U, U), J))))
    assert len(E) == len(R)
    return E, R


def shift(x, k):
    w = x[:]
    if k == 1:
        for i in range(len(w) - 1, 0, -1):
            for j in range(i - 1, len(w) - 1):
                w[j] += w[j + 1]
    elif k:
        for i in range(len(w) - 1, 0, -1):
            for j in range(i - 1, len(w) - 1):
                w[j] += k * w[j + 1]
    return w


def panel(p, l, r):
    # For r finite, coefficients of (1+x)^d p(l+(r-l)/(1+x)).
    y = shift(p, l)
    if r is not None:
        y = shift([a * (r - l) ** i for i, a in enumerate(y)][::-1], 1)
    return y


def check(E, R, l, r, den=1):
    return all(a >= abs(b) * den for a, b in zip(panel(E, l, r), panel(R, l, r)))


unit = [1]
E = [1, -1]
T = [1, 1]
E2 = mul(E, E)
T2 = mul(T, T)


def sqarg(p):
    return [b for a in p for b in (a, 0)][:-1]


def power(x, n):
    if n == 0:
        return unit
    return mul(x, power(x, n - 1))


def evalp(p, x):
    val = 0
    for a in reversed(p):
        val = val * x + a
    return val


def diff(x, y):
    return add(x, scale(-1, y))


def angular(F):
    # At start of step k, C,S are numerators of β_k C_k and β_k S_k,
    # denominator d T^(2k−1). The next common denominator includes a new
    # (2k+1), to include the extra y^2 moment in H3.
    d = 2
    C = scale(2, E)
    S = mul(E, T)
    H = [[0] for _ in F]
    for k, (a, b, c, e) in enumerate(zip(*F), 1):
        m = 2 * k + 1
        Y = diff(C, S)
        increments = [
            scale(2 * m * a, C),
            scale(2 * m * b, S),
            scale(2 * m * c, Y),
            scale(8 * e, Y),
        ]
        H = [add(scale(m, mul(T2, p)), g) for p, g in zip(H, increments)]
        u = add(C, scale(2 * (k - 1), S))
        S = mul(T2, u)
        C = add(scale(2 * k, mul(E2, C)), [0] + scale(4, u))
        d *= m
    # H_j(u)/(B*T(u)^(2n+1)), n = deg(F[0]), are the four moments. β_1=1.
    return H, d * D, len(F[0]) * 2 - 1


def terms(row, data, root, ds=2**52):
    H, B, k = data
    rho = [5092, 5067, 5053][row]
    # Clear denominator B ds 10^4 T^k E^6 for C,A,B.
    den = 10000 * ds
    Q = scale(B * den, mul(power(T, k), power(E, 6)))
    c = scale(den, add(scale(2, mul(H[0], power(E, 6))), [0] + scale(64, mul(H[1], power(E, 4)))))
    a = scale(den * 8, mul(diff(H[1], H[2]), power(E, 5)))
    b = scale(8, mul(diff(scale(rho * ds, H[1]), scale(10000 * root, H[3])), power(E, 5)))
    return sqarg(Q), [sqarg(c), [0] + sqarg(a), [0] + sqarg(b)]


def proposal(row, data, wl, wh, scale=2**72):
    H, B, k = data
    import mpmath as mp

    mp.mp.dps = 100
    rho = mp.mpf([5092, 5067, 5053][row]) / 10000

    def fun(w, i):
        r = w / (2 + mp.sqrt(4 + w * w))
        h0, h1, h2, h3 = [evalp(p, r * r) / (B * (1 + r * r) ** k) for p in H]
        return [2 * h0 + 4 * w * w * h1, 2 * w * (h1 - h2), 2 * w * (rho * h1 - mp.sqrt(2) * h3)][i]

    return [
        [int(mp.nint(c * scale)) for c in reversed(mp.chebyfit(lambda w: fun(w, i), [wl, wh], 7))]
        for i in range(3)
    ]


def lower_r(j, q, base):
    # largest integer a with 4*(a/base)/(1−(a/base)^2) <= j/q
    if j == 0:
        return 0
    return (isqrt((4 * q * q + j * j) * base**2) - 2 * q * base) // j


def certify(row, data, approx, lo, hi, q, bits=25, prec=72, step=4096):
    # Cover w in [lo/q, hi/q] with a rational r interval. For every
    # real root between the two dyadic bounds, verify approximation error <=2^-bits.
    a = lower_r(lo, q, step)
    b = lower_r(hi, q, step) + 1
    assert (
        0 <= a < b < step
        and 4 * a * step * q <= lo * (step * step - a * a)
        and 4 * b * step * q >= hi * (step * step - b * b)
    )
    H, B, k = data
    ds = 2**52
    v = isqrt(2 * ds**2)
    assert v * v <= 2 * ds**2 <= (v + 1) ** 2
    P = [
        scale(B * ds * 10000 * 4**j, [0] * j + sqarg(mul(power(T, k), power(E, 6 - j))))
        for j in range(7)
    ]
    Q, F = terms(row, data, v)
    assert Q == P[0]
    F.append(terms(row, data, v + 1)[1][-1])
    d = max(map(len, F + P)) - 1

    def local(p):
        return panel([a * step ** (d - j) for j, a in enumerate(p + [0] * (d + 1 - len(p)))], a, b)

    bound = local(Q)
    for i, f in enumerate(F):
        p = [0]
        for j, c in enumerate(approx[min(i, 2)]):
            p = add(p, scale(c, P[j]))
        y = local(diff(p, scale(1 << prec, f)))
        if any(abs(cc) * (1 << bits) > bd * (1 << prec) for cc, bd in zip(y, bound)):
            return False
    return True


cuts = [0, 5, 10, 15, 20, 30, 40, 50, 60, 80, 100, 120, 160, 200, 240, 320]  # units 1/32
radial = [0, 2, 4, 8, 16, 32, 64, None]


def verify_row(row, fs, fits):
    assert len(fs) == 4 and all(len(f) == 69 and all(type(x) == int for x in f) for f in fs)
    assert len(fits) == len(cuts) - 1
    for i, f in enumerate(fs):
        E, R = residual(row, i, f, 4, 27)
        for l, h in zip(radial, radial[1:]):
            assert check(E, R, l, h), ("radial", row, i, l, h)
    data = angular(fs)
    for l, h, polys in zip(cuts, cuts[1:], fits):
        assert len(polys) == 3 and all(
            len(p) == 7 and all(type(x) == int for x in p) for p in polys
        )
        assert certify(row, data, polys, l, h, 32), ("panel", row, l, h)
    print("PASS row", row, flush=True)


def generate(row):
    import mpmath as mp

    fs = [propose(row, i, 68, 4) for i in range(4)]
    data = angular(fs)
    fits = [proposal(row, data, mp.mpf(l) / 32, mp.mpf(h) / 32) for l, h in zip(cuts, cuts[1:])]
    return fs, fits


NAMES = ("six", "seven", "peak")
NS = "Grothe.LowerAnalytic.HalfTilt.Sector.Radial"
FITS = "HalfTiltRadialFits.lean"
PANELS = "HalfTiltODEPanels.lean"


def render_fits(obj):
    out = """import Grothe.LowerAnalytic.HalfTiltRadialError

/-!
# Dyadic coefficient tables and the exact residual check

The lists are in increasing degree. Each integer has denominator 2^60.
The signed residual tests certify all twelve functions on [0,∞).

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

"""
    for (a, b), name, (fs, _) in zip(rows, NAMES, obj, strict=True):
        out += f"def {name} : Data where\n"
        for key, x in zip(("a", "b"), (a, b), strict=True):
            out += f"  {key} := 0.{x:07}".rstrip("0") + "\n"
        for key, f in zip(("mass", "jac", "inv", "width"), fs, strict=True):
            out += f"  {key} := coefficients [\n"
            out += (
                ",\n".join("    " + ", ".join(map(str, f[i : i + 2])) for i in range(0, len(f), 2))
                + "]\n"
            )
        out += "\n"
    out += (
        "theorem verified : (six.valid && seven.valid && peak.valid) = true := by native_decide\n\n"
    )
    return out + f"end {NS}\n"


def render_panels(obj):
    out = """import Grothe.LowerAnalytic.HalfTiltODECover
import Grothe.LowerAnalytic.HalfTiltRadialFits

/-!
# Reference polynomials for all three rows

The coefficients are in increasing powers of the shift, with denominator
2^72. Each panel also stores an enclosing interval for the rational
parameter. The check covers the entire shift interval from zero to ten.

Generated by research/conjecture-K/code/half-tilt-codex-4db8/ode_data.py.
Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

private def fitted (p : List ℤ) : Coeff := p.map fun k ↦ (k : ℚ) / 2^72

"""
    for name, (_, fits) in zip(NAMES, obj, strict=True):
        out += f"def {name}Panels : List Fit := [\n"
        panels = []
        for lo, hi, polys in zip(cuts[:-1], cuts[1:], fits, strict=True):
            l = lower_r(lo, 32, 4096)
            h = lower_r(hi, 32, 4096) + 1
            header = f"  ⟨{lo}/32, {hi}/32, {l}/4096, {h}/4096,\n"

            def line(p):
                return (
                    "    fitted ["
                    + ", ".join(map(str, p[:4]))
                    + ",\n      "
                    + ", ".join(map(str, p[4:]))
                    + "]"
                )

            panels.append(header + ",\n".join(line(p) for p in polys) + "⟩")
        out += ",\n".join(panels) + "]\n\n"
    out += """theorem panels_verified :
    (panelsOK six 0.5092 sixPanels && panelsOK seven 0.5067 sevenPanels &&
      panelsOK peak 0.5053 peakPanels) = true := by native_decide

"""
    return out + f"end {NS}\n"


def read_tables(root):
    def arrays(path, label):
        text = path.read_text()
        return [
            [int(k) for k in part.split(",")] for part in re.findall(label + r" \[([^\]]+)\]", text)
        ]

    fs = arrays(root / FITS, "coefficients")
    ps = arrays(root / PANELS, "fitted")
    assert len(fs) == 12 and len(ps) == 135
    return [
        (fs[4 * i : 4 * i + 4], [ps[j : j + 3] for j in range(45 * i, 45 * i + 45, 3)])
        for i in range(3)
    ]


def main():
    if not __debug__:
        raise SystemExit("Assertions are required. Remove -O.")
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true", help="verify the committed numbers exactly")
    mode.add_argument(
        "--reproduce", action="store_true", help="regenerate and compare, requires mpmath"
    )
    mode.add_argument(
        "--write", action="store_true", help="regenerate both Lean modules, requires mpmath"
    )
    parser.add_argument(
        "--directory",
        type=Path,
        default=Path(__file__).resolve().parents[4] / "Grothe/LowerAnalytic",
    )
    args = parser.parse_args()
    root = args.directory
    data = read_tables(root) if args.check else [generate(i) for i in range(3)]
    for i, (fs, fits) in enumerate(data):
        verify_row(i, fs, fits)
    for name, render in [(FITS, render_fits), (PANELS, render_panels)]:
        path = root / name
        text = render(data)
        if args.write:
            path.write_text(text)
        elif path.read_text() != text:
            raise SystemExit(f"stale or malformed table: {path}")
        print(name, "OK", flush=True)


if __name__ == "__main__":
    main()
