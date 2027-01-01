{
  config,
  lib,
  ...
}: let
  cfg = config.modules.terminal.ssh;
in {
  options.modules.terminal.ssh = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable SSH and SSH-agent";
    };
  };
  config = lib.mkIf cfg.enable {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "codeberg.org" = {
          HostName = "codeberg.org";
          IdentityFile = "~/.ssh/id_ed25519";
          AddKeysToAgent = "yes";
        };
        "github.com" = {
          HostName = "github.com";
          IdentityFile = "~/.ssh/id_ed25519";
          AddKeysToAgent = "yes";
        };

        "*" = {
          ForwardAgent = false;
          Compression = false;

          HashKnownHosts = false;
          UserKnownHostsFile = "~/.ssh/known_hosts";

          ControlMaster = "auto";
          ControlPersist = "30m";
          ControlPath = "~/.ssh/master-%r@%n:%p";

          ServerAliveInterval = 60;
          ServerAliveCountMax = 5;
        };
      };
    };
    # Background agent
  };
}
