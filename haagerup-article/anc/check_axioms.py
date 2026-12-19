#!/usr/bin/env python3
"""Check the axiom report of the package.

    lake env lean Axioms.lean | python3 check_axioms.py

Each proof must use only the three standard axioms. In particular there
is no whitelist of accepted evaluator results. Standard library only.
"""
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
STANDARD = {"propext", "Classical.choice", "Quot.sound"}
PUBLIC = [
    "Haagerup.isBound_cert",
    "Haagerup.certificate_value",
    "Haagerup.isBound",
    "Haagerup.constant_le",
    "Haagerup.inv_gammaDagger_gt",
    "Haagerup.constant_lt_inv_gammaDagger",
    "Haagerup.reflected_slope_lt",
]
KERNEL_FACTS = [
    "Haagerup.Data.tig_sos_ok", "Haagerup.Data.tcell_sos_ok", "Haagerup.Lag.hw",
    "Haagerup.Data.tig_mu_ok", "Haagerup.SmoothGamma.gamma_ok", "Haagerup.ChiPacked.rows_ok",
    "Haagerup.ChiPacked.degrees_ok", "Haagerup.Data.tcell_rows_ok",
]


def parse(text):
    """Map each reported theorem to the set of its axioms."""
    flat = " ".join(text.split())
    reports = {}
    for name, body in re.findall(r"'([^']+)' depends on axioms: \[([^\]]*)\]", flat):
        reports[name] = {a.strip() for a in body.split(",") if a.strip()}
    for name in re.findall(r"'([^']+)' does not depend on any axioms", flat):
        reports[name] = set()
    return reports


def main():
    if len(sys.argv) > 2:
        sys.exit(__doc__)
    text = pathlib.Path(sys.argv[1]).read_text() if len(sys.argv) == 2 else sys.stdin.read()
    reports = parse(text)
    if (HERE / "native.txt").read_text().strip():
        sys.exit("native.txt must be empty")
    requested = re.findall(r"^#print axioms (\S+)", (HERE / "Axioms.lean").read_text(), re.M)

    errors = []
    for name in PUBLIC + KERNEL_FACTS:
        if name not in requested:
            errors.append(f"Axioms.lean does not print the axioms of {name}")
    for name in requested:
        if name not in reports:
            errors.append(f"no axiom report for {name}")
    for name in reports:
        if name not in requested:
            errors.append(f"report for {name}, which Axioms.lean does not request")
    for name, axioms in sorted(reports.items()):
        extra = sorted(axioms - STANDARD)
        if extra:
            errors.append(f"{name} depends on axioms outside the allowed list: {', '.join(extra)}")
    for name in requested:
        if name in reports:
            print(f"{name}: {', '.join(sorted(reports[name])) or 'no axioms'}")
    if errors:
        sys.exit("AXIOM CHECK FAILED\n" + "\n".join("  " + e for e in errors))
    print(f"axiom check passed: {len(requested)} theorems, standard axioms only")


if __name__ == "__main__":
    main()
