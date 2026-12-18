---
name: github-story-to-merge
description: Turn a feature described in plain words into delivered code on GitHub. From one prompt it plans a user story with acceptance criteria and sub-issues on a project board, then works one branch per sub-issue with prefixed commits, a pull request that closes the issue, green CI, a merge and full cleanup. The entry point is the user describing what to build and how far to go (plan only, stop at the pull requests, or merge), or naming an existing story to continue. Use when the user asks to plan, track or ship a feature, story or task through GitHub issues, branches and pull requests, or says "work like a team", "use the board", "one branch per issue" or similar. Also use to continue or close a story already on the board, or to clean up branches left over from merged pull requests.
---

# GitHub story to merge

Ship work in small, reviewable, traceable steps: every change starts as an issue, lives on its own branch, lands through a pull request with green CI, and leaves nothing behind.

Requires the GitHub CLI (`gh`) logged in with `repo` and `project` scopes (`gh auth refresh -s project` adds the second). Check with `gh auth status` before you start.

## 0. Learn the repository's conventions first

Before creating anything, read what already exists and follow it over the defaults below:

- `gh label list`, `gh issue list --state all --limit 20`: existing labels, title style, story numbering.
- `git log --oneline -20`: commit prefix style.
- `.github/` (PR template, workflows), `CONTRIBUTING.md`, `AGENTS.md`, `CLAUDE.md`.
- `gh project list --owner <owner>`: is there a board already? If not, or if it has no *Sprint Board 🚀* view or no sprint field, run `scripts/setup-board.sh <owner>/<repo> [<project-number>]`. It creates or prepares the board: status columns, the `User Story` and `Issue` labels, a *Sprint* iteration field (six two-week sprints from this week's Monday; an existing iteration field is used instead), a *Sprint Board 🚀* view that shows only user stories, and a *My items 👨🏻‍💻* table. Running it again changes nothing that is already set up.
- `.github/CODEOWNERS` (or `CODEOWNERS`, `docs/CODEOWNERS`): if it exists, GitHub requests those reviewers on every pull request by itself.
- `.github/workflows/`: if no workflow checks pull request titles and issue links, offer to add the guardrail in [assets/pr-guardrail.yml](assets/pr-guardrail.yml) as `.github/workflows/pr-guardrail.yml`. Adjust its `PREFIXES` to the repository's commit style. Deliver it like any other change: its own `Issue`, branch and `ci:` pull request. Tell the user they can make it a required check under branch protection.
- **Leftover branches:** run `scripts/sweep-branches.sh` inside the clone. It lists local and remote branches whose tip is exactly the last commit of a merged pull request, so deleting them loses nothing; remove them with `scripts/sweep-branches.sh --delete` and tell the user which. Branches it reports as kept have newer commits: leave them and mention them.

Ask the user only what you cannot find: which board to use, whether to assign issues and pull requests to them, and, when there is no CODEOWNERS file, who should review the pull requests (nobody is a valid answer).

## 1. Plan: one user story, small sub-issues

Create the **user story** as a parent issue (template in [references/templates.md](references/templates.md)):

- Title: `[US-07] <outcome in user words>`, label `User Story`.
- Body: "As a … I want … so that …", then acceptance criteria as `- [ ]` checkboxes.

Split it into **sub-issues** that each fit one pull request (roughly under 300 changed lines, one concern):

- Title: `[US-07-02] <concrete change>`, label `Issue`.
- Body: Work, acceptance criteria, how to verify.
- Link each as a real sub-issue of the story: `gh api repos/{owner}/{repo}/issues/<story>/sub_issues -X POST -F sub_issue_id=<sub issue id>` (the numeric `id` from `gh api repos/{owner}/{repo}/issues/<n> -q .id`, not the number).
- Add every issue to the board: `gh project item-add <project-number> --owner <owner> --url <issue url>`.

The sprint board shows only user stories, so keep the story's status current as well as the sub-issues': *Ready* once planned, *In progress* when its first sub-issue starts, *In review* while its last pull request waits, *Done* through `scripts/close-story.sh`.

Put the story and its sub-issues into a sprint: `scripts/set-sprint.sh <owner> <project-number> current <story> <sub-issues>...`, or `next` if the user plans ahead. A story still open when its sprint ends moves to the current sprint, with its open sub-issues, the next time you work on it. If the script says there is no current sprint, tell the user to add sprints in the field's settings on the board.

Show the user the plan (story plus sub-issue titles) before starting work if the feature is larger than three sub-issues.

## 2. Work each sub-issue: the loop

For one sub-issue at a time, in order:

1. **Board:** move it to *In progress* (`scripts/board-status.sh`).
2. **Branch** from an up-to-date default branch:
   `git switch main && git pull --ff-only && git switch -c <n>-<short-slug>` (for example `42-us-07-02-add-export-button`).
3. **Change** only what this sub-issue needs. Unrelated fixes you notice become new issues, not extra commits.
4. **Update the docs in the same branch** when the change makes them wrong or incomplete: the README (and any docs folder) if it alters setup, commands, configuration, environment variables, public API, CLI flags or user-visible behaviour. Use a separate `docs:` commit. Skip it for internal changes that no document describes; do not pad the README.
5. **Verify locally** with the project's real commands (lint, type check, tests, build). Do not open a pull request on red.
6. **Commit** with a prefix: `feat:`, `fix:`, `test:`, `docs:`, `refactor:`, `ci:`, `chore:`. Subject in the imperative, under 72 characters, saying what changes for the user or the code.
7. **Pull request:** `gh pr create --title "<prefix>: <subject>" --body "Closes #<n>"` plus a short summary, how it was verified, and whether docs changed. Add `--assignee @me` if the user wants to be assigned, and `--reviewer <login>,...` for the reviewers they named (CODEOWNERS are requested automatically; you cannot request the PR's own author). Move the issue to *In review*.
8. **Wait for CI:** `gh pr checks --watch`. If a check fails, read the log (`gh run view --log-failed`), fix on the same branch, push, wait again. Do not merge on red or skip hooks and checks: green CI is the only evidence the change works, and a bypass hides the failure from the next person.
9. **Merge and clean up** if the user allowed you to merge; otherwise stop here and hand over the PR link. Run `scripts/merge-and-clean.sh <pr> "<prefix>: <subject>"`. It:
   - stops on merge conflicts, on a missing required approval and on requested changes; report which and wait (a requested review is a person's call, not something to work around);
   - merges the base branch into the PR branch if the base has moved on, and waits for CI to run again on the updated branch;
   - refuses on red CI, squash-merges with the subject plus `(#<pr>)`, switches to the default branch, pulls, and deletes the branch locally and on GitHub.

   If CI fails after the update, `git switch <branch> && git pull` before fixing, because the update commit exists only on GitHub. If the user did not allow merging, still remove the branch once they merge the PR themselves (`scripts/sweep-branches.sh --delete` does it).
10. **Tick and close out:** run `scripts/tick-criteria.sh <owner>/<repo> <n>` to list the sub-issue's criteria, then tick each one the merged work meets (`… <n> 1 2 3`, or `all`). Then do the same on the story for the criteria this sub-issue completed. A story criterion that needs work from later sub-issues stays unticked. Move the sub-issue to *Done*.

Start the next sub-issue only when `git status` is clean and only the default branch remains locally. Leftover changes or branches leak into the next pull request and break its single concern.

## 3. Close the story

When every sub-issue is merged, check the story's remaining criteria against the merged code and tick the ones that are met. Then run `scripts/close-story.sh <owner>/<repo> <owner> <project-number> <story-number>`: it refuses while a sub-issue is open or a criterion is unticked, otherwise it closes the story as completed and moves it to *Done*. If a criterion is not met, leave the story open and tell the user which one and why.

## Rules

- **Ask before the irreversible.** Creating issues and branches is fine once the user asked for this workflow. Merging, force-pushing, deleting branches you did not create, and closing issues you did not open need the user's go-ahead unless they already gave it. Branches `sweep-branches.sh` finds are the exception: their work is already merged, so remove them and report it.
- **Never on `main` directly.** A commit on the default branch skips the pull request, its CI and its review. If you find yourself on the default branch with changes, create the branch first, then commit.
- **One concern per pull request.** If a review or CI fix grows into new work, open a new sub-issue.
- **Report faithfully.** If CI is red or a criterion is unmet, say so with the output; do not mark it done.
- **No secrets in issues, commits or PR text.** No tokens, `.env` contents or customer data.

## Scripts and assets

- `assets/pr-guardrail.yml`: a GitHub Actions workflow that fails pull requests without a commit prefix in the title or a `Closes #<n>` in the body.
- `scripts/setup-board.sh <owner>/<repo> [<project-number>]`: creates a board (or prepares an existing one) as a sprint board of user stories. Keeps existing columns, items and views.
- `scripts/board-status.sh <owner> <project-number> "<Status>" <issue-number>...`: moves issues on a GitHub project board by status name. It looks up the board, the `Status` field and the option ids itself.
- `scripts/set-sprint.sh <owner> <project-number> <current|next> <issue-number>...`: puts issues into the current or next sprint of the board's iteration field.
- `scripts/sweep-branches.sh [--delete]`: lists (or deletes) local and remote branches left over from merged pull requests. Run it inside the clone.
- `scripts/merge-and-clean.sh <pr-number> "<prefix>: <subject>"`: checks conflicts and reviews, updates the branch if the base moved on, waits for green CI, squash-merges, and removes the branch locally and on GitHub. Run it inside the clone.
- `scripts/tick-criteria.sh <owner>/<repo> <issue-number> [all | <n>...]`: without numbers it lists the issue's checkboxes, numbered; with numbers it ticks those and prints what is still open.
- `scripts/close-story.sh <owner>/<repo> <owner> <project-number> <story-number>`: closes the story and moves it to Done, but only when no sub-issue is open and every criterion is ticked.

If the board has no `Status` field, or uses other column names, use the names it has (the script prints the available ones).
