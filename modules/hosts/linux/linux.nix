{ inputs, config, ... }:
let
  inherit (config.meta) username;
in
{
  flake.homeConfigurations."${username}@linux" = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    modules = [
      config.flake.modules.homeManager.base
      {
        home = {
          inherit username;
          homeDirectory = "/home/${username}";
        };
      }
    ];
  };
}
