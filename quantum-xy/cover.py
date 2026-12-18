#!/usr/bin/env python3
"""Reproduce the cuts and witnesses for the 0.745 triplet proof.

Run with --check to compare with the committed sources without writing.
A floating-point heuristic proposes integer witnesses and the cuts. All
acceptance tests use directed integer rounding as in the paper.
A failure to find multipliers here just triggers subdivision. A box that fails
is cut where the margin of the failed inequality predicts the largest part
that passes as one leaf. Each accepted leaf is checked again by Lean, without
trusting the search or its arithmetic.
"""
from functools import lru_cache
import math
from pathlib import Path
import sys

U = 1000000
cache = lru_cache(maxsize=None)

A_ALPHA, K_MAX = 9349, 269
D_SER = 671088640000000

DK = tuple(1000000 + k * k for k in range(K_MAX + 1))
DK2 = tuple(d * d for d in DK)
SLK = tuple(2 * DK[k] * A_ALPHA - 10000 * k * k for k in range(K_MAX + 1))
MK = tuple(2 * DK[k] * (10000 - A_ALPHA) * U for k in range(K_MAX + 1))
K2_10K_U = tuple(10000 * U * k * k for k in range(K_MAX + 1))
DEN_20K_DK = tuple(20000 * DK[k] for k in range(K_MAX + 1))
DEN_GAIN = tuple(10000 * DK2[k] for k in range(K_MAX + 1))


@cache
def phase(l, h):
    x = max(0, l - U, U - h)
    ph = 6366197 * (
        1091475 * U**10 + 363825 * x**2 * U**8 + 97020 * x**4 * U**6
        + 44352 * x**6 * U**4 + 25344 * x**8 * U**2 + 16384 * x**10
    ) // (10914750000000 * U**9)
    neg = 217137144 * l // 1000000000
    if h <= U:
        return ph, neg
    a, b = max(0, l - U), h - U
    r = max(a, min(616400, b))
    cs = (527071776342016, 65883972042752, 24706489516032, 12867963289600,
          7881627514880, 5320098572544, 3831737662368, 2890909218483)
    p = sum((2 * i + 1) * v * r**(2 * i) * U**(14 - 2 * i) for i, v in enumerate(cs))
    s = sum(2 * i * v * r**(2 * i + 1) * U**(14 - 2 * i) for i, v in enumerate(cs))

    def fun(t):
        return 43687870464000 * U**15 + p * t - s - 627400769536000 * U**14 * t

    pos = 333544 * max(0, min(fun(a), fun(b))) // (100000 * D_SER * U**14)
    return ph, (pos if l >= U else min(pos, neg))


