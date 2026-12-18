#!/usr/bin/env python3
"""Exact scalar and finite-budget checks for the 0.742 XY theorem.

The cover generator is replayed in read-only mode. Lean checks the cover's
soundness. The older 0.7224 interval proof runs as a separate regression.
Standard Python 3 only. Polynomial coefficients start with degree zero.
"""
from fractions import Fraction as Q
from math import ceil, comb
from pathlib import Path
import subprocess
import sys

alpha = Q(9349, 10000)
pi0 = Q(31415926, 10000000)
abs_scale = Q(6366197, 10000000)


class Refined:
    """Parameters of QuantumXY.Refined and the finite mixture coin."""
    alpha = Q(9349, 10000)
    c, L = Q(695, 10000), Q(8065, 10000)
    gamma, target = Q(74201, 100000), Q(742, 1000)
    h0, t0, t1 = Q(152, 1000), Q(152, 1000), Q(-152, 1000)
    rho, delta = Q(555, 1000), Q(135, 1000)
    J, theta = 4 * (1 - c), 1 - delta
    prob = Q(1166017, 2**24)
    indices = range(270)
    loss = tuple(Q(2 * k * k, 1000000 + k * k) for k in indices)
    boost = tuple(Q(2000 * k, 1000000 + k * k) for k in indices)

    @staticmethod
    def unit_cost(s, t):
        return Refined.alpha * (1 + t) - 1 + s * (1 - t) / 4

    @staticmethod
    def charge(s, t):
        return s * Refined.unit_cost(s, t)

    @staticmethod
    def tau(y):
        return Refined.t0 + Refined.t1 * y

    @staticmethod
    def zz_cost(y):
        return (Refined.h0 * y + Refined.tau(y))**2 + Refined.h0**2 * y

    @staticmethod
    def zeta(y):
        return Refined.h0**2 / 2 + Refined.h0 * Refined.tau(y) / (1 + y)

    @staticmethod
    def zz_credit(y, q):
        # The affine shift is zero for this choice of h0, t0, t1.
        return 4 * Refined.h0**2 * q / (1 + y)

    @staticmethod
    def curve(t):
        t = Q(t)
        return abs_scale * (
            1 + t**2 / 3 + 4 * t**4 / 45 + 64 * t**6 / 1575
            + 256 * t**8 / 11025 + 16384 * t**10 / 1091475
        )

    @staticmethod
    def choose(value, fee, quadratic=0):
        # max returns the first maximizing index in ascending order.
        return max(Refined.indices, key=lambda k:
                   Refined.boost[k] * value - Refined.loss[k] * (fee + quadratic * Refined.loss[k]))


# Keep the original module-level API for the historical refinement.py replay.
c, A = Q(156, 1000), Q(6337, 10000)
L, rho, target = Q(746, 1000), Q(72241, 100000), Q(7224, 10000)
boost, loss = Q(96, 265), Q(18, 265)
small_boost, small_loss = Q(145, 433), Q(25, 433)
J, retain = 4 * (1 - c), 1 - 2 * loss
intercept, gradient = 2 * alpha - 2 + loss / 2, 2 - loss
small_intercept, small_gradient = 2 * alpha - 2 + small_loss / 2, 2 - small_loss
fixed = small_loss * (small_intercept + small_gradient / 2)
pad = Q(1, 1000)
roof = [Q(70237, 100000), Q(-193, 1000)]


def require(cond):
    if not cond:
        raise ArithmeticError("failed certificate")


def arctan_partial(q, n):
    return sum(Q((-1)**j, (2 * j + 1) * q**(2 * j + 1)) for j in range(n))


def poly(a):
    return a if isinstance(a, list) else [Q(a)]


def add(*args):
    ps = [poly(a) for a in args]
    out = [Q(0)] * max(map(len, ps))
    for p in ps:
        for i, x in enumerate(p):
            out[i] += x
    return out


