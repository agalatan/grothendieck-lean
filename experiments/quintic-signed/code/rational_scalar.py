from fractions import Fraction as Q
import pooled_prices as p

MU_UP = Q(".88622692545277")


def certify_mean():
    def atan(x):
        terms = [(-1) ** n * x ** (2 * n + 1) / (2 * n + 1) for n in range(15)]
        return sum(terms[:14]), sum(terms)

    lo, hi = atan(Q(1, 5))
    lo2, hi2 = atan(Q(1, 239))
    # Machin's pi/4 = 4 atan(1/5)-atan(1/239).
    p.checked(4 * hi - lo2 < MU_UP**2, "upper Gaussian mean")


def cubic(lam, c, A, B):
    a = lam * lam * A
    b = lam * lam * B
    d = 1 / ((1 + c * a) ** 2 * (1 + c * b) ** 2)
    # L=x⁴−d(x−a)²(x−b)². L/(1+cx) is a cubic polynomial.
    q = (a * b) ** 2, -2 * a * b * (a + b), a * a + 4 * a * b + b * b, -2 * (a + b), 1
    numer = [-d * z for z in q]
    numer[4] += 1
    H = [numer[0]]
    for i in range(1, 4):
        H.append(numer[i] - c * H[i - 1])
    if numer[4] != c * H[-1]:
        raise ArithmeticError("Hermite identity")
    p = [1, Q(1, 2), Q(-1, 16), Q(1, 96)]
    return tuple(
        lam ** (2 * i) * (v - Q(5, 3072) * h) for i, (v, h) in enumerate(zip(p, H))
    )
