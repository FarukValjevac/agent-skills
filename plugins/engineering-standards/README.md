# engineering-standards

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](../../LICENSE)

One plugin with the engineering standards that shape how a coding agent works on every change. You rarely ask for them by name: the agent loads each one when the work fits. A project's own `AGENTS.md` wins where it says something different.

| Skill | Loads when the agent |
|---|---|
| [testing-strategy](skills/testing-strategy/) | writes or changes tests, fixes a bug, or proves a change works |
| [security-baseline](skills/security-baseline/) | touches secrets, input, access checks, dependencies or logs, or reviews a diff for security |
| [stack-typescript](skills/stack-typescript/) | writes or scaffolds TypeScript on Node.js |

## Installation

In Claude Code, from the [agent-skills](../../README.md) marketplace:

```
/plugin marketplace add FarukValjevac/agent-skills
/plugin install engineering-standards@faruk-agent-skills
```

This installs all three. To pick single standards, copy their folders from `skills/` into `~/.claude/skills/` (all projects) or `.claude/skills/` (one project). See the [main README](../../README.md#installation) for other agents.

## License

[MIT](../../LICENSE) © Faruk Valjevac · [faruk-valjevac.at](https://faruk-valjevac.at)
