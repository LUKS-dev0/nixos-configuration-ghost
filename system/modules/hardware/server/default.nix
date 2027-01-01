{
  config,
  lib,
  ...
}: let
  cfg = config.sys.hardware.server;
  mkAtom = desc:
    lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = desc;
    };
in {
  options.sys.hardware.server = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable headless server hardware and power defaults.";
    };

    noSleep.enable = mkAtom "Prevent the server from sleeping, suspending, or hibernating.";
    thermald.enable = mkAtom "Enable Intel thermald daemon.";
    powertop.enable = mkAtom "Enable powertop auto-tuning on boot for lower idle power draw.";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.noSleep.enable {
      systemd.targets = {
        sleep.enable = false;
        suspend.enable = false;
        hibernate.enable = false;
        hybrid-sleep.enable = false;
      };
    })

    (lib.mkIf cfg.thermald.enable {
      services.thermald.enable = true;
    })

    (lib.mkIf cfg.powertop.enable {
      powerManagement.powertop.enable = true;
    })
  ];
}
