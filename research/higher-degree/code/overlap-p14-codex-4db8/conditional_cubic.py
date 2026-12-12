#!/usr/bin/env python3
"""Agent-ID: codex-4db8. Refs #1289. Conditional Gaussian comparison for g80.

Run python3 -IB conditional_cubic.py alongside elliptic_remainder.py.
For an out-of-tree replay use --repo PATH. Only Python's standard library is needed.
"""
from argparse import ArgumentParser
from fractions import Fraction as F
from importlib.util import module_from_spec, spec_from_file_location
import json
from math import factorial
from pathlib import Path


def load_remainder():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, help="repository root for an out-of-tree replay")
    repo = parser.parse_args().repo
    folder = (
        repo.resolve() / "research/higher-degree/code/overlap-p14-codex-4db8"
        if repo
        else Path(__file__).resolve().parent
    )
    spec = spec_from_file_location("elliptic_remainder", folder / "elliptic_remainder.py")
    mod = module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


T_END = F(411, 1000)
EXCESS_PRICE = F(6, 25)
CROSS_PRICE = F(359, 50)
# Source polynomial, complex left and right endpoints, real L1 cap in millionths.
REFINEMENTS = (
    (5, F(221, 1000), F(4, 15), 797546),
    (6, F(363, 1000), F(469, 1000), 797323),
    (7, F(469, 1000), F(1, 2), 797222),
    (7, F(574, 1000), F(13, 15), 797059),
)


def variance_price(v, pi_hi):
    """Bound sqrt(pi) times the integral of u R(u) using increasing R."""
    n = 32
    total = F(0)
    for i in range(1, n + 1):
        u = F(i, n)
        x = F(3, 2) * (1 - u) * sum(u ** (2 * k) / (2 * k + 1) for k in range(10))
        e = sum((-x) ** k / factorial(k) for k in range(15))
        v.require(e > 0 and x >= 0, "upper exponential polynomial")
        total += F(2 * i - 1, 2 * n * n) * e * v.sqrt_hi(1 / (1 + u) ** 3)
    v.require(
        v.sqrt_hi(pi_hi) * total < F(239656, 10**6) < EXCESS_PRICE, "conditional variance price"
    )


def cross_floor(h):
    """Compare the fourth cross term to the uncovered energy, sector by sector."""
    r = 2 * h.a * h.a - 1
    t, p, k = h.tlo, EXCESS_PRICE, CROSS_PRICE
    check = h.require
    check(0 < t <= h.thi < T_END and 0 < r < 1 and p > 0 and k > 0, "parameters")
    check(4 - 4 * r > 0 and 4 + 4 * r >= k * 2 * p / (t + 2 * p), "real and imaginary Q")
    check(4 >= k * p / (t + p), "P sector")
    check(12 - 8 * r >= k, "visible cubic")
    weight = t / (t + 2 * p / 3)
    m11 = 8 - k * (1 - weight / 3)
    m22 = 8 - k * (1 - 2 * weight / 3)
    off_sq = 2 * (4 * r - k * weight / 3) ** 2
    check(m11 > 0 and m11 * m22 > off_sq, "mixed determinant")


def refined_radius(h, pi_hi, base):
    """Recheck all four modified SOS rows and retain the original upper tail."""
    v = h.v
    verify = h.load(
        "quartic_sos_458",
        v.REPO_ROOT / "research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/verify.py",
    )
    data = v.REPO_ROOT / "data/third-chaos/cert_v3_sos_458.json"
    rows = json.loads(data.read_text())["rows"]
    refined = []
    for index, left, right, cap in REFINEMENTS:
        s1, s2, b = 3 * left / 2, 3 * right / 2, F(cap, 10**6)
        row = dict(rows[index])
        row.update(
            s_lo=str(s1),
            s_hi=str(s2),
            bound=str(b),
            sig_lo=str(v.sqrt_hi(s1**3)),
            sig_hi=str(v.sqrt_hi(s2**3)),
            r_anch=str(v.sqrt_hi((s1 + s2) / 2)),
        )
        result = verify.verify_v3_sos_row(row)
        h.require(
            result["ok"] and result["bound"] == b and (result["s_lo"], result["s_hi"]) == (s1, s2),
            "modified SOS row",
        )
        refined.append((left, right, b * pi_hi / (2 * v.sqrt_lo(F(2)))))

    def sharper(x):
        # If x lies inside a new slab, the case above its right endpoint
        # must still be covered. Every recursive call strictly increases x.
        return min([base(x)] + [max(b, sharper(r)) for l, r, b in refined if l <= x < r])

    return sharper


