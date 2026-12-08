"""Row 6 through remote energy .098 by Gaussian integration by parts.

Agent-ID: codex-4db8, #1245. Run python3 -IB extended.py. See PROOF.txt
sections 2–4 for the flow, kernel formulas, moment budgets and quadrature.

Let v0=(u/2)|P_r|², v=v0+(u/2)N², and use w=.9412+.16v.
Before the last inequality in section 3, keep v0 in the numerator.
After multiplying (5) by pi the integrand to bound is v0 F, where
F=3[(pi k1)²+(pi k2)²]/(16 w). Write p=-pi f'. For each energy slab
we construct a continuous nonnegative piecewise affine H on [0,32],
extended by zero. The checker verifies, away from mesh knots,

    H-u H' <= F,      v F-u H/2 <= .274 p+.000035 pi (v-4.459).

Conditional on the other variables, Gaussian integration by parts on
N H(v) gives E[N²(H-u H')]=E H. Hence E[v0 F] <= E[v F-u H/2].
The knots have conditional probability zero and continuity cancels all
boundary terms. The measure density r|A_r|² does not depend on N.
The two moment budgets therefore give ||C1||²+||C2||² <= .274 D.
The original check.py covers [0,.064] with a smaller coefficient.
This checks [.064,.098], covering the grid through .313²=.097969.
See GLOBAL.txt Appendix A for the proof and run verify_grid.py for
the fixed-radius prices and rectangle bounds.
"""

from bisect import bisect_right
from fractions import Fraction as Q
from math import factorial
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from check import ROWS, S, grid, table

UNIT = 10**9
UPPER = 98  # energy in thousandths
ALPHA, BETA, MEAN = Q(".274"), Q(".000035"), Q("4.459")
INTERCEPT, SLOPE = Q(".9412"), Q(".16")
SLABS = (64, 82, 90, 94, 96, 98)


