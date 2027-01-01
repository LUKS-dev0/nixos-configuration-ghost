{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.modules.ui.activate-linux;
in {
  options.modules.ui.activate-linux = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable activate-linux watermark";
    };
  };
  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      activate-linux
    ];
  };
}
