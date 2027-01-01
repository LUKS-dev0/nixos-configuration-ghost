{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.modules.terminal.osint;
in {
  imports = [
  ];

  options.modules.terminal.osint = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.modules.enable;
      description = "Toggle for all osint-related programs";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      maigret
      theharvester
      spider
      recon-ng
      exiftool
    ];
  };
}
