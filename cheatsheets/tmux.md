# tmux cheatsheet

Prefix key: **`Ctrl-b`** (press, release, then next key). All in-session commands start with it.

## Sessions — the part you actually need

| Command | What |
|---|---|
| `tmux new -s name` | Start a new session called `name` |
| `tmux ls` | List sessions |
| `tmux attach -t name` (or `tmux a`) | Attach / reattach |
| `Ctrl-b d` | Detach — session keeps running in the background |
| `Ctrl-b s` | Interactive session switcher |
| `Ctrl-b $` | Rename current session |
| `tmux kill-session -t name` | Kill a session |
| `tmux kill-server` | Kill everything tmux |

Typical download workflow:

```bash
tmux new -s dl
hf download REPO FILE --local-dir ~/Models/...
# Ctrl-b d  → leave it running, close terminal
tmux attach -t dl   # come back and watch the progress bar
```

## Windows (tabs inside a session)

| Key | Action |
|---|---|
| `Ctrl-b c` | New window |
| `Ctrl-b ,` | Rename window |
| `Ctrl-b n` / `Ctrl-b p` | Next / previous window |
| `Ctrl-b 0..9` | Jump to window by number |
| `Ctrl-b w` | List windows (choose) |
| `Ctrl-b &` | Kill window (asks confirm) |

## Panes (splits)

| Key | Action |
|---|---|
| `Ctrl-b %` | Split vertically (left/right) |
| `Ctrl-b "` | Split horizontally (top/bottom) |
| `Ctrl-b o` | Cycle panes |
| `Ctrl-b q` | Show pane numbers, press number to jump |
| `Ctrl-b x` | Kill pane (asks confirm) |
| `Ctrl-b z` | Zoom / unzoom current pane (fullscreen toggle) |
| `Ctrl-b {` / `Ctrl-b }` | Swap pane left / right |
| `Ctrl-b Alt-1..5` | Preset layouts (tiled, even, etc.) |
| `Ctrl-b Space` | Cycle layouts |

## Scrolling & copying (copy mode)

`Ctrl-b [` enters copy mode. Default (emacs-style) keys:

| Key | Action |
|---|---|
| `Up` / `Down`, `PageUp` / `PageDown` | Scroll |
| `Ctrl-b` / `Ctrl-f` | Page up / down |
| `g` / `G` | Top / bottom of scrollback |
| `Space` | Start selection |
| `Enter` | Copy selection and exit copy mode |
| `q` or `Esc` | Exit copy mode |
| `Ctrl-b ]` | Paste buffer (after leaving copy mode) |

Mouse scrolling doesn't work by default (`set -g mouse on` enables it).

## Saving output to a file (`pipe-pane`)

Great for detached jobs that print progress lines:

```bash
# inside tmux, in the target pane:
Ctrl-b : pipe-pane -o 'cat >>~/download.log'
# toggle off again with the same command (or pipe-pane -o '')
```

Then `tail -f ~/download.log` from anywhere.

## Useful extras

| Command / key | What |
|---|---|
| `Ctrl-b t` | Big clock (silly but confirms tmux is alive) |
| `Ctrl-b :` | Command prompt — e.g. `set -g mouse on` |
| `tmux new -s name -d 'cmd'` | Create detached session running `cmd` |
| `tmux has-session -t dl` | Script check if session exists |
| `Ctrl-b r` | Reload config (after editing `~/.tmux.conf`) |

## Gotchas

- Detaching (`Ctrl-b d`) keeps the process alive; closing the terminal emulator without detaching kills the session (no systemd persistence).
- Sessions survive `ssh` disconnects only if started inside tmux, not the other way around.
- `Ctrl-b` is "prefix then key" — not held simultaneously like `Ctrl-b c`.
- Copy mode selection uses `Space` then `Enter`; there is no drag-select outside mouse mode.
- Scrollback is per-pane and defaults to 2000 lines; raise with `set -g history-limit 50000` in `~/.tmux.conf`.
