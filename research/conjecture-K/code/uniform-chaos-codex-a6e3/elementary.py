"""Exact constants for SYMMETRIC.md and the slice audit. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import comb, factorial


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def exp_lower(x):
    return sum(x**j/factorial(j) for j in range(5))


def elementary():
    require(-Q(4, 3) + Q(1, 2) + Q(3, 5) < 0, "integrated bracket decreases")
    k = (4-Q(4, 3)+Q(1, 4)+Q(1, 5))/12
    require(k == Q(187, 720) > Q(7, 27), "product tilt")
    s = Q(16, 9)
    target = Q(12, 19)
    require(exp_lower(s*Q(7, 27)) > 1/target, "large overlap")
    t = Q(2, 5)
    b = sum(comb(5, 2*j)*comb(2*j, j)*(t*t/4)**j for j in range(3))/(1+t)**5
    require(b == Q(825, 2401), "Hermite weight")
    require((s/5 + (1-s/5)*b)**2 < target**2*(1-t*t), "directional chord")
    require(target < Q(7, 11) and exp_lower(Q(5, 11)) > Q(11, 7), "comparison")
    print("PASS weighted elementary symmetric chaos, squared bound < 12/19")


def harmonic():
    for d, t in [(5, "1.5"), (6, "1.6"), (10, "1.7"), (15, "1.8"),
                 (30, "1.87"), (100, "1.91"), (200, "1.92"), (500, "1.93")]:
        t = Q(t)
        h = 1 - Q(216, 1000)*d/(t*d*d - 3)
        lower = exp_lower(1/(2*(t+Q(1, d))))
        require(h > 0 and Q(5407, 6561) < Q(7, 11)*h*lower, (d, t))
        print(f"PASS harmonic d >= {d}, n/d^2 <= {t}")


def slices():
    b = Q(21, 40)
    require(((1-b)*(3-b))**2 < 15*(4*b*b-1), "curvature discriminant")
    require(16 > (3*Q(9, 10)**2)**3 and Q(3, 2) > Q(6, 5)**2,
            "triangle estimate")
    require(Q(9, 10)*Q(99, 100)+Q(12, 100) > 1, "influence")
    require((Q(3, 4)-Q(1, 6))/6 < Q(1, 8), "resonance tail")
    print("PASS slice constants")


if __name__ == "__main__":
    elementary()
    harmonic()
    slices()
