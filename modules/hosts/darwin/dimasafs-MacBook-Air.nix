{ inputs, config, ... }:
let
  inherit (config.meta) username;
  dotfilesTarget = "dimasafs-MacBook-Air";
in
{
  flake.darwinConfigurations.${dotfilesTarget} = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      inputs.home-manager.darwinModules.home-manager
      config.flake.modules.darwin.base
      config.flake.modules.darwin.defaults
      config.flake.modules.darwin.homebrew
      config.flake.modules.darwin.aerospace
      config.flake.modules.darwin.jankyborders
      config.flake.modules.darwin.sketchybar
      config.flake.modules.darwin.ghostty
      {
        nixpkgs.hostPlatform = "aarch64-darwin";

        users.users.${username} = {
          name = username;
          home = "/Users/${username}";
        };

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
          users.${username}.imports = with config.flake.modules.homeManager; [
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
            { _module.args = { inherit dotfilesTarget; }; }
          ];
        };
      }
    ];
  };
}
