#!/usr/bin/env python3
"""Check the axiom report of the janson-chaos package.

    lake env lean Axioms.lean | python3 check_axioms.py

Reads the output of `Axioms.lean` on standard input (or from the file given as the only argument) and exits with an
error unless there is a report for every `#print axioms` line of `Axioms.lean`, and every reported theorem depends
only on Lean's standard axioms `propext`, `Classical.choice` and `Quot.sound`. Standard library only.
"""
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
STANDARD = {"propext", "Classical.choice", "Quot.sound"}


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
    requested = re.findall(r"^#print axioms (\S+)", (HERE / "Axioms.lean").read_text(), re.M)
    errors = []
    if not requested:
        errors.append("Axioms.lean requests no report")
    for name in requested:
        if name not in reports:
            errors.append(f"no axiom report for {name}")
    for name in reports:
        if name not in requested:
            errors.append(f"report for {name}, which Axioms.lean does not request")
    for name, axioms in sorted(reports.items()):
        extra = sorted(axioms - STANDARD)
        if extra:
            errors.append(f"{name} depends on axioms outside propext, Classical.choice, Quot.sound: {', '.join(extra)}")
    for name in requested:
        if name in reports:
            print(f"{name}: {', '.join(sorted(reports[name])) or 'no axioms'}")
    if errors:
        print("\n".join(errors), file=sys.stderr)
        sys.exit(1)
    print(f"OK: {len(requested)} theorems, standard axioms only")


if __name__ == "__main__":
    main()
