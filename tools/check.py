#!/usr/bin/env python3
"""Static checks for every scenario (no podman needed).

- structure.json lists exactly the NN-* directories, in order
- index.json is valid and every referenced file exists
- every step has a verify script and a tests/solutions/<scenario>/stepN.sh
- the "Solution" block in stepN.md is identical to the body of the solution script
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
errors: list[str] = []


def err(msg: str) -> None:
    errors.append(msg)


def solution_body(path: Path) -> str:
    lines = path.read_text().splitlines()
    while lines and (lines[0].startswith("#!") or lines[0].strip() == "set -euo pipefail"):
        lines.pop(0)
    return "\n".join(lines).strip()


SOLUTION_RE = re.compile(
    r"<details>\s*<summary>\s*Solution\s*</summary>\s*```bash\n(.*?)\n```\s*</details>",
    re.S,
)

dirs = sorted(p.name for p in ROOT.iterdir() if p.is_dir() and re.match(r"\d\d-", p.name))
structure = json.loads((ROOT / "structure.json").read_text())
listed = [i["path"] for i in structure["items"]]
only = sys.argv[1:]  # e.g. `tools/check.py 05 06` lints just those, skipping the structure check
if only:
    dirs = [d for d in dirs if d[:2] in only]
elif listed != dirs:
    err(f"structure.json paths {listed} != scenario dirs {dirs}")

for d in dirs:
    sd = ROOT / d
    try:
        idx = json.loads((sd / "index.json").read_text())
    except Exception as e:  # noqa: BLE001
        err(f"{d}/index.json: {e}")
        continue
    det = idx["details"]
    refs = [det["intro"]["text"], det["intro"].get("background"), det["intro"].get("foreground"), det["finish"]["text"]]
    for i, step in enumerate(det["steps"], 1):
        refs += [step["text"], step.get("verify")]
        if step.get("text") != f"step{i}.md" or step.get("verify") != f"step{i}-verify.sh":
            err(f"{d}: step {i} must use step{i}.md / step{i}-verify.sh")
        sol = ROOT / "tests" / "solutions" / d / f"step{i}.sh"
        md = sd / f"step{i}.md"
        if not sol.exists():
            err(f"{d}: missing {sol.relative_to(ROOT)}")
            continue
        if not md.exists():
            continue
        m = SOLUTION_RE.search(md.read_text())
        if not m:
            err(f"{d}/step{i}.md: no <details><summary>Solution</summary> ```bash block")
        elif m.group(1).strip() != solution_body(sol):
            err(f"{d}/step{i}.md: Solution block differs from {sol.relative_to(ROOT)}")
    for r in filter(None, refs):
        if not (sd / r).exists():
            err(f"{d}: index.json references missing file {r}")
    if idx.get("backend", {}).get("imageid") != "ubuntu":
        err(f"{d}: backend.imageid must be 'ubuntu'")

if errors:
    print("\n".join(f"FAIL {e}" for e in errors))
    sys.exit(1)
print(f"OK {len(dirs)} scenarios")
