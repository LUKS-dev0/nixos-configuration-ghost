# NeoVim Shortcuts — Daily Reference

> A growing cheat sheet for everyday NeoVim use. Learning order: motions first, then text objects, then operators, then the fancy stuff.

## Learning Path (suggested order)

1. Motions (`w b e 0 $ gg G f t { } %`)
2. Operators + text objects (`ciw di( > <`)
3. Search & replace (`/ * n N :s`)
4. Marks, registers, macros
5. Splits, buffers, tabs
6. LSP / diagnostics built-ins

---

## Modes (the mental model)

| Key             | Effect                                                                   |
| --------------- | ------------------------------------------------------------------------ |
| `Esc` / `<C-[>` | back to normal mode                                                      |
| `i a I A o O`   | enter insert (before/after cursor, line start/end, new line below/above) |
| `v V <C-v>`     | visual char / line / block mode                                          |
| `:`             | command mode                                                             |

---

## Motions — moving around

### Word / line

| Key       | Effect                                               |
| --------- | ---------------------------------------------------- |
| `w` / `W` | next word / WORD (WORD = punctuation-separated blob) |
| `b` / `B` | previous word / WORD                                 |
| `e` / `E` | end of word / WORD                                   |
| `ge`      | end of previous word                                 |
| `0`       | start of line (col 0)                                |
| `^`       | first non-blank char of line                         |
| `$`       | end of line                                          |
| `g_`      | last non-blank char of line                          |
| `+` / `-` | first non-blank of next / previous line              |

### File / screen

| Key                | Effect                                      |
| ------------------ | ------------------------------------------- |
| `gg`               | top of file                                 |
| `G`                | bottom of file                              |
| `5gg` / `:5`       | go to line 5                                |
| `<C-d>` / `<C-u>`  | half page down / up                         |
| `<C-f>` / `<C-b>`  | full page down / up                         |
| `<C-e>` / `<C-y>`  | scroll one line down / up (cursor stays)    |
| `zz` / `zt` / `zb` | center / top / bottom cursor line on screen |
| `H` / `M` / `L`    | cursor to top / middle / bottom of screen   |
| `zt`               | put current line at top                     |

### Structured jumps (great for code)

| Key                   | Effect                                                                 |
| --------------------- | ---------------------------------------------------------------------- |
| `{` / `}`             | previous / next blank line (paragraph) — code blocks                   |
| `(` / `)`             | previous / next sentence                                               |
| `%`                   | jump to matching bracket/paren/keyword (`if`↔`end`, `{`↔`}`)           |
| `[[` / `]]`           | previous / next section or `{` at column 0 (function starts)           |
| `]m` / `[m`           | next / previous method start                                           |
| `f<char>`             | find next `<char>` on line (`fx`)                                      |
| `F<char>`             | find previous `<char>` on line                                         |
| `t<char>` / `T<char>` | till before / after `<char>`                                           |
| `;` / `,`             | repeat last f/t forward / backward                                     |
| `*` / `#`             | search word under cursor next / previous                               |
| `gd` / `gD`           | local / global declaration of symbol under cursor                      |
| `g;` / `g,`           | jump to last / next change position                                    |
| ` ` ``                | jump back to position before last jump                                 |
| `<C-o>` / `<C-i>`     | older / newer position in jump list (breadcrumb!)                      |
| `gi`                  | go to last insert position and start inserting                         |
| `gm` / `gj` / `gk`    | middle of screen line / down / up one display line (useful with wraps) |

---

## Operators — the grammar `operator + count + motion`

| Operator           | Meaning                                   |
| ------------------ | ----------------------------------------- |
| `d`                | delete (cut)                              |
| `c`                | change (delete + insert)                  |
| `y`                | yank (copy)                               |
| `p` / `P`          | paste after / before                      |
| `>` / `<`          | indent / dedent                           |
| `=`                | auto-indent                               |
| `gu` / `gU` / `g~` | lowercase / uppercase / toggle case       |
| `!`                | filter through external command           |
| `x` / `X`          | delete char under / before cursor         |
| `s` / `S`          | substitute char / line (like `xi` / `cc`) |
| `r<char>`          | replace one char                          |
| `R`                | overwrite mode                            |
| `J` / `gJ`         | join lines (with / without space)         |
| `~`                | toggle case of char, move right           |

**Combinations to burn into muscle memory:**

