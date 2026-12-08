"""Exact checks for the examples in HOLOMORPHIC.md, §§6–7 (#1174, codex-4db8).

Compute second-order Taylor coefficients at (z,w,a,b)=(1,1,1,0) in
the Gaussian integers using pairs. No numerical differentiation.
"""

from fractions import Fraction as Q
from math import factorial


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def add(*terms):
    out = {}
    for term in terms:
        for index, (a, b) in term.items():
            x, y = out.get(index, (0, 0))
            out[index] = (x+a, y+b)
    return out


def mul(*terms):
    out = {(): (1, 0)}
    for term in terms:
        new = {}
        for i, (a, b) in out.items():
            for j, (c, d) in term.items():
                if len(i)+len(j) <= 2:
                    k = tuple(sorted(i+j))
                    x, y = new.get(k, (0, 0))
                    new[k] = (x+a*c-b*d, y+a*d+b*c)
        out = new
    return out


def check_hessian(d):
    def var(i, sign=1):
        return {(): (int(i != 3), 0), (i,): (1, 0), (4+i,): (0, sign)}

    z, w, a, b = map(var, range(4))
    p = add(mul(b, z), mul({(): (-1, 0)}, a, w))
    q = add(mul(a, var(0, -1)), mul(b, var(1, -1)))
    poly = add(mul(*([a]*(d-4)), p, q), mul(*([a]*d)), mul(*([b]*d)))
    ix = range(8)
    hess = [[(1+int(i == j))*poly.get(tuple(sorted((i, j))), (0, 0))[0]
             for j in ix] for i in ix]
    h, k = d-2, d*(d-1)-(d-2)*(d-3)
    real = [[0, -1, -h, 2], [-1, 0, -h, -2], [-h, -h, k, 0], [2, -2, 0, 2]]
    imag = [[0, -1, -h, 0], [-1, 0, h, 0], [-h, h, -k, 0], [0, 0, 0, -2]]
    check(hess == [r+[0]*4 for r in real]+[[0]*4+r for r in imag], "Hessian")
    check(sum(hess[i][j]*hess[j][l]*hess[l][i]
              for i in ix for j in ix for l in ix) == 72, "trace of cube")


if __name__ == "__main__":
    for d in range(4, 33):
        check_hessian(d)
    lower = sum(Q(3, 2)**i/factorial(i) for i in range(4))
    check(lower == Q(67, 16) and 2-3/(lower-1) > 1, "tilt obstruction")
    print("PASS: real Hessians and cubic traces for degrees 4–32, exponential lower bound")
