#!/usr/bin/env python3
"""Certified radial Schur complements for P14. #1273, codex-4db8."""
from math import factorial
from flint import arb as R, arb_mat as Mat, arb_series as Series, ctx

ctx.prec = 140
order = 10
ctx.cap = order+1
eps, eta = R(4)/5, R(341)/2500
ta, tb, target = R("0.824892"), R("0.834936"), R(1000)/1403
# D coefficients in thousandths. Each conclusion is q > constant + r*A + s*B
# or r*A+s*B < 1 (last two rows), with all three variables squared norms.
rows = [
    ((504, 124, 5, 50), ("0.0225", "0.115", "1.068")),
    ((493, 126, 5, 88), ("0.0215", "0.211", "1.111")),
    ((455, 145, 5, 133), ("0.0173", "0.348", "1.190")),
    ((440, 150, 7, 160), ("0.0106", "0.464", "1.286")),
    ((480, 175, 3, 208), ("-0.022", "0.937", "1.996")),
    ((560, 185, 2, 255), ("-0.102", "1.935", "3.573")),
    ((772, 219, 1, 358), (None, "12.47", "20.19")),
    ((1020, 166, 4, 206), (None, "11.24", "22.11")),
]


def need(ok, what):
    if not ok:
        raise ArithmeticError(what)


def moments(r, g, j, s):
    # Taylor integration in x = sqrt(T). All rows have s>0.
    def jets(x):
        X = Series([x, R(1)])
        T = X*X
        phi = r+T*(g+j*T)
        f = 2*X*(-T).exp()/(s*s+T*phi*phi).sqrt()
        for _ in range(6):
            yield f
            f *= T

    total = [R(0) for _ in range(6)]
    h = R(1)/256
    weights = [2*h**(k+1)/(k+1) for k in range(order+1)]
    for i in range(1024):
        x = (2*i+1)*h
        for n, (mid, box) in enumerate(zip(jets(x), jets(x+R(0, h)))):
            total[n] += sum(mid[k]*weights[k] for k in range(0, order, 2))
            total[n] += box[order]*weights[order]
    need(r*8 > 1, "tail denominator")
    for n in range(6):
        tail = R(-64).exp()*factorial(n)*sum(R(64)**k/factorial(k) for k in range(n+1))
        total[n] += R(0).union(tail)
        need(total[n].rad() < R("1e-10"), "integration width")
    return total


def certify(params, claim):
    r, g, j, s = [R(k)/1000 for k in params]
    m = moments(r, g, j, s)
    mean = (s*s*m[0]+r*r*m[1]+2*r*g*m[2]+(g*g+2*r*j)*m[3]+2*g*j*m[4]+j*j*m[5])

    def gram(freq, raw):
        polynomials = [[R(x)/R(d).sqrt() for x in coeffs] for coeffs, d in raw]

        def entry(a, b):
            return sum(x*y*m[freq+i+k] for i, x in enumerate(a) for k, y in enumerate(b))

        G = [[entry(a, b) for b in polynomials] for a in polynomials]
        need(all(eta*row[i] < 1 for i, row in enumerate(G)), "quintic cost")
        return G

    G0 = gram(0, [([1], 1), ([-1, 1], 1), ([2, -4, 1], 4)])
    G1 = gram(1, [([1], 1), ([-2, 1], 2), ([6, -6, 1], 12)])
    G2 = gram(2, [([1], 2), ([-3, 1], 6)])
    for d in (3, 4, 5):
        gram(d, [([1], factorial(d))])

    def cost(G, diag, i):
        n = len(diag)
        M = Mat([row[:n] for row in G[:n]]).inv()
        for k, x in enumerate(diag):
            M[k, k] += x
        for k in range(1, n+1):
            need(Mat([[M[i, j] for j in range(k)] for i in range(k)]).det() > 0,
                 "positive Schur complement")
        return 1/M.inv()[i, i]

    H = cost(G1, [0, eps, -eta], 0)
    Q = cost(G0, [0, eta], 0)
    A = cost(G0, [1, 0, eta], 1)
    B = cost(G2, [0, eta], 0)
    need(cost(G1, [0, eta], 0) > eps and cost(G1, [1, 0, eta], 1) > eps,
         "odd cubics")
    low = mean+((1-H)*ta**2).max((1-H)*tb**2)-target
    const, x, y = claim
    if const is None:
        need(Q > eps and low > 0, "remote sign")
        scale = low
    else:
        need(Q < eps and low+R(const)*(eps-Q) < 0, "affine intercept")
        scale = eps-Q
    need(A-eps > R(x)*scale and B-eps > R(y)*scale, "mixed coefficients")
    print(params, "pass", claim, flush=True)


if __name__ == "__main__":
    for row in rows:
        certify(*row)
