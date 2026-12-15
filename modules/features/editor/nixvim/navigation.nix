_: {
  flake.modules.homeManager.nixvim = {
    programs.nixvim = {
      plugins = {
        tmux-navigator.enable = true;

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
                    __unkeyed-1 = "<leader>s";
                    group = "search/replace";
                    icon = "󰛔 ";
                  }
                  {
                    __unkeyed-1 = "<leader>u";
                    group = "ui/toggle";
                    icon = "󰔡 ";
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
          key = "<leader><Space>";
          action.__raw = "function() Snacks.picker.smart() end";
          options.desc = "Smart find files";
        }
        {
          mode = "n";
          key = "<leader>ff";
          action.__raw = "function() Snacks.picker.files() end";
          options.desc = "Find files";
        }
        {
          mode = "n";
          key = "<leader>fg";
          action.__raw = "function() Snacks.picker.grep() end";
          options.desc = "Live grep";
        }
        {
          mode = "n";
          key = "<leader>fb";
          action.__raw = "function() Snacks.picker.buffers() end";
          options.desc = "List buffers";
        }
        {
          mode = "n";
          key = "<leader>fh";
          action.__raw = "function() Snacks.picker.help() end";
          options.desc = "Help tags";
        }
        {
          mode = "n";
          key = "<leader>fr";
          action.__raw = "function() Snacks.picker.recent() end";
          options.desc = "Recent files";
        }
        {
          mode = "n";
          key = "<leader>fp";
          action.__raw = "function() Snacks.picker.projects() end";
          options.desc = "Projects";
        }
        {
          mode = [
            "n"
            "x"
          ];
          key = "<leader>fw";
          action.__raw = "function() Snacks.picker.grep_word() end";
          options.desc = "Grep word or selection";
        }
        {
          mode = "n";
          key = "<leader>fd";
          action.__raw = "function() Snacks.picker.diagnostics() end";
          options.desc = "Workspace diagnostics";
        }
        {
          mode = "n";
          key = "<leader>fs";
          action.__raw = "function() Snacks.picker.lsp_symbols() end";
          options.desc = "Document symbols";
        }
        {
          mode = "n";
          key = "<leader>e";
          action.__raw = "function() Snacks.explorer() end";
          options.desc = "Toggle file explorer";
        }
        {
          mode = "n";
          key = "<leader>h";
          action.__raw = ''
            function()
              for _, explorer in ipairs(Snacks.picker.get({ source = "explorer" })) do
                explorer:close()
              end
              Snacks.dashboard()
            end
          '';
          options.desc = "Home dashboard";
        }
        {
          mode = "n";
          key = "<leader>gg";
          action.__raw = "function() Snacks.lazygit() end";
          options.desc = "Lazygit";
        }
        {
          mode = "n";
          key = "<leader>gS";
          action.__raw = "function() Snacks.picker.git_status() end";
          options.desc = "Git status";
        }
        {
          mode = "n";
          key = "<leader>gl";
          action.__raw = "function() Snacks.picker.git_log() end";
          options.desc = "Git log";
        }
        {
          mode = "n";
          key = "<leader>gL";
          action.__raw = "function() Snacks.picker.git_log_file() end";
          options.desc = "Git log (current file)";
        }
        {
          mode = "n";
          key = "<leader>gB";
          action.__raw = "function() Snacks.picker.git_branches() end";
          options.desc = "Git branches";
        }
        {
          mode = "n";
          key = "<leader>gi";
          action.__raw = "function() Snacks.picker.gh_issue() end";
          options.desc = "GitHub Issues (open)";
        }
        {
          mode = "n";
          key = "<leader>gI";
          action.__raw = "function() Snacks.picker.gh_issue({ state = 'all' }) end";
          options.desc = "GitHub Issues (all)";
        }
        {
          mode = "n";
          key = "<leader>gP";
          action.__raw = "function() Snacks.picker.gh_pr() end";
          options.desc = "GitHub PRs (open)";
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
