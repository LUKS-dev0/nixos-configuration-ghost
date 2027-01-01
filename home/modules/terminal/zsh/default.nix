{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.modules.terminal.zsh;
in {
  options.modules.terminal.zsh = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable ZSh";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.zsh = {
      enable = true;
      autosuggestion.enable = true;
      enableCompletion = true;
      completionInit = let
        dump = "${config.xdg.cacheHome}/zsh/zcompdump";
      in ''
        autoload -U compinit
        [[ -s ${dump} ]] && compinit -C -d ${dump} || compinit -d ${dump}
      '';
      autocd = true;

      sessionVariables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
        SUDO_EDITOR = "nvim";
      };

      initContent = ''
        # Up/Down for history jumping
        bindkey "^[[1;5A" up-line-or-history
        bindkey "^[[1;5B" down-line-or-history
        bindkey ";5A" up-line-or-history
        bindkey ";5B" down-line-or-history

        # Ctrl + Left/Right -> Jump Words
        bindkey "^[[1;5C" forward-word
        bindkey "^[[1;5D" backward-word
        bindkey ";5C" forward-word
        bindkey ";5D" backward-word

        # Shift + Left/Right -> Line Start / End
        bindkey "^[[1;2D" beginning-of-line
        bindkey "^[[1;2C" end-of-line
        bindkey ";2D" beginning-of-line
        bindkey ";2C" end-of-line

        alias -g '...'='../..'
        alias -g '....'='../../..'
        alias -g '.....'='../../../..'

        alias -g 'svi'='sudo nvim -u /home/user/.config/nvim/init.lua'
        alias -g 'svim'='sudo nvim -u /home/user/.config/nvim/init.lua'
        alias -g 'snvim'='sudo nvim -u /home/user/.config/nvim/init.lua'

        alias 'c'='clear'
        alias 'pi'='cd ~/notes; pi'
        alias 'rb'='pwr reboot'
        alias 'off'='pwr off'
        alias 'fcount'='ls -1 | wc -l'

        export WD_CONFIG='/home/user/.config/nixos/home/resources/wd/config'
        export ZVM_SYSTEM_CLIPBOARD_ENABLED='true'
        export ZVM_CLIPBOARD_COPY_CMD='wl-copy'
        export ZVM_CLIPBOARD_PASTE_CMD='wl-paste -n'
        ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT

        # A func updating the current mode segment (used by starship).
        # Glyph comes from $ZVM_MODE for replace, otherwise from $KEYMAP
        # (raw ZLE state, always current even on unplanned transitions).
        function zvm_update_mode_segment() {
          local glyph
          case $ZVM_MODE in
            $ZVM_MODE_REPLACE) glyph='R';;
            *)
              case $KEYMAP in
                vicmd)  glyph='N';;
                visual) glyph='V';;
                *)      glyph='I';;
              esac;;
          esac
          export ZVM_MODE_SEGMENT=$glyph
        }

        # ZLE hook: fires on every keymap change, including unplanned ones
        # like Ctrl-C out of Normal mode (never hit zvm_select_vi_mode).
        function zvm_keymap_select_hook() {
          zvm_update_mode_segment
          zle reset-prompt
        }

        # Plugin hook: runs on every vi mode change zvm itself performs
        function zvm_after_select_vi_mode() {
          zvm_update_mode_segment
          zle reset-prompt
        }

        # Register the ZLE hook AFTER zvm init, otherwise zvm's own
        # zle-keymap-select widget setup would clobber it.
        function zvm_after_init() {
          add-zle-hook-widget zle-keymap-select zvm_keymap_select_hook
          zle -N self-insert url-quote-magic 
          zle -N bracketed-paste bracketed-paste-magic 
        }

        autoload -Uz add-zsh-hook add-zle-hook-widget url-quote-magic bracketed-paste-magic
        add-zsh-hook precmd zvm_update_mode_segment
      '';

      antidote = {
        enable = true;
        plugins = [
          ''
            ohmyzsh/ohmyzsh path:plugins/git
            ohmyzsh/ohmyzsh path:plugins/wd
            ohmyzsh/ohmyzsh path:plugins/history-substring-search
            ohmyzsh/ohmyzsh path:plugins/sudo
            ohmyzsh/ohmyzsh path:plugins/eza
            ohmyzsh/ohmyzsh path:plugins/fzf
            jeffreytse/zsh-vi-mode
          ''
        ];
      };

      syntaxHighlighting = {
        enable = true;
        styles = {
          "command" = "fg=15"; # Pure white
          "builtin" = "fg=15";
          "alias" = "fg=15";
          "function" = "fg=15";
          "program" = "fg=15";
          "unknown-token" = "fg=14"; # Darker
          "error" = "fg=14";
        };
      };
    };
  };
}
