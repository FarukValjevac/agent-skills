# Harness audit

Rate each part **missing**, **partial** or **in place**, with the evidence (a file, a config line, a command you ran). Read before rating: a CLAUDE.md that exists but lists a test command that fails is *partial*, not *in place*.

| Part | In place means | Where to look |
|---|---|---|
| **Guides** | A short map (about 150 lines or less) the agent loads every session: exact commands, folder map, rules as instructions, traps, a definition of done. Long docs are linked, not pasted. | `AGENTS.md`, `CLAUDE.md`, `.cursor/rules/`, `.github/copilot-instructions.md`, `docs/` |
| **Task specs** | Non-trivial work starts from a goal plus checkable acceptance criteria and an out-of-scope list. | Issue templates, `.claude/tasks/`, how the user writes requests |
| **Checks (fast)** | A linter or formatter runs after every edit and its output goes back to the agent. | `.claude/settings.json` hooks (`PostToolUse`), editor/agent config |
| **Checks (done)** | The agent cannot finish while lint, types, tests and architecture rules fail. The same commands as CI. | `.claude/settings.json` hooks (`Stop`), `.github/workflows/`, pre-commit config |
| **Architecture rules** | Layering and import rules are checked by a tool, not only written down. | `import-linter`, `dependency-cruiser`, ArchUnit, eslint `no-restricted-imports`, `deptrac`, custom tests |
| **Reviewer** | A second agent with a fixed rubric reviews the diff against the acceptance criteria before the work is reported done. | `.claude/agents/`, PR review bots |
| **Long-job memory** | Multi-session work has a feature list only checks can mark passed, a progress file, one commit per feature. | `progress.md`, `features.json`, `.claude/` |
| **Failure log** | Repeated agent mistakes are written down and turned into rules or checks. | `.claude/lessons.md`, retro notes |
| **Measurement** | There is a way to tell whether a harness change helped: a few tasks with hidden tests, run with and without it. | `evals/`, benchmark scripts |
| **Subagent tools** | Each subagent gets only the tools its job needs: every agent lists its `tools` (an agent without a `tools` line gets every tool), and no reviewing or read-only agent has `Edit`, `Write` or a `Bash` without a hook that limits it, such as `reviewer-bash.sh` for read-only git. | The `tools` line in the front matter of each file in `.claude/agents/`; `PreToolUse` hooks in `.claude/settings.json` |
| **Sandbox and permissions** | The agent's commands are limited to what the task needs; secrets are out of reach. | `.claude/settings.json` `permissions`, devcontainer, CI secrets setup |

## Report format

```
Harness audit for <repo>

| Part | Status | Evidence | Next step |
|---|---|---|---|
| Guides | partial | CLAUDE.md lists `npm test`, which fails (script is `test:unit`) | Fix commands, add definition of done |
| ... |

Biggest gaps, in the order I would fix them:
1. ...
2. ...
3. ...
```

Order the gaps by what stops bad work earliest and cheapest: wrong or missing guides first (the agent cannot follow rules it never sees), then done-checks, then the reviewer, then the rest.
