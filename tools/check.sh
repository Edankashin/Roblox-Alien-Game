#!/usr/bin/env bash
# Everything CI runs (.github/workflows/check.yml), in its order, so a red run can be seen before the push:
# strict analysis, the data lint, the tool tests and headless specs, the extra lints.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"
./tools/analyze.sh
python3 -I tools/lint_data.py
python3 -I tools/lint_locals.py
./tools/test.sh
./tools/lint.sh
echo "check: all of CI's steps pass"