- `dw` delete word · `d2w` delete two words · `dd` delete line · `3dd` delete 3 lines
- `cw` change word · `cc` change line · `C` change to end of line · `D` delete to end of line
- `yy` yank line · `Y` yank to end of line (most people remap this)
- `xp` swap two chars · `ddp` swap two lines · `yyp` duplicate line
- `dt)` delete until `)` · `cf"` change until end of quotes · `y}` yank paragraph

## Text objects — the killer feature

`i` = inside, `a` = around (includes delimiters/whitespace)

| Object | Inside | Around |
|---|---|
| word | `iw` | `aw` (with trailing space) |
| WORD | `iW` | `aW` |
| sentence / paragraph | `is` / `ip` | `as` / `ap` |
| `"` quotes | `i"` | `a"` |
| `'` quotes | `i'` | `a'` |
| backticks | `i`` ` `` | `a`` ` `` |
| `()`parens |`i(` (`ib`) | `a(` (`ab`) |
| `{}`braces |`i{` (`iB`) | `a{` (`aB`) |
| `[]`brackets |`i[`|`a[`|
|`<>`angle |`i<`|`a<`|
| XML/HTML tag |`it`|`at`|
| tag contents+tag | — |`dit`/`dat` |

Power moves: `ci(` rewrite function args · `ci{` rewrite function body · `da"` delete string with quotes · `cit` change HTML tag content · `yi(` yank inside parens

---

## Search & replace

| Key                 | Effect                                                        |
| ------------------- | ------------------------------------------------------------- |
| `/pattern`          | search forward, `?` for backward                              |
| `n` / `N`           | next / previous match                                         |
| `*` / `#`           | search word under cursor forward / backward                   |
| `q/` / `q:`         | browse search / command history in a window                   |
| `:%s/old/new/g`     | replace in whole file                                         |
| `:%s/old/new/gc`    | replace with confirmation per match                           |
| `:'<,'>s/old/new/g` | replace in visual selection                                   |
| `:.,$s/old/new/g`   | from cursor to end of file                                    |
| `:s/old/new/`       | replace first match on current line                           |
| `/\v`               | "very magic" regex (less backslash escaping)                  |
| `/\V`               | "very nomagic" (everything literal)                           |
| `gn`                | select next search match (then `c`/`d` it — repeat with `.`!) |
| `<C-n>` (in `/`)    | autocomplete from search history                              |
| `:noh`              | clear search highlight (map to `<Esc><Esc>`)                  |
| `g&`                | repeat last `:s` on whole file                                |

---

## Marks & registers

