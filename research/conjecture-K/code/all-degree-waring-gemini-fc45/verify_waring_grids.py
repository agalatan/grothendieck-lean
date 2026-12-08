# /// script
# requires-python = ">=3.10"
# dependencies = ["mpmath==1.3.0", "sympy==1.14.0"]
# ///
"""Boundary regressions for both Waring checkers. codex-8b2f, #1121."""

from fractions import Fraction as F
from pathlib import Path
import runpy

import mpmath as mp


def require(ok, label):
    if not ok:
        raise RuntimeError(label)


def reject(call):
    try:
        call()
    except RuntimeError as err:
        require("VERIFICATION FAILED" in str(err), "unexpected error")
        return
    raise RuntimeError("uncovered query was accepted")


def iv(q):
    return mp.iv.mpf(q.numerator) / q.denominator


def main():
    mp.iv.prec = 140
    base = Path(__file__).parent
    odd = runpy.run_path(str(base / "verify_all_odd_waring_and_transversal.py"))
    even = runpy.run_path(str(base / "verify_all_even_waring_and_nontransversal.py"))
    d5 = runpy.run_path(str(base / "verify_waring_cone_crofton_attack.py"))
    d67 = runpy.run_path(str(base / "verify_all_d_waring_and_semigroup.py"))
    d89 = runpy.run_path(str(base / "verify_semigroup_jet_and_waring_d89.py"))
    eps = F(1, 2**110)
    for check in [odd, even, d5, d67, d89]:
        for h in [F(1, 1024), F(1, 256), F(1, 64), F(1, 32), F(3, 8)]:
            bracket = check["node_bracket"]
            for k in (1, 12, 31, 255):
                x = k * h
                for shift in (-eps, F(0), eps):
                    u = iv(x + shift)
                    lo, hi, pad = bracket(u, iv(h), 0, 256)
                    require((lo, hi) == (k - (shift < 0), k + (shift > 0)), "node neighbors")
                    require(pad == iv(h * h / 8 if shift else F(0)), "secant radius")
                # A strip crossing one node needs the cells on both sides.
                u = mp.iv.mpf([iv(x - eps).a, iv(x + eps).b])
                require(bracket(u, iv(h), 0, 256)[:2] == (k - 1, k + 1), "crossing")
            reject(lambda: bracket(iv(256 * h + eps), iv(h), 0, 256))
            reject(lambda: bracket(iv(h - eps), iv(h), 1, 256))
        for k in range(1, 113):
            x = F(k, 20)
            require(check["floor_lo"](20 * iv(x - eps)) == k - 1, "upper credit")
            require(check["ceil_hi"](20 * iv(x + eps)) == k + 1, "lower credit")

    cells = even["medium_cells"]
    for k in range(1205):
        edge = F(k + 25, 512)
        for shift in (-eps, F(0), eps):
            if (k == 0 and shift < 0) or (k == 1204 and shift > 0):
                continue
            q = edge + shift
            i, j = cells(*iv(q)._mpi_, 1204)
            require(0 <= i <= j < 1204 and F(25 + i, 512) <= q <= F(26 + j, 512), "medium endpoint")
        if 0 < k < 1204:
            first, last = cells(iv(edge - eps)._mpi_[0], iv(edge + eps)._mpi_[1], 1204)
            require((first, last) == (k - 1, k), "medium straddle")
    reject(lambda: cells(*iv(F(1229, 512) + eps)._mpi_, 1204))

    prefix = odd["prefix_cell"]
    for start, step, count in [(F(1, 50), F(19, 4000), 80), (F(2, 5), F(17, 3000), 600)]:
        for i in range(count):
            x = start + i * step + eps
            k = prefix(iv(x), iv(start), iv(step), count)
            require(k == i, "prefix selected a different cell")
        reject(lambda: prefix(iv(start + count * step + eps), iv(start), iv(step), count))
    print("PASS: directed endpoints, secant radii, 1/20 bins, medium grid and odd prefix tables")


if __name__ == "__main__":
    main()
