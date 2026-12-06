#!/bin/sh
# Close a finished user story as completed and move it to Done.
# Usage: close-story.sh <owner>/<repo> <board-owner> <project-number> <story-number>
# Refuses while sub-issues are open or acceptance criteria are unticked:
# tick the verified ones first with tick-criteria.sh.
set -e
[ $# -eq 4 ] || { echo "usage: $0 <owner>/<repo> <board-owner> <project-number> <story-number>" >&2; exit 2; }
REPO=$1; OWNER=$2; NUM=$3; STORY=$4

OPEN_SUBS=$(gh api "repos/$REPO/issues/$STORY/sub_issues" -q '[.[] | select(.state=="open") | .number] | join(" ")' 2>/dev/null || true)
if [ -n "$OPEN_SUBS" ]; then echo "story #$STORY still has open sub-issues: $OPEN_SUBS" >&2; exit 1; fi

UNMET=$(gh issue view "$STORY" -R "$REPO" --json body -q .body | grep -E '^[[:space:]]*[-*] \[ \]' || true)
if [ -n "$UNMET" ]; then
  echo "story #$STORY has unticked criteria; tick the met ones with tick-criteria.sh, or leave it open:" >&2
  echo "$UNMET" >&2
  exit 1
fi

gh issue close "$STORY" -R "$REPO" --reason completed >/dev/null
"$(dirname "$0")/board-status.sh" "$OWNER" "$NUM" Done "$STORY"
echo "closed story #$STORY"
