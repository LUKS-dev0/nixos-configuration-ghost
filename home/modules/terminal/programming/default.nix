{lib, ...}: let
in {
  options.modules.terminal.programming = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables all programming extensions";
    };
  };

  imports = [
    ./c
    ./asm
  ];
}
