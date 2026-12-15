_: {
  flake.modules.homeManager.nixvim =
    { pkgs, ... }:
    {
      programs.nixvim = {
        plugins = {
          nvim-autopairs.enable = true;
          ts-autotag.enable = true;
          ts-context-commentstring = {
            enable = true;
            settings.enable_autocmd = false;
          };

          treesitter = {
            enable = true;
            grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
              bash
              css
              diff
              dockerfile
              git_config
              git_rebase
              gitattributes
              gitcommit
              gitignore
              go
              gomod
              gosum
              gowork
              html
              java
              javascript
              jsdoc
              json
              lua
              luadoc
              markdown
              markdown_inline
              nix
              query
              regex
              toml
              tsx
              typescript
              vim
              vimdoc
              xml
              yaml
            ];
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
              comment.options.custom_commentstring.__raw = ''
                function()
                  return require("ts_context_commentstring.internal").calculate_commentstring()
                    or vim.bo.commentstring
                end
              '';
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

          yanky = {
            enable = true;
            settings = {
              ring.storage = "shada";
              highlight.timer = 150;
            };
          };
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
            action.__raw = "function() Snacks.picker.todo_comments() end";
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
          {
            mode = [
              "n"
              "x"
            ];
            key = "<leader>p";
            action = "<cmd>YankyRingHistory<cr>";
            options.desc = "Open yank history";
          }
          {
            mode = [
              "n"
              "x"
            ];
            key = "y";
            action = "<Plug>(YankyYank)";
            options.desc = "Yank text";
          }
          {
            mode = [
              "n"
              "x"
            ];
            key = "p";
            action = "<Plug>(YankyPutAfter)";
            options.desc = "Put text after cursor";
          }
          {
            mode = [
              "n"
              "x"
            ];
            key = "P";
            action = "<Plug>(YankyPutBefore)";
            options.desc = "Put text before cursor";
          }
          {
            mode = "n";
            key = "[y";
            action = "<Plug>(YankyCycleForward)";
            options.desc = "Cycle forward through yank history";
          }
          {
            mode = "n";
            key = "]y";
            action = "<Plug>(YankyCycleBackward)";
            options.desc = "Cycle backward through yank history";
          }
        ];
      };
    };
}
