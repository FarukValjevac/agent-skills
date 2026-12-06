#!/bin/sh
# shellcheck disable=SC2016 # $names in single quotes are GraphQL variables, not shell ones
# Set up a GitHub project board as a sprint board for user stories.
# Usage: setup-board.sh <owner>/<repo> [<project-number>]
# Without a project number it creates "@<owner>'s <repo>" and links it to the repository.
# Safe to run again: existing columns, items and views are kept; only what is missing is added.
set -e
[ $# -ge 1 ] && [ $# -le 2 ] || { echo "usage: $0 <owner>/<repo> [<project-number>]" >&2; exit 2; }
REPO=$1; OWNER=${REPO%%/*}; NUM=$2

gql() { # gql <query> <variables-json>
  jq -n --arg q "$1" --argjson v "$2" '{query: $q, variables: $v}' | gh api graphql --input -
}

# Labels the board filters on
LABELS=$(gh label list -R "$REPO" --limit 500 --json name -q '.[].name')
echo "$LABELS" | grep -qx "User Story" || gh label create "User Story" -R "$REPO" --color 5319e7 >/dev/null
echo "$LABELS" | grep -qx "Issue" || gh label create "Issue" -R "$REPO" --color d4c5f9 >/dev/null

# Board
if [ -z "$NUM" ]; then
  NUM=$(gh project create --owner "$OWNER" --title "@$OWNER's ${REPO#*/}" --format json -q .number)
  echo "created board #$NUM"
  NEW=true
fi
gh project link "$NUM" --owner "$OWNER" --repo "$REPO" >/dev/null 2>&1 || true
PROJECT_ID=$(gh project view "$NUM" --owner "$OWNER" --format json -q .id)

# Sprints: an iteration field. An existing one, whatever its name, is kept and used.
SPRINT=$(gql 'query($id: ID!) { node(id: $id) { ... on ProjectV2 { fields(first: 50) {
  nodes { ... on ProjectV2IterationField { name } } } } } }' "{\"id\": \"$PROJECT_ID\"}" \
  | jq -r '[.data.node.fields.nodes[] | select(.name) | .name] | (map(select(. == "Sprint"))[0] // .[0]) // empty')
if [ -z "$SPRINT" ]; then
  # Six two-week sprints starting on this week's Monday; add more later in the field's settings.
  CONFIG=$(jq -n 'now | floor | . - ((gmtime[6] + 6) % 7) * 86400 | . as $mon
    | {startDate: ($mon | strftime("%Y-%m-%d")), duration: 14,
       iterations: [range(6) as $i | {title: "Sprint \($i + 1)", startDate: ($mon + $i * 14 * 86400 | strftime("%Y-%m-%d")), duration: 14}]}')
  gql 'mutation($p: ID!, $c: ProjectV2IterationFieldConfigurationInput) {
    createProjectV2Field(input: {projectId: $p, dataType: ITERATION, name: "Sprint", iterationConfiguration: $c}) { clientMutationId } }' \
    "$(jq -n --arg p "$PROJECT_ID" --argjson c "$CONFIG" '{p: $p, c: $c}')" >/dev/null
  SPRINT=Sprint
  echo "field \"Sprint\" ready: six two-week sprints from $(echo "$CONFIG" | jq -r .startDate)"
fi

STATE=$(gql 'query($id: ID!) { node(id: $id) { ... on ProjectV2 { url
  status: field(name: "Status") { ... on ProjectV2SingleSelectField { id options { id name color description } } }
  fields(first: 50) { nodes { ... on ProjectV2FieldCommon { id name } } }
  views(first: 50) { nodes { id name } } } } }' "{\"id\": \"$PROJECT_ID\"}" | jq .data.node)

# Status columns: Backlog, Ready, In progress, In review, Done. Existing columns keep their id, so items keep
# their status; other columns stay, except the defaults of a board created just now.
OPTIONS=$(echo "$STATE" | jq --argjson new "${NEW:-false}" '.status.options as $old
  | [ ["Backlog", "GREEN", "This item hasn'"'"'t been started"],
      ["Ready", "BLUE", "This is ready to be picked up"],
      ["In progress", "YELLOW", "This is actively being worked on"],
      ["In review", "PURPLE", "This item is in review"],
      ["Done", "ORANGE", "This has been completed"] ] as $std
  | [ $std[] | . as [$n, $c, $d] | ([$old[] | select(.name | ascii_downcase == ($n | ascii_downcase)) | {id}][0] // {})
      + {name: $n, color: $c, description: $d} ]
    + if $new then [] else [ $old[] | select(.name | ascii_downcase | IN($std[][0] | ascii_downcase) | not) ] end')
gql 'mutation($f: ID!, $o: [ProjectV2SingleSelectFieldOptionInput!]) {
  updateProjectV2Field(input: {fieldId: $f, singleSelectOptions: $o}) { clientMutationId } }' \
  "$(echo "$STATE" | jq --argjson o "$OPTIONS" '{f: .status.id, o: $o}')" >/dev/null

# Views: a sprint board of user stories, and a table of the user stories assigned to you
field_ids() { echo "$STATE" | jq -c --argjson want "$1" '[.fields.nodes as $f | $want[] as $n | $f[] | select(.name == $n) | .id]'; }
view() { # view <name> <layout> <filter> <fields-json> [<view to reuse>]
  ID=$(echo "$STATE" | jq -r --arg n "$1" --arg r "${5:-}" '[.views.nodes[] | select(.name == $n)][0].id // ([.views.nodes[] | select(.name == $r)][0].id) // empty')
  if [ -z "$ID" ]; then
    ID=$(gql 'mutation($p: ID!, $n: String!, $l: ProjectV2ViewLayout!) {
      createProjectV2View(input: {projectId: $p, name: $n, layout: $l}) { projectV2View { id } } }' \
      "$(jq -n --arg p "$PROJECT_ID" --arg n "$1" --arg l "$2" '{p: $p, n: $n, l: $l}')" | jq -r .data.createProjectV2View.projectV2View.id)
  fi
  gql 'mutation($v: ID!, $n: String!, $l: ProjectV2ViewLayout!, $q: String!, $f: [ID!]) {
    updateProjectV2View(input: {viewId: $v, name: $n, layout: $l, filter: $q, configuration: {visibleFieldIds: $f}}) { clientMutationId } }' \
    "$(jq -n --arg v "$ID" --arg n "$1" --arg l "$2" --arg q "$3" --argjson f "$(field_ids "$4")" '{v: $v, n: $n, l: $l, q: $q, f: $f}')" >/dev/null
  echo "view \"$1\" ready"
}
view "Sprint Board 🚀" BOARD_LAYOUT 'label:"User Story"' \
  "$(jq -cn --arg s "$SPRINT" '["Title", "Assignees", "Status", "Labels", $s, "Linked pull requests", "Sub-issues progress"]')" "View 1"
view "My items 👨🏻‍💻" TABLE_LAYOUT 'assignee:@me label:"User Story"' \
  "$(jq -cn --arg s "$SPRINT" '["Title", "Labels", $s, "Linked pull requests", "Sub-issues progress"]')"

echo "board #$NUM: $(echo "$STATE" | jq -r .url)"
