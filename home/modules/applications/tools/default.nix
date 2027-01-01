{
  lib,
  config,
  ...
}: let
  cfg = config.modules.applications.tools;
in {
  imports = [
    ./graphics
    ./gameDev
    ./general
  ];

  options.modules.applications.tools = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable tools (God's Eye View, etc...)";
    };
  };

  config = lib.mkIf cfg.enable {};
}
