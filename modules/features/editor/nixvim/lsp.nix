{ inputs, ... }:
{
  flake.modules.homeManager.nixvim =
    {
      config,
      dotfilesTarget,
      pkgs,
      ...
    }:
    let
      flakeExpr = "(builtins.getFlake \"${config.home.homeDirectory}/dotfiles\")";
    in
    {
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
                gD = "declaration";
                K = "hover";
                "<leader>rn" = "rename";
                "<leader>ca" = "code_action";
              };
            };
            servers = {
              nixd = {
                enable = true;
                settings = {
                  nixpkgs.expr = "import ${inputs.nixpkgs} { }";
                  formatting.command = [ "nixfmt" ];
                  options = {
                    flake_parts.expr = "(let flake = ${flakeExpr}; in flake.inputs.flake-parts.lib.evalFlakeModule { inherit (flake) inputs; } (flake.inputs.import-tree (flake.outPath + \"/modules\"))).options";
                  }
                  // (
                    if pkgs.stdenv.hostPlatform.isDarwin then
                      {
                        nix_darwin.expr = "${flakeExpr}.darwinConfigurations.\"${dotfilesTarget}\".options";
                        home_manager.expr = "${flakeExpr}.darwinConfigurations.\"${dotfilesTarget}\".options.home-manager.users.type.getSubOptions []";
                      }
                    else
                      {
                        nixos.expr = "${flakeExpr}.nixosConfigurations.\"${dotfilesTarget}\".options";
                        home_manager.expr = "${flakeExpr}.nixosConfigurations.\"${dotfilesTarget}\".options.home-manager.users.type.getSubOptions []";
                      }
                  );
                };
              };
              lua_ls = {
                enable = true;
                settings.Lua = {
                  runtime.version = "LuaJIT";
                  diagnostics.globals = [ "vim" ];
                  workspace.checkThirdParty = false;
                  telemetry.enable = false;
                };
              };
              ts_ls.enable = true;
              eslint.enable = true;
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
              format_on_save.__raw = ''
                function(bufnr)
                  if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
                    return
                  end
                  return {
                    lsp_format = "fallback",
                    timeout_ms = 2000,
                  }
                end
              '';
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
            mode = "n";
            key = "gd";
            action.__raw = "function() Snacks.picker.lsp_definitions() end";
            options.desc = "Goto definition";
          }
          {
            mode = "n";
            key = "gr";
            action.__raw = "function() Snacks.picker.lsp_references() end";
            options.desc = "References";
          }
          {
            mode = "n";
            key = "gi";
            action.__raw = "function() Snacks.picker.lsp_implementations() end";
            options.desc = "Goto implementation";
          }
          {
            mode = "n";
            key = "gt";
            action.__raw = "function() Snacks.picker.lsp_type_definitions() end";
            options.desc = "Goto type definition";
          }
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
