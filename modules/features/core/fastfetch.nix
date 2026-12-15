_: {
  flake.modules.homeManager.fastfetch = {
    programs.fastfetch = {
      enable = true;
      settings = {
        display.separator = "  ";
        modules = [
          "title"
          "separator"
          "os"
          "host"
          "kernel"
          "uptime"
          "packages"
          "shell"
          "terminal"
          "cpu"
          "break"
          "colors"
        ];
      };
    };
  };
}
