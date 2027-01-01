# ~/.config/home-manager/modules/applicatins
{
  config,
  lib,
  ...
}: let
  cfg = config.modules.applications;
in {
  imports = [
    ./necessities
    ./fun
    ./media
    ./tools
  ];

  options.modules.applications = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.modules.enable;
      description = "Enable applications that aren't configured within a file and instead in the app itself";
    };
  };

  config.modules.applications = lib.genAttrs [
    "necessities"
    "fun"
    "media"
    "tools"
  ] (_: {enable = lib.mkDefault cfg.enable;});
}
