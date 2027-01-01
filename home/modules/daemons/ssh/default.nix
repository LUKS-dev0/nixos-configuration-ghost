{
  lib,
  config,
  ...
}: let
  cfg = config.modules.daemons.ssh;
in {
  options.modules.daemons.ssh = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable ssh";
    };
  };

  config = lib.mkIf cfg.enable {
    services.ssh-agent.enable = true;
  };
}
