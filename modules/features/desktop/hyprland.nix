{ config, ... }:
let
  c = config.theme.colors;
  s = config.theme.style;
  f = config.theme.fonts;
in
{
  flake.modules.homeManager.hyprland =
    {
      lib,
      pkgs,
      osConfig ? { },
      ...
    }:
    let
      gamingEnabled = osConfig.programs.gamemode.enable or false;
      stripHash = lib.removePrefix "#";
      luaBool = b: if b then "true" else "false";
      activeBorder =
        if s.window.activeBorder != null then s.window.activeBorder else "rgb(${stripHash c.green})";
      inactiveBorder =
        if s.window.inactiveBorder != null then s.window.inactiveBorder else "rgb(${stripHash c.surface1})";
      keybindsHelp = pkgs.writeShellScript "hypr-keybinds-help" ''
        cat <<'EOF' | fuzzel --dmenu --prompt "󰌌 Shortcuts ❯ " --width 58 --lines 18
        Alt + Enter           Open Ghostty terminal
        Alt + B               Open Firefox
        Alt + Space           App launcher (Fuzzel)
        Super + Space         App launcher (Fuzzel)
        Alt + Q               Close active window
        Alt + F               Toggle fullscreen
        Alt + Shift + Space   Toggle floating window
        Alt + /               Toggle split direction
        Alt + ,               Toggle tabbed group
        Alt + Shift + ,       Next window in group
        Alt + H / J / K / L   Focus left / down / up / right
        Alt + Shift + H/J/K/L Move window left / down / up / right
        Alt + Ctrl + H/J/K/L  Resize window (width / height)
        Alt + - / =           Shrink / grow window width
        Alt + 1..9            Switch to workspace 1..9
        Alt + Shift + 1..9    Move window to workspace 1..9
        Alt + Tab             Previous workspace
        Alt + Shift + Tab     Move workspace to next monitor
        Super + Shift + S     Screenshot area to clipboard
        Print                 Screenshot full screen to clipboard
        ${lib.optionalString gamingEnabled "Super + Shift + G     Toggle gaming mode (disable Alt binds)\n"}Alt + Shift + E       Exit Hyprland (logout)
        Alt + Shift + /       Show this shortcut list
        EOF
      '';
    in
    {
      home = {
        packages = with pkgs; [
          brightnessctl
          grim
          papirus-icon-theme
          pavucontrol
          slurp
          wl-clipboard
        ];

        pointerCursor = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
          size = 20;
          gtk.enable = true;
          x11.enable = true;
        };
      };

      services.hyprpolkitagent.enable = true;

      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        systemd.enable = true;

        extraConfig = ''
          hl.monitor({
            output = "",
            mode = "${if gamingEnabled then "highrr" else "preferred"}",
            position = "auto",
            scale = 1,
          })

          hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
          hl.env("XCURSOR_SIZE", "24")
          hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
          hl.env("HYPRCURSOR_SIZE", "24")

          hl.config({
            general = {
              gaps_in = ${toString s.window.gapsIn},
              gaps_out = ${toString s.window.gapsOut},
              border_size = ${toString s.window.borderSize},
              col = {
                active_border = "${activeBorder}",
                inactive_border = "${inactiveBorder}",
              },
              layout = "dwindle",
            },

            decoration = {
              rounding = ${toString s.window.rounding},
              rounding_power = ${toString s.window.roundingPower},
              shadow = {
                enabled = ${luaBool s.shadow.enabled},
                range = ${toString s.shadow.range},
                render_power = ${toString s.shadow.renderPower},
                color = "${s.shadow.color}",
                color_inactive = "${s.shadow.colorInactive}",
                offset = { ${toString (builtins.elemAt s.shadow.offset 0)}, ${toString (builtins.elemAt s.shadow.offset 1)} },
              },
              blur = {
                enabled = ${luaBool s.blur.enabled},
                size = ${toString s.blur.size},
                passes = ${toString s.blur.passes},
                ignore_opacity = ${luaBool s.blur.ignoreOpacity},
                new_optimizations = ${luaBool s.blur.newOptimizations},
                vibrancy = ${toString s.blur.vibrancy},
                noise = ${toString s.blur.noise},
              },
            },

            group = {
              col = {
                border_active = "rgb(${stripHash c.green})",
                border_inactive = "rgb(${stripHash c.surface1})",
              },
              groupbar = {
                font_family = "${f.mono}",
                font_size = 11,
                col = {
                  active = "rgb(${stripHash c.green})",
                  inactive = "rgb(${stripHash c.surface0})",
                },
                text_color = "rgb(${stripHash c.crust})",
              },
            },

            animations = {
              enabled = true,
            },

            dwindle = {
              preserve_split = true,
            },

            input = {
              kb_layout = "us",
              kb_options = "ctrl:nocaps",
              follow_mouse = 1,
            },

            misc = {
              disable_hyprland_logo = true,
              disable_splash_rendering = true,
              force_default_wallpaper = 0,
              background_color = "rgb(${stripHash c.base})",
              ${lib.optionalString gamingEnabled "vrr = 2,"}
            },
            ${lib.optionalString gamingEnabled ''
              render = {
                direct_scanout = 1,
              },
            ''}
          })

          hl.curve("snappy", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
          hl.curve("fastOut", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1.0 } } })

          hl.animation({ leaf = "global", enabled = true, speed = 2.5, bezier = "snappy" })
          hl.animation({ leaf = "windows", enabled = true, speed = 2.5, bezier = "snappy", style = "popin 90%" })
          hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.0, bezier = "fastOut", style = "popin 90%" })
          hl.animation({ leaf = "border", enabled = true, speed = 3.0, bezier = "fastOut" })
          hl.animation({ leaf = "fade", enabled = true, speed = 2.0, bezier = "fastOut" })
          hl.animation({ leaf = "workspaces", enabled = true, speed = 2.0, bezier = "snappy", style = "fade" })

          hl.window_rule({
            name = "firefox-workspace",
            match = { class = "^(firefox)$" },
            workspace = "1",
          })

          hl.window_rule({
            name = "ghostty-workspace",
            match = { class = "^(com\\.mitchellh\\.ghostty)$" },
            workspace = "2",
          })

          ${lib.optionalString s.bar.blur ''
            hl.layer_rule({
              name = "waybar-blur",
              match = { namespace = "^(waybar)$" },
              blur = true,
              ignore_alpha = 0.2,
            })
          ''}

          local mod = "ALT"

          hl.bind(mod .. " + Return", hl.dsp.exec_cmd("ghostty"))
          hl.bind(mod .. " + B", hl.dsp.exec_cmd("firefox"))
          hl.bind(mod .. " + Space", hl.dsp.exec_cmd("fuzzel"))
          hl.bind("SUPER + Space", hl.dsp.exec_cmd("fuzzel"))
          hl.bind(mod .. " + SHIFT + slash", hl.dsp.exec_cmd("${keybindsHelp}"))

          hl.bind(mod .. " + Q", hl.dsp.window.close())
          hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())
          hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
          hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
          hl.bind(mod .. " + slash", hl.dsp.layout("togglesplit"))
          hl.bind(mod .. " + comma", hl.dsp.group.toggle())
          hl.bind(mod .. " + SHIFT + comma", hl.dsp.group.next())

          hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
          hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))
          hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
          hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))
          hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }))
          hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
          hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
          hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))

          hl.bind(mod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
          hl.bind(mod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))
          hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
          hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))

          hl.bind(mod .. " + CTRL + H", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true })
          hl.bind(mod .. " + CTRL + L", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { repeating = true })
          hl.bind(mod .. " + CTRL + K", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true })
          hl.bind(mod .. " + CTRL + J", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { repeating = true })
          hl.bind(mod .. " + minus", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
          hl.bind(mod .. " + equal", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })

          hl.bind(mod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))
          hl.bind(mod .. " + SHIFT + Tab", hl.dsp.workspace.move({ monitor = "+1" }))

          for i = 1, 9 do
            hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
            hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
          end

          hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
          hl.bind("Print", hl.dsp.exec_cmd("grim - | wl-copy"))

          hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
          hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
          hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })

          hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
          hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

          ${lib.optionalString gamingEnabled ''
            -- Gaming submap disables Alt window-manager binds so in-game Alt shortcuts pass through.
            hl.bind("SUPER + SHIFT + G", hl.dsp.submap("gaming"))
            hl.define_submap("gaming", function()
              hl.bind("SUPER + SHIFT + G", hl.dsp.submap("reset"))
              hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
              hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
              hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
            end)
          ''}
        '';
      };
    };
}
