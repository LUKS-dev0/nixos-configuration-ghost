# SillyTavern (LLM frontend) as a systemd user service.
# Runs in global mode (nixpkgs package forces it): config lives in
# ~/.local/share/SillyTavern/config.yaml, user data in ~/.local/share/SillyTavern/data.
# The config file is seeded once via activation — after that ST owns it and
# rewrites it on upgrades, so we never overwrite user edits.
{ pkgs, lib, config, ... }:
let
  cfg = config.modules.daemons.sillytavern;
  stStateDir = "${config.home.homeDirectory}/.local/share/SillyTavern";

  # Minimal config.yaml — missing keys are auto-merged from ST's defaults on
  # every startup, so only what we want to pin is listed here.
  stConfig = pkgs.writeText "sillytavern-config.yaml" ''
    # Managed by home-manager (seeded once, then owned by SillyTavern).
    # SillyTavern merges missing keys from its defaults on every startup.
    listen: false           # localhost only
    port: ${toString cfg.port}
    whitelistMode: true
    whitelist:
      - ::1
      - 127.0.0.1
    basicAuthMode: false
    browserLaunch:
      enabled: false
    autorun: false
    enablePlugins: false
  '';
in
{
  options.modules.daemons.sillytavern = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable SillyTavern as a systemd user service";
    };
    port = lib.mkOption {
      type = lib.types.port;
      default = 8000;
      description = "Port SillyTavern listens on";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      sillytavern
    ];

    # Seed the config file only if it doesn't exist yet (ST rewrites it at
    # runtime/upgrades, so it must stay user-owned, not a read-only symlink).
    home.activation.sillytavernSeedConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -f "${stStateDir}/config.yaml" ]; then
        $DRY_RUN_CMD mkdir -p ${lib.escapeShellArg stStateDir}
        $DRY_RUN_CMD install -m 644 ${stConfig} ${lib.escapeShellArg stStateDir + "/config.yaml"}
      fi
    '';

    systemd.user.services.sillytavern = {
      Unit = {
        Description = "SillyTavern LLM frontend";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        ExecStart = "${pkgs.sillytavern}/bin/sillytavern --port ${toString cfg.port}";
        Restart = "on-failure";
        RestartSec = 5;
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
