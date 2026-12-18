# Checks the agent cannot skip

Guides tell the agent what to do; checks tell it, with evidence, that it hasn't. An agent that says "done" is guessing. A failing test is a fact it has to deal with.

## Find the real commands

Take them from what the project already enforces, in this order: CI workflows (`.github/workflows/`, `.gitlab-ci.yml`), then manifest scripts (`package.json`, `pyproject.toml`, `Makefile`, `justfile`), then linter configs. Run each one once on the current tree and note how long it takes and whether it passes.

- **fast** (after every edit): only what finishes in a few seconds: a linter, a formatter check, a type check on a small project. If nothing is that fast, leave the fast stage empty.
- **done** (before finishing): everything CI runs that can run locally: lint, format check, types, tests, architecture rules.

If a done-check already fails on the untouched tree, tell the user before installing the hook. Otherwise the agent is blocked by problems it did not cause. Either fix them first or leave that command out and say so.

## Install for Claude Code

1. Copy `scripts/run-checks.sh` from this skill to `.claude/hooks/run-checks.sh` and make it executable.
2. Copy `assets/harness-checks.conf` to `.claude/harness-checks.conf` and replace the example commands with the real ones.
3. Merge `assets/settings-hooks.json` into `.claude/settings.json`. If the file exists, add the two hook entries to its `hooks` object; keep everything else as it is. Raise the Stop `timeout` (seconds) if the done stage takes longer than 10 minutes.
4. Test by hand: `.claude/hooks/run-checks.sh done` should exit 0 on a clean tree. Break something on purpose (a lint error), run it again, and confirm exit code 2 with a short report. Undo the break.
5. Hooks load when a session starts: tell the user to start a new session (or review the hooks in `/hooks`) for them to take effect.

## How it behaves

- **After an edit** a failing fast check sends its report back to the agent at once, while the change is still fresh.
- **When the agent tries to finish** the done checks run. If one fails, the agent is sent back with the first 25 lines of each failing command and told to fix the cause, not the check.
- **No endless loops.** After 3 attempts (`HARNESS_MAX_BLOCKS`) the hook lets the agent stop and shows the user that the work is not done.
- **No cost on plain answers.** The Stop hook runs after every reply. In a git repository the done stage is skipped when nothing changed since it last passed.

## Architecture rules

Rules like "core must not import the CLI" or "only `src/db/` talks to the database" belong in a check, not only in AGENTS.md. Use the ecosystem's tool and add it to the done stage:

| Ecosystem | Tool |
|---|---|
| Python | `import-linter` (`lint-imports`) |
| JavaScript / TypeScript | `dependency-cruiser`, or eslint `no-restricted-imports` |
| Java / Kotlin | ArchUnit tests |
| PHP | `deptrac` |
| Go | `go-arch-lint`, or a test that walks `go list -deps` |

If none fits, a small test that reads source files and asserts on imports is enough.

## Make failures readable

The agent fixes what it can read. Prefer quiet, one-line-per-problem output: `ruff check --output-format concise`, `pytest -q`, `eslint --format unix`, `tsc --pretty false`. Avoid commands that print progress bars or hundreds of lines of passing output.

## Other agents

Agents without hooks cannot be blocked from finishing. Write the done stage into AGENTS.md as the definition of done ("Before you say you are finished, run `.claude/hooks/run-checks.sh done` and fix every failure"), and keep CI as the gate that cannot be skipped.
