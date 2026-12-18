---
name: testing-strategy
description: How to write tests that prove a change works. Use when writing or changing tests, implementing a feature, an acceptance criterion or a bug fix, refactoring, or reviewing whether a change is tested enough. Use it even when the user does not mention tests, as long as the change alters behaviour, and when a test fails after a change or CI is red and the user just wants it green.
---

# Testing strategy

Tests are the evidence that a change works. A change without a test that would fail without it is unproven.

## Write tests from the requirement, not from the code

1. Take each acceptance criterion from the issue, spec or bug report.
2. Write at least one test that checks it from the outside: a public function, an HTTP endpoint, CLI output.
3. Run it and watch it fail for the right reason. Then write the code until it passes.

## What to test

| Change | Test |
|---|---|
| Pure logic | Unit tests with edge cases: empty, one, many, invalid, boundary |
| Config or input parsing | One valid case, and one test per rule that must reject |
| I/O (files, HTTP, git, processes) | Integration test against a temp directory, local server or temp repo; no calls to third parties |
| Bug fix | A regression test that reproduces the bug first |
| Refactor | Existing tests unchanged and green; add tests first where coverage is missing |

## Rules

- Name tests after behaviour: `rejects a discount over 100 percent`, not `test2`.
- One behaviour per test: arrange, act, assert.
- No sleeps and no real clock: inject time and randomness. Sleeps make tests slow and flaky, and a real clock gives a different result on another day.
- Mock only what you do not own (third-party APIs). Prefer simple fakes over deep mocks. A mock of your own code keeps passing after the real code changed, so it hides the bugs between them.
- Tests run offline and give the same result every time. A flaky test is a bug.
- Never weaken, skip or delete a test to make a change pass: a silenced test still shows green and proves nothing. If a test is wrong, say why in the pull request.
- Before you finish, run the project's full test command, not only the new tests.

## Example

```ts
it("rejects a discount over 100 percent", () => {
  const invoice = makeInvoice({ discountPercent: 150 });
  expect(() => total(invoice)).toThrow(/discount/);
});
```

Arrange the input, act once, assert on the observable result.
