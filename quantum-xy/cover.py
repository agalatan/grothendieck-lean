#!/usr/bin/env python3
"""Reproduce the cuts and witnesses for the 0.7301 covariance proof.

Run with --check to compare with the committed sources without writing.
The search uses directed integer rounding as in Section 7 of the paper.
A failure to find multipliers here just triggers subdivision. Each accepted
leaf is checked again by Lean, without trusting the search or its arithmetic.
"""
from functools import lru_cache
from pathlib import Path
import sys

U = 1000000
cache = lru_cache(maxsize=None)


@cache
def phase(l, h):
    x = max(0, l-U, U-h)
    ph = 6366 * (1575*U**6+525*x**2*U**4+140*x**4*U**2+64*x**6) // (15750000*U**5)
    neg = 4127991*l//25000000
    if h <= U:
        return ph, neg
    a, b = max(0, l-U), h-U
    r = max(a, min(617100, b))
    cs = (527071776342016, 65883972042752, 24706489516032, 12867963289600,
          7881627514880, 5320098572544, 3831737662368, 2890909218483)
    p = sum((2*i+1)*v*r**(2*i)*U**(14-2*i) for i, v in enumerate(cs))
    s = sum(2*i*v*r**(2*i+1)*U**(14-2*i) for i, v in enumerate(cs))
    def fun(t):
        return 43687870464000*U**15+p*t-s-627400769536000*U**14*t
    pos = 6341*max(0, min(fun(a), fun(b))) // (2500*671088640000000*U**14)
    return ph, (pos if l >= U else min(pos, neg))


