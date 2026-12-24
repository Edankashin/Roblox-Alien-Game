# Pending GitHub workflow change (owner action)

The compiler-limit lint (`tools/lint_locals.py`) runs locally in `tools/check.sh` and in `tools/dev_build.sh`. It is not in CI because the
push login used by the sessions has no `workflow` scope, so a commit that touches `.github/workflows/check.yml` is rejected.

To add it, someone with that permission edits `.github/workflows/check.yml` and puts this step straight after the step that runs
`tools/lint_data.py`:

```yaml
      - name: Locals lint (Luau 200-locals limit)
        run: python3 tools/lint_locals.py
```

Why it matters: a file that passes analysis and every test can still stop the whole client loading (Round 15, `UI/Reveal.luau`).
Check after the edit: the workflow run shows the new step and prints `locals: clean`.
