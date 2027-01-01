{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.terminal.beets;
in {
  options.modules.terminal.beets = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable beets (music library manager) with fetchart and Artist/Album layout";
    };
    library = lib.mkOption {
      type = lib.types.str;
      default = "/home/user/Music";
      description = "Directory beets imports into and organizes";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.beets = {
      enable = true;
      settings = {
        directory = cfg.library;
        # musicbrainz is required in beets 2.x for autotagging (no longer a built-in);
        # without it every import silently finds 0 candidates
        plugins = ["fetchart" "permissions" "musicbrainz" "mbsync"];
        # Populate genres from MusicBrainz (release + release-group tags, vote-ranked).
        # Last.fm-based lastgenre is dead: its API endpoints now require a Pro key.
        musicbrainz.genres = true;
        # fetchart writes covers as 0600 tempfiles; permissions fixes them for navidrome
        permissions = {
          file = "644";
          dir = "755";
        };
        import = {
          quiet = true;
          # Don't trust-be-import unmatched albums; skip them and log it
          quiet_fallback = "skip";
          # Split flat directories into album tasks by artist/album tags; otherwise
          # a whole dir of downloaded tracks is matched as one album and skipped
          group_albums = true;
          move = true;
          log = "/home/user/.local/state/beets/import.log";
        };
        # Quiet mode only auto-applies "strong" recommendations. Default
        # strong_rec_thresh is 0.04 and max_rec caps missing/unmatched-track
        # penalties at "medium", so YouTube playlists missing even one track
        # (or with shuffled order) always fall through to quiet_fallback=skip.
        match = {
          strong_rec_thresh = 0.15;
          max_rec = {
            missing_tracks = "strong";
            unmatched_tracks = "strong";
          };
        };
        paths = {
          # X-YY naming: X = disc number, YY = track number (padded)
          default = "$albumartist/$album%aunique{}/$disc-$track $title";
          comp = "Compilations/$album%aunique{}/$disc-$track $title";
          # Singleton imports file by real album; true singles are reclassified
          # to album "Singles" by MusicDownload and --move re-paths them here.
          singleton = "$albumartist/$album%aunique{}/$disc-$track $title";
        };
        fetchart = {
          cautious = true;
          cover_art = "front";
          enforce_kind = true;
        };
      };
    };
  };
}
