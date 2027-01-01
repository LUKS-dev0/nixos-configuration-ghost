{
  config,
  lib,
  ...
}: {
  imports = [
    ./dns
    ./dhcp
    ./reverse-proxy
  ];

  options.sys.services.networking = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable networking stuff (dns, dhcp, reverse-proxy, etc...)";
    };
  };
}
