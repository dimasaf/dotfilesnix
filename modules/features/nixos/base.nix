_: {
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      nix = {
        channel.enable = false;

        settings = {
          auto-optimise-store = true;
          experimental-features = [
            "nix-command"
            "flakes"
          ];
        };

        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 14d";
        };
      };

      nixpkgs.config.allowUnfree = true;

      services.journald.settings.Journal = {
        SystemMaxUse = "256M";
        MaxRetentionSec = "1month";
      };

      programs = {
        zsh.enable = true;

        nix-ld = {
          enable = true;
          libraries = with pkgs; [
            glib
            libsecret
          ];
        };

        gnupg.agent = {
          enable = true;
          enableSSHSupport = true;
        };
      };

      environment.systemPackages = with pkgs; [
        curl
        git
        nix-output-monitor
        nvd
        vim
        wget
      ];
    };
}
