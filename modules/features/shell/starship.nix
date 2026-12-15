{ config, lib, ... }:
let
  c = config.theme.colors;
in
{
  flake.modules.homeManager.starship = {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = true;
        palette = "evergarden";

        format = lib.concatStrings [
          "[╭─](subtext0)"
          "$hostname"
          "$username"
          "$directory"
          "$nix_shell"
          "$nodejs"
          "$golang"
          "$java"
          "$python"
          "$rust"
          "$git_branch"
          "$git_state"
          "\${custom.jovial_git_clean}"
          "\${custom.jovial_git_dirty}"
          "$fill"
          "$cmd_duration"
          "$status"
          "$time"
          "$line_break"
          "[╰─](subtext0)"
          "\${custom.jovial_arrow}"
        ];

        palettes.evergarden = {
          inherit (c)
            base
            surface0
            overlay1
            subtext0
            text
            red
            orange
            yellow
            green
            aqua
            skye
            blue
            purple
            pink
            ;
        };

        fill.symbol = " ";

        hostname = {
          ssh_only = false;
          trim_at = ".";
          style = "green";
          format = "[\\[](subtext0)[$hostname]($style)[\\]](subtext0) [as ](overlay1)";
        };

        username = {
          show_always = true;
          style_user = "text";
          style_root = "bold red";
          format = "[$user]($style) [in ](overlay1)";
        };

        directory = {
          style = "bold yellow";
          truncation_length = 3;
          truncation_symbol = "…/";
          truncate_to_repo = false;
          format = "[$path]($style)[$read_only]($read_only_style) ";
        };

        nix_shell = {
          symbol = "nix ";
          style = "bold blue";
          format = "[using ](overlay1)[$symbol$state]($style) ";
        };

        nodejs = {
          symbol = "node ";
          style = "green";
          format = "[using ](overlay1)[$symbol($version)]($style) ";
        };

        golang = {
          symbol = "go ";
          style = "aqua";
          format = "[using ](overlay1)[$symbol($version)]($style) ";
        };

        java = {
          symbol = "java ";
          style = "orange";
          format = "[using ](overlay1)[$symbol($version)]($style) ";
        };

        python = {
          symbol = "py ";
          style = "skye";
          format = "[using ](overlay1)[$symbol$pyenv_prefix($version )(\\($virtualenv\\))]($style) ";
        };

        rust = {
          symbol = "rust ";
          style = "orange";
          format = "[using ](overlay1)[$symbol($version)]($style) ";
        };

        git_branch = {
          style = "skye";
          format = "[on ](overlay1)[\\(](subtext0)[$branch]($style)[\\)](subtext0)";
        };

        git_state = {
          style = "skye";
          format = "[\\[](subtext0)[$state( $progress_current/$progress_total)]($style)[\\]](subtext0)";
        };

        git_status.disabled = true;

        # Custom modules emulate Jovial's git-aware status marks and kaomoji typing pointer.
        custom = {
          jovial_git_clean = {
            when = ''git rev-parse --is-inside-work-tree >/dev/null 2>&1 && [ -z "$(git --no-optional-locks status --porcelain 2>/dev/null)" ]'';
            command = "true";
            symbol = "✔";
            style = "green";
            format = "[$symbol]($style) ";
          };

          jovial_git_dirty = {
            when = ''git rev-parse --is-inside-work-tree >/dev/null 2>&1 && [ -n "$(git --no-optional-locks status --porcelain 2>/dev/null)" ]'';
            command = "true";
            symbol = "✘✘✘";
            style = "red";
            format = "[$symbol]($style) ";
          };

          jovial_arrow = {
            when = "true";
            command = ''
              if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
                if [ -n "$(git --no-optional-locks status --porcelain 2>/dev/null)" ]; then
                  printf '(ﾉ˚Д˚)ﾉ'
                else
                  printf '(๑˃̵ᴗ˂̵)و'
                fi
              else
                printf '─➤'
              fi
            '';
            style = "text";
            format = "[$output]($style) ";
          };
        };

        cmd_duration = {
          min_time = 4000;
          style = "orange";
          format = "[~$duration]($style) ";
        };

        status = {
          disabled = false;
          style = "bold red";
          format = "[exit:](overlay1)[$status]($style) ";
        };

        time = {
          disabled = false;
          time_format = "%H:%M:%S";
          style = "subtext0";
          format = "[$time]($style)";
        };

        character.disabled = true;
      };
    };
  };
}
