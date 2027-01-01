{
  lib,
  config,
  ...
}: let
  cfg = config.modules.ui.wofi;
in {
  options.modules.ui.wofi = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Wofi to run programs/show clipboard history";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.wofi = {
      enable = true;
    };
  };
}
