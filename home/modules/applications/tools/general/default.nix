{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.applications.tools.general;
in {
  options.modules.applications.tools.general = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables general-declaration packages";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      libreoffice
    ];
  };
}
