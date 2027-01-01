{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.nrs;
in {
  options.scripts.nrs = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable NixOS rebuild wrapper that targets the current host's flake output.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "nrs";
        runtimeInputs = with pkgs; [
          coreutils
          bash
          git
          hostname
        ];
        text = ''
          CONF_DIR="$HOME/.config/nixos"
          HOST="$(hostname -s)"
          ACTION="''${1:-switch}"

          cd "$CONF_DIR" || exit 1

          sudo nixos-rebuild "$ACTION" --flake "$CONF_DIR"#"$HOST" "''${@:2}"

          echo ""
          echo "|===================================================================="
          echo "| Git Status:"
          echo ""

          git status -s

          echo ""
        '';
      })
    ];
  };
}
