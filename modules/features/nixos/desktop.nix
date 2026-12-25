{ config, ... }:
let
  c = config.theme.colors;
  stripHash = builtins.replaceStrings [ "#" ] [ "" ];
in
{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      hardware.graphics.enable = true;

      console.colors = map stripHash [
        c.crust
        c.red
        c.green
        c.yellow
        c.blue
        c.purple
        c.aqua
        c.text
        c.surface2
        c.red
        c.green
        c.yellow
        c.blue
        c.pink
        c.skye
        c.text
      ];

      programs = {
        hyprland = {
          enable = true;
          xwayland.enable = true;
        };
        nm-applet.enable = true;
      };

      services = {
        displayManager.ly = {
          enable = true;
          settings = {
            tty = 2;
            clear_password = true;
            clock = "%a %d %b  %H:%M";
            bg = "0x00000000";
            fg = "0x00FFFFFF";
            border_fg = "0x0000FF00";
            error_fg = "0x00FF0000";
          };
        };

        pulseaudio.enable = false;
        pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
          wireplumber.enable = true;
        };
      };

      security = {
        polkit.enable = true;
        rtkit.enable = true;
      };

      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      };

      environment.sessionVariables.NIXOS_OZONE_WL = "1";
    };
}