| Key                   | Effect                                                        |
| --------------------- | ------------------------------------------------------------- |
| `m{a-z}`              | set mark in current file (`ma`)                               |
| `'a` / `` `a ``       | jump to mark line / exact position                            |
| `''` / ` ` ``         | jump back to before last jump                                 |
| `'['` / `']`          | start / end of last changed or yanked text                    |
| `:marks`              | list all marks                                                |
| `mA`–`Z`              | global marks — work across files (`mA`, close file, `'A`)     |
| `"ay`                 | yank into register `a`                                        |
| `"ap`                 | paste from register `a`                                       |
| `"+y` / `"+p`         | system clipboard (X11/Wayland)                                |
| `"*p`                 | primary selection clipboard                                   |
| `:reg` / `:registers` | list register contents                                        |
| `"0p`                 | paste last yanked text (register `0` survives deletes)        |
| `"_d`                 | delete into the black hole register (don't clobber clipboard) |
| `q:`                  | open command-line window (edit & re-run history)              |
| `<C-r>=`              | in insert mode: evaluate an expression (calculator! `5*7`)    |

---

## Macros (record once, replay forever)

| Key                | Effect                                      |
| ------------------ | ------------------------------------------- |
| `q{reg}`           | start recording into register (e.g. `qa`)   |
| `q`                | stop recording                              |
| `@{reg}`           | play macro (`@a`)                           |
| `@@`               | replay last macro                           |
| `5@a`              | play macro 5 times                          |
| `:'<,'>normal @a`  | run macro on every line of visual selection |
| `:argdo normal @a` | run macro over all files in arglist         |

**Pro tip:** record with a "fail-safe" motion — end the macro with `j0` so each replay starts at line start; or search for a pattern that fails gracefully.

---

## Visual mode

| Key              | Effect                                                                   |
| ---------------- | ------------------------------------------------------------------------ |
| `v` / `V`        | charwise / linewise visual                                               |
| `<C-v>`          | blockwise (column) visual                                                |
| `o` / `O`        | jump to other corner (block: other side / corner)                        |
| `gv`             | reselect last visual selection                                           |
| `I` / `A`        | (block mode) insert at start / append at end of every selected line      |
| `r-`             | (block mode) replace block with `-`                                      |
| `x` / `d`        | (block mode) delete column                                               |
| `g<C-a>`         | (block mode) increment numbers sequentially (`1 2 3...` down the column) |
| `J`              | join selected lines                                                      |
| `>` / `<`        | indent / dedent selection (repeat with `.`)                              |
| `u` / `U` / `~`  | lowercase / uppercase / toggle case of selection                         |
| `gq` / `gw`      | rewrap text to `textwidth`                                               |
| `:sort`          | sort selected lines                                                      |
| `:!sort`         | pipe selection through `sort` (external)                                 |
| `:w !sudo tee %` | save file with sudo (classic)                                            |

---

## Windows, buffers, tabs

### Windows (splits)

| Key                         | Effect                                   |
| --------------------------- | ---------------------------------------- |
| `<C-w>s` / `<C-w>v`         | split horizontal / vertical              |
| `<C-w>w` / `<C-w>{h,j,k,l}` | cycle / move between windows             |
| `<C-w>H/J/K/L`              | move window to far left/bottom/top/right |
| `<C-w>_` / `<C-w>           | `                                        | maximize height / width |
| `<C-w>=`                    | equalize sizes                           |
| `<C-w>x`                    | swap with next window                    |
| `<C-w>o`                    | close all other windows                  |
| `<C-w>c` / `:q`             | close window                             |
| `10<C-w>+`                  | grow height by 10 lines                  |

### Buffers

| Key                    | Effect                             |
| ---------------------- | ---------------------------------- |
| `:e file`              | open file (Tab completes)          |
| `:b name` / `:b <Tab>` | switch buffer by fuzzy name        |
| `<C-^>`                | toggle between last two buffers    |
| `:ls`                  | list buffers (`:ls!` shows hidden) |
| `:bd` / `:bw`          | delete / wipe buffer               |
| `:bn` / `:bp` / `:b#`  | next / previous / alternate buffer |
| `:bfirst` / `:blast`   | first / last buffer                |
| `:bufdo :%s/old/new/g` | run command in every buffer        |

### Tabs

| Key                    | Effect                           |
| ---------------------- | -------------------------------- |
| `:tabe file`           | open file in new tab             |
| `gt` / `gT` / `2gt`    | next / previous / go-to tab 2    |
| `:tabc` / `:tabo`      | close tab / close all other tabs |
| `:tabm +1` / `:tabm 0` | move tab right / to start        |

---

## Undo, redo, repeat

| Key           | Effect                                     |
| ------------- | ------------------------------------------ |
| `u`           | undo                                       |
| `<C-r>`       | redo                                       |
| `U`           | undo entire line's latest changes          |
| `g-` / `g+`   | step through undo _states_ (time-based)    |
| `:earlier 5m` | go back 5 minutes of edits!                |
| `:later 2m`   | go forward in undo time                    |
| `:undolist`   | list undo branches                         |
| `.`           | repeat last change (with new count/motion) |
| `;`           | repeat last `f`/`t` search                 |

---

## Insert-mode niceties

| Key                         | Effect                                                  |
| --------------------------- | ------------------------------------------------------- |
| `<C-w>`                     | delete word before cursor                               |
| `<C-u>`                     | delete to start of line (insert)                        |
| `<C-o>`                     | execute one normal-mode command, return to insert       |
| `<C-r>`                     | paste register (e.g. `<C-r>"` last yank)                |
| `<C-r>=`                    | expression register (calculator: `=<C-r>=35*12<CR>`)    |
| `<C-a>` / `<C-x>`           | increment / decrement number under cursor               |
| `<C-t>` / `<C-d>`           | indent / dedent current line                            |
| `<C-n>` / `<C-p>`           | keyword completion (built-in omni popup)                |
| `<C-x><C-l>` / `<C-x><C-f>` | line completion / file path completion                  |
| `<C-v>{key}`                | insert literal key / char code (e.g. `<C-v>32` = space) |
| `<Esc>gi`                   | re-enter insert at last position                        |

---

## Command-line tricks

| Command               | Effect                                                              |
| --------------------- | ------------------------------------------------------------------- |
| `<C-r><C-w>`          | in `:` — insert word under cursor                                   |
| `<C-r><C-f>`          | in `:` — insert file path under cursor                              |
| `<C-w>`               | in `:` — delete word                                                |
| `q:` / `q/`           | open editable history window                                        |
| `<Up>` / `<Down>`     | browse history                                                      |
| `:g/pattern/d`        | delete all lines matching pattern                                   |
| `:g!/pattern/d`       | delete all lines NOT matching                                       |
| `:g/DEBUG/d`          | remove all debug lines                                              |
| `:v/./d`              | remove all empty lines (from start)                                 |
| `:g/foo/m0`           | move all foo lines to top of file                                   |
| `:g/foo/normal @a`    | run macro on each matching line                                     |
| `:g/TODO/s/foo/bar/g` | substitute only on matching lines                                   |
| `:g/^class/`          | list all class definitions (like ctags-lite)                        |
| `:5,10s/x/y/g`        | substitute lines 5–10                                               |
| `:%s/$/;/g`           | append `;` to every line                                            |
| `:%s/^\s*//g`         | strip leading whitespace everywhere                                 |
| `:%s/\s\+$//e`        | strip trailing whitespace everywhere (`e` = no error when no match) |
| `:Retab`              | fix indentation tabs↔spaces                                         |
| `:wa`                 | write all changed buffers                                           |
| `:x`                  | write only if changed, then quit                                    |

---

## Quickfix, location lists, jumps

| Key                               | Effect                                    |
| --------------------------------- | ----------------------------------------- |
| `:copen` / `:cclose`              | open / close quickfix window              |
| `:cnext` / `:cprev` (`:cn`/`:cp`) | next / previous quickfix item             |
| `<C-w><Enter>`                    | in quickfix — open item in a new window   |
| `:lopen` / `:lnext` / `:lprev`    | same, but per-window location list        |
| `:grep -r pattern .`              | populate quickfix from grep               |
| `:make`                           | run `make`, populate quickfix with errors |
| `:cnfile` / `:cpfile`             | jump to first entry of next / prev file   |
| `:cdo s/old/new/g`                | substitute across all quickfix entries    |
| `:vimgrep /pattern/ **/*.py`      | search many files into quickfix           |

---

## NeoVim built-in LSP (defaults in recent versions)

| Key                    | Effect                             |
| ---------------------- | ---------------------------------- |
| `K`                    | hover docs                         |
| `grr` / `grn`          | references / rename                |
| `gri` / `gra`          | implementations / code actions     |
| `gO`                   | document symbols outline           |
| `[d` / `]d`            | previous / next diagnostic         |
| `<C-w>d`               | open float window with diagnostics |
| `:LspRestart` (plugin) | restart LSP server                 |

_Most people use a plugin like `nvim-lspconfig` + `telescope` for pickers — the keymaps above are stock NeoVim 0.10+. Check yours with `:h default-mappings`._

---

## Folding

| Key         | Effect                                   |
| ----------- | ---------------------------------------- |
| `za`        | toggle fold under cursor                 |
| `zo` / `zc` | open / close fold                        |
| `zR` / `zM` | open / close ALL folds                   |
| `zr` / `zm` | reduce / increase fold level             |
| `zE`        | eliminate all folds in buffer            |
| `[z` / `]z` | jump to start / end of current open fold |
| `zf`        | create fold from motion / selection      |

---

## Diff & version control built-ins

| Key                          | Effect                                         |
| ---------------------------- | ---------------------------------------------- |
| `:Gdiffsplit` (vim-fugitive) | split diff against git index                   |
| `:diffthis` / `:diffoff`     | enable / disable diff mode                     |
| `[c` / `]c`                  | previous / next diff hunk                      |
| `do` / `dp`                  | obtain / put diff from other buffer            |
| `:G` (fugitive)              | full git status buffer — stage/commit from vim |

---

## Terminal inside NeoVim

| Key                             | Effect                                                |
| ------------------------------- | ----------------------------------------------------- |
| `:term` / `:10split term://zsh` | terminal in split                                     |
| `<C-\><C-n>`                    | exit terminal to normal mode (why nobody can escape!) |
| `I` (in term buffer)            | back to terminal insert mode                          |
| `<C-w>N`                        | enter normal mode within terminal buffer              |
| `:term cmd`                     | run command directly in terminal                      |
| `:%!python3`                    | pipe entire buffer through a command                  |
| `:'<,'>!jq .`                   | pretty-print JSON selection with jq                   |

---

## Misc gems

| Key                                      | Effect                                                         |
| ---------------------------------------- | -------------------------------------------------------------- |
| `ga`                                     | show character code under cursor                               |
| `g ctrl-g`                               | byte/word/line count of file                                   |
| `:normal! {keys}`                        | run normal-mode keys on every line via `:g`                    |
| `<C-g>`                                  | show filename, position, and % in file                         |
| `gx`                                     | open URL under cursor                                          |
| `gf`                                     | open file under cursor (`:h gf`, handles `#include` etc.)      |
| `gF`                                     | open file under cursor at the line number after it (`file:42`) |
| `<C-v>` `u{hex}`                         | insert Unicode char by codepoint                               |
| `:mksession ~/x.vim` / `:source ~/x.vim` | save / restore session                                         |
| `:set relativenumber?`                   | check an option's value                                        |
| `:verbose map gd`                        | find out _where_ a mapping was defined                         |
| `:h ctrl-w_d`                            | help for any key (`:h ^w` prefix works)                        |
| `:h :s`                                  | help for any ex command                                        |
| `:Telescope`                             | (with telescope.nvim) fuzzy find everything                    |

---

## Recommended `vim.keymap.set` quality-of-life remaps

```lua
local map = vim.keymap.set
vim.g.mapleader = " "

map("n", "<Esc><Esc>", "<cmd>noh<CR>")           -- clear search highlight
map("n", "<C-d>", "<C-d>zz")                       -- keep cursor centered when scrolling
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzz")                               -- keep search centered
map("n", "N", "Nzz")
map("n", "J", "mzJ`z")                             -- join lines without moving cursor
map("v", "J", ":m '>+1<CR>gv=gv")                  -- move selection down
map("v", "K", ":m '<-2<CR>gv=gv")                  -- move selection up
map("n", "x", "\"_x")                              -- delete char, don't clobber register
map("n", "Y", "y$")                                -- make Y behave like C/D
map("n", "<C-k>", "<cmd>cnext<CR>zz")              -- quickfix navigation
map("n", "<C-j>", "<cmd>cprev<CR>zz")
map("n", "<leader>sv", "<cmd>vsplit<CR>")          -- quick splits
map("n", "<leader>sh", "<cmd>split<CR>")
map("n", "<leader>w", "<cmd>w<CR>")                -- save
map("i", "jk", "<Esc>")                            -- Esc without leaving home row
map({"n","v"}, "<leader>y", "\"+y")                -- clipboard yank/paste
map({"n","v"}, "<leader>p", "\"+p")
map("n", "<C-h>", "<C-w>h")                        -- no arrow keys → muscle memory
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
```

---

## Habits worth building

1. **Think in motions, not keys.** `ciw` = "change inside word". Once grammar clicks, you stop memorizing.
2. **Use `.` religiously.** Any change followed by `.` repeats it — a poor man's macro.
3. **Learn text objects before plugins.** `ci(`, `di"`, `cit` will do 80% of what people install plugins for.
4. **`<C-o>` / `<C-i>` = your breadcrumb.** You never "lose your place" again.
5. **`zz` after every jump.** Add it to your `n`, `<C-d>`, `<C-u>` mappings.
6. **`:g` is a superpower.** `:g/DEBUG/d` beats 50 manual deletions.
7. **`gn` for refactor-by-search.** Search `/foo`, then `c`gn`new`<Esc>`, then `.` for each match.
8. **`mksession` for long projects.** Come back to exactly your window layout.

---

## When you feel "there must be a faster way"

- **Repeat on many lines?** → macro or `:g`/`:normal`
- **Same change in many places?** → search + `cgn` + `.`
- **Moving between files often?** → `<C-o>`, marks, `:b <Tab>`
- **Typing long paths?** → `<C-x><C-f>` in insert mode
- **Editing JSON/CSV columns?** → `<C-v>` block mode
- **Deleting everything after a char on many lines?** → `:g/x/normal dfx`

_Last updated: by NIXA. Want anything added — plugins (telescope, treesitter, harpoon), LSP workflows, or a "beginner traps" section — just ask._
