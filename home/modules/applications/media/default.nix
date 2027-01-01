{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.applications.media;
in {
  options.modules.applications.media = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable media applications (music streaming clients, etc...)";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      feishin # Electron desktop client for Navidrome
      pkgs.mpv
    ];
    home.sessionVariables.MPV_PATH = "${pkgs.mpv}/bin/mpv";
  };
}
