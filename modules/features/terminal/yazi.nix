{ config, ... }:
let
  c = config.theme.colors;
in
{
  flake.modules.homeManager.yazi = {
    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";

      settings = {
        mgr = {
          show_hidden = true;
          sort_by = "natural";
          sort_dir_first = true;
        };
      };

      theme = {
        mgr = {
          cwd = {
            fg = c.aqua;
          };
          hovered = {
            fg = c.crust;
            bg = c.green;
            bold = true;
          };
          preview_hovered = {
            underline = true;
          };
          find_keyword = {
            fg = c.yellow;
            bold = true;
          };
          border_style = {
            fg = c.surface2;
          };
        };

        status = {
          sep_left = {
            open = "";
            close = "";
          };
          sep_right = {
            open = "";
            close = "";
          };
        };

        mode = {
          normal_main = {
            fg = c.crust;
            bg = c.green;
            bold = true;
          };
          select_main = {
            fg = c.crust;
            bg = c.purple;
            bold = true;
          };
          unset_main = {
            fg = c.crust;
            bg = c.orange;
            bold = true;
          };
        };
      };
    };
  };
}
