# AGENTS.md

Primary instructions for all AI coding agents working in this `dotfiles` repository (Nix + Flakes + `flake-parts` + **Dendritic Pattern** via `import-tree` for macOS `nix-darwin` and Linux/WSL `home-manager` / `NixOS`).

## Repository Context

- **Architecture**: read the [README](./README.md) before making structural changes.
- **Stack**: Nix Flakes, `flake-parts`, `import-tree`, `nix-darwin`, `home-manager`, Homebrew (macOS GUI casks only), `treefmt-nix` (`nixfmt`, `statix`, `deadnix`).
- **Pattern**: **Dendritic Pattern** — every `.nix` file under `modules/` is a top-level `flake-parts` module auto-imported by `import-tree`. Feature modules expose aspects via `flake.modules.{homeManager,darwin,nixos}.<aspect>`.
- **Target platforms**: `aarch64-darwin`, `x86_64-linux` (and `aarch64-linux` as needed).
- **Language standard**: write all repository documentation, rules, skills, comments, and commit messages in **English**.

## Mandatory Rules

1. **Follow the Dendritic Pattern Strictly**
   - Every `.nix` file under `modules/` must be a valid `flake-parts` module.
   - Never add manual `imports = [ ./foo.nix ];` boilerplate for files under `modules/` — `import-tree` handles discovery automatically.
   - Prefix non-flake-parts files or raw asset directories with `_` (e.g., `_files/`, `_hardware.nix`) so `import-tree` skips them.
   - See [.agents/rules/nix-conventions.md](./.agents/rules/nix-conventions.md) for details.
2. **Git-Track Only With Intent-to-Add — Never Commit**
   - Nix Flakes only see files tracked by Git, so you may run `git add -N <file>` when needed for formatting/evaluation.
   - **Never** run `git commit` or `git push`. The user reviews and commits all changes.
3. **Never Run `build` or `switch` — User Only**
   - **Never** run `darwin-rebuild build/switch`, `home-manager build/switch`, or `nixos-rebuild build/switch`.
   - The user is responsible for building and switching all system/home configurations. Provide the exact command(s) for the user to run when handing off work.
4. **Never Commit Secrets**
   - Reject or redact tokens, API keys, private keys, passwords, and local credentials. See [.agents/rules/safety-and-secrets.md](./.agents/rules/safety-and-secrets.md).
5. **Cross-Platform First**
   - Aspects under `flake.modules.homeManager.*` must evaluate cleanly on both macOS and Linux/WSL. Guard platform-specific logic with `lib.mkIf pkgs.stdenv.isDarwin` / `isLinux`.
   - Prefer Nix (`nixpkgs`) for CLI tools; colocate macOS GUI casks in `flake.modules.darwin.*` inside the same feature file.
6. **Keep Comments Minimal**
   - Do not comment every line or restate obvious code. Add comments only when explaining non-obvious intent, workarounds, or constraints.
7. **Always Format Before Handing Back**
   - Run `nix fmt` (and lightweight static linters like `statix` / `deadnix` if available) before presenting finished changes to the user.

## Available Workflows / Skills

Use the corresponding skill in `.agents/skills/` for these tasks:

- **Add a new Dendritic feature/aspect module**: `.agents/skills/add-module/SKILL.md`
- **Add a new host (macOS / Linux / WSL / NixOS)**: `.agents/skills/add-host/SKILL.md`
- **Format, lint, and verify the flake**: `.agents/skills/verify-flake/SKILL.md`
