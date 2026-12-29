{ config, lib, ... }:
let
  inherit (lib) mkOption types;

  presetType = types.submodule {
    options = {
      colors = mkOption {
        type = types.attrsOf types.str;
        description = "Palette color tokens.";
      };

      style = {
        terminal = {
          opacity = mkOption {
            type = types.float;
            default = 0.95;
          };
          paddingX = mkOption {
            type = types.int;
            default = 10;
          };
          paddingY = mkOption {
            type = types.int;
            default = 8;
          };
          cursor = mkOption {
            type = types.str;
            default = "green";
            description = "Color token name in colors used for the terminal cursor.";
          };
        };

        window = {
          gapsIn = mkOption {
            type = types.int;
            default = 6;
          };
          gapsOut = mkOption {
            type = types.int;
            default = 12;
          };
          borderSize = mkOption {
            type = types.int;
            default = 2;
          };
          activeBorder = mkOption {
            type = types.nullOr types.str;
            default = null;
          };
          inactiveBorder = mkOption {
            type = types.nullOr types.str;
            default = null;
          };
          rounding = mkOption {
            type = types.int;
            default = 8;
          };
          roundingPower = mkOption {
            type = types.float;
            default = 2.0;
          };
        };

        blur = {
          enabled = mkOption {
            type = types.bool;
            default = true;
          };
          size = mkOption {
            type = types.int;
            default = 5;
          };
          passes = mkOption {
            type = types.int;
            default = 2;
          };
          ignoreOpacity = mkOption {
            type = types.bool;
            default = false;
          };
          newOptimizations = mkOption {
            type = types.bool;
            default = true;
          };
          vibrancy = mkOption {
            type = types.float;
            default = 0.0;
          };
          noise = mkOption {
            type = types.float;
            default = 0.0;
          };
        };

        shadow = {
          enabled = mkOption {
            type = types.bool;
            default = true;
          };
          range = mkOption {
            type = types.int;
            default = 4;
          };
          renderPower = mkOption {
            type = types.int;
            default = 3;
          };
          color = mkOption {
            type = types.str;
            default = "rgba(1a1a1aee)";
          };
          colorInactive = mkOption {
            type = types.str;
            default = "rgba(1a1a1aee)";
          };
          offset = mkOption {
            type = types.listOf types.int;
            default = [
              0
              0
            ];
          };
        };

        bar = {
          background = mkOption {
            type = types.str;
            default = "rgba(35, 42, 46, 0.72)";
          };
          border = mkOption {
            type = types.str;
            default = "rgba(71, 82, 88, 0.45)";
          };
          radius = mkOption {
            type = types.int;
            default = 8;
          };
          blur = mkOption {
            type = types.bool;
            default = false;
          };
        };

        editor = {
          accent = mkOption {
            type = types.str;
            default = "green";
            description = "Color token name in colors used for editor accents.";
          };
          string = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional color token name in colors used for string literals.";
          };
        };
      };
    };
  };

  activePreset = config.theme.presets.${config.theme.active};
in
{
  options.theme = {
    active = mkOption {
      type = types.str;
      default = "obsidian";
      description = "Active theme preset name from theme.presets.";
    };

    presets = mkOption {
      type = types.attrsOf presetType;
      default = { };
      description = "Registered theme presets (each defined under modules/flake/themes/).";
    };

    colors = mkOption {
      type = types.attrsOf types.str;
      default = activePreset.colors;
      description = "Active palette tokens resolved from theme.active.";
    };

    style = mkOption {
      type = types.attrs;
      default = activePreset.style;
      description = "Active visual style tokens resolved from theme.active.";
    };

    fonts = mkOption {
      type = types.attrsOf types.str;
      default = {
        mono = "JetBrainsMono Nerd Font";
      };
      description = "Shared font family tokens.";
    };
  };
}
