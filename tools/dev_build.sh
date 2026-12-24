#!/usr/bin/env bash
# Build local test places in one step (Round 16 workflow audit; replaces the per-session scratch helper).
#   tools/dev_build.sh <tag> [world ...]        worlds: default world2 world3 ... home   (default: default)
#   tools/dev_build.sh --prod <tag> [world ...] builds the production project files (no DevFlags folder: every flag at its default)
# Dev places carry ReplicatedStorage.DevFlags (FieldHud = true), read by src/shared/data/Flags.luau; nothing in the tree is edited.
# Runs strict analysis and the locals lint first and refuses to build on a failure, because a place that fails to load
# costs a whole Studio open/close cycle. Output: build/<tag>_<world>.rbxl
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"
export PATH="$HOME/.rokit/bin:$HOME/.local/bin:$PATH"
prefix="dev."
if [[ "${1:-}" == "--prod" ]]; then
  prefix=""
  shift
fi
tag="${1:?usage: tools/dev_build.sh [--prod] <tag> [world ...]}"
shift || true
worlds=("$@")
if [[ ${#worlds[@]} -eq 0 ]]; then
  worlds=(default)
fi
./tools/analyze.sh | tail -1
python3 -I tools/lint_locals.py
mkdir -p build
for world in "${worlds[@]}"; do
  rojo build "${prefix}${world}.project.json" -o "build/${tag}_${world}.rbxl" | tail -1
done
