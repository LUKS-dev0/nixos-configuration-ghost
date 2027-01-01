{
  config,
  lib,
  ...
}: let
  cfg = config.sys.desktop.flatpak;
in {
  options.sys.desktop.flatpak = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.sys.desktop.enable;
      description = "Enable Flatpak.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.flatpak = {
      enable = true;
    };
  };
}
