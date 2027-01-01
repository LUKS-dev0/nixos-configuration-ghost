{
  config,
  lib,
  ...
}: let
  cfg = config.sys.services.networking."reverse-proxy";
  pathCert = "/srv/certs/wildcard.internal.lan.crt";
  pathCertKey = "/srv/certs/wildcard.internal.lan.key";
in {
  options.sys.services.networking."reverse-proxy" = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable nginx reverse proxy for user-facing services.";
    };
  };
  config = lib.mkMerge [
    (lib.mkIf (cfg.enable && config.sys.services."user-facing".enable && config.sys.services.enable) {
      networking.firewall.allowedTCPPorts = [80 443];

      services.nginx = {
        enable = true;

        virtualHosts = lib.mapAttrs' (name: d:
          lib.nameValuePair "${d.subdomain}.internal.lan" {
            forceSSL = true;
            sslCertificate = pathCert;
            sslCertificateKey = pathCertKey;
            locations."/" = {
              proxyPass = "http://${d.upstream}:${toString d.port}";
              proxyWebsockets = d.websockets;
              recommendedProxySettings = true;
            };
          })
        config.sys.services.declarations;
      };
    })
  ];
}
