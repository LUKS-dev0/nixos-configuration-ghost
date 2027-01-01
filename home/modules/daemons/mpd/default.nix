{
  lib,
  config,
  ...
}: let
  cfg = config.modules.daemons.mpd;
in {
  options.modules.daemons.mpd = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable MPD";
    };
  };

  config = lib.mkIf cfg.enable {
    services.mpd = {
      enable = true;
      musicDirectory = "/home/user/Music";

      extraConfig = ''
        audio_output {
        type "pipewire"
        name "My PipeWire Output"
        }
      '';
    };
  };
}
