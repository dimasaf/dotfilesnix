_: {
  flake.modules.nixos.gaming =
    { pkgs, ... }:
    {
      hardware.graphics.enable32Bit = true;

      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
        };

        gamemode.enable = true;
      };

      environment.systemPackages = with pkgs; [
        mangohud
        vulkan-tools
      ];
    };
}
