{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.terminal.simple;
in {
  options.modules.terminal.simple = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable terminal programs without confs";
    };
  };

  imports = [./osint];

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      yt-dlp
      tree
      fetch
      mpc
      protonmail-bridge
      gnupg
      pass
      fzf
      zip
      unzip
      ripgrep
      fd
      ast-grep
      ripgrep-all
      jq
      yq-go
      killall
      binwalk
      libnotify
      dnsutils
      sqlite
      openssl
    ];

    programs.fzf = {
      enableZshIntegration = true;
      tmux.enableShellIntegration = true;
    };

    systemd.user.services = {
      protonmail-bridge = {
        Unit = {
          Description = "Proton Mail Bridge daemon";
          After = ["network-online.target"];
          Wants = ["network-online.target"];
        };
        Service = {
          ExecStart = "${pkgs.protonmail-bridge}/bin/protonmail-bridge --noninteractive";
          Restart = "on-failure";
          RestartSec = 5;
        };
        Install = {WantedBy = ["default.target"];};
      };
    };
  };
}
