{ inputs, config, ... }:
{
  flake.modules.homeManager.nixvim =
    { pkgs, ... }:
    {
      imports = [ inputs.nixvim.homeModules.nixvim ];

      programs.nixvim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
        nixpkgs.source = inputs.nixpkgs;

        globals = {
          mapleader = " ";
          maplocalleader = " ";
        };

        opts = {
          number = true;
          relativenumber = true;
          signcolumn = "yes";
          cursorline = true;
          termguicolors = true;
          expandtab = true;
          shiftwidth = 2;
          tabstop = 2;
          smartindent = true;
          ignorecase = true;
          smartcase = true;
          undofile = true;
          updatetime = 250;
          splitright = true;
          splitbelow = true;
          scrolloff = 8;
        };

        clipboard.register = "unnamedplus";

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
              transparent_background = false,
              sign = { color = "none" },
              float = { color = "mantle", solid_border = false },
              completion = { color = "surface0" },
            },
          })
          vim.cmd.colorscheme("evergarden")
        '';

        keymaps = [
          {
            mode = "n";
            key = "-";
            action = "<cmd>Oil<cr>";
            options.desc = "Open parent directory";
          }
          {
            mode = "n";
            key = "<Esc>";
            action = "<cmd>nohlsearch<cr>";
            options.desc = "Clear search highlight";
          }
          {
            mode = "n";
            key = "<leader>w";
            action = "<cmd>w<cr>";
            options.desc = "Save file";
          }
          {
            mode = "n";
            key = "<leader>q";
            action = "<cmd>q<cr>";
            options.desc = "Quit window";
          }
        ];

        plugins = {
          web-devicons.enable = true;
          which-key.enable = true;
          nvim-autopairs.enable = true;
          indent-blankline.enable = true;
          gitsigns.enable = true;
          tmux-navigator.enable = true;

          lualine = {
            enable = true;
            settings.options.theme = "auto";
          };

          oil = {
            enable = true;
            settings.view_options.show_hidden = true;
          };

          treesitter = {
            enable = true;
            settings = {
              highlight.enable = true;
              indent.enable = true;
            };
          };

          telescope = {
            enable = true;
            keymaps = {
              "<leader>ff" = {
                action = "find_files";
                options.desc = "Find files";
              };
              "<leader>fg" = {
                action = "live_grep";
                options.desc = "Live grep";
              };
              "<leader>fb" = {
                action = "buffers";
                options.desc = "List buffers";
              };
              "<leader>fh" = {
                action = "help_tags";
                options.desc = "Help tags";
              };
            };
          };

          blink-cmp = {
            enable = true;
            settings = {
              keymap.preset = "default";
              appearance.nerd_font_variant = "mono";
              completion.documentation.auto_show = true;
            };
          };

          lsp = {
            enable = true;
            keymaps.lspBuf = {
              gd = "definition";
              gD = "declaration";
              gr = "references";
              gi = "implementation";
              K = "hover";
              "<leader>rn" = "rename";
              "<leader>ca" = "code_action";
            };
            servers = {
              nixd.enable = true;
              lua_ls.enable = true;
              ts_ls.enable = true;
              pyright.enable = true;
              gopls.enable = true;
              bashls.enable = true;
              jsonls.enable = true;
              yamlls.enable = true;
            };
          };

          conform-nvim = {
            enable = true;
            settings = {
              format_on_save = {
                lsp_fallback = true;
                timeout_ms = 500;
              };
              formatters_by_ft = {
                nix = [ "nixfmt" ];
              };
            };
          };
        };
      };
    };
}
