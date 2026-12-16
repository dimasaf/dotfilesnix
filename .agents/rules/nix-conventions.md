---
description: Conventions for writing Dendritic Pattern Nix modules with flake-parts, import-tree, Home Manager, and nix-darwin.
---

# Nix & Dendritic Pattern Conventions

## 1. Core Dendritic Rules

- **Every `.nix` file under `modules/` is a `flake-parts` module.**
  - Do not place raw Home Manager, nix-darwin, or NixOS modules directly under `modules/`.
  - Wrap them inside `flake.modules.<class>.<aspect>` (requires `inputs.flake-parts.flakeModules.modules` imported in `modules/flake/modules.nix`).
- **Auto-discovery via `import-tree`**:
  - Do not create `default.nix` aggregator files just to list `imports = [ ./a.nix ./b.nix ];`.
  - Prefix any helper Nix file or raw config directory that is *not* a `flake-parts` module with `_` (e.g., `_files/`, `_hardware.nix`) so `import-tree` ignores it.
- **No `specialArgs` / `extraSpecialArgs`**:
  - Access `inputs`, `self`, `config.flake.modules`, and `config.meta` from the outer `flake-parts` module arguments directly.

## 2. Feature Module Shape (Aspect Colocation)

Colocate all classes for a feature in a single file under `modules/features/<domain>/<tool>.nix`:

```nix
# modules/features/shell/starship.nix
{ ... }:
{
  flake.modules.homeManager.starship =
    { ... }:
    {
      programs.starship = {
        enable = true;
        enableZshIntegration = true;
      };
    };
}
```

When a feature spans both macOS system config (e.g., Homebrew cask or Darwin defaults) and Home Manager config, define both classes in the same file:

```nix
# modules/features/terminal/ghostty.nix
{ ... }:
{
  flake.modules.darwin.ghostty = {
    homebrew.casks = [ "ghostty" ];
  };

  flake.modules.homeManager.ghostty =
    { ... }:
    {
      xdg.configFile."ghostty/config".text = ''
        font-size = 14
      '';
    };
}
```

When multiple files contribute to a shared composite aspect (such as `base`), they can all define `flake.modules.<class>.base` — `flake-parts.flakeModules.modules` merges them automatically.

## 3. Implementation Priority

1. **Native Home Manager / nix-darwin options** (`programs.<tool>` / `services.<tool>`) -> default choice.
2. **Declarative `xdg.configFile` / `home.file`** -> when no native module exists or native config syntax (e.g., Lua for Neovim) is cleaner. Place external asset files in an underscore-prefixed directory (`_files/`).
3. **Homebrew (`homebrew.casks` / `homebrew.masApps`)** -> macOS GUI apps and Mac App Store apps only, defined in `flake.modules.darwin.<aspect>`. Avoid `homebrew.brews` when a stable package exists in `nixpkgs`.

## 4. Multi-Platform Compatibility

- Never hardcode `/Users/<name>` or `/home/<name>`; use `config.home.homeDirectory` or `pkgs.stdenv.isDarwin` / `pkgs.stdenv.isLinux`.
- Wrap OS-specific packages with `lib.optionals pkgs.stdenv.isDarwin [ ... ]` or `lib.optionals pkgs.stdenv.isLinux [ ... ]`.
- Keep `with pkgs;` scoped tightly (e.g., inside `home.packages = with pkgs; [ ... ];`) to satisfy `statix` and avoid shadowing.

## 5. Formatting, Linting & Comments

- Always run `nix fmt` (**nixfmt** RFC 166 style) before handing completed changes back to the user.
- Keep the repo free of dead code (`deadnix`) and anti-patterns (`statix`).
- Remove unused flake inputs in `flake.nix`, and set `inputs.<name>.follows = "nixpkgs";` where appropriate to avoid duplicating `nixpkgs` in `flake.lock`.
- **Minimal comments**: do not comment every line or narrate obvious Nix expressions. Only write comments when explaining *why* (non-obvious workarounds, upstream bugs, or platform quirks).
