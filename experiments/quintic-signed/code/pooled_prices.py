"""Price two actual Stein rows using one tensor and sixth moment. Agent-ID: codex-a7c4.

The public source banks and the Python standard library suffice. Call joint_discounts()
from the repository root. Each (shape, row09 share, physical radius) rectangle is closed.
"""

from fractions import Fraction as Q
from cubic_radius import RADIUS
from functools import cache
from itertools import product
from pathlib import Path
import json
import sys

sys.path.insert(0, str(Path.cwd() / "research/identity-tail/code"))
import sparse_stein_dilation as sparse
from coupled_stein_profile import checked, expected_value
from test_tight_shared_gate import header

S = (32, 8, 32, 96, 0)
S0 = (8, 2, 8, 0, 8)
H0 = (Q(8, 3), Q(2, 3), Q(8, 3), 24, Q(-16, 3))
BAND = (Q(1, 32), Q(1, 8), Q(1, 32), Q(1, 96), Q(3, 64))
ZERO = (Q(0),) * 5
M = (1, 0, 1, 3, -1)
Z = (0, 0, 0, 3, -1)
TARGETS = {
    ((Q(".12"), Q(".18")), (Q(".415"), Q(".417")), (Q(".2898"), Q(".2906"))): Q(
        811465, 10**12
    ),
    ((Q(".18"), Q(".24")), (Q(".465"), Q(".471")), (Q(".2918"), Q(".2927"))): Q(
        1138321, 10**12
    ),
    ((Q(".10"), Q(".12")), (Q(".478"), Q(".503")), (Q(".28824"), Q(".2890"))): Q(
        2503252, 10**12
    ),
    ((Q(".12"), Q(".18")), (Q(".478"), Q(".503")), (Q(".28824"), Q(".2890"))): Q(
        516919, 10**12
    ),
    ((Q(".18"), Q(".24")), (Q(".382"), Q(".397")), (Q(".29067"), Q(".29106"))): Q(
        1340921, 10**12
    ),
    ((Q(".10"), Q(".12")), (Q(".437"), Q(".453")), (Q(".28948"), Q(".2900"))): Q(
        1979780, 10**12
    ),
    ((Q(".12"), Q(".18")), (Q(".437"), Q(".453")), (Q(".28945"), Q(".2900"))): Q(
        722567, 10**12
    ),
    ((Q(".75"), Q("1.2")), (Q(".47"), Q(".67")), (Q(".269"), Q(".2725"))): Q(
        256315, 10**12
    ),
}


@cache
def bank(i, plain):
    path = "data/tail-rows/plain/row_" if plain else "data/antistein-rows/antistein_"
    return json.loads(Path(path + {8: "0.835", 9: "0.845"}[i] + ".json").read_text())


def cone(kind, t):
    if kind == "bn":
        return (1, 0, -1, 0, 0)
    if kind == "yz":
        return (0, 0, 0, -1, 1)
    if kind == "h0":
        return H0
    if kind == "m":
        return M
    checked(t > 0, "nonpositive cone price")
    if kind == "c1":
        return (t, 1 / t, 0, 0, -2)
    checked(kind in ("c2+", "c2-"), "unknown cone cut")
    return tuple(
        t * (i == 1) + v / t + (-2 if kind == "c2+" else 2) * z
        for i, (v, z) in enumerate(zip(M, Z))
    )


def sixth(kind, t):
    checked(t > 0 and kind in ("a", "b"), "unknown or nonpositive sixth-moment price")
    if kind == "a":
        return tuple(150 * t * s + (198 + 150 / t) * h for s, h in zip(S0, H0))
    return tuple(
        Q(135, 2) * t * s + (Q(11781, 32) + Q(135, 2) / t) * h for s, h in zip(S0, H0)
    )


@cache
def knots(i, l, h):
    b = bank(i, False)
    (cell,) = [c for c in b["cells"] if Q(c["s_lo"]) <= l and h <= Q(c["s_hi"])]
    vals = {}
    refs = {}
    for n in cell["nodes"]:
        s, v = expected_value(n, cell, Q(b["nodes"][0][1]))
        vals[s] = v
        refs[s] = ("base", n)
    for a, z, ii, x, c, j in sparse.catalog:
        if ii != i or Q(a) > l or h > Q(z):
            continue
        x = Q(x)
        v = sparse.transport(bank(i, True), c, j, x, Q(a), Q(z))
        if x not in vals or v < vals[x]:
            vals[x], refs[x] = v, ("plain", (c, j))
    return sparse.hull(vals.items()), refs


def active(i, l, h, s, w):
    nodes, refs = knots(i, l, h)
    for (x, v), (y, z) in zip(nodes, nodes[1:]):
        if x <= s <= y:
            return [
                (w * (y - s) / (y - x), i, x, v, refs[x]),
                (w * (s - x) / (y - x), i, y, z, refs[y]),
            ]
    raise ValueError("scale outside the committed chords")


