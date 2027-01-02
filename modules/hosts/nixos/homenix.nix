{ inputs, config, ... }:
let
  username = "dom";
  dotfilesTarget = "homenix";
in
{
  flake.nixosConfigurations.${dotfilesTarget} = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      ./_homenix-hardware.nix
      inputs.home-manager.nixosModules.home-manager
      config.flake.modules.nixos.base
      config.flake.modules.nixos.server
      config.flake.modules.nixos.docker
      config.flake.modules.nixos.backup
      config.flake.modules.nixos.caddy
      config.flake.modules.nixos.cloudflared
      config.flake.modules.nixos.desktop
      (
        { pkgs, ... }:
        {
          nixpkgs.hostPlatform = "x86_64-linux";

          boot = {
            loader = {
              systemd-boot = {
                enable = true;
                configurationLimit = 10;
              };
              efi.canTouchEfiVariables = true;
              timeout = 5;
            };

            kernelParams = [
              "systemd.mask=dev-tpmrm0.device"
              "nowatchdog"
              "modprobe.blacklist=sp5100_tco"
            ];
          };

          networking = {
            hostName = dotfilesTarget;
            networkmanager.enable = true;
          };

          time.timeZone = "Asia/Jakarta";

          services = {
            fwupd.enable = true;
            xserver = {
              videoDrivers = [ "amdgpu" ];
              xkb = {
                layout = "us";
                options = "ctrl:nocaps";
              };
            };
          };

          console.useXkbConfig = true;

          hardware.graphics.extraPackages = with pkgs; [
            libva
            libva-utils
          ];

          powerManagement.enable = true;

          i18n.defaultLocale = "en_US.UTF-8";

          users.users.${username} = {
            isNormalUser = true;
            shell = pkgs.zsh;
            extraGroups = [
              "wheel"
              "networkmanager"
            ];
            openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG5si0+lOh8Fu5dISLstxfmEF8CMjORe6D//JWI2r/j8 mac-air"
            ];
          };

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            users.${username} = {
              _module.args = {
                inherit dotfilesTarget;
              };
              imports = [ config.flake.modules.homeManager.desktop ];
            };
          };

          specialisation.gaming.configuration = {
            system.nixos.tags = [ "gaming" ];

            imports = [ config.flake.modules.nixos.gaming ];

            users.users.${username}.extraGroups = [ "gamemode" ];
          };

          system.stateVersion = "26.05";
        }
      )
    ];
  };
}
