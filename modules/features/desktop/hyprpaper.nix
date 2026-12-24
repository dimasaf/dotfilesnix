_: {
  flake.modules.homeManager.hyprpaper =
    { config, ... }:
    {
      services.hyprpaper = {
        enable = true;
        settings = {
          splash = false;
          wallpaper = [
            {
              monitor = "";
              path = "${config.home.homeDirectory}/Pictures/wallpapers/eclipse.jpg";
              fit_mode = "cover";
            }
          ];
        };
      };
    };
}
