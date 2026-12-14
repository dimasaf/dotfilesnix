_:
{
  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home = {
        stateVersion = "25.05";
        packages = with pkgs; [
          bat
          eza
          fd
          jq
          ripgrep
        ];
      };

      programs.home-manager.enable = true;
      xdg.enable = true;
    };
}
