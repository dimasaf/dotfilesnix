{ inputs, ... }:
{
  flake.modules.homeManager.nixvim = {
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
        loaded_netrw = 1;
        loaded_netrwPlugin = 1;
      };

      opts = {
        number = true;
        relativenumber = true;
        signcolumn = "yes";
        cursorline = true;
        termguicolors = true;
        showmode = false;
        mouse = "a";
        confirm = true;

        expandtab = true;
        shiftwidth = 2;
        tabstop = 2;
        smartindent = true;
        breakindent = true;
        wrap = true;
        linebreak = true;

        ignorecase = true;
        smartcase = true;

        undofile = true;
        swapfile = false;
        updatetime = 250;
        timeoutlen = 300;

        splitright = true;
        splitbelow = true;
        scrolloff = 8;
        sidescrolloff = 8;

        foldmethod = "expr";
        foldexpr = "v:lua.vim.treesitter.foldexpr()";
        foldtext = "";
        foldlevel = 99;
        foldlevelstart = 99;
        foldenable = true;
      };

      clipboard.register = "unnamedplus";

      autoCmd = [
        {
          event = "TextYankPost";
          desc = "Highlight yanked text";
          callback.__raw = ''
            function()
              vim.highlight.on_yank()
            end
          '';
        }
        {
          event = "VimResized";
          desc = "Equalize splits on window resize";
          command = "tabdo wincmd =";
        }
        {
          event = "FileType";
          pattern = [
            "help"
            "qf"
            "checkhealth"
            "man"
            "notify"
          ];
          desc = "Close utility buffers with q";
          callback.__raw = ''
            function(event)
              vim.bo[event.buf].buflisted = false
              vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
            end
          '';
        }
      ];

      keymaps = [
        {
          mode = [
            "n"
            "x"
          ];
          key = "j";
          action = "v:count == 0 ? 'gj' : 'j'";
          options = {
            desc = "Move down (wrap-aware)";
            expr = true;
            silent = true;
          };
        }
        {
          mode = [
            "n"
            "x"
          ];
          key = "k";
          action = "v:count == 0 ? 'gk' : 'k'";
          options = {
            desc = "Move up (wrap-aware)";
            expr = true;
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<Esc>";
          action = "<cmd>nohlsearch<cr>";
          options.desc = "Clear search highlight";
        }
        {
          mode = "n";
          key = "<leader>q";
          action = "<cmd>q<cr>";
          options.desc = "Quit window";
        }
        {
          mode = "n";
          key = "<leader>-";
          action = "<C-W>s";
          options = {
            desc = "Split window below";
            remap = true;
          };
        }
        {
          mode = "n";
          key = "<leader>|";
          action = "<C-W>v";
          options = {
            desc = "Split window right";
            remap = true;
          };
        }
        {
          mode = "n";
          key = "<C-h>";
          action = "<C-w>h";
          options = {
            desc = "Go to left window";
            remap = true;
          };
        }
        {
          mode = "n";
          key = "<C-j>";
          action = "<C-w>j";
          options = {
            desc = "Go to lower window";
            remap = true;
          };
        }
        {
          mode = "n";
          key = "<C-k>";
          action = "<C-w>k";
          options = {
            desc = "Go to upper window";
            remap = true;
          };
        }
        {
          mode = "n";
          key = "<C-l>";
          action = "<C-w>l";
          options = {
            desc = "Go to right window";
            remap = true;
          };
        }
        {
          mode = "v";
          key = "<";
          action = "<gv";
          options.desc = "Indent left and keep selection";
        }
        {
          mode = "v";
          key = ">";
          action = ">gv";
          options.desc = "Indent right and keep selection";
        }
        {
          mode = "v";
          key = "J";
          action = ":m '>+1<cr>gv=gv";
          options = {
            desc = "Move selection down";
            silent = true;
          };
        }
        {
          mode = "v";
          key = "K";
          action = ":m '<-2<cr>gv=gv";
          options = {
            desc = "Move selection up";
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<C-d>";
          action = "<C-d>zz";
          options = {
            desc = "Half-page down centered";
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<C-u>";
          action = "<C-u>zz";
          options = {
            desc = "Half-page up centered";
            silent = true;
          };
        }
        {
          mode = [
            "n"
            "i"
            "x"
            "s"
          ];
          key = "<C-s>";
          action = "<cmd>w<cr><esc>";
          options = {
            desc = "Save file";
            silent = true;
          };
        }
        {
          mode = [
            "n"
            "i"
            "x"
            "s"
          ];
          key = "<D-s>";
          action = "<cmd>w<cr><esc>";
          options = {
            desc = "Save file";
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<Up>";
          action = "<cmd>resize +2<cr>";
          options = {
            desc = "Increase window height";
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<Down>";
          action = "<cmd>resize -2<cr>";
          options = {
            desc = "Decrease window height";
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<Left>";
          action = "<cmd>vertical resize -2<cr>";
          options = {
            desc = "Decrease window width";
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<Right>";
          action = "<cmd>vertical resize +2<cr>";
          options = {
            desc = "Increase window width";
            silent = true;
          };
        }
        {
          mode = "i";
          key = "jk";
          action = "<Esc>";
          options = {
            desc = "Exit insert mode";
            silent = true;
          };
        }
        {
          mode = "i";
          key = "kj";
          action = "<Esc>";
          options = {
            desc = "Exit insert mode";
            silent = true;
          };
        }
        {
          mode = "n";
          key = "n";
          action = "nzzzv";
          options.desc = "Next search result centered";
        }
        {
          mode = "n";
          key = "N";
          action = "Nzzzv";
          options.desc = "Previous search result centered";
        }
        {
          mode = "n";
          key = "<S-h>";
          action = "<cmd>bprevious<cr>";
          options.desc = "Previous buffer";
        }
        {
          mode = "n";
          key = "<S-l>";
          action = "<cmd>bnext<cr>";
          options.desc = "Next buffer";
        }
        {
          mode = "n";
          key = "<leader>bd";
          action.__raw = "function() Snacks.bufdelete() end";
          options.desc = "Delete buffer";
        }
        {
          mode = "n";
          key = "<leader>bo";
          action.__raw = "function() Snacks.bufdelete.all() end";
          options.desc = "Delete all buffers";
        }
      ];
    };
  };
}
