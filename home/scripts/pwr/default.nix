{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.pwr;
in {
  options.scripts.pwr = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable reboot/poweroff wrappers that wipe the clipboard (selections + cliphist history) first.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "pwr";
        runtimeInputs = with pkgs; [
          wl-clipboard
          cliphist
          systemd
        ];
        text = ''
          case "''${1:-}" in
            reboot|off|shutdown) ;;
            *)
              echo "usage: pwr <reboot|off>" >&2
              exit 1
              ;;
          esac

          # Clear live Wayland selections (regular + primary) and cliphist history.
          # wl-clipboard keeps copies in its own daemons, so kill them to prevent
          # re-offering cleared data, then wipe cliphist's on-disk history.
          pkill -f wl-paste 2>/dev/null || true
          pkill -f wl-copy 2>/dev/null || true
          wl-copy --clear 2>/dev/null || true
          wl-copy --primary --clear 2>/dev/null || true
          cliphist wipe 2>/dev/null || true

          case "$1" in
            reboot) exec systemctl reboot ;;
            *)      exec systemctl poweroff ;;
          esac
        '';
      })
    ];
  };
}
