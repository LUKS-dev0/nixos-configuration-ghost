{lib, ...}
: {
  imports = [
    ./ui
    ./daemons
    ./terminal
    ./applications
  ];

  options.modules = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Toggle for all modules";
    };
  };
}