def signed(v0, v1, xs, tbl, ys, rho):
    """Signed enclosures at u=0,.098. The lower bound needs both signs.

    As in check.integrate the interval data have scale S. Terms are the
    ones in PROOF.txt section 4. Every interval product below has
    nonnegative factors. The extra 100 units cover table truncation.
    """
    p = 0
    sums = [0] * 8
    for y0, y1 in zip(ys, ys[1:]):
        left = bisect_right(xs, v0*UNIT + y0*y0 - 1) - 1
        right = bisect_right(xs, v1*UNIT + y1*y1)
        assert right < len(xs)
        t, r, d, g, m, f, j, b, z = tbl[max(0, left)]
        T, R, D, G, M, F, J, B, Z = tbl[right]
        T, R, d, g, m = T+100, R+100, d+100, g+100, m+100
        f, j, b, z = f+100, j+100, b+100, z+100
        D, G, M = max(0, D-100), G-100, M-100
        F, J, B, Z = max(0, F-100), max(0, J-100), B-100, Z-100
        assert min(B, Z, G-S, M, S-z) >= 0
        dy = y1-y0
        p += 2*G*F*dy
        jl, jh = 500*S**3*J, 500*S**3*j
        for offset, u in ((0, 0), (4, UPPER)):
            # Factors below have scale 1000 S³, except the j and density terms.
            al = 1000*S*(S*S + G*(S+r)//2 - z*S) + u*D*((3*G-S)*S + M*S//2)
            ah = 1000*S*(S*S + (g*(S+R)+1)//2 - Z*S) + u*d*((3*g-S)*S + m*S//2)
            bl = 1000*S*(S*S + 3*r*S//2) + u*D*((3*G-S)*S + (G+2*B)*r)
            bh = 1000*S*(S*S + 3*R*S//2) + u*d*((3*g-S)*S + (g+2*b)*R)
            cl, ch = 1000*S*G + u*D*M, 1000*S*g + u*d*m
            nl, nh = t*cl, T*ch
            sums[offset] += (2*(F*al - f*nh) - jh)*dy
            sums[offset+1] += (2*(f*ah - F*nl) - jl)*dy
            sums[offset+2] += (
                2*(707106*F*bl - 707107*f*nh) - 100*rho*(jh + f*ch*S)
            )*dy
            sums[offset+3] += (
                2*(707107*f*bh - 707106*F*nl) - 100*rho*(jl + F*cl*S)
            )*dy
    den = 1000*S**4*UNIT
    values = tuple(Q(x, den*(10**6 if i % 4 >= 2 else 1))
                   + (-1 if i % 2 == 0 else 1)*Q(4, 10**6)
                   for i, x in enumerate(sums))
    return Q(p, S*S*UNIT), values[:4], values[4:]


def kernel(box, u):
    """The two signed kernels are affine in u. Their squared norm is convex."""
    _, left, right = box
    r = Q(u, UPPER)
    return tuple((1-r)*l + r*h for l, h in zip(left, right, strict=True))


def square_upper(k):
    return max(abs(k[0]), abs(k[1]))**2 + max(abs(k[2]), abs(k[3]))**2


def slab(edges, data, u0, u1):
    # A nonincreasing minorant makes the backward recurrence monotone.
    low = []
    for hi, box in zip(edges[1:], data, strict=True):
        k, K = kernel(box, u0), kernel(box, u1)
        sq = sum(max(0, min(k[i], K[i]))**2 for i in (0, 2))
        value = Q(3, 16)*sq/(INTERCEPT + SLOPE*hi)
        low.append(min(low[-1], value) if low else value)
    H = Q(0)
    heights = []
    worst = (Q(0), Q(0))
    for i in reversed(range(len(data))):
        l, h = edges[i:i+2]
        width = h-l
        # The right endpoint is H. Round the new left endpoint down.
        u = Q(u1, 1000)
        left = Q(((width*low[i] + u*H)/(width+u))*10**12 // 1, 10**12)
        assert 0 <= H <= left and left + u*(left-H)/width <= low[i]
        gap = l-MEAN
        rhs = ALPHA*data[i][0] + BETA*(3 if gap >= 0 else Q(22, 7))*gap
        assert rhs > 0
        for j in (u0, u1):
            top = Q(3, 16)*square_upper(kernel(data[i], j))/(INTERCEPT + SLOPE*l)
            lhs = h*top - Q(j, 2000)*H
            worst = max(worst, (lhs/rhs, l))
        H = left
        heights.append(H)
    print((u0, u1), "ratio in millionths rounded up", -(-worst[0]*10**6 // 1),
          "at", worst[1], flush=True)
    assert worst[0] < 1
    return heights[::-1]


def tails(a, b):
    # For v >= 32 we have t >= 9. For y >= 40 we have t >= 39.
    assert 9*(a+9*b)**2 < 32 and 39*(a+39*b)**2 < 40**2
    assert 50*(a+50*b)**2 > 32 + 40**2
    assert a > Q(".54") and b > 0
    A, B = a+9*b, a+27*b
    d, g = 1/(A*B), 1+b/A+3*b/B
    m = g*(2*g-1)+(b/A)**2+(3*b/B)**2
    assert d <= Q(".14") and g <= Q("1.23") and m <= Q("1.83")
    assert a*b/A**2 <= Q(".04") and b/A <= Q(".1") and Q(UPPER, 1000)*d <= Q(".014")
    assert 2*Q(22, 7)*(a+3*b)**2 < Q("2.5")**2
    term = Q("1.23")*9 + Q(".014")*Q("1.83")*9
    first = Q("3.5") + term + Q(".014")*Q("3.61")
    second = Q(".708")*(Q("5.5")+term+Q(".014")*7)
    second += Q(".255")*(Q("1.23")+Q(".014")*Q("1.83"))
    assert Q(".14")*max(first, second) <= Q(".36")*9
    assert sum(Q(39, 2)**n/factorial(n) for n in range(32)) > 10**8
    assert sum(Q(9, 2)**n/factorial(n) for n in range(20)) > 88
    # The first bound is for |pi k_i| omitted at y>=40, the next for |k_i| at v>=32.
    assert Q(".36")*d*39*Q("2.5")/10**8 + Q(1, 6*40**3) < Q(4, 10**6)
    assert Q(".36")*d*9*Q("2.5")/(3*88) + Q(1, 8*32*5) < Q(".006")
    assert 3*Q(22, 7)/16*2*Q(".006")**2 < BETA*(INTERCEPT + 32*SLOPE)*(1-MEAN/32)


def radial_boxes(a, b, rho):
    xs, tbl = table(a, b)
    data, edges = [], [Q(0)]
    for stop, dv, vr, dy, yr in ((50000000, 850000, 85, 1800000, 150),
                                 (240000000, 340000, 270, 600000, 400),
                                 (32*UNIT, 850000, 85, 1800000, 150)):
        ys = list(grid(40*UNIT, dy, yr))
        vs = list(grid(stop, dv, vr, int(edges[-1]*UNIT)))
        assert ys[0] == 0 and ys[-1] == 40*UNIT
        for v0, v1 in zip(vs, vs[1:]):
            assert edges[-1] == Q(v0, UNIT) and v0 < v1
            data.append(signed(v0, v1, xs, tbl, ys, rho))
            edges.append(Q(v1, UNIT))
    assert edges[-1] == 32
    return edges, data


def main():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled.")
    assert 2*707106**2 < 10**12 < 2*707107**2
    a, b, rho = ROWS[2]
    assert (a, b, rho) == (5436152, 1346442, 5092)
    a, b = Q(a, 10**7), Q(b, 10**7)
    tails(a, b)
    U = Q(UPPER, 1000)
    assert INTERCEPT + Q(15, 4)*U*SLOPE <= 1 and Q(91, 2)*U <= MEAN
    assert ALPHA < Q(".22")*(1+Q(rho, 10000)**2)
    assert SLABS[0] == 64 and SLABS[-1] == UPPER and Q(".313")**2 <= U
    edges, data = radial_boxes(a, b, rho)
    print(len(data), "radial boxes", flush=True)
    for u0, u1 in zip(SLABS, SLABS[1:]):
        assert u0 < u1
        slab(edges, data, u0, u1)


if __name__ == "__main__":
    main()
