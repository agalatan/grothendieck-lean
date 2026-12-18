#!/usr/bin/env python3
"""Reproduce the cuts and witnesses for the 0.7350 covariance proof.

Run with --check to compare with the committed sources without writing.
The search uses directed integer rounding as in Section 7 of the paper.
A failure to find multipliers here just triggers subdivision. Each accepted
leaf is checked again by Lean, without trusting the search or its arithmetic.
"""
from functools import lru_cache
import math
from pathlib import Path
import sys

U = 1000000
cache = lru_cache(maxsize=None)

C0, C1, C2 = 1064796, 707666, 8360496
BN0, BN1 = 510020, 2046020
Z0, Z1 = 104904, 3720
FOUR_C, KMIN_U, L_U = 384000, 250000, 768000
A_ALPHA, K_MAX = 9334, 269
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
    neg = 6509817 * l // 31250000
    if h <= U:
        return ph, neg
    a, b = max(0, l - U), h - U
    r = max(a, min(616400, b))
    cs = (527071776342016, 65883972042752, 24706489516032, 12867963289600,
          7881627514880, 5320098572544, 3831737662368, 2890909218483)
    p = sum((2 * i + 1) * v * r**(2 * i) * U**(14 - 2 * i) for i, v in enumerate(cs))
    s = sum(2 * i * v * r**(2 * i + 1) * U**(14 - 2 * i) for i, v in enumerate(cs))

    def fun(t):
        return 44694503424000 * U**15 + p * t - s - 626394136576000 * U**14 * t

    pos = 19549 * max(0, min(fun(a), fun(b))) // (6250 * D_SER * U**14)
    return ph, (pos if l >= U else min(pos, neg))


