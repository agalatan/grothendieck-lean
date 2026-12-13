#!/usr/bin/env python3
"""Check an axiom report (`lake env lean scratch/Axioms.lean`, or another report) read from stdin.

Stdin must be the complete `#print axioms` output: only records and whitespace.
Diagnostics, malformed or truncated records, and unknown or conflicting modes fail.

Fails unless
* every listed theorem uses only `propext`, `Classical.choice`, `Quot.sound` and the allowed `native_decide` facts
  (the finite exact computations documented in README.md and docs/LEAN_NATIVE_INVENTORY.md),
* the mass-row certificate and law bound use only the three standard axioms in the default report,
* the Lean file requests every required headline theorem, and the report covers every
  requested theorem, including results outside the headline list,
* the complete input consists of well-formed axiom reports and whitespace only.

The lists are data files, one name per line, sorted, union-merged by git (.gitattributes), checked for order and
duplicates by `tools/gen_root_imports.py --check`:
* default report: data/axioms/required.txt, data/axioms/native.txt;
* --upper requires both modes/upper.required.txt and modes/upper.native.txt under data/axioms/;
  it is the only audit mode at present (one flag at most).
"""
import argparse, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AXDIR = os.path.join(ROOT, "data", "axioms")
STANDARD = {"propext", "Classical.choice", "Quot.sound"}
MASS_ROW_THEOREMS = {"Grothe.Lower.certMassRow", "Grothe.Lower.mass_law_bound"}
MODES = ("upper",)


def names(path):
    with open(path, encoding="utf-8") as f:
        return {l.split("#", 1)[0].strip() for l in f if l.split("#", 1)[0].strip()}


def audit_policy(mode):
    """The required results and the native allowlist of one mode, from the data files."""
    native_path = os.path.join(AXDIR, "native.txt")
    if mode == "default":
        return names(os.path.join(AXDIR, "required.txt")), names(native_path)
    required = names(os.path.join(AXDIR, "modes", f"{mode}.required.txt"))
    mode_native = os.path.join(AXDIR, "modes", f"{mode}.native.txt")
    if mode == "upper" or os.path.exists(mode_native):
        native_path = mode_native
    return required, names(native_path)


# the default lists, as module constants (used by the tests and by other tools)
REQUIRED, NATIVE = audit_policy("default")


def requested_theorems(mode):
    """Read the actual print commands separately from the required headline registry."""
    filename = "UpperAxioms.lean" if mode == "upper" else "Axioms.lean"
    with open(os.path.join(ROOT, "scratch", filename), encoding="utf-8") as f:
        return set(re.findall(r"^\s*#print\s+axioms\s+(\S+)", f.read(), re.M))


# A name may contain apostrophes; its closing quote precedes the report phrase.
# Lean pretty-prints long axiom lists over several lines.
REPORT = re.compile(
    r"'(?P<name>(?:[^\s«»]|«[^»]*»)+?)'\s+"
    r"(?:depends\s+on\s+axioms:\s*\[(?P<axioms>[^\[\]]*)\]"
    r"|does\s+not\s+depend\s+on\s+any\s+axioms)(?=\s|$)"
)


def parse_reports(text):
    """Consume every input character; diagnostics and partial records are errors."""
    reports = []
    pos = 0
    while pos < len(text):
        if text[pos].isspace():
            pos += 1
            continue
        match = REPORT.match(text, pos)
        if match is None:
            line = text.count("\n", 0, pos) + 1
            raise ValueError(f"unexpected or malformed output at line {line}: {text[pos:pos + 80]!r}")
        raw = match.group("axioms")
        axioms = [] if raw is None or not raw.strip() else [a.strip() for a in raw.split(",")]
        if any(not a or any(c.isspace() for c in a) for a in axioms):
            raise ValueError(f"malformed axiom list for {match.group('name')}")
        reports.append((match.group("name"), axioms))
        pos = match.end()
    if not reports:
        raise ValueError("no axiom reports found")
    return reports


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    if MODES:  # an empty mutually exclusive group breaks argparse's usage text on Python <= 3.12
        modes = parser.add_mutually_exclusive_group()
        for mode in MODES:
            modes.add_argument(f"--{mode}", action="store_const", const=mode, dest="mode",
                               help=f"check the {mode} report")
    parser.set_defaults(mode="default")
    args = parser.parse_args(argv)
    try:
        required, native = audit_policy(args.mode)
        requested = requested_theorems(args.mode)
    except OSError as error:
        print(f"cannot read {args.mode} axiom policy: {error}", file=sys.stderr)
        return 1
    try:
        reports = parse_reports(sys.stdin.read())
    except ValueError as error:
        print(f"invalid axiom report: {error}", file=sys.stderr)
        return 1
    allowed = STANDARD | native
    bad = []
    for name, axioms in reports:
        theorem_allowed = STANDARD if args.mode == "default" and name in MASS_ROW_THEOREMS else allowed
        bad.extend((name, axiom) for axiom in axioms if axiom not in theorem_allowed)
    for n, a in bad:
        print(f"DISALLOWED AXIOM in {n}: {a}")
    omitted = required - requested
    for n in sorted(omitted):
        print(f"MISSING #print axioms command for required theorem: {n}")
    missing = requested - {n for n, _ in reports}
    for n in sorted(missing):
        print(f"MISSING from the report: {n}")
    used = {a for _, axioms in reports for a in axioms} & native
    print(f"checked {len(reports)} theorems; native_decide facts used: {len(used)} of {len(native)}")
    return 1 if bad or omitted or missing else 0


if __name__ == "__main__":
    raise SystemExit(main())
