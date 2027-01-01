{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.modules.terminal.programming.asm;
in {
  options.modules.terminal.programming.asm = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables all the tools needed to make programs in C";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      nasm
      binutils
      gdb
      strace
      ltrace
    ];
  };
}
