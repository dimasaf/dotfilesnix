_: {
  flake.modules.homeManager.nixvim = {
    programs.nixvim = {
      plugins = {
        tmux-navigator.enable = true;

        telescope = {
          enable = true;
          extensions.fzf-native.enable = true;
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
            "<leader>fr" = {
              action = "oldfiles";
              options.desc = "Recent files";
            };
            "<leader>fw" = {
              action = "grep_string";
              options.desc = "Grep word under cursor";
            };
            "<leader>fd" = {
              action = "diagnostics";
              options.desc = "Workspace diagnostics";
            };
            "<leader>fs" = {
              action = "lsp_document_symbols";
              options.desc = "Document symbols";
            };
          };
        };

        harpoon = {
          enable = true;
          settings.settings = {
            save_on_toggle = true;
            sync_on_ui_close = true;
          };
        };

        flash.enable = true;

        grug-far = {
          enable = true;
          settings = {
            headerMaxWidth = 80;
            engines.ripgrep.showReplaceDiff = true;
          };
        };

        which-key = {
          enable = true;
          settings = {
            preset = "helix";
            spec = [
              {
                mode = [
                  "n"
                  "v"
                ];
                __unkeyed-1 = [
                  {
                    __unkeyed-1 = "<leader>c";
                    group = "code";
                    icon = " ";
                  }
                  {
                    __unkeyed-1 = "<leader>f";
                    group = "file/find";
                    icon = " ";
                  }
                  {
                    __unkeyed-1 = "<leader>g";
                    group = "git";
                    icon = "󰊢 ";
                  }
                  {
                    __unkeyed-1 = "<leader>h";
                    group = "harpoon";
                    icon = "󱡀 ";
                  }
                  {
                    __unkeyed-1 = "<leader>s";
                    group = "search/replace";
                    icon = "󰛔 ";
                  }
                  {
                    __unkeyed-1 = "<leader>x";
                    group = "diagnostics/quickfix";
                    icon = "󱖫 ";
                  }
                  {
                    __unkeyed-1 = "[";
                    group = "prev";
                  }
                  {
                    __unkeyed-1 = "]";
                    group = "next";
                  }
                  {
                    __unkeyed-1 = "g";
                    group = "goto";
                  }
                  {
                    __unkeyed-1 = "gs";
                    group = "surround";
                  }
                  {
                    __unkeyed-1 = "z";
                    group = "fold";
                  }
                  {
                    __unkeyed-1 = "<leader>b";
                    group = "buffer";
                    icon = "󰓩 ";
                    expand.__raw = ''
                      function()
                        return require("which-key.extras").expand.buf()
                      end
                    '';
                  }
                  {
                    __unkeyed-1 = "<leader>w";
                    group = "windows";
                    icon = " ";
                    proxy = "<c-w>";
                    expand.__raw = ''
                      function()
                        return require("which-key.extras").expand.win()
                      end
                    '';
                  }
                ];
              }
            ];
          };
        };
      };

      keymaps = [
        {
          mode = "n";
          key = "<leader>e";
          action.__raw = "function() Snacks.explorer() end";
          options.desc = "Toggle file explorer";
        }
        {
          mode = "n";
          key = "<leader>gg";
          action.__raw = "function() Snacks.lazygit() end";
          options.desc = "Lazygit";
        }
        {
          mode = "n";
          key = "<leader>t";
          action.__raw = "function() Snacks.terminal() end";
          options.desc = "Toggle terminal";
        }
        {
          mode = [
            "n"
            "t"
          ];
          key = "<C-/>";
          action.__raw = "function() Snacks.terminal() end";
          options.desc = "Toggle terminal";
        }
        # Many terminals send <C-_> for Ctrl+/
        {
          mode = [
            "n"
            "t"
          ];
          key = "<C-_>";
          action.__raw = "function() Snacks.terminal() end";
          options.desc = "Toggle terminal";
        }
        {
          mode = "n";
          key = "<leader>ha";
          action.__raw = "function() require('harpoon'):list():add() end";
          options.desc = "Harpoon add file";
        }
        {
          mode = "n";
          key = "<leader>hh";
          action.__raw = "function() local h = require('harpoon'); h.ui:toggle_quick_menu(h:list()) end";
          options.desc = "Harpoon menu";
        }
        {
          mode = "n";
          key = "<leader>1";
          action.__raw = "function() require('harpoon'):list():select(1) end";
          options.desc = "Harpoon file 1";
        }
        {
          mode = "n";
          key = "<leader>2";
          action.__raw = "function() require('harpoon'):list():select(2) end";
          options.desc = "Harpoon file 2";
        }
        {
          mode = "n";
          key = "<leader>3";
          action.__raw = "function() require('harpoon'):list():select(3) end";
          options.desc = "Harpoon file 3";
        }
        {
          mode = "n";
          key = "<leader>4";
          action.__raw = "function() require('harpoon'):list():select(4) end";
          options.desc = "Harpoon file 4";
        }
        {
          mode = [
            "n"
            "x"
            "o"
          ];
          key = "s";
          action.__raw = "function() require('flash').jump() end";
          options.desc = "Flash jump";
        }
        {
          mode = [
            "n"
            "x"
            "o"
          ];
          key = "S";
          action.__raw = "function() require('flash').treesitter() end";
          options.desc = "Flash treesitter";
        }
        {
          mode = "n";
          key = "<leader>?";
          action.__raw = "function() require('which-key').show({ global = false }) end";
          options.desc = "Buffer keymaps (which-key)";
        }
        {
          mode = "n";
          key = "<C-w><Space>";
          action.__raw = "function() require('which-key').show({ keys = '<c-w>', loop = true }) end";
          options.desc = "Window hydra mode (which-key)";
        }
        {
          mode = "n";
          key = "<leader>sr";
          action.__raw = "function() require('grug-far').open({ transient = true }) end";
          options.desc = "Search and replace (project)";
        }
        {
          mode = "v";
          key = "<leader>sr";
          action.__raw = "function() require('grug-far').with_visual_selection({ transient = true }) end";
          options.desc = "Search and replace selection";
        }
        {
          mode = "n";
          key = "<leader>sR";
          action.__raw = "function() require('grug-far').open({ transient = true, prefills = { paths = vim.fn.expand('%') } }) end";
          options.desc = "Search and replace (current file)";
        }
        {
          mode = "n";
          key = "<leader>sw";
          action.__raw = "function() require('grug-far').open({ transient = true, prefills = { search = vim.fn.expand('<cword>') } }) end";
          options.desc = "Search and replace word under cursor";
        }
      ];
    };
  };
}
