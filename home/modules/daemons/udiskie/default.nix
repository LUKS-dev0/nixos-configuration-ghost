{  lib, config, ... }:
let
  cfg = config.modules.daemons.udiskie;
in
{
  options.modules.daemons.udiskie = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Udiskie (auto-mount flash drives)";
    };
  };

  config = lib.mkIf cfg.enable {
  services.udiskie = {
    enable = true;
    
    # Enable system tray icon (optional)
    tray = "auto";

    # Additional options passed to udiskie
    settings = {
      program_options = {
        udisks_version = 2;
      };
    };
  };
  };
}
