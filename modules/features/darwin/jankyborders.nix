{ config, ... }:
let
  c = config.theme.colors;
  hex = color: builtins.replaceStrings [ "#" ] [ "0xff" ] color;
in
{
  flake.modules.darwin.jankyborders = {
    services.jankyborders = {
      enable = true;
      hidpi = false;
      style = "round";
      width = 2.5;
      active_color = hex c.green;
      inactive_color = hex c.surface1;
    };
  };
}
