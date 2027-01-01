---
name: umbra-theming
description: System-wide monochrome theme "umbra" — pure grayscale ramp, semantic rule "brightness = importance, nothing hue-based". Use whenever styling anything on the desktop (nixvim, terminal apps, UI, web userstyles, etc.).
---

# umbra theming

Follow whenever creating or modifying any visual theme on the desktop — terminal configs, UI (waybar, rofi, hyprland), editors (nixvim), Firefox userChrome/userContent, web apps (SearXNG), etc.

## Core rule

**Brightness = importance. Nothing hue-based.** Pure grayscale ramp only — never hue, saturation, or colored accents. When a config requires named "color" slots (e.g. terminal 16-color), map every slot by importance/salience of what programs render through it, not by conventional color associations.

## The ramp

From `~/Documents/cheatsheets/colors.md`:

```
#ffffff  loud      (highest importance / strongest emphasis)
#efefef  strings / bright emphasis
#dadada  #c6c6c6  #c0c0c0  #b1b1b1  #acacac  #9e9e9e
#8a8a8a  dim
#7e7e7e  #787878
#656565
#545454  faint
#454545  #424242
#323232  rule/border
#222222  #141414
#121212  canvas
#070707  #010101  #000000
```

## Canonical tokens

| Token | Hex | Use |
|---|---|---|
| canvas | `#121212` | backgrounds |
| panel | `#1e1e1e` | secondary surfaces (sidebars, popups, bars) |
| rule/border | `#323232` | borders, separators, lines |
| text | `#dddddd` | default foreground |
| strings | `#efefef` | bright-but-not-max text, highlights |
| loud | `#ffffff` | max emphasis (errors, cursor, strong accents) |
| dim | `#8a8a8a` | comments, secondary UI text |
| faint | `#545454` | barely-visible decoration, line numbers |

- **Selection = full inversion:** white (`#ffffff`) bg + `#121212` text (or `#000000` where bg is near-black).
- **Radius 0 everywhere** (90° corners, no exceptions).
- **Font:** "Kode Mono" where applicable; italics/glyphs fall back to **JetBrainsMono Nerd Font** (Kode Mono has no italic).
- Subtle dark layers between canvas and panel (`#101010`, `#161616`, `#1a1a1a`, `#202020`) are allowed for depth. Alpha/opacity allowed but subtle and hue-free (waybar 0.9, rofi `f0`, alacritty 0.98).
- **Sentinel trick:** slots you can't meaningfully map get loud wrong colors (`#ff00ff`, `#00ff00`, …) — if one shows on screen, something used an unmapped slot. Keep this.

## Per-tool conventions (from existing modules — follow, don't reinvent)

### Alacritty (`terminal/alacritty/default.nix`) — terminal anchor; its 16 slots are the contract for terminal apps
- `opacity = 0.98`, `blur = true`; block cursor (550 ms) `#e0e0e0` on `#121212`; selection bg `#d4d4d4` + `#121212` text.
- Fonts: normal Kode Mono (Medium), italic JetBrainsMono Nerd Font, `builtin_box_drawing = true`.
- Slots are semantic (commented in config) — normal: black `#121212`, red `#454545` (untracked git/symlinks), green `#c0c0c0` (executable/tracked git), yellow `#acacac`, blue `#656565` (dates/dirs), cyan `#a5a5a5` (files), white `#e0e0e0`; bright: black `#323232`, cyan `#545454` (wrong command/error), white `#ffffff` (correct command), blue `#222222` (aerc select bg). Unused slots are sentinels (`#ff00ff`, `#ffff00`, `#0000ff`, `#ff0000`).
- eza/git/tmux modules carry no own colors — they inherit these slots.

### nixvim (`home/resources/nixvim/umbra.vim`) — canonical syntax mapping
- Ramp as `s:g0`–`s:g20`, each step's role commented: g4 line numbers/faint, g7 comments/hints, g12 warnings/types, g13 functions, g16 variables/diff-add, g17 operators, g19 strings, g20 numbers/errors/search. **Reuse these roles** for any syntax highlighting.
- Layers: `#101010` neo-tree, `#161616` cursorline/colorcolumn, `#1a1a1a` floats, `#1e1e1e` statusline. StatusLineNC/TabLine dim `#787878`; selected tab inverts.

### Starship (`terminal/starship/default.nix`) — powerline ramp
- Descending background bands `#efefef → #b1b1b1 → #7e7e7e → #545454 → #323232 → #202020`; `#121212` text on light segments, `#e0e0e0` on dark. Git segment dark-on-light (`bg:#222222`).
- Nerd Font glyphs: `` powerline, `󰜥` home, `󱄅` nix shell. Vi-mode segment via `custom.zvmode` fed by zsh's `ZVM_MODE_SEGMENT` (N/I/V/R).

