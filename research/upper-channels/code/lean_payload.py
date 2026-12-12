"""The declaration payload of a Lean data file, for comparing a moved file with its pinned historical copy.

The upper proof moved from `Grothe/UpperSix/...` (namespaces `Haagerup`, `HaagerupKernel`) to `Grothe/Upper/...`
(namespace `Grothe.Upper`) in the batch of #786, and the legacy six-channel Lean modules were later retired
once `Grothe.Upper.Bivariate` reached pure zero-base mixture weights (#1362). When a moved file is absent from
`root` (because it was retired from the live tree), `read_moved` reads its post-#786 copy from git commit `MOVED`.
The payload drops `import`, `namespace`, `open` and `end` lines only and keeps every other line verbatim
(definitions, coefficients, comments), so a changed coefficient still makes the payloads differ.
Agent-ID: claude-b9ee.
"""
from pathlib import Path
import re
import subprocess

STRUCTURE = re.compile(r"^(import|namespace|open|end)( |$)")
MOVED = "117e9ed40f0e31b7615215d9c77cab2cca92a117"

# the post-#786 counterparts of the pinned paths (pinned checkouts keep the old paths)
LIVE = {
    "Grothe/UpperSix/Haagerup/Data/OverlapData.lean": "Grothe/Upper/Rounding/Data/OverlapData.lean",
    "Grothe/UpperSix/Haagerup/Parameters.lean": "Grothe/Upper/Rounding/Parameters.lean",
    "Grothe/UpperSix/Certificate/Parameters.lean": "Grothe/Upper/Certificate/Parameters.lean",
    "Grothe/UpperSix/Certificate/Head.lean": "Grothe/Upper/Certificate/Head.lean",
}


def read_moved(root, old, git_root=None):
    """Read `LIVE[old]` from `root` if present on disk, else from commit `MOVED` in `git_root` (default `root`)."""
    p = Path(root) / LIVE[old]
    if p.is_file():
        return p.read_text()
    repo = Path(git_root if git_root is not None else root)
    return subprocess.run(
        ["git", "-C", str(repo), "show", f"{MOVED}:{LIVE[old]}"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout


def payload(text):
    """The lines of `text` other than import/namespace/open/end lines, trailing whitespace removed."""
    return [line.rstrip() for line in text.splitlines() if not STRUCTURE.match(line)]


def same_payload(live_text, pinned_text):
    return payload(live_text) == payload(pinned_text)
