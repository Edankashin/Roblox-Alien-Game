"""Tests for tools/lint_data.lint_source_size: no file under src/ may reach Studio's Source limit (200,000 characters; the lint stops at 180,000).

Standard library only. Run:  python3 -I -m unittest discover -s tools/tests -p 'test_*.py'
"""
from __future__ import annotations

import pathlib
import sys
import tempfile
import unittest

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import lint_data  # noqa: E402


class SourceSize(unittest.TestCase):
    def test_shipped_sources_are_under_the_limit(self):
        self.assertEqual(lint_data.lint_source_size(ROOT), [])
        biggest = max(len(p.read_text(encoding="utf-8")) for p in (ROOT / "src").rglob("*.luau"))
        self.assertLess(biggest, lint_data.SOURCE_LIMIT)

    def test_a_file_at_the_limit_fails_and_one_under_passes(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            (root / "src/shared").mkdir(parents=True)
            (root / "src/shared/Big.luau").write_text("a" * lint_data.SOURCE_LIMIT, encoding="utf-8")
            (root / "src/shared/Ok.luau").write_text("a" * (lint_data.SOURCE_LIMIT - 1), encoding="utf-8")
            found = lint_data.lint_source_size(root)
            self.assertEqual(len(found), 1)
            self.assertIn("Big.luau", found[0])

    def test_generated_kit_is_split(self):
        for name in ("WorldKit", "WorldKitTowers", "WorldKitReef"):
            self.assertTrue((ROOT / f"src/shared/data/{name}.luau").exists(), name)


if __name__ == "__main__":
    unittest.main()
