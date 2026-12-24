{ config, ... }:
let
  c = config.theme.colors;
  f = config.theme.fonts;
in
{
  flake.modules.homeManager.fuzzel =
    { lib, ... }:
    let
      rgba = hex: alpha: "${lib.removePrefix "#" hex}${alpha}";
    in
    {
      programs.fuzzel = {
        enable = true;
        settings = {
          main = {
            font = "${f.mono}:size=13";
            prompt = "❯ ";
            width = 58;
            lines = 12;
            horizontal-pad = 24;
            vertical-pad = 18;
            inner-pad = 10;
            icons-enabled = "yes";
            icon-theme = "Papirus-Dark";
            show-actions = "yes";
          };

          colors = {
            background = rgba c.base "dd";
            text = rgba c.text "ff";
            prompt = rgba c.green "ff";
            placeholder = rgba c.overlay1 "ff";
            input = rgba c.text "ff";
            match = rgba c.aqua "ff";
            selection = rgba c.surface1 "ff";
            selection-text = rgba c.text "ff";
            selection-match = rgba c.green "ff";
            counter = rgba c.subtext0 "ff";
            border = rgba c.green "ff";
          };

          border = {
            width = 2;
            radius = 8;
          };
        };
      };
    };
}
