#!/usr/bin/env python3
"""Shared deterministic Lean codegen, formatting, and SHA256SUMS helpers for `janson-chaos`.

Used by `tools/gen_third_chaos.py`, `tools/gen_fourth_chaos.py`, and future `gen_fifth_chaos.py`.
"""
from __future__ import annotations

from fractions import Fraction
import hashlib
from pathlib import Path

MAX_COL = 96


def verify_sha256sums(data_dir: Path, required: tuple[str, ...]) -> list[str]:
    """Verify every entry in `data_dir/SHA256SUMS` and check all `required` files are present."""
    manifest = data_dir / "SHA256SUMS"
    if not manifest.exists():
        return [f"missing {manifest}"]
    errors: list[str] = []
    seen: set[str] = set()
    for raw in manifest.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line:
            continue
        parts = line.split()
        if len(parts) != 2:
            errors.append(f"malformed SHA256SUMS line: {raw!r}")
            continue
        want_hex, name = parts
        seen.add(name)
        fpath = data_dir / name
        if not fpath.exists():
            errors.append(f"missing data file {name}")
            continue
        got_hex = hashlib.sha256(fpath.read_bytes()).hexdigest()
        if got_hex != want_hex:
            errors.append(f"SHA256 mismatch for {name}: expected {want_hex}, got {got_hex}")
    for req in required:
        if req not in seen:
            errors.append(f"{req} missing from SHA256SUMS")
    return errors


def check_line_widths(label: str, text: str, limit: int = 100) -> None:
    """Assert every line in `text` is at most `limit` characters."""
    for ln_no, ln in enumerate(text.splitlines(), 1):
        if len(ln) > limit:
            raise ValueError(f"{label} line {ln_no} exceeds {limit} chars ({len(ln)}): {ln!r}")


def fmt_rat_pair(pair: list[int] | int) -> str:
    """Format a `[num, den]` rational pair (or integer) as a Lean `ℚ` literal."""
    if isinstance(pair, int):
        return str(pair) if pair >= 0 else f"({pair})"
    num, den = int(pair[0]), int(pair[1])
    q = Fraction(num, den)
    if q.denominator == 1:
        return str(q.numerator) if q.numerator >= 0 else f"({q.numerator})"
    return f"({q.numerator} / {q.denominator})"


def fmt_rat_str(s: str) -> str:
    """Format a decimal/fraction string as a Lean `ℚ` literal."""
    q = Fraction(s)
    if q.denominator == 1:
        return str(q.numerator) if q.numerator >= 0 else f"({q.numerator})"
    return f"({q.numerator} / {q.denominator})"


def wrap_tokens(indent: str, tokens: list[str], close_suffix: str = "") -> list[str]:
    """Wrap comma-separated Lean list tokens within `MAX_COL`."""
    if not tokens:
        return []
    lines: list[str] = []
    cur = indent
    for i, tok in enumerate(tokens):
        sep = "," if i + 1 < len(tokens) else close_suffix
        piece = (" " if cur != indent else "") + tok + sep
        if len(cur) + len(piece) > MAX_COL and cur != indent:
            lines.append(cur)
            cur = indent + tok + sep
        else:
            cur += piece
    if cur != indent:
        lines.append(cur)
    return lines


def fmt_list_1d(field: str, vals: list, fmt_item=str, indent: str = "  ") -> list[str]:
    """Format `field := [a, b, ...]` within `MAX_COL`."""
    if not vals:
        return [f"{indent}{field} := []"]
    toks = [fmt_item(v) for v in vals]
    one = f"{indent}{field} := [" + ", ".join(toks) + "]"
    if len(one) <= MAX_COL:
        return [one]
    return [f"{indent}{field} := ["] + wrap_tokens(indent + "  ", toks) + [f"{indent}]"]


def fmt_list_2d(field: str, rows: list[list], fmt_item=str, indent: str = "  ") -> list[str]:
    """Format a 2D list field `field := [[...], ...]` within `MAX_COL`."""
    if not rows:
        return [f"{indent}{field} := []"]
    lines = [f"{indent}{field} := ["]
    for i, row in enumerate(rows):
        comma = "," if i + 1 < len(rows) else ""
        if not row:
            lines.append(f"{indent}  []{comma}")
            continue
        toks = [fmt_item(x) for x in row]
        one = f"{indent}  [" + ", ".join(toks) + f"]{comma}"
        if len(one) <= MAX_COL:
            lines.append(one)
        else:
            lines.append(f"{indent}  [")
            lines.extend(wrap_tokens(indent + "    ", toks))
            lines.append(f"{indent}  ]{comma}")
    lines.append(f"{indent}]")
    return lines


def fmt_list_3d(field: str, grid: list[list[list]], fmt_item=str, indent: str = "  ") -> list[str]:
    """Format a 3D list field `field := [[[...]], ...]` within `MAX_COL`."""
    if not grid:
        return [f"{indent}{field} := []"]
    lines = [f"{indent}{field} := ["]
    for i, mat in enumerate(grid):
        c_i = "," if i + 1 < len(grid) else ""
        if not mat:
            lines.append(f"{indent}  []{c_i}")
            continue
        lines.append(f"{indent}  [")
        for j, row in enumerate(mat):
            c_j = "," if j + 1 < len(mat) else ""
            if not row:
                lines.append(f"{indent}    []{c_j}")
                continue
            toks = [fmt_item(x) for x in row]
            one = f"{indent}    [" + ", ".join(toks) + f"]{c_j}"
            if len(one) <= MAX_COL:
                lines.append(one)
            else:
                lines.append(f"{indent}    [")
                lines.extend(wrap_tokens(indent + "      ", toks))
                lines.append(f"{indent}    ]{c_j}")
        lines.append(f"{indent}  ]{c_i}")
    lines.append(f"{indent}]")
    return lines


def write_or_check_files(
    root: Path,
    expected: dict[Path, str],
    managed_dirs: tuple[Path, ...] = (),
    check: bool = False,
) -> list[str]:
    """Write or byte-compare all `expected` files and report/delete stray `.lean` files."""
    errors: list[str] = []
    for path, content in sorted(expected.items()):
        rel = path.relative_to(root)
        check_line_widths(str(rel), content)
        if check:
            if not path.exists():
                errors.append(f"missing generated file: {rel}")
            elif path.read_text(encoding="utf-8") != content:
                errors.append(f"generated file out of date: {rel}")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            if not path.exists() or path.read_text(encoding="utf-8") != content:
                path.write_text(content, encoding="utf-8")
    for mdir in managed_dirs:
        if not mdir.exists():
            continue
        for existing in sorted(mdir.glob("*.lean")):
            if existing not in expected:
                rel = existing.relative_to(root)
                if check:
                    errors.append(f"stray generated file: {rel}")
                else:
                    existing.unlink()
    return errors
