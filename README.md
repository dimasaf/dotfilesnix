# Nix dotfiles

Personal dotfiles for Apple Silicon macOS and x86-64 Linux. Both hosts share a Home Manager workstation profile; nix-darwin also manages macOS system settings.

## Prerequisites

- Git and [Nix](https://nix.dev/install-nix), with `nix-command` and `flakes` enabled. If they are disabled, add `extra-experimental-features = nix-command flakes` to `nix.conf`.
- Clone to `~/dotfiles` to use the `rebuild`, `switch`, and `devinit` helpers. The explicit flake commands work from any checkout.
- **macOS:** Apple Silicon, administrator access, and [`darwin-rebuild`](https://github.com/nix-darwin/nix-darwin#getting-started) for the commands below. The configuration manages Homebrew through nix-homebrew.
- **Linux:** x86-64 and [standalone Home Manager with flakes](https://nix-community.github.io/home-manager/nix-flakes/standalone.html). Ghostty needs a graphical session, such as WSLg on WSL.

## Structure

```text
flake.nix          # Flake inputs and module discovery
flake.lock         # Pinned input revisions
modules/
  flake/           # Supported systems, metadata, theme, formatter, and dev shell
  features/        # Tool and desktop configuration, grouped by feature
  hosts/           # Machine-specific settings and feature selection
templates/         # Standalone project flakes for Node.js, Go, and Java
.github/workflows/ # Formatting, linting, and host evaluation in CI
```

`import-tree` discovers the top-level flake-parts modules under `modules/`. A feature can expose Home Manager and nix-darwin settings from the same file, as [Ghostty](modules/features/terminal/ghostty.nix) does. Both hosts select their shared user features through the [workstation profile](modules/features/core/workstation.nix).

## What's included

| Category           | Tools and settings                                                                  |
| ------------------ | ----------------------------------------------------------------------------------- |
| Core CLI           | bat, eza, fd, jq, ripgrep, btop, Fastfetch                                          |
| Shell              | Zsh, Starship, fzf, autojump, direnv and nix-direnv                                 |
| Terminal and files | Ghostty on both hosts, JetBrainsMono Nerd Font, Yazi                                |
| Editor             | Neovim via Nixvim, Evergarden, LSP, completion, formatting and linting              |
| Git                | Git, Delta, GitHub CLI, Lazygit                                                     |
| Development        | Go, FFmpeg; standalone dev-shell templates for Node.js, Go, and Java                |
| AI workflow        | OMP, Antigravity (`agy`), agent-browser, RTK, skills, tuicr                         |
| macOS desktop      | AeroSpace, SketchyBar, JankyBorders, system defaults, Touch ID for `sudo`, Homebrew |
| Repository tooling | `nix develop` for nixd, nixfmt, statix, and deadnix                                 |

## Configuration

### Customize your setup

- **Account and Git identity:** edit `username`, `gitName`, and `gitEmail` in [meta.nix](modules/flake/meta.nix). Use the name of your local account.
- **Host settings:** edit the matching host file below for the architecture, home directory, or machine-specific features. If you rename a flake target, update the matching entry in [CI](.github/workflows/ci.yml) and the [Nixd option lookups](modules/features/editor/nixvim/lsp.nix).
- **Features:** add a module under `modules/features/<domain>/`. Expose shared user settings as `flake.modules.homeManager.<name>` and add the aspect to the workstation profile. Expose macOS system settings as `flake.modules.darwin.<name>` and select the aspect in the Mac host. Keep raw assets in underscore-prefixed directories such as `_files/`. Run `git add -N <path>` before evaluating a new module in a Git checkout.
- **Theme:** edit [theme.nix](modules/flake/theme.nix) for shared colors and [Nixvim UI settings](modules/features/editor/nixvim/ui.nix) for Neovim's Evergarden variant.

### Build and apply

| Host                                                         | Platform         | Flake target           |
| ------------------------------------------------------------ | ---------------- | ---------------------- |
| [MacBook Air](modules/hosts/darwin/dimasafs-MacBook-Air.nix) | `aarch64-darwin` | `dimasafs-MacBook-Air` |
| [Linux](modules/hosts/linux/linux.nix)                       | `x86_64-linux`   | `homenix`              |

Run from the checkout. If you changed the username or flake target, substitute the new target in the commands.

```sh
# macOS
darwin-rebuild build --flake .#dimasafs-MacBook-Air
sudo darwin-rebuild switch --flake .#dimasafs-MacBook-Air

# Linux
home-manager build --flake '.#homenix'
home-manager switch -b backup --flake '.#homenix'
```

After activation, `rebuild` and `switch` target the configured host from `~/dotfiles`. Use `cleanup --dry-run` to preview garbage collection. Plain `cleanup` does not prune rollback generations.

For a project shell, run `devinit node`, `devinit go`, or `devinit java` in the project directory. This copies a [standalone template](templates/) and authorizes its `.envrc` with direnv.

To check changes, run `nix fmt` and `nix flake check`. CI also evaluates the host derivations without building them.

### AI workflow

- **OMP:** Home Manager links [MCP, extensions and skills](modules/features/dev/_files/omp/agent/) into `~/.omp/agent/` without replacing unrelated files. It sets `PI_CONFIG_FILES` to `~/.omp/agent/home-manager.yml`, an overlay sourced from [config.yml](modules/features/dev/_files/omp/agent/config.yml). These values override project and local settings. Edit the dotfiles source for managed values; OMP can still save other preferences to its own `config.yml`. After switching, open a fresh shell and restart OMP for `/vibe` (Hybrid) and `/vibe-super` (adaptive).
- **Vibe Super routing:** The director uses the configured model (Sol Medium by default). Astra Medium handles requirement refinement, implementation and its verification. Sol Medium handles local design, refactoring, standalone tests, schema work, debugging and review. Sol Low handles mechanical work. The director can request read-only Astra Medium advice after two failed fixes, a concrete race or data integrity risk, an unresolved critical finding, or an inconclusive correctness check. Astra High handles major architectural decisions. This requires access to both OpenAI Codex models. Plain `/vibe` keeps its native model selection.
- **OMP dependencies:** Install [Caveman](https://github.com/JuliusBrussee/caveman) 5.1.0 with its OMP integration and [Ponytail](https://github.com/DietrichGebert/ponytail) 5.4.0 from its marketplace. For REA, run `npx --package=rea-agents@7.2.0 -- rea --help` once to approve and cache the package. The MCP entry disables automatic installation. Sign in separately; Home Manager does not manage credentials, sessions or telemetry consent.
- **First activation:** Home Manager installs shared rules at `~/.omp/agent/AGENTS.md` and `~/.gemini/config/AGENTS.md`. macOS and the Linux command above save conflicting regular files with a `.backup` suffix. Move any existing backups or unmanaged symlinks out of the way first; merge rules you want to keep into the [shared source](modules/features/dev/_files/AGENTS.md).
- **Migrating from Homebrew:** After switching, open a fresh shell and run `type -a omp agy`. Once both Nix binaries work, uninstall only the old Homebrew copies if present: `brew uninstall can1357/tap/omp` and `brew uninstall --cask antigravity-cli`. Recheck the paths. Leave global Homebrew cleanup off.
- **Browser setup:** The Nix package supplies Chromium on Linux. On macOS, run `agent-browser install` if no compatible browser is available, or use `--executable-path` with an existing Chrome binary. For parallel work, use a distinct `agent-browser --session <name>` in each worktree and close that session when done. Use a test profile rather than attaching to your signed-in browser.
- **Review:** Run `tuicr -w` from the agent's worktree. Add comments, press `y` to copy them, and send them back to the agent before committing.

## Nix and Dendritic references

- [Nix flakes](https://nix.dev/concepts/flakes) and the [Nixpkgs module system](https://nix.dev/tutorials/module-system/) explain how inputs are pinned and configurations are composed.
- [The Dendritic Pattern](https://github.com/mightyiam/dendritic) explains how top-level modules group settings by feature rather than by host.
- [flake-parts](https://flake.parts/) composes the flake outputs, and [import-tree](https://github.com/denful/import-tree) discovers the modules.
