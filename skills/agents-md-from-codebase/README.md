<img src="../../assets/logos/agents-md-from-codebase.png" width="80" alt="">

# agents-md-from-codebase

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](../../LICENSE)
[![Agent Skill](https://img.shields.io/badge/Agent%20Skill-SKILL.md-8A2BE2)](SKILL.md)

An [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills) that reads your repository and writes a short, accurate `AGENTS.md`, so coding agents know your project from the first message.

Coding agents such as Claude Code, Cursor, Codex and GitHub Copilot read `AGENTS.md` at the start of every task. Without it they guess: they run the wrong test command, put code in the wrong folder and break rules nobody told them about. Writing the file by hand takes time, and it goes stale as the project changes. This skill builds it from what is actually in the repo, and refreshes it when it falls behind.

## Quick start

1. Install the skill (see [Installation](#installation)).
2. Open your project in your coding agent.
3. Type one prompt: **"Write an AGENTS.md for this project."** (or "Refresh our AGENTS.md")
4. Review the new `AGENTS.md` and commit it yourself. The skill never commits.

## What you get

An `AGENTS.md` of about 150 lines or less, with:

- **Commands** that were found in the repo and run before they were written down: install, test, a single test, lint, build, run.
- **A map** of the important folders, one line each.
- **Conventions** taken from your linter configs, test layout and git history.
- **Traps** that cost agents time: generated files, required services, flags that fail the build.
- **A definition of done:** the checks that must pass before an agent may say it has finished.

Anything the skill could not confirm is marked `TODO(confirm):` instead of guessed.

## Installation

In Claude Code, from the [agent-skills](../../README.md) marketplace:

```
/plugin marketplace add FarukValjevac/agent-skills
/plugin install agents-md-from-codebase@agent-skills
```

Or copy this folder into `~/.claude/skills/agents-md-from-codebase` (all projects) or `.claude/skills/agents-md-from-codebase` (one project). See the [main README](../../README.md#installation) for other agents.

It is also listed for free on Agensi: [AGENTS.md Generator: Accurate Instructions for AI Agents](https://www.agensi.io/skills/agents-md-generator-accurate-instructions-for-ai-agents). Install it there with one click, or manually as above.

## Usage

The entry point is one prompt in your own words, for example:

> Write an AGENTS.md for this project so coding agents understand it.

> Our AGENTS.md is out of date. Refresh it against the current code.

The agent then reads the README, the build files, the CI workflows, the linter configs and the git history, runs the commands it is about to document (asking first if they are slow or need services), and writes the file. It does not commit.

**What a refresh typically changes.** Placeholder or outdated commands become the real install, build, lint, type-check and test commands, each one run first. Missing pieces are added: how to run a single test, a one-line-per-folder map, the definition of done, and traps such as warnings treated as errors or tests that need a running service. The author's own rules stay in their wording, and anything the code cannot confirm, such as a pointer to a document that no longer matches the code, is marked `TODO(confirm):` instead of guessed.

## Contents

```
.
├── SKILL.md                 # instructions the agent follows
└── references/
    └── template.md          # AGENTS.md structure and a pre-handover checklist
```

## Requirements

None beyond an agent that can read files and run shell commands in your repository. Works with any language that has ordinary build files (`package.json`, `pyproject.toml`, `pom.xml`, `build.gradle`, `*.csproj`, `go.mod`, `Cargo.toml` and others).

## Related

- [github-story-to-merge](../github-story-to-merge/): plan a feature as a user story and take each sub-issue from branch to merged pull request.
- [AGENTS.md](https://agents.md): the open format this skill writes.
- [Write-up on faruk-valjevac.at](https://www.faruk-valjevac.at/work/agents-md-from-codebase/): the problem, the decisions behind the skill and what came out of it.

## Contributing

Contributions are welcome. One guide covers all skills in this repository: [CONTRIBUTING.md](../../CONTRIBUTING.md) (setup, how a skill is built, picking an issue). Open issues: [`contributions welcome`](https://github.com/FarukValjevac/agent-skills/labels/contributions%20welcome).

## License

[MIT](../../LICENSE) © Faruk Valjevac · [faruk-valjevac.at](https://faruk-valjevac.at)
