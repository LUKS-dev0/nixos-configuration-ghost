{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.terminal.alacritty;
in {
  options.modules.terminal.alacritty = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Alacritty";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.alacritty = {
      enable = true;

      settings = {
        # Window settings
        window = {
          startup_mode = "windowed";
          opacity = 0.98;
          blur = true;
        };

        # Font theming
        font = {
          size = 11.0;
          normal = {
            family = "Kode Mono";
            style = "Medium";
          };
          bold = {style = "Bold";};
          italic = {
            family = "JetBrainsMono Nerd Font";
            style = "Italic";
          };
          offset = {
            x = 0;
            y = 0;
          };
          glyph_offset = {
            x = 0;
            y = 0;
          };
          builtin_box_drawing = true;
        };

        # Cursor
        cursor = {
          style = {
            shape = "block"; # block | beam | underline
            blinking = "on"; # never | off | on | always
          };
          blink_interval = 550; # ms
          blink_timeout = 0; # 0 = never stop blinking
          unfocused_hollow = false;
          thickness = 0.2; # relative to cell width
        };

        selection = {
          save_to_clipboard = true; # copy on select
          semantic_escape_chars = ",│`|:\"' ()[]{}<>\t";
        };

        mouse.hide_when_typing = true;

        terminal = {
          shell = {program = "zsh";};
          osc52 = "copypaste"; # clipboard over SSH
        };
        env = {TERM = "alacritty";};

        # Color theming
        colors = {
          primary = {
            background = "#121212";
            foreground = "#dddddd";
          };

          cursor = {
            text = "#121212";
            cursor = "#e0e0e0";
          };

          selection = {
            text = "#121212";
            background = "#d4d4d4";
          };

          search = {
            matches = {
              foreground = "#121212";
              background = "#a0a0a0";
            };

            focused_match = {
              foreground = "#121212";
              background = "#ffffff";
            };
          };

          footer_bar = {
            foreground = "#e0e0e0";
            background = "#1e1e1e";
          };

          hints = {
            start = {
              foreground = "#121212";
              background = "#808080";
            };

            end = {
              foreground = "#121212";
              background = "#d4d4d4";
            };
          };

          normal = {
            black = "#121212"; # symlinks bg
            red = "#454545"; # write + symlinks fg + untracked git changes
            green = "#c0c0c0"; # executable + size + tracked git changes
            yellow = "#acacac"; # user + read
            blue = "#656565"; # Date + Dirs
            magenta = "#656565"; #warnings (nrs-t)
            cyan = "#a5a5a5"; # files
            white = "#e0e0e0"; # aerc select fg +
          };

          bright = {
            black = "#323232"; # Prediction
            red = "#ff00ff"; # Unused so far
            green = "#ffff00"; # Unused so far
            yellow = "#0000ff"; # Unused so far
            blue = "#222222"; # Aerc select bg
            magenta = "#ff0000"; # Unused so far
            cyan = "#545454"; # Wrong command/error
            white = "#ffffff"; # Correct command
          };
        };
      };
    };
  };
}
