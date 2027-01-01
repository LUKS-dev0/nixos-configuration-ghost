{
  lib,
  config,
  host,
  ...
}: let
  cfg = config.modules.ui.hyprpaper;
in {
  options.modules.ui.hyprpaper = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables Hyprpaper for pretty wallpapers";
    };
  };

  config = lib.mkIf cfg.enable {
    services.hyprpaper = {
      enable = true;

      settings = {
        preload = lib.unique (map (m: m.wallpaper) host.monitors);

        wallpaper = map (m: {
          monitor = m.name;
          path = m.wallpaper;
          fit_mode = m.fitMode or "cover";
        }) host.monitors;
      };
    };
  };
}
