#!/usr/bin/env python3
"""Check that `Grothe/Janson/` is still a faithful copy of `janson-chaos/Chaos/Core/`.

    python3 scripts/check_janson_copy.py [--root DIR]

Every `Grothe/Janson/X.lean` must equal `janson-chaos/Chaos/Core/X.lean` once the copy is normalised
back, which undoes exactly the changes made when copying:

- the line `import Grothe.RealOpaque` is dropped;
- `import Grothe.Janson.*`, `namespace Grothe.Janson...` and `end Grothe.Janson...` become
  `import Chaos.Core.*`, `namespace Chaos.Core...` and `end Chaos.Core...`;
- the provenance note of the module doc ("Copied from `janson-chaos/Chaos/Core/X.lean` ...", three
  lines) is dropped with one adjacent blank line, and a module doc left with only its heading (added
  to carry the note) is dropped too.

Exit 0 when every copy matches, 1 with a unified diff per mismatching file otherwise. Stdlib only.
"""
import argparse
import difflib
from pathlib import Path
import re
import sys

COPY = Path("Grothe/Janson")
ORIGINAL = Path("janson-chaos/Chaos/Core")


def provenance(name):
    return (f"Copied from `janson-chaos/Chaos/Core/{name}` (namespace `Chaos.Core` renamed\n"
            "`Grothe.Janson`) so that the main proof uses no separate package; the package `janson-chaos/`\n"
            "stays the reference for the article.\n")


LINE_RENAMES = (
    (re.compile(r"^import Grothe\.Janson\."), "import Chaos.Core."),
    (re.compile(r"^namespace Grothe\.Janson(?=\.|$)"), "namespace Chaos.Core"),
    (re.compile(r"^end Grothe\.Janson(?=\.|$)"), "end Chaos.Core"),
)
HEADING_ONLY_DOC = re.compile(r"^/-!\n# [^\n]*\n-/\n\n", re.M)


def normalise(text, name):
    """The copy `text` of module `name` (e.g. `Gaussian.lean`), rewritten as the original."""
    note = provenance(name)
    start = text.find(note)
    if start >= 0:
        end = start + len(note)
        if text.startswith("\n", end):
            end += 1
        elif text[:start].endswith("\n\n"):
            start -= 1
        text = text[:start] + text[end:]
        text = HEADING_ONLY_DOC.sub("", text, count=1)
    lines = []
    for line in text.splitlines(keepends=True):
        if line.rstrip("\n") == "import Grothe.RealOpaque":
            continue
        for pattern, replacement in LINE_RENAMES:
            line = pattern.sub(replacement, line)
        lines.append(line)
    return "".join(lines)


def check(root):
    """List of (name, diff text) for every copy that differs from its original."""
    copies = sorted((root / COPY).glob("*.lean"))
    if not copies:
        return [("(none)", f"no modules found in {root / COPY}\n")]
    problems = []
    for copy in copies:
        original = root / ORIGINAL / copy.name
        if not original.is_file():
            problems.append((copy.name, f"{ORIGINAL / copy.name} does not exist\n"))
            continue
        expected = original.read_text(encoding="utf-8")
        actual = normalise(copy.read_text(encoding="utf-8"), copy.name)
        if actual != expected:
            diff = difflib.unified_diff(expected.splitlines(keepends=True), actual.splitlines(keepends=True),
                                        fromfile=str(ORIGINAL / copy.name),
                                        tofile=f"{COPY / copy.name} (normalised)")
            problems.append((copy.name, "".join(diff)))
    return problems


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent,
                        help="repository root (default: this checkout)")
    args = parser.parse_args(argv)
    problems = check(args.root)
    if not problems:
        count = len(list((args.root / COPY).glob("*.lean")))
        print(f"OK: the {count} modules of {COPY}/ match {ORIGINAL}/")
        return 0
    for name, text in problems:
        print(f"MISMATCH {name}")
        sys.stdout.write(text if text.endswith("\n") else text + "\n")
    print(f"{len(problems)} module(s) of {COPY}/ differ from {ORIGINAL}/: update the copy (or the original) "
          f"so that they agree", file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
