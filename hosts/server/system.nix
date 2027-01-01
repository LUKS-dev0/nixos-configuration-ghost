{host, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../../system/modules
  ];

  networking.hostName = host.hostName;

  sys = {
    enable = true;

    base.enable = true;
    desktop.enable = false;
    gaming.enable = false;
    networking.enable = true;

    hardware.server.enable = true;

    services = {
      enable = true;
      virtualization.enable = false;
      networking = {
        enable = true;
        dhcp.enable = false;
        dns.enable = true;
        "reverse-proxy".enable = true;
      };
      "user-facing" = {
        enable = true;
        navidrome.enable = true;
        searxng.enable = false;
        vaultwarden.enable = true;
      };
    };
  };

  system.stateVersion = "26.05";
}
