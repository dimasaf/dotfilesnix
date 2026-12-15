_: {
  flake.modules.homeManager.nixvim = {
    programs.nixvim = {
      diagnostic.settings = {
        severity_sort = true;
        float.border = "rounded";
        virtual_text = {
          spacing = 2;
          prefix = "●";
        };
      };

      plugins = {
        friendly-snippets.enable = true;

        blink-cmp = {
          enable = true;
          settings = {
            keymap.preset = "default";
            appearance.nerd_font_variant = "mono";
            completion.documentation.auto_show = true;
            signature.enabled = true;
          };
        };

        lsp = {
          enable = true;
          keymaps = {
            silent = true;
            diagnostic = {
              "[d" = "goto_prev";
              "]d" = "goto_next";
              "<leader>cd" = "open_float";
            };
            lspBuf = {
              gd = "definition";
              gD = "declaration";
              gr = "references";
              gi = "implementation";
              gt = "type_definition";
              K = "hover";
              "<leader>rn" = "rename";
              "<leader>ca" = "code_action";
            };
          };
          servers = {
            nixd.enable = true;
            lua_ls.enable = true;
            ts_ls.enable = true;
            html.enable = true;
            cssls.enable = true;
            tailwindcss.enable = true;
            gopls.enable = true;
            bashls.enable = true;
            jsonls.enable = true;
            yamlls.enable = true;
            dockerls.enable = true;
            docker_compose_language_service.enable = true;
          };
        };

        conform-nvim = {
          enable = true;
          autoInstall.enable = true;
          settings = {
            format_on_save = {
              lsp_format = "fallback";
              timeout_ms = 2000;
            };
            formatters_by_ft = {
              nix = [ "nixfmt" ];
              lua = [ "stylua" ];
              go = [
                "goimports"
                "gofumpt"
              ];
              javascript = [ "prettierd" ];
              javascriptreact = [ "prettierd" ];
              typescript = [ "prettierd" ];
              typescriptreact = [ "prettierd" ];
              html = [ "prettierd" ];
              css = [ "prettierd" ];
              json = [ "prettierd" ];
              yaml = [ "prettierd" ];
              markdown = [ "prettierd" ];
              sh = [ "shfmt" ];
              bash = [ "shfmt" ];
            };
          };
        };

        lint = {
          enable = true;
          autoInstall.enable = true;
          lintersByFt = {
            nix = [ "statix" ];
            sh = [ "shellcheck" ];
            bash = [ "shellcheck" ];
            dockerfile = [ "hadolint" ];
          };
        };
      };

      keymaps = [
        {
          mode = [
            "n"
            "v"
          ];
          key = "<leader>cf";
          action.__raw = "function() require('conform').format({ async = true, lsp_format = 'fallback' }) end";
          options.desc = "Format buffer";
        }
        {
          mode = "n";
          key = "<leader>ch";
          action.__raw = "function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end";
          options.desc = "Toggle inlay hints";
        }
      ];
    };
  };
}
