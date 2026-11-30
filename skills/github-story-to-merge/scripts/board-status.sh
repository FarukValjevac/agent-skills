#!/bin/sh
# Move issues on a GitHub project board to a status column.
# Usage: board-status.sh <owner> <project-number> "<Status>" <issue-number>...
# Example: board-status.sh octocat 7 "In progress" 42 43
set -e
[ $# -ge 4 ] || { echo "usage: $0 <owner> <project-number> \"<Status>\" <issue-number>..." >&2; exit 2; }
OWNER=$1; NUM=$2; STATUS=$3; shift 3

PROJECT_ID=$(gh project view "$NUM" --owner "$OWNER" --format json -q .id)
FIELDS=$(gh project field-list "$NUM" --owner "$OWNER" --format json)
FIELD_ID=$(echo "$FIELDS" | jq -r '.fields[] | select(.name=="Status") | .id')
[ -n "$FIELD_ID" ] || { echo "board has no Status field" >&2; exit 1; }
OPTION_ID=$(echo "$FIELDS" | jq -r --arg s "$STATUS" '.fields[] | select(.name=="Status") | .options[] | select(.name==$s) | .id')
if [ -z "$OPTION_ID" ]; then
  echo "no status \"$STATUS\"; available:" >&2
  echo "$FIELDS" | jq -r '.fields[] | select(.name=="Status") | .options[].name' >&2
  exit 1
fi

ITEMS=$(gh project item-list "$NUM" --owner "$OWNER" --format json --limit 1000 -q '.items[] | "\(.content.number) \(.id)"')
for n in "$@"; do
  ITEM_ID=$(echo "$ITEMS" | awk -v n="$n" '$1==n {print $2; exit}')
  if [ -z "$ITEM_ID" ]; then echo "#$n is not on the board (add it with gh project item-add)" >&2; continue; fi
  gh project item-edit --project-id "$PROJECT_ID" --id "$ITEM_ID" --field-id "$FIELD_ID" --single-select-option-id "$OPTION_ID" >/dev/null
  echo "#$n -> $STATUS"
done
