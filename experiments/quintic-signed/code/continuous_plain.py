"""Dilation of any already checked plain raw node directly to the desired scale."""

import sys
from pathlib import Path
from fractions import Fraction as Q
from itertools import product
from functools import cache

sys.path.insert(0, str(Path(__file__).resolve().parent))
import shape_atlas as l

p = l.p
a = l.a


def opts(i, s):
    ds = [("source", *z) for z in l.seam.candidates(i, s)]
    plain = sorted({(c, j) for _, _, ii, _, c, j in p.sparse.catalog if ii == i})
    return ds + [("plain", *z) for z in plain]


@cache
def raw(i, method, s, e):
    typ, j, k = method
    if typ == "source":
        return l.bracket_cost(i, (j, k), s, e)
    p.checked(
        typ == "plain"
        and (j, k) in {(c, n) for _, _, ii, _, c, n in p.sparse.catalog if ii == i},
        "unregistered plain witness",
    )
    c, d, m = p.summary(i, s, None, ("plain", (j, k)), e)
    return c, (*d, m * p.sparse.sqrt_upper(e))


def fit(shape, s, w, bs):
    import numpy as np

    f = lambda x: np.array(x, float)
    mat = f([a.basis(b)[0] for b in bs])
    hi = f([a.basis(b)[1] for b in bs])
    lo = f([a.basis(b)[2] for b in bs])
    src8 = opts(8, s)
    src9 = opts(9, s)
    cost = []
    for e in shape:
        A = {z: raw(8, z, s, e) for z in src8}
        B = {z: raw(9, z, s, e) for z in src9}
        ks = list(product(src8, src9))
        c = f(
            [(1 - float(w)) * float(A[i][0]) + float(w) * float(B[j][0]) for i, j in ks]
        )
        t = f([(1 - float(w)) * f(A[i][1]) + float(w) * f(B[j][1]) for i, j in ks])
        coeff = np.einsum("bki,mi->mbk", mat, t)
        m = np.sum(np.maximum(coeff, 0) * hi + np.minimum(coeff, 0) * lo, axis=2)
        cost.append(c + float(e) * m.min(axis=1))
    return ks[int(np.argmin(np.maximum(*cost)))]


def price(shape, s, w, src8, src9, bs):
    vals = []
    for e in shape:
        k, d = raw(8, src8, s, e)
        l, y = raw(9, src9, s, e)
        offset = (1 - w) * k + w * l
        obj = tuple((1 - w) * t + w * u for t, u in zip(d, y))
        old = a.costs(shape, s, w, e)[0]
        vals.append(old - offset - (e * min(a.dual(obj, b) for b in bs) if e else Q(0)))
    return min(vals)


if __name__ == "__main__":
    bs = a.load_bases()
    for s, w, sh in [
        (Q(".23399854838876663"), Q(".4161"), (Q(".12"), Q(".18"))),
        (Q(".2183980410950941"), Q(".61863836"), (Q(".75"), Q("1.2"))),
    ]:
        k, j = fit(sh, s, w, bs)
        print(k, j, int(price(sh, s, w, k, j, bs) * 10**12), flush=True)
