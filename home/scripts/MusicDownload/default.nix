{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.scripts.MusicDownload;
in {
  options.scripts.MusicDownload = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables a script made for downloading music in the .opus format";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "MusicDownload";
        # SC2016: beets format strings ($title, $id) are intentionally single-quoted
        excludeShellChecks = ["SC2016"];
        runtimeInputs = with pkgs; [
          bash
          yt-dlp
          coreutils
          util-linux
          gnugrep
          gnused
          ffmpeg
          beets
          nodejs
          deno
          python314Packages.bgutil-ytdlp-pot-provider
        ];
        runtimeEnv = {
          # yt-dlp (python3.14) must be able to import the bgutil PO Token plugin
          PYTHONPATH = "${pkgs.python314Packages.bgutil-ytdlp-pot-provider}/${pkgs.python3.sitePackages}";
        };
        text = ''
          DOWNLOAD_DIR=""
          COOKIES="$HOME/.cache/www.youtube.com_cookies.txt"

          if [[ "''${1:-}" == "-d" || "''${1:-}" == "--directory" ]]; then
            if [[ $# -lt 2 ]]; then
              echo "Usage: MusicDownload [-d|--directory DIR] URL [URL...]" >&2
              exit 1
            fi
            DOWNLOAD_DIR="$2"
            shift 2
          fi

          if [ -z "$DOWNLOAD_DIR" ]; then
            DOWNLOAD_DIR="$HOME/.cache/music-incoming"
          fi

          if [[ $# -eq 0  || "''${1:-}" == "-h" || "''${1:-}" == "--help" ]]; then
            echo "Usage: MusicDownload [-d|--directory DIR] URL [URL...]" >&2
            exit 1
          fi

          URLS=("$@")

          # Serialize runs so two invocations cannot race on beets/yt-dlp state
          LOCK="$HOME/.local/state/musicdownload.lock"
          mkdir -p "$(dirname "$LOCK")"
          exec 9>"$LOCK"
          if ! flock -n 9; then
            echo "MusicDownload is already running (lock: $LOCK)" >&2
            exit 1
          fi

          mkdir -p "$DOWNLOAD_DIR"

          # beets logs unmatched/skipped albums to the import log
          LOG="$HOME/.local/state/beets/import.log"
          mkdir -p "$(dirname "$LOG")"
          if [ -f "$LOG" ]; then
            BEFORE=$(wc -l < "$LOG")
          else
            BEFORE=0
          fi

          # Cleanup only: imports now get genres from MusicBrainz (musicbrainz.genres).
          # Strips the YouTube "Music" placeholder from unmatched leftovers.
          cleanup_genres() {
            beet modify --yes genres! genres:music 2>/dev/null || true
          }

          # Tracks already in the library, used to discard duplicate singles.
          OWNED=""
          refresh_owned() {
            OWNED=$(beet ls -f '$artist — $title' 2>/dev/null || true)
          }
          refresh_owned

          IMPORTED=0

          for URL in "''${URLS[@]}"; do
            URL="''${URL//\\/}"

            # Download into a fresh per-URL staging dir. Importing only this dir
            # keeps skipped leftovers from previous runs out of beets and stops
            # unrelated tracks from being grouped into the same album.
            STAGE=$(mktemp -d "$DOWNLOAD_DIR/.staging.XXXXXX")

            echo "--- Downloading: $URL"
            yt-dlp \
              --cookies "$COOKIES" \
              -f "bestaudio/best" \
              --embed-metadata \
              --embed-thumbnail \
              -x \
              --audio-format opus \
              --ignore-errors \
              --sponsorblock-remove "music_offtopic,intro,outro,selfpromo" \
              --replace-in-metadata "title,track" "(?i)\s*[\(\[]\s*(?:official\s+)?(?:music\s+|lyric\s+)?(?:video|visualizer|audio)\s*[\)\]]" "" \
              --replace-in-metadata "title,track" "(?i)\s*[\(\[]\s*(?:4k|hd|hq)\s*[\)\]]" "" \
              --replace-in-metadata "title,track" "(?i)\s*[\(\[]\s*(?:feat\.?|ft\.?|featuring)\s+[^)\]]*[\)\]]" "" \
              --replace-in-metadata "title,track" "\s+$" "" \
              --replace-in-metadata "artist" "^([^,]+),.*" "\1" \
              -N 4 \
              --extractor-args "youtube:player_client=default,mweb" \
              --extractor-args "youtubepot-bgutilscript:server_home=${pkgs.python314Packages.bgutil-ytdlp-pot-provider}/share/bgutil-ytdlp-pot-provider" \
              --sleep-requests 0.1 \
              --js-runtimes deno \
              --download-archive "$DOWNLOAD_DIR/ytmusic-archive.txt" \
              -o "$STAGE/%(title)s [%(id)s].%(ext)s" \
              "$URL" || echo "--- yt-dlp reported errors for $URL (continuing)" >&2

            mapfile -t FILES < <(find "$STAGE" -maxdepth 1 -type f -name '*.opus' | sort)
            COUNT=''${#FILES[@]}

            if [ "$COUNT" -eq 0 ]; then
              echo "--- Nothing new downloaded for: $URL"

            elif [ "$COUNT" -gt 1 ]; then
              # Album/playlist flow
              echo "--- Importing album/playlist ($COUNT tracks)"
              beet import "$STAGE"
              REMAINING=$(find "$STAGE" -maxdepth 1 -type f -name '*.opus' | wc -l)
              if [ "$REMAINING" -lt "$COUNT" ]; then
                IMPORTED=1
                refresh_owned
              fi

            else
              # Single-track flow
              echo "--- Importing single track"
              f="''${FILES[0]}"

              # 1) Drop duplicates of tracks already in the library (match artist + title)
              artist=$(ffprobe -v error -show_entries format_tags=artist -of default=nw=1:nk=1 "$f" 2>/dev/null || true)
              title=$(ffprobe -v error -show_entries format_tags=title -of default=nw=1:nk=1 "$f" 2>/dev/null || true)
              if [ -z "$title" ]; then
                base=$(basename "$f" .opus)
                title=$(printf '%s' "$base" | sed 's/ \[[^]]*\]$//')
              fi
              if [ -n "$artist" ] && printf '%s\n' "$OWNED" | grep -Fxqi "$artist — $title"; then
                echo "--- Duplicate of owned track: $artist — $title (discarding)"
                rm -f "$f"
              else
                # 2) Import as singleton; fall back to as-is (yt-dlp metadata) when
                #    MusicBrainz has ambiguous candidates instead of silently skipping
                TMP=$(mktemp -d)
                beet ls -f '$id' | sort > "$TMP/before"
                beet import -s --quiet-fallback=asis "$STAGE"
                beet ls -f '$id' | sort > "$TMP/after"

                # 3) True singles (release named after the track itself, or no album)
                #    get regrouped under album "Singles" so Navidrome groups them
                comm -13 "$TMP/before" "$TMP/after" | while read -r ID; do
                  ALBUM=$(beet ls -f '$album' "id:$ID")
                  TITLE=$(beet ls -f '$title' "id:$ID")
                  if [ -z "$ALBUM" ] || [ "$ALBUM" = "$TITLE" ]; then
                    echo "--- True single: $TITLE -> Artist/Singles"
                    beet modify --yes --move "id:$ID" album="Singles"
                  fi
                done

                if ! cmp -s "$TMP/before" "$TMP/after"; then
                  IMPORTED=1
                  refresh_owned
                fi
                rm -rf "$TMP"
              fi
            fi

            # Anything beets did not move into the library (including
            # non-opus files from a failed conversion) goes back to the
            # incoming root for manual rescue; it no longer affects future
            # runs. Partial download fragments are discarded.
            shopt -s nullglob
            for leftover in "$STAGE"/*; do
              [ -e "$leftover" ] || continue
              case "$leftover" in
                *.part|*.ytdl|*.temp) ;;
                *) mv -f "$leftover" "$DOWNLOAD_DIR/" ;;
              esac
            done
            shopt -u nullglob
            rm -rf "$STAGE"
          done

          # Global post-processing only once per run, and only when something
          # actually made it into the library.
          if [ "$IMPORTED" -eq 1 ]; then
            beet fetchart -q || echo "--- fetchart failed (continuing)" >&2
            cleanup_genres
          fi

          SKIPPED=$(tail -n "+$((BEFORE + 1))" "$LOG" 2>/dev/null | grep -E '^(skip|asis)' || true)
          if [ -n "$SKIPPED" ]; then
            echo "--- Albums skipped (no confident MusicBrainz match): ---"
            echo "$SKIPPED"
          fi
        '';
      })
    ];
  };
}
