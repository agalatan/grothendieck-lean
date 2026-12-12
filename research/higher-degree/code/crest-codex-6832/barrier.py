# research/higher-degree/code/crest-codex-6832/barrier.py
"""Scalar obstruction up to degree-five weight .82628. Agent-ID: codex-6832, #1384."""

from functools import lru_cache

from flint import acb, arb as R, ctx, fmpq as Q


def require(ok):
    if not ok:
        raise ArithmeticError("barrier check failed")


ORDER = 26
BOUND = 10**8


def integrand(r, y, check=False):
    # y is the angle in units of pi/2. For complex boxes bound the
    # exponential and integrate erf along the straight segment from zero.
    t = r * r
    p = (t - 2) / ROOT
    q = (t * t - 6 * t + 6) / R(12).sqrt()
    L = r * (4114 + 994 * p + 69 * q) / 1000
    a = 1 + (65 * (t - 1) + 40 * t / ROOT) / 1000
    b = 1 + (65 * (t - 1) - 40 * t / ROOT) / 1000
    angle = y * HALF
    x, z = angle.cos(), angle.sin()
    ax, bz = a * x, b * z
    den = ax * ax + bz * bz
    if check and not den.real > 0:
        return False
    s = den.sqrt()
    m = L * x / s
    if check:
        exp = (-(m * m).real).exp()
        erf = 2 * abs(m) * exp.max(R(1)) / PI.sqrt()
    else:
        exp, erf = (-(m * m)).exp(), m.erf()
    d = 2 * r * (-t).exp()
    h = d * HALF * x * erf * r
    j = d * PI.sqrt() / 2 * exp / s
    c = j * (ax * x + bz * z)
    vals = (h, p * h, q * h, c, (t - 1) * c, t * j * (ax * x - bz * z) / ROOT)
    if check:
        return all(abs(v) < BOUND for v in vals)
    return vals


def box(a, b):
    # Enclose the Bernstein ellipse of parameter 3, including its interior.
    return acb(R((a + b) / 2, (b - a) * 5 / 6), R(0, (b - a) * 2 / 3))


@lru_cache(None)
def rule(a, b):
    return [((a + b + (b - a) * x) / 2, w * (b - a) / 2) for x, w in GAUSS]


def panels(a, b, c, d, depth=0):
    require(depth < 28)
    if integrand(box(a, b), box(c, d), True):
        yield a, b, c, d
    elif b - a >= 6 * (d - c):
        m = (a + b) / 2
        yield from panels(a, m, c, d, depth + 1)
        yield from panels(m, b, c, d, depth + 1)
    else:
        m = (c + d) / 2
        yield from panels(a, b, c, m, depth + 1)
        yield from panels(a, b, m, d, depth + 1)


def main():
    global ROOT, PI, HALF, GAUSS
    ctx.prec = 112
    PI = R.pi()
    HALF, ROOT = PI / 2, R(2).sqrt()
    GAUSS = [R.legendre_p_root(ORDER, k, weight=True) for k in range(ORDER)]
    mesh = list(panels(Q(0), Q(6), Q(0), Q(1)))
    print("Panels", len(mesh), flush=True)
    total = [R(0) for _ in range(6)]
    for a, b, c, d in mesh:
        for r, u in rule(a, b):
            for y, v in rule(c, d):
                w = u * v
                for i, val in enumerate(integrand(r, y)):
                    total[i] += w * val
    error = 6 * 12 * R(BOUND) / 3**(2 * ORDER)
    tail = 2 * R(36**3 + 3 * 36**2 + 6 * 36 + 6) * R(-36).exp()
    require(error + tail < R(3) / 10**11)
    t, z, s, u, v, h = [x + R(0, error + tail) for x in total]
    print("Coefficients", t, z, s, u, v, h)
    # A supporting inequality for independent nonnegative coefficients.
    c0, c3, c5 = [Q(n, 10**9) for n in (718504263, 7197125, 378862)]
    require(t * t > R(c0))
    require(z * z - u * u < R(c3))
    require(v * v + h * h - s * s < R(c5))
    require(c0 - c3 * Q(793993, 10**6) - c5 * Q(829312, 10**7) > Q(1000, 1403))
    for w in [Q(0), Q(608, 1000), Q(82628, 100000)]:
        value = t * t + R(Q(7564, 10000) + w * Q(436, 10000)) * (u * u - z * z)
        value += R(w * Q(1364, 10000)) * (s * s - v * v - h * h)
        print("Weight", w, "payoff", value)
        require(value > R(7127583767) / 10**10 > R(1000) / 1403)
        if w == Q(608, 1000):
            require(value > R(71283815) / 10**8 > R(10**6) / 1402843)
    print("PASS")


if __name__ == "__main__":
    main()
