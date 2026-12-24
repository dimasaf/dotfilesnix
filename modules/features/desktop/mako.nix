{ config, ... }:
let
  c = config.theme.colors;
  f = config.theme.fonts;
in
{
  flake.modules.homeManager.mako = {
    services.mako = {
      enable = true;
      settings = {
        font = "${f.mono} 10";
        background-color = c.base;
        text-color = c.text;
        border-color = c.green;
        border-size = 2;
        border-radius = 8;
        default-timeout = 5000;
        padding = "10";
      };
    };
  };
}
