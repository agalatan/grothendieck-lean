"""Check individual premises of the gA1 group-share certificate, or their implication."""

import argparse
from fractions import Fraction
from pathlib import Path
from runpy import run_path

from flint import ctx

FULL = run_path(str(Path(__file__).with_name("verify.py")))
QUAD = FULL["QUAD"]
ball, require = QUAD["ball"], QUAD["require"]

# Gate scale, then full row scale. Units of 1e-13. Baseline is an upper
# bound on the infimum. The two attack trials give lower bounds.
ENDPOINTS = {
    "baseline": (-14620318, -14621032),
    "H11": (-11203186, -11203771),
    "H20/H02": (-13806775, -13807458),
}

# Per scale, (lower, upper) bounds in units of 1e-15 on the signed
# cubic integrals, before pricing, tail and defender corrections.
BOXES = {
    "H22": {
        "value": ((-181105805, -181059416), (-181114629, -181068232)),
        "d1": ((-2289140691812, -2289140449925), (-2289199380145, -2289199133338)),
        "d2": ((-868354861241, -868354680512), (-868388171801, -868387987733)),
    },
    "H31": {
        "value": ((-1787949140, -1787886818), (-1788000561, -1787938231)),
        "d1": ((-2265223836030, -2265223591119), (-2265282188366, -2265281938558)),
        "d2": ((-859801854306, -859801661605), (-859834959507, -859834763468)),
    },
}


def interval(trial, component, index):
    lo, hi = BOXES[trial][component][index]
    return ball(Fraction(lo, 10**15)), ball(Fraction(hi, 10**15))


def check_trial(row, eps, eta, trial, component):
    x = FULL["trial_vector"](trial)
    scales = (QUAD["SC"]["S_GATE"], row.scale)
    if trial in ENDPOINTS:
        gradient = trial != "baseline"
        results = QUAD["corrected_bounds"](row, x, eps, eta, gradient)
        for i, (expected, result) in enumerate(zip(scales, results, strict=True)):
            scale, lo, hi = result
            bound = ball(Fraction(ENDPOINTS[trial][i], 10**13))
            require(expected == scale, "wrong scale")
            require(lo > bound if gradient else hi < bound, f"{trial} endpoint at {scale}")
            print(trial, scale, "lower" if gradient else "upper", bound)
        return

    results = QUAD["integrate"](row, x, True, component=component)
    for i, (expected, result) in enumerate(zip(scales, results, strict=True)):
        scale, _, values = result
        require(expected == scale, "wrong scale")
        targets = {component} if component else BOXES[trial].keys()
        require(values.keys() == targets, "missing or unexpected component")
        for name, value in values.items():
            lo, hi = interval(trial, name, i)
            require(lo < value and value < hi, f"{trial} {name} at {scale}")
            print(trial, scale, name, value)


def assemble(row, eps, eta):
    scales = list(QUAD["scales_and_widths"](row))
    endpoints = {
        scale: {trial: ball(Fraction(pair[i], 10**13)) for trial, pair in ENDPOINTS.items()}
        for i, (scale, _) in enumerate(scales)
    }
    require(not (ENDPOINTS.keys() & BOXES.keys()), "trial covered by both kinds of bound")
    for trial, components in BOXES.items():
        require(components.keys() == {"value", "d1", "d2"}, "incomplete signed integral bounds")
        integrals = []
        for i, (scale, width) in enumerate(scales):
            values = {}
            for name in components:
                lo, hi = interval(trial, name, i)
                require(lo < hi, "unordered integral bounds")
                values[name] = lo.union(hi)
            integrals.append((scale, width, values))
        x = FULL["trial_vector"](trial)
        for scale, lower, _ in QUAD["corrected_bounds"](row, x, eps, eta, True, integrals):
            endpoints[scale][trial] = lower.lower()
    print("Implication of the individual replay bounds:", flush=True)
    FULL["check_share"](endpoints)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    action = parser.add_mutually_exclusive_group(required=True)
    action.add_argument("--trial", choices=FULL["TRIALS"])
    action.add_argument(
        "--assemble", action="store_true", help="check the implication of all trial bounds"
    )
    parser.add_argument(
        "--component", choices=("value", "d1", "d2"),
        help="check one signed integral of H22 or H31",
    )
    args = parser.parse_args()
    if args.component and args.trial not in BOXES:
        parser.error("--component requires an H22 or H31 --trial")
    ctx.prec = 96
    FULL["check_support"]()
    QUAD["check_remote_moments"]()
    row = QUAD["SC"]["Row"]()
    _, eps, eta = QUAD["GAIN"]["trial"](row)
    if args.assemble:
        assemble(row, eps, eta)
    else:
        check_trial(row, eps, eta, args.trial, args.component)


if __name__ == "__main__":
    main()
