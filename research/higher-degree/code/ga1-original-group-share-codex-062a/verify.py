"""Four separate quintic witnesses with the gA1 defender baseline counted once."""

import ast
from fractions import Fraction
from pathlib import Path
from runpy import run_path

from flint import arb, ctx

CODE = Path(__file__).resolve().parents[1]
QUAD = run_path(str(Path(__file__).with_name("quadrature.py")))
GAIN = QUAD["GAIN"]
require = GAIN["require"]
SHELLS = ("p10", "p21", "p01", "p12", "p30")

# Integer coefficients in units of 1e-8. Both defenders remain free in every trial.
TRIALS = {
    "baseline": ({}, (95678, 36417)),
    "H22": ({"p10": -60924}, (97169, 36860)),
    "H11": ({"p21": 31776}, (99292, 36499)),
    "H31": ({"p01": -37775}, (96154, 36497)),
    "H20/H02": ({"p12": 15205, "p30": 5141}, (95730, 40054)),
}


def check_support():
    source = CODE / "degree5-gate/pipeline/gate/spike2.py"
    assignments = [
        s.value
        for s in ast.parse(source.read_text()).body
        if isinstance(s, ast.Assign)
        and any(isinstance(t, ast.Name) and t.id == "GROUPS" for t in s.targets)
    ]
    require(len(assignments) == 1, "historical group definition")
    groups = ast.literal_eval(assignments[0])
    require(len(groups.keys() - {"const", "H10/H01"}) == 7, "seven quintic groups")
    for label, (attack, _) in TRIALS.items():
        if label == "baseline":
            require(not attack, "baseline must have zero attack")
        else:
            require(
                attack and attack.keys() <= set(groups[label]) & set(SHELLS),
                f"attack support for {label}",
            )


def trial_vector(label):
    attack, defender = TRIALS[label]
    return [arb(attack.get(k, 0)) / 10**8 for k in SHELLS] + [
        arb(v) / 10**8 for v in defender
    ]


def main():
    ctx.prec = 96
    check_support()
    QUAD["check_remote_moments"]()
    row = GAIN["SC"]["Row"]()
    _, eps, eta = GAIN["trial"](row)
    scales = (GAIN["SC"]["S_GATE"], row.scale)
    endpoints = {s: {} for s in scales}
    for label in TRIALS:
        x = trial_vector(label)
        with_gradient = label != "baseline"
        results = QUAD["corrected_bounds"](row, x, eps, eta, with_gradient)
        for expected, (scale, lo, hi) in zip(scales, results, strict=True):
            require(scale == expected, "wrong scale")
            endpoint = lo.lower() if with_gradient else hi.upper()
            endpoints[scale][label] = endpoint
            print(
                label,
                scale,
                "lower" if with_gradient else "upper",
                endpoint.str(16),
                flush=True,
            )

    check_share(endpoints)


def check_share(endpoints):
    budget = Fraction("1.735e-6")  # Rows 4.57c,d
    # Rounded lower bounds in the theorem table, indexed by the exact input scale.
    published = {
        Fraction(".23953"): (Fraction("6.102160e-7"), Fraction(".35170")),
        Fraction(".23953361222480435"): (Fraction("6.102430e-7"), Fraction(".35172")),
    }
    require(endpoints.keys() == published.keys(), "incomplete set of scales")
    for scale, values in endpoints.items():
        require(values.keys() == TRIALS.keys(), "incomplete set of group trials")
        baseline_upper = values["baseline"]
        require(baseline_upper < 0, "negative baseline upper bound")
        gains = [v for name, v in values.items() if name != "baseline"]
        numerator = sum(gains) - (len(gains) - 1) * baseline_upper
        share = numerator / GAIN["ball"](budget)
        print(
            "scale",
            scale,
            "numerator >",
            numerator.lower().str(13),
            "share >",
            share.lower().str(13),
            flush=True,
        )
        n_floor, q_floor = map(GAIN["ball"], published[scale])
        require(numerator > n_floor, "published numerator bound")
        require(share > q_floor and q_floor > arb(7) / 20, "published share above 7/20")


if __name__ == "__main__":
    main()
