# Reviewer

Checks catch what a tool can see: a failing test, a type error, a forbidden import. They do not catch a change that passes every check and still misses the point: an acceptance criterion quietly skipped, a test that asserts nothing, an unrelated refactor, a `# noqa` that makes the linter quiet. A second agent with a fixed rubric catches those.

## Why a separate agent

The agent that wrote the code has its reasoning in context and reads its own diff the way it meant it. A reviewer that sees only the task and the diff reads what is actually there. Give it a fixed rubric: "Is this good?" gets a polite yes; "Is every acceptance criterion met by the change?" gets a check.

## Install for Claude Code

1. Copy `assets/reviewer-agent.md` from this skill to `.claude/agents/reviewer.md`.
2. Add the project's own hard rules under the rubric (the comment marks the spot): one line each, only rules a reader can check in a diff.
3. Add to AGENTS.md (or CLAUDE.md), under the definition of done:

   ```
   - Before you report a coding task as done, ask the reviewer subagent to review it. Give it the task and
     its acceptance criteria. Fix every reason it gives and ask again, at most 2 rounds. If it still rejects,
     tell the user what is open; never say the work was approved when it was not.
   ```

## Rules for the loop

- **Checks first, reviewer second.** Run the reviewer only once the done checks pass. A reviewer reading a diff with failing tests wastes a round.
- **Two rounds.** If the reviewer still rejects after two fixes, a person decides. More rounds turn into arguing over taste.
- **Report honestly.** Tell the user the verdict, and after a final rejection list the open reasons. "Reviewed" does not mean "approved".
- **The reviewer never edits.** It has read-only tools and is told to run nothing but read-only git commands.

## Other agents

Without subagents, the same rubric works as a second step: in a fresh chat or session, paste the task, the acceptance criteria, the diff and the rubric from `assets/reviewer-agent.md`, and ask for the verdict in the same format.
