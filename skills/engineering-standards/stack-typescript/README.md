# stack-typescript

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](../../../LICENSE)
[![Agent Skill](https://img.shields.io/badge/Agent%20Skill-SKILL.md-8A2BE2)](SKILL.md)

An [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills) with conventions for TypeScript on Node.js: project shape, the scripts CI runs, code rules and which libraries to use.

Without conventions, agents mix module systems, add a new HTTP client per feature, write `any` to silence the compiler and invent script names that CI does not run. This skill gives them one modern, strict default. The project's own `AGENTS.md` always wins where it says something different.

## Quick start

1. Install the skill (see [Installation](#installation)).
2. Ask: **"Scaffold a TypeScript CLI that parses invoices from CSV."** or work on any TypeScript code.
3. Expect strict ES modules, Zod at the boundaries, Vitest tests next to the code and one `npm run check` that matches CI.

## What it covers

- **Project shape:** `package.json`, `tsconfig.json`, ESLint flat config, `src/` and `scripts/`.
- **Scripts:** `format`, `lint`, `typecheck`, `test` and `check`, the same in CI.
- **Code rules:** ES modules with `.js` imports, Zod-derived types, injected I/O, timeouts, no `any`.
- **Libraries:** a short use/avoid table with the reason for each; an existing project keeps its own choices, and new runtime dependencies need the owner's approval.

## Installation

In Claude Code, from the [agent-skills](../../../README.md) marketplace (installs all engineering standards):

```
/plugin marketplace add FarukValjevac/agent-skills
/plugin install engineering-standards@faruk-agent-skills
```

Or copy this folder into `~/.claude/skills/stack-typescript` (all projects) or `.claude/skills/stack-typescript` (one project). See the [main README](../../../README.md#installation) for other agents.
