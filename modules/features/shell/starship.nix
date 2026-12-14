{ config, ... }:
let
  c = config.theme.colors;
in
{
  flake.modules.homeManager.starship = {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = true;
        palette = "evergarden";

        format = "$directory$git_branch$git_status$nix_shell$cmd_duration$line_break$character";

        palettes.evergarden = {
          inherit (c)
            base
            surface0
            overlay1
            text
            red
            orange
            yellow
            green
            aqua
            skye
            blue
            purple
            pink
            ;
        };

        character = {
          success_symbol = "[❯](bold green)";
          error_symbol = "[❯](bold red)";
          vimcmd_symbol = "[❮](bold purple)";
        };

        directory = {
          style = "bold aqua";
          truncation_length = 3;
          truncation_symbol = "…/";
        };

        git_branch = {
          symbol = " ";
          style = "bold purple";
        };

        git_status = {
          style = "yellow";
        };

        nix_shell = {
          symbol = " ";
          style = "bold blue";
          format = "via [$symbol$state]($style) ";
        };

        cmd_duration = {
          min_time = 2000;
          style = "orange";
        };
      };
    };
  };
}
