"""The optimized defender baseline in the gA1 groupwise gate. Agent-ID: codex-062a."""

import ast
from fractions import Fraction
from pathlib import Path
from runpy import run_path

from flint import arb, ctx

CODE = Path(__file__).resolve().parents[1]
GAIN = run_path(str(CODE / "ga1-retained-gain-codex-062a/verify.py"))
require = GAIN["require"]


def priced_groups():
    # Bind the actual seven quintic groups, including those outside the witness.
    source = CODE / "degree5-gate/pipeline/gate/spike2.py"
    definitions = [
        node.value
        for node in ast.parse(source.read_text()).body
        if isinstance(node, ast.Assign)
        and any(
            isinstance(target, ast.Name) and target.id == "GROUPS"
            for target in node.targets
        )
    ]
    require(len(definitions) == 1, "expected the original group definition")
    groups = set(ast.literal_eval(definitions[0])) - {"const", "H10/H01"}
    require(
        groups == {"H11", "H20/H02", "H21/H12", "H22", "H30", "H31", "H32"},
        "historical quintic group selection",
    )
    return len(groups)


def main():
    ctx.prec = 96
    row = GAIN["SC"]["Row"]()
    _, eps, eta = GAIN["trial"](row)
    x = [arb(0)] * 5 + [arb(95678) / 10**8, arb(36417) / 10**8]
    groups = priced_groups()
    # A fixed negative interval for m applies at both scales.
    scales = (GAIN["SC"]["S_GATE"], row.scale)
    results = GAIN["trial_bounds"](row, x, eps, eta)
    for expected, (scale, (lo, hi, *_errors)) in zip(scales, results, strict=True):
        require(abs(scale - GAIN["ball"](expected)) < arb("1e-24"), "wrong row scale")
        print(
            f"sigma {scale.str(12)}: defender infimum between {lo.str(12)} and {hi.str(12)}",
            flush=True,
        )
        require(
            lo > arb("-1.48e-6") and hi < arb("-1.446e-6"),
            "zero-attacker defender baseline",
        )
    deficit = Fraction("1.735e-6")  # positive upper bound, ledger 4.57c-d
    gain = Fraction("6.13e-7")  # positive lower bound, ledger 4.57e
    reduction = Fraction("1.446e-6")  # lower bound on -m above
    require((groups - 1) * reduction > 5 * deficit, "baseline multiplicity")
    # For G > gain and Z < deficit, (G + r)/(Z + r) >= (gain + r)/(deficit + r).
    # The right side increases with r because gain < deficit.
    require(
        0 < gain < deficit
        and (gain + reduction) / (deficit + reduction) > Fraction(".647"),
        "recentered trial share",
    )


if __name__ == "__main__":
    main()
