{
  config,
  lib,
  pkgs,
  host,
  ...
}: let
  cfg = config.sys.services.networking.dhcp;
in {
  options.sys.services.networking.dhcp = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enables the DHCP service for the server";
    };
  };

  config = lib.mkIf (cfg.enable && config.sys.services.networking.enable && config.sys.services.enable) {
    services.kea = {
      dhcp4 = {
        enable = true;
        settings = {
          valid-lifetime = 57600; # 100%
          min-valid-lifetime = 3600; # 1/16%
          max-valid-lifetime = 86400; # 133.33%
          rebind-timer = 50400; # 87.5%
          renew-timer = 28800; # 50%

          lease-database = {
            type = "memfile";
            persist = true;
            name = "/var/lib/kea/kea-leases4.csv";
            lfc-interval = 3600;
          };

          expired-leases-processing = {
            reclaim-timer-wait-time = 10;
            max-reclaim-leases = 1000;
            max-reclaim-time = 250;
          };

          interfaces-config = {
            interfaces = ["enp1s0"];
            re-detect = true; # Re-detect interfaces at every reconfiguration
            dhcp-socket-type = "raw";
            service-sockets-require-all = true; # Without this, runs but with quiet failures
            service-sockets-max-retries = 6; # ~30s total with default 5s wait, should prevent it launching before the interface
            service-sockets-retry-wait-time = 5000;
          };

          subnet4 = [
            {
              id = 1;
              subnet = "192.168.0.0/16";
              interface = "enp1s0";
              pools = [{pool = "192.168.10.0 - 192.168.10.255";}]; # 20.x reserved for statics
              option-data = [
                {
                  name = "routers";
                  data = "192.168.0.1";
                }
                {
                  name = "domain-name-servers";
                  # Kea: option data is always a string, even for array options
                  data = "192.168.20.1";
                }
                {
                  name = "domain-name";
                  data = "internal.lan";
                }
                {
                  name = "domain-search";
                  data = "internal.lan";
                }
              ];
            }
          ];
        };
      };
    };
  };
}
