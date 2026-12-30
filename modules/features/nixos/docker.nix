_: {
  flake.modules.nixos.docker =
    { pkgs, ... }:
    {
      virtualisation.docker = {
        enable = true;

        daemon.settings = {
          log-driver = "json-file";
          log-opts = {
            max-size = "10m";
            max-file = "3";
          };
        };

        # Override NixOS's default ["--all"] so tagged rollback images and volumes stay intact.
        autoPrune = {
          enable = true;
          dates = "weekly";
          flags = [ "--filter=until=168h" ];
        };
      };

      environment.systemPackages = [ pkgs.docker-compose ];
    };
}
