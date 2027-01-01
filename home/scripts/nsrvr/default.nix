{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.nsrvr;
in {
  options.scripts.nsrvr = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable server update wrapper: pull the config repo, then NixOS-rebuild the current host (no home-manager step).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "nsrvr";
        runtimeInputs = with pkgs; [
          coreutils
          bash
          git
        ];
        text = ''
          CONF_DIR="$HOME/.config/nixos"

          cd "$CONF_DIR" || exit 1

          gplar --ff-only || exit 1

          nrs "$@"
          hms
        '';
      })
    ];
  };
}
