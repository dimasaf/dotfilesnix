_: {
  theme.presets.obsidian = {
    colors = {
      crust = "#0e1215";
      mantle = "#111619";
      base = "#14191d";
      surface0 = "#1c2328";
      surface1 = "#252e35";
      surface2 = "#313c44";
      overlay0 = "#4a565e";
      overlay1 = "#66747d";
      subtext0 = "#97a3ab";
      text = "#e6ecec";
      red = "#e87c82";
      orange = "#e89e7c";
      yellow = "#e8c88c";
      green = "#8cc9a0";
      aqua = "#80c4b7";
      skye = "#89b8c8";
      blue = "#88a8d0";
      purple = "#c4a3e0";
      pink = "#e39ec0";
    };

    style = {
      terminal = {
        opacity = 0.8;
        paddingX = 16;
        paddingY = 14;
        cursor = "text";
      };

      window = {
        gapsIn = 8;
        gapsOut = 14;
        borderSize = 1;
        activeBorder = "rgba(0c1013e6)";
        inactiveBorder = "rgba(00000000)";
        rounding = 14;
        roundingPower = 2.5;
      };

      blur = {
        enabled = true;
        size = 12;
        passes = 4;
        ignoreOpacity = true;
        newOptimizations = true;
        vibrancy = 0.25;
        noise = 0.02;
      };

      shadow = {
        enabled = true;
        range = 38;
        renderPower = 4;
        color = "rgba(000000b3)";
        colorInactive = "rgba(00000073)";
        offset = [
          0
          3
        ];
      };

      bar = {
        background = "rgba(20, 25, 29, 0.7)";
        border = "rgba(12, 16, 19, 1)";
        radius = 100;
        blur = true;
      };

      editor = {
        string = "orange";
      };
    };
  };
}
