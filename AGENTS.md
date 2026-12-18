# AGENTS.md

agent-skills holds skills for coding agents in the Agent Skills format. Each plugin is a folder under `plugins/`
holding one or more skills; each skill is a folder with a `SKILL.md` the agent loads when a request fits, plus
references, shell scripts and assets it uses when a step needs them. There is no build and no package; the
repository is installable as a Claude Code plugin marketplace.

## Commands

| Task | Command |
|---|---|
| Skill check (front matter, names, links, marketplace), as CI | `python3 .github/scripts/validate_skills.py` |
| Shell lint, as CI | `shellcheck plugins/*/skills/*/scripts/*.sh` |
| Try a script | run it without arguments for its usage; hook scripts read a JSON event on stdin: `echo '{"session_id": "test", "tool_name": "Bash", "tool_input": {"command": "ls"}}' \| CLAUDE_PROJECT_DIR=<test-project> sh plugins/harness-engineering/skills/harness-engineering/scripts/run-checks.sh fast` |

There are no unit tests. A change to a script is tested by running it by hand, on a passing and a failing case.

## Layout

- `plugins/<plugin>/skills/<skill>/`: every skill lives in the folder of the plugin that installs it. One folder
  per plugin, one marketplace entry per plugin folder. A workflow skill is its own plugin, so its plugin and skill
  share a name (`plugins/harness-engineering/skills/harness-engineering/`).
- `<skill>/SKILL.md`: what the agent loads. Front matter `name` (equals the skill folder) and `description`.
- `<skill>/references/`: details a step links to. `scripts/`: POSIX shell. `assets/`: files copied into the
  user's project. `README.md`: for people. `evals/evals.json`: test prompts in the skill-creator format.
- `plugins/agents-md-from-codebase/`: writes an AGENTS.md from a codebase.
- `plugins/github-story-to-merge/`: user story, sub-issues, board, branch, pull request, merge, cleanup.
- `plugins/harness-engineering/`: audits and builds the harness: check hooks (`scripts/run-checks.sh`), reviewer
  subagent, task specs, failure log, evals.
- `plugins/engineering-standards/`: `testing-strategy`, `security-baseline`, `stack-typescript`, installed together.
  Not on Agensi; the README keeps workflow skills and standards apart. A new standard goes in its `skills/`.
- `.claude-plugin/marketplace.json`: one entry per plugin folder, `source` `./plugins/<plugin>`, `skills` listing
  every skill folder inside it; the skill check fails on any mismatch.
- `.github/scripts/validate_skills.py`, `.github/workflows/validate.yml`: CI.
- `assets/`: logos and the social preview image.

## Conventions

- `SKILL.md` stays short (the check fails over 500 lines); detail goes in `references/`, linked from the step.
- Scripts are POSIX `sh`, pass ShellCheck, print usage on wrong arguments, document exit codes at the top. Only
  `git`, `gh` and `jq` as external tools, and only when the skill's README lists them.
- Instructions are short sentences, one action each. Every hook event, settings key or CLI flag must exist in the
  agent's documentation; never invent one.
- Issues name their skill: title `[US-NN-MM] <skill>: <change>` (stories `[US-NN] <skill>: <outcome>`) and the
  label `skill: <name>`. Repository-wide issues have neither.
- Commits and pull request titles: `feat:`, `fix:`, `test:`, `docs:`, `refactor:`, `ci:`, `chore:`, imperative,
  under 72 characters. One issue, one branch (`<issue>-<slug>`), one pull request with `Closes #<issue>`.
- The skill's README and the root README describe only what works today; update them in the same pull request.
- Never expose a secret: no tokens, keys, passwords, `.env` contents, private repository names, local paths or
  private contact data in skills, examples, commits, issues or pull requests. Examples use made-up values.

## Definition of done

The skill check and ShellCheck pass, every changed script was run by hand with its exit codes noted in the pull
request, and the READMEs match the change.
