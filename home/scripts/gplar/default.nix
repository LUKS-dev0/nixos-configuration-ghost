{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.gplar;
in {
  options.scripts.gplar = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable wrapper that pulls the current branch from every configured git remote.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "gplar";
        runtimeInputs = with pkgs; [
          coreutils
          git
          gawk
        ];
        text = ''
          BRANCH="$(git branch --show-current)" || exit 1

          if [ -z "$BRANCH" ]; then
            echo "Not on a branch (detached HEAD?) — nothing to pull." >&2
            exit 1
          fi

          git remote | awk '{print $1}' | sort -u | xargs -I{} git pull {} "$BRANCH" "$@"
        '';
      })
    ];
  };
}
