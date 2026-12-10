<img src="../../assets/logos/github-story-to-merge.png" width="80" alt="">

# github-story-to-merge

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](../../LICENSE)
[![Agent Skill](https://img.shields.io/badge/Agent%20Skill-SKILL.md-8A2BE2)](SKILL.md)

An [Agent Skill](https://docs.claude.com/en/docs/claude-code/skills) that takes a feature from user story to merged code on GitHub, the way a disciplined team works: small issues, one branch each, reviewed pull requests, green CI and nothing left behind.

Coding agents write code quickly but often work untidily: everything on one branch, vague commit messages, pull requests without context, issues that never get closed. This skill gives the agent a fixed, traceable way of working, so every change can be followed from the issue to the merge.

## Quick start

1. Install the skill and log in with `gh` (see [Requirements](#requirements)).
2. Open your repository in your coding agent.
3. Type one prompt that **describes the feature and how far to go**, for example:
   **"Plan this as a user story on our project board and stop at the pull requests: customers can export invoices as CSV."**
4. Review the story and sub-issues it creates, then let it continue: it works one sub-issue at a time and stops where you told it to.

## What it does

1. **Learns the repository's conventions first:** labels, issue titles, commit style, PR templates, CODEOWNERS and the existing project board. Those win over the defaults.
2. **Tidies up:** removes branches left over from pull requests that are already merged, locally and on GitHub. Only branches whose last commit is exactly what was merged are removed; anything with newer commits is kept and reported.
3. **Sets up the board** if it is missing or incomplete, as a sprint board of user stories with two-week sprints (see [The sprint board](#the-sprint-board)).
4. **Offers a PR guardrail** if the repository has none: a GitHub Actions check that fails pull requests without a commit prefix in the title or a `Closes #42` in the body (see [The PR guardrail](#the-pr-guardrail)).
5. **Plans** the feature as a user story with acceptance criteria and splits it into sub-issues that each fit one pull request. The sub-issues are linked as real GitHub sub-issues, added to the project board and put into the current sprint.
6. **Works each sub-issue in a loop:**
   - moves it to *In progress*,
   - creates a branch from an up-to-date default branch (`42-us-07-02-short-slug`),
   - makes the change, updates the README or docs when the change makes them outdated, and runs the project's own checks locally,
   - commits with a prefix (`feat:`, `fix:`, `docs:` …),
   - opens a pull request with `Closes #42`, assigned to you if you want, with reviewers requested (CODEOWNERS, or the people you name),
   - waits for CI and fixes failures on the same branch,
   - before merging, stops on conflicts, a missing required approval or requested changes, and brings the branch up to date with the base so CI runs on what will actually land,
   - squash-merges with a prefixed title, if you allowed merging,
   - deletes the branch locally and on GitHub,
   - ticks the acceptance criteria the merged work meets, on the sub-issue and on the story, and moves the issue to *Done*.
7. **Closes the story** once every sub-issue is merged and every acceptance criterion is ticked. A criterion that is not met keeps the story open.

### The sprint board

The board shows outcomes, not tasks. `scripts/setup-board.sh` gives it a *Sprint* field and two views:

| View | Layout | Shows |
|---|---|---|
| *Sprint Board 🚀* | Board with the columns *Backlog, Ready, In progress, In review, Done* | Only issues labelled `User Story`. Each card shows assignees, labels, sprint, linked pull requests and sub-issue progress (for example 2/5) |
| *My items 👨🏻‍💻* | Table | The user stories assigned to you, with their sprint |

The *Sprint* field is an iteration field with six two-week sprints starting on the Monday of the week you set it up. Add more in the field's settings on the board when they run out. If the board already has an iteration field, under any name, that one is used instead. The agent puts each new story and its sub-issues into the current sprint, and moves a story that is still open when its sprint ends into the next one.

Sub-issues are on the board too, with their own status, but the views filter them out. You follow a story's work through its progress bar on the card, and open the story to see each sub-issue.

A story moves through the columns like this:

| Column | When |
|---|---|
| *Ready* | The story and its sub-issues are planned |
| *In progress* | The first sub-issue is being worked on |
| *In review* | The last sub-issue's pull request is waiting for review or CI |
| *Done* | Every sub-issue is merged and every acceptance criterion is ticked (`close-story.sh`) |

Set it up yourself, or let the agent do it on first use:

```sh
scripts/setup-board.sh <owner>/<repo>        # create "@<owner>'s <repo>" and link it to the repository
scripts/setup-board.sh <owner>/<repo> <n>    # prepare an existing board with number <n>
```

On an existing board it keeps your columns, items and views. It adds the missing columns, labels, sprint field and views, and running it again changes nothing.

### The PR guardrail

[`assets/pr-guardrail.yml`](assets/pr-guardrail.yml) is a GitHub Actions workflow for your repository. It fails a pull request when:

- the title does not start with a commit prefix (`feat:`, `fix:`, `docs:` …, optionally with a scope such as `fix(api):`), or
- the body does not link the issue it closes (`Closes #42`, `Fixes owner/repo#42` …).

Pull requests opened by bots such as Dependabot are skipped. It holds people to the same rules as the agent. On first use the agent offers to add it through its own issue and `ci:` pull request; you can also copy it to `.github/workflows/pr-guardrail.yml` yourself and change `PREFIXES` to your repository's style. To block merging on it, make *PR guardrail* a required check under branch protection.

### Safety rules

- Asks before anything irreversible: merging, force-pushing, deleting branches or closing issues it did not create. The one exception is a leftover branch whose work is already merged: it removes that and tells you.
- Never merges around a conflict, a missing required approval or requested changes.
- Never merges on red CI and never skips hooks or checks.
- Never commits directly on the default branch.
- Reports failures with the output instead of marking work as done.
- Keeps secrets, `.env` contents and customer data out of issues, commits and pull requests.

## Installation

In Claude Code, from the [agent-skills](../../README.md) marketplace:

```
/plugin marketplace add FarukValjevac/agent-skills
/plugin install github-story-to-merge@agent-skills
```

Or copy this folder into `~/.claude/skills/github-story-to-merge` (all projects) or `.claude/skills/github-story-to-merge` (one project). See the [main README](../../README.md#installation) for other agents.

It is also listed for free on Agensi: [GitHub Story to Merge: From Feature Idea to Merged PRs](https://www.agensi.io/skills/github-story-to-merge-from-feature-idea-to-merged-prs). Install it there with one click, or manually as above.

## Requirements

- [GitHub CLI](https://cli.github.com) (`gh`), logged in with the `repo` and `project` scopes:
  ```sh
  gh auth login
  gh auth refresh -s project
  ```
- [`jq`](https://jqlang.github.io/jq/) for the board script.
- A GitHub project board, or none: `scripts/setup-board.sh` creates one. An existing board keeps its columns and items; the script adds what is missing. Other column names work too; `board-status.sh` lists the ones your board has.

## How to start

The entry point is one prompt: **describe the feature in your own words and say how far the agent may go.** Everything
else (the user story, acceptance criteria, sub-issues, board, branches and pull requests) is created from that.

> Plan and deliver this as a user story on our project board: customers can export their invoices as CSV. Stop at the pull requests, don't merge.

> Plan this as a user story, show me the plan and wait for my go.

You can also continue an existing story:

> Continue with the next sub-issue of US-07 and merge it when CI is green.

In Claude Code you can call it explicitly with `/github-story-to-merge`; otherwise it loads when your request fits.

What happens after the prompt:

1. It reads the repository's conventions and asks only what it cannot find (which board, whether to assign you, who reviews when there is no CODEOWNERS file).
2. It creates the story and sub-issues. If there are more than three sub-issues, it shows you the plan before it starts.
3. It works the sub-issues one by one and stops where you told it to: after planning, at the pull requests, or after merging.

### Scripts

The agent uses these, and you can run them yourself:

```sh
# Create a sprint board for the repository, or prepare an existing one (#7)
scripts/setup-board.sh <owner>/<repo> [7]

# Move issues on a board by status name
scripts/board-status.sh <owner> <project-number> "In review" 42 43

# Put issues into the current (or next) sprint
scripts/set-sprint.sh <owner> <project-number> current 41 42 43

# List branches left over from merged pull requests, then delete them
scripts/sweep-branches.sh
scripts/sweep-branches.sh --delete

# Check conflicts and reviews, update the branch if the base moved on,
# wait for green CI, squash-merge, delete the branch locally and on GitHub
scripts/merge-and-clean.sh 51 "feat: add the CSV export endpoint"

# List an issue's checkboxes, then tick the ones that are met
scripts/tick-criteria.sh <owner>/<repo> 42
scripts/tick-criteria.sh <owner>/<repo> 42 1 3      # or: all

# Close a story and move it to Done
# (refuses while sub-issues are open or criteria are unticked)
scripts/close-story.sh <owner>/<repo> <board-owner> <project-number> <story-number>
```

## Contents

```
.
├── SKILL.md                  # instructions the agent follows
├── assets/
│   └── pr-guardrail.yml      # GitHub Actions check for PR titles and issue links
├── scripts/
│   ├── setup-board.sh        # create or prepare the sprint board
│   ├── board-status.sh       # move issues between board columns
│   ├── set-sprint.sh         # put issues into the current or next sprint
│   ├── sweep-branches.sh     # find and remove branches of merged PRs
│   ├── merge-and-clean.sh    # merge on green CI, remove the branch everywhere
│   ├── tick-criteria.sh      # list or tick acceptance criteria on an issue
│   └── close-story.sh        # close a finished user story
└── references/
    └── templates.md          # story, sub-issue and PR templates, commit prefixes, branch names
```

## Related

- [agents-md-from-codebase](../agents-md-from-codebase/): writes an accurate `AGENTS.md`, so the agent knows your project's commands and conventions before it starts.
- [Write-up on faruk-valjevac.at](https://www.faruk-valjevac.at/work/github-story-to-merge/): the problem, the decisions behind the skill and what came out of it.

## Contributing

Contributions are welcome. One guide covers all skills in this repository: [CONTRIBUTING.md](../../CONTRIBUTING.md) (setup, how a skill is built, picking an issue). Open issues: [`contributions welcome`](https://github.com/FarukValjevac/agent-skills/labels/contributions%20welcome).

## License

[MIT](../../LICENSE) © Faruk Valjevac · [faruk-valjevac.at](https://faruk-valjevac.at)
