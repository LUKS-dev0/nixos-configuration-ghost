{
  config,
  lib,
  pkgs,
  hosts,
  ...
}: let
  cfg = config.sys.services.networking.dns;

  # Every host with a static IP becomes a internal.lan A record.
  staticHosts = lib.filterAttrs (_: h: (h.network.ip or "dhcp") != "dhcp") hosts;
  localData =
    lib.mapAttrsToList (
      name: h: ''"${name}.internal.lan. 86400 IN A ${h.network.ip}"''
    )
    staticHosts;

  # Every service declared on a static-IP host gets its own A record pointing
  # at that host. Services on DHCP hosts have no stable address to point at.
  serviceData = lib.concatLists (
    lib.mapAttrsToList (
      _name: h:
        lib.mapAttrsToList (
          _: d: ''"${d.subdomain}.internal.lan. 86400 IN A ${h.network.ip}"''
        )
        (h.services or {})
    )
    staticHosts
  );
in {
  options.sys.services.networking.dns = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the DNS service Unbound.";
    };
  };

  config = lib.mkIf (cfg.enable && config.sys.services.networking.enable && config.sys.services.enable) {
    networking.firewall.allowedUDPPorts = [53];
    networking.firewall.allowedTCPPorts = [53];
    services.unbound = {
      enable = true;

      settings = {
        server = {
          interface = [
            "192.168.30.2@53"
            "127.0.0.1@53"
          ];
          access-control = [
            "192.168.10.0/24 allow" # management
            "192.168.20.0/24 allow" # networking / AP / switch
            "192.168.30.0/24 allow" # servers / router
            "192.168.40.0/24 allow" # users
            "192.168.50.0/24 allow" # guests
            "127.0.0.0/8 allow"
          ];

          do-ip6 = false;

          local-zone = ["internal.lan. static"];
          local-data = localData ++ serviceData;

          cache-max-ttl = 86400;
          prefetch = true;
          prefetch-key = true;

          tls-cert-bundle = "/etc/ssl/certs/ca-certificates.crt";
        };

        forward-zone = [
          {
            name = ".";
            forward-first = true;
            forward-tls-upstream = true;
            # Keep all forwarders unfiltered/consistent: Unbound races them,
            # so a filtering resolver's NXDOMAIN can override valid answers.
            forward-addr = [
              "1.1.1.1@853#cloudflare-dns.com"
              "1.0.0.1@853#cloudflare-dns.com"

              "193.17.47.1@853#odvr.nic.cz"
              "185.43.135.1@853#odvr.nic.cz"

              "86.54.11.100@853#unfiltered.joindns4.eu"
              "86.54.11.200@853#unfiltered.joindns4.eu"
            ];
          }
        ];
      };
    };
  };
}
