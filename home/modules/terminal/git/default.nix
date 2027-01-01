{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.modules.terminal.git;
in {
  options.modules.terminal.git = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Git";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.git = {
      enable = true;

      signing = let
        # signing keys (not auth keys) of every machine, so commits signed on
        # any host verify locally everywhere
        signingKeys = import ../../../../system/resources/signing-keys.nix;
        mkEntry = k: "user@example.com " + lib.concatStringsSep " " (lib.take 2 (lib.splitString " " k));
      in {
        format = "ssh";
        signByDefault = true;
        key = "~/.ssh/id_ed25519_sign.pub";
        allowedSigners = lib.concatStringsSep "\n" (lib.mapAttrsToList (_: mkEntry) signingKeys);
      };

      settings = {
        user = {
          name = "user";
          email = "user@example.com";
        };
        init.defaultBranch = "master";
        pull.ff = "only";
      };
    };
    services.ssh-agent.enable = true;
  };
}
