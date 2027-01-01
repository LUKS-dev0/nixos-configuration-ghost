{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.hms;
in {
  options.scripts.hms = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable home-manager switching with the correct flake and git automation";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "hms";
        runtimeInputs = with pkgs; [
          coreutils
          bash
          git
        ];
        text = ''
          CONF_DIR="$HOME/.config/nixos"
          HOST="$(hostname -s)"

          home-manager switch --flake "$CONF_DIR"#user@"$HOST" -b backup

          echo ""
          echo "|====================================================================="
          echo "| Git Status:"
          echo ""

          git status -s

          echo ""
        '';
      })
    ];
  };
}
