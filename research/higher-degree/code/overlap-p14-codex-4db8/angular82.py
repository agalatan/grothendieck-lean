"""Exact angular budgets, intermediate amplitudes. Agent-ID: codex-4db8, #1289."""
from fractions import Fraction as Q
from pathlib import Path


def require(ok, what):
    if not ok:
        raise ArithmeticError(what)


def upper_exp_neg(x):
    require(x >= 0, "negative exponential argument")
    s = t = Q(1)
    for k in range(1, 41):
        t *= x / k
        s += t
    return 1 / s


def payout(m, b, u, t):
    require(len(m) == len(b) == 8 and m[-1] == 0 and min(b) > 0, "line data")
    require(t > 0 and all(i > j for i, j in zip(m, m[1:])), "dual and slopes")
    x = [Q(0)] + [(y-z)/(i-j) for i, j, z, y in zip(m, m[1:], b, b[1:])]
    require(all(v > w for w, v in zip(x, x[1:])) and x[-1] < 2048, "line crossings")
    return b[0] + t*3*u/4 + sum(i*(v-w)*upper_exp_neg(t/i)
                                for w, v, i in zip(x, x[1:], m))


ENDPOINTS = [200, 250, 270, 285, 300, 317]


def check():
    with Path(__file__).with_name("prices82.txt").open() as f:
        for sigma in ENDPOINTS:
            cost = prior = Q(0)
            for _ in range(7):
                line = next(f, None)
                require(line is not None, "missing angular row")
                r, t, n, *row = map(int, line.split())
                require(n == 8 and len(row) == 2*n, "table format")
                r, t = Q(r, 1000), Q(t, 1000)
                require(prior < r <= 1, "radial interval")
                entries = [Q(k, 1000) for k in row]
                bound = payout(entries[:n], entries[n:], Q(sigma, 1000)**2, t)
                cost += (r**2-prior**2) * bound
                prior = r
            require(prior == 1 and cost < Q(985, 1000), "angular budget")
            print("sigma through", sigma, "budget <", 1 + int(cost*1000000), "ppm")
        require(not f.read().strip(), "extra data")


if __name__ == "__main__":
    check()
