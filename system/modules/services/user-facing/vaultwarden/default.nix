{
  config,
  lib,
  ...
}: let
  cfg = config.sys.services."user-facing".vaultwarden;
in {
  options.sys.services."user-facing".vaultwarden = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the system service Vaultwarden.";
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = ''
        Optional systemd environment file for secrets (e.g. ADMIN_TOKEN,
        SMTP_PASSWORD). Kept out of the Nix store — create it by hand on the
        host (see https://github.com/dani-garcia/vaultwarden/wiki/Enabling-admin-page).
      '';
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.enable && config.sys.services."user-facing".enable && config.sys.services.enable) {
      services.vaultwarden = {
        enable = true;
        # SQLite (module default). DOMAIN / configureNginx left unset:
        # there is no TLS cert for *.internal.lan yet, and `domain` would
        # force DOMAIN=https://… while serving plain HTTP. Bind directly
        # like navidrome until a reverse proxy + cert land.
        config = {
          SIGNUPS_ALLOWED = false;
          ROCKET_ADDRESS = "0.0.0.0";
          ROCKET_PORT = 8222;
        };
      };

      networking.firewall.allowedTCPPorts = [8222];
    })

    (lib.mkIf (cfg.enable && cfg.environmentFile != null && config.sys.services."user-facing".enable && config.sys.services.enable) {
      services.vaultwarden.environmentFile = cfg.environmentFile;
    })
  ];
}
