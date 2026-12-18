# Measure what the harness adds

Without measurement, harness work is opinion. With a few tasks and hidden tests, you can see whether a change helped, and which parts carry their weight.

## Pick the tasks

- **4 to 8 tasks** that look like the project's real work: a bug fix, a small feature, a refactor, a change that crosses two modules. Take them from closed issues or recent commits.
- Each one has a **task spec** (`assets/task-spec.md`) the agent sees, and **hidden tests** it doesn't: tests that check the acceptance criteria, kept outside the working copy and copied in only for grading.
- **Hold some back.** Tasks you tuned the harness on will look better than they are. Keep at least two you never look at while changing the harness.

## Configurations

| Name | What is on |
|---|---|
| bare | The model and its tools. No AGENTS.md or CLAUDE.md, no hooks, no reviewer. |
| full | Everything. |
| no-guides | Full, without AGENTS.md / CLAUDE.md. |
| no-checks | Full, without the hooks. |
| no-reviewer | Full, without the reviewer subagent and its AGENTS.md line. |

"Bare" versus "full" shows whether the harness helps at all. Each "no-X" removes one part and shows what that part adds.

In Claude Code, switch parts off per run in a fresh copy of the repo: remove or rename the files, or start the session with `--settings` pointing to a settings file without the hooks. Use the same model and the same limits for every configuration.

## Run

For each task × configuration:

1. Make a fresh copy at the same commit (`git worktree add ../eval-<task>-<config> <commit>`).
2. Apply the configuration.
3. Start a new session with only the task spec as the prompt. Do not help.
4. When the agent stops, copy in the hidden tests and run them. Pass or fail, nothing in between.
5. Write down: pass/fail, time, number of turns or tool calls, and one line on how it failed.

Run each pair **at least 3 times**. Agents are not deterministic: one run per task tells you little, and a difference of one task is noise.

## Report

A layout to follow (the numbers are made up):

```
| Configuration | Passed | Avg time | Avg turns |
|---|---|---|---|
| bare | 2/18 (11%) | 3.1 min | 9 |
| full | 15/18 (83%) | 7.4 min | 21 |
| no-checks | 9/18 (50%) | 5.0 min | 14 |
```

Add a table per task, and a short "What it shows" and "What it doesn't show yet". Be strict with the second list: few tasks, few repeats, tasks the harness was tuned on, a single model.

## What usually shows up

- The bare agent stops early: it says "done" before the change is made or tested, because nothing tells it otherwise.
- Guides tend to matter most. Without them the agent spends its steps discovering the project, and misses conventions the hidden tests check.
- The full harness takes more steps and more time. That is the cost of being checked; compare it with the time a person spends fixing an unchecked result.
