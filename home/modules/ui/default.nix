{
  config,
  lib,
  ...
}: let
  cfg = config.modules.ui;
in {
  imports = [
    ./hyprland
    ./hypridle
    ./hyprlock
    ./hyprpaper
    ./waybar
    ./rofi
    ./activate-linux
    ./cursor
    ./icons-fonts
  ];

  options.modules.ui = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.modules.enable;
      description = "Enables all the UI/Desktop Env stuff";
    };
  };

  config.modules.ui = lib.genAttrs [
    "hyprland"
    "hypridle"
    "hyprlock"
    "hyprpaper"
    "waybar"
    "rofi"
    "activate-linux"
    "cursor"
    "icons-fonts"
  ] (_: {enable = lib.mkDefault cfg.enable;});
}
