"""Package the paper with exactly the Lean snapshot cited in Appendix A.

    python3 make_arxiv.py           write arxiv.zip (main.tex, and the Lean package under anc/)
    python3 make_arxiv.py --check   write nothing; check that the pinned revision is current

Run with Python 3 in a checkout containing the cited Git commit. The Lean
sources are read from that commit, not from the working tree, so the archive
holds what the paper cites. `--check` fails if a packaged file of the working
tree differs from the pinned revision, or if `README.md` cites another one.
"""

import sys
from io import BytesIO
from pathlib import Path
from subprocess import check_output
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
REV = "29fb43b22ecaecafcccc784c5c8f5f2edd2b3bd3"
SUPPORT = ("lakefile.toml", "lake-manifest.json", "lean-toolchain", "check_axioms.py")


def packaged(name):
    return name.endswith(".lean") or name in SUPPORT


def collect():
    tex = (HERE / "main.tex").read_bytes()
    if REV.encode() not in tex:
        raise SystemExit("Check the source revision in Appendix A before packaging.")
    data = check_output(
        ["git", "archive", "--format=zip", REV + ":janson-chaos"], cwd=HERE.parent
    )
    # The license is not a proof file: taken from the checkout.
    files = {"main.tex": tex, "anc/LICENSE": (HERE / "LICENSE").read_bytes()}
    with ZipFile(BytesIO(data)) as package:
        for name in package.namelist():
            if packaged(name):
                files["anc/" + name] = package.read(name)
    for name in (*SUPPORT, "Axioms.lean", "JansonChaos.lean"):
        if "anc/" + name not in files:
            raise SystemExit(f"Missing package file: {name}")
    return files


def check(files):
    """Compare the pinned Lean package with the working tree."""
    errors = []
    if REV not in (HERE / "README.md").read_text():
        errors.append("README.md does not cite the pinned revision")
    here = {
        path.relative_to(HERE).as_posix()
        for path in (*HERE.glob("*"), *(HERE / "Chaos").rglob("*"))
        if path.is_file() and packaged(path.relative_to(HERE).as_posix())
    }
    pinned = {name[len("anc/"):] for name in files if name.startswith("anc/")} - {"LICENSE"}
    for name in sorted(here - pinned):
        errors.append(f"not in the pinned revision: {name}")
    for name in sorted(pinned - here):
        errors.append(f"only in the pinned revision: {name}")
    for name in sorted(here & pinned):
        if (HERE / name).read_bytes() != files["anc/" + name]:
            errors.append(f"differs from the pinned revision: {name}")
    if errors:
        raise SystemExit("\n".join(errors))
    print(f"OK: {len(pinned)} package files match revision {REV[:9]}")


def main():
    if sys.argv[1:] not in ([], ["--check"]):
        raise SystemExit(__doc__)
    files = collect()
    if sys.argv[1:]:
        check(files)
        return
    with ZipFile(HERE / "arxiv.zip", "w") as archive:
        for path, content in sorted(files.items()):
            # Fixed ZIP metadata keeps repeated exports byte-identical.
            info = ZipInfo(path)
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            archive.writestr(info, content, compress_type=ZIP_DEFLATED)


if __name__ == "__main__":
    main()
