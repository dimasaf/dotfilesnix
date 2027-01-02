_:
let
  notesProxy = ''
    bind 127.0.0.1
    log
    reverse_proxy 127.0.0.1:8080
  '';
in
{
  flake.modules.nixos.caddy = {
    services.caddy = {
      enable = true;

      # TLS terminates at Cloudflare Edge; keep Caddy strictly local on 127.0.0.1.
      globalConfig = ''
        auto_https off
      '';

      virtualHosts = {
        "http://notes.local".extraConfig = notesProxy;
        "http://notes.amantra.works".extraConfig = notesProxy;

        # Main site on root domain; future /project* subpaths go above the default handle block.
        "http://amantra.works".extraConfig = ''
          bind 127.0.0.1
          log

          handle {
            reverse_proxy 127.0.0.1:3000
          }
        '';

        # Dumpis needs a dedicated origin, trusted X-Real-IP overwrite, and no API access logging.
        "http://dumpis.amantra.works" = {
          logFormat = null;
          extraConfig = ''
            bind 127.0.0.1
            reverse_proxy 127.0.0.1:3010 {
              header_up X-Real-IP {http.request.header.CF-Connecting-IP}
            }
          '';
        };

        # Private monitoring dashboards; nixos-fw restricts 3001/8090 to tailscale0 only.
        "http://:3001".extraConfig = ''
          reverse_proxy 127.0.0.1:13001
        '';
        "http://:8090".extraConfig = ''
          reverse_proxy 127.0.0.1:18090
        '';
      };
    };
  };
}
