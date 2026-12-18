# Reviewer

Checks catch what a tool can see: a failing test, a type error, a forbidden import. They do not catch a change that passes every check and still misses the point: an acceptance criterion quietly skipped, a test that asserts nothing, an unrelated refactor, a `# noqa` that makes the linter quiet. A second agent with a fixed rubric catches those.

## Why a separate agent

The agent that wrote the code has its reasoning in context and reads its own diff the way it meant it. A reviewer that sees only the task and the diff reads what is actually there. Give it a fixed rubric: "Is this good?" gets a polite yes; "Is every acceptance criterion met by the change?" gets a check.

## Install for Claude Code

1. Copy `assets/reviewer-agent.md` from this skill to `.claude/agents/reviewer.md`.
2. Add the project's own hard rules under the rubric (the comment marks the spot): one line each, only rules a reader can check in a diff.
3. Limit its shell to read-only git: copy `scripts/reviewer-bash.sh` to `.claude/hooks/reviewer-bash.sh`, make it executable, and merge `assets/settings-reviewer.json` into `.claude/settings.json` (add the `PreToolUse` entry to its `hooks` object; keep everything else). It needs `jq`. Test it as below.
4. Add to AGENTS.md (or CLAUDE.md), under the definition of done:

   ```
   - Before you report a coding task as done, ask the reviewer subagent to review it. Give it the task and
     its acceptance criteria. Fix every reason it gives and ask again, at most 2 rounds. If it still rejects,
     tell the user what is open; never say the work was approved when it was not.
   ```

## Rules for the loop

- **Checks first, reviewer second.** Run the reviewer only once the done checks pass. A reviewer reading a diff with failing tests wastes a round.
- **Two rounds.** If the reviewer still rejects after two fixes, a person decides. More rounds turn into arguing over taste.
- **Report honestly.** Tell the user the verdict, and after a final rejection list the open reasons. "Reviewed" does not mean "approved".
- **The reviewer never edits.** A reviewer that may change files will "fix" what it finds, and then it grades its own work. See below for how this is enforced.

## Read-only, enforced

Telling the reviewer to change nothing is a rule, and rules get broken. Two settings make it a check:

- **No file tools.** Its `tools` line has no `Edit` or `Write`. The `tools` field takes whole tools only, so it cannot narrow `Bash` to some commands.
- **A hook on its shell.** `reviewer-bash.sh` runs before every `Bash` call. Claude Code puts the subagent's name in the event as `agent_type`, so the hook acts only on calls from `reviewer`; the main agent and other subagents are untouched. For the reviewer it allows one plain `git status`, `diff`, `log`, `show`, `ls-files` or `blame` per call and refuses everything else with exit 2: other programs, writing git commands, pipes, redirection, `;`, `&&`, `$(...)`, global options like `-c`, and `--output`, `--ext-diff`, `--textconv`. The refusal reason goes back to the reviewer.

The hook sits in `.claude/settings.json`, not in the reviewer's own front matter. Front-matter hooks exist, but they run only after the folder's trust prompt is accepted, a plugin subagent ignores them, and in a test session one did not run where the same hook in settings did.

Test it by hand, then in a session:

```
echo '{"agent_type": "reviewer", "tool_name": "Bash", "tool_input": {"command": "git diff HEAD"}}' | .claude/hooks/reviewer-bash.sh reviewer; echo $?
echo '{"agent_type": "reviewer", "tool_name": "Bash", "tool_input": {"command": "echo x > f"}}' | .claude/hooks/reviewer-bash.sh reviewer; echo $?
```

The first exits 0, the second 2 with the reason. In a new session, ask the reviewer to run `git diff HEAD` and `git commit -am test`: the diff comes back, the commit is refused, and `git log` shows no new commit. If you rename the agent, pass the new name to the hook.

## Other agents

Without subagents, the same rubric works as a second step: in a fresh chat or session, paste the task, the acceptance criteria, the diff and the rubric from `assets/reviewer-agent.md`, and ask for the verdict in the same format.
