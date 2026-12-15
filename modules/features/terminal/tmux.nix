{ config, ... }:
let
  c = config.theme.colors;
in
{
  flake.modules.homeManager.tmux =
    { pkgs, ... }:
    {
      programs.tmux = {
        enable = false;
        prefix = "C-a";
        mouse = true;
        baseIndex = 1;
        escapeTime = 0;
        historyLimit = 50000;
        keyMode = "vi";
        terminal = "tmux-256color";

        plugins = with pkgs.tmuxPlugins; [
          sensible
          vim-tmux-navigator
          yank
        ];

        extraConfig = ''
          set -ag terminal-overrides ",xterm-ghostty:RGB,xterm-256color:RGB"
          set -g renumber-windows on
          set -g status-position top

          unbind '"'
          unbind %
          bind | split-window -h -c "#{pane_current_path}"
          bind - split-window -v -c "#{pane_current_path}"
          bind c new-window -c "#{pane_current_path}"

          bind -r h resize-pane -L 5
          bind -r j resize-pane -D 5
          bind -r k resize-pane -U 5
          bind -r l resize-pane -R 5

          set -g status-style "bg=${c.mantle},fg=${c.text}"
          set -g status-left "#[bg=${c.green},fg=${c.crust},bold] #S #[bg=${c.mantle},fg=${c.green}] "
          set -g status-right "#[fg=${c.subtext0}]%H:%M #[bg=${c.surface0},fg=${c.aqua}] #h "
          set -g window-status-format "#[fg=${c.subtext0}] #I:#W "
          set -g window-status-current-format "#[bg=${c.surface0},fg=${c.green},bold] #I:#W "
          set -g pane-border-style "fg=${c.surface1}"
          set -g pane-active-border-style "fg=${c.green}"
          set -g message-style "bg=${c.surface0},fg=${c.text}"
        '';
      };
    };
}
