{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.modules.applications.necessities;
in {
  options.modules.applications.necessities = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable the necessities (Discord, Browser, etc..)";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      discord
      librewolf
      chromium
      pavucontrol
      flatpak
      vlc
      easyeffects
    ];
  };
}
