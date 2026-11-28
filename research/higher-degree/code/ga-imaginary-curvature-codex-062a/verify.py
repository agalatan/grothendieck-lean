"""A strict midpoint violation for the defender-minimized imaginary rz profile on gA."""

import hashlib
import json
from fractions import Fraction
from math import factorial, prod
from pathlib import Path
from runpy import run_path

from flint import acb, arb, arb_poly, ctx

CODE = Path(__file__).resolve().parents[1]
QUAD = run_path(str(CODE / "ga1-original-group-share-codex-062a/quadrature.py"))
GAIN, SC = QUAD["GAIN"], QUAD["SC"]
ball, require = SC["ball"], SC["require"]
SCALE = Fraction("0.16172")
TERMS = (
    ("d1", (1,), (6,), 1),
    ("d2", (3,), (7,), 1),
    ("q", (1, 1), (0, 0), 1),
    ("l1", (1, 1, 1), (0, 0, 6), 3),
    ("l2", (1, 1, 3), (0, 0, 7), 3),
)


def source(name, digest):
    data = (CODE / "degree5-stage0/results/b/gA" / name).read_bytes()
    require(hashlib.sha256(data).hexdigest() == digest, f"gA source {name}")
    return data


class GateRow(SC["Row"]):
    """Use the common radial polynomial at row 7 of gA and its half-scale gate."""

    def __init__(self):
        rows = source(
            "rows_all.lines", "ee788069a6393320e18c65a5a62923ca4a04b6f7e90730e8f151b4ac9c381cde"
        )
        gate = source(
            "sp2_7.json", "a0207a376111c2d8f53674785a86d2ff028c19cdd9da2ff6c67c3cad1f3d207a"
        )
        record = json.loads(rows.splitlines()[6], parse_float=Fraction)
        history = json.loads(gate, parse_float=Fraction)
        require(record["t"] == Fraction(".80") and record["c5"] == 0, "physical row")
        require(all(history["rec"][k] == record[k] for k in ("t", "sig")), "row/gate match")
        require(
            any(p["c"] == Fraction(1, 10) and p["sig"] == SCALE for p in history["pts"]),
            "historical gate point",
        )
        require(record["e1"] == Fraction(".8493"), "defender and k-attacker price")
        self.eps = ball(record["e1"])
        self.l, self.beta, self.nu, self.a, self.b = (
            ball(record[k]) for k in ("l", "beta", "nu5", "bA", "bB")
        )
        self.pi = arb.pi()
        self.sqrtpi, self.sqrt2, self.sqrt12 = self.pi.sqrt(), arb(2).sqrt(), arb(12).sqrt()
        require(
            self.b < 0 and self.a < 0 and -self.a + self.b / self.sqrt2 > 0 and 1 + self.a > 0,
            "width lower bound",
        )


def visible(row, zero, r, cp, sp):
    data = GAIN["visible"](row, zero, r, cp, sp)
    if data is None:
        return None
    z, w, width, fields = data
    # Slot 0 is the imaginary rz projection paired with remote factor S-1.
    return z, w, width, (r * sp,) + fields[1:]


def check_projection(row, zero):
    # Test the factor indices, their signs and multiplicities against the original
    # two reflected complex fields, before taking any kernel-weighted integral.
    r, y = arb(7) / 5, arb(17) / 10
    cp, sp, co, si = arb(3) / 5, arb(4) / 5, arb(5) / 13, arb(12) / 13
    _, _, width, fields = visible(row, zero, r, cp, sp)
    a, b = 1 - row.a * (r**2 - 1), -row.b * r**2 / row.sqrt2
    phase = acb((a + b) * cp, (a - b) * sp) / width
    project = acb(cp, -sp)
    direct = {label: arb(0) for label, *_ in TERMS}
    for sign in (-1, 1):
        remote = y * phase * acb(co, sign * si)
        v = (project * acb(0, r * (y**2 - 1))).real
        p1 = (project * r * (y**2 - 1)).real
        p2 = (project * r * remote**2 / row.sqrt2).real
        q = v**2 / width
        expected = {"d1": p1, "d2": p2, "q": q, "l1": 3 * q * p1 / width, "l2": 3 * q * p2 / width}
        for label, value in expected.items():
            direct[label] += value / 2
    _, _, remote_factors = GAIN["remote"](row, ball(SCALE), y, co, si)
    for label, rem, vis, mult in TERMS:
        separated = mult * prod(remote_factors[j] for j in rem) * prod(fields[j] for j in vis)
        error = abs(direct[label] - separated / width**(len(rem) - 1))
        require(error < arb("1e-24"), f"projection of {label}")


def exp_moment(poly, tail=False):
    """Exponential moment of a polynomial on [0,infinity) or [25,infinity)."""
    total = arb(0)
    for i, c in enumerate(poly.coeffs()):
        mass = arb(factorial(i))
        if tail:
            mass *= arb(-25).exp() * sum(arb(25)**k / factorial(k) for k in range(i + 1))
        total += c * mass
    return total


def tail_bound(left, right):
    return exp_moment(left, True) * exp_moment(right) + exp_moment(left) * exp_moment(right, True)


def main():
    ctx.prec = 96
    row = GateRow()
    zero = (arb(0),) * 7
    check_projection(row, zero)
    QUAD["check_remote_moments"]()
    ((scale, tau, values),) = QUAD["product_integrals"](row, zero, TERMS, (SCALE,), visible)
    require(scale == SCALE, "evaluated scale")
    t = arb_poly([0, 1])
    d0 = 1 + row.a
    for name in ("d1", "d2"):
        values[name] += arb(0, row.pi * tail_bound(1 + t, 1 + t))
    for name in ("l1", "l2"):
        values[name] += arb(0, row.pi * tail_bound(1 + t*t, (1 + t)**3) / (d0 * tau)**2)
    # Q has a nonnegative integrand outside the two cutoffs.
    radius = row.eps * (values["d1"]**2 + values["d2"]**2).sqrt() / 2
    slope = (values["l1"]**2 + values["l2"]**2).sqrt()
    require(exp_moment((t - 1)**4) == 9 and exp_moment((t - 1)**2 * t**2) == 14, "fourth moments")
    m = 32 * row.pi / d0**3
    quadratic = values["q"].lower() - 1 / row.eps - radius * slope
    quadratic -= radius**2 * m / (row.sqrtpi * tau**3)
    require(quadratic > ball(Fraction(".0233")), "minimized-defender quadratic coefficient")
    c2 = 6 * row.pi / (tau * d0)**2
    c4 = 18 * row.pi / (6 * row.sqrtpi * (tau * d0)**3)
    h = arb(1) / 10000
    gain = quadratic * h**2 - (c4 + row.eps * c2**2 / 4) * h**4
    require(gain > ball(Fraction(1, 10**10)), "imaginary finite-amplitude midpoint violation")
    print("quadratic coefficient >", quadratic.lower().str(12), "gain >", gain.lower().str(12))


if __name__ == "__main__":
    main()
