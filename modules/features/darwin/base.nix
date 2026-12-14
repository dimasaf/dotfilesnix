{ config, ... }:
{
  flake.modules.darwin.base = {
    nix = {
      settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      gc = {
        automatic = true;
        interval = {
          Weekday = 0;
          Hour = 3;
          Minute = 0;
        };
        options = "--delete-older-than 14d";
      };

      optimise.automatic = true;
    };

    nixpkgs.config.allowUnfree = true;

    security.pam.services.sudo_local.touchIdAuth = true;

    system = {
      primaryUser = config.meta.username;
      stateVersion = 6;
    };
  };
}
