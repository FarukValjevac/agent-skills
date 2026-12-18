---
name: security-baseline
description: Security checklist for writing and reviewing code. Use while writing any change that touches secrets, API keys or configuration, user input, authentication or authorization, files, shell commands, SQL, dependencies, logging, webhooks, data exports or anything reachable over a network, even when the user does not mention security. Also use when reviewing any diff.
---

# Security baseline

Go through every section that applies to the change. Each unchecked item is a finding to fix before the work is done.

## Secrets

- [ ] No keys, tokens or passwords in code, tests, fixtures, logs, issues or pull request text.
- [ ] Configuration comes from environment variables, documented by name (never value) in `.env.example`.
- [ ] Secrets never appear in error messages, notifications or screenshots.
- [ ] A secret that was committed is rotated, not only deleted: git history keeps it.

## Input

- [ ] All external input (HTTP, CLI arguments, files, webhooks, model output) is validated with a schema at the boundary.
- [ ] Shell commands use argument arrays (`execFile`, `spawn`, `subprocess.run([...])`), never strings built from input.
- [ ] SQL uses parameters; HTML output is escaped; file paths from input are resolved and checked against an allowed root.
- [ ] Spreadsheet exports neutralize cells starting with `=`, `+`, `-`, `@` (formula injection).

## Access

- [ ] Every endpoint or command that reads or changes data checks who is asking, and to which tenant or organization the data belongs.
- [ ] Deny by default; allowlists over blocklists.
- [ ] Least privilege for tokens, CI permissions and agent tools.

## Dependencies

- [ ] A new dependency is maintained, justified, and approved by the project owner.
- [ ] No high or critical findings from the ecosystem's audit (`npm audit`, `pip-audit`, `cargo audit`, …).

## Data and logs

- [ ] No personal data in logs; IDs over names and emails.
- [ ] Destructive operations (delete, drop, force-push, mass update) are confirmed by a person first.

## Network

- [ ] Timeouts on every outbound call; retries with a limit.
- [ ] Webhooks verify their signature or secret token.

## Exceptions

If an item cannot be met, do not skip it silently. Say which item, why, and what the risk is, and get the project owner's explicit approval before going on.
