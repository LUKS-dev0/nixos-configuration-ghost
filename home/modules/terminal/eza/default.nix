{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.modules.terminal.eza;
in {
  options.modules.terminal.eza = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable eza";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.eza = {
      enable = true;
      git = true;
      enableZshIntegration = true;
      icons = "always";

      extraOptions = [
        "--group-directories-first"
        "--header"
        "--binary"
        "--mounts"
        "--time-style=relative"
        "--smart-group"
        "--short-nix"
      ];
    };
  };
}
