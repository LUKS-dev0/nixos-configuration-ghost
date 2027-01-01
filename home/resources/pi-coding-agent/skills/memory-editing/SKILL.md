---
name: memory-editing
description: How and where to persist knowledge in memory — long-term MEMORY.md vs daily logs, upsert discipline, tagging, and what belongs where.
---

# Memory editing

Follow whenever writing to the memory system.

## Where things go

- **`long_term` (MEMORY.md):** durable facts, decisions, preferences, rules, permissions — anything that changes *future* behavior. Current state only, not a history log.
- **`daily` (`daily/<YYYY-MM-DD>.md`):** session events, debugging tricks, intermediate findings, loose ends. The safe place for detail.
- **Scratchpad:** short-lived fix-later items.

Rule of thumb: *would it mislead a future session if stale?* → long-term (upsert). *Only useful to reconstruct this session?* → daily.

## Long-term discipline — upsert, don't append

- `memory_search` before writing a fact that may exist; update/delete superseded entries rather than stacking duplicates — stale entries resurface in search and cause confidently wrong answers.
- Date-stamp only rules/permissions/preferences (`#preference (2026-10-29):`); plain facts need no dates.
- On user corrections, `memory_forget` the stale entry — never just write a contradiction.
- Keep MEMORY.md lean: one line + `→ details: daily/<date>.md` pointer instead of duplicating detail.
- **File mechanics:** the live file is `~/.pi/agent/memory/MEMORY.md` (writable, source of truth); every `hms` snapshots it into `~/.config/nixos/home/resources/pi-coding-agent/MEMORY.md`. Edit the live file; sync the repo copy only to version a deliberate change.

## Daily writes

- Summarize **at task completion** (or on request), not piecemeal. One coherent block per task: goal, root cause, what changed (paths), how verified, tricks that worked, loose ends.
- **Substantive problems only** — skip smoke tests and trivia. For each real problem, record: problem, path taken (in order), bad attempts as one-liners (`tried X → failed because Y`), final solution + how it was verified, loose ends.

## Formatting

- Tag every entry: `#decision`, `#preference`, `#rule`, `#lesson`, `#bug`, `#capability`; link with `[[name]]`.
- Keep exact file paths and exact commands/config keys — must be greppable later.
- Write immediately when the user says "remember this", states a preference/rule, or a fact that changes future behavior — never defer to session end.
- When the user corrects the memory philosophy, update this skill too — it is the canonical statement of the workflow.

## Maintenance — automated by the memory-maintain extension (2026-12-30)

Implemented in `~/.pi/agent/extensions/memory-maintain.ts`; do not hand-delete
memory files — use `/memory-maintain`. Nothing is ever `rm`'d directly:
everything goes to `~/.pi/agent/memory-trash/<date>/` with a `manifest.json`,
purged after 10 days. `qmd update` runs after every real change.

- **Pruning (on every `session_start`, deterministic, no LLM):** daily files
  older than **10 days** are trashed only when their ISO week already has a
  weekly freeze (the user considers them practically useless even if previously
  used, and even if a problem is omitted). Unfrozen weeks are left in place so
  a later `/memory-maintain` run can freeze them first — freeze, then prune.
  Sessions (`~/.pi/agent/sessions/**/*.jsonl`) older than 10 days with **0
  resume usage** in the ledger are trashed; the current session is always
  exempt.
- **Usage ledger** (`~/.pi/agent/memory/usage-ledger.json`): the extension
  records a hit per `memory_search` / `memory_read` result mentioning a
  `daily/…`, `weekly/…`, or `monthly/…` path. Only interacted-with files get
  an entry; no entry = 0 usage. Severity in freezes is driven by hit count.
- **Weekly freeze** (`/memory-maintain`, using the currently running model
  — whatever provider is active; `llamacpp/NIXA` only as fallback when there
  is no current model; otherwise the freeze aborts and raw files are kept):
  when a whole ISO week is ≥7
  days old, the current model condenses its daily logs into
  `daily/weekly/<YYYY-Www>.md` — one block per substantive problem with
  severity 0–100, working path, failed attempts as one-liners
  (`tried X → failed because Y`, or `wrong way` when the reason is unknown),
  and verification. Output is verified before the raw daily files are moved
  to trash. The 7–10 day window still gives most files a freeze before the
  10-day prune, but freeze failure no longer protects a file.
- **Monthly compaction**: 4 weekly files → one `daily/monthly/<YYYY-MM>.md`,
  keeping only severity ≥50, each compressed to 3 lines. Weeklies are
  trashed only after the monthly verifies.
- **Vital test (still propose + approve, never automatic):** when a second
  monthly file exists, the extension generates a proposal file
  (`~/.pi/agent/memory-maintain/proposals/vital-<YYYY-MM>.txt`) listing only
  items that pass the vital test (re-raised after being solved, or
  predictably recurring — active config, recurring failure mode; severity
  ≥80). Approve with `/memory-maintain approve <YYYY-MM>`, which distills
  the lines into MEMORY.md (one line + pointer) and trashes the older
  monthly file. One-off solved issues drop even if interesting.
- `qmd update` runs after every real change; stale entries resurface in
  search if the index is not refreshed.

## Sessions (2026-12-30)

- Handled by the extension's prune above (10 days + 0 resume usage, current
  session exempt). No hand deletion.
- **Do NOT apply pruning to single-file databases:**
  `~/.local/share/billion-context/sessions/index.db` and
  `~/.pi/context-mode/sessions/*.db`. Leave those alone.
