{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.workout;
in {
  options.scripts.workout = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables the `workout` wrapper that starts a dated session log in ~/notes/workout.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "workout";
        runtimeInputs = with pkgs; [
          bash
          coreutils
          gnused
        ];
        text = ''
          SCRIPT="$HOME/Nixa/workout/new-session.sh"
          if [ ! -x "$SCRIPT" ]; then
            echo "workout: missing $SCRIPT" >&2
            exit 1
          fi
          exec "$SCRIPT" "$@"
        '';
      })
    ];
  };
}
