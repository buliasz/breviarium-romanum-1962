#!/usr/bin/env python3
"""Check that every file under divinum-officium/ is covered by files.yaml and that every
source named in files.yaml is listed in sources.yaml with a title and a licence."""
import sys
from pathlib import Path, PurePosixPath

import yaml

ROOT = Path(__file__).resolve().parent.parent


def main():
    errors = []
    sources = yaml.safe_load((ROOT / "sources.yaml").read_text(encoding="utf-8"))
    known = set()
    for s in sources:
        if not s.get("id") or not s.get("title") or not s.get("license"):
            errors.append(f"sources.yaml: entry without id, title or license: {s}")
        known.add(s.get("id"))

    entries = yaml.safe_load((ROOT / "files.yaml").read_text(encoding="utf-8"))
    targets = []
    for e in entries:
        if not e.get("sources"):
            errors.append(f"files.yaml: {e.get('from')}: no sources")
        for sid in e.get("sources", []):
            if sid not in known:
                errors.append(f"files.yaml: {e.get('from')}: unknown source '{sid}'")
        targets.append(PurePosixPath(e["to"]))

    base = ROOT / "divinum-officium"
    count = 0
    for path in sorted(base.rglob("*")):
        if not path.is_file() or path.name == "UPSTREAM":
            continue
        count += 1
        rel = PurePosixPath(path.relative_to(base).as_posix())
        if not any(rel.is_relative_to(t) for t in targets):
            errors.append(f"divinum-officium/{rel}: not covered by files.yaml")
    if not (base / "UPSTREAM").is_file():
        errors.append("divinum-officium/UPSTREAM is missing")

    for e in errors:
        print(e)
    print(f"{count} files checked, {len(errors)} errors")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
