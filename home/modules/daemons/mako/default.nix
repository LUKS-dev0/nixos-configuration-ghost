{
  lib,
  config,
  ...
}: let
  cfg = config.modules.daemons.mako;
in {
  options.modules.daemons.mako = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable mako";
    };
  };

  config = lib.mkIf cfg.enable {
    services.mako = {
      enable = true;

      #TODO: Style better
      settings = {
        actions = true;
        anchor = "top-right";
        background-color = "#141414e0";
        border-color = "#efefef";
        border-radius = 0;
        default-timeout = 8000;
        font = "monospace 10";
        height = 500;
        icons = true;
        ignore-timeout = false;
        layer = "top";
        margin = 15;
        markup = true;
        width = 350;
      };
    };
  };
}
