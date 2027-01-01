{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.gpsar;
in {
  options.scripts.gpsar = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable wrapper that pushes the current branch to every configured git remote.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "gpsar";
        runtimeInputs = with pkgs; [
          coreutils
          git
          gawk
        ];
        text = ''
          BRANCH="$(git branch --show-current)" || exit 1

          if [ -z "$BRANCH" ]; then
            echo "Not on a branch (detached HEAD?) — nothing to push." >&2
            exit 1
          fi

          git remote | awk '{print $1}' | sort -u | xargs -I{} git push {} "$BRANCH" "$@"
        '';
      })
    ];
  };
}
