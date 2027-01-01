# Browser Hacks & Shortcuts — Librewolf / Firefox

Theme setup in use: `~/.config/nixos/home/resources/browser/` → symlinked via
home.nix (`home.file`) into profile chrome dir. Edit repo → `hms` for chrome/css,
instant for out-of-store symlinks.

## Key config

| Pref (about:config) | Value | Purpose |
|---|---|---|
| `toolkit.legacyUserProfileCustomizations.stylesheets` | `true` | enables userChrome/userContent.css |
| `svg.context-properties.content.enabled` | `true` | SVG styling in chrome |
| `user.chrome.file` | `false` | MUST be false; true makes FF look for a `userChrome/` folder instead of the .css file |
| `devtools.chrome.enabled` | `true` | Browser Toolbox (Librewolf defaults false) |
| `devtools.debugger.remote-enabled` | `true` | Browser Toolbox (Librewolf defaults false) |

## Paths

```text
Profile dir:        ~/.config/librewolf/librewolf/2a367zlu.default/
Chrome dir:         <profile>/chrome/          # userChrome.css + userContent.css
Find real profile:  about:support → "Profile Directory"
Sidebery styles:    Sidebery settings → Stylesheet editor (not the chrome dir!)
```

- `userChrome.css` → styles the browser UI (toolbars, tabs, popups)
- `userContent.css` → styles web/about: pages (`@-moz-document url-prefix("about:")`)

## Debugging shortcuts

| Shortcut | What |
|---|---|
| `F12` / `Ctrl+Shift+I` | Page dev tools |
| `Ctrl+Shift+Alt+I` | **Browser Toolbox** — inspects Firefox's own UI (needed for userChrome work) |
| `Ctrl+Shift+J` | Browser console (chrome-level JS/errors) |
| `Ctrl+Shift+K` | Page console |
| Style Editor in Toolbox | Edit chrome CSS live, no restart needed |

## userChrome.css essentials

```css
/* Kill ALL tooltips (incl. Sidebery's via native XUL tooltip) */
tooltip { display: none !important; }

/* Two different new-tab buttons — kill both */
#new-tab-button,            /* nav-bar copy (if added via Customize) */
#tabs-newtab-button         /* end-of-tabstrip copy */
{ display: none !important; }

/* Hide the entire tab strip (Sidebery sidebar replaces it) */
#TabsToolbar { display: none !important; }

/* Square corners everywhere */
* { border-radius: 0px !important; }
```

Gotchas:
- Always `!important` — userChrome fights Firefox's own rules.
- If styles don't load: check `user.chrome.file=false`, pref #1 above, then
  fully `pkill librewolf` (stale startup cache), then verify profile in about:support.
- If a rule "does nothing": inspect the element in the Browser Toolbox and
  check its real id/class — Firefox ships duplicates (e.g. two new-tab buttons).
- Sidebery renders its own in-DOM tooltips: try `.tooltip-box { display: none !important; }`
  in its stylesheet editor if the XUL `tooltip` kill is too broad.

## userContent.css essentials

```css
@-moz-document url-prefix("about:") {
  body { background-color: #0f0f0f !important; color: #f4decd !important; }
}
```

Also works with: `url-prefix("https://example.com")`, `domain(mozilla.org)`.

## Useful about: pages

| Page | Purpose |
|---|---|
| `about:support` | profile path, modified prefs, troubleshooting |
| `about:config` | all prefs |
| `about:profiles` | list/launch profiles |
| `about:performance` | per-tab CPU/memory |

## Handy navigation shortcuts

| Shortcut | What |
|---|---|
| `Ctrl+L` | focus URL bar |
| `Ctrl+K` | search bar |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | cycle tabs |
| `Ctrl+1..9` | jump to tab N (9 = last) |
| `Ctrl+Shift+T` | reopen closed tab |
| `Ctrl+Shift+B` | toggle sidebar (Sidebery) |
| `Ctrl+W` | close tab |
| `Ctrl+Shift+A` | add-ons manager |
| `Alt+Home` | homepage |

## Grep-style debugging of themes

```bash
# Which file does the chrome link resolve to?
readlink ~/.config/librewolf/librewolf/2a367zlu.default/chrome/userChrome.css

# Check a rule is actually in the live file
grep -n "TabsToolbar" ~/.config/librewolf/librewolf/2a367zlu.default/chrome/userChrome.css
```
