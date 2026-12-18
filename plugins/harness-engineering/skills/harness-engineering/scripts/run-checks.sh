#!/bin/sh
# Run the project's checks and send failures back to the agent, so it cannot finish while they fail.
# Usage: run-checks.sh fast|done
#   fast  after every file edit (Claude Code PostToolUse hook): quick checks only
#   done  when the agent tries to finish (Claude Code Stop hook): the full definition of done
# The checks are listed in .claude/harness-checks.conf, one per line as "<stage>: <command>".
# Exit 0: everything passed, or there was nothing to check. Exit 2: a check failed; the report on stderr
# goes back to the agent. Run it by hand the same way to see what the agent sees.
set -u

STAGE=${1:-done}
case "$STAGE" in fast | done) ;; *) echo "usage: $0 fast|done" >&2; exit 1 ;; esac

ROOT=${CLAUDE_PROJECT_DIR:-$(pwd)}
CONF="$ROOT/.claude/harness-checks.conf"
[ -f "$CONF" ] || exit 0

MAX_BLOCKS=${HARNESS_MAX_BLOCKS:-3} # how often "done" may send the agent back before a human takes over
MAX_LINES=${HARNESS_REPORT_LINES:-25} # a short report gets read; a long one gets skimmed

# Hooks pass a JSON event on stdin; a person running the script by hand does not.
INPUT=""
[ -t 0 ] || INPUT=$(cat)
SESSION=$(printf '%s' "$INPUT" | sed -n 's/.*"session_id"[[:space:]]*:[[:space:]]*"\([A-Za-z0-9_-]*\)".*/\1/p')
STATE="${TMPDIR:-/tmp}/harness-checks-${SESSION:-manual}"

# The Stop hook fires after every reply, including plain answers. Skip "done" when nothing changed
# since the last time it passed, so a question does not cost a full test run.
FINGERPRINT=""
if [ "$STAGE" = "done" ] && git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  FINGERPRINT=$( { git -C "$ROOT" diff HEAD 2>/dev/null; git -C "$ROOT" status --porcelain; } | cksum)
  [ -f "$STATE.passed" ] && [ "$(cat "$STATE.passed")" = "$FINGERPRINT" ] && exit 0
fi

REPORT=$(mktemp)
OUT=$(mktemp)
trap 'rm -f "$REPORT" "$OUT"' EXIT
FAILED=0

while IFS= read -r LINE || [ -n "$LINE" ]; do
  case "$LINE" in
    "$STAGE:"*) CMD=${LINE#"$STAGE":} ;;
    *) continue ;;
  esac
  CMD=$(printf '%s' "$CMD" | sed 's/^[[:space:]]*//')
  [ -n "$CMD" ] || continue
  if (cd "$ROOT" && sh -c "$CMD") >"$OUT" 2>&1; then
    continue
  else
    CODE=$?
  fi
  FAILED=$((FAILED + 1))
  {
    printf '\n## %s (exit %s)\n' "$CMD" "$CODE"
    head -n "$MAX_LINES" "$OUT"
    TOTAL=$(wc -l <"$OUT" | tr -d ' ')
    [ "$TOTAL" -le "$MAX_LINES" ] || printf '… %s more lines; run the command yourself to see them\n' "$((TOTAL - MAX_LINES))"
  } >>"$REPORT"
done <"$CONF"

if [ "$FAILED" -eq 0 ]; then
  rm -f "$STATE.blocks"
  [ -z "$FINGERPRINT" ] || printf '%s' "$FINGERPRINT" >"$STATE.passed"
  exit 0
fi

if [ "$STAGE" = "done" ]; then
  BLOCKS=$(( $(cat "$STATE.blocks" 2>/dev/null || echo 0) + 1 ))
  if [ "$BLOCKS" -gt "$MAX_BLOCKS" ]; then
    # Stop looping: let the agent stop, and make sure the person sees that the work is not done.
    rm -f "$STATE.blocks"
    printf '{"systemMessage": "harness checks: %s check(s) still fail after %s attempts. The work is NOT done; run .claude/hooks/run-checks.sh done to see them."}\n' "$FAILED" "$MAX_BLOCKS"
    exit 0
  fi
  echo "$BLOCKS" >"$STATE.blocks"
  {
    echo "Your work is not done yet: these checks fail."
    cat "$REPORT"
    echo
    echo "Fix the cause (do not weaken, skip or delete the checks), then finish again. Attempt $BLOCKS of $MAX_BLOCKS."
  } >&2
else
  {
    echo "Fast checks fail after your last edit:"
    cat "$REPORT"
  } >&2
fi
exit 2
