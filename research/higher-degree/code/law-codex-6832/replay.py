# research/higher-degree/code/law-codex-6832/replay.py
"""Scalar cap from curvature of the fibre potential. codex-6832, #1364."""

import importlib.util
import json
from pathlib import Path
import sys
from flint import fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import curvature
from curvature import stein, require

path = HERE.parent / "shared-codex-6832" / "replay.py"
spec = importlib.util.spec_from_file_location("shared", path)
shared = importlib.util.module_from_spec(spec)
spec.loader.exec_module(shared)

WEIGHT = Q(536, 1000)
CAP = Q(7129079, 10**7)
LOWER = Q(1402705735200, 10**12)


def nodes():
    # Band, sigma, scale, fee, two center shifts, and the four directed
    # prices in units of 10^-7. Recheck the offsets in the original bands.
    return shared.displaced(
        [
            (2, 270, 1105, 4698, -1411123, 668427, 7125971, 7020314, 1614392, 136924),
            (7, 360, 1118, 1844, -1126336, 533527, 7126901, 7319350, 1554471, 90577),
            (9, 370, 1133, 1190, -1119014, 530059, 7126654, 7438331, 1563776, 86854),
            (12, 385, 1168, 2165, -1529214, 724365, 7126191, 7649693, 1613732, 82468),
        ],
        unit=10**7,
    )


def prices():
    costs = shared.joint.prices()
    require(stein.PAD == Q(1, 10**11))
    for group in json.loads((HERE / "tests.json").read_text()):
        i, s = group["row"], Q(group["sigma"], 1000)
        require(i in (2, 3) and s > 0)
        last = 0
        bounds = []
        for rec in group["tests"]:
            a, b = rec["cell"]
            require(last == a < b)
            last = b
            bounds.append(stein.validate(i, s, rec, row_source=curvature.source))
        require(last == 7750)
        # Keep the whole projected form in the two-row Schur calculation.
        costs[i][s] = max(bounds) + stein.PAD
        print("Fibre", i, s, shared.prism.show(costs[i][s]), flush=True)
    return costs


def low():
    price = shared.low(
        w=WEIGHT,
        cap=CAP,
        plan_path=HERE / "plan.json",
        row_prices=prices,
        node_prices=nodes,
        both_coefficients=True,
    )
    require(price < Q(712907376, 10**9))


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions in inherited checks")
    require(
        (shared.E, shared.eps, shared.eta) == (Q(7564, 10000), Q(4, 5), Q(341, 2500))
    )
    require((1 - WEIGHT) * shared.E + WEIGHT * shared.eps == Q(7797696, 10**7))
    require(WEIGHT * shared.eta == Q(731104, 10**7))
    low()
    shared.middle(w=WEIGHT, cap=CAP)
    peak = shared.peakhull.run(shared.joint.orbit / "peaks.txt", WEIGHT, CAP)
    require(peak < Q(712907896, 10**9) < CAP and LOWER < 1 / CAP)
    print(
        "PASS  K >", shared.prism.show(LOWER), "reciprocal", shared.prism.show(1 / CAP)
    )


if __name__ == "__main__":
    main()
