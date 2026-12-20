#!/usr/bin/env python3
"""Build a review ZIP for the owner and copy it to ~/Downloads (owner request, Round 9 section 1).

    python3 -I tools/review_zip.py <name> <path> [<path> ...]

<name> becomes ~/Downloads/<name>.zip (e.g. Catch-an-Alien-Round-8-Review). Each path is a file or a folder in the
repo. The script refuses to write an archive that is 25 MB or more, or that contains a file matching a secret or
personal-data pattern (keys, tokens, cookies, e-mail addresses, the owner's account name), or a file type that is
never for review (.env, audio, .rbxl place files, raw tiktok frames). It prints the list of what went in.
"""
from __future__ import annotations

import os
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIMIT = 25 * 1024 * 1024
NEVER_SUFFIX = {".env", ".pem", ".key", ".mp3", ".wav", ".ogg", ".rbxl", ".rbxlx", ".cookie"}
NEVER_PART = ("media/tiktok/out/", ".git/", "secrets", "credentials")
SECRET = re.compile(
    rb"(api[_-]?key\s*[=:]|x-api-key|_\|WARNING:-DO-NOT-SHARE|BEGIN [A-Z ]*PRIVATE KEY|ROBLOSECURITY|"
    rb"[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.(?:edu|com|org|net)\b|edankashin|Ethan Zhuo)",
    re.IGNORECASE,
)
TEXT_SUFFIX = {".md", ".txt", ".json", ".py", ".luau", ".lua", ".csv", ".log", ".html", ".yml", ".yaml"}


def files_under(path: Path) -> list[Path]:
    if path.is_file():
        return [path]
    return sorted(p for p in path.rglob("*") if p.is_file() and p.name != ".DS_Store")


def main() -> int:
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    name = sys.argv[1]
    if not re.fullmatch(r"[A-Za-z0-9._-]+", name):
        print("review_zip: name must be letters, digits, dot, dash or underscore")
        return 2
    chosen: list[Path] = []
    for arg in sys.argv[2:]:
        p = (ROOT / arg).resolve()
        if not str(p).startswith(str(ROOT)) or not p.exists():
            print(f"review_zip: {arg} is not a path in the repo")
            return 2
        chosen.extend(files_under(p))
    problems = []
    for f in chosen:
        rel = f.relative_to(ROOT).as_posix()
        if f.suffix.lower() in NEVER_SUFFIX or any(part in rel.lower() for part in NEVER_PART):
            problems.append(f"{rel}: file type or folder is never for review")
        elif f.suffix.lower() in TEXT_SUFFIX:
            hit = SECRET.search(f.read_bytes())
            if hit:
                problems.append(f"{rel}: matches a secret or personal-data pattern ({hit.group(0)[:20]!r})")
    if problems:
        print("review_zip: refused\n  " + "\n  ".join(problems))
        return 1
    out = Path.home() / "Downloads" / f"{name}.zip"
    tmp = out.with_suffix(".zip.part")
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
        for f in chosen:
            z.write(f, f.relative_to(ROOT).as_posix())
    size = tmp.stat().st_size
    if size >= LIMIT:
        tmp.unlink()
        print(f"review_zip: {size / 1e6:.1f} MB is over the 25 MB limit; split the paths into two archives")
        return 1
    with zipfile.ZipFile(tmp) as z:
        bad = z.testzip()
        if bad:
            tmp.unlink()
            print(f"review_zip: archive check failed at {bad}")
            return 1
        names = z.namelist()
    os.replace(tmp, out)
    print(f"review_zip: {out} ({size / 1e6:.1f} MB, {len(names)} files, opens cleanly)")
    for n in names:
        print("  " + n)
    return 0


if __name__ == "__main__":
    sys.exit(main())
