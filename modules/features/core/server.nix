{ config, ... }:
{
  flake.modules.homeManager.server = {
    imports = with config.flake.modules.homeManager; [
      base
      btop
      fastfetch
      dev
      git
      zsh
      starship
      yazi
      nixvim
    ];
  };
}
