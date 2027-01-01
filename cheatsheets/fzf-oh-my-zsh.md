# fzf plugin — oh-my-zsh cheatsheet

## Key bindings (active in every shell with the plugin enabled)

| Key | Widget | What it does |
|---|---|---|
| `Ctrl+R` | `fzf-history-widget` | Search shell history with fuzzy matching |
| `Ctrl+T` | `fzf-file-widget` | Pick file(s) and paste their path(s) at the cursor |
| `Alt+C` | `fzf-cd-widget` | Pick a directory and `cd` into it |

Multi-select: `Ctrl+T` supports selecting several files (Tab to mark, Enter to paste all).

## Inside the fzf picker (fzf itself, not the plugin)

| Key | Action |
|---|---|
| Type | Fuzzy filter (`'word` = exact substring, `^prefix`, `suffix$`, `!exclude`) |
| `Tab` / `Shift+Tab` | Mark / unmark item (multi-select) |
| `Enter` | Confirm selection |
| `Esc` / `Ctrl+C` / `Ctrl+G` | Cancel |
| `Ctrl+N` / `Ctrl+J` | Move selection down |
| `Ctrl+P` / `Ctrl+K` | Move selection up |
| `Ctrl+A` / `Ctrl+E` | Jump to start/end of query line |
| `Ctrl+W` | Delete word backwards in query |
| `Ctrl+U` | Clear query line |

## Trigger-based completion (`**<Tab>`)

| Trigger | Effect |
|---|---|
| `cd **<Tab>` | Choose a directory to cd into |
| `nvim **<Tab>` | Choose a file to open |
| `kill <Tab>` | Pick a process to kill |
| `ssh **<Tab>` | Pick a host from config |
| `export **<Tab>` / `unset **<Tab>` | Pick an env var |

`**` works anywhere a path/argument is expected — the general "fuzzy-finish this argument" trigger.

## Tunables (env vars)

| Variable | Purpose |
|---|---|
| `FZF_CTRL_T_COMMAND` | Command feeding `Ctrl+T` (defaults to fd/rg/ag over files) |
| `FZF_CTRL_T_OPTS` | Extra flags for the Ctrl+T picker (e.g. `--preview 'bat {}'`) |
| `FZF_CTRL_R_OPTS` | Extra flags for history search (e.g. `--sort --exact`) |
| `FZF_ALT_C_COMMAND` | Command feeding `Alt+C` (directory listing) |
| `FZF_ALT_C_OPTS` | Extra flags for the cd picker |
| `FZF_DEFAULT_OPTS` | Global fzf flags (colors, height, layout) |
| `FZF_DEFAULT_COMMAND` | Default source when fzf runs without input |
| `FZF_BASE` | Install dir if fzf isn't on PATH |
| `DISABLE_FZF_KEY_BINDINGS="true"` | Turn off key bindings |
| `DISABLE_FZF_AUTO_COMPLETION="true"` | Turn off `**<Tab>` completion |

## NixOS / home-manager notes

- Plugin enabled in `~/.config/nixos/home/modules/terminal/zsh/default.nix` (plugins list contains `"fzf"`).
- The plugin auto-sets `FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'` when fd is present.
- Optional preview pane for `Ctrl+T` — add to `sessionVariables`:
  ```nix
  FZF_CTRL_T_OPTS = "--preview 'bat --color=always {}' --preview-window=right:60%";
  ```

*Verified against oh-my-zsh 2026-08-16 plugin sources (`fzf.plugin.zsh`, `key-bindings.zsh`).*
