{ config, ... }:
{
  flake.modules.homeManager.desktop = {
    imports = with config.flake.modules.homeManager; [
      server
      ghostty
      firefox
      hyprland
      waybar
      fuzzel
      mako
      hyprpaper
    ];
  };
}