@cache
def star(l, h):
    def B(a):
        return BN0 * U + BN1 * a

    def p_num(a, b):
        return C0 * U * U + C1 * U * (a + b) + C2 * a * b

    centers = [4 * p_num(a, b) // (10 * (B(a) + B(b))) for a, b in ((l, l), (l, h), (h, h))]
    up_list, lo_list = [], []
    for a, b, c in ((l, l, l), (l, l, h), (l, h, h), (h, h, h)):
        n3 = 10 * U * (B(a) * B(b) + B(a) * B(c) + B(b) * B(c))
        m3 = 4 * L_U * U * (p_num(a, b) + p_num(a, c) + p_num(b, c))
        d3 = (U + a) * p_num(b, c) + (U + b) * p_num(a, c) + (U + c) * p_num(a, b)
        diff = max(0, n3 - m3)
        up_list.append(1 + diff // (2 * d3))
        lo_list.append(diff // d3)
    up = min(1 + 2 * L_U * U // (U + l), max(1 + 2 * KMIN_U * U // (U + l), max(up_list)))
    lo = max(4 * KMIN_U * U // (U + h), min(lo_list))
    mid_lo = min(B(l) // 2036000, min(centers))
    mid_hi = min(1 + B(h) // 2036000, 1 + max(centers))
    z_lo = (Z0 * U - Z1 * h) // (U + h)
    return up, lo, mid_lo, mid_hi, z_lo


@cache
def cap(l, h, t):
    def f(a, b):
        return 1 + U * (U * U + 40 * U + 1 - a * b) // (2 * U * U + (a + b) * U + 1 - (a + b) * t)
    return min(1 + (U + h) // 2, max(f(l, l), f(l, h), f(h, h)))


def raw_num(p, l, u, a, yh, w, b, vh, k):
    if k == 0:
        return 0
    dk, sl, mk, den20 = DK[k], SLK[k], MK[k], DEN_20K_DK[k]
    py = sl * yh + K2_10K_U[k]
    c_pos_y, c_neg_y = (1 + U * (py - mk) // (den20 * u), 0) if mk <= py else (0, U * (mk - py) // (den20 * a))
    pv = sl * vh + K2_10K_U[k]
    c_pos_v, c_neg_v = (1 + U * (pv - mk) // (den20 * w), 0) if mk <= pv else (0, U * (mk - pv) // (den20 * b))
    kk2 = 2 * k * k
    n = 20000000 * k * dk * p + kk2 * (10000 * dk * (c_neg_y + c_neg_v) + sl * l + 2 * K2_10K_U[k])
    m = kk2 * (10000 * dk * (c_pos_y + c_pos_v) + 20000 * dk * U)
    return n - m


def best(p, l, u, a, yh, w, b, vh):
    if not u or not w or not p:
        return 0, 0
    lo, hi = 0, K_MAX
    while lo < hi:
        mid = (lo + hi) // 2
        if raw_num(p, l, u, a, yh, w, b, vh, mid + 1) * DK2[mid] > raw_num(p, l, u, a, yh, w, b, vh, mid) * DK2[mid + 1]:
            lo = mid + 1
        else:
            hi = mid
    rn = raw_num(p, l, u, a, yh, w, b, vh, lo)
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


def check(box, narrowed):
    (l, h), y, v, _, _ = box
    u, a, w, b = narrowed
    if u > a or w > b or u * w > y[1] * v[1]:
        return 0
    A, d, x, x_hi, zy = star(*y)
    B, e, z, _, zv = star(*v)
    D = A * a + B * b - (FOUR_C + zy + zv) * U
    if D <= 0:
        return 0
    p, extra = phase(l, h)
    if D <= extra * U:
        return 0
    sc, k = best(p, l, u, a, y[1], w, b, v[1])
    prob = u * w * U // (U * (u + w) - u * w) if w else 0
    W = U * extra + 34691 * prob * sc // 15625
    S = 21809 * U * sc // 15625
    if D <= W:
        return 1 + 8 * k
    if W <= 2:
        return None

    def test_pos(f, g):
        if not (0 <= f < 2**24 and 0 <= g < 2**24):
            return None
        bill = a * f + b * g
        fee = 2 + f * f * U // (4 * d) + g * g * U // (4 * e)
        owed = D - x * f - z * g + fee
        if 2 * fee + bill <= 2 * W and owed <= W and owed + bill <= W + S:
            return 2 + 8 * k + (f << 12) + (g << 36)
        return None

    def test_neg(fn, g):
        if not (0 < fn < 2**24 and 0 <= g < 2**24):
            return None
        if a * fn > w * g:
            return None
        bill = b * g - u * fn
        fee = 2 + fn * fn * U // (4 * d) + g * g * U // (4 * e)
        if (2 * fee + bill <= 2 * W
                and D + fee + x_hi * fn <= W + z * g
                and D + fee + x_hi * fn + bill <= W + z * g + S):
            return 2 + 8 * k + (fn << 12) + (g << 36) + (1 << 60)
        return None

    w_m2, c1_req, c2_req = W - 2, D - W + 2, D - W - S + 2

    def solve_1d(f0, g0, neg=False):
        if not neg:
            if not f0 and not g0:
                return None
            t = test_pos(f0, g0)
            if t:
                return t
            l1 = x * f0 + z * g0
            b0_r = a * f0 + b * g0
            q2_r = (f0 * f0 * U) / (4.0 * d) + (g0 * g0 * U) / (4.0 * e)
        else:
            if g0 <= 0 or f0 <= 0:
                return None
            t = test_neg(f0, g0)
            if t:
                return t
            l1 = z * g0 - x_hi * f0
            b0_r = b * g0 - u * f0
            q2_r = (f0 * f0 * U) / (4.0 * d) + (g0 * g0 * U) / (4.0 * e)

        if l1 <= c1_req // 2 or q2_r <= 0.0:
            return None
        disc1 = float(l1 * l1) - 4.0 * q2_r * c1_req
        if disc1 < 0.0:
            return None
        sq1 = math.sqrt(disc1)
        s_lo = max(0.0, (l1 - sq1) / (2.0 * q2_r))
        s_hi = min(1.0, (l1 + sq1) / (2.0 * q2_r),
                   (-0.5 * b0_r + math.sqrt(0.25 * b0_r * b0_r + 4.0 * q2_r * w_m2)) / (2.0 * q2_r))
        if s_lo > s_hi:
            return None
        l2 = l1 - b0_r
        if c2_req > 0:
            if l2 <= 0:
                return None
            disc2 = float(l2 * l2) - 4.0 * q2_r * c2_req
            if disc2 < 0.0:
                return None
            sq2 = math.sqrt(disc2)
            s_lo = max(s_lo, (l2 - sq2) / (2.0 * q2_r))
            s_hi = min(s_hi, (l2 + sq2) / (2.0 * q2_r))
        elif l2 < 0:
            s_hi = min(s_hi, (l2 + math.sqrt(float(l2 * l2) - 4.0 * q2_r * c2_req)) / (2.0 * q2_r))
        if s_lo <= s_hi:
            sm = 0.5 * (s_lo + s_hi)
            if not neg:
                fm, gm = int(round(f0 * sm)), int(round(g0 * sm))
                for df, dg in ((0, 0), (1, 0), (0, 1)):
                    t = test_pos(fm + df, gm + dg)
                    if t:
                        return t
            else:
                gm = int(round(g0 * sm))
                fnm = min(int(round(f0 * sm)), (w * gm) // a if a else 0)
                for df, dg in ((0, 0), (-1, 0), (0, 1)):
                    t = test_neg(fnm + df, gm + dg)
                    if t:
                        return t
        return None

    def try_ray(r_fl, neg=False):
        if not neg:
            f0 = int(2.0 * d * max(0.0, x - r_fl * a) / U)
            g0 = int(2.0 * e * max(0.0, z - r_fl * b) / U)
            return solve_1d(f0, g0, False)
        raw_fn = int(2.0 * d * max(0.0, r_fl * u - x_hi) / U)
        g0 = int(2.0 * e * max(0.0, z - r_fl * b) / U)
        if g0 <= 0 or raw_fn <= 0 or a == 0:
            return None
        return solve_1d(min(raw_fn, (w * g0) // a), g0, True)

    t = solve_1d(0, (2 * e * z) // U + 1, False)
    if t:
        return t
    t = solve_1d((2 * d * x) // U + 1, 0, False)
    if t:
        return t
    den_kink = 2 * (d * a * a + e * b * b)
    fast_rays = [0.0, 1.0]
    if den_kink > 0:
        rk = (2.0 * (d * a * x + e * b * z) - float(S * U)) / float(den_kink)
        if rk > 0.0:
            fast_rays = [rk, 0.0, 1.0, rk * 0.96, rk * 1.04]
    for rf in fast_rays:
        t = try_ray(rf, False)
        if t:
            return t
    if w > 0 and a > 0 and x_hi * w < z * a:
        g_zb = (2 * e * z) // U + 1
        fn_zb = (w * g_zb) // a
        if fn_zb > 0:
            t = solve_1d(fn_zb, g_zb, True)
            if t:
                return t
        r_zb = (2.0 * d * x_hi * a + 2.0 * e * z * w) / float(2 * d * u * a + 2 * e * b * w)
        for rf in (r_zb, 0.5 * (x_hi / float(u) + r_zb) if u > 0 else r_zb, 1.5, 2.5, 4.0):
            t = try_ray(rf, True)
            if t:
                return t
    if b > 0 and S > 0:
        t = test_pos(0, S // b)
        if t:
            return t
    if a > 0 and S > 0:
        t = test_pos(S // a, 0)
        if t:
            return t
    r_max = max((x / float(a) if a > 0 else 0.0), (z / float(b) if b > 0 else 0.0))
    for j in (2, 4, 6, 8, 10, 12, 14):
        t = try_ray(r_max * j / 16.0, False)
        if t:
            return t
    return None


start = ((0, 2 * U),) + ((0, U),) * 4


def build(box=start, depth=0):
    u, a, w, b = slim = bounds(box)
    tag = check(box, slim)
    if tag is not None:
        return 1, 1, tag
    divisions = [*box[:3], (u, a), (w, b)]
    # Split the widest rescaled interval, emphasizing the two probabilities.
    weights = (7, 6, 5, 14, 19)
    i = max(range(5), key=lambda j: (divisions[j][1] - divisions[j][0]) * weights[j])
    low, high = divisions[i]
    if high - low <= 1 or depth > 105:
        raise ArithmeticError((box, slim, depth))
    pivot = (low + high) // 2

    def go(interval):
        return build(box[:i] + (interval,) + box[i + 1:], depth + 1)

    left = go((box[i][0], pivot))
    right = go((pivot, box[i][1]))
    return left[0] + right[0], max(left[1], right[1]) + 1, (3 + i, pivot, left, right)


def encode(tree):
    """Little-endian prefix encoding for IntegerCheck.check.

    Tags 0, 1, 2 carry respectively no data (3 bits), a 9-bit bid index (12 bits),
    or the index, two 24-bit magnitudes and a 1-bit sign flag for f (61 bits).
    Tags 3 through 7 select a coordinate, followed by the 21-bit cut,
    16-bit left bit length, then both children.
    """
    data = tree[2]
    if type(data) is int:
        return (3, 0) if data == 0 else ((12 if data % 8 == 1 else 61), data)
    axis, p, left, right = data
    nl, xl = encode(left)
    nr, xr = encode(right)
    assert nl < 65536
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
                    f"  Cover.verified {t[1]} 0x{encode(t)[1]:x} (by decide +kernel)\n")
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
        write(folder / (mod + ".lean"), "import QuantumXY.IntegerCheck\n\n" + prefix +
              f"namespace {ns}\n\n" + "\n".join(chunks) + f"\nend {ns}\n")
    write(target / "FullCover.lean", "\n".join(imports) + "\n\n" + prefix +
          f"namespace {ns}\n\n" + "\n".join(branches) +
          f"\ntheorem full_cover : Cover root := {result}\n\nend {ns}\n")
    print(f"Verified subdivision data for {tree[0]} boxes, depth {tree[1]}, {num} parts")


if __name__ == "__main__":
    generate(build())