### ncmpcpp (`terminal/ncmpcpp/default.nix`) — 256-color grayscale pattern
- 256-palette numbers, 238–255 band: window border `238`, separators/progressbar `240`, statusline `247`, main text `250`, headers/volume `253`, current item `255` bold; elapsed progressbar `255:b` (bold = bright). Visualizer gradient `255,253,251,249,247,245,243,241,239`. **Reuse this descending-palette pattern for other 256-color TUIs** instead of hex.

### Waybar (`ui/waybar/style.css`) — rgba + slight transparency
- Bar `rgba(20,20,20,0.9)`, border `2px solid rgba(255,255,255,0.8)`, radius 0; module text `rgba(190–220,220,220)`; clock/media `#ffffff` + soft white shadow; workspaces dim `#a0a0a0`, focused bold `#ffffff`.
- **Known nonconforming leftovers** (pre-umbra legacy): urgent `#dfc173`, pulseaudio hover `#a37800`, `#3f3f3f` window-class bg. When restyling waybar, normalize to the ramp (urgent = `#ffffff` bold, hover = panel bg) — do NOT copy them as precedent.

### Rofi (`ui/rofi/default.nix`) — layered dark + inverted selection
- `bg = #050505f0` (overlays may go *darker* than canvas), `bg-alt = #121212`, `bg-selected = #ffffff`, `fg = #ffffff`, `fg-alt = #666666`, `fg-selected = #000000`, border `#ffffff`, radius 0.

### Hyprland / hyprpaper / icons-fonts
- Wallpaper `cyber-monochrome.png` (`home/resources/wallpapers/`) — monochrome wallpapers only.

### Browser (Firefox/Librewolf) — `home/resources/browser/`
- **userChrome.css** (chrome UI): hides `#TabsToolbar`, `#vertical-tabs`, tooltips, sidebar header (Sidebery replaces tab bar); `border-radius: 0 !important` global; urlbar Kode Mono; `--chrome-box-shadow: #efefef20` (ramp + 2-digit alpha).
- **userContent.css** (`about:` pages — conventions worth copying to any themable web UI):
  - Root font Kode Mono/monospace; body canvas `#121212` / text `#dddddd`; radius 0.
  - Hover/active = full inversion (`#ffffff` bg, `#121212` text).
  - Accents: `--color-accent-primary: light-dark(#ffffff55, #ffffff)`, secondary `light-dark(#dddd55, #dddddd)`.
  - **Hue scales collapsed, not remapped:** every step of a hue scale gets ONE flat value — blue → `#efefef`, cyan/green → `#c6c6c6`, pink → `#9e9e9e`, purple/violet → `#8a8a8a`, orange → `#ff0000`. Only `--color-gray-*` keeps the ramp (0→`#ffffff` … 90→`#121212`).
  - Sentinels: `--color-red-*`/`--color-yellow-*` = `#00ff00` so unmapped usage is visible.
  - Components: box/info panels `#1e1e1e`, information `#222222`, muted buttons `#222222`, border `#323232` (2px solid), table alt rows `#1e1e1e`.
- **sidebery-sidebar.css** (extension CSS vars): `--toolbar-bg: #121212`, fg `#efefef`, `--frame-bg: #202020`; selected tab inversion (`#efefef` bg, `#121212` text, `2px solid #121212a0`), active bold; status-active `#efefef`, status-notice `#ff0000`; overlay borders `#ffffff` with tiny-alpha hovers (`#ffffff05`, `#ffffff62`); its radius vars `0px`; `:root * { font-family: monospace !important; }`.
- `extensionList.md` tracks extensions — Dark Reader is installed, so page content may already be dimmed before styling conclusions.

### SearXNG
- `~/.config/nixos/system/resources/searxng/theme.css`, appended to compiled CSS via nginx static alias override.

## Theming something new

1. Map by **semantic role** first (background→canvas, border→rule, primary text→text, error→loud) — never copy colors from another theme.
2. Terminal apps: choose which **alacritty slot** a feature uses, not a hex — the slots are the contract.
3. 256-color TUIs: use the 238–255 band and the `:b` bold trick.
4. Contrast bounds: nothing brighter than `#ffffff` on `#121212`; readable text nothing darker than `#545454`.
5. Formats demanding color names (`red`, `blue`) still get ramp values — names are meaningless; output must stay grayscale. Use sentinels for unmappable slots.
6. Preserve radius 0, Kode Mono/monospace, and the JetBrainsMono-italics fallback convention.
7. Comment every non-obvious hex with its role — the ramp is only readable when each value carries its meaning.

## NixOS integration

Themes live in the Nix config so they survive rebuilds. Style raw files (CSS/vim/lua) under `home/resources/` or `system/resources/` and wire them through the relevant module — never edit compiled/generated or store-symlinked output directly.
