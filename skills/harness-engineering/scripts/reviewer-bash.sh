#!/bin/sh
# Keep the reviewer subagent's shell to read-only git, so it can read a change but never alter it.
# Usage: reviewer-bash.sh [<agent name>], as a PreToolUse hook in .claude/settings.json; the event comes on stdin:
#   echo '{"agent_type": "reviewer", "tool_name": "Bash", "tool_input": {"command": "git diff HEAD"}}' | reviewer-bash.sh
# It acts only on calls from the subagent named <agent name> (default reviewer); every other agent is untouched.
# Allowed: one plain command, git status|diff|log|show|ls-files|blame with options and paths. Refused: anything
# else, chained or redirected commands, and git options that write files or run other programs.
# Exit 0: allowed, another agent, or not a Bash call (no decision; the normal permission rules still apply).
# Exit 1: usage error (no event on stdin). Exit 2: refused; the reason on stderr goes to the reviewer.
set -u

usage() {
  echo "usage: echo '<PreToolUse event JSON>' | $0 [<agent name>]" >&2
  exit 1
}
[ -t 0 ] && usage
[ $# -le 1 ] || usage
AGENT=${1:-reviewer}

refuse() {
  echo "Refused: $1. The reviewer runs only read-only git commands (git status, diff, log, show, ls-files, blame), one per call." >&2
  exit 2
}

INPUT=$(cat)
[ -n "$INPUT" ] || usage

# Without jq the command cannot be read safely: the reviewer's calls are refused, other agents' pass.
if ! command -v jq >/dev/null 2>&1; then
  printf '%s' "$INPUT" | grep -q "\"agent_type\"[[:space:]]*:[[:space:]]*\"$AGENT\"" || exit 0
  refuse "jq is not installed, so the command cannot be checked"
fi
TOOL=$(printf '%s' "$INPUT" | jq -r '.tool_name // empty' 2>/dev/null) || refuse "the hook event is not valid JSON"
[ "$TOOL" = "Bash" ] || exit 0
# agent_type names the subagent the call comes from; the main agent's calls have none.
[ "$(printf '%s' "$INPUT" | jq -r '.agent_type // empty')" = "$AGENT" ] || exit 0

CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty')
[ -n "$CMD" ] || refuse "empty command"

# One command per call: no newlines, chaining, pipes, redirection, substitution or subshells.
NL='
'
case "$CMD" in
  *"$NL"* | *';'* | *'&'* | *'|'* | *'<'* | *'>'* | *'$'* | *'`'* | *'('* | *')'* | *'{'* | *'}'*)
    refuse "chained, redirected or substituted commands" ;;
esac

# The first word must be git and the second an allowed subcommand. Global options such as -c or -C are not
# allowed, because -c can set a program for git to run.
set -f # split into words without expanding * or ?
# shellcheck disable=SC2086 # split on purpose
set -- $CMD
[ "${1:-}" = "git" ] || refuse "'${1:-}' is not git"
case "${2:-}" in
  status | diff | log | show | ls-files | blame) ;;
  *) refuse "'git ${2:-}' is not a read-only git command" ;;
esac

# --output writes the diff to a file; --ext-diff and --textconv run programs from the git config. Prefixes,
# because some git versions accept an abbreviated long option.
shift 2
for ARG in "$@"; do
  case "$ARG" in
    --out* | --ext* | --textc*) refuse "'$ARG' writes a file or runs another program" ;;
  esac
done
exit 0
