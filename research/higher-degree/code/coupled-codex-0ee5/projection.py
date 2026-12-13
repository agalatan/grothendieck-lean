# research/higher-degree/code/coupled-codex-0ee5/projection.py
"""Envelope for the conditional folded-normal difference. codex-0ee5, #1363."""

from flint import arb as R, fmpq as Q, ctx
from math import erf, hypot, sqrt

RHO, FEE = Q(123, 1000), Q(2776, 10**6)
CURVE = [Q(k, 10**7) for k in (73424, 102460, 189825, 213122, 329230, 0, 1069371)]
KNOTS = [Q(i, 20) for i in range(1, 8)]
START = Q(1978, 10000)


MODES = (None,)


def weights(lam, mode):
    """Coefficients of the imaginary, real, holomorphic, linear and visible terms."""
    require(mode is None)
    return (
        Q(1),
        lam / (lam + 2 * RHO),
        lam / (lam + RHO),
        1 / (3 + 2 * RHO / lam),
        Q(0),
        FEE,
    )


def require(cond):
    if not cond:
        raise ArithmeticError("projection certificate rejected")


def major(x):
    return START * x * x - sum(
        d * max(Q(0), x - t) ** 2 for d, t in zip(CURVE, KNOTS, strict=True)
    )


def peak(i):
    if i == 0:
        return R(0)
    # Binary floats merely propose a bracket around the unique critical point.
    u = i / 1000
    a, b, c = (sqrt(2) * s for s in (1 + u, abs(1 - u), hypot(1, u)))
    l, h = 0, 30
    for _ in range(40):
        t = (l + h) / 2
        if erf(t / a) + (erf(t / b) if b else 1) > 2 * erf(t / c):
            l = t
        else:
            h = t
    k = round(l * 10**8)
    x = R(i) / 1000
    y = R(k) / 10**8
    root = R(2).sqrt()
    p = (2 / R.pi()).sqrt()

    def f(z, derivative):
        def g(s):
            if s == 0:
                return R(1) if derivative else z
            a = z / (root * s)
            return a.erf() if derivative else z * a.erf() + p * s * (-a * a).exp()

        return (g(1 + x) + g(abs(1 - x))) / 2 - g((1 + x * x).sqrt())

    d = R(1) / 10**7
    require(y > d and f(y - d, True) > 0 and f(y + d, True) < 0)
    return R.pi() / (2 * root) * (f(y, False) + d)


def check():
    with ctx.workprec(128):
        require(all(d >= 0 for d in CURVE) and sum(CURVE) <= START)
        require(major(Q(3)) > Q(1, 5))
        require(R.pi().sqrt() / 2 < 1 and (R(1).exp()) > R(5) / 2)
        for i in range(3001):
            require(peak(i) < R(major(Q(i, 1000)) + Q(3, 10**7)))
        s = (R(88) / 1000).sqrt()
        a, b = R(START), R(1) / 10**6
        for d, t in zip(CURVE, KNOTS, strict=True):
            z = R(t) / s
            tail = (z / R(2).sqrt()).erfc()
            a -= R(d) * tail
            b += R(d * t) * (
                s * (2 / R.pi()).sqrt() * (-(z * z) / 2).exp() - R(t) * tail
            )
        require(a < R(RHO) and b < R(FEE))
        print("Projection prices", a, b, flush=True)


if __name__ == "__main__":
    check()
