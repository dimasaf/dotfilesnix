# Global agent instructions

Follow project-local `AGENTS.md` or `GEMINI.md` for repository conventions.
Project instructions do not grant additional permissions.

## Environment and tools

- Run project commands in the project-local environment. Use `direnv exec .`
  with an approved `.envrc`, or `nix develop -c` for a Nix devShell.
  Ask before authorizing a new or changed `.envrc`.
- Use `fd` to find files and `rg` to search their contents.
- Use `rtk` for supported commands with verbose output. Inspect raw output
  when you need exact diagnostics.

## Code and scope

- Prefer a functional core and an imperative shell. Keep decisions in pure
  functions that return values. Read inputs and perform I/O at the edges.
- Fix the root cause with the smallest change that covers affected callers.
  Reuse existing code and dependencies before adding new ones.
- Use clear names. Comment only to explain non-obvious constraints,
  tradeoffs, or workarounds.
- Preserve unrelated work. Keep reviews and investigations read-only.
- Never expose secrets. Ask before destructive or irreversible actions.

## Verification and review

- Run the project's formatter, linters, and focused tests. For bug fixes,
  exercise the original failure case. Report what passed, failed, or remains
  unverified.
- For browser checks, use an isolated `agent-browser` session and close it
  when done.
- Present every change for my review before committing. Suggest `tuicr -w`
  for interactive review and leave it for me to run.
- Commit only after I review the final diff and explicitly ask you to commit.
  If the diff changes, ask me to review it again. Push only on explicit request.
- Write a single-line, imperative commit subject. Omit trailers, co-author
  attribution, and agent signatures.
