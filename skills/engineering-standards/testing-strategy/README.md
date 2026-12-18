# testing-strategy

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](../../../LICENSE)
[![Agent Skill](https://img.shields.io/badge/Agent%20Skill-SKILL.md-8A2BE2)](SKILL.md)

An [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills) that makes coding agents prove their changes with tests: written from the acceptance criteria, watched failing first, deterministic and offline.

Agents tend to write tests after the code, shaped by the code, that pass whether or not the feature works. Or they weaken a failing test to get to green. This skill gives them one short method and a few hard rules instead.

## Quick start

1. Install the skill (see [Installation](#installation)).
2. Ask for a change as usual, e.g. **"Fix: discounts over 100% are accepted."** The skill loads whenever a change alters behaviour, tests are written or reviewed, or a test fails.
3. Expect a failing test first, then the fix, then the full test suite green.

## What it covers

- **Tests from requirements:** one or more tests per acceptance criterion, run red before the code exists.
- **What to test** per kind of change: logic, parsing, I/O, bug fixes, refactors.
- **Rules:** behaviour-named tests, no sleeps or real clocks, mock only what you don't own, offline and deterministic, never weaken a test to pass.

It works with any language and test framework; the example is TypeScript with Vitest.

## Installation

In Claude Code, from the [agent-skills](../../../README.md) marketplace (installs all engineering standards):

```
/plugin marketplace add FarukValjevac/agent-skills
/plugin install engineering-standards@faruk-agent-skills
```

Or copy this folder into `~/.claude/skills/testing-strategy` (all projects) or `.claude/skills/testing-strategy` (one project). See the [main README](../../../README.md#installation) for other agents.
