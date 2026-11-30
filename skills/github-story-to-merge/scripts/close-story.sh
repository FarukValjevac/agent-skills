#!/bin/sh
# Tick a user story's acceptance criteria, close it as completed and move it to Done.
# Usage: close-story.sh <owner>/<repo> <board-owner> <project-number> <story-number>
# Only run it after checking that every criterion is really met.
set -e
[ $# -eq 4 ] || { echo "usage: $0 <owner>/<repo> <board-owner> <project-number> <story-number>" >&2; exit 2; }
REPO=$1; OWNER=$2; NUM=$3; STORY=$4

OPEN_SUBS=$(gh api "repos/$REPO/issues/$STORY/sub_issues" -q '[.[] | select(.state=="open") | .number] | join(" ")' 2>/dev/null || true)
if [ -n "$OPEN_SUBS" ]; then echo "story #$STORY still has open sub-issues: $OPEN_SUBS" >&2; exit 1; fi

TMP=$(mktemp)
gh issue view "$STORY" -R "$REPO" --json body -q .body | sed 's/^\([[:space:]]*\)- \[ \]/\1- [x]/' > "$TMP"
gh issue edit "$STORY" -R "$REPO" --body-file "$TMP" >/dev/null
rm -f "$TMP"
gh issue close "$STORY" -R "$REPO" --reason completed >/dev/null
"$(dirname "$0")/board-status.sh" "$OWNER" "$NUM" Done "$STORY"
echo "closed story #$STORY"
