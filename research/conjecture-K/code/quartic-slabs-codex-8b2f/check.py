"""Exact minimum for checkNearGauss4QSlabs with the present constants and tables.

Run python3 -IBO research/conjecture-K/code/quartic-slabs-codex-8b2f/check.py.
Agent-ID: codex-8b2f. The seven JSON rows give the upper bound. For the lower
bound, every admissible u interval contains u = 12/25. For each successive
pair (L, R) in CAPS, a row starting at or before L and ending at or after R
has at least the four factors required at (L, R). Its two positive polynomial
values at u are bounded below by the floors of the required square roots at L,
since both radicands decrease with the left endpoint. Every term of the
remainder is nondecreasing in these six nonnegative inputs at this u.
Even these lower estimates violate the main inequality for every legal rho4.
Thus after i rows the right endpoint is below CAPS[i] for i = 1,...,6.

This checks the q partition only, for the formulas in Chaos/Fourth/NearGaussCheck.lean.
"""

import json
from fractions import Fraction as Q
from math import comb, isqrt
from pathlib import Path


DATA = Path(__file__).resolve().parents[4] / "janson-chaos/data/fourth-chaos/near_gauss.json"
END = 76924
CAPS = (0, 54000, 68500, 73600, 75640, 76500, 76900)
RHOS = tuple(r for r in range(1, 361) if 360 % r == 0)
C_LO, C_HI, M10 = 79788456, 79788457, 2578


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def min_factors(left, right):
    # Least positive integer x with d*x^2 >= a for positive a,d.
    def ceil_root(a, d):
        return 1 + isqrt((a - 1) // d)

    return (ceil_root(400000 * (100000 - left), 1), ceil_root(400000 * right, 3),
            ceil_root(100000 * (100000 - left), 72), ceil_root(100000 * right, 240))


def radicands(left, u):
    t2 = (1 - u*u)**2
    return (100000 * ((100000 - 4*left)*t2 + 1200000*u*u),
            Q(400000, 3) * ((300000 - 2*left)*t2 + 800000*u*u))


def margin(data, u, factors, rho, b, ut2, m10=M10):
    """Evaluate nearGauss4M10 * drift - 10 * remainder, with b = pN2(u)."""
    u2, u6, mf, cf = factors
    t, w = 1 - u*u, 2*u
    n = {2: u2*t, 4: 163300*w, 6: u6*t}
    ut4 = 1968*n[2] + 5028*n[4] + 13695*n[6]
    p2 = 0
    for j in n:
        for k in n:
            jk = f"{j},{k}"
            p2 += (100000*data["triA"][jk]*ut2 + 274*data["triD"][jk]*ut4) * n[j]*n[k]
            for ell in n:
                c_abs = abs(data["env"][f"{k},{ell}"][2])
                cub = data["contrUb1000"].get(f"{j},{k},{ell}", 0)
                p2 += 100000 * c_abs * cub * n[ell]*n[j]*n[k]

    m, c = mf*t, cf*t
    p6 = (2073600*10**5*m*m*w + 1008000*10**10*m*w*w
          + 15552000*10**5*m*w*c + 373248000*m*c*c
          + 2419200*10**10*w*w*c + 72576000*10**5*w*c*c
          + 829440000*c**3 + 345600*m*m*b + 21600*10**10*w*w*b
          + 15552000*c*c*b + 49766400*m*m*c
          + 31680*(90*rho)*10**5*w*c*m + 1760*(1440//rho)*10**5*w*c*b)
    drift = C_LO * 72 * 10**22 * (3 - 2*u*u + 3*u**4) * (1 + u*u)
    return m10*drift - 10*(200000*C_HI*p6 + 81*p2)


def bernstein(values):
    """From f(0),...,f(n) recover degree-n Bernstein coefficients on [0,1]."""
    n = len(values) - 1
    power = [0] * (n + 1)
    basis = [Q(1)]
    for k in range(n + 1):
        # Newton series in binomial(x,k), with coefficient Delta^k f(0).
        for i, a in enumerate(basis):
            power[i] += a * values[0]
        basis = [(a - k*b) / (k + 1) for a, b in zip([0] + basis, basis + [0])]
        values = [b - a for a, b in zip(values, values[1:])]
    return [sum(Q(comb(i, j), comb(n, j)) * power[j] for j in range(i + 1))
            for i in range(n + 1)]


def positive(coeffs, depth=6):
    if min(coeffs) > 0:
        return True
    if not depth or min(coeffs[0], coeffs[-1]) <= 0:
        return False
    left, right = [], []
    while coeffs:
        left.append(coeffs[0])
        right.append(coeffs[-1])
        coeffs = [(a + b)/2 for a, b in zip(coeffs, coeffs[1:])]
    return positive(left, depth - 1) and positive(right[::-1], depth - 1)


def check_seven(data):
    rows = data["qSlabs"]
    require(len(rows) == 7, "expected seven witness rows")
    end = 0
    for s in rows:
        left, right, rho = s["qL"], s["qR"], s["rho4"]
        factors = tuple(s[k] for k in ("u2Fac", "u6Fac", "mFac", "ctFac"))
        b, v = s["pN2"], s["pUt2"]
        require(all(type(x) is int for x in (left, right, rho, s["uLo"], *factors, *b, *v)),
                ("noninteger row", end))
        require(end == left < right <= END and rho in RHOS, ("chain or rho4", end))
        require(all(x >= y for x, y in zip(factors, min_factors(left, right))), ("factors", end))
        lo = Q(s["uLo"], 100000)
        require(0 <= lo < 1 and (lo == 0 or (4*left - 100000)*(1-lo*lo)**2 > 800000*lo*lo),
                ("uLo", end))
        require(len(b) == len(v) == 5, ("quartic lengths", end))
        # The affine substitution is u = lo + (1-lo)*x. Integer x beyond 1
        # is used only for exact interpolation, never as a positivity test.
        samples = []
        for x in range(13):
            u = lo + (1-lo)*x
            bn, uv = (sum(a*u**j for j, a in enumerate(p)) for p in (b, v))
            rn, rv = radicands(left, u)
            samples.append((bn, bn*bn-rn, uv, 3*(uv*uv-rv), margin(data, u, factors, rho, bn, uv)))
        # Quartic envelopes, their squares, and products of at most three quartics.
        for i, degree in enumerate((4, 8, 4, 8, 12)):
            coeffs = bernstein([sample[i] for sample in samples[:degree+1]])
            require(positive(coeffs), ("Bernstein test", i, end))
        end = right
    require(end == END, "incomplete partition")


def exclude_six(data):
    u = Q(12, 25)
    # For 4*qL > 100000 the left side decreases and the right side increases
    # as u runs from 0 to 1. Otherwise only uLo = 0 is allowed.
    require(0 < u < 1 and (4*END - 100000)*(1-u*u)**2 < 800000*u*u, "common witness")
    require(len(CAPS) == 7 and CAPS[0] == 0 and CAPS[-1] < END, "endpoint barriers")
    def max_margin(left, right, m10):
        rn, rv = radicands(left, u)
        require(min(rn, rv) >= 0, "negative radicand")
        # For z >= 0, floor(sqrt(z)) = isqrt(floor(z)).
        b, ut2 = isqrt(rn // 1), isqrt(rv // 1)
        factors = min_factors(left, right)
        return max(margin(data, u, factors, r, b, ut2, m10) for r in RHOS)

    for left, right in zip(CAPS, CAPS[1:]):
        require(left < right, "unordered barriers")
        best = max_margin(left, right, M10)
        require(best < 0, ("barrier failed", left, right, best))
        print(f"[{left}, {right}]  floor(max margin / 10^29) = {best // 10**29}")

    # The last row has qL <= END-1. The drift coefficient is strictly
    # positive at u, so failure for 2574 also excludes all smaller M10.
    require(3 - 2*u*u + 3*u**4 > 0 and C_LO > 0, "drift sign")
    require(max_margin(END-1, END, 2574) < 0, "last-row obstruction")
    require(2575**2 // 100 + 1 == 66307 > 58000, "strict denominator bound")
    print("Any partition with these tables needs M10 >= 2575 and S1Den >= 66307.")


def main():
    data = json.loads(DATA.read_text(encoding="utf-8"))
    for name, value in (("CLo", C_LO), ("CHi", C_HI), ("M10", M10), ("S1Den", 66500)):
        actual = data["scalars"]["nearGauss4" + name]
        require(type(actual) is int and actual == value, ("changed scalar", name))
    for key in ("triA", "triD", "contrUb1000"):
        require(all(type(x) is int and x >= 0 for x in data[key].values()), ("table sign", key))
    require(all(type(row[2]) is int for row in data["env"].values()), "envelope coefficient")
    check_seven(data)
    exclude_six(data)
    print("Minimum for this quartic q-slab checker and its fixed tables: 7")


if __name__ == "__main__":
    main()
