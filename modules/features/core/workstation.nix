{ config, ... }:
{
  flake.modules.homeManager.workstation = {
    imports = with config.flake.modules.homeManager; [
      base
      btop
      fastfetch
      dev
      git
      zsh
      starship
      ghostty
      yazi
      nixvim
    ];
  };
}
