---
name: nixos-workflow
description: NixOS rebuild workflow — hosts, verify-vs-switch rules, dry-run commands, gotchas (git add -N, server self-DNS), and where config lives. Use for any nix build/rebuild/config task.
---

# NixOS workflow

## Layout & hosts

- Flake repo: `~/.config/nixos` (remotes `codeberg` + `github`). Modular: `hosts/<host>/`, `system/modules/` (gated `sys.<module>.enable`), `system/resources/`, `home/modules/<cat>/<prog>/` (gated `modules.<cat>.<prog>.enable`), `home/scripts/`, `home/resources/`. `ls` for current state.
- **desktop** — desktop. Local. DNS via Tailscale MagicDNS; `systemd-resolved` inactive.
- **server** — server, `ssh user@192.168.20.1`. Runs Unbound DNS + Kea DHCP + navidrome/beets.
- **router** — the router. The LAN domain is `internal.lan`; server is `192.168.30.2`, DHCP pool `192.168.10.0/24`, 20.x reserved for statics.

## The golden rule

**Never run `nrs`, `hms`, or any *switch* command — the user runs those.** Verify with builds only:

```sh
cd ~/.config/nixos
git add -N <new-untracked-files>   # REQUIRED — see gotcha below
nix build --dry-run '.#nixosConfigurations.<host>.config.system.build.toplevel'
```

Works for both hosts; dry-run evaluates system + home-manager config. `nix flake check` for cross-host sanity when touching shared modules.

## Gotchas (each one cost a debugging session)

- **`git add -N` before dry-run.** New untracked files are invisible to the flake's git tree — a dry-run passes while missing whole modules. Intent-add every new file before building.
- **server can brick its own rebuilds.** The unbound module hardwires server's `/etc/resolv.conf` to `127.0.0.1` — if unbound is down, server cannot resolve, so `nrs` cannot fetch and server cannot rebuild itself. Recovery: temporarily write `nameserver 192.168.0.1` (router) into `/etc/resolv.conf`, rebuild, restore. Long-term fix pending: fallback nameserver in the config.
- **Deployment mode decides edit latency.** Check `readlink -f` before editing (see `file-editing` skill): out-of-store symlinks are live now; store-backed files need `hms`/`nrs`; some files must be edited in *two* places (nix module + live config, e.g. beets) until the next switch reconciles them.
- **User DNS ≠ nix daemon DNS.** `nrs` runs under sudo; resolution failures can appear only in the daemon. If a user-level curl works but a rebuild can't fetch, check DNS as root.
- **Secrets:** `~/.secrets/**` — never read/display contents; existence/permissions only (`ls -l`).

## Module conventions

- System modules: `system/modules/<name>/default.nix` with `options.sys.<name>.enable`; enable per-host in `hosts/<host>/system.nix`.
- Home modules: `home/modules/<category>/<program>/default.nix` with `options.modules.<category>.<program>.enable`; enable per-host in `hosts/<host>/home.nix`.
- New scripts go in `home/scripts/<name>/default.nix` and are registered in `home/scripts/default.nix`.
- Centralized SSH pubkeys: `system/resources/ssh-keys.nix`, applied via `system/modules/base/default.nix`.

## After changes

- Dry-run build (above). Report result; the user runs `nrs`/`hms`.
- Pending-change batch lives as dirty git state — `git add -N` touched files so future dry-runs see them; commits are the user's call.
