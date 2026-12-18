# Issue and pull request templates

Use the repository's own templates (`.github/ISSUE_TEMPLATE`, `.github/pull_request_template.md`) when they exist. Otherwise use these.

## User story

Title: `[US-07] Customers can export their invoices`
Label: `User Story`

```markdown
As a customer, I want to export my invoices as CSV, so that I can hand them to my accountant.

## Acceptance criteria
- [ ] An "Export" button on the invoices page downloads a CSV of the current filter.
- [ ] The CSV has date, number, amount and status columns.
- [ ] Exporting 10,000 invoices takes under 5 seconds.

## Sub-issues
Linked below.
```

## Sub-issue

Title: `[US-07-02] Add the CSV export endpoint`
Label: `Issue`

```markdown
## Work
Add `GET /invoices/export` that streams the filtered invoices as CSV.

## Acceptance criteria
- [ ] Returns `text/csv` with the four columns, in the order above.
- [ ] Respects the same filters as the list endpoint.
- [ ] Streams rows instead of loading everything into memory.

## Verification
Unit test for the CSV row format; integration test with 10,000 seeded invoices.
```

## Pull request

Title: `feat: add the CSV export endpoint`

```markdown
Closes #42

Streams filtered invoices as CSV from `GET /invoices/export`.

**Verified:** `npm test` (new tests in `invoices.export.test.ts`), manual export of 10,000 seeded rows in 1.8 s.

**Docs:** README "Exporting invoices" section added.
```

## Commit prefixes

| Prefix | For |
|---|---|
| `feat:` | New behaviour for users |
| `fix:` | A bug fix |
| `test:` | Tests only |
| `docs:` | Documentation only |
| `refactor:` | Code change without behaviour change |
| `ci:` | Pipelines and workflows |
| `chore:` | Tooling, dependencies, housekeeping |

## Branch names

`<issue-number>-<short-slug>`, for example `42-us-07-02-csv-export-endpoint`. Lowercase, hyphens, no more than about 50 characters.