def parameters(h, pi_hi):
    """Consequences of an assumed violation on [4103/10000, 411/1000]."""
    eps, eta, c, target = h.eps, h.eta, h.c, h.target
    for t in (h.thi, T_END):
        y = c * c * t * t
        x = h.V2 / y
        exp_hi = sum((-x) ** k / factorial(k) for k in range(13))
        h.require(h.d * y + h.M - (h.C + h.d) * y * (1 - exp_hi) <= h.W_UB, "remainder expectation")
    amin = (target - eta - (1 - eta) * T_END**2) / (eps - eta)
    kmax = (eta + (1 - eta) * T_END**2 + eps * (pi_hi / 4 - c * c * T_END**2) - target) / eta
    gain = (h.ALPHA - h.GAMMA) * amin - h.BETA * kmax - h.W_UB
    h.require(amin >= F(6487013250, 10**10) and kmax <= F(7142796407, 10**10), "A and K controls")
    h.require(gain >= F(3947228, 10**10), "elliptic remainder")
    wl = c * c * h.thi**2 / (pi_hi / 4)
    wh = c * c * T_END**2 / (amin + c * c * T_END**2)
    cross = CROSS_PRICE * (amin + h.thi**2 - pi_hi / 4) / amin
    h.require(
        0 < wl <= wh < 1 and h.thi**2 < pi_hi / 4 and cross >= F(3503023936, 10**10),
        "cross lower bound",
    )
    return amin, gain, wl, wh, cross


def mass_cells(h, base):
    """elliptic_remainder.slabs has already verified the full H2 witnesses."""
    data = json.loads((h.H2 / "cert_part_a.json").read_text())
    for sd in data["chi_slabs"]:
        l, r = F(sd["chi_lo"]), F(sd["chi_hi"])
        cells = [(l, r)]
        if l == F(3, 20):
            split = F(23, 100)
            h.require(l < split < r == F(7, 20), "split inside original mass slab")
            cells = [(l, split), (split, r)]
        w = h.v.parse_witness(sd["witness"], len(data["v_knots"]) - 1)
        for left, right in cells:
            J = h.v.eval_witness_moment_ub(w, left, right, base)
            yield left, right, F(sd["lam_mass"]), J


def main():
    h = load_remainder()
    v = h.v
    h.require(
        (h.eps, h.eta, h.target, h.tlo, h.thi)
        == (F(4, 5), F(341, 2500), F(1000, 1403), F(408, 1000), F(4103, 10000)),
        "game and endpoints",
    )
    h.require(h.c == h.p.C == v.C_ELL and h.a == h.p.A == v.A_ELL, "elliptic parameters")
    h.compact()
    h.tail()
    h.slabs()
    _, pi_hi = v.machin_pi_bracket()
    variance_price(v, pi_hi)
    cross_floor(h)
    base = v.make_b_sharp_fn(v.check_lean_bindings(), pi_hi, v.sqrt_lo(F(2)), v.sqrt_hi(pi_hi / 4))
    cap = refined_radius(h, pi_hi, base)
    amin, gain, wl, wh, cross = parameters(h, pi_hi)
    H = 2 * (1 + (2 * h.a * h.a - 1) ** 2)
    prev, count = F(0), 0
    worst, no_cross = (F(0), F(0)), F(0)
    for left, right, lam, J in mass_cells(h, base):
        h.require(prev == left and left < right, "contiguous mass cells")
        h.require(h.eps**2 * amin >= h.eta**2 * lam**2, "payoff increasing in A")
        prev, count = right, count + 1
        w = min(wh, max(wl, left / (left + H)))
        x = (1 - w) ** 2 * left + H * w * w

        def payoff(excess):
            A = cap(excess) ** 2 - h.c**2 * T_END**2 - 2 * gain
            h.require(A > 0, "positive endpoint cap")
            K = max(A, 2 * lam * v.sqrt_lo(A, 10**12) - J)
            return h.eta + (1 - h.eta) * T_END**2 + h.eps * A - h.eta * K

        worst = max(worst, (payoff(x + cross * wl * (1 - wh)), left))
        no_cross = max(no_cross, payoff(x))
    h.require(count == 19 and prev == 60, "full chi cover")
    h.require(worst[0] <= F(712741914395, 10**12) < h.target, "conditional g80 target")
    h.require(no_cross > h.target, "deleting cross term should break this certificate")
    print(
        "19 cells through .411, largest upper bound <=",
        v.fmt_dec_up(worst[0], 12),
        "at chi_lo",
        worst[1],
    )
    print("Control without the cross term, rounded upper bound", v.fmt_dec_up(no_cross, 12))


if __name__ == "__main__":
    main()
