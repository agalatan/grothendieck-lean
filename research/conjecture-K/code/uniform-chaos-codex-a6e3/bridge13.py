"""Exact algebra in BRIDGE.md. Agent-ID: codex-a6e3.

Run python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/bridge13.py
"""

from fractions import Fraction as Q
from math import comb, factorial


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def product(f, g):
    out = {}
    for (i, j), a in f.items():
        for (k, l), b in g.items():
            idx = (i + k, j + l)
            out[idx] = out.get(idx, 0) + a * b
    return {k: a for k, a in out.items() if a}


def crossings():
    a = {(2, 0): 1, (1, 1): 2, (0, 2): 2, (0, 0): -3}
    b = {(1, 1): 2, (0, 2): 1}
    f = product(a, a)
    for k, val in product(b, b).items():
        f[k] -= 2 * val
    require({k: v for k, v in f.items() if v} == {
        (4, 0): 1, (3, 1): 4, (0, 4): 2, (2, 0): -6,
        (1, 1): -12, (0, 2): -12, (0, 0): 9,
    }, "Hermite factorization")
    norm = factorial(4) + 4**2 * factorial(3) + 2**2 * factorial(4)
    require(norm == 216, "quartic norm")
    for xx, xy, yy in [(Q(3), Q(0), Q(0)), (Q(3, 5), -Q(6, 5), Q(12, 5))]:
        require(xx * yy == xy**2 and xx + 2 * xy + 2 * yy == 3
                and 2 * xy + yy == 0, "intersection")
        pxx, pxy, pyy = 12 * (xx - 1) + 24 * xy, 12 * (xx - 1), 24 * (yy - 1)
        t2 = (pxx**2 + 2 * pxy**2 + pyy**2) / (12 * norm)
        t3 = (24**2 * (xx + 2 * xy + yy + 3 * xx) + 48**2 * yy) / (24 * norm)
        require(t2 == Q(8, 9) and t3 == Q(4, 3), "energies")
        require(t3 == (4 * xx + 2 * xy + 5 * yy) / 9, "third-energy form")

    # Solve the lower triangular system for the values of Pi_{2m} H^2.
    tau = [Q(0), Q(0), Q(8, 9), Q(4, 3), Q(1)]
    coeff = []
    for m in range(5):
        partial = sum(Q(comb(m, i), comb(4, i)) * coeff[i] for i in range(m))
        coeff.append((tau[4 - m] - partial) * comb(4, m))
    require(coeff == [1, Q(4, 3), -Q(14, 3), Q(4, 3), 1], "Q coefficients")
    factored = product({(0, 0): 1, (1, 0): -2, (2, 0): 1},
                       {(0, 0): 1, (1, 0): Q(10, 3), (2, 0): 1})
    require(factored == {(i, 0): a for i, a in enumerate(coeff)}, "double zero")
    r = [(1 - Q(i, 4)) * a for i, a in enumerate(coeff)]
    require(r == [1, 1, -Q(7, 3), Q(1, 3), 0], "R coefficients")
    require(coeff[1] - 1 == Q(1, 3) > 0 and r[1] > 0, "initial slopes")
    print("PASS crossing energies, generating polynomials and initial slopes")


def cubic():
    for xx in [Q(0), Q(3)]:
        tau, tau2 = (xx - 1)**2 / 2, xx
        require(1 - tau == tau - tau2 == (Q(1, 2) if xx == 0 else -1),
                "cubic signs")
    require(1 + Q(3, 2) > 2, "exponential lower bound")
    # pi > 3 by the inscribed regular hexagon.
    require(3**2 > 2**2 * 2 and Q(5, 2)**2 / 2 < (5 * Q(3, 8))**2,
            "phase at 5/2")
    require(comb(6, 4) == 15 and comb(6, 3) // 2 == 10 and factorial(6) == 720,
            "sixth moment coefficients")
    print("PASS cubic endpoint, quadratic phase and Taylor coefficients")


if __name__ == "__main__":
    crossings()
    cubic()
