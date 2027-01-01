{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.sys.services."user-facing".navidrome;
in {
  options.sys.services."user-facing".navidrome = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the system service Navidrome.";
    };
  };

  config = lib.mkIf (cfg.enable && config.sys.services."user-facing".enable && config.sys.services.enable) {
    systemd.tmpfiles.rules = [
      "d /srv/music 2775 user navidrome -"
      "a+ /srv/music - - - - default:group:navidrome:r-x"
    ];
    services.navidrome = {
      enable = true;
      openFirewall = true;

      withPlugins = p: [
        p.audiomuseai
        p.apple-music
        p.listenbrainz-daily-playlist
        p.lyrics-plugin
      ];
      # Uses the plugin when there are no local lyrics
      settings = {
        LyricsPriority = ".ttml,.yaml,.yml,.elrc,.lrc,.srt,.txt,embedded,nd-lyrics";
        MusicFolder = "/srv/music";
        Address = "127.0.0.1";
        Port = 4533;
        CoverArtPriority = "cover.*, folder.*, front.*, embedded, external";
      };
    };
  };
}
