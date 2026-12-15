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
    modules =
      (with config.flake.modules.homeManager; [
        base
        btop
        fastfetch
        dev
        git
        zsh
        starship
        ghostty
        tmux
        yazi
        nixvim
      ])
      ++ [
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
