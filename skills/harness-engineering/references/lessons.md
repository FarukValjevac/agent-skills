# Turn repeated failures into rules

Every time the agent fails the same way twice, change its environment so it doesn't fail that way a third time. That is the whole loop. The model doesn't learn between sessions; the harness does.

## The failure log

Keep `.claude/lessons.md` in the project. Add one line whenever the agent went wrong in a way someone noticed: a check sent it back, the reviewer rejected it, the user corrected it, or it got stuck.

```
| Date | Category | What happened | Rule or check added |
|---|---|---|---|
| 2026-12-07 | edit-miss | Edited utils.py from memory; replaced text was not in the file | |
```

Write what happened, not who was at fault. One line, concrete, with the file or command.

## Categories

Use these, or add your own when nothing fits. Each one has a starting rule to adapt:

| Category | Sign | Starting rule |
|---|---|---|
| edit-miss | An edit failed because the text to replace was not in the file | Read a file before editing it, and copy the text to replace exactly. |
| wrong-command | A command the agent ran does not exist or is not how this project does it | Use only the commands listed in AGENTS.md. (Then check that they are listed.) |
| stuck | The same failing call repeated | If a tool call fails twice, stop, read the error and try a different approach. |
| check:lint | The done stage failed on lint or format | Run `<lint command>` before you finish and fix every finding. |
| check:types | The done stage failed on types | Give every new function full type hints and run `<type check>` before you finish. |
| check:tests | The done stage failed on tests | Run `<test command>` after every change and fix failing tests before you finish. |
| check:architecture | An import or layering rule was broken | State the rule in AGENTS.md next to the folder map. |
| review-reject | The reviewer rejected the change | Add a test for every new behaviour, and do not change code the task does not mention. |
| scope | Changed files or behaviour the task did not ask for | Only change what the task needs; list anything else you noticed for the user instead. |
| false-done | Said it was finished when it wasn't | Run the done checks yourself and show their result before you say you are finished. |
| guessed | Assumed a file, API or config without reading it | Look before you change: read the files you depend on. Never guess their contents. |

## When a category shows up twice

1. **Prefer a check over a rule.** If a tool can detect the mistake, add it to the done stage (`.claude/harness-checks.conf`) or the fast stage. A check works every time; a rule works when it's read and remembered.
2. **Otherwise write one rule** for AGENTS.md: one line, an instruction, specific to this project. "Run `pnpm test:unit` before finishing", not "Be careful with tests".
3. **Show it to the user** with the log lines that justify it. The user decides; never add rules to AGENTS.md on your own.
4. **Note the fix** in the last column of the log.

## Keep AGENTS.md short

A rule that no longer earns its place costs attention in every session. When the log shows a category has not come back for a long time, or a check now catches it, suggest removing the rule. Aim to keep the file at about 150 lines or less.
