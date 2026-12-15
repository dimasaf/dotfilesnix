{ config, ... }:
let
  c = config.theme.colors;
in
{
  flake.modules.homeManager.git = {
    programs = {
      git = {
        enable = true;
        settings = {
          user = {
            name = config.meta.gitName;
            email = config.meta.gitEmail;
          };
          init.defaultBranch = "main";
          pull.rebase = true;
          push.autoSetupRemote = true;
          merge.conflictStyle = "zdiff3";
          rerere.enabled = true;
        };
      };

      delta = {
        enable = true;
        enableGitIntegration = true;
        options = {
          dark = true;
          navigate = true;
          side-by-side = true;
          line-numbers = true;
        };
      };

      gh = {
        enable = true;
        gitCredentialHelper.enable = true;
        settings = {
          git_protocol = "ssh";
          prompt = "enabled";
        };
      };

      lazygit = {
        enable = true;
        settings = {
          os.editPreset = "nvim-remote";
          gui.theme = {
            activeBorderColor = [
              c.green
              "bold"
            ];
            inactiveBorderColor = [ c.surface2 ];
            selectedLineBgColor = [ c.surface0 ];
            optionsTextColor = [ c.aqua ];
            defaultFgColor = [ c.text ];
          };
        };
      };
    };
  };
}
