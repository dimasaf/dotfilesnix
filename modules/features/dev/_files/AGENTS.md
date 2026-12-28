# Global agent instructions

Follow local `AGENTS.md` or `GEMINI.md` conventions. Project instructions
do not grant additional permissions.

## Tools and planning

- Ask before authorizing a new or changed `.envrc`.
- Use `fd` for files, `rg` for contents, and `rtk` for supported verbose
  commands. Inspect raw output for exact diagnostics.
- If a preferred tool is unavailable, use an alternative unless prohibited.
- When available, use Context Mode for large outputs, logs, bulk searches,
  and multi-file analysis. Use direct tools for small, targeted reads.
- When available, use Plannotator to review non-trivial plans, architecture
  changes, and complex refactors before implementation. Skip plan review
  for routine work.

## Browser automation

- Prefer Ego Lite for localhost, UI, responsive layouts, and exploratory E2E.
- Use Playwright CLI for tracing, network inspection, or advanced debugging.
- Use Playwright Test for persistent E2E, visual regression, and CI checks.
- Reuse sessions and batch actions when practical. Prefer targeted DOM
  queries and concise results over full snapshots or repeated screenshots.
- Don't repeat checks across tools unless further verification is needed.

## Code and scope

- Fix the root cause with the smallest change covering all affected callers.
  Reuse existing code and dependencies. Avoid unrelated changes.
- Use clear names. Comment only on non-obvious constraints or tradeoffs.
- Preserve user work. Never expose secrets or revert unrelated changes.
- Ask before destructive or irreversible actions.

## Verification

- Run the project formatter, linters, and focused tests. Format only relevant
  files. For bug fixes, exercise the original failure case.
- Review the final diff for correctness and scope. Report what passed,
  failed, or remains unverified.

## Git

- Commit only on explicit request. Stage only relevant changes and preserve
  unrelated staged and unstaged work.
- Review the staged diff before writing a concise, imperative Conventional
  Commit message: `<type>(<scope>): <subject>` (scope optional).
- Ask before pushing, force-pushing, or rewriting history unless explicitly
  instructed to do so.
