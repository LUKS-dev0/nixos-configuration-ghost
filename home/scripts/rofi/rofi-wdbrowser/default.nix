{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.rofi-wdbrowser;
in {
  options.scripts.rofi-wdbrowser = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables a rofi script for a wd browser";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "rofi-wdbrowser";
        runtimeInputs = with pkgs; [
          bash
          coreutils
          rofi
          zsh
          pkgs.zsh-wd
          alacritty
        ];
        text = ''
          CURR_DIR=$(pwd)

          # Getting the selected dir, and differing exit codes
          showSelDir() {
            # Pre-setting EXIT_CODE to be 0, because of NixOS again
            EXIT_CODE=0

            WARPS="$(cat "$HOME"/.config/nixos/home/resources/wd/config)"
            SEL_DIR=$(
              echo "$WARPS" |  awk '{gsub(/:.*/, ""); print }' | sort |\
              rofi -dmenu -i -p "WARP >" \
              -kb-accept-custom "Alt+F12" -kb-custom-1 "Control+Return"

            # Gets the exit code of the last command, piped due to -e in NixOS
            ) || EXIT_CODE="$?"

            # Edge case: User hits Escape
            if [ -z "$SEL_DIR" ]; then
              return 0;
            fi

            SEL_DIR="$(echo "$WARPS" | awk -F ':' -v key="$SEL_DIR" '$1 == key { print $2 }')"

            # Parsing the SEL_DIR back into full paths
            SEL_DIR=$(echo "$SEL_DIR" |\
              awk '{gsub(/^.*-> /, ""); print }' |\
              awk -v HOME="$HOME" '{gsub("^""~", HOME); print}')

            CURR_DIR="$SEL_DIR"
              echo "$CURR_DIR"
            if [ "$EXIT_CODE" -eq 10 ] || [ "$EXIT_CODE" -eq 0 ]; then
                alacritty --working-directory "''${CURR_DIR:-$1}" &
            fi
          }

          showSelDir "$CURR_DIR"
        '';
      })
    ];
  };
}
