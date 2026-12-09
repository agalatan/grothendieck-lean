"""Integer replay of the shifted vertex prices and their six weights.

Agent-ID: codex-4db8, task #1245.
Run python3 -IB vertex_suggest.py for a self-test, or import leaf from
this module. The complete certificate replay is in verify_vertices.py.

The row is (aa, bb, rho, ea, eb, ec, oa, ob, oc, od), the template
(alpha, beta, discount, adapt, shift, x), and the cell (lo, hi, j, N).
All non-index inputs are rational. No floating operations are used.
"""

from fractions import Fraction as Q
from functools import lru_cache
from math import isqrt, lcm
from pathlib import Path
import sys

_ROOT = next(
    p for p in Path(__file__).resolve().parents if (p / "tools/gen_cap_tables.py").is_file()
)
sys.path.insert(0, str(_ROOT / "tools"))
from gen_cap_tables import unit_ball

_UNIT = 1 << 40
_DEN = 1 << 30


def _dy(v):
    return (v.numerator * _UNIT + v.denominator // 2) // v.denominator


def _prod(x, y):
    return (x * y + _UNIT // 2) // _UNIT


def _ratio(x, y):
    return (x * _UNIT + y // 2) // y if y else 0


def _root(x):
    return isqrt(max(0, x * _UNIT))


def _sq(x):
    return _prod(x, x)


def _tick(x):
    return (x + 512) // 1024


def _cap(t):
    return (356 + t * (1351 + t * (950 + 417 * t))) / 1000


@lru_cache(None)
def _angles(j, n):
    re, _, rad = unit_ball(4 * n, 2 * j + 1)
    mid = _dy(max(Q(0), 1 - (re + rad)))
    re, _, rad = unit_ball(2 * n, j + 1)
    high = min(Q(2), 1 - (re - rad))
    return mid, high


def ceiling(a, w, s, cell):
    lo, hi, j, n = cell
    aa, bb = a[:2]
    lo, hi = Q(lo), Q(hi)
    l, h = lo * (aa + bb * lo**2), hi * (aa + bb * hi**2)
    high = _angles(j, n)[1]
    return (max(h - w, w - l) ** 2 + 2 * w * h * high) * (s**2 * _cap(hi**2))


@lru_cache(None)
def _prepare(a, w, s, p):
    aa, bb, rho, ea, eb, ec = a[:6]
    alpha, beta, discount, adapt, shift, x = map(_dy, p)
    W, S = _dy(w), _dy(s)
    y = _root(_UNIT - _sq(x))
    t1 = _prod(S, _prod(x, _dy(ea)) + _prod(y, _dy(eb)))
    t2 = _prod(S, _prod(y, _dy(ec)))
    t3 = _prod(t2, _dy(rho)) // 2
    t4 = _prod(t2, _root(_UNIT // 2))
    return aa, bb, W, S, t1, t3, t4, alpha, beta, discount, adapt, shift


@lru_cache(1024)
def _band(a, w, s, p, lo, hi):
    """Reuse the angle-independent fixed-point data and V = A + B(1-cos)."""
    aa, bb, W, S, t1, t3, t4, alpha, beta, discount, adapt, shift = _prepare(a, w, s, p)
    r = (lo + hi) / 2
    t = r * r
    l = _dy(r * (aa + bb * t))
    H = _prod(_sq(S), _dy(_cap(t)))
    b0 = _prod(t1, _dy(t) - _UNIT // 2) + t3
    b1 = _prod(t4, _dy(t))
    x, y = lo * (aa + bb * lo**2), hi * (aa + bb * hi**2)
    cap = s**2 * _cap(hi**2)
    A, B = max(y - w, w - x) ** 2 * cap, 2 * w * y * cap
    d = lcm(A.denominator, B.denominator)
    geom = (A.numerator * (d // A.denominator), B.numerator * (d // B.denominator), d)
    return (W, l, H, b0, b1, alpha, beta, discount, adapt, shift), geom


def _at_angle(params, v, Vn, Vd):
    W, l, H, b0, b1, alpha, beta, discount, adapt, shift = params
    co = _UNIT - v
    co2 = 2 * _sq(co) - _UNIT
    U = _sq(W - l) + 2 * _prod(_prod(W, l), v)
    lc = _prod(l, co)
    proj = _prod(b0, W - lc) + _prod(b1, _prod(W, co2) - lc)
    normY = _sq(b0) + _sq(b1) + 2 * _prod(_prod(b0, b1), co2)
    g0 = _ratio(beta, U + _prod(discount, H))
    bound = _root((Vn * _UNIT + Vd // 2) // Vd)
    g = min(g0, _ratio(_dy(Q(89, 100)), bound)) if bound > 0 else g0
    base = _root(U + _prod(alpha, H))
    target = _prod(_root(U + 2 * proj + normY), _UNIT - _prod(g, proj))
    L = base + _prod(adapt, target - base)
    return _tick(L), _tick(g), _tick(_prod(shift, proj))


def suggest(a, w, s, p, cell, V=None):
    """Return the exact triple (L, g, h) used by Vertex.suggest."""
    lo, hi, j, n = cell
    params, _ = _band(tuple(a), w, s, tuple(p), Q(lo), Q(hi))
    if V is None:
        V = ceiling(a, w, s, cell)
    ticks = _at_angle(params, _angles(j, n)[0], V.numerator, V.denominator)
    return tuple(Q(t, _DEN) for t in ticks)


def columns(L, g, h, V):
    """Check the three scalar conditions and return the six weights."""
    if not (0 < L and g * g * V < 1 and g * h != 1):
        raise ValueError(f"invalid vertex price {(L, g, h, V)}")
    K = L * g**4 / ((1 - g * g * V) * (1 - g * h) ** 2)
    A = L + K * V * h * h
    B = g * A - 2 * K * V * h
    C = g * B + K * (V - h * h)
    D = g * C + 2 * K * h
    return (1 / L, A - 1 / L, B, g / L, C, D)


def leaf(a, w, s, p, cell):
    """Return the weights of one certified leaf, in Quote.columns order."""
    V = ceiling(a, w, s, cell)
    return columns(*suggest(a, w, s, p, cell, V), V)


def band_pairs(a, w, s, p, lo, hi, n):
    """Yield the six exact weights as unreduced rational pairs at each angle.

    Clearing denominators in columns gives the formulas below. In particular
    D = L*g^3/((1-g^2*V)*(1-g*h)^2), and the expressions for B and C follow
    by expanding the same denominator. These formulas also hold at g = 0.
    """
    params, (A, B, d) = _band(tuple(a), w, s, tuple(p), Q(lo), Q(hi))
    R = _DEN
    R2 = R * R
    for j in range(n):
        mid, high = _angles(j, n)
        Vn = A * high.denominator + B * high.numerator
        Vd = d * high.denominator
        L, g, h = _at_angle(params, mid, Vn, Vd)
        g2, gh = g * g, g * h
        u, t = R2 * Vd - g2 * Vn, (R2 - gh) ** 2
        if not (L > 0 and u > 0 and t > 0):
            raise ValueError(f"invalid vertex price at {(lo, hi, j, n)}")
        E = u * t
        yield (
            (R, L),
            (L * L * (E + g2 * g2 * Vn * h * h) - R2 * E, R * L * E),
            (L * g * (Vd * t - g2 * Vn * R2), E),
            (g, L),
            (L * g2 * R * Vd * (R2 - 2 * gh), E),
            (L * g2 * g * R2 * Vd, E),
        )


if __name__ == "__main__":
    sys.path.insert(0, str(_ROOT / "research/conjecture-K/code/half-tilt-codex-4db8"))
    import verify_panels

    rows = verify_panels.profile_data
    probe = tuple(map(Q, ("0.211", "0.698", "0.524", "0.555", "0.684", "0.626")))
    checks = 0
    for row in rows:
        for w, s in ((Q(7, 10), Q(19, 50)), (Q(7, 100), Q(57, 1000)), (Q(0), Q(1))):
            for lo, hi in ((Q(0), Q(3, 64)), (Q(3, 4), Q(27, 32)), (Q(21, 4), Q(6))):
                for j, pairs in enumerate(band_pairs(row, w, s, probe, lo, hi, 8)):
                    if tuple(Q(x, y) for x, y in pairs) != leaf(row, w, s, probe, (lo, hi, j, 8)):
                        raise ValueError(f"weight mismatch at {(w, s, lo, hi, j)}")
                    checks += 1
    print(f"Checked {checks} cell prices and six weights per cell.")
