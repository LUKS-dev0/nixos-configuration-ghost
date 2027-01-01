{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.applications.tools.networking;
in {
  options.modules.applications.tools.networking = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables networking-declaration packages";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      wireshark
      wireshark-cli
    ];
  };
}
