{ lib, ... }:
{
  options.theme = {
    variant = lib.mkOption {
      type = lib.types.str;
      default = "fall";
      description = "Evergarden seasonal variant.";
    };

    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        crust = "#171c1f";
        mantle = "#1c2225";
        base = "#232a2e";
        surface0 = "#2d353b";
        surface1 = "#374145";
        surface2 = "#475258";
        overlay0 = "#56635f";
        overlay1 = "#6e7a74";
        subtext0 = "#9da9a0";
        text = "#f8f9e8";
        red = "#f57f82";
        orange = "#f7a182";
        yellow = "#f5d098";
        green = "#b2ca8f";
        aqua = "#93c9a1";
        skye = "#97c9c3";
        blue = "#9bb5cf";
        purple = "#d2a8e6";
        pink = "#f3a8c8";
      };
      description = "Shared Evergarden palette tokens.";
    };
  };
}
