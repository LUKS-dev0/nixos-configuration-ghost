{
  config,
  lib,
  ...
}: let
  cfg = config.sys.hardware.intel;
in {
  options.sys.hardware.intel = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable Intel integrated graphics driver (i915) and early KMS.";
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.graphics.enable = true;
    services.xserver.videoDrivers = ["intel"];
    boot.initrd.kernelModules = ["i915"];
    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
