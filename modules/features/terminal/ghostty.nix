{ config, lib, ... }:
let
  activeTheme = config.theme.active;
  presets = config.theme.presets;
  s = config.theme.style.terminal;
  f = config.theme.fonts;

  mkTheme =
    preset:
    let
      c = preset.colors;
      cursorColor = c.${preset.style.terminal.cursor} or preset.style.terminal.cursor;
    in
    ''
      background = ${c.base}
      foreground = ${c.text}
      cursor-color = ${cursorColor}
      cursor-text = ${c.base}
      selection-background = ${c.surface1}
      selection-foreground = ${c.text}

      palette = 0=${c.surface0}
      palette = 1=${c.red}
      palette = 2=${c.green}
      palette = 3=${c.yellow}
      palette = 4=${c.blue}
      palette = 5=${c.purple}
      palette = 6=${c.aqua}
      palette = 7=${c.subtext0}
      palette = 8=${c.surface2}
      palette = 9=${c.red}
      palette = 10=${c.green}
      palette = 11=${c.yellow}
      palette = 12=${c.blue}
      palette = 13=${c.pink}
      palette = 14=${c.skye}
      palette = 15=${c.text}
    '';

  themeFiles = lib.mapAttrs' (name: preset: {
    name = "ghostty/themes/${name}";
    value.text = mkTheme preset;
  }) presets;
in
{
  flake.modules.darwin.ghostty =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.ghostty-bin ];
    };

  flake.modules.homeManager.ghostty =
    { lib, pkgs, ... }:
    let
      blur = if pkgs.stdenv.hostPlatform.isDarwin then "macos-glass-regular" else "20";
    in
    {
      fonts.fontconfig.enable = true;

      home.packages = [
        pkgs.nerd-fonts.jetbrains-mono
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        pkgs.ghostty
      ];

      xdg.configFile = themeFiles // {
        "ghostty/config".text = ''
          font-family = ${f.mono}
          font-size = 10

          theme = ${activeTheme}
          window-padding-x = ${toString s.paddingX}
          window-padding-y = ${toString s.paddingY}
          background-opacity = ${toString s.opacity}
          background-blur = ${blur}
          macos-titlebar-style = hidden
          macos-option-as-alt = true
          quit-after-last-window-closed = true
        '';
      };
    };
}
