{ inputs, config, ... }:
{
  flake.modules.darwin.homebrew = {
    imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

    nix-homebrew = {
      enable = true;
      enableRosetta = true;
      user = config.meta.username;
      autoMigrate = true;
    };

    homebrew = {
      enable = true;
      onActivation = {
        autoUpdate = false;
        upgrade = false;
        cleanup = "none";
      };
      taps = [
        "can1357/tap"
      ];
      brews = [
        "can1357/tap/omp"
      ];
      casks = [
        "antigravity-cli"
      ];
      masApps = { };
    };
  };
}
