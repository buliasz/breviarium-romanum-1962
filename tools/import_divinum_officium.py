#!/usr/bin/env python3
"""Copy the files listed in files.yaml from a Divinum Officium checkout into divinum-officium/.

Usage: import_divinum_officium.py <divinum-officium checkout> [--check]

The target directory is replaced, so files removed upstream disappear here too. With --check
nothing is written; the script exits with 1 if the copy differs from the checkout.
"""
import filecmp
import shutil
import subprocess
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
TARGET = ROOT / "divinum-officium"
SKIP = {".DS_Store"}


def planned_files(upstream: Path):
    entries = yaml.safe_load((ROOT / "files.yaml").read_text(encoding="utf-8"))
    files = {}
    for entry in entries:
        pattern = entry["from"]
        base = pattern.split("*", 1)[0].rstrip("/")
        for src in sorted(upstream.glob(pattern)):
            if src.is_file() and src.name not in SKIP:
                rel = src.relative_to(upstream / base)
                files[Path(entry["to"]) / rel] = src
    return files


def upstream_commit(upstream: Path) -> str:
    out = subprocess.run(["git", "-C", str(upstream), "log", "-1", "--format=%H %cs"],
                         capture_output=True, text=True, check=True)
    return out.stdout.strip()


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    check = "--check" in sys.argv
    if len(args) != 1:
        sys.exit(__doc__)
    upstream = Path(args[0]).resolve()
    files = planned_files(upstream)
    if not files:
        sys.exit("no files matched: is this a Divinum Officium checkout?")

    if check:
        present = {p.relative_to(TARGET) for p in TARGET.rglob("*")
                   if p.is_file() and p.name != "UPSTREAM"}
        diff = sorted(set(files) ^ present)
        diff += sorted(r for r in set(files) & present
                       if not filecmp.cmp(files[r], TARGET / r, shallow=False))
        for r in diff:
            print(f"differs: {r}")
        sys.exit(1 if diff else 0)

    if TARGET.exists():
        shutil.rmtree(TARGET)
    for rel, src in files.items():
        dest = TARGET / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dest)
    (TARGET / "UPSTREAM").write_text(
        "https://github.com/DivinumOfficium/divinum-officium " + upstream_commit(upstream) + "\n",
        encoding="utf-8")
    print(f"copied {len(files)} files")


if __name__ == "__main__":
    main()
