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
    gaming.enable = true;
    networking.enable = true;

    hardware.amd.enable = true;

    services = {
      enable = true;
      "user-facing" = {
        enable = true;
        ai = {
          enable = true;
          llamaServer.enable = true;
        };
        searxng.enable = true;
      };
    };
  };

  system.stateVersion = "26.05";
}
