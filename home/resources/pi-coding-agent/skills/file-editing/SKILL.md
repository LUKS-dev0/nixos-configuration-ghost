---
name: careful-editing
description: Deliberate workflow for editing any files on the system — check edit permissions, read first, consult docs, present changes with reasons before applying, verify with LSP after.
---

# Careful editing

Follow for every file modification.

## Before editing

1. **Check edit permission.** Free zones (edit freely): `~/notes` (capital N) and `~/.pi/agent/` — boundary: nothing malicious, nothing that reconfigures the system or its config. Everything else: present the change and get approval first.
2. **Check how the path is deployed** — `readlink -f` the file and its parents. Three cases, three different outcomes:
   - Real file → edit takes effect immediately.
   - Out-of-store symlink (`~/.pi/agent/...` → repo or elsewhere) → edit the *target*; effective immediately, but the target may be version-controlled (sync it).
   - Store copy (`/nix/store/...`) → **read-only, writes fail**; edit the hm source in the repo instead, effective at next `hms`.
3. **Read the file first** (read_symbol/read_enclosing for code) — never edit unseen content.
3. **Check docs** for any API/syntax you're unsure of (official docs; pi docs under the pi-monorepo `docs/`). Don't write from memory.
5. Determine the minimal change needed.

## Present before applying

- **Test before presenting** — run the build/runtime check first (e.g. nix build), fix breakage, present a change known to work. Never present untested changes as "done".
- State exactly what you'll change and why. Apply only after approval — unless in a free zone or the user already authorized this change.
- Never run `nrs`, `hms`, or git commits as part of an edit.

## While editing

- **Minimal diffs**; don't reformat or "improve" untouched code.
- **Match the file's existing style**, not your own taste.

## After editing

- **LSP check** (`lens_diagnostics`, source=lsp) on every changed file; fix what you introduced.
- **Run the project's verifier** — known commands:
  - `~/.config/nixos` (any nix file): `cd ~/.config/nixos && nix build --dry-run '.#nixosConfigurations.<host>.config.system.build.toplevel'`. **Gotcha:** untracked new files are invisible to the build — `git add -N` them first.
  - Beets config change on server: config must match the nix module (see `media-workflow` skill).
- **Semantic double-check only if complex** (logic, state, concurrency, cross-file effects): re-read in context, trace callers/callees. Trivial config changes skip this.
