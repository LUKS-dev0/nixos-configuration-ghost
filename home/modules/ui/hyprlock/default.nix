{
  config,
  lib,
  ...
}: let
  cfg = config.modules.ui.hyprlock;
in {
  options.modules.ui.hyprlock = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables Hyprlock (umbra monochrome theme).";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.hyprlock = {
      enable = true;

      settings = {
        general = {
          disable_loading_bar = true;
          hide_cursor = true;
          no_fade_in = true;
          no_fade_out = true;
        };

        background = [
          {
            monitor = "";
            color = "rgb(0, 0, 0)";
          }
        ];

        label = [
          {
            monitor = "";
            text = "$TIME";
            color = "rgb(255, 255, 255)";
            font_size = 64;
            font_family = "Kode Mono";
            position = "0, 90";
            halign = "center";
            valign = "center";
          }
          {
            monitor = "";
            text = ''cmd[update:60000] date +"%Y-%m-%d"'';
            color = "rgb(136, 136, 136)";
            font_size = 16;
            font_family = "Kode Mono";
            position = "0, 25";
            halign = "center";
            valign = "center";
          }
        ];

        input-field = [
          {
            monitor = "";
            size = "280, 44";
            outline_thickness = 2;
            dots_size = 0.22;
            dots_spacing = 0.35;
            dots_center = true;
            outer_color = "rgb(255, 255, 255)";
            inner_color = "rgb(17, 17, 17)";
            font_color = "rgb(255, 255, 255)";
            check_color = "rgb(170, 170, 170)";
            fail_color = "rgb(255, 255, 255)";
            fade_on_empty = false;
            font_family = "Kode Mono";
            placeholder_text = "<i>PASS ></i>";
            fail_text = "<i>DENIED ($ATTEMPTS)</i>";
            rounding = 0;
            position = "0, -45";
            halign = "center";
            valign = "center";
          }
        ];
      };
    };
  };
}
