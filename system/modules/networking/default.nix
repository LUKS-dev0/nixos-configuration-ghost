{
  config,
  lib,
  host,
  ...
}: let
  cfg = config.sys.networking;
  net = host.network or {ip = "dhcp";};
  isDhcp = (net.ip or "dhcp") == "dhcp";
  mkAtom = desc:
    lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = desc;
    };
in {
  options.sys.networking = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.sys.enable;
      description = "Enable networking configuration.";
    };

    networkManager.enable = mkAtom "Enable NetworkManager.";
    dhcp.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && isDhcp && !cfg.networkManager.enable;
      description = "Enable global DHCP (auto-enabled when host.network.ip == \"dhcp\" and NetworkManager is off).";
    };
    firewall.enable = mkAtom "Enable NixOS firewall.";
    ssh.enable = mkAtom "Enable OpenSSH server (key-only auth, port 22).";
    tailscale.enable = mkAtom "Enable Tailscale for remote SSH remote configuration.";

    dns = {
      enable = mkAtom "Configure custom DNS nameservers.";
      servers = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = net.dns or ["86.54.11.11" "86.54.11.211"];
        description = "DNS nameservers (default: DNS4EU Child Protection + Adblocking).";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      # Prevent router IPv6 RAs from clamping interface IPv6 MTU to 1280,
      # which breaks encapsulated Tailscale (~1360B) packets over IPv6.
      boot.kernel.sysctl = {
        "net.ipv6.conf.all.accept_ra_mtu" = 0;
        "net.ipv6.conf.default.accept_ra_mtu" = 0;
      };
    })

    (lib.mkIf cfg.networkManager.enable {
      networking.networkmanager.enable = true;
    })

    (lib.mkIf cfg.dhcp.enable {
      networking.useDHCP = lib.mkDefault true;
    })

    (lib.mkIf (cfg.enable && !isDhcp) {
      networking.useDHCP = false;
      networking.interfaces.${net.interface}.ipv4.addresses = [
        {
          address = net.ip;
          prefixLength = net.prefixLength or 16;
        }
      ];
      networking.defaultGateway = net.gateway;
    })

    (lib.mkIf cfg.firewall.enable {
      networking.firewall.enable = true;
    })

    (lib.mkIf cfg.dns.enable {
      networking.nameservers = cfg.dns.servers;
      # Short names (`music`, `server`, ...) expand to *.internal.lan.
      networking.search = ["internal.lan"];
      # Insert ahead of DHCP-provided servers (router) so the internal zone is
      # actually consulted first on NetworkManager hosts.
      networking.networkmanager.insertNameservers = cfg.dns.servers;
    })

    (lib.mkIf cfg.ssh.enable {
      services.openssh = {
        enable = true;
        settings = {
          UseDns = true;
          KbdInteractiveAuthentication = false;
          PasswordAuthentication = false;
          PermitRootLogin = "no";
          X11Forwarding = false;
          AllowUsers = ["user"];
          MaxAuthTries = 5;
        };
      };
      networking.firewall.allowedTCPPorts = [22];
    })

    (lib.mkIf cfg.tailscale.enable {
      services.tailscale.enable = true;
      networking.firewall.allowedUDPPorts = [41641];
      networking.firewall.trustedInterfaces = ["tailscale0"];
    })
  ];
}
