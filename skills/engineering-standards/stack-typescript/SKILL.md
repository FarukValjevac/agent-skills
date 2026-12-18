---
name: stack-typescript
description: Conventions for TypeScript on Node.js projects. Use when creating or changing .ts files, tsconfig.json or package.json, scaffolding a TypeScript project or a Node script, adding or replacing a dependency, fixing a compiler error, or setting up lint, typecheck and test scripts and CI for TypeScript.
---

# Stack: TypeScript on Node.js

The project's own `AGENTS.md` and configs win over this skill. Use this for new projects and where the project says nothing. In an existing project, keep the libraries and tools it already uses; never migrate to the choices below without an issue for it.

## Project shape

```
package.json        "type": "module", engines node >= 22, the scripts below
tsconfig.json       strict, NodeNext, noUncheckedIndexedAccess; noEmit when run with tsx
eslint.config.js    @eslint/js + typescript-eslint recommended, node globals
src/                code; tests next to it as *.test.ts
scripts/            CLI entry points run with tsx
```

Every project has these scripts: `format`, `format:check`, `lint`, `typecheck`, `test`, and `check` running all of them. CI runs `npm ci`, then `npm run check`.

## Code

- ES modules; import local files with the `.js` extension (`./invoice.js`).
- Validate every boundary with Zod and derive the types with `z.infer`; no hand-written duplicate types.
- Prefer plain functions and data over classes. Inject I/O (clock, fetch, file system root) so tests stay offline.
- Throw `Error` with a message that says what to do; never swallow an error silently.
- `async`/`await`, no floating promises; every network call has a timeout (`AbortSignal.timeout`).
- Node built-ins with the `node:` prefix (`node:fs`, `node:path`).
- No `any`: use `unknown` and narrow. No non-null assertions to silence the compiler.

## Libraries

| Need | Use | Avoid | Why |
|---|---|---|---|
| Validation | `zod` | hand-written checks | One schema gives the runtime check and the type, so they cannot drift apart. |
| YAML | `yaml` | `js-yaml` | Supports YAML 1.2 and keeps comments when a file is written back. |
| Tests | `vitest` | jest | Runs ES modules and TypeScript without a transform setup. |
| HTTP client | built-in `fetch` | axios, request | Built into Node, so no dependency; takes `AbortSignal.timeout`. |
| Run TypeScript | `tsx` | ts-node | Runs ES modules with no loader flags or config. |
| Format and lint | Prettier, ESLint flat config | TSLint, per-file style rules | TSLint is deprecated; flat config is ESLint's current format. |

A new runtime dependency needs the project owner's approval; dev tools from this table do not.

## Commands

```sh
npm ci && npm run check   # what CI runs
npx tsx scripts/<name>.ts # run a script
```
