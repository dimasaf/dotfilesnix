{ inputs, config, ... }:
{
  flake.modules.homeManager.nixvim =
    { pkgs, ... }:
    {
      programs.nixvim = {
        extraPlugins = [
          (pkgs.vimUtils.buildVimPlugin {
            name = "evergarden";
            src = inputs.evergarden-nvim;
            nvimSkipModules = [
              "minidoc"
              "evergarden.extras"
            ];
          })
        ];

        extraConfigLua = ''
          require("evergarden").setup({
            theme = {
              variant = "${config.theme.variant}",
              accent = "green",
            },
            editor = {
              transparent_background = true,
              sign = { color = "none" },
              float = { color = "none", solid_border = false },
              completion = { color = "surface0" },
            },
          })
          vim.cmd.colorscheme("evergarden")
          for _, group in ipairs({
            "NormalNC",
            "NormalFloat",
            "FloatBorder",
            "SnacksNormal",
            "SnacksNormalNC",
            "SnacksPicker",
            "SnacksPickerList",
            "SnacksPickerInput",
            "SnacksPickerBox",
            "SnacksPickerPreview",
            "SnacksPickerBorder",
          }) do
            vim.api.nvim_set_hl(0, group, { bg = "none" })
          end
        '';

        plugins = {
          web-devicons.enable = true;

          lualine = {
            enable = true;
            settings.options = {
              theme = "auto";
              globalstatus = true;
            };
          };

          bufferline = {
            enable = true;
            settings.options = {
              diagnostics = "nvim_lsp";
              always_show_bufferline = false;
              show_buffer_close_icons = false;
              show_close_icon = false;
            };
          };

          indent-blankline = {
            enable = true;
            settings.exclude.filetypes = [
              "grug-far"
              "help"
              "trouble"
              "snacks_dashboard"
              "snacks_picker_list"
            ];
          };

          snacks = {
            enable = true;
            settings = {
              bigfile.enabled = true;
              dashboard = {
                enabled = true;
                preset.keys = [
                  {
                    icon = " ";
                    key = "f";
                    desc = "Find File";
                    action = ":Telescope find_files";
                  }
                  {
                    icon = " ";
                    key = "n";
                    desc = "New File";
                    action = ":ene | startinsert";
                  }
                  {
                    icon = " ";
                    key = "g";
                    desc = "Find Text";
                    action = ":Telescope live_grep";
                  }
                  {
                    icon = " ";
                    key = "r";
                    desc = "Recent Files";
                    action = ":Telescope oldfiles";
                  }
                  {
                    icon = " ";
                    key = "e";
                    desc = "Explorer";
                    action.__raw = "function() Snacks.explorer() end";
                  }
                  {
                    icon = " ";
                    key = "q";
                    desc = "Quit";
                    action = ":qa";
                  }
                ];
                # Omit the default "startup" section which requires lazy.stats
                sections = [
                  { section = "header"; }
                  {
                    section = "keys";
                    gap = 1;
                    padding = 1;
                  }
                ];
              };
              explorer = {
                enabled = true;
                replace_netrw = true;
              };
              lazygit = {
                enabled = true;
                configure = false;
              };
              notifier.enabled = true;
              picker.sources.explorer.hidden = true;
              quickfile.enabled = true;
              terminal.enabled = true;
            };
          };
        };
      };
    };
}
