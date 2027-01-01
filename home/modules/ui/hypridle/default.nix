{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.modules.ui.hypridle;
in {
  options.modules.ui.hypridle = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables Hypridle idle management daemon.";
    };

    suspendOnIdle = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Suspend the system after extended idle (recommended for laptops).";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.brightnessctl];

    services.hypridle = {
      enable = true;

      settings = {
        general = {
          lock_cmd = "pidof hyprlock || hyprlock";
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = "hyprctl dispatch dpms on";
        };

        listener =
          [
            {
              timeout = if cfg.suspendOnIdle then 60 else 150;
              on-timeout = "brightnessctl -s set 15%";
              on-resume = "brightnessctl -r";
            }
            {
              timeout = if cfg.suspendOnIdle then 180 else 300;
              on-timeout = "loginctl lock-session";
            }
            {
              timeout = if cfg.suspendOnIdle then 240 else 330;
              on-timeout = "hyprctl dispatch dpms off";
              on-resume = "hyprctl dispatch dpms on";
            }
          ]
          ++ lib.optionals cfg.suspendOnIdle [
            {
              timeout = 300;
              on-timeout = "systemctl suspend";
            }
          ];
      };
    };
  };
}
