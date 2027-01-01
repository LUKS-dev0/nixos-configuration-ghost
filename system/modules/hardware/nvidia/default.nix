{
  config,
  lib,
  ...
}: let
  cfg = config.sys.hardware.nvidia;
in {
  options.sys.hardware.nvidia = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable NVIDIA dedicated GPU driver and Wayland/Hyprland integration.";
    };

    open = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Use the open-source NVIDIA kernel module (supported on Turing/GTX 16xx and newer).";
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.graphics.enable = true;

    services.xserver.videoDrivers = ["nvidia"];

    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement = {
        enable = true;
        finegrained = false;
      };
      open = cfg.open;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };

    environment.sessionVariables = lib.mkIf config.sys.desktop.hyprland.enable {
      LIBVA_DRIVER_NAME = "nvidia";
      GBM_BACKEND = "nvidia-drm";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      NIXOS_OZONE_WL = "1";
    };
  };
}
