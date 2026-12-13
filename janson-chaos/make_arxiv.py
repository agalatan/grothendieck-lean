"""Package the paper with exactly the Lean snapshot cited in Appendix A.

Run with Python 3 in a checkout containing the cited Git commit.
"""

from io import BytesIO
from pathlib import Path
from subprocess import check_output
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
REV = "c59299c42a0284e6827dafdfe16dd059dd862555"
SUPPORT = ("lakefile.toml", "lake-manifest.json", "lean-toolchain", "check_axioms.py")


def main():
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
            if name.endswith(".lean") or name in SUPPORT:
                files["anc/" + name] = package.read(name)
    for name in (*SUPPORT, "Axioms.lean", "JansonChaos.lean"):
        if "anc/" + name not in files:
            raise SystemExit(f"Missing package file: {name}")
    with ZipFile(HERE / "arxiv.zip", "w") as archive:
        for path, content in sorted(files.items()):
            # Fixed ZIP metadata keeps repeated exports byte-identical.
            info = ZipInfo(path)
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            archive.writestr(info, content, compress_type=ZIP_DEFLATED)


if __name__ == "__main__":
    main()
