<img src="../../assets/logos/harness-engineering.png" width="80" alt="">

# harness-engineering

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](../../LICENSE)
[![Agent Skill](https://img.shields.io/badge/Agent%20Skill-SKILL.md-8A2BE2)](SKILL.md)

An [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills) that builds the harness around your coding agent, so its work is guided, checked and reviewed instead of trusted.

Coding agents say "done" when they aren't. They skip the tests, miss an acceptance criterion, change code nobody asked about, and make the same mistake again next week. A better model makes this rarer, not impossible. What stops it is the harness: what the agent is told, what it is checked against, and who reviews its work. This skill audits that harness in your repository and builds the missing parts.

## Quick start

1. Install the skill (see [Installation](#installation)).
2. Open your project in your coding agent.
3. Type one prompt: **"Audit the harness for this repo and build what's missing."** (or name one part: "Make sure the agent can't finish while tests fail")
4. Review the changes and commit them yourself. The skill never commits.

## What you get

- **An audit** of eleven parts of your harness (guides, task specs, fast and done checks, architecture rules, reviewer, long-job memory, failure log, measurement, subagent tools, permissions), each rated with evidence, and the three biggest gaps.
- **Checks the agent cannot skip.** In Claude Code, hooks run your linter after every edit and your full CI checks before the agent may finish. Failures go back to the agent as a short report. After 3 failed attempts it stops and tells you the work is not done.
- **A reviewer subagent** with a fixed rubric that sees only the task and the diff, checks every acceptance criterion and approves or rejects with reasons. A hook limits its shell to read-only git, so it cannot fix what it judges.
- **Task specs** with checkable acceptance criteria and an out-of-scope list.
- **A failure log** that turns repeated mistakes into a check or a one-line rule, which you approve.
- **An eval plan** to measure what the harness adds: bare versus full, and one part off at a time.

## Installation

In Claude Code, from the [agent-skills](../../README.md) marketplace:

```
/plugin marketplace add FarukValjevac/agent-skills
/plugin install harness-engineering@faruk-agent-skills
```

Or copy this folder into `~/.claude/skills/harness-engineering` (all projects) or `.claude/skills/harness-engineering` (one project). See the [main README](../../README.md#installation) for other agents.

It is also listed for free on Agensi: [Coding Agent Guardrails: Checks, Reviewer, Evals](https://www.agensi.io/skills/coding-agent-guardrails-checks-reviewer-evals). Install it there with one click, or manually as above.

## Usage

The entry point is one prompt in your own words, for example:

> Audit the agent harness in this repo and tell me the biggest gaps.

> Set up hooks so Claude can't say it's done while lint or tests fail.

> Add a reviewer agent that checks changes against the acceptance criteria.

> I want to know if our CLAUDE.md and hooks actually help. Set up a small eval.

## Contents

```
.
├── SKILL.md                     # the workflow the agent follows
├── scripts/
│   ├── run-checks.sh            # runs the fast or done checks; the hooks call it
│   └── reviewer-bash.sh         # limits the reviewer's shell to read-only git
├── assets/
│   ├── harness-checks.conf      # which commands run in each stage
│   ├── settings-hooks.json      # the hook entries for .claude/settings.json
│   ├── reviewer-agent.md        # the reviewer subagent and its rubric
│   ├── settings-reviewer.json   # the hook entry for reviewer-bash.sh
│   └── task-spec.md             # task template with acceptance criteria
└── references/
    ├── audit.md                 # what each harness part looks like when it is in place
    ├── checks.md                # installing and tuning the checks
    ├── reviewer.md              # reviewer loop rules
    ├── long-jobs.md             # feature list, progress notes, handoff note
    ├── lessons.md               # failure categories and how they become rules
    └── evals.md                 # measuring what the harness adds
```

## Requirements

- An agent that can read files and run shell commands in your repository.
- For hooks and the reviewer subagent: [Claude Code](https://docs.claude.com/en/docs/claude-code). Other agents get the same checks as a written definition of done, with CI as the hard gate.
- `run-checks.sh` needs a POSIX shell, `git` and `cksum`, all standard on macOS and Linux.
- `reviewer-bash.sh` needs a POSIX shell and [`jq`](https://jqlang.org). Without `jq` it refuses every shell command of the reviewer.

## Background

The skill comes out of [Harness-Lab](https://github.com/FarukValjevac/Harness-Lab), a small agent harness that gets a 3B local model to pass coding tasks it fails on its own, with ablations that switch off one part at a time.

## Related

- [agents-md-from-codebase](../agents-md-from-codebase/): writes the AGENTS.md this skill builds on.
- [github-story-to-merge](../github-story-to-merge/): takes the specified work from user story to merged pull request.

## License

[MIT](../../LICENSE) © Faruk Valjevac · [faruk-valjevac.at](https://faruk-valjevac.at)
