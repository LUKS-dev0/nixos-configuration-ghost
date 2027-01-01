{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.screenshot-slurp;
in {
  options.scripts.screenshot-slurp = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable screenshot-slurp script for manual region screenshots directly to a file";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "screenshot-slurp";
        runtimeInputs = with pkgs; [
          coreutils
          slurp
          grim
          wl-clipboard
        ];
        text = ''
          # Free-drag select a region and save it directly to a file

          # Ensure the Screenshots directory exists
          DIR="$HOME/Pictures/Screenshots"
          mkdir -p "$DIR"

          # Generate the filename with the current date/time
          FILE="$DIR/Screenshot_$(date +'%Y-%m-%d_%H:%M:%S').png"

          # Run slurp to get coordinates.
          # We save it to a variable first so if you press Escape to cancel, grim doesn't create an empty file.
          GEOM=$(slurp -b 000000aa -c ffffffdd -w 1 -d)

          # If GEOM is not empty, take the screenshot
          if [ -n "$GEOM" ]; then
            grim -g "$GEOM" - | tee "$FILE" | wl-copy --type image/png
          fi
        '';
      })
    ];
  };
}
