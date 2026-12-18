# AGENTS.md template

Fill every section from the repository. Delete a section rather than leave it generic.

```markdown
# AGENTS.md

<One or two sentences: what this project is and who uses it.>

## Commands

| Task | Command |
|---|---|
| Install | `npm ci` |
| Dev server | `npm run dev` (http://localhost:3000) |
| Lint + format check | `npm run lint` |
| Type check | `npm run typecheck` |
| All tests | `npm test` |
| One test file | `npx vitest run src/invoices/export.test.ts` |
| Build | `npm run build` |

## Layout

- `apps/web/`: Next.js frontend. UI only, no business rules.
- `packages/domain/`: pure business rules and types. Must not import from `apps/` or any framework.
- `packages/db/`: Prisma schema and migrations. `generated/` is written by `npm run db:generate`; never edit it by hand.
- `scripts/`: one-off maintenance scripts, not part of the build.

## Conventions

- TypeScript strict mode; no `any` without a comment saying why.
- Tests sit next to the code as `*.test.ts`.
- Commits: `feat:`, `fix:`, `test:`, `docs:`, `refactor:`, `ci:`, `chore:` prefixes.
- Config comes from environment variables listed in `.env.example`; never hard-code secrets or URLs.

## Traps

- The e2e suite needs `docker compose up db` first and takes about 4 minutes; run unit tests while iterating.
- `npm run build` fails if `SITE_URL` is unset.

## Definition of done

Before saying a task is finished, run and pass:
1. `npm run lint`
2. `npm run typecheck`
3. `npm test`

If one fails and you cannot fix it, say which and paste the error. Do not report the task as done.

## More

- Architecture decisions: `docs/adr/`
- Deployment: `docs/deploy.md`
```

## Checklist before handing over

- [ ] Every command was seen in the repo, and the main ones were run.
- [ ] Every folder named exists.
- [ ] Rules are instructions an agent can follow, not values.
- [ ] Under about 150 lines.
- [ ] Unsure points are marked `TODO(confirm):`.
