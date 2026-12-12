# research/upper-channels/code/deeper-codex-0ee5/check.py
"""Additional checks for the degree-4780 first-coordinate projection.

Agent-ID: codex-0ee5, #1349. The degree-4999 finite calculation is unchanged.
Run orbit-codex-0ee5/pinned.sh separately for that part of the proof.
"""

from pathlib import Path
import subprocess
import sys
import tempfile

from flint import arb, ctx, fmpq as Q

ROOT = Path(__file__).resolve().parents[4]
BASE = "7474f9bff9b344f2f84f661892b22205eeda0de4"
CODE = Path("research/upper-channels/code")
OLD = "orbit-codex-0ee5"
D = 10**18
DEG = 4780
SMALL = Q(100200804, 10**8)
LARGE = Q(118, 100)


def require(ok):
    if not ok:
        raise ArithmeticError("failed certificate comparison")


def contour(rate, alpha, rho):
    a, b = rate*rho, (1-rate)*rho**3
    require(0 < alpha < 1 and 0 < b < a and a-b < 1)
    require((1-alpha)*(a-9*b) >= 4*alpha*a*b)
    return 1/(alpha*(1-alpha/2+alpha*(a-b)**2/2))


def tail(num, rho, size, limit):
    require(rho > 1 and size > 0 and limit > 0)
    require(size**2 < limit**2 * rho**(2*num-4) * (rho**4-1))


def check(sections):
    data = sections.DATA
    require(data["first"] == 999 and data["r"] == [928, 929, 930])
    require(sections.NREF == 2500 and data["bits"] == 15)
    require(sections.FAST == Q(95, 100) and sections.SLOW == Q(1, 2))
    fast = Q(data["first"], 1000)
    a = contour(fast, sections.FAST, SMALL)
    for r in data["r"]:
        b = contour(Q(r, 1000), sections.SLOW, SMALL)
        contour(Q(r, 1000), Q(4, 100), LARGE)
        c = Q(1)/(Q(4, 100)*(1-Q(2, 100)))
        require(a*b < Q(2254522, 10**6) and 3*c/sections.FAST < 81)
    sections.DEG = DEG
    energy = Q(29271490, 10**12)
    require(sections.residual() < arb(energy))
    growth = fast*LARGE + (1-fast)*LARGE**3
    residual = Q(32454058187, D)
    polynomial = Q(1, 10**13)
    tail(5001, SMALL, Q(2254522, 10**6)*energy, residual)
    tail(5001, LARGE, 81*growth**DEG, polynomial)
    total = Q(32454158188, D)
    require(residual + polynomial < total)
    print("Reflected tail <", total, flush=True)

    # Prefix, auxiliary and quartic estimates from orbit-codex-0ee5/bound.py.
    weights = data["w_ints"]
    require(len(weights) == 5 and min(weights) > 0 and sum(weights) == 10**15)
    aux, quartic, *rest = (Q(w, 10**15) for w in weights)
    err = Q(2, 10**9)
    cost = (aux*Q(28585964, 10**15) + quartic*(Q(149584648, 10**15)+err)
            + sum(rest)*(total+err))
    require(cost < Q(126480386174, D))
    slope = Q(712082661404448021-250050921633-126480386174, D)
    require(slope == Q(712082284873140214, D))
    require(slope > 0 and 1/slope < Q(1404332085271, 10**12))
    print("Slope >", slope, "inverse slope bound", arb(1/slope), flush=True)


def main():
    if not __debug__:
        raise RuntimeError("The inherited bin checks require assertions")
    ctx.prec = 160
    with tempfile.TemporaryDirectory() as tmp:
        # Keep the original basis and phase code, with the old radial grid.
        names = ["tools/gen_upper_bivar.py",
                 "Grothe/Upper/Rounding/Data/WideTigerData.lean",
                 "Grothe/Upper/Rounding/Data/CayleyTCellData.lean",
                 "Grothe/Upper/Bivariate/Parameters.lean",
                 "Grothe/Upper/Bivariate/CayleySmoothedTable.lean",
                 "Grothe/Upper/Bivariate/WideTigerOverlap.lean"]
        blob = subprocess.check_output(["git", "archive", BASE, *names], cwd=ROOT)
        subprocess.run(["tar", "-xf", "-", "-C", tmp], input=blob, check=True)
        for tag in ("two-bounds", "beyond", "bridge", "prism", "orbit"):
            path = CODE / (tag + "-codex-0ee5")
            dest = Path(tmp)/path
            dest.mkdir(parents=True)
            for item in (ROOT/path).iterdir():
                if item.suffix in (".py", ".txt", ".json"):
                    (dest/item.name).write_bytes(item.read_bytes())
        sys.path.insert(0, str(Path(tmp)/CODE/OLD))
        import sections

        check(sections)


if __name__ == "__main__":
    main()
