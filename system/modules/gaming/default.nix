{
  config,
  lib,
  ...
}: let
  cfg = config.sys.gaming;
  mkAtom = desc:
    lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = desc;
    };
in {
  options.sys.gaming = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.sys.enable;
      description = "Enable gaming system configuration.";
    };

    graphics.enable = mkAtom "Enable hardware graphics with 32-bit support.";
    steam.enable = mkAtom "Enable Steam with firewall rules.";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.graphics.enable {
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };
    })

    (lib.mkIf cfg.steam.enable {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };
    })
  ];
}
