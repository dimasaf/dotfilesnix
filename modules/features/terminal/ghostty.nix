{ config, ... }:
let
  c = config.theme.colors;
  f = config.theme.fonts;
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
      blur = if pkgs.stdenv.hostPlatform.isDarwin then "macos-glass-regular" else "40";
    in
    {
      fonts.fontconfig.enable = true;

      home.packages = [
        pkgs.nerd-fonts.jetbrains-mono
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        pkgs.ghostty
      ];

      xdg.configFile."ghostty/config".text = ''
        font-family = ${f.mono}
        font-size = 10

        window-padding-x = 10
        window-padding-y = 8
        background-opacity = 0.95
        background-blur = ${blur}
        macos-titlebar-style = hidden
        macos-option-as-alt = true
        quit-after-last-window-closed = true

        background = ${c.base}
        foreground = ${c.text}
        cursor-color = ${c.green}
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
    };
}
