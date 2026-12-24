# Nix dotfiles

Personal dotfiles for Apple Silicon macOS (nix-darwin) and x86-64 NixOS. Both platforms compose shared Home Manager and system features through `flake-parts` and the Dendritic Pattern.

## Prerequisites

- Git and [Nix](https://nix.dev/install-nix), with `nix-command` and `flakes` enabled. If they are disabled, add `extra-experimental-features = nix-command flakes` to `nix.conf`.
- Clone to `~/dotfiles` to use the `rebuild`, `switch`, `cleanup`, and `devinit` helpers. Explicit flake commands work from any checkout.
- **macOS:** Apple Silicon, administrator access, and [`darwin-rebuild`](https://github.com/nix-darwin/nix-darwin#getting-started) for the initial switch. Homebrew casks are managed through `nix-homebrew`.
- **NixOS:** Flakes enabled on the target host.

## Structure

```text
flake.nix          # Flake inputs and module discovery
flake.lock         # Pinned input revisions
modules/
  flake/           # Supported systems, metadata, theme, formatter, and dev shell
  features/        # Tool, desktop, macOS, and NixOS aspects grouped by domain
  hosts/           # Per-host configurations under darwin/ and nixos/
templates/         # Standalone project flakes for Node.js, Go, and Java
.github/workflows/ # Formatting, linting, and host evaluation in CI
```

`import-tree` discovers top-level `flake-parts` modules under `modules/`. A single feature file can expose Home Manager, nix-darwin, and NixOS aspects together, as [Ghostty](modules/features/terminal/ghostty.nix) and [LLM agents](modules/features/dev/llm-agents.nix) do. Hosts compose user profiles from `modules/features/core/` (`workstation`, `server`, `desktop`).

## What's included

| Category           | Tools and settings                                                                      |
| ------------------ | --------------------------------------------------------------------------------------- |
| Core CLI           | bat, eza, fd, jq, ripgrep, btop, Fastfetch, `nh` (`nom` + `nvd`)                        |
| Shell              | Zsh, Starship, fzf, autojump, direnv and nix-direnv                                     |
| Terminal and files | Ghostty, JetBrainsMono Nerd Font, Yazi                                                  |
| Editor             | Neovim via Nixvim, Evergarden, LSP, completion, formatting, and linting                 |
| Git                | Git, Delta, GitHub CLI, Lazygit                                                         |
| Development        | Go, Node.js, Bun, FFmpeg; standalone dev-shell templates for Node.js, Go, and Java      |
| AI workflow        | OMP, Antigravity (`agy`), agent-browser, RTK, skills                                    |
| macOS desktop      | AeroSpace, SketchyBar, JankyBorders, system defaults, Touch ID for `sudo`, Homebrew     |
| NixOS desktop      | Hyprland (Lua config), Waybar, Fuzzel, Mako, Hyprpaper, Firefox, Ly, PipeWire           |
| NixOS system       | Flake-only (`nix.channel.enable = false`), `nix-ld`, Tailscale, SSH on `tailscale0`, zramSwap |
| Repository tooling | `nix develop` for `nixd`, `nixfmt`, `statix`, and `deadnix`                             |

## Configuration

### Customize your setup

- **Account and Git identity:** edit `username`, `gitName`, and `gitEmail` in [meta.nix](modules/flake/meta.nix).
- **Host settings:** edit or add a host file under `modules/hosts/{darwin,nixos}/`. Keep raw hardware scans prefixed with `_` (for example `_<host>-hardware.nix`) so `import-tree` skips them. If you add or rename a flake target, update [CI](.github/workflows/ci.yml).
- **Features:** add a module under `modules/features/<domain>/`. Expose aspects under `flake.modules.{homeManager,darwin,nixos}.<name>` and wire them into the relevant profile or host. Keep raw assets in underscore-prefixed directories such as `_files/`. Run `git add -N <path>` before evaluating a new file in a Git checkout.
- **Theme and fonts:** edit [theme.nix](modules/flake/theme.nix) for shared colors (`theme.colors`) and font families (`theme.fonts`), and [Nixvim UI settings](modules/features/editor/nixvim/ui.nix) for Neovim's Evergarden variant.

### Build and apply

| Platform         | Host directory          | Flake target |
| ---------------- | ----------------------- | ------------ |
| `aarch64-darwin` | `modules/hosts/darwin/` | `[host]`     |
| `x86_64-linux`   | `modules/hosts/nixos/`  | `[host]`     |

Run from the checkout on the first switch, substituting `[host]` with the matching target name:

```sh
# macOS (nix-darwin)
darwin-rebuild build --flake .#[host]
sudo darwin-rebuild switch --flake .#[host]

# NixOS
nixos-rebuild build --flake .#[host]
sudo nixos-rebuild switch --flake .#[host]
```

After activation, `nh` is installed on both macOS and NixOS and the helper commands target the active host from `~/dotfiles`:

- **`rebuild` / `switch`:** runs `nh darwin build/switch` on macOS and `nh os build/switch` on NixOS.
- **`cleanup`:** runs `nh clean all` (defaults to `--keep 5`; pass a duration like `cleanup 7d` or flags like `cleanup --dry`).
- **`devinit <node|go|java>`:** copies a [standalone template](templates/) into the current directory and authorizes its `.envrc` with `direnv`.

To validate changes before switching, run `nix fmt` and `nix flake check`. CI also evaluates all host derivations without building them.

### AI workflow

- **First activation:** Home Manager installs shared rules at `~/.omp/agent/AGENTS.md` and `~/.gemini/config/AGENTS.md`. Conflicting regular files are backed up with a `.backup` suffix on both macOS and NixOS. Move any existing backups or unmanaged symlinks out of the way first, and merge rules you want to keep into the [shared source](modules/features/dev/_files/AGENTS.md).
- **Migrating from Homebrew (macOS):** After switching, open a fresh shell and run `type -a omp agy`. Once both Nix binaries work, uninstall only the old Homebrew copies if present: `brew uninstall can1357/tap/omp` and `brew uninstall --cask antigravity-cli`. Recheck the paths and leave global Homebrew cleanup off.
- **Browser setup:** The Nix package supplies Chromium on Linux. On macOS, run `agent-browser install` if no compatible browser is available, or use `--executable-path` with an existing Chrome binary. For parallel work, use a distinct `agent-browser --session <name>` in each worktree and close that session when done. Use a test profile rather than attaching to your signed-in browser.

## Nix and Dendritic references

- [Nix flakes](https://nix.dev/concepts/flakes) and the [Nixpkgs module system](https://nix.dev/tutorials/module-system/) explain how inputs are pinned and configurations are composed.
- [The Dendritic Pattern](https://github.com/mightyiam/dendritic) explains how top-level modules group settings by feature rather than by host.
- [flake-parts](https://flake.parts/) composes the flake outputs, and [import-tree](https://github.com/vic/import-tree) discovers the modules.
