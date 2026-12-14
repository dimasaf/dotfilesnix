{ config, ... }:
let
  c = config.theme.colors;
in
{
  flake.modules.darwin.ghostty = {
    homebrew.casks = [ "ghostty" ];
  };

  flake.modules.homeManager.ghostty =
    { pkgs, ... }:
    {
      fonts.fontconfig.enable = true;

      home.packages = [
        pkgs.nerd-fonts.jetbrains-mono
      ];

      xdg.configFile."ghostty/config".text = ''
        font-family = JetBrainsMono Nerd Font
        font-size = 14

        window-padding-x = 12
        window-padding-y = 10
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
