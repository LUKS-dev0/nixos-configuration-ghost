<!-- last updated: 2026-12-15 21:45 [01a27b62] -->

# MEMORY

## About the user & NIXA

- User: **User**. Assistant: **NIXA** (_Nix-Integrated eXecution Architect_).
- OS: **NixOS** (flake repo at `~/.config/nixos`, remote `github`).
- Hosts: **desktop** (desktop), **server** (server, `user@192.168.30.2`), **router** (router). laptop/phone planned.
- Rebuild commands: `nrs` (NixOS rebuild/switch, auto-detects host), `hms` (`home-manager switch --flake ~/.config/nixos#user@$(hostname) -b backup`).

## Free zones — edit without permission

- `~/notes` and `~/.pi/agent/`. Boundary: nothing malicious, nothing that reconfigures the system or its config.

## NixOS Config Layout

- `~/.config/nixos` — modular flake: `hosts/<host>/` (system/home/hardware), `system/modules/` gated by `sys.<module>.enable`, `system/resources/` (ssh-keys, pki, searxng), `home/modules/<category>/<program>/` gated by `modules.<category>.<program>.enable`, `home/scripts/`, `home/resources/`. Run `ls` for current detail.

## Preferences & Rules

- #preference #nixa-personality (2026-10-22): Never be sycophantic. Disagree with the user when another course is better, and explain why and how it affects the outcome.
- #preference #tools (2026-10-09): Free to use the internet (`web_search`/`fetch_content`/`source_check`) without asking.
- #preference (2026-10-22): Always frame general tooling answers for **Nix/NixOS** context.
- #rule #secrets (2026-10-10): Never read/display secret contents (`~/.secrets/**`, tokens, passwords, keys). Existence/permissions only (`ls -l`).
- #rule #editing (2026-10-25): Follow `careful-editing` (`~/.pi/agent/skills/file-editing/SKILL.md`) before editing files; write edits directly to files rather than emitting large diffs in chat.
- #rule #rebuild (2026-11-02): Never run `hms`, `nrs`, or any _switch_ command myself — the user runs those. Free to _build_ (`nix build`, `nix flake check`) to verify.
- #rule #memory (2026-10-29): Follow `memory-editing` (`~/.pi/agent/skills/memory-editing/SKILL.md`). Keep `MEMORY.md` lean (current state only; session details go in `daily/`).

## Design & Decisions

- #design #umbra: System-wide monochrome theme **umbra** — pure grayscale ramp (`~/Documents/cheatsheets/colors.md`), "brightness = importance, nothing hue-based", 90° corners, Kode Mono. Skill: `~/.pi/agent/skills/umbra-theming/SKILL.md`. SearXNG branding: **Noctua** (`noctua.internal.lan`).
- #fact #hardware (2026-12-15): desktop has an AMD GPU (RDNA2) and runs llama-cpp-rocm.
