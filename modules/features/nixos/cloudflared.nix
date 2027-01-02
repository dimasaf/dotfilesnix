_: {
  flake.modules.nixos.cloudflared =
    { pkgs, ... }:
    {
      systemd.services.cloudflared-homenix = {
        description = "Cloudflare Tunnel for homenix";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];

        serviceConfig = {
          DynamicUser = true;
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          EnvironmentFile = "/var/lib/cloudflared/env";
          ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run";
          Restart = "on-failure";
          RestartSec = "5s";
        };
      };
    };
}