@cache
def star(l, h):
    # Polar forms of credit(y) and 1 + price(y,q) - credit(y).
    # All three denominators are positive, even at y=0.
    forms = []
    for a, b in ((l, l), (l, h), (h, h)):
        den = 4450000000 * (2 * U + a + b)
        num = (1904688279 * (U + a) * (U + b) + 7921000000 * U * U
               - 3657900000 * U * (2 * U + a + b))
        forms.append((den, num))
    lo = 3560000 * U // (U + h)
    mid = (29901 * U + 118901 * l) // 178000
    mid_hi = 1 + (29901 * U + 118901 * h) // 178000
    credit = min(max(0, n) // d for d, n in forms)
    return forms, lo, mid, mid_hi, credit


def debt(forms, q):
    add = 15842000000 * q * U
    return 1 + max(max(0, U * d + add - n) // d for d, n in forms)


@cache
def cap(l, h, t):
    def f(a, b):
        return 1 + U * (U * U + 40 * U + 1 - a * b) // (2 * U * U + (a + b) * U + 1 - (a + b) * t)
    return min(1 + (U + h) // 2, max(f(l, l), f(l, h), f(h, h)))


def raw_num(p, radius, l, u, a, yh, w, b, vh, k):
    if k == 0:
        return 0
    dk, sl, mk, den20 = DK[k], SLK[k], MK[k], DEN_20K_DK[k]
    py = sl * yh + K2_10K_U[k]
    c_pos_y, c_neg_y = (1 + U * (py - mk) // (den20 * u), 0) if mk <= py else (0, U * (mk - py) // (den20 * a))
    pv = sl * vh + K2_10K_U[k]
    c_pos_v, c_neg_v = (1 + U * (pv - mk) // (den20 * w), 0) if mk <= pv else (0, U * (mk - pv) // (den20 * b))
    kk2 = 2 * k * k
    p += 7 * kk2 * (U * U - radius * radius) // (10 * dk * U)
    n = 20000000 * k * dk * p + kk2 * (10000 * dk * (c_neg_y + c_neg_v) + sl * l + 2 * K2_10K_U[k])
    m = kk2 * (10000 * dk * (c_pos_y + c_pos_v) + 20000 * dk * U)
    return n - m


def best(p, radius, l, u, a, yh, w, b, vh):
    if not u or not w or not p:
        return 0, 0
    lo, hi = 0, K_MAX
    while lo < hi:
        mid = (lo + hi) // 2
        if raw_num(p, radius, l, u, a, yh, w, b, vh, mid + 1) * DK2[mid] > raw_num(p, radius, l, u, a, yh, w, b, vh, mid) * DK2[mid + 1]:
            lo = mid + 1
        else:
            hi = mid
    rn = raw_num(p, radius, l, u, a, yh, w, b, vh, lo)
    if rn <= 0:
        return 0, 0
    g = rn // DEN_GAIN[lo]
    return (g, lo) if g > 0 else (0, 0)


def bounds(box):
    (l, h), y, v, (u, a), (w, b) = box
    u = max(u, w)
    m = y[1] * v[1]
    a = min(a, cap(*y, h), 1 + m // w if w else U)
    b = min(b, a, cap(*v, h), 1 + m // u if u else U)
    return u, a, w, b


def tile(u, a, d, m, M, k, l):
    up = d * k * (a if k >= 0 else u)
    dn = d * k * (u if k >= 0 else a)
    cost = d * k * k
    center = 2 * d * k * (m if k >= 0 else M)
    bonus = d * l * max(0, u + m - k) ** 2 // (2 * U)
    risk = 1 + d * l * (U - u) ** 2 // (4 * (U - l))
    # Only the middle corner can use the unused endpoint price.
    e = max(0, a + m - k)
    cap_bonus = d * l * e**2 // (2 * U) if 2 * l * e <= U * U else bonus
    return up, dn, cost, center, bonus, risk, cap_bonus


start = ((0, 2 * U),) + ((0, U),) * 4

# Constants of the subdivision heuristic. They affect only the number of boxes.
THETA = 0.3     # least fraction of a box worth cutting off as one leaf
NCAND = 3       # slabs tried for one box
STEPS = 2       # secant steps that locate the end of a slab
SHADE = 0.985   # safety factor of a predicted slab
WARM = 6        # recent successful multipliers tried before the search
WARMFAIL = 4    # recent refuting multipliers tried before the search
RECENT = []
CERTS = []
MEMO = {}


def context(box, narrowed, forcek=None):
    """Return ('leaf', tag) or ('ctx', data) for the exact slack computation."""
    (l, h), y, v, _, _ = box
    u, a, w, b = narrowed
    if u > a or w > b or u * w > y[1] * v[1]:
        return 'leaf', 0
    A, d, x, X, zy = star(*y)
    B, e, z, Z, zv = star(*v)
    D = (debt(A, a) + debt(B, b) - 2004000) * U
    if D <= 0:
        return 'leaf', 0
    p, extra = phase(l, h)
    if D <= extra * U:
        return 'leaf', 0
    radius = max(U - l, h - U)
    small = w == 0 and v[1] <= 50000 and u >= 400000 and l >= 1300000
    if forcek is not None:
        k = forcek
        if k == 511:
            sc = 100000 if (v[1] <= 50000 and u >= 400000 and l >= 1300000) else 0
        elif k == 0 or not u or not w or not p:
            sc = 0
        else:
            sc = max(0, raw_num(p, radius, l, u, a, y[1], w, b, v[1], k)) // DEN_GAIN[k]
    elif small:
        sc, k = 100000, 511
    else:
        sc, k = best(p, radius, l, u, a, y[1], w, b, v[1])
    tilt = 189 * U - 89 * h
    share = min(tilt * u // (100 * U + 890 - 89 * y[0]),
                tilt * w // (100 * U + 890 - 89 * v[0]))
    cut = 562976 * share * sc // 500000
    W = U * extra + cut
    D = max(0, D - cut)
    S = 401024 * U * sc // 250000 + 280000 * U
    if D <= W:
        return 'leaf', 1 + 8 * k
    W0 = W + (zy + zv) * U
    return 'ctx', (k, W0 * U, (W - D) * U, (W + S - D) * U, u, a, d, x, X, w, b, e, z, Z, D - W)


def slacks(ctx, f, g, i, j):
    k, C0, C1, C2, u, a, d, x, X, w, b, e, z, Z, DW = ctx
    h1, l1, c1, m1, t1, r1, n1 = tile(u, a, d, x, X, f, i)
    h2, l2, c2, m2, t2, r2, n2 = tile(w, b, e, z, Z, g, j)
    ep = m1 + m2 - c1 - c2
    return (2 * (l1 + l2) + t1 + t2, C0 - h1 - h2 - c1 - c2 - r1 - r2,
            C1 + ep + n1 + n2, C2 + ep - 2 * (h1 + h2))


def pack(k, f, g, i, j):
    return (2 + 8 * k + ((2 * abs(f) + (f < 0)) << 12) + ((2 * abs(g) + (g < 0)) << 33)
            + (i << 54) + (j << 74))


def witness(ctx, alpha, beta, clip):
    k, C0, C1, C2, u, a, d, x, X, w, b, e, z, Z, DW = ctx
    xx = (1 + alpha) / 2 - beta
    p1 = math.sqrt(beta / 2)
    p2 = math.sqrt((1 - alpha) / 4)
    den = 1 - beta / 2
    out = []
    for q, Q, m, M in ((u, a, x, X), (w, b, z, Z)):
        t = p1 * (q + m) - (U - q) * p2
        kl = m * alpha - Q * xx
        f = max(0, kl - max(0, t - kl * p1) * p1 / den)
        kl = M * alpha - q * xx
        f += min(0, kl - max(0, t - kl * p1) * p1 / den)
        ff = min(1048575, max(-1048575, round(f)))
        r = p1 * (q + m - ff)
        ll = 0 if r <= 0 else min(999999, max(0, round(U * (1 - (U - q) * p2 / r))))
        if clip:
            ff = max(ff, 0)
        out.append((ff, ll))
    return out[0][0], out[1][0], out[0][1], out[1][1]


def corner(ctx):
    """The best value of the last corner inequality over the shifts (weights zero)."""
    k, C0, C1, C2, u, a, d, x, X, w, b, e, z, Z, DW = ctx
    f = max(0, x - a) + min(0, X - u)
    g = max(0, z - b) + min(0, Z - w)
    f = min(1048575, max(-1048575, f))
    g = min(1048575, max(-1048575, g))
    return f, g


def search(ctx, hist):
    """Search the multipliers of the three corners, after the caller's trial with zero weights."""
    k = ctx[0]

    def trial(alpha, beta, clip=False):
        wit = witness(ctx, alpha, beta, clip)
        shift, s0, s1, s2 = slacks(ctx, *wit)
        if min(shift, s0, s1, s2) >= 0:
            hist.append((alpha, beta, clip))
            return pack(k, *wit)
        if shift < 0 and not clip and min(s0, s1, s2) > -5e16:
            tc = trial(alpha, beta, True)
            if isinstance(tc, int):
                return tc
        G = (1 - alpha) * s0 + beta * s1 + (alpha - beta) * s2
        hist[0] = (alpha, beta, clip, G)
        if G < -1e11:
            return None
        return s0, s1, s2, shift

    if ctx[14] <= 2 * 10**11:
        for zz in (0.10, 0.20, 0.27, 0.15, 0.5):
            t = trial(zz, zz, True)
            if isinstance(t, int):
                return t
    t = trial(0.30, 0.30)
    if not isinstance(t, tuple):
        return t
    lo, hi = 0.0, 1.0
    for _ in range(12):
        a0 = (lo + hi) / 2
        t = trial(a0, a0)
        if not isinstance(t, tuple):
            return t
        s0, s1, s2, sh = t
        if s1 > s2 and sh > 0:
            break
        if sh < 0:
            t = trial(a0, a0, True)
            if isinstance(t, int):
                return t
            if s0 < 0:
                hi = a0
            else:
                lo = a0
            continue
        if s0 < s1:
            hi = a0
        else:
            lo = a0
    else:
        if s2 >= min(s0, s1) and sh >= 0:
            return None
    lo, hi = 0.0, 1.0
    for _ in range(12):
        a0 = (lo + hi) / 2
        bl, bh = 0.0, a0
        for _ in range(12):
            be = (bl + bh) / 2
            t = trial(a0, be)
            if not isinstance(t, tuple):
                return t
            s0, s1, s2, sh = t
            if s1 > s2:
                bh = be
            else:
                bl = be
        if s0 < min(s1, s2):
            hi = a0
        else:
            lo = a0
    return None


def check_raw(box):
    """(tag, None) for a leaf. Otherwise (None, (k, deficit, dual)): dual is None when the
    last corner fails with zero weights, else the multipliers of the three corners that
    refute the search; (None, (k, None, None)) when the search ends without either."""
    kind, r = context(box, bounds(box))
    if kind == 'leaf':
        return r, None
    k = r[0]
    f, g = corner(r)
    sh, s0, s1, s2 = slacks(r, f, g, 0, 0)
    if s2 < -100000000000:
        return None, (k, -s2, None)
    if min(sh, s0, s1, s2) >= 0:
        return pack(k, f, g, 0, 0), None
    for n, dual in enumerate(RECENT[:WARM]):
        wit = witness(r, *dual)
        if min(slacks(r, *wit)) >= 0:
            if n:
                RECENT.insert(0, RECENT.pop(n))
            return pack(k, *wit), None
    for n, dual in enumerate(CERTS[:WARMFAIL]):
        alpha, beta, clip = dual
        sh, s0, s1, s2 = slacks(r, *witness(r, alpha, beta, clip))
        G = (1 - alpha) * s0 + beta * s1 + (alpha - beta) * s2
        if G < -1e11:
            if n:
                CERTS.insert(0, CERTS.pop(n))
            return None, (k, -G, dual)
    hist = [None]
    t = search(r, hist)
    if t is not None:
        dual = hist[-1]
        if dual in RECENT:
            RECENT.remove(dual)
        RECENT.insert(0, dual)
        del RECENT[16:]
        return t, None
    if hist[0] is None or hist[0][3] >= -1e11:
        return None, (k, None, None)
    dual = hist[0][:3]
    if dual in CERTS:
        CERTS.remove(dual)
    CERTS.insert(0, dual)
    del CERTS[16:]
    return None, (k, -hist[0][3], dual)


def check(box):
    hit = MEMO.pop(box, None)
    return hit if hit is not None else check_raw(box)


def peek(box):
    hit = MEMO.get(box)
    if hit is None:
        if len(MEMO) > 100000:
            MEMO.clear()
        hit = MEMO[box] = check_raw(box)
    return hit


def phi(box, k):
    """Corner margin for a fixed index; None if the box needs no witness."""
    kind, r = context(box, bounds(box), k)
    if kind == 'leaf':
        return None
    return slacks(r, *corner(r), 0, 0)[3]


def gval(box, k, dual):
    kind, r = context(box, bounds(box), k)
    if kind == 'leaf':
        return None
    alpha, beta, clip = dual[0], dual[1], dual[2]
    sh, s0, s1, s2 = slacks(r, *witness(r, alpha, beta, clip))
    return (1 - alpha) * s0 + beta * s1 + (alpha - beta) * s2


def kids(box, i, pivot):
    return (box[:i] + ((box[i][0], pivot),) + box[i + 1:], box[:i] + ((pivot, box[i][1]),) + box[i + 1:])


def choose(box, slim, cert):
    """Axis and cut for a box that failed."""
    u, a, w, b = slim
    divisions = [*box[:3], (u, a), (w, b)]
    k = cert[0]
    if cert[1] is None:
        # No refuting multipliers: halve the widest rescaled interval.
        weights = (4, 6, 6, 11, 12) if box[0][0] >= 1500000 else (7, 6, 6, 10, 11)
        i = max(range(5), key=lambda j: (divisions[j][1] - divisions[j][0]) * weights[j])
        return i, (divisions[i][0] + divisions[i][1]) // 2
    dual = cert[2]
    if dual is None:
        def margin(kid):
            return phi(kid, k)
    else:
        def margin(kid):
            return gval(kid, k, dual)
    delta = cert[1]
    ax = []
    for i in range(5):
        lo, hi = divisions[i]
        if hi - lo <= 1:
            continue
        pm = (lo + hi) // 2
        ms = []
        for kid in kids(box, i, pm):
            m = margin(kid)
            ms.append(10**30 if m is None else m)
        ax.append((ms[0] + ms[1], ms, i, pm, lo, hi))
    ax.sort(key=lambda t: -t[0])
    # Two leaves by a midpoint cut.
    for tot, ms, i, pm, lo, hi in ax:
        if ms[0] >= 0 and ms[1] >= 0:
            if all(peek(kid)[0] is not None for kid in kids(box, i, pm)):
                return i, pm
    # The largest slab that passes, located by the secant rule.
    cand = []
    for tot, ms, i, pm, lo, hi in ax:
        for side in (0, 1):
            g = 2 * (ms[side] + delta)
            if g > delta:
                cand.append((1 - delta / g, i, side, lo, hi, ms[side]))
    cand.sort(key=lambda t: -t[0])
    bestf = None
    for pred, i, side, lo, hi, mh in cand[:NCAND]:
        if pred < THETA * 0.9 or (bestf is not None and pred <= bestf[0]):
            break
        good = (0.5, mh) if mh >= 0 else None       # feasible point with the largest fraction
        bad = (1.0, -delta) if mh >= 0 else (0.5, mh)   # infeasible point with the least fraction
        other = (1.0, -delta) if mh < 0 else None
        f = pred
        for it in range(STEPS):
            f *= SHADE
            if good is not None and f <= good[0]:
                break
            wdt = int((hi - lo) * f)
            pv = lo + wdt if side == 0 else hi - wdt
            if not lo < pv < hi:
                break
            m = margin(kids(box, i, pv)[side])
            m = 10**30 if m is None else m
            if m >= 0:
                good = (f, m)
                if m > 10**29:
                    break
                p2 = bad
            else:
                p2 = good if good is not None else other
                bad = (f, m)
                if p2 is None:
                    break
            # zero of the line through (f, m) and p2
            den = m - p2[1]
            if den == 0:
                break
            f = f - m * (f - p2[0]) / den
        if good is not None and (bestf is None or good[0] > bestf[0]):
            bestf = (good[0], i, side, lo, hi)
    if bestf is not None and bestf[0] >= THETA:
        f, i, side, lo, hi = bestf
        for shrink in (1.0, 0.97, 0.9):
            wdt = int((hi - lo) * f * shrink)
            pv = lo + wdt if side == 0 else hi - wdt
            if not lo < pv < hi:
                break
            if peek(kids(box, i, pv)[side])[0] is not None:
                return i, pv
    tot, ms, i, pm, lo, hi = ax[0]
    return i, pm


def grow(box, depth):
    tag, cert = check(box)
    if tag is not None:
        return 1, 1, tag
    u, a, w, b = slim = bounds(box)
    divisions = [*box[:3], (u, a), (w, b)]
    if depth < 2:
        i = 0
        pivot = (box[0][0] + box[0][1]) // 2
    else:
        i, pivot = choose(box, slim, cert)
    low, high = divisions[i]
    if not low < pivot < high or depth > 105:
        raise ArithmeticError((box, slim, depth))
    left = grow(box[:i] + ((box[i][0], pivot),) + box[i + 1:], depth + 1)
    right = grow(box[:i] + ((pivot, box[i][1]),) + box[i + 1:], depth + 1)
    return left[0] + right[0], max(left[1], right[1]) + 1, (3 + i, pivot, left, right)


def build(box=start, depth=0):
    """The tree of a box. The memory of earlier searches starts empty, so the result
    depends only on the box and its depth."""
    RECENT.clear()
    CERTS.clear()
    MEMO.clear()
    return grow(box, depth)


def encode(tree):
    """Little-endian prefix encoding for FastCheck.checkFast.

    Tags 0, 1, 2 carry respectively no data (3 bits), a 9-bit bid index (12 bits),
    or the index, two 21-bit signed shifts and two 20-bit weights (94 bits).
    Tags 3 through 7 select a coordinate, followed by the 21-bit cut,
    16-bit left bit length, then both children.
    """
    data = tree[2]
    if type(data) is int:
        return (3, 0) if data == 0 else ((12 if data % 8 == 1 else 94), data)
    axis, p, left, right = data
    nl, xl = encode(left)
    nr, xr = encode(right)
    if nl >= 65536:
        raise ArithmeticError("left subtree too long for its 16-bit length field")
    return 40 + nl + nr, axis + (p << 3) + (nl << 24) + (xl << 40) + (xr << (40 + nl))


def rect(box):
    return '⟨' + ','.join(str(z) for pair in box for z in pair) + '⟩'


def generate(tree):
    here = Path(__file__).resolve().parent
    target = here / "QuantumXY"
    folder = target / "Coverage"
    check_only = "--check" in sys.argv
    prefix = "-- Generated by quantum-xy/cover.py. The kernel checks each subtree.\n"
    ns = "QuantumXY.Refined.Cert"
    num = 16
    imports = []
    pieces_by_file = [[] for _ in range(num)]
    weights = [0] * num

    def write(path, text):
        if check_only:
            if path.read_text() != text:
                raise ValueError(f"{path} differs from regenerated cover")
        else:
            path.parent.mkdir(exist_ok=True, parents=True)
            path.write_text(text)

    def visit(t, b):
        if t[0] <= 240:
            i = min(range(num), key=weights.__getitem__)
            j = len(pieces_by_file[i])
            name = f"subtree{i:02d}_{j}"
            weights[i] += t[0]
            text = (f"set_option maxHeartbeats 6000000 in\n"
                    f"theorem {name} : Cover {rect(b)} :=\n"
                    f"  Cover.fast {t[1]} 0x{encode(t)[1]:x} (by decide +kernel)\n")
            pieces_by_file[i].append(text)
            return name
        a, p, left, right = t[2]
        i = a - 3
        lhs = visit(left, b[:i] + ((b[i][0], p),) + b[i + 1:])
        rhs = visit(right, b[:i] + ((p, b[i][1]),) + b[i + 1:])
        name = f"branch{len(branches)}"
        branches.append(f"private theorem {name} : Cover {rect(b)} :=\n"
                        f"  Cover.join {a} {p} {lhs} {rhs}\n")
        return name

    branches = []
    result = visit(tree, start)
    for i, chunks in enumerate(pieces_by_file):
        mod = f"Part{i:02d}"
        imports.append(f"import QuantumXY.Coverage.{mod}")
        write(folder / (mod + ".lean"), "import QuantumXY.FastCheck\n\n" + prefix +
              f"namespace {ns}\n\n" + "\n".join(chunks) + f"\nend {ns}\n")
    write(target / "FullCover.lean", "\n".join(imports) + "\n\n" + prefix +
          f"namespace {ns}\n\n" + "\n".join(branches) +
          f"\ntheorem full_cover : Cover root := {result}\n\nend {ns}\n")
    print(f"{'Verified' if check_only else 'Wrote'} subdivision data for {tree[0]} boxes, depth {tree[1]}, {num} parts")


if __name__ == "__main__":
    if set(sys.argv[1:]) - {"--check"}:
        sys.exit("usage: python3 cover.py [--check]")
    generate(build())
