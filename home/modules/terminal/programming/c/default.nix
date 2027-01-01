{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.modules.terminal.programming.c;
in {
  options.modules.terminal.programming.c = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables all the tools needed to make programs in C";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      pkgs.gcc
      pkgs.gdb
      pkgs.gnumake
      pkgs.valgrind
      pkgs.readline
    ];
  };
}
