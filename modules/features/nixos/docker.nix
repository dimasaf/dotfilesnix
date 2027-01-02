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

      # Keep at least 3 newest tagged images per ghcr.io/dimasaf/* repo; prune #4+ older than 3 days.
      systemd.services.docker-image-retention = {
        description = "Prune old app Docker images while keeping the 3 newest tags per repo";
        after = [ "docker.service" ];
        requires = [ "docker.service" ];
        serviceConfig.Type = "oneshot";
        path = with pkgs; [
          coreutils
          docker
          gnugrep
        ];
        script = ''
          set -eu
          cutoff=$(( $(date +%s) - 3 * 86400 ))

          repos=$(docker images --format '{{.Repository}}' | grep '^ghcr\.io/dimasaf/' | sort -u || true)
          for repo in $repos; do
            refs=$(docker images "$repo" --format '{{.Repository}}:{{.Tag}}' | grep -v ':<none>$' | tail -n +4 || true)
            for ref in $refs; do
              created=$(docker image inspect --format '{{.Created}}' "$ref" 2>/dev/null || continue)
              created_epoch=$(date -d "$created" +%s 2>/dev/null || continue)
              if [ "$created_epoch" -lt "$cutoff" ]; then
                docker rmi "$ref" || true
              fi
            done
          done
        '';
      };

      systemd.timers.docker-image-retention = {
        description = "Daily Docker image retention cleanup";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "15m";
        };
      };

      environment.systemPackages = with pkgs; [
        docker-compose
        lazydocker
      ];
    };
}
