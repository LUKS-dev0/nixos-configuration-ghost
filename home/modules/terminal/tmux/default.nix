{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.terminal.tmux;
in {
  options.modules.terminal.tmux = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable the terminal multiplexer";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.tmux = {
      enable = true;
      clock24 = true;
      keyMode = "vi";
      historyLimit = 100000;
      shell = "${pkgs.zsh}/bin/zsh";
      prefix = "C-b";

      plugins = with pkgs; [
        tmuxPlugins.resurrect
        tmuxPlugins.continuum
        tmuxPlugins.yank
        tmuxPlugins.pain-control
        tmuxPlugins.logging
        tmuxPlugins.tmux-fzf
        tmuxPlugins.tmux-thumbs
        tmuxPlugins.mode-indicator
      ];

      extraConfig = ''
        set -g status-style "bg=#1e1e1e,fg=#8a8a8a"                    # panel bg, dim text
        set -g window-status-current-style "bg=#dddddd,fg=#121212"     # active window inverted
        set -g window-status-current-format " #I:#W "

        set -g dark-theme-yellow "#acacac"    # prompts/messages bg
        set -g dark-theme-cyan "#a5a5a5"      # copy-mode match bg
        set -g dark-theme-green "#c0c0c0"     # status accents
        set -g dark-theme-red "#454545"       # errors
        set -g dark-theme-blue "#656565"
        set -g dark-theme-magenta "#8a8a8a"
      '';
    };
  };
}
