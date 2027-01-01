{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.applications.tools.graphics;
in {
  options.modules.applications.tools.graphics = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables graphics-declaration packages";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      gimp
      freecad
      blender
      obs-studio
      prusa-slicer
    ];
  };
}
