{host, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../../system/modules
  ];

  networking.hostName = host.hostName;

  sys = {
    enable = true;

    base.enable = true;
    desktop.enable = true;
    gaming.enable = false;
    networking.enable = true;

    hardware = {
      intel.enable = true;
      laptop.enable = true;
    };

    services = {
      enable = false;
      virtualization.enable = false;
      "user-facing" = {
        ai.enable = false;
        searxng.enable = false;
        navidrome.enable = false;
      };
    };
  };

  system.stateVersion = "26.05";
}
