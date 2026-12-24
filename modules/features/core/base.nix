_: {
  flake.modules.homeManager.base =
    {
      config,
      dotfilesTarget,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin;
      flakeRef = ''"$HOME/dotfiles#"${lib.escapeShellArg dotfilesTarget}'';
      nhSubcmd = if isDarwin then "darwin" else "os";

      rebuild = pkgs.writeShellScriptBin "rebuild" ''
        exec nh ${nhSubcmd} build ${flakeRef} "$@"
      '';

      switch = pkgs.writeShellScriptBin "switch" ''
        exec nh ${nhSubcmd} switch ${flakeRef} "$@"
      '';

      cleanup = pkgs.writeShellScriptBin "cleanup" ''
        if [[ $# -eq 0 ]]; then
          set -- --keep 5
        elif [[ $1 != -* ]]; then
          set -- --keep-since "$@"
        fi
        exec nh clean all "$@"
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

      programs = {
        home-manager.enable = true;
        nh = {
          enable = true;
          flake = "${config.home.homeDirectory}/dotfiles";
        };
      };

      xdg.enable = true;
    };
}
