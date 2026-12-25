# Nix dotfiles

Personal dotfiles Both MacOs and NixOs platforms compose shared Home Manager and system features through `flake-parts` and the Dendritic Pattern.

## Gallery

NixOS Screenshot
![Nix desktop](screenshots/nixos.png)

MacOs Screenshot

## Philosophy

- **Consistent**
- **Shared Identity**
- **Plug and Play in Different Machine**
- **Declarative, Declarative, Declarative**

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

| Category           | Tools and settings                                               |
| ------------------ | ---------------------------------------------------------------- |
| Core CLI           | bat, eza, fd, jq, ripgrep, btop, Fastfetch, `nh` (`nom` + `nvd`) |
| Shell              | Zsh, Starship, fzf, autojump, direnv and nix-direnv              |
| Terminal and files | Ghostty, Yazi                                                    |
| Editor             | Neovim via Nixvim, LSP, completion, formatting, and linting      |
| Git                | Git, gh, Delta, Lazygit                                          |
| Development        | Go, Node.js, Bun;                                                |
| AI workflow        | OMP, Antigravity (`agy`), agent-browser, RTK, skills             |
| macOS desktop      | AeroSpace, SketchyBar, JankyBorders, nix-homebrew                |
| NixOS desktop      | Hyprland, Waybar, Fuzzel, Hyprpaper, Firefox, Ly, PipeWire       |
| Repository tooling | `nix develop` for `nixd`, `nixfmt`, `statix`, and `deadnix`      |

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
# macOS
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
- **OMP:** Home Manager links [MCP, extensions and skills](modules/features/dev/_files/omp/agent/) into `~/.omp/agent/` without replacing unrelated files. It sets `PI_CONFIG_FILES` to `~/.omp/agent/home-manager.yml`, an overlay sourced from [config.yml](modules/features/dev/_files/omp/agent/config.yml). These values override project and local settings. Edit the dotfiles source for managed values; OMP can still save other preferences to its own `config.yml`. After switching, open a fresh shell and restart OMP for `/vibe` (Hybrid) and `/vibe-super` (adaptive).

## Nix and Dendritic references

- [Nix flakes](https://nix.dev/concepts/flakes) and the [Nixpkgs module system](https://nix.dev/tutorials/module-system/) explain how inputs are pinned and configurations are composed.
- [The Dendritic Pattern](https://github.com/mightyiam/dendritic) explains how top-level modules group settings by feature rather than by host.
- [flake-parts](https://flake.parts/) composes the flake outputs, and [import-tree](https://github.com/vic/import-tree) discovers the modules.
