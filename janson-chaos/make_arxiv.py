"""Package the paper with exactly the Lean snapshot cited in Appendix B.

Run with Python 3 in a checkout containing the cited Git commit.
Agent-ID: codex-4db8
"""

from io import BytesIO
from pathlib import Path
from subprocess import check_output
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
REV = "a28cfe25dcec1c3691c9a8b66160f7c0877a9d6e"
SUPPORT = ("lakefile.toml", "lake-manifest.json", "lean-toolchain", "check_axioms.py")


def main():
    tex = (HERE / "main.tex").read_bytes()
    if REV.encode() not in tex:
        raise SystemExit("Check the source revision in Appendix B before packaging.")
    data = check_output(
        ["git", "archive", "--format=zip", REV + ":janson-chaos"], cwd=HERE.parent
    )
    files = {"main.tex": tex}
    with ZipFile(BytesIO(data)) as package:
        for name in package.namelist():
            if name.endswith(".lean") or name in SUPPORT:
                files["anc/" + name] = package.read(name)
    for name in (*SUPPORT, "Axioms.lean", "JansonChaos.lean"):
        if "anc/" + name not in files:
            raise SystemExit(f"Missing package file: {name}")
    license_path = "Chaos/GaussianHilbertCompat/LICENSE"
    files["anc/" + license_path] = (HERE / license_path).read_bytes()
    with ZipFile(HERE / "arxiv.zip", "w") as archive:
        for path, content in sorted(files.items()):
            # Fixed ZIP metadata keeps repeated exports byte-identical.
            info = ZipInfo(path)
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            archive.writestr(info, content, compress_type=ZIP_DEFLATED)


if __name__ == "__main__":
    main()
