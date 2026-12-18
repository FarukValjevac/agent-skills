#!/bin/sh
# Find branches left over from pull requests that are already merged; delete them with --delete.
# Usage: sweep-branches.sh [--delete]
# Run it inside the repository's clone. A branch is only touched when its tip is exactly the last commit
# of a merged pull request, so nothing unmerged is lost. Branches with newer commits are reported and kept.
set -e
case ${1:-} in "") DELETE=false ;; --delete) DELETE=true ;; *) echo "usage: $0 [--delete]" >&2; exit 2 ;; esac

DEFAULT=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name)
CURRENT=$(git branch --show-current)
git fetch --prune --quiet origin
MERGED=$(gh pr list --state merged --limit 300 --json headRefName,headRefOid,number,isCrossRepository \
  -q '.[] | select(.isCrossRepository | not) | "\(.headRefName) \(.headRefOid) \(.number)"')

sweep() { # sweep <local|remote> <refs> : reads "<branch> <sha>" lines
  FOUND=0
  while read -r name sha; do
    [ -n "$name" ] && [ "$name" != HEAD ] && [ "$name" != "$DEFAULT" ] || continue
    pr=$(echo "$MERGED" | awk -v b="$name" -v s="$sha" '$1==b && $2==s {print $3; exit}')
    if [ -z "$pr" ]; then
      other=$(echo "$MERGED" | awk -v b="$name" '$1==b {print $3; exit}')
      [ -z "$other" ] || echo "kept $1 $name: has commits after merged PR #$other"
      continue
    fi
    if [ "$1" = local ] && [ "$name" = "$CURRENT" ]; then echo "kept local $name: it is checked out (switch to $DEFAULT first)"; continue; fi
    FOUND=1
    if $DELETE; then
      if [ "$1" = local ]; then git branch -D "$name" >/dev/null; else git push origin --delete "$name" >/dev/null 2>&1; fi
      echo "deleted $1 $name (PR #$pr merged)"
    else
      echo "leftover $1 $name (PR #$pr merged)"
    fi
  done
  [ $FOUND -eq 0 ] || $DELETE || echo "run again with --delete to remove the leftovers above"
}
git for-each-ref --format='%(refname:short) %(objectname)' refs/heads | sweep local
git for-each-ref --format='%(refname:lstrip=3) %(objectname)' refs/remotes/origin | sweep remote
