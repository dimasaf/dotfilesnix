{ inputs, config, ... }:
let
  inherit (config.meta) username;
  dotfilesTarget = "${username}@linux";
in
{
  flake.homeConfigurations.${dotfilesTarget} = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    modules = [
      config.flake.modules.homeManager.workstation
      {
        _module.args = { inherit dotfilesTarget; };
        home = {
          inherit username;
          homeDirectory = "/home/${username}";
        };
      }
    ];
  };
}
