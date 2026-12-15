_: {
  flake.modules.homeManager.nixvim = {
    programs.nixvim = {
      plugins = {
        nvim-autopairs.enable = true;
        ts-autotag.enable = true;

        treesitter = {
          enable = true;
          settings = {
            highlight.enable = true;
            indent.enable = true;
          };
        };

        mini = {
          enable = true;
          modules = {
            ai = {
              n_lines = 50;
            };
            comment = { };
            # Use gs prefix so s stays free for flash.nvim
            surround = {
              mappings = {
                add = "gsa";
                delete = "gsd";
                find = "gsf";
                find_left = "gsF";
                highlight = "gsh";
                replace = "gsr";
                update_n_lines = "gsn";
              };
            };
          };
        };

        trouble.enable = true;
        todo-comments.enable = true;
        gitsigns.enable = true;
      };

      keymaps = [
        {
          mode = "n";
          key = "<leader>xx";
          action = "<cmd>Trouble diagnostics toggle<cr>";
          options.desc = "Workspace diagnostics";
        }
        {
          mode = "n";
          key = "<leader>xX";
          action = "<cmd>Trouble diagnostics toggle filter.buf=0<cr>";
          options.desc = "Buffer diagnostics";
        }
        {
          mode = "n";
          key = "<leader>xq";
          action = "<cmd>Trouble qflist toggle<cr>";
          options.desc = "Quickfix list";
        }
        {
          mode = "n";
          key = "<leader>xl";
          action = "<cmd>Trouble loclist toggle<cr>";
          options.desc = "Location list";
        }
        {
          mode = "n";
          key = "<leader>xt";
          action = "<cmd>Trouble todo toggle<cr>";
          options.desc = "Todo list";
        }
        {
          mode = "n";
          key = "<leader>ft";
          action = "<cmd>TodoTelescope<cr>";
          options.desc = "Find TODOs";
        }
        {
          mode = "n";
          key = "]h";
          action = "<cmd>Gitsigns next_hunk<cr>";
          options.desc = "Next git hunk";
        }
        {
          mode = "n";
          key = "[h";
          action = "<cmd>Gitsigns prev_hunk<cr>";
          options.desc = "Previous git hunk";
        }
        {
          mode = "n";
          key = "<leader>gs";
          action = "<cmd>Gitsigns stage_hunk<cr>";
          options.desc = "Stage hunk";
        }
        {
          mode = "n";
          key = "<leader>gr";
          action = "<cmd>Gitsigns reset_hunk<cr>";
          options.desc = "Reset hunk";
        }
        {
          mode = "n";
          key = "<leader>gp";
          action = "<cmd>Gitsigns preview_hunk<cr>";
          options.desc = "Preview hunk";
        }
        {
          mode = "n";
          key = "<leader>gb";
          action = "<cmd>Gitsigns blame_line<cr>";
          options.desc = "Blame line";
        }
      ];
    };
  };
}
