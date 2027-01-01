{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.rofi-filebrowser;
in {
  options.scripts.rofi-filebrowser = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables a rofi script for my perfect filebrowser";
    };
  };

  config = lib.mkIf cfg.enable {
    # MUST be home.packages (or environment.systemPackages if in nixos system config)
    home.packages = [
      (pkgs.writeShellApplication {
        name = "rofi-filebrowser";
        runtimeInputs = with pkgs; [
          bash
          findutils
          coreutils
          rofi
          alacritty
          vlc
          gimp
          config.programs.nixvim.build.package
          file
        ];
        text = ''
          CURR_DIR="$(pwd)"

                showSelDir() {
                  local DIR="$1"
                  local EXIT_CODE=0

                  # Build entry list cleanly in one pass (dirs first, then files)
                  local ENTRIES
                  ENTRIES=$(
                    {
                      echo ".."
                      find "$DIR" -mindepth 1 -maxdepth 1 -type d ! -name '.*' | sort
                      find "$DIR" -mindepth 1 -maxdepth 1 -type d -name '.*'   | sort
                      find "$DIR" -mindepth 1 -maxdepth 1 -type f ! -name '.*' | sort
                      find "$DIR" -mindepth 1 -maxdepth 1 -type f -name '.*'   | sort
                    } |  awk -v HOME="$HOME" '{gsub("^"HOME, "~"); print}' |\
                         rofi -dmenu -i -p "BROWSE >" \
                         -kb-accept-custom "Alt+F12" -kb-custom-1 "Control+Return"
                  ) || EXIT_CODE="$?"

                  # Escape key pressed
                  [ -z "$ENTRIES" ] && return 0

                  # Handle '..' navigation
                  if [ "$ENTRIES" == ".." ]; then
                    ENTRIES="$(dirname "$DIR")"
                  fi

                  ENTRIES=$(echo "$ENTRIES" | awk -v HOME="$HOME" '{gsub("^""~", HOME); print}')
                  # Primary Action (Enter: Navigate if dir, Open if file)
                  if [ "$EXIT_CODE" -eq 0 ]; then
                    if [ -d "$ENTRIES" ]; then
                      showSelDir "$ENTRIES"
                    elif [ -f "$ENTRIES" ]; then
                      openFile "$ENTRIES"
                    fi
                  # Custom Action (Ctrl+Return: Terminal trigger)
                  elif [ "$EXIT_CODE" -eq 10 ]; then
                    if [ -f "$ENTRIES" ]; then
                      openFile "$ENTRIES"
                    else
                      alacritty --working-directory "''${ENTRIES:-$DIR}" &
                    fi
                  fi
                }

                openFile() {
                  local TARGET="$1"
                  local MIME
                  MIME="$(file -b --mime-type "$TARGET")"

                  case "$MIME" in
                    text/*)  alacritty -e nvim "$TARGET" ;;
                    image/*) gimp "$TARGET" ;;
                    audio/*) vlc "$TARGET" ;;
                    video/*) vlc "$TARGET" ;;
                    *)       alacritty --working-directory "$(dirname "$TARGET")" & ;;
                  esac
                }
                showSelDir "$CURR_DIR"
        '';
      })
    ];
  };
}
