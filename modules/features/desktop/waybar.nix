{ config, ... }:
let
  c = config.theme.colors;
  s = config.theme.style.bar;
  f = config.theme.fonts;
in
{
  flake.modules.homeManager.waybar =
    {
      lib,
      pkgs,
      osConfig ? { },
      ...
    }:
    let
      gamingEnabled = osConfig.programs.gamemode.enable or false;
      powerMenu = pkgs.writeShellScript "waybar-power-menu" ''
        choice=$(printf "󰍃  Logout\n󰜉  Reboot\n󰐥  Poweroff\n" | fuzzel --dmenu --prompt "󰐥 Power ❯ " --width 24 --lines 3)
        case "$choice" in
          *Logout) hyprctl dispatch 'hl.dsp.exit()' ;;
          *Reboot) systemctl reboot ;;
          *Poweroff) systemctl poweroff ;;
        esac
      '';
    in
    {
      programs.waybar = {
        enable = true;
        systemd.enable = true;

        settings.mainBar = {
          layer = "top";
          position = "top";
          height = 28;
          margin-top = 10;
          margin-left = 14;
          margin-right = 14;
          spacing = 8;

          modules-left = [
            "hyprland/workspaces"
          ]
          ++ lib.optional gamingEnabled "hyprland/submap"
          ++ [
            "hyprland/window"
          ];
          modules-center = [ "clock" ];
          modules-right = [
            "cpu"
            "memory"
            "network"
            "wireplumber"
            "tray"
            "custom/power"
          ];

          "hyprland/workspaces" = {
            format = "{id}";
            on-click = "activate";
            persistent-workspaces."*" = [
              1
              2
              3
            ];
          };

          "hyprland/window" = {
            format = "󰣆  {class}";
            max-length = 32;
            separate-outputs = true;
          };

          clock = {
            format = "{:%a %d %b  %H:%M}";
          };

          cpu = {
            format = "󰻠 {usage}%";
          };

          memory = {
            format = "󰍛 {percentage}%";
          };

          network = {
            format-wifi = "󰖩 {essid}";
            format-ethernet = "󰈀 {ipaddr}";
            format-disconnected = "󰖪 off";
            on-click = "ghostty -e nmtui";
            on-click-right = "nm-connection-editor";
          };

          wireplumber = {
            format = "󰕾 {volume}%";
            format-muted = "󰖁 muted";
            on-click = "pavucontrol";
          };

          tray = {
            spacing = 6;
          };

          "custom/power" = {
            format = "󰐥";
            tooltip-format = "Power menu";
            on-click = "${powerMenu}";
          };
        }
        // lib.optionalAttrs gamingEnabled {
          "hyprland/submap" = {
            format = "󰊗 {}";
            tooltip = false;
          };
        };

        style = ''
          * {
            font-family: "${f.mono}", monospace;
            font-size: 11px;
            font-weight: 500;
            border: none;
            border-radius: 0;
            min-height: 0;
          }

          window#waybar {
            background-color: ${s.background};
            border: 1px solid ${s.border};
            border-radius: ${toString s.radius}px;
            color: ${c.text};
          }

          .modules-left {
            margin-left: 6px;
          }

          .modules-right {
            margin-right: 6px;
          }

          #workspaces {
            margin: 3px 0;
          }

          #workspaces button {
            padding: 0 8px;
            margin: 0 2px;
            border-radius: 6px;
            color: ${c.subtext0};
            background: transparent;
          }

          #workspaces button.active {
            color: ${c.crust};
            background-color: ${c.green};
            font-weight: 700;
          }

          #workspaces button:hover {
            background-color: ${c.surface0};
            color: ${c.text};
          }

          #window {
            padding: 0 10px;
            color: ${c.aqua};
          }

          ${lib.optionalString gamingEnabled ''
            #submap {
              padding: 0 8px;
              margin: 3px 0;
              border-radius: 6px;
              background-color: ${c.yellow};
              color: ${c.crust};
              font-weight: 700;
            }
          ''}

          #clock {
            padding: 0 10px;
            color: ${c.text};
            font-weight: 600;
          }

          #cpu,
          #memory,
          #network,
          #wireplumber,
          #tray {
            padding: 0 8px;
            color: ${c.text};
          }

          #custom-power {
            padding: 0 10px 0 8px;
            color: ${c.red};
            font-size: 13px;
          }

          #custom-power:hover {
            background-color: ${c.surface0};
            border-radius: 6px;
          }

          #wireplumber.muted,
          #network.disconnected {
            color: ${c.overlay1};
          }
        '';
      };
    };
}
