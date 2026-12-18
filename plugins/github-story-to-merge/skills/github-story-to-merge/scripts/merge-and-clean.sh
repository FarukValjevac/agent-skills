#!/bin/sh
# Bring a pull request up to date with its base, squash-merge it once CI is green and reviews allow it,
# then remove its branch locally and on GitHub.
# Usage: merge-and-clean.sh <pr-number> "<prefix>: <subject>"
# Run it inside the repository's clone. Leaves you on an up-to-date default branch.
set -e
[ $# -eq 2 ] || { echo "usage: $0 <pr-number> \"<prefix>: <subject>\"" >&2; exit 2; }
PR=$1; SUBJECT=$2

[ -z "$(git status --porcelain)" ] || { echo "working tree is not clean; commit or stash first" >&2; exit 1; }

pr() { gh pr view "$PR" --json "$1" -q ".$1"; }
STATE=$(pr state)
[ "$STATE" = OPEN ] || { echo "PR #$PR is $STATE, not open" >&2; exit 1; }
BRANCH=$(pr headRefName); BASE=$(pr baseRefName)
DEFAULT=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name)
[ "$BRANCH" != "$DEFAULT" ] || { echo "PR #$PR comes from $DEFAULT itself; refusing" >&2; exit 1; }

# Conflicts need a person (or the agent on the branch) to resolve them; never merge around them.
[ "$(pr mergeable)" != CONFLICTING ] || {
  echo "PR #$PR conflicts with $BASE: merge $BASE into $BRANCH locally, resolve, push, then run this again" >&2; exit 1; }

# Reviews: stop when the repository requires an approval that is missing, or changes were requested.
case $(pr reviewDecision) in
  REVIEW_REQUIRED) echo "PR #$PR needs an approving review before it can merge" >&2; exit 1 ;;
  CHANGES_REQUESTED) echo "PR #$PR has changes requested; address them first" >&2; exit 1 ;;
esac

# Up to date: if the base moved on, merge it into the branch so CI runs on what will actually land.
HAD_CHECKS=$(gh pr view "$PR" --json statusCheckRollup -q '.statusCheckRollup | length')
BEHIND=$(gh api "repos/{owner}/{repo}/compare/$BASE...$(pr headRefOid)" -q .behind_by)
if [ "$BEHIND" -gt 0 ]; then
  echo "#$PR is $BEHIND commit(s) behind $BASE; updating the branch"
  OLD=$(pr headRefOid)
  gh pr update-branch "$PR"
  # Wait for the new head commit, then for its checks to register (up to about a minute).
  i=0; while [ "$(pr headRefOid)" = "$OLD" ] && [ $i -lt 12 ]; do sleep 5; i=$((i + 1)); done
  if [ "$HAD_CHECKS" -gt 0 ]; then
    i=0; while [ "$(gh pr view "$PR" --json statusCheckRollup -q '.statusCheckRollup | length')" -eq 0 ] && [ $i -lt 12 ]; do
      sleep 5; i=$((i + 1)); done
  fi
fi

# CI must be green. A repository without any checks is allowed through, with a note.
CHECKS=$(gh pr view "$PR" --json statusCheckRollup -q '.statusCheckRollup | length')
if [ "$CHECKS" -gt 0 ]; then
  gh pr checks "$PR" --watch --fail-fast || {
    echo "CI is not green on #$PR; not merging (if the branch was just updated, git pull on it before fixing)" >&2; exit 1; }
elif [ "$HAD_CHECKS" -gt 0 ]; then
  echo "checks did not start on the updated branch of #$PR; not merging" >&2; exit 1
else
  echo "note: #$PR has no CI checks"
fi

gh pr merge "$PR" --squash --subject "$SUBJECT (#$PR)"

git switch "$DEFAULT"
git pull --ff-only
# A squash merge leaves the branch's own commits unmerged in git's eyes, so -d would refuse.
# The PR is confirmed merged above, so force-deleting the local branch loses nothing.
if git show-ref --verify --quiet "refs/heads/$BRANCH"; then git branch -D "$BRANCH"; fi
if git ls-remote --exit-code --heads origin "$BRANCH" >/dev/null 2>&1; then git push origin --delete "$BRANCH"; fi
git fetch --prune --quiet

echo "merged #$PR, removed $BRANCH locally and on origin, now on $DEFAULT"
