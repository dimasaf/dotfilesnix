_: {
  flake.modules.homeManager.zsh =
    { config, pkgs, ... }:
    {
      programs = {
        zsh = {
          enable = true;
          dotDir = "${config.xdg.configHome}/zsh";
          enableCompletion = true;
          autosuggestion.enable = true;
          syntaxHighlighting.enable = true;

          plugins = [
            {
              name = "fzf-tab";
              src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
            }
          ];

          history = {
            size = 10000;
            save = 10000;
            ignoreDups = true;
            ignoreAllDups = true;
            share = true;
          };

          shellAliases = {
            ls = "eza --icons";
            ll = "eza -la --icons --git";
            lt = "eza --tree --icons --level=2";
            lg = "lazygit";
            cat = "bat";
            v = "nvim";
            g = "git";
            gs = "git status -sb";
            gd = "git diff";
            yz = "yazi";
            ff = "fastfetch";
          };

          initContent = ''
            [ -f "$HOME/.config/local/secrets.zsh" ] && source "$HOME/.config/local/secrets.zsh"

            devinit() {
              if [ -z "$1" ]; then
                echo "Usage: devinit <node|go|java>"
                return 1
              fi
              nix flake init -t "$HOME/dotfiles#$1" && direnv allow
            }
          '';
        };

        autojump = {
          enable = true;
          enableZshIntegration = true;
        };

        fzf = {
          enable = true;
          enableZshIntegration = true;
        };

        direnv = {
          enable = true;
          enableZshIntegration = true;
          nix-direnv.enable = true;
        };
      };
    };
}
