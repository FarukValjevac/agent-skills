# agent-skills

[![validate](https://github.com/FarukValjevac/agent-skills/actions/workflows/validate.yml/badge.svg)](https://github.com/FarukValjevac/agent-skills/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Skills for coding agents such as Claude Code, Cursor, Codex and GitHub Copilot, in the [Agent Skills](https://docs.claude.com/en/docs/claude-code/skills) format: instructions the agent loads when a request fits, plus scripts and references it reads only when needed.

Everything installable is in `skills/`: three single skills and one bundle. Each is one plugin:

| Plugin | Kind | Skills |
|---|---|---|
| [agents-md-from-codebase](#agents-md-from-codebase) | Workflow | agents-md-from-codebase |
| [github-story-to-merge](#github-story-to-merge) | Workflow | github-story-to-merge |
| [harness-engineering](#harness-engineering) | Workflow | harness-engineering |
| [engineering-standards](#engineering-standards) | Standards | testing-strategy, security-baseline, stack-typescript |

- **Workflow plugins** do a job you ask for. Each holds one skill, and each is also free on [Agensi](#agensi).
- **Engineering standards** shape how the agent works on every change: how it tests, what it checks for security, how it writes TypeScript. The agent loads them on its own when the work fits. They are only available from this repository.

## Quick start (Claude Code)

```
/plugin marketplace add FarukValjevac/agent-skills

/plugin install agents-md-from-codebase@faruk-agent-skills
/plugin install github-story-to-merge@faruk-agent-skills
/plugin install harness-engineering@faruk-agent-skills
/plugin install engineering-standards@faruk-agent-skills
```

Install only the plugins you want. For other agents, manual copies and Agensi, see [Installation](#installation).

## Workflow plugins

Each one starts from a prompt in your own words, inside the repository you want to work on. In Claude Code you can also call it by name, for example `/harness-engineering`.

They work well together: the first tells the agent how your project is built and checked, the second takes changes from an idea to `main`, and the third makes sure the agent's work is checked and reviewed before it says it is done.

### agents-md-from-codebase

<img src="assets/logos/agents-md-from-codebase.png" width="48" alt="">

Reads your repository and writes a short, accurate `AGENTS.md`: tested commands, a folder map, conventions, known pitfalls and a definition of done. Refreshes an existing one instead of starting over.

- **Try:** "Write an AGENTS.md for this project."
- **You get:** a tested `AGENTS.md`, uncommitted, for you to review.
- **More:** [README](skills/agents-md-from-codebase/) · [write-up: problem, decisions, results](https://www.faruk-valjevac.at/work/agents-md-from-codebase/) · [Agensi: AGENTS.md Generator](https://www.agensi.io/skills/agents-md-generator-accurate-instructions-for-ai-agents)

### github-story-to-merge

<img src="assets/logos/github-story-to-merge.png" width="48" alt="">

Describe a feature in plain words and it takes it from user story to merged code on GitHub: sub-issues in sprints on a project board, one branch per issue, prefixed commits, a pull request that closes the issue, green CI, squash merge, ticked acceptance criteria and no leftover branches.

- **Try:** "Plan this as a user story on our project board and stop at the pull requests: customers can export invoices as CSV."
- **You get:** a user story with sub-issues on the board, then one branch and pull request per sub-issue, up to where you said to stop.
- **More:** [README](skills/github-story-to-merge/) · [write-up: problem, decisions, results](https://www.faruk-valjevac.at/work/github-story-to-merge/) · [Agensi: GitHub Story to Merge](https://www.agensi.io/skills/github-story-to-merge-from-feature-idea-to-merged-prs)

### harness-engineering

<img src="assets/logos/harness-engineering.png" width="48" alt="">

Audits the harness around your coding agent and builds what's missing: hooks that run your checks after every edit and block "done" while lint, types or tests fail, a reviewer subagent that checks the diff against the acceptance criteria, task specs, a failure log that turns repeated mistakes into rules, and an eval to measure what each part adds.

- **Try:** "Audit the harness for this repo and build what's missing."
- **You get:** an audit of your agent setup, then check hooks, a reviewer subagent and the other missing parts, uncommitted, for you to review.
- **More:** [README](skills/harness-engineering/) · [background: Harness-Lab](https://github.com/FarukValjevac/Harness-Lab) · [Agensi: Coding Agent Guardrails](https://www.agensi.io/skills/coding-agent-guardrails-checks-reviewer-evals)

## Engineering standards

One plugin, [`engineering-standards`](skills/engineering-standards/), installs all three. You rarely ask for them by name: the agent loads each one when the work fits. A project's own `AGENTS.md` wins where it says something different.

| Skill | What it does | Loads when, for example | What you get |
|---|---|---|---|
| [testing-strategy](skills/engineering-standards/testing-strategy/) | Makes the agent prove changes with tests: written from the acceptance criteria and seen failing first, deterministic and offline, and never weakened to get to green. | "Fix: discounts over 100% are accepted." | A failing regression test first, then the fix, then the full suite green |
| [security-baseline](skills/engineering-standards/security-baseline/) | A security checklist the agent applies while writing code and when reviewing a diff: secrets, input validation, tenant access checks, dependencies, logs, network. Anything it cannot meet is raised for your approval, never skipped. | "Review this diff for security problems." | Findings per checklist item, with location and fix |
| [stack-typescript](skills/engineering-standards/stack-typescript/) | Conventions for TypeScript on Node.js: project shape, scripts that match CI, strict ES modules, Zod at the boundaries, and which libraries to use or avoid. | "Scaffold a TypeScript CLI that parses invoices from CSV." | A strict ES module project whose `npm run check` matches CI |

## Installation

### Claude Code: plugin marketplace

Add the marketplace once, then install plugins by name as in the [quick start](#quick-start-claude-code). The marketplace is called `faruk-agent-skills`, so every install ends in `@faruk-agent-skills`. Releases are tagged `vX.Y.Z`.

### Claude Code: manual copy

Every skill is a folder: `skills/<skill>/`, or `skills/engineering-standards/<skill>/` for the standards. Copy it into your personal skills (every project) or into one project:

```sh
git clone https://github.com/FarukValjevac/agent-skills.git
cp -R agent-skills/skills/agents-md-from-codebase ~/.claude/skills/      # every project
cp -R agent-skills/skills/engineering-standards/*/ .claude/skills/       # this project only
```

Start a new session; skills load automatically when a request fits.

### Agensi

The three workflow skills are free on Agensi (links in each [workflow plugin](#workflow-plugins) above, or the [creator page](https://www.agensi.io/creators/davidoff)). Install them with one click or through Agensi's MCP connection. The engineering standards are not on Agensi.

### Other agents

The skills are plain Markdown and shell scripts. For agents that support the Agent Skills format, copy the skill folder into their skills directory. For agents that don't, add the contents of the skill's `SKILL.md` to the agent's rules or custom instructions, and keep any scripts in the project.

## Repository layout

Each folder in `skills/` is one plugin: either a single skill, or a bundle of skills with its own README.

```
.
├── skills/
│   ├── agents-md-from-codebase/     # skill: SKILL.md, README.md, references/, evals/
│   ├── github-story-to-merge/       # skill: SKILL.md, README.md, scripts/, assets/, references/, evals/
│   ├── harness-engineering/         # skill: SKILL.md, README.md, scripts/, assets/, references/, evals/
│   └── engineering-standards/       # bundle: README.md
│       ├── security-baseline/       # skill: SKILL.md, README.md, evals/
│       ├── stack-typescript/        # skill: SKILL.md, README.md, evals/
│       └── testing-strategy/        # skill: SKILL.md, README.md, evals/
├── assets/                          # skill logos and the repo's social preview image
├── .claude-plugin/
│   └── marketplace.json             # one plugin per folder in skills/; makes the repo installable with /plugin
└── .github/
    ├── workflows/validate.yml       # CI for every push and pull request
    └── scripts/validate_skills.py
```

Every skill has its own README with usage, requirements and examples.

## Quality checks

CI runs on every push and pull request:

- **Skill check** (`.github/scripts/validate_skills.py`): every folder in `skills/` is a skill or a bundle with one marketplace entry that lists exactly its skills; every skill has a `SKILL.md` whose `name` matches its folder, a description within the length limit and no broken links to its own files.
- **Shell lint:** `shellcheck` on every script.

Run the skill check locally with `python3 .github/scripts/validate_skills.py`.

## License

[MIT](LICENSE) © Faruk Valjevac · [faruk-valjevac.at](https://faruk-valjevac.at)
