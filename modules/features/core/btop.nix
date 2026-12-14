_: {
  flake.modules.homeManager.btop = {
    programs.btop = {
      enable = true;
      settings = {
        theme_background = false;
        truecolor = true;
        vim_keys = true;
        rounded_corners = true;
        update_ms = 1000;
      };
    };
  };
}
