# Contributing

Contributions are welcome. agent-skills is a small set of skills for coding agents: each one is a folder of Markdown
instructions and shell scripts that an agent loads when a request fits. Most contributions fall into a few groups:
improving what a skill tells the agent, adding or fixing a script, adding a reference the skill reads when it needs
it, or fixing a bug.

Setup should never be the hard part. There is no build, no package to install, no server, no API key and no `.env`
file.

## Picking an issue

Every issue open to contributors, first-time or returning, is labelled
[`contributions welcome`](https://github.com/FarukValjevac/agent-skills/labels/contributions%20welcome). The small,
easy ones also carry [`good first issue`](https://github.com/FarukValjevac/agent-skills/labels/good%20first%20issue),
a good place to start. To take an issue, comment that you take it and start working; you do not need to wait for
permission. An issue someone has taken in a comment is theirs, so pick one nobody has claimed. If you stop working on
an issue, say so in a comment and it becomes free again. Take an issue only when you can finish it soon: open a pull
request within 12 hours of your comment. Without one, the issue is unassigned and becomes free again.

Larger work is planned as a user story (label `User Story`, title `[US-NN] ...`) with sub-issues (label `Issue`,
title `[US-NN-MM] ...`). Pick a sub-issue, not the story. A sub-issue that says "Start after ..." depends on another
one being merged first.

Every issue names the skill it changes, so you know which folder you will work in:

- **Title:** `[US-NN-MM] <skill>: <change>`, for example `[US-01-01] harness-engineering: Add the guard hook script`.
  A story uses the same form: `[US-NN] <skill>: <outcome>`.
- **Label:** `skill: <name>`, for example
  [`skill: harness-engineering`](https://github.com/FarukValjevac/agent-skills/labels/skill%3A%20harness-engineering).
  Filter by it to see only one skill's issues.
- An issue that changes the repository itself, not a skill (CI, the root README, these documents), has no skill in
  the title and no `skill:` label.

## Development loop

You need two things: Python 3 (any recent version, for the skill check) and
[ShellCheck](https://www.shellcheck.net/) (for the scripts). To try a skill for real you also need a coding agent
that loads skills, such as Claude Code.

```sh
git clone https://github.com/FarukValjevac/agent-skills
cd agent-skills
python3 .github/scripts/validate_skills.py   # skill check, same as CI
shellcheck skills/*/scripts/*.sh             # shell lint, same as CI
```

CI runs the same two commands on every pull request. You do not have to run them yourself before pushing; if a
check fails, its log says what to fix.

### Try a skill

Copy the skill folder into a test project, start a new session there and ask for what the skill does:

```sh
cp -R skills/harness-engineering /path/to/test-project/.claude/skills/
```

Use a throwaway project or a branch, never a repository you care about: the skills create files, hooks, issues and
branches.

### Test a script by hand

Every script prints its usage when called without arguments. Hook scripts read the hook's JSON event on stdin, so
you can feed them one:

```sh
echo '{"session_id": "test", "tool_name": "Bash", "tool_input": {"command": "ls"}}' \
  | CLAUDE_PROJECT_DIR=/path/to/test-project sh skills/harness-engineering/scripts/run-checks.sh fast
echo "exit $?"
```

For each script change, show in the pull request the commands you ran and their exit codes, for a passing and a
failing case.

## How a skill is built

```
skills/<name>/
├── SKILL.md        # what the agent loads every time the skill fires: front matter plus short steps
├── README.md       # for people: what it does, an example prompt, requirements
├── references/     # details the agent reads only when a step links to them
├── scripts/        # POSIX shell scripts the agent runs
└── assets/         # files the skill copies into the user's project (configs, templates, agents)
```

Rules for every skill:

- **SKILL.md stays short.** The agent reads it every time. Put detail in `references/` and link to it from the step
  that needs it. The skill check fails above 500 lines; aim for far fewer.
- **The front matter `name` matches the folder**: lowercase words joined by hyphens. The `description` says what the
  skill does and when to use it, in at most 1024 characters.
- **Every linked file exists.** The skill check follows each relative link in `SKILL.md`.
- **Every skill is listed** in `.claude-plugin/marketplace.json`.
- **Scripts are POSIX `sh`** and pass ShellCheck. They print their usage on wrong arguments, and their exit codes
  are documented at the top. A script may use `git`, `gh` and `jq` when the skill's README lists them as
  requirements; anything else needs maintainer sign-off.
- **Instructions are written as instructions**: short sentences, one action each, in the order the agent does them.
- **The user decides.** A skill shows what it will change before it changes agent settings, hooks or shared files,
  and never commits, merges or deletes without the user's go-ahead.

## Pull requests

- The pull request form asks what you change and why, and how you tested it.
- Never expose a secret: no tokens, keys, passwords, `.env` contents, private repository names, local paths or
  private contact data in skills, examples, docs, commits, issues, pull requests or pasted logs. Examples use
  made-up values. If you find a secret, do not repeat it anywhere; report it privately as [SECURITY.md](SECURITY.md)
  describes.
- Keep each pull request to one change. Small pull requests get reviewed and merged faster.
- Use prefixed commit messages: `feat:`, `fix:`, `test:`, `docs:`, `refactor:`, `ci:`, `chore:`.
- Keep it minimal. If the same result works with fewer words or less code, prefer fewer.
- Update the skill's README, and the root README if the skill's summary changes, in the same pull request. They
  describe only what works today.
- Every pull request needs green CI and the maintainer's approval before it can be merged. A push after the
  approval needs a new approval.
- Dependabot's monthly pull requests are squash merged automatically once CI passes
  (`.github/workflows/dependabot-auto-merge.yml`).
- Pull requests are squash merged: your commits become one commit on `main`, titled with the pull request's title,
  so give the pull request a prefixed title.

## AI-assisted contributions

AI-assisted pull requests are welcome. The bar is the same as for any other pull request: you are responsible for
what you submit.

If you work with a coding agent, point it to [AGENTS.md](AGENTS.md): the commands, layout and checks it must pass.
The skills in this repository work on this repository too: `github-story-to-merge` is how changes here are made
(one issue, one branch, prefixed commits, a pull request that closes the issue, green CI).

- **Understand your diff.** If a reviewer asks why a line is there, you should be able to answer.
- **Test it for real.** Run the skill or the script in a real project, not only the skill check.
- **Keep it scoped.** Remove unrelated rewording and reformatting before you open the pull request.
- **No invented features.** Every hook event, tool name, settings key or CLI flag a skill relies on must exist in
  the agent's current documentation. Link the page in the pull request. A made-up setting is a bug that ships to
  every user.

You do not need to label a pull request as AI-assisted. Pull requests that are clearly unreviewed output (large
unexplained diffs, settings without sources, scripts that were never run) will get change requests or be closed.

## Reporting issues

[Open an issue](https://github.com/FarukValjevac/agent-skills/issues/new/choose) and pick a form:

- **Bug report**: the skill, the agent and its version, what you asked, what happened and what you expected.
- **Idea for a skill**: the skill it belongs to (or a new one), the problem it solves and how you would know it works.

Security problems go through private reporting, not a public issue: see [SECURITY.md](SECURITY.md).
