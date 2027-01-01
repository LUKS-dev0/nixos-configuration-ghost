---
name: search
description: Search playbook — pick the right tool first try across memory, notes, code, files, archives, git history and the web; includes exact commands, corpora and gotchas.
---

# Search playbook

Route by *what kind of thing* you're looking for before reaching for `rg`.

## Decision tree

| You need | Tool | Example |
|---|---|---|
| Distilled facts, decisions, preferences from past sessions | `memory_search` tool | `memory_search("domain registration", mode="semantic")` |
| Notes / cheatsheets / workout logs, semantic | `qmd` | `qmd query $'intent: …\nlex: …\nvec: …' -n 5` |
| Notes exact phrase / rare term | `qmd search` (BM25, instant) | `qmd search "mikrotik vlan" -n 5` |
| Exact text in code/config | `rg` | `rg -n 'pattern' ~/.config/nixos` |
| `git log -S` pickaxe for code | `git` | `git log --oneline -S'oldSymbol' -- path/` |
| Filename you can't place | `fd` (repo/home) or `locate` (whole disk) | `fd -HI -t f 'flake.nix' ~/.config` |
| Code structure / AST shape | `ast-grep` | `ast-grep run -p 'call fn: $F' -l nix` |
| Symbol/graph in a project | pi-lens tools | `symbol_search`, `project_report`, `module_report` |
| Inside PDFs / Office / zips / tars | `rga` | `rga --line-number 'word' ~/Documents` |
| JSON / YAML fields | `jq` / `yq` | `jq -r '.[]' file.json`; `yq '.[]' file.yaml` |
| NixOS option/package existence | `nixos_nix` tool | `nixos_nix({action:"search", query:"…", type:"options"})` |
| Past session transcript (verbatim) | `rg` on jsonl | `rg -n 'phrase' ~/.pi/agent/sessions -c` |
| Web | `web_search` / `fetch_content` | |

## Corpora (where things live)

- **Memory** (`~/.pi/agent/memory/`) — `MEMORY.md`, `SCRATCHPAD.md`, `daily/*.md`. Use `memory_search` (fast keyword/semantic) and `memory_read`; don't `rg` it unless hunting a literal string.
- **qmd index** (`~/.config/qmd/index.yml`, state is per-machine) — collections: `pi-memory` (memory dir), `notes` (`~/notes/**/*.md` — notes, problems, workout), `cheatsheets` (`~/Documents/cheatsheets`, a symlink to `~/.config/nixos/cheatsheets`). `qmd status` to check. `qmd update` is ~0.15 s; run it before querying after adding notes.
  - **`qmd query` rerank is slow on CPU (~1 min at time of writing)** — use `qmd search` for exact/rare terms, `qmd query` for conceptual recall; `qmd get '#docid:line:count'` to read around a hit (never pipe through `sed`/`head`).
  - Embeddings only on this host's index — other hosts have only `pi-memory` until you `qmd collection add` there too.
- **Nix config** — `~/.config/nixos` (see `nixos-workflow` skill). Note `~/Documents/cheatsheets` → `~/.config/nixos/cheatsheets`.
- **Sessions** — `~/.pi/agent/sessions/**/*.jsonl` (one JSON per line; grep-able, not qmd-indexed). Lines are huge; use `-c` first, then `-o` or narrow the pattern.
- **Code/projects** — `~/.config/nixos`, `~/Projects`, `~/notes/bench`, `~/.pi/agent/{skills,extensions,npm}`.
- **Notes on disk** — `~/notes/`, `~/notes/problems/`, `~/Documents/cheatsheets/`.

## Gotchas that cost retries

- `rg`/`fd` **skip hidden files and dot-dirs by default** — add `-H` (`--hidden`) for `.config`, `.pi`, `.nix-profile`. They also don't follow symlinks (`-L` to enable), which is why searching `~` doesn't wander into `/nix/store` — keep it that way; never `rg -L ~`.
- `rg`/`fd` **respect `.gitignore`**. In a repo use `--no-ignore` only when the pattern is genuinely ignored. Outside repos `.gitignore` doesn't apply.
- Heavy dirs to exclude when searching broad paths: `-g '!**/.cache/**' -g '!**/node_modules/**' -g '!**/Games/**' -g '!**/sessions/**'` (also `~/.cache` is 20 GB, `~/Games` 2.4 GB).
- `rg --max-filesize 2M` or `--max-count 5` trims noise on big trees; `-l` when only file list matters.
- **`locate` needs `/var/cache/locatedb`.** The timer builds it daily at 02:15; until then `locate` errors with "No such file or directory" (the user can kick it: `sudo systemctl start update-locatedb.service`). `updatedb` only runs as root.
- **When `qmd` returns nothing**, check `qmd status` — a missing collection looks identical to no hits.
- **pi-lens `symbol_search`/`project_report`** return `available:false` on a cold cache and start a background build; retry, or use `rg`/`ast-grep` meanwhile. `ast_grep_search` is a situational tool — activate with `pi_lens_activate_tools` before using.
- **`ast-grep` vs shadow's `sg`**: only the long name is ast-grep; `sg` on PATH is the group-switch binary. (`ast-grep` + `rga` + `jq` + `yq` + `plocate`/`locate` come from the nix config change; if missing, they haven't been rebuilt/switched yet.)
- **Prefer `nixos_nix` over grepping nixpkgs** for package/option names and HM/Nixvim/NVF options — it's indexed; grepping `/nix/store/*-source` is slow and misses version-specific details.
- `rg` output line numbers: use `-n`; for counts `-c`; for context `-C 3`. Quote patterns in single quotes; brace-quantifier regex (`{2}`) in `rg` needs the pattern as a whole.
