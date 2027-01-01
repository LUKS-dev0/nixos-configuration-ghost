{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.applications.tools.gameDev;
in {
  options.modules.applications.tools.gameDev = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables applications used for Game Development";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      godot
    ];
  };
}
