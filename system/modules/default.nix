{lib, ...}: {
  imports = [
    ./base
    ./desktop
    ./gaming
    ./hardware
    ./networking
    ./services
  ];

  options.sys = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Master toggle for all NixOS system modules.";
    };
  };
}
