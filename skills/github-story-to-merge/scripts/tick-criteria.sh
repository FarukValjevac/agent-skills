#!/bin/sh
# List or tick the checkboxes in an issue body (acceptance criteria of a sub-issue or user story).
# Usage: tick-criteria.sh <owner>/<repo> <issue-number>             list the checkboxes, numbered
#        tick-criteria.sh <owner>/<repo> <issue-number> <n>...      tick checkboxes n... (numbers from the list)
#        tick-criteria.sh <owner>/<repo> <issue-number> all         tick every checkbox
# Tick only what you have verified is met.
set -e
[ $# -ge 2 ] || { echo "usage: $0 <owner>/<repo> <issue-number> [all | <n>...]" >&2; exit 2; }
REPO=$1; ISSUE=$2; shift 2

BODY=$(mktemp); NEW=$(mktemp)
trap 'rm -f "$BODY" "$NEW"' EXIT
gh issue view "$ISSUE" -R "$REPO" --json body -q .body > "$BODY"

if [ $# -eq 0 ]; then
  awk '/^[[:space:]]*[-*] \[[ xX]\]/ { n++; sub(/^[[:space:]]*[-*] /, ""); print n ". " $0 }' "$BODY"
  exit 0
fi

PICK=" $* "
awk -v pick="$PICK" '
  /^[[:space:]]*[-*] \[[ xX]\]/ {
    n++
    if (pick == " all " || index(pick, " " n " ")) sub(/\[ \]/, "[x]")
  }
  { print }
' "$BODY" > "$NEW"

if cmp -s "$BODY" "$NEW"; then echo "#$ISSUE: nothing to tick"; exit 0; fi
gh issue edit "$ISSUE" -R "$REPO" --body-file "$NEW" >/dev/null
echo "#$ISSUE: ticked $*"
awk '/^[[:space:]]*[-*] \[ \]/ { sub(/^[[:space:]]*[-*] \[ \] /, ""); print "  still open: " $0 }' "$NEW"
