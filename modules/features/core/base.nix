_: {
  flake.modules.homeManager.base =
    { pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin;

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

      cleanup = pkgs.writeShellScriptBin "cleanup" ''
        set -euo pipefail
        if [ "$#" -eq 0 ]; then
          gc_args=(-d)
        elif [[ "$1" == -* ]]; then
          gc_args=("$@")
        else
          gc_args=(--delete-older-than "$1")
        fi

        rm -f "$HOME/dotfiles/result"
        nix-collect-garbage "''${gc_args[@]}"
        ${if isDarwin then ''sudo nix-collect-garbage "''${gc_args[@]}"'' else ""}
        nix store optimise
      '';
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
            cleanup
          ];
      };

      programs.home-manager.enable = true;
      xdg.enable = true;
    };
}