def summary(i, x, val, ref, e):
    kind, data = ref
    if kind == "plain":
        c, n = data
        r = bank(i, True)
        cell = r["cells"][c]
        node = cell["nodes"][n]
        a0, a2, a4, a6, a1 = map(Q, node["y"])
        ratio = x / Q(node["sigma"])
        k = ratio**2
        checked(a1 >= 0 and a6 >= 0 and ratio > 0, "invalid transported polynomial")
        const = a0 + RADIUS * a1 * ratio + a2 * k
        for idx, mu in zip(node["cuts"], node["mu"], strict=True):
            b, al = (Q(z, 10**7) for z in cell["bank"][idx][-2:])
            checked(mu >= 0, "negative transported cut")
            const -= Q(mu, 10**10) * (
                b * b - (b + (k - 1) * al) ** 2 + Q(2, 3) * al**2 * (k * k - 1)
            )
        return const + a4 * k * k * (2 + e) + a6 * k**3 * (6 + 9 * e), ZERO, a6 * k**3
    if data["kind"] != "anti":
        return val, ZERO, Q(0)
    n = bank(i, False)["bank"][data["idx"]]
    a, b, c, ls, la, lb = [
        Q(n[k], 2**62) for k in ("lam0", "lam1", "lam2", "l3s", "l3a", "l3b")
    ]
    total = ls + la + lb
    m1, m2, m3, m4, m5, sg = [
        Q(n[k], 2**50) for k in ("mu1", "mu2", "mu3", "mu4", "mu5", "sigma_at")
    ]
    d = (
        16 * m1 + 16 * m2 + 80 * m3 + 32 * m4,
        4 * m1 + 20 * m2 + 20 * m3 + 16 * m4,
        16 * m2 + 16 * m3 + 16 * m4 + 32 * m5 + 32 * sg,
        96 * m3 + 48 * m4 + 24 * m5 + 48 * sg,
        32 * m3 + 16 * m4,
    )
    return a + b + c * (2 + e) + total * (6 + 9 * e), d, total


def dual_upper(objs, e, cert, extra=(0, 0)):
    c = k = Q(0)
    d = list(ZERO)
    for w, i, x, val, ref in objs:
        a, v, j = summary(i, x, val, ref, e)
        checked(w >= 0 and j >= 0, "negative source coefficient")
        c += w * a
        k += w * j
        d = [y + w * z for y, z in zip(d, v)]
    c += extra[0]
    k += extra[1]
    checked(k >= 0, "nonpositive sixth-moment tilt")
    eta, lc = Q(cert["eta"]), Q(cert["cap"])
    checked(lc >= 0, "negative constant sixth price")
    r = [t - eta * s for t, s in zip(d, S)]
    available = lc
    for name in ("cuts", "six"):
        for kind, t, weight in cert[name]:
            t, weight = Q(t), Q(weight)
            checked(weight >= 0, "negative dual price")
            f = (cone if name == "cuts" else sixth)(kind, t)
            r = [a + weight * b for a, b in zip(r, f)]
            if name == "six":
                available += weight
    checked(available >= k * sparse.sqrt_upper(e), "unpaid sixth moment")
    return c + e * (eta + lc * sparse.C6 + sum(max(0, b) * v for b, v in zip(r, BAND)))


def original_chords(shape, tau):
    """Each (row, σ0, upper0, σ1, upper1) is in the original scaled σ variable."""
    delta = header(8)[0][2]
    out = []
    for i in (8, 9):
        lo, hi = active(i, *shape, delta * tau, Q(1))
        out.append((i, lo[2], lo[3], hi[2], hi[3]))
    return tuple(out)


def joint_discounts(path=None):
    data = json.loads(
        (
            Path(path) if path else Path(__file__).with_name("pooled_duals.json")
        ).read_text()
    )
    delta = header(8)[0][2]
    checked(delta == header(9)[0][2] and delta > 0, "different physical scales")
    out = {}
    for record in data:
        shape, share, radius = (
            tuple(map(Q, record[k])) for k in ("shape", "share", "radius")
        )
        l, h = shape
        key = (shape, share, radius)
        checked(key in TARGETS and key not in out, "wrong or duplicate box")
        old_knots = None
        floor = None
        for (w, tau), duals in zip(
            product(share, radius), record["duals"], strict=True
        ):
            s = delta * tau
            ks = active(8, l, h, s, 1 - w) + active(9, l, h, s, w)
            checked(sum(k[0] for k in ks) == 1, "bad interpolation")
            ids = tuple((k[1], k[2]) for k in ks)
            checked(
                old_knots is None or ids == old_knots,
                "original chord changes inside the box",
            )
            old_knots = ids
            old = sum(w * v for w, _, _, v, _ in ks)
            fresh = max(
                dual_upper(ks, e, cert) for e, cert in zip(shape, duals, strict=True)
            )
            floor = old - fresh if floor is None else min(floor, old - fresh)
        checked(floor > TARGETS[key], "insufficient uniform improvement")
        out[key] = floor
    checked(out.keys() == TARGETS.keys(), "missing certified box")
    return out


if __name__ == "__main__":
    print(
        [
            (tuple(map(str, key[0])), int(v * 10**12))
            for key, v in joint_discounts().items()
        ]
    )
