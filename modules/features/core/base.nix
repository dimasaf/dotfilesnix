_: {
  flake.modules.homeManager.base =
    {
      dotfilesTarget,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin;
      flakeRef = ''"$HOME/dotfiles#"${lib.escapeShellArg dotfilesTarget}'';

      rebuild = pkgs.writeShellScriptBin "rebuild" ''
        exec ${if isDarwin then "darwin-rebuild" else "home-manager"} build --flake ${flakeRef} "$@"
      '';

      switch = pkgs.writeShellScriptBin "switch" ''
        exec ${if isDarwin then "sudo darwin-rebuild" else "home-manager"} switch --flake ${flakeRef} "$@"
      '';

      cleanup = pkgs.writeShellScriptBin "cleanup" ''
        if [[ $# -gt 0 && $1 != -* ]]; then
          set -- --delete-older-than "$@"
        fi
        exec nix-collect-garbage "$@"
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
