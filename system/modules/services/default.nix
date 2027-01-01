{
  config,
  lib,
  host,
  ...
}: {
  imports = [
    ./virtualization
    ./user-facing
    ./networking
  ];

  options.sys.services = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable system services (AI, SearXNG, virtualization, Vaultwarden).";
    };
  };

  options.sys.services.declarations = lib.mkOption {
    default = {};
    description = "Declaration of services served under a reverse-proxy + a DNS record.";
    type = lib.types.attrsOf (lib.types.submodule {
      options = {
        subdomain = lib.mkOption {type = lib.types.str;};
        port = lib.mkOption {type = lib.types.port;};
        upstream = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1";
        };
        websockets = lib.mkOption {
          type = lib.types.bool;
          default = true;
        };
      };
    });
  };

  config.sys.services.declarations = host.services or {};
}