def mul(*args):
    out = [Q(1)]
    for p in map(poly, args):
        old = out
        out = [Q(0)] * (len(old) + len(p) - 1)
        for i, x in enumerate(old):
            for j, y in enumerate(p):
                out[i + j] += x * y
    return out


def compose(p, q):
    out = [p[-1]]
    for x in reversed(p[:-1]):
        out = add(x, mul(q, out))
    return out


def split(bs):
    # de Casteljau subdivision at one half.
    a, b = [bs[0]], [bs[-1]]
    while len(bs) > 1:
        bs = [(x + y) / 2 for x, y in zip(bs, bs[1:])]
        a.append(bs[0])
        b.append(bs[-1])
    return a, b[::-1]


def check(label, p, left, right, floor, *, quiet=False):
    # Represent p(left+(right-left)*x) in the degree-n Bernstein basis.
    coeff = compose(p, [left, right - left])
    n = len(coeff) - 1
    bs = [sum(coeff[k] * Q(comb(i, k), comb(n, k)) for k in range(i + 1))
          for i in range(n + 1)]
    stack = [(bs, 0)]
    count, depth = 0, 0
    while stack:
        b, d = stack.pop()
        if min(b) >= floor:
            count += 1
            depth = max(depth, d)
        else:
            require(d < 24)
            stack.extend((v, d + 1) for v in split(b))
    if not quiet:
        print(f"{label} >= {floor} on [{left},{right}]  ({count} pieces, depth {depth})")


def charge(t, attenuation=loss):
    return alpha * (1 + t) - 1 + attenuation * (1 - t) / 4


# Numerator and positive denominator of the untruncated price plus L.
P = mul(4, [(1 - c) * alpha - rho, rho - L, L])
B2 = mul([2 * c - 2 * rho + L, -2 * L], [2 * c - 2 * rho + L, -2 * L])


def price(u):
    d = (1 - c) * alpha - rho * (1 - u) - L * u * (1 - u)
    return max(0, (2 * c - 2 * rho + L * (1 - 2 * u))**2 / (4 * d) - L)


def series(a_slope=Refined.alpha):
    a, h = pi0 / 4, []
    for k in range(8):
        h.extend([Q(0), a])
        a *= Q((2 * k + 1)**2, 4 * (k + 1) * (k + 2))
    return add(1, h, mul(-a_slope, [1, 1]))


def triangle():
    """One exact triplet witness for the equilateral triangle.

    The SDP has t = y = q = 1/2 at each endpoint. The signed lower bound
    uses the first eight coefficients, with the supporting point equal to t.
    """
    R = Refined
    t = y = q = Q(1, 2)
    p = (1 - R.c) * R.alpha * (1 + y)**2 - R.zz_cost(y) - R.gamma * (1 + y) - R.L * y
    b = 2 * (R.gamma - R.c) * (1 + y) - R.L * (1 - y)
    kappa = max(Q(1, 2), b**2 / (4 * p) - R.L)
    center = b / (2 * (R.L + kappa))
    scale = 4 * kappa / (1 + y)
    debt = scale * q - 4 * (R.c + 2 * R.zeta(y))
    credit = 2 * R.zz_credit(y, q)
    bids = [gain * R.curve(t) - 2 * (1 / q - 1) * R.charge(s, y)
            for s, gain in zip(R.loss, R.boost)]
    require(bids.index(max(bids)) == 269)
    score = max(bids)
    excess = sum(v * t**i for i, v in enumerate(series()))
    share = (25 - 18 * t) * q / (25 - 18 * y)
    require(share == Q(1, 2))
    cut = R.J * (1 - R.rho) * share * score / 2
    cash = R.J * R.theta * excess + cut
    debt -= cut
    spec = R.J * R.rho * score

    # At x = z = 1/3, the old covariance term alone leaves a deficit,
    # even with the ZZ credit, for these lower bounds and these constants.
    x = z = Q(1, 3)
    old = cash + credit * (1 - z) - debt * z + 2 * scale * (center * z - q * x)**2
    require(old < -Q(26, 1000))

    # Use the same witnesses on both ends. The lower bound is decreasing
    # in x, so use its upper limit and check the three affine corners.
    shift, strength = Q(0), Q(7, 20)
    for z, omega in ((0, 0), (1, 0), (1, 1)):
        x = Q(1 - z, 2) + omega
        triplet = (2 * shift * (center * z - q * x) - shift**2
                   + strength * (q + center - shift)**2 * (1 + z - 2 * x) / 4
                   - strength / (1 - strength) * (1 - q)**2 * (1 - z) / 4)
        require(cash + spec * omega + credit * (1 - z) + 2 * scale * triplet > debt * z)
    print("Triangle triplet witness passed all three corners")


