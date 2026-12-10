# Security policy

## Reporting a vulnerability

Report it privately: open the repository's **Security** tab and choose **Report a vulnerability**
([direct link](https://github.com/FarukValjevac/agent-skills/security/advisories/new)). Please do not open a public
issue for it.

Include what you found, the skill and the commit or version you used, the agent you ran it with, and the steps or
the file that triggers it. You will get a first answer within a week. Once a fix is merged, the advisory is
published with credit to you, unless you prefer otherwise.

## What counts

The skills tell a coding agent what to do in the user's repository, and their scripts run there as hooks or by
hand. They read the repository, write files under `.claude/`, call `git` and `gh`, and change GitHub issues,
branches and pull requests. Problems in those areas count, for example:

- a script that runs code taken from a file, branch name, issue or hook event it reads;
- a script or step that reads or writes files outside the repository and the system temp folder;
- a skill step that leaks a secret into an issue, commit, pull request or log;
- a hook that a change in the repository can switch off or bypass without the user noticing;
- a skill that merges, force-pushes or deletes without the user's go-ahead.

An agent that ignores a skill's instructions is not a vulnerability in the skill, unless a check the skill installs
was supposed to stop it. Use the
[bug report form](https://github.com/FarukValjevac/agent-skills/issues/new?template=bug.yml) for it.

## Supported versions

Fixes go into `main`. Install or update from there.
