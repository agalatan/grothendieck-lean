"""Price sheet from one common cubic under two Stein potentials and one Rice support."""

from fractions import Fraction as Q
from functools import cache
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pool_atlas as a
import rational_scalar as rice


@cache
def cert_mu():
    rice.certify_mean()
    return rice.MU_UP


@cache
def coefs(lam):
    a.p.checked(lam > 0, "nonpositive support slope")
    x0, x1, x2, x3 = rice.cubic(lam, Q(7, 40), Q(1, 2), Q(5))
    a.p.checked(x3 >= 0, "negative sixth price")
    return tuple(cert_mu() * t for t in (x0, x1, x2, x3))


@cache
def prices(shape, s, w, e, bases):
    old, c, obj = a.costs(shape, s, w, e)
    if not e:
        return old, c, ()
    out = []
    for key in bases:
        cols, hi, lo = a.basis(key)
        beta = [a.dot(col, obj) for col in cols]
        ext = [col[5] for col in cols]
        out.append((beta, ext, hi, lo))
    return old, c, out


def upper(lines, z):
    def value(line):
        b, k, hi, lo = line
        co = [u + z * v for u, v in zip(b, k, strict=True)]
        return sum(
            t * (v if t >= 0 or i == 0 else l)
            for i, (t, v, l) in enumerate(zip(co, hi, lo, strict=True))
        )

    return min(map(value, lines))


def signed_corner(shape, s, w, t, lam, g, bases):
    """Signed gain on an original-data chord at one augmented-objective vertex."""
    a.p.checked(
        0 <= w <= 1 and g >= 0 and s >= 0 and 0 <= shape[0] < shape[1],
        "invalid tile parameters",
    )
    delta = a.p.header(8)[0][2]
    a.p.checked(delta == a.p.header(9)[0][2] and delta > 0, "unequal scales")
    c0, c1, c2, c3 = coefs(lam)
    bounds = []
    for e in shape:
        old, c, lines = prices(shape, s, w, e, bases)
        c += g * (c0 + c1 + c2 * (2 + e) + c3 * (6 + 9 * e))
        val = c if e == 0 else c + e * upper(lines, g * c3 * a.p.sparse.sqrt_upper(e))
        bounds.append(old - val + g * (t + lam * s / delta))
    return min(bounds)


if __name__ == "__main__":
    b = a.load_bases()
    shape = (Q(".18"), Q(".24"))
    s = Q(47, 200)
    t = Q(".836868770748255")
    for w in map(Q, (".375", ".38", ".385", ".39", ".395", ".4")):
        best = (-1, 0, 0)
        for l in map(Q, (".342", ".346", ".350")):
            for g in map(
                Q,
                (
                    "0",
                    ".01",
                    ".02",
                    ".04",
                    ".06",
                    ".09",
                    ".12",
                    ".16",
                    ".2",
                    ".3",
                    ".5",
                ),
            ):
                d = signed_corner(shape, s, w, t, l, g, b)
                best = max(best, (d, l, g))
        print(
            "w",
            str(w),
            "original",
            int(a.corner(shape, s, w, b) * 10**12),
            "joint",
            int(best[0] * 10**12),
            str(best[1]),
            str(best[2]),
            flush=True,
        )
