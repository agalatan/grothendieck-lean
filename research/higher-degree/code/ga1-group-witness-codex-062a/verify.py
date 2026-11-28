"""One H22 trial in the retained gA1 groupwise gate. Agent-ID: codex-062a."""

import ast
from fractions import Fraction
from pathlib import Path
from runpy import run_path

from flint import arb, ctx

CODE = Path(__file__).resolve().parents[1]
GAIN = run_path(str(CODE / "ga1-retained-gain-codex-062a/verify.py"))
require = GAIN["require"]


def check_group():
    source = CODE / "degree5-gate/pipeline/gate/spike2.py"
    groups = [
        ast.literal_eval(node.value)
        for node in ast.parse(source.read_text()).body
        if isinstance(node, ast.Assign)
        and any(isinstance(t, ast.Name) and t.id == "GROUPS" for t in node.targets)
    ]
    require(
        len(groups) == 1 and groups[0].get("H22") == ["p10"],
        "H22 must be the p10 shell",
    )


def main():
    ctx.prec = 96
    check_group()
    row = GAIN["SC"]["Row"]()
    trial, eps, eta = GAIN["trial"](row)
    require(GAIN["X"][0] == -61641, "expected p10 trial from row 4.57b")
    attack = [trial[0], arb(0), arb(0), arb(0), arb(0)]
    defender = [arb(95678) / 10**8, arb(36417) / 10**8]
    results = GAIN["trial_bounds"](row, attack + defender, eps, eta)
    scales = (GAIN["SC"]["S_GATE"], row.scale)
    for expected, (scale, (lo, hi, *_)) in zip(scales, results, strict=True):
        require(abs(scale - GAIN["ball"](expected)) < arb("1e-24"), "wrong scale")
        print(f"sigma {scale.str(14)}: H22 trial lower endpoint {lo.str(14)}, "
              f"upper endpoint {hi.str(14)}", flush=True)
        require(lo > arb("-2.5e-7") and hi < arb("-2e-7"), "H22 defender infimum")

    # Rows 4.57c,d,f give Z < budget and -m > reduction at each scale.
    gain = Fraction("-2.5e-7")
    budget = Fraction("1.735e-6")
    reduction = Fraction("1.446e-6")
    share = (gain + reduction) / (budget + reduction)
    require(
        0 < gain + reduction and gain < budget
        and Fraction(7, 20) < Fraction(3, 8) < share,
        "recentered H22 share",
    )
    print(f"recentered H22 share > {share} > 3/8", flush=True)


if __name__ == "__main__":
    main()
