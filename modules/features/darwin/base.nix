{ config, ... }:
{
  flake.modules.darwin.base = {
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    nixpkgs.config.allowUnfree = true;

    security.pam.services.sudo_local.touchIdAuth = true;

    system = {
      primaryUser = config.meta.username;
      stateVersion = 6;
    };
  };
}