def verify():
    R = Refined
    require(0 < R.c < 1 and 0 < R.rho < 1 and 0 < R.theta < 1)
    require(0 < R.alpha - R.delta / 4 < 1 and R.alpha <= alpha)
    require(0 < R.zeta(1) <= R.zeta(0) <= R.c / 2)
    require(R.h0 == R.t0 == -R.t1 and 4 * R.h0**2 == Q(92416, 1000000))
    require(R.gamma - R.target == Q(1, 100000))
    require(R.target - Q(7401, 10000) == Q(19, 10000))
    require(R.target - Q(7350, 10000) == Q(70, 10000))
    require(R.target - Q(7336, 10000) == Q(84, 10000))
    require(R.delta * (R.alpha - Q(1, 2)) >= R.theta * (1 - R.alpha))
    require(R.target - Q(7301, 10000) == Q(119, 10000))
    require(R.target - Q(7224, 10000) == Q(196, 10000))
    require(R.target - Q(7210, 10000) == Q(210, 10000))
    require(R.target - Q(5, 7) == Q(1940, 70000))
    require(R.target - Q(6851, 10000) == Q(569, 10000))
    for k in R.indices:
        a, b = R.loss[k], R.boost[k]
        require(0 <= a <= R.delta and 0 <= b <= 1)
        require((1 - a)**2 + b**2 == 1)
        if k:
            # At the boundary between two adjacent profiles use the lower index.
            slope = (b - R.boost[k - 1]) / (a - R.loss[k - 1])
            require(R.choose(Q(1), slope) == k - 1)
            # Exercise the actual quadratic fee as well. This shift keeps
            # entries k-1 and k tied while lowering every other bid.
            fee = slope - a - R.loss[k - 1]
            require(R.choose(Q(1), fee, Q(1)) == k - 1)
    require(R.choose(Q(0), Q(0)) == 0 and R.choose(Q(1), Q(0)) == 269)
    require(Q(2 * 270 * 270, 1000000 + 270 * 270) > R.delta)

    # SmallRow.lean uses k = 200 for a low dual value at the second endpoint.
    # A nonpositive second charge remains nonpositive at zero probability.
    s = R.loss[200]
    require(s == Q(1, 13) and R.boost[200] == Q(5, 13))
    require(R.charge(s, 1) / Q(4, 10) <= Q(17, 100))
    require(R.charge(s, Q(5, 100)) <= 0 and R.charge(s, Q(3, 10)) >= Q(17, 1000))
    require(abs_scale >= Q(63, 100))
    require(R.boost[200] * Q(63, 100) - Q(17, 100) + 2 * Q(17, 1000) >= Q(1, 10))

    # Machin's formula. Even length is lower, odd length is upper.
    require(0 < pi0 < 16 * arctan_partial(5, 8) - 4 * arctan_partial(239, 3))
    require((16 * arctan_partial(5, 9) - 4 * arctan_partial(239, 2)) * abs_scale < 2)
    check("Gaussian surplus", series(), Q(0), Q(1), Q(0))
    check("Legacy Gaussian surplus", series(alpha), Q(0), Q(1), Q(0), quiet=True)
    increment = Q(1)
    for k, expected in enumerate((Q(1, 3), Q(4, 45), Q(64, 1575), Q(256, 11025), Q(16384, 1091475))):
        diff = increment / ((2 * k + 1) * (2 * k + 3))
        require(diff == expected)
        increment += diff
    require(R.J * R.theta == Q(321953, 100000))
    require(R.J * R.theta * (1 - R.alpha) == Q(209591403, 1000000000))
    require(R.J * (1 - R.rho) == Q(165629, 100000))
    require(R.J * R.rho == Q(206571, 100000))

    # K(y) = max(1/2, B(y)^2/(4P(y))-L) lies in [1/2, L].
    zz_poly = add(mul([R.t0, R.h0 + R.t1], [R.t0, R.h0 + R.t1]), [Q(0), R.h0**2])
    p = add(mul((1 - R.c) * R.alpha, [1, 2, 1]), mul(-1, zz_poly), [-R.gamma, -R.gamma - R.L])
    b = add(mul(2 * (R.gamma - R.c), [1, 1]), [-R.L, R.L])
    require(R.L >= Q(1, 2))
    # Integer Bernstein data used in StarBounds.lean. The middle coefficient
    # of the polar form is half the linear coefficient of the diagonal.
    require([20 * 10**6 * v for v in p] == [2096209, 2 * 1682349, 17398489])
    require([10**6 * v for v in b] == [538520, 2151520])
    require(4 * R.zeta(0) == Q(138624, 10**6))
    require(8 * R.zeta(1) == Q(138624 - 46208, 10**6))
    check("Vertex denominator", p, Q(0), Q(1), Q(2096209, 20 * 10**6))
    check("Vertex cap", add(mul(8 * R.L, p), mul(-1, b, b)), Q(0), Q(1), Q(0))

    triangle()

    # The residual enters twice. The cover remainder costs 800000/4,
    # and transferring the score costs 2 delta on the partial-pair branch.
    eps, residual = Q(1, 10**22), Q(3, 2 * 10**11)
    require(2 * eps < residual**2)
    error = (1 - R.c) * R.alpha * eps + (200000 + 2 * R.delta * (1 - R.c)) * residual
    reserve = Q(1, 10**6)
    require(error + reserve < R.gamma - R.target)
    require((1 - R.c) * R.alpha * (1 - eps) + R.c >= R.target + reserve)

    # Direction quantization, two endpoints, finite tickets, then two moments.
    radius, grid = Q(1, 10**9), Q(1, 10**20)
    require(4 * radius + 6 * grid / radius <= Q(1, 10**8))
    moment = Q(1, 10**7)
    require(Q(2, 10**8) + 2 * grid <= moment)
    require(R.prob * 2**24 == ceil(R.c * 2**24))
    require(0 <= R.prob - R.c < Q(1, 2**24))
    mixture = 3 * (R.prob - R.c) + (1 - R.c) * 2 * moment
    padding = 3 * (1 + R.target) / 10**8
    require(mixture == Q(44787499, 163840000000000) and mixture < reserve / 2)
    require(padding == Q(52260, 10**12) and padding < reserve / 2)
    print("PASS  0.742 menu, ZZ credit, Gaussian moments, vertex bounds and finite error budget", flush=True)


def legacy():
    print("Historical 0.7224 comparison only")
    check("Legacy vertex denominator", P, Q(0), Q(1, 2), Q(1, 4))
    check("Legacy uniform price", add(mul(P, A + L), mul(-1, B2)), Q(0), Q(1, 2), Q(0))
    check("Legacy affine price", add(mul(P, add(roof, L)), mul(-1, B2)), Q(0), Q(1, 2), Q(0))
    require(roof[0] + roof[1] / 2 > 0 and 0 < small_loss < loss)
    for attenuation, gain in ((loss, boost), (small_loss, small_boost)):
        require(0 < gain and (1 - attenuation)**2 + gain**2 == 1)
    from refinement import verify_refinement
    verify_refinement()


if __name__ == "__main__":
    verify()
    subprocess.run([sys.executable, str(Path(__file__).with_name("cover.py")), "--check"],
                   check=True)
    legacy()
