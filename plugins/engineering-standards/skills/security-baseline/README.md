# security-baseline

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](../../../../LICENSE)
[![Agent Skill](https://img.shields.io/badge/Agent%20Skill-SKILL.md-8A2BE2)](SKILL.md)

An [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills) that gives coding agents a short security checklist to apply while writing code and when reviewing a diff.

Agents ship the classic mistakes when nobody asks: a hard-coded key, a shell command built from user input, an endpoint that forgets to check the organization. This skill turns the baseline into a checklist the agent goes through for every change that touches secrets, input, access, dependencies, logs or the network.

## Quick start

1. Install the skill (see [Installation](#installation)).
2. Work as usual, or ask for a review: **"Review this diff for security problems."**
3. Unchecked items come back as findings; anything that cannot be met is raised as an exception for you to approve.

## What it covers

- **Secrets:** none in code, logs or PR text; `.env.example` for names; rotate leaked secrets.
- **Input:** schema validation at the boundary, no shell or SQL built from input, path checks, spreadsheet formula injection.
- **Access:** tenant checks on every read and write, deny by default, least privilege.
- **Dependencies, data and logs, network:** owner-approved dependencies, no personal data in logs, timeouts, webhook signatures.
- **Exceptions:** never skipped silently; named, explained and approved by the owner.

## Installation

In Claude Code, from the [agent-skills](../../../../README.md) marketplace (installs all engineering standards):

```
/plugin marketplace add FarukValjevac/agent-skills
/plugin install engineering-standards@faruk-agent-skills
```

Or copy this folder into `~/.claude/skills/security-baseline` (all projects) or `.claude/skills/security-baseline` (one project). See the [main README](../../../../README.md#installation) for other agents.
