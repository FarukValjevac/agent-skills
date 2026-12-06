#!/bin/sh
# shellcheck disable=SC2016 # $names in single quotes are GraphQL variables, not shell ones
# Put issues into the board's current or next sprint (its iteration field, "Sprint" by default).
# Usage: set-sprint.sh <owner> <project-number> <current|next> <issue-number>...
# Example: set-sprint.sh octocat 7 current 41 42 43
set -e
usage() { echo "usage: $0 <owner> <project-number> <current|next> <issue-number>..." >&2; exit 2; }
[ $# -ge 4 ] || usage
OWNER=$1; NUM=$2; WHICH=$3; shift 3
case $WHICH in current|next) ;; *) usage ;; esac

PROJECT_ID=$(gh project view "$NUM" --owner "$OWNER" --format json -q .id)
FIELD=$(jq -n --arg id "$PROJECT_ID" --arg q 'query($id: ID!) { node(id: $id) { ... on ProjectV2 {
  fields(first: 50) { nodes { ... on ProjectV2IterationField { id name configuration { iterations { id title startDate duration } } } } } } } }' \
  '{query: $q, variables: {id: $id}}' | gh api graphql --input - \
  | jq -c '[.data.node.fields.nodes[] | select(.configuration)] | ([.[] | select(.name == "Sprint")][0] // .[0]) // empty')
[ -n "$FIELD" ] || { echo "board #$NUM has no sprint (iteration) field; run setup-board.sh to add one" >&2; exit 1; }

ITER=$(echo "$FIELD" | jq -r --arg w "$WHICH" 'now as $t
  | [.configuration.iterations[] | (.startDate + "T00:00:00Z" | fromdateiso8601) as $s | . + {s: $s, e: ($s + .duration * 86400)}]
  | sort_by(.s)
  | (if $w == "current" then map(select(.s <= $t and $t < .e)) else map(select(.s > $t)) end)[0]
  | select(.) | "\(.id) \(.title)"')
if [ -z "$ITER" ]; then
  echo "board #$NUM has no $WHICH sprint; add more under the $(echo "$FIELD" | jq -r .name) field's settings on the board" >&2
  exit 1
fi
FIELD_ID=$(echo "$FIELD" | jq -r .id); ITER_ID=${ITER%% *}; TITLE=${ITER#* }

ITEMS=$(gh project item-list "$NUM" --owner "$OWNER" --format json --limit 1000 -q '.items[] | "\(.content.number) \(.id)"')
for n in "$@"; do
  ITEM_ID=$(echo "$ITEMS" | awk -v n="$n" '$1==n {print $2; exit}')
  if [ -z "$ITEM_ID" ]; then echo "#$n is not on the board (add it with gh project item-add)" >&2; continue; fi
  gh project item-edit --project-id "$PROJECT_ID" --id "$ITEM_ID" --field-id "$FIELD_ID" --iteration-id "$ITER_ID" >/dev/null
  echo "#$n -> $TITLE"
done
