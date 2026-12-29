{
  config,
  inputs,
  lib,
  ...
}:
let
  c = config.theme.colors;
  e = config.theme.style.editor;
  stringColor = if e.string != null then c.${e.string} or e.string else null;
  colorOverridesLua = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: value: ''${name} = "${value}",'') c
  );
in
{
  flake.modules.homeManager.nixvim =
    { pkgs, ... }:
    {
      programs.nixvim = {
        extraPackages = with pkgs; [
          chafa
          imagemagick
        ];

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
              variant = "fall",
              accent = "${e.accent}",
            },
            editor = {
              transparent_background = true,
              sign = { color = "none" },
              float = { color = "none", solid_border = false },
              completion = { color = "surface0" },
            },
            color_overrides = {
          ${colorOverridesLua}
            },
            ${lib.optionalString (stringColor != null) ''
              overrides = {
                ["@string"] = { fg = "${stringColor}" },
              },
            ''}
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

          highlight-colors = {
            enable = true;
            settings.enable_tailwind = true;
          };

          render-markdown.enable = true;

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
                    action.__raw = "function() Snacks.picker.files() end";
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
                    action.__raw = "function() Snacks.picker.grep() end";
                  }
                  {
                    icon = " ";
                    key = "r";
                    desc = "Recent Files";
                    action.__raw = "function() Snacks.picker.recent() end";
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
                  {
                    section = "terminal";
                    cmd = "chafa ${./_files/meng.png} --format symbols --symbols vhalf --size 36x12; sleep .1";
                    height = 12;
                    width = 36;
                    indent = 12;
                    padding = 2;
                  }
                  {
                    section = "keys";
                    gap = 1;
                    padding = 1;
                  }
                ];
              };
              explorer = {
                enabled = true;
                replace_netrw = false;
              };
              gh.enabled = true;
              image.enabled = true;
              indent.enabled = true;
              input.enabled = true;
              lazygit = {
                enabled = true;
                configure = false;
              };
              notifier.enabled = true;
              picker = {
                enabled = true;
                sources.explorer.hidden = true;
              };
              quickfile.enabled = true;
              terminal.enabled = true;
              toggle.enabled = true;
            };
          };
        };

        extraConfigLuaPost = ''
          vim.api.nvim_create_autocmd("VimEnter", {
            desc = "Open dashboard instead of explorer when starting with a directory",
            callback = function()
              if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
                vim.cmd.cd(vim.fn.argv(0))
                vim.cmd("bwipeout")
                Snacks.dashboard()
              end
            end,
          })

          Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
          Snacks.toggle.diagnostics():map("<leader>ud")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle.line_number():map("<leader>ul")
          Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
          Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
          Snacks.toggle.option("conceallevel", {
            off = 0,
            on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2,
            name = "Conceal Level",
          }):map("<leader>uc")
          Snacks.toggle.indent():map("<leader>ug")
          Snacks.toggle.treesitter():map("<leader>uT")
          Snacks.toggle({
            name = "Auto Format (Global)",
            get = function()
              return not vim.g.disable_autoformat
            end,
            set = function(state)
              vim.g.disable_autoformat = not state
            end,
          }):map("<leader>uf")
          Snacks.toggle({
            name = "Auto Format (Buffer)",
            get = function()
              return not vim.b.disable_autoformat
            end,
            set = function(state)
              vim.b.disable_autoformat = not state
            end,
          }):map("<leader>uF")
        '';
      };
    };
}
