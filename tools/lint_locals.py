#!/usr/bin/env python3
"""Guard against Luau's limit of 200 local registers in one scope.

Round 15: one more top-level local in src/client/UI/Reveal.luau stopped the whole client from loading in Studio with
"Out of local registers ... exceeded limit 200". Strict analysis does not catch it, and the pinned command-line Luau
counts differently from Studio's compiler (it rejects files that Studio runs), so it cannot be the judge. This lint
counts top-level `local` names per file instead. It is a blunt count (Studio folds constant locals, so the real limit
is reached later than 200 names), which is why a file already over the limit has a recorded ceiling: the count at
which it last loaded in Studio. A file may not pass its ceiling; any other file may not pass LIMIT.
To add state to a file at its ceiling, hang it off an existing table (see `Reveal._keys`) or move code to a module.
"""
import re
import sys
from pathlib import Path

LIMIT = 195
CEILINGS = {
    "src/client/UI/Reveal.luau": 251,  # loaded in Studio at this count on 2026-12-23; 259 did not
}
NAME = re.compile(r"^local\s+(function\s+)?([A-Za-z_]\w*(\s*:\s*[^=,]+)?(\s*,\s*[A-Za-z_]\w*(\s*:\s*[^=,]+)?)*)")


def count(source: str) -> int:
    total = 0
    for line in source.split("\n"):
        match = NAME.match(line)
        if not match:
            continue
        if match.group(1):
            total += 1
        else:
            names = re.sub(r":[^,=]*", "", match.group(2))
            total += len(re.findall(r"(?:^|,)\s*[A-Za-z_]\w*", names))
    return total


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    failed = False
    for path in sorted((root / "src").rglob("*.luau")):
        rel = str(path.relative_to(root))
        n = count(path.read_text())
        ceiling = CEILINGS.get(rel, LIMIT)
        if n > ceiling:
            failed = True
            print(f"locals: {rel} has {n} top-level locals, over its ceiling of {ceiling}")
    if failed:
        return 1
    print("locals: clean")
    return 0


if __name__ == "__main__":
    sys.exit(main())
