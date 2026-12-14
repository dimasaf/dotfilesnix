_: {
  flake.modules.homeManager.base =
    { pkgs, ... }:
    let
      isDarwin = pkgs.stdenv.isDarwin;

      rebuild = pkgs.writeShellScriptBin "rebuild" (
        if isDarwin then
          ''
            set -euo pipefail
            host="$(scutil --get LocalHostName)"
            exec darwin-rebuild build --flake "$HOME/dotfiles#$host" "$@"
          ''
        else
          ''
            set -euo pipefail
            host="$(whoami)@$(hostname -s)"
            exec home-manager build --flake "$HOME/dotfiles#$host" "$@"
          ''
      );

      switch = pkgs.writeShellScriptBin "switch" (
        if isDarwin then
          ''
            set -euo pipefail
            host="$(scutil --get LocalHostName)"
            exec sudo darwin-rebuild switch --flake "$HOME/dotfiles#$host" "$@"
          ''
        else
          ''
            set -euo pipefail
            host="$(whoami)@$(hostname -s)"
            exec home-manager switch --flake "$HOME/dotfiles#$host" "$@"
          ''
      );
    in
    {
      home = {
        stateVersion = "25.05";
        packages =
          (with pkgs; [
            bat
            eza
            fd
            jq
            ripgrep
          ])
          ++ [
            rebuild
            switch
          ];
      };

      programs.home-manager.enable = true;
      xdg.enable = true;
    };
}
