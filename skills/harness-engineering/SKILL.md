---
name: harness-engineering
description: Audit and build the harness around a coding agent in a repository, so its work is guided, checked and reviewed instead of trusted. It finds the gaps, then installs checks the agent cannot skip (hooks that run lint, types and tests before it may finish), a reviewer subagent with a fixed rubric, task specs with acceptance criteria, a failure log that turns repeated mistakes into rules, and a small eval to measure what each part adds. Use when the user wants agents to stop saying "done" when they aren't, asks to make Claude Code (or another agent) more reliable in a repo, mentions harness engineering, hooks for checks, an agent reviewer, or agent evals. Also use when the user complains that the agent claims tests pass when they fail, ignores AGENTS.md, or keeps making the same mistake.
---

# Harness engineering

Agent = model + harness. The model writes the code; the harness decides what it sees, what it may do, how its work is checked and what happens when it goes wrong. This skill works on the harness, in the user's repository.

Principles that apply throughout:

- **Checks beat rules.** If a tool can detect a mistake, make it a check. A rule in AGENTS.md works only when it is read and remembered.
- **The agent never grades itself.** Finished means the checks pass and a separate reviewer agrees, not that the agent says so.
- **Short guides.** A 150-line map read every session beats a 2,000-line manual read never.
- **Every line comes from this repo.** Run each command before you write it down. Never invent one.
- **The user decides.** Show what you will change before you change agent settings, hooks or AGENTS.md. Do not commit unless asked.

## 1. Audit

Read the repo and rate each part of the harness with [references/audit.md](references/audit.md): guides, task specs, fast and done checks, architecture rules, reviewer, long-job memory, failure log, measurement, subagent tools, permissions. Run the build, lint, type and test commands you find (ask first if they are slow or need services) and note which pass on the untouched tree.

Report the table and the three biggest gaps to the user, then ask which parts to build. If the user asked for one part only, audit just what that part needs and go to its step.

## 2. Guides

The agent needs a short, accurate map: exact commands (including a single test), one line per important folder, rules as instructions, known traps, and a **definition of done** that names the done checks.

- If there is no AGENTS.md, or it is stale, write or refresh it. If the `agents-md-from-codebase` skill is installed, use it; otherwise follow the list above and keep it under about 150 lines.
- Claude Code reads CLAUDE.md, not AGENTS.md: offer a CLAUDE.md that contains `@AGENTS.md` (or add that line to the existing one) so there is one source of truth.
- Link long docs instead of pasting them; the agent can read them when it needs them.

## 3. Task specs

Copy [assets/task-spec.md](assets/task-spec.md) to `.claude/tasks/TEMPLATE.md`. Each non-trivial task gets a goal, 3 to 6 acceptance criteria that can be checked by reading code or running a command, and an out-of-scope list. When the user gives a vague request, draft the spec from it and confirm it before coding. Acceptance criteria are what the reviewer checks against.

## 4. Checks the agent cannot skip

Follow [references/checks.md](references/checks.md):

1. Take the real commands from CI and the manifest. Split them into **fast** (seconds, after every edit) and **done** (everything CI runs locally, before finishing).
2. Install [scripts/run-checks.sh](scripts/run-checks.sh) as `.claude/hooks/run-checks.sh`, the commands in `.claude/harness-checks.conf` (from [assets/harness-checks.conf](assets/harness-checks.conf)), and merge [assets/settings-hooks.json](assets/settings-hooks.json) into `.claude/settings.json`.
3. Test it by hand: exit 0 on the clean tree, exit 2 with a short report after a deliberate break. Undo the break.
4. Turn architecture rules that are only written down into a check in the done stage.

If a done check already fails before any change, tell the user and agree what to do before you install the hook. Do not weaken, skip or delete a check to make work pass: a silenced check still shows green, and the user then trusts a result that proves nothing.

## 5. Reviewer

Follow [references/reviewer.md](references/reviewer.md): install [assets/reviewer-agent.md](assets/reviewer-agent.md) as `.claude/agents/reviewer.md`, add the project's hard rules to its rubric, install [scripts/reviewer-bash.sh](scripts/reviewer-bash.sh) with [assets/settings-reviewer.json](assets/settings-reviewer.json) so its shell is limited to read-only git, and add the review step to the definition of done in AGENTS.md. The reviewer runs after the checks pass, sees the task and the diff, and gets at most 2 rounds.

## 6. Long jobs (only if the work spans sessions)

For multi-session work, set up `features.json`, `progress.md` and one commit per feature, and the handoff note, as described in [references/long-jobs.md](references/long-jobs.md). Skip this for projects where tasks fit in one session.

## 7. Learn from failures

Create `.claude/lessons.md` and add the logging habit to AGENTS.md, as described in [references/lessons.md](references/lessons.md). When a category appears twice, propose a check first, a one-line rule second, and let the user decide.

## 8. Measure (when the user wants evidence)

To find out whether the harness helps, and which parts matter, set up a small eval: 4 to 8 real tasks with hidden tests, run bare, full and with one part off at a time, at least 3 runs each. Follow [references/evals.md](references/evals.md).

## Hand over

Tell the user:

- What you installed, file by file, and the commands in each check stage with their current result.
- What you changed in AGENTS.md, CLAUDE.md and `.claude/settings.json`.
- That hooks take effect in a new session.
- The open gaps from the audit that were not built, in the order you would build them.

Leave everything uncommitted for the user to review.
