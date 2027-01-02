_: {
  flake.modules.nixos.backup =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.restic ];

      services.restic.backups.notes = {
        initialize = true;
        repositoryFile = "/var/lib/restic-notes/repository";
        passwordFile = "/var/lib/restic-notes/password";
        environmentFile = "/var/lib/restic-notes/env";

        paths = [
          "/var/backups/notes-dump/notes.sql"
          "/srv/notes"
        ];

        exclude = [
          "/srv/notes/.git"
          "/srv/notes/bind-data"
        ];

        backupPrepareCommand = ''
          set -eu
          ${pkgs.coreutils}/bin/install -d -m 0700 /var/backups/notes-dump
          ${pkgs.docker}/bin/docker exec notes-db pg_dump -U postgres -d notes > /var/backups/notes-dump/notes.sql.tmp
          ${pkgs.coreutils}/bin/mv /var/backups/notes-dump/notes.sql.tmp /var/backups/notes-dump/notes.sql
          ${pkgs.coreutils}/bin/chmod 0600 /var/backups/notes-dump/notes.sql
        '';

        backupCleanupCommand = ''
          ${pkgs.coreutils}/bin/rm -rf /var/backups/notes-dump
          if [ "''${SERVICE_RESULT:-}" = "success" ] && [ -r /var/lib/restic-notes/push-url ]; then
            ${pkgs.curl}/bin/curl -fsS --max-time 10 "$(${pkgs.coreutils}/bin/cat /var/lib/restic-notes/push-url)" >/dev/null || true
          fi
        '';

        pruneOpts = [
          "--keep-daily 7"
          "--keep-weekly 4"
          "--keep-monthly 6"
        ];

        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "15m";
        };
      };

      services.restic.backups.dumpis = {
        initialize = true;
        repositoryFile = "/var/lib/restic-notes/repository";
        passwordFile = "/var/lib/restic-notes/password";
        environmentFile = "/var/lib/restic-notes/env";

        paths = [
          "/var/backups/dumpis-dump/dumpis.dump"
          "/srv/dumpis"
        ];

        extraBackupArgs = [ "--tag=dumpis" ];

        backupPrepareCommand = ''
          set -eu
          ${pkgs.coreutils}/bin/install -d -m 0700 /var/backups/dumpis-dump
          ${pkgs.docker}/bin/docker exec dumpis-db pg_dump -Fc -U dumpis_owner -d dumpis > /var/backups/dumpis-dump/dumpis.dump.tmp
          ${pkgs.coreutils}/bin/mv /var/backups/dumpis-dump/dumpis.dump.tmp /var/backups/dumpis-dump/dumpis.dump
          ${pkgs.coreutils}/bin/chmod 0600 /var/backups/dumpis-dump/dumpis.dump
        '';

        backupCleanupCommand = ''
          ${pkgs.coreutils}/bin/rm -rf /var/backups/dumpis-dump
          if [ "''${SERVICE_RESULT:-}" = "success" ] && [ -r /var/lib/restic-notes/dumpis-push-url ]; then
            ${pkgs.curl}/bin/curl -fsS --max-time 10 "$(${pkgs.coreutils}/bin/cat /var/lib/restic-notes/dumpis-push-url)" >/dev/null || true
          fi
        '';

        pruneOpts = [
          "--tag=dumpis"
          "--keep-daily 7"
        ];

        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "15m";
        };
      };
    };
}
