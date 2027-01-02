_: {
  flake.modules.nixos.server = {
    services = {
      openssh = {
        enable = true;
        openFirewall = false;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
        };
      };

      tailscale = {
        enable = true;
        openFirewall = true;
      };
      fstrim.enable = true;
    };

    networking.firewall = {
      enable = true;
      interfaces.tailscale0.allowedTCPPorts = [
        22
        3001
        8090
      ];
    };

    systemd.targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };

    zramSwap = {
      enable = true;
      memoryPercent = 30;
      algorithm = "zstd";
    };
  };
}
