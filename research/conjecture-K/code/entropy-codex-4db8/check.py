"""Exact coefficient checks for the disk identities. Agent-ID: codex-4db8, #1196.

The analytic arguments in ENTROPY.md, ENTROPY_STABILITY.md and
SQUARED_TAILS.md apply without a cutoff. This checks their algebra with
rational arithmetic, including mixed-weight examples via Wick multiplication.
"""
from fractions import Fraction as Q
from itertools import product
from math import comb, factorial, prod


def require(cond, detail):
    if not cond:
        raise ArithmeticError(detail)


def grade(a, weights):
    return sum(k*w for k, w in zip(a, weights))


def square(p, weights, r):
    # Output in the basis h_alpha(z; r^w). The contraction coefficients
    # follow from multiplying the two monic generating functions.
    result = {}
    for a, x in p.items():
        for b, y in p.items():
            for cuts in product(*(range(min(u, v)+1) for u, v in zip(a, b))):
                index = tuple(u+v-2*k for u, v, k in zip(a, b, cuts))
                c = prod(comb(u, k)*comb(v, k)*factorial(k)
                         for u, v, k in zip(a, b, cuts))
                result[index] = result.get(index, 0) + x*y*c*r**grade(cuts, weights)
    return result


def norm2(a):
    return prod(factorial(k) for k in a)


def modes(p, weights):
    d, = {grade(a, weights) for a in p}
    zero = (0,)*len(weights)
    j = square(p, weights, Q(1))
    variance = j[zero]
    cumulant = sum(x*x*norm2(a) for a, x in j.items())-3*variance**2
    mass = 0
    for a, x in j.items():
        k = grade(a, weights)
        if 0 < k < 2*d:
            mass += Q((2*d-k)*x*x*norm2(a), 4)
    require(mass == d*cumulant/6, "integrated mass")
    for r in [Q(1, 5), Q(3, 5), Q(1)]:
        actual = {zero: -d*variance*r**(d-1)}
        for i, w in enumerate(weights):
            dp = {a[:i]+(a[i]-1,)+a[i+1:]: a[i]*x for a, x in p.items() if a[i]}
            for a, x in square(dp, weights, r).items():
                actual[a] = actual.get(a, 0) + w*r**(w-1)*x
        for a in j.keys() | actual.keys():
            k = grade(a, weights)
            expected = 0
            if 0 < k < 2*d:
                require(k % 2 == 0, "weight parity")
                expected = Q(2*d-k, 2)*r**(d-1-k//2)*j[a]
            require(expected == actual.get(a, 0), (r, a, expected))


for degree in [1, 2, 3, 5, 6, 11]:
    modes({(degree,): 1}, (1,))
modes({(5, 0, 0, 0): 2, (1, 2, 0, 0): -3, (0, 1, 1, 0): 5,
       (2, 0, 1, 0): 7, (0, 0, 0, 1): 1}, (1, 2, 3, 5))
modes({(2, 1, 0): 1, (0, 0, 2): -2, (0, 3, 0): 4}, (2, 2, 3))
print("Wick products, weighted derivative squares, angular exponents and fourth cumulant OK")

# (d/dy)^2 y^2/(Hy+e) has numerator 2(Hy+e)^2-4Hy(Hy+e)+2(Hy)^2.
require([2, 4-4, 2-4+2] == [2, 0, 0], "entropy derivative")
require(4*Q(1, 2)*Q(1, 2) == 1, "radial factor and planar kernel mass divided by pi")
require(Q(1, 2)*Q(1, 4)*Q(1, 6) == Q(1, 48), "stability lower factor")
require(Q(1, 2)*2*Q(1, 6) == Q(1, 6), "stability upper factor")
require(Q(2, 7) < 1 and Q(3, 64) < Q(1, 2), "projective chart")
require(Q(1, 2*8**2) == Q(1, 128) and 2*128*4 == 1024, "projective factors")
require(Q(1, 2)-Q(2, 3)+Q(1, 4) == Q(1, 12), "squared tail mass")
for q, v in product([Q(0), Q(2, 5), Q(9, 10)], [Q(1, 3), Q(1), Q(3)]):
    for sign in (-1, 1):
        require((1+v*v)*(1+sign*q) + v*v*(1-sign*q) == 1+sign*q+2*v*v,
                "noise convolution")
    den = (1+2*v*v)**2-q*q
    laplace_sq = v*v/(1+v*v)*4*v**4/den
    require(laplace_sq/(4*v**3)**2 == 1/(4*(1+v*v)*den), "Laplace constant")
print("Entropy, projective stability and Gaussian smoothing constants OK")
