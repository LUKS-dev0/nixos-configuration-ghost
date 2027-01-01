---
name: media-workflow
description: Music pipeline on the server — beets library management, navidrome, MusicDownload script; import rescues, move/rename quirks, config sync between nix and live. Use for any beets/navidrome/library task.
---

# Media workflow (music library)

## Topology

- **server** runs everything: **beets** (library `/srv/music`), **navidrome** (serves `/srv/music`), incoming dir `~/.cache/music-incoming`.
- **MusicDownload** script exists on desktop and server (`home/scripts/MusicDownload`) — downloads land in the incoming dir; beets imports from there.
- desktop has no music library — all music lives on server.

## Import procedures

- Normal flow: MusicDownload → beets import (album flow).
- **Stranded files rescue:** a flat singles dir run through the album flow with `quiet_fallback=skip` strands files in `~/.cache/music-incoming`. Fix by hand:
  `beet import -s --quiet-fallback=asis <dir>`
  the user explicitly declined a self-healing fallback in the script — leave it as-is; rescue manually.
- Feat.-split tracks: rehome into the parent album with authoritative track numbers (`beet modify` + `beet move`), don't leave them as standalone asis items.
- **After folding tracks into an album, always verify the final track order against the official release** (web search the tracklist — Spotify/Apple/AOTY/Deezer; MB release if available). Never assume appended tracks keep their relative order or that the album ends where it started — official releases can interleave singles between album tracks. Renumber all affected items, then `beet move` and confirm DB paths == disk.

## Tool quirks (all hit in practice)

- **`beet move` has no `-q` flag** — output is chatty; redirect if needed.
- **Beets queries AND multiple terms** — `beet ls id:590 id:592` matches items having *both* ids (useless); run separate queries per id.
- **zsh does not word-split `$var` in for-loops** — `for x in $specs` iterates the whole string once. Use explicit commands or arrays.
- Track numbers from the artist can be right even when they look wrong — verify before "fixing".
- **`beet import -p` is `--resume`, NOT pretend** — use `--pretend` for dry runs (`-p` actually imports and deletes from staging!).
- `import.group_albums: true` splits a folder whose files have mixed artist tags into separate tasks (e.g. one leftover track skipped as "already in library" after the rest imported). Use a temp config with `group_albums: false` (or `--flat` does not override this for asis/tag grouping).
- Overnight playlist imports can leave `Singles` duplicates of album tracks (same mb_trackid) — check `album_id IS NULL` items by track id before/after rescue.

## Library conventions

- Paths template: `$albumartist/$album%aunique{}/$disc-$track $title` (same for comp/singleton). Files named `X-YY Title.opus`.
- Deluxe/expanded editions: fold bonus tracks into the parent album as disc 2 (tracks 1-n), `disc=0 → 1` library-wide; don't keep separate "-Expanded" album items.
- Single-artist compilations: consolidate under one albumartist (e.g. `DIW`), singles into `<artist>/Singles`.

## Config sync (two sources, keep identical)

Beets config exists twice: nix module `~/.config/nixos/home/modules/terminal/beets/default.nix` and live `~/.config/beets/config.yaml` on server. When changing beets behavior: edit **both identically**, then the user runs `hms` on server so nix matches — no drift. Check with a diff after editing.

## Verification & gotchas

- After library moves: `beet ls` to verify counts/paths; trigger a **navidrome rescan** before concluding anything about the served library.
- **"Duplicate album" reports are often Navidrome's stale cache/scan** — rescan/navidrome-side check before touching beets data.
- Resolved: duplicate recordings removed from EPs/albums (kept unique title tracks), removed files moved to `~/.cache/music-cleanup-backup/` on server, DB backed up before cleanup. Normalized Singles track numbers away from 0 and rescued stranded tracks from music-incoming into albums with MB metadata/track order and cover art.
- Resolved 2026-12-20 (evening): 346 stranded album-playlist tracks (36 batches + 9 strays) rescued into ~34 MB albums. **Root cause:** MusicBrainz API was returning 503 "currently busy" all afternoon; beets has no MB retry and `quiet_fallback=skip` makes every album import silently skip (and yt-dlp archive then blocks redownload, so MusicDownload says "already downloaded"). **Rescue recipe:**
  - Skip lines in `~/.local/state/beets/import.log` contain each batch's file list (`skip path1; path2; ...`) → recover original album grouping from there. (Some batches partial-import: leftovers never get a skip line.)
  - Identify release per group via MB recording search / release search; import each group with `beet import -q --quiet-fallback=skip --search-id=<mbid> <dir>` in a retry loop until an album row with that `mb_albumid` exists (MB 503s make beets give up silently; `--quiet-fallback=asis` silently imports garbage instead — use `skip` + outer retry).
  - Beets matches can be rejected for low confidence even with `--search-id` (artist credit differs across releases, or release has extra/missing tracks). Workaround: temp config copy (`beet -c /tmp/cfg.yaml`) with `strong_rec_thresh: 0.99`.
  - Multi-artist EPs get split into 2-track "albums" by `group_albums` → add `--flat`.
  - Single-flow leftovers have `album_id NULL` (normal for Singles); for bonus tracks fold into parent album by SQL `UPDATE items SET album_id=...` + albumartist fields, or via `beet modify`.
  - Post-import: `beet fetchart -q` for albums missing `artpath`; strip YouTube placeholder genre with `beet modify --yes genres! genres:Music` **and** `beet modify -a --yes genres! genres:Music` (album-level genres persist separately).
  - Navidrome watcher auto-scans changed folders (journalctl -u navidrome) — no manual rescan needed.
