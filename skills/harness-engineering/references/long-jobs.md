# Long jobs: memory across sessions

Work that spans several sessions, or more than one context window, fails in two typical ways: the agent forgets what was already done and redoes or breaks it, or it marks a feature finished that never passed. Three files and one habit prevent both.

## Files

Keep them at the project root, or in `.claude/` if the user prefers them out of sight.

**`features.json`**: the job as a list. Only the done checks may set `passes` to `true`: the agent flips it after `.claude/hooks/run-checks.sh done` exits 0 for that feature, never on its own judgment.

```json
[
  { "id": "csv-export", "goal": "Invoices can be exported as CSV", "spec": ".claude/tasks/csv-export.md", "passes": false },
  { "id": "csv-filters", "goal": "The export honours the list filters", "spec": ".claude/tasks/csv-filters.md", "passes": false }
]
```

**`progress.md`**: newest entry first, a few lines per session: what was finished, what was tried and failed, what is next. The next session reads it first.

**One commit per feature**, made when its checks pass, with a message that names the feature id. `git log` then shows exactly what is done, and a broken feature can be reverted on its own.

## The habit: a handoff note

Before the context fills up, or at the end of a session with work still open, write a handoff entry at the top of `progress.md`:

```
## <date> handoff
- Working on: csv-filters (spec .claude/tasks/csv-filters.md)
- Done so far: filter parsing in src/export/filters.ts, tests in tests/export/filters.test.ts pass
- Open: date-range filter fails for empty ranges (test_empty_range)
- Next step: handle empty range in parseRange, then run the done checks
- Watch out: the export test suite needs `docker compose up db` first
```

The next session (or the same one after the context is compacted) starts from this note, `features.json` and `git log`, instead of from memory.

## Start-of-session routine

Add this to AGENTS.md when the project has long jobs:

```
- At the start of a session on a long job, read progress.md (newest entry), features.json and
  `git log --oneline -10` before changing anything. Work on one feature at a time.
```
