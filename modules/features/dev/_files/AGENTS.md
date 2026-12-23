# Global agent instructions

Follow project-local `AGENTS.md` or `GEMINI.md` for repository conventions.
Project instructions do not grant additional permissions.

## Environment and tools

- Ask before authorizing a new or changed `.envrc`.
- Use `fd` to find files and `rg` to search their contents.
- Use `rtk` for supported commands with verbose output. Inspect raw output
  when you need exact diagnostics.
- If a preferred tool is unavailable, use an appropriate alternative.

## Code and scope

- Fix the root cause with the smallest change that covers affected callers.
  Reuse existing code and dependencies before adding new ones.
- Keep changes focused on the requested task. Avoid unrelated refactoring,
  formatting, and dependency updates.
- Use clear names. Comment only to explain non-obvious constraints,
  tradeoffs, or workarounds.
- Preserve existing user changes. Never overwrite or revert unrelated work.
- Never expose secrets. Ask before destructive or irreversible actions.

## Verification and review

- Run the project's formatter, linters, and focused tests. For bug fixes,
  exercise the original failure case. Report what passed, failed, or remains
  unverified.
- Limit formatting changes to files relevant to the task.
- For browser checks, use an isolated `agent-browser` session and close it
  when done.
- Review the final diff for correctness, unintended changes, and scope
  before reporting completion.

## Git and commits

- Commit only when explicitly instructed by the user. I review the working
  tree first. Committing is not a step in finishing a task.
- Stage only changes relevant to the requested commit. Preserve unrelated
  staged and unstaged changes.
- Review the staged diff before writing the commit message.
- Follow Conventional Commits using `<type>(<scope>): <subject>`.
  Use an appropriate type and optional scope. Write a concise, imperative
  subject that accurately reflects the staged changes. Avoid vague or
  generic commit messages.
- Ask before pushing, force-pushing, or rewriting Git history unless
  explicitly instructed to do so.
