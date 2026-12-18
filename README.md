# agent-skills

[![validate](https://github.com/FarukValjevac/agent-skills/actions/workflows/validate.yml/badge.svg)](https://github.com/FarukValjevac/agent-skills/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Skills for coding agents such as Claude Code, Cursor, Codex and GitHub Copilot. Each plugin is a folder under `plugins/`; each skill inside it is a folder with a `SKILL.md` in the [Agent Skills](https://docs.claude.com/en/docs/claude-code/skills) format: instructions the agent loads when a request fits, plus scripts and references it reads only when needed.

There are two kinds:

- **Workflow skills** do a job you ask for: write an `AGENTS.md`, ship a feature from story to merge, build a harness. Each is its own plugin, and all three are also free on Agensi.
- **Engineering standards** shape how the agent works on every change: how it tests, what it checks for security, how it writes TypeScript. They come as one plugin, `engineering-standards`, from this repository only; they are not on Agensi.

## Where to get each skill

| Skill | Kind | Claude Code plugin (this repo) | Agensi |
|---|---|---|---|
| agents-md-from-codebase | Workflow | `agents-md-from-codebase@faruk-agent-skills` | [AGENTS.md Generator](https://www.agensi.io/skills/agents-md-generator-accurate-instructions-for-ai-agents) (free) |
| github-story-to-merge | Workflow | `github-story-to-merge@faruk-agent-skills` | [GitHub Story to Merge](https://www.agensi.io/skills/github-story-to-merge-from-feature-idea-to-merged-prs) (free) |
| harness-engineering | Workflow | `harness-engineering@faruk-agent-skills` | [Coding Agent Guardrails](https://www.agensi.io/skills/coding-agent-guardrails-checks-reviewer-evals) (free) |
| testing-strategy | Standard | `engineering-standards@faruk-agent-skills` | not listed |
| security-baseline | Standard | `engineering-standards@faruk-agent-skills` | not listed |
| stack-typescript | Standard | `engineering-standards@faruk-agent-skills` | not listed |

All of them can also be copied in by hand (see [Installation](#installation)). Agensi creator page: [agensi.io/creators/davidoff](https://www.agensi.io/creators/davidoff).

## Workflow skills

| Skill | What it does | Write-up |
|---|---|---|
| <img src="assets/logos/agents-md-from-codebase.png" width="40" alt=""><br>[agents-md-from-codebase](plugins/agents-md-from-codebase/skills/agents-md-from-codebase/) | Reads your repository and writes a short, accurate `AGENTS.md`: tested commands, a folder map, conventions, known pitfalls and a definition of done. Refreshes an existing one instead of starting over. | [problem, decisions, results](https://www.faruk-valjevac.at/work/agents-md-from-codebase/) |
| <img src="assets/logos/github-story-to-merge.png" width="40" alt=""><br>[github-story-to-merge](plugins/github-story-to-merge/skills/github-story-to-merge/) | Describe a feature in plain words and it takes it from user story to merged code on GitHub: sub-issues in sprints on a project board, one branch per issue, prefixed commits, a pull request that closes the issue, green CI, squash merge, ticked acceptance criteria and no leftover branches. | [problem, decisions, results](https://www.faruk-valjevac.at/work/github-story-to-merge/) |
| <img src="assets/logos/harness-engineering.png" width="40" alt=""><br>[harness-engineering](plugins/harness-engineering/skills/harness-engineering/) | Audits the harness around your coding agent and builds what's missing: hooks that run your checks after every edit and block "done" while lint, types or tests fail, a reviewer subagent that checks the diff against the acceptance criteria, task specs, a failure log that turns repeated mistakes into rules, and an eval to measure what each part adds. | Background: [Harness-Lab](https://github.com/FarukValjevac/Harness-Lab) |

They work well together: the first tells the agent how your project is built and checked, the second how changes get from an idea to `main`, and the third makes sure the agent's work is checked and reviewed before it says it is done.

Each starts from one prompt in your own words, inside the repository you want to work on:

| Skill | Example prompt | What you get |
|---|---|---|
| agents-md-from-codebase | "Write an AGENTS.md for this project." | A tested `AGENTS.md`, uncommitted, for you to review |
| github-story-to-merge | "Plan this as a user story on our project board and stop at the pull requests: customers can export invoices as CSV." | A user story with sub-issues on the board, then one branch and pull request per sub-issue, up to where you said to stop |
| harness-engineering | "Audit the harness for this repo and build what's missing." | An audit of your agent setup, then check hooks, a reviewer subagent and the other missing parts, uncommitted, for you to review |

In Claude Code you can also call them directly: `/agents-md-from-codebase`, `/github-story-to-merge`, `/harness-engineering`.

## Engineering standards

One plugin, `engineering-standards`, installs all three. You rarely ask for them by name: the agent loads each one when the work fits (writing tests, touching secrets or input, writing TypeScript). A project's own `AGENTS.md` wins where it says something different.

| Skill | What it does | Loads when, for example | What you get |
|---|---|---|---|
| [testing-strategy](plugins/engineering-standards/skills/testing-strategy/) | Makes the agent prove changes with tests: written from the acceptance criteria and seen failing first, deterministic and offline, and never weakened to get to green. | "Fix: discounts over 100% are accepted." | A failing regression test first, then the fix, then the full suite green |
| [security-baseline](plugins/engineering-standards/skills/security-baseline/) | A security checklist the agent applies while writing code and when reviewing a diff: secrets, input validation, tenant access checks, dependencies, logs, network. Anything it cannot meet is raised for your approval, never skipped. | "Review this diff for security problems." | Findings per checklist item, with location and fix |
| [stack-typescript](plugins/engineering-standards/skills/stack-typescript/) | Conventions for TypeScript on Node.js: project shape, scripts that match CI, strict ES modules, Zod at the boundaries, and which libraries to use or avoid. The project's own AGENTS.md wins where it differs. | "Scaffold a TypeScript CLI that parses invoices from CSV." | A strict ES module project whose `npm run check` matches CI |

## Installation

### Claude Code (plugin marketplace)

Add this repository as a marketplace once, then install what you want:

```
/plugin marketplace add FarukValjevac/agent-skills

# workflow skills, one plugin each
/plugin install agents-md-from-codebase@faruk-agent-skills
/plugin install github-story-to-merge@faruk-agent-skills
/plugin install harness-engineering@faruk-agent-skills

# engineering standards, all three in one plugin
/plugin install engineering-standards@faruk-agent-skills
```

Releases are tagged `vX.Y.Z`.

### Claude Code (manual)

Copy a skill folder (`plugins/<plugin>/skills/<skill>`) into your personal skills (every project) or into one project:

```sh
git clone https://github.com/FarukValjevac/agent-skills.git
cp -R agent-skills/plugins/agents-md-from-codebase/skills/agents-md-from-codebase ~/.claude/skills/   # every project
cp -R agent-skills/plugins/engineering-standards/skills/* .claude/skills/                            # this project only
```

Start a new session; skills load automatically when a request fits.

### Agensi (free)

The three workflow skills are on Agensi, linked in [Where to get each skill](#where-to-get-each-skill): install them with one click or through Agensi's MCP connection, with nothing to pay. The engineering standards are not on Agensi; install them from this repository.

### Other agents

The skills are plain Markdown and shell scripts. For agents that support the Agent Skills format, copy the skill folder into their skills directory. For agents that don't, add the contents of the skill's `SKILL.md` to the agent's rules or custom instructions, and keep any scripts in the project.

## Repository layout

```
.
├── assets/                                  # skill logos and the repo's social preview image
├── plugins/                                 # one folder per plugin; its skills/ holds what it installs
│   ├── agents-md-from-codebase/
│   │   └── skills/agents-md-from-codebase/  # SKILL.md, README.md, references/, evals/
│   ├── github-story-to-merge/
│   │   └── skills/github-story-to-merge/    # SKILL.md, README.md, scripts/, references/, evals/
│   ├── harness-engineering/
│   │   └── skills/harness-engineering/      # SKILL.md, README.md, scripts/, assets/, references/, evals/
│   └── engineering-standards/               # README.md for the bundle
│       └── skills/
│           ├── security-baseline/           # SKILL.md, README.md, evals/
│           ├── stack-typescript/            # SKILL.md, README.md, evals/
│           └── testing-strategy/            # SKILL.md, README.md, evals/
├── .claude-plugin/
│   └── marketplace.json                     # one entry per plugin folder; makes the repo installable with /plugin
└── .github/
    ├── workflows/validate.yml               # CI for every push and pull request
    └── scripts/validate_skills.py
```

A folder under `plugins/` is exactly one installable plugin: `/plugin install <folder>@faruk-agent-skills` installs every skill in its `skills/`.

Every skill has its own README with usage, requirements and examples.

## Quality checks

CI runs on every push and pull request:

- **Skill check** (`.github/scripts/validate_skills.py`): every plugin folder has one marketplace entry that lists exactly its skills; every skill has a `SKILL.md` whose `name` matches its folder, a description within the length limit and no broken links to its own files.
- **Shell lint:** `shellcheck` on every script.

Run the skill check locally with `python3 .github/scripts/validate_skills.py`.

## License

[MIT](LICENSE) © Faruk Valjevac · [faruk-valjevac.at](https://faruk-valjevac.at)
