{
  config,
  lib,
  ...
}: let
  cfg = config.modules.daemons;
in {
  imports = [
    ./clipboard
    ./udiskie
    ./mpd
    ./mpd-discord-rpc
    ./sillytavern
    ./ssh
    ./mako
  ];

  options.modules.daemons = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.modules.enable;
      description = "Enable daemons";
    };
  };

  config.modules.daemons = lib.genAttrs [
    "cliphist"
    "udiskie"
    "mpd"
    "mpd-discord-rpc"
    "ssh"
    "mako"
  ] (_: {enable = lib.mkDefault cfg.enable;});
}