@cache
def star(l, h):
    def B(a):
        return 380220*U+1940220*a
    ratios, centers = [], []
    for a, b in ((l, l), (l, h), (h, h)):
        p = 64555*U*U+39610*U*(a+b)+794665*a*b
        ratios.append(B(a)*B(b)//(4*p))
        centers.append(4*p//(B(a)+B(b)))
    lo = max(250000, min(ratios)-780000)
    hi = min(780000, max(250000, 1+max(ratios)-780000))
    return 1+2*hi*U//(U+l), 4*lo*U//(U+h), min(B(l)//2060000, min(centers))


@cache
def cap(l, h, t):
    def f(a, b):
        return 1+U*(U*U+40*U+1-a*b)//(2*U*U+(a+b)*U+1-(a+b)*t)
    return min(1+(U+h)//2, max(f(l, l), f(l, h), f(h, h)))


def bound(y, q):
    return 1+U*max(0, 90315*y-3335*U)//(100000*q)


def best(p, l, q, r, y, v):
    if not q or not r:
        return 0, 0
    z = 100000*(bound(y, q)+bound(v, r))+187300*U-180630*l
    def gain(k):
        return (k*(200000000*p-2*k*z)) // (100000*(1000000+k*k))
    lo, hi = 0, 260
    while lo < hi:
        k = (lo+hi)//2
        if p*100000*(1000000-k*k) > 2000*k*z:
            lo = k+1
        else:
            hi = k
    return max((gain(k), k) for k in (0, lo, max(0, lo-1)))

def bounds(box):
    (l, h), y, v, (u, a), (w, b) = box
    u = max(u, w)
    m = y[1]*v[1]
    a = min(a, cap(*y, h), 1+m//w if w else U)
    b = min(b, a, cap(*v, h), 1+m//u if u else U)
    return u, a, w, b


def check(box, narrowed):
    (l, h), y, v, _, _ = box
    u, a, w, b = narrowed
    if u > a or w > b or u*w > y[1]*v[1]:
        return 0
    A, d, x = star(*y)
    B, e, z = star(*v)
    D = A*a+B*b-600000*U
    if D <= 0:
        return 0
    p, extra = phase(l, h)
    if D <= extra*U:
        return 0
    sc, k = best(p, l, u, w, y[1], v[1])
    prob = u*w*U//(U*(u+w)-u*w) if w else 0
    W = U*extra+2346*prob*sc//1000
    S = 1054*U*sc//1000
    if D <= W:
        return 1+8*k
    def test(f, g):
        if not (0 <= f < 2**24 and 0 <= g < 2**24):
            return None
        bill = a*f+b*g
        fee = 2+f*f*U//(4*d)+g*g*U//(4*e)
        owed = D-x*f-z*g+fee
        if 2*fee+bill <= 2*W and owed <= W and owed+bill <= W+S:
            return 2+8*k+(f<<12)+(g<<36)
    if z > b:
        g = min(2*D//(2*z-b), 2*e*(z-b)//U)
        t = test(0, g)
        if t:
            return t
    for i in (0, 4, 2, 1, 3):
        j = 4-i
        if not i*a+j*b:
            continue
        r = min(2*D//(i*(2*x+a)+j*(2*z+b)), S//(i*a+j*b))
        t = test(i*r, j*r)
        if t:
            return t
    return None

start = ((0, 2*U),)+((0, U),)*4
def build(box=start, depth=0):
    u, a, w, b = slim = bounds(box)
    tag = check(box, slim)
    if tag is not None:
        return 1, 1, tag
    divisions = [*box[:3], (u,a), (w,b)]
    weights = (6,9,4+10*b//U,14,12)
    i = max(range(5),key=lambda j: (divisions[j][1]-divisions[j][0])*weights[j])
    low, high = divisions[i]
    if high-low<=1 or depth>105:
        raise ArithmeticError((box,slim,depth))
    pivot = (low+high)//2
    def go(interval):
        return build(box[:i]+(interval,)+box[i+1:], depth+1)
    left = go((box[i][0],pivot))
    right = go((pivot,box[i][1]))
    return left[0]+right[0],max(left[1],right[1])+1,(3+i,pivot,left,right)


def encode(tree):
    """Little-endian prefix encoding for IntegerCheck.check.

    Tags 0, 1, 2 carry respectively no data, a 9-bit bid index, or the
    index and two 24-bit multipliers. Tags 3 through 7 select a coordinate,
    followed by the 21-bit cut, 16-bit left bit length, then both children.
    """
    data = tree[2]
    if type(data) is int:
        return (3, 0) if data == 0 else ((12 if data%8 == 1 else 60), data)
    axis, p, left, right = data
    nl, xl = encode(left)
    nr, xr = encode(right)
    assert nl < 65536
    return 40+nl+nr,axis+(p<<3)+(nl<<24)+(xl<<40)+(xr<<(40+nl))


def rect(box):
    return '⟨'+','.join(str(z) for pair in box for z in pair)+'⟩'

def generate(tree):
    here = Path(__file__).resolve().parent
    target = here / "QuantumXY"
    folder = target / "Coverage"
    check = "--check" in sys.argv
    prefix = "-- Generated by quantum-xy/cover.py. The kernel checks each subtree.\n"
    ns = "QuantumXY.Refined.Cert"
    num = 16
    imports = []
    pieces_by_file = [[] for _ in range(num)]
    weights = [0]*num

    def write(path, text):
        if check:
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
        i = a-3
        lhs = visit(left, b[:i]+((b[i][0],p),)+b[i+1:])
        rhs = visit(right, b[:i]+((p,b[i][1]),)+b[i+1:])
        name = f"branch{len(branches)}"
        branches.append(f"private theorem {name} : Cover {rect(b)} :=\n"
                        f"  Cover.join {a} {p} {lhs} {rhs}\n")
        return name

    branches = []
    result = visit(tree, start)
    for i, chunks in enumerate(pieces_by_file):
        mod = f"Part{i:02d}"
        imports.append(f"import QuantumXY.Coverage.{mod}")
        write(folder / (mod + ".lean"), "import QuantumXY.IntegerCheck\n\n"+prefix+
              f"namespace {ns}\n\n"+"\n".join(chunks)+f"\nend {ns}\n")
    write(target / "FullCover.lean", "\n".join(imports)+"\n\n"+prefix+
          f"namespace {ns}\n\n"+"\n".join(branches)+
          f"\ntheorem full_cover : Cover root := {result}\n\nend {ns}\n")
    print(f"Verified subdivision data for {tree[0]} boxes, depth {tree[1]}, {num} parts")


if __name__ == "__main__":
    generate(build())
