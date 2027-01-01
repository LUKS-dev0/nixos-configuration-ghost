" umbra — grayscale colorscheme for the terminal ramp
" Ramp comes from ~/Documents/cheatsheets/colors.md; matches the alacritty theme.
" Semantic rule (same as zsh/alacritty): brightness = importance, nothing hue-based.

hi clear
if exists('syntax_on') | syntax reset | endif
set termguicolors
let g:colors_name = 'umbra'

" --- ramp ---
let s:bg       = '#121212' " background (alacritty primary)
let s:bgtree   = '#101010' " neo-tree panel
let s:bgline   = '#161616' " cursorline / colorcolumn
let s:bgfloat  = '#1a1a1a' " floats, popups
let s:bgpanel  = '#1e1e1e' " statusline, footer
let s:fg       = '#dddddd' " default foreground (alacritty primary)
let s:g0       = '#010101'
let s:g1       = '#070707'
let s:g2       = '#141414'
let s:g3       = '#222222'
let s:g4       = '#323232' " bright.black  — faint (line numbers)
let s:g5       = '#424242'
let s:g6       = '#454545' " red slot      — dimmest visible (deleted)
let s:g7       = '#545454' " bright.cyan   — comments, hints
let s:g8       = '#656565' " blue slot     — info
let s:g9       = '#787878' " keywords
let s:g10      = '#7e7e7e'
let s:g11      = '#8a8a8a' " punctuation
let s:g12      = '#9e9e9e' " warnings, types, git change
let s:g13      = '#acacac' " yellow slot   — functions
let s:g14      = '#b1b1b1'
let s:g15      = '#c0c0c0' " green slot    — executable/added
let s:g16      = '#c6c6c6' " variables, diff add
let s:g17      = '#dadada' " operators
let s:g18      = '#e0e0e0' " white slot    — cursor fg
let s:g19      = '#efefef' " strings
let s:g20      = '#ffffff' " loud — numbers, errors, search

" helper: hi <group> guifg=? guibg=? gui=?
fun! s:Hi(group, fg, bg, attr) abort
  let cmd = 'hi ' . a:group
  if a:fg !=# '' | let cmd .= ' guifg=' . a:fg | else | let cmd .= ' guifg=NONE' | endif
  if a:bg !=# '' | let cmd .= ' guibg=' . a:bg | else | let cmd .= ' guibg=NONE' | endif
  if a:attr !=# '' | let cmd .= ' gui=' . a:attr . ' cterm=' . a:attr | else | let cmd .= ' gui=NONE cterm=NONE' | endif
  execute cmd
endfun

" --- core UI ---
call s:Hi('Normal',        s:fg,    s:bg,       '')
call s:Hi('NormalFloat',   s:fg,    s:bgfloat,  '')
call s:Hi('FloatBorder',   s:g11,   s:bgfloat,  '')
call s:Hi('NormalNC',      s:g14,   s:bg,       '')
call s:Hi('Visual',        s:bg,    s:fg,       '')
call s:Hi('VisualNOS',     s:bg,    s:fg,       '')
call s:Hi('Cursor',        s:bg,    s:g18,      '')
call s:Hi('CursorLine',    '',      s:bgline,   '')
call s:Hi('CursorColumn',  '',      s:bgline,   '')
call s:Hi('ColorColumn',   '',      s:bgline,   '')
call s:Hi('CursorLineNr',  s:g18,   s:bgline,   'bold')
call s:Hi('LineNr',        s:g4,    '',         '')
call s:Hi('SignColumn',    '',      s:bg,       '')
call s:Hi('VertSplit',     s:g3,    '',         '')
call s:Hi('WinSeparator',  s:g3,    '',         '')
call s:Hi('StatusLine',    s:fg,    s:bgpanel,  '')
call s:Hi('StatusLineNC',  s:g9,    s:bgpanel,  '')
call s:Hi('TabLine',       s:g9,    s:bgpanel,  '')
call s:Hi('TabLineSel',    s:bg,    s:fg,       '')
call s:Hi('TabLineFill',   '',      s:bgpanel,  '')
call s:Hi('EndOfBuffer',   s:bg,    s:bg,       '')
call s:Hi('NonText',       s:g4,    '',         '')
call s:Hi('Whitespace',    s:g4,    '',         '')
call s:Hi('Conceal',       s:g9,    '',         '')
call s:Hi('MatchParen',    s:g20,   s:bgline,   'bold')
call s:Hi('Directory',     s:g16,   '',         'bold')
call s:Hi('Title',         s:g18,   '',         'bold')
call s:Hi('Folded',        s:g9,    s:bgline,   '')
call s:Hi('FoldColumn',    s:g4,    '',         '')

" --- search ---
" dimmer bg than cursor (#e0e0e0) so the match stays visible under the cursor
call s:Hi('Search',          s:bg,  s:g15,   'bold,italic')
call s:Hi('IncSearch',       s:bg,  s:g20,   'bold')
call s:Hi('CurSearch',       s:bg,  s:g20,   'bold')
call s:Hi('Substitute',      s:bg,  s:g13,   'bold')

" --- messages ---
call s:Hi('ErrorMsg',     s:g20, '', 'bold')
call s:Hi('WarningMsg',   s:g12, '', 'bold')
call s:Hi('ModeMsg',      s:g14, '', '')
call s:Hi('MoreMsg',      s:g16, '', 'bold')
call s:Hi('Question',     s:g16, '', '')

" --- popup menu ---
call s:Hi('Pmenu',        s:fg,  s:bgfloat, '')
call s:Hi('PmenuSel',     s:bg,  s:fg,      'bold')
call s:Hi('PmenuSbar',    '',    s:bgfloat, '')
call s:Hi('PmenuThumb',   '',    s:g9,      '')
call s:Hi('WildMenu',     s:bg,  s:fg,      '')

" --- diff (add/change/delete mirror the eza mapping) ---
call s:Hi('DiffAdd',      s:g16, s:g1,      '')
call s:Hi('DiffChange',   s:g12, s:g1,      '')
call s:Hi('DiffDelete',   s:g6,  s:g1,      '')
call s:Hi('DiffText',     s:g20, s:g3,      'bold')
call s:Hi('Added',        s:g16, '',        '')
call s:Hi('Changed',      s:g12, '',        '')
call s:Hi('Removed',      s:g6,  '',        '')

" --- syntax (brightness hierarchy) ---
call s:Hi('Comment',      s:g7,  '', 'italic')
call s:Hi('String',       s:g19, '', '')
call s:Hi('Character',    s:g19, '', '')
call s:Hi('Number',       s:g20, '', 'bold')
call s:Hi('Boolean',      s:g20, '', 'bold')
call s:Hi('Float',        s:g20, '', 'bold')
call s:Hi('Keyword',      s:g9,  '', '')
call s:Hi('Conditional',  s:g9,  '', '')
call s:Hi('Repeat',       s:g9,  '', '')
call s:Hi('Label',        s:g9,  '', '')
call s:Hi('Exception',    s:g9,  '', 'bold')
call s:Hi('Function',     s:g19, '', 'bold')
call s:Hi('Identifier',   s:g17, '', '')
call s:Hi('Variable',     s:g17, '', '')
call s:Hi('Constant',     s:g14, '', '')
call s:Hi('Type',         s:g12, '', '')
call s:Hi('Structure',    s:g12, '', '')
call s:Hi('Typedef',      s:g12, '', '')
call s:Hi('StorageClass', s:g9,  '', '')
call s:Hi('Operator',     s:g17, '', '')
call s:Hi('Delimiter',    s:g11, '', '')
call s:Hi('Punctuation',  s:g11, '', '')
call s:Hi('PreProc',      s:g10, '', '')
call s:Hi('Include',      s:g10, '', '')
call s:Hi('Define',       s:g10, '', '')
call s:Hi('Macro',        s:g13, '', '')
call s:Hi('Special',      s:g18, '', '')
call s:Hi('SpecialChar',  s:g18, '', '')
call s:Hi('Tag',          s:g16, '', '')
call s:Hi('Todo',         s:g20, s:bgline, 'bold')
call s:Hi('Underlined',   s:g16, '', 'underline')
call s:Hi('Bold',         '',    '', 'bold')
call s:Hi('Italic',       '',    '', 'italic')
call s:Hi('Error',        s:g20, '', 'bold')

" --- diagnostics: severity by brightness ---
call s:Hi('DiagnosticError',        s:g20, '', 'bold')
call s:Hi('DiagnosticWarn',         s:g12, '', '')
call s:Hi('DiagnosticInfo',         s:g8,  '', '')
call s:Hi('DiagnosticHint',         s:g7,  '', '')
call s:Hi('DiagnosticVirtualTextError',   s:g20, '', 'bold')
call s:Hi('DiagnosticVirtualTextWarn',    s:g12, '', '')
call s:Hi('DiagnosticVirtualTextInfo',    s:g8,  '', '')
call s:Hi('DiagnosticVirtualTextHint',    s:g7,  '', '')
call s:Hi('DiagnosticUnderlineError', '', '', 'undercurl')
call s:Hi('DiagnosticUnderlineWarn',  '', '', 'undercurl')
call s:Hi('DiagnosticUnderlineInfo',  '', '', 'undercurl')
call s:Hi('DiagnosticUnderlineHint',  '', '', 'undercurl')
hi DiagnosticUnderlineError guisp=#ffffff
hi DiagnosticUnderlineWarn  guisp=#9e9e9e
hi DiagnosticUnderlineInfo  guisp=#656565
hi DiagnosticUnderlineHint  guisp=#545454

" --- gitsigns ---
call s:Hi('GitSignsAdd',    s:g16, '', '')
call s:Hi('GitSignsChange', s:g12, '', '')
call s:Hi('GitSignsDelete', s:g6,  '', '')

" --- treesitter @ groups (modern capture names) ---
call s:Hi('@comment',       s:g7,  '', 'italic')
call s:Hi('@string',        s:g19, '', '')
call s:Hi('@number',        s:g20, '', 'bold')
call s:Hi('@boolean',       s:g20, '', 'bold')
call s:Hi('@keyword',       s:g9,  '', '')
call s:Hi('@keyword.function', s:g9, '', '')
call s:Hi('@keyword.operator', s:g17, '', '')
call s:Hi('@function',      s:g19, '', 'bold')
call s:Hi('@function.builtin', s:g10, '', '')
call s:Hi('@method',        s:g19, '', 'bold')
call s:Hi('@constructor',   s:g16, '', '')
call s:Hi('@variable',      s:g17, '', '')
call s:Hi('@variable.builtin', s:g20, '', '')
call s:Hi('@parameter',     s:g14, '', '')
call s:Hi('@field',         s:g17, '', '')
call s:Hi('@property',      s:g17, '', '')
call s:Hi('@type',          s:g12, '', '')
call s:Hi('@type.builtin',  s:g12, '', '')
call s:Hi('@constant',      s:g14, '', '')
call s:Hi('@constant.builtin', s:g18, '', 'bold')
call s:Hi('@operator',      s:g17, '', '')
call s:Hi('@punctuation.bracket', s:g11, '', '')
call s:Hi('@punctuation.delimiter', s:g11, '', '')
call s:Hi('@label',         s:g17,  '', '')

" assembly: registers/labels otherwise blend with opcodes
highlight default @register guifg=#ffffff
" asm grammar maps (reg) -> @variable.builtin; bright like registers
highlight default @variable.builtin guifg=#ffffff
highlight default @label guifg=#e0e0e0
call s:Hi('@tag',           s:g16, '', '')
call s:Hi('@attribute',     s:g10, '', '')
call s:Hi('@escape',        s:g18, '', '')

" --- LSP semantic tokens ---
call s:Hi('@lsp.type.namespace',       s:g12, '', '')
call s:Hi('@lsp.type.type',            s:g12, '', '')
call s:Hi('@lsp.type.class',           s:g12, '', '')
call s:Hi('@lsp.type.enum',            s:g12, '', '')
call s:Hi('@lsp.type.interface',       s:g12, '', '')
call s:Hi('@lsp.type.struct',          s:g12, '', '')
call s:Hi('@lsp.type.parameter',       s:g14, '', '')
call s:Hi('@lsp.type.variable',        s:g17, '', '')
call s:Hi('@lsp.type.property',        s:g17, '', '')
call s:Hi('@lsp.type.function',        s:g19, '', 'bold')
call s:Hi('@lsp.type.method',          s:g19, '', 'bold')
call s:Hi('@lsp.type.macro',           s:g13, '', '')
call s:Hi('@lsp.type.keyword',         s:g9,  '', '')
call s:Hi('@lsp.type.comment',         s:g7,  '', 'italic')
call s:Hi('@lsp.type.string',          s:g19, '', '')
call s:Hi('@lsp.type.number',          s:g20, '', 'bold')
call s:Hi('@lsp.type.operator',        s:g17, '', '')
call s:Hi('@lsp.mod.deprecated',       s:g9,  '', 'strikethrough')

" --- telescope ---
call s:Hi('TelescopeBorder',          s:g11, s:bgfloat, '')
call s:Hi('TelescopeNormal',          s:fg,  s:bgfloat, '')
call s:Hi('TelescopeSelection',       s:bg,  s:fg,      'bold')
call s:Hi('TelescopeMatching',        s:g20, '',        'bold')
call s:Hi('TelescopePromptBorder',    s:g11, s:bgfloat, '')
call s:Hi('TelescopePromptTitle',     s:bg,  s:fg,      'bold')
call s:Hi('TelescopeResultsTitle',    s:g9,  s:bgfloat, '')
call s:Hi('TelescopePreviewTitle',    s:g9,  s:bgfloat, '')

" --- trouble ---
call s:Hi('TroubleText',     s:g14, '', '')
call s:Hi('TroubleCount',    s:g20, '', 'bold')
call s:Hi('TroubleNormal',   s:fg,  '', '')

" --- neo-tree ---
call s:Hi('NeoTreeNormal',        s:g14, s:bgtree,'')
call s:Hi('NeoTreeNormalNC',      s:g14, s:bgtree,'')
call s:Hi('NeoTreeEndOfBuffer',   s:bgtree, s:bgtree,'')
call s:Hi('NeoTreeDirectoryName', s:g16, s:bgtree,'')
call s:Hi('NeoTreeDirectoryIcon', s:g16, s:bgtree,'')
call s:Hi('NeoTreeFileName',      s:g14, s:bgtree,'')
call s:Hi('NeoTreeRootName',      s:g18, s:bgtree,'bold')
call s:Hi('NeoTreeGitModified',   s:g12, s:bgtree,'')
call s:Hi('NeoTreeGitAdded',      s:g16, s:bgtree,'')
call s:Hi('NeoTreeGitDeleted',    s:g6,  s:bgtree,'')
call s:Hi('NeoTreeGitUntracked',  s:g9,  s:bgtree,'')

" --- lualine fallback (theme = auto reads these) ---
call s:Hi('lualine_a_normal',     s:bg, s:fg, 'bold')
call s:Hi('lualine_b_normal',     s:fg, s:bgpanel, '')
call s:Hi('lualine_c_normal',     s:g14, s:bg, '')

" --- terminal palette: mirror the alacritty grays ---
let s:term = [
      \ s:bg,
      \ s:g6,
      \ s:g15,
      \ s:g13,
      \ s:g8,
      \ s:g8,
      \ s:g14,
      \ s:g18,
      \ s:g4,
      \ s:g20,
      \ s:g20,
      \ s:g20,
      \ s:g3,
      \ s:g20,
      \ s:g7,
      \ s:g20
      \ ]
for s:i in range(16)
  execute 'let g:terminal_color_' . s:i . " = '" . s:term[s:i] . "'"
endfor

" --- misc plugins ---
call s:Hi('WhichKey',          s:g16, '', '')
call s:Hi('WhichKeyDesc',      s:g14, '', '')
call s:Hi('WhichKeyGroup',     s:g13, '', '')
call s:Hi('WhichKeySeparator', s:g7,  '', '')
call s:Hi('TodoFgFix',         s:g20, '', 'bold')
call s:Hi('TodoFgWarn',        s:g12, '', 'bold')
call s:Hi('TodoFgNote',        s:g16, '', '')
call s:Hi('IblIndent',         s:g3,  '', '')
call s:Hi('IblScope',          s:g5,  '', '')

" --- nvim-cmp ---
call s:Hi('CmpDocumentation',       s:fg,  s:bgfloat, '')
call s:Hi('CmpDocumentationBorder', s:g11, s:bgfloat, '')
call s:Hi('CmpItemAbbr',            s:fg,  s:bgfloat, '')
call s:Hi('CmpItemAbbrDeprecated',  s:g7,  s:bgfloat, 'strikethrough')
call s:Hi('CmpItemAbbrMatch',       s:g20, s:bgfloat, 'bold')
call s:Hi('CmpItemAbbrMatchFuzzy',  s:g18, s:bgfloat, '')
call s:Hi('CmpItemMenu',            s:g9,  s:bgfloat, '')
call s:Hi('CmpItemKindText',        s:g14, s:bgfloat, '')
call s:Hi('CmpItemKindMethod',      s:g15, s:bgfloat, '')
call s:Hi('CmpItemKindFunction',    s:g15, s:bgfloat, '')
call s:Hi('CmpItemKindConstructor', s:g15, s:bgfloat, '')
call s:Hi('CmpItemKindField',       s:g17, s:bgfloat, '')
call s:Hi('CmpItemKindVariable',    s:g17, s:bgfloat, '')
call s:Hi('CmpItemKindClass',       s:g12, s:bgfloat, '')
call s:Hi('CmpItemKindInterface',   s:g12, s:bgfloat, '')
call s:Hi('CmpItemKindModule',      s:g13, s:bgfloat, '')
call s:Hi('CmpItemKindProperty',    s:g17, s:bgfloat, '')
call s:Hi('CmpItemKindUnit',        s:g18, s:bgfloat, '')
call s:Hi('CmpItemKindValue',       s:g18, s:bgfloat, '')
call s:Hi('CmpItemKindEnum',        s:g12, s:bgfloat, '')
call s:Hi('CmpItemKindKeyword',     s:g9,  s:bgfloat, '')
call s:Hi('CmpItemKindSnippet',     s:g14, s:bgfloat, '')
call s:Hi('CmpItemKindColor',       s:g18, s:bgfloat, '')
call s:Hi('CmpItemKindFile',        s:g16, s:bgfloat, '')
call s:Hi('CmpItemKindReference',   s:g16, s:bgfloat, '')
call s:Hi('CmpItemKindFolder',      s:g16, s:bgfloat, '')
call s:Hi('CmpItemKindEnumMember',  s:g12, s:bgfloat, '')
call s:Hi('CmpItemKindConstant',    s:g18, s:bgfloat, '')
call s:Hi('CmpItemKindStruct',      s:g12, s:bgfloat, '')
call s:Hi('CmpItemKindEvent',       s:g13, s:bgfloat, '')
call s:Hi('CmpItemKindOperator',    s:g17, s:bgfloat, '')
call s:Hi('CmpItemKindTypeParameter', s:g12, s:bgfloat, '')

" --- gitsigns extras (sign column + inline blame) ---
call s:Hi('GitSignsAddNr',       s:g16, '', '')
call s:Hi('GitSignsChangeNr',    s:g12, '', '')
call s:Hi('GitSignsDeleteNr',    s:g6,  '', '')
call s:Hi('GitSignsAddLn',       s:g16, '', '')
call s:Hi('GitSignsChangeLn',    s:g12, '', '')
call s:Hi('GitSignsDeleteLn',    s:g6,  '', '')
call s:Hi('GitSignsCurrentLineBlame', s:g9, '', 'italic')

" --- lazygit (float window) ---
call s:Hi('LazyGitFloat',   s:fg, s:bg, '')
call s:Hi('LazyGitBorder',  s:g11, s:bg, '')

" --- luasnip ---
call s:Hi('LuasnipInsertNodePassive', s:g14, '', '')
call s:Hi('LuasnipInsertNodeActive',  s:g20, s:bgline, '')

" --- misc UI bits various plugins share ---
call s:Hi('FloatTitle',    s:g18, s:bgfloat, 'bold')
call s:Hi('WinBar',        s:g14, '', '')
call s:Hi('WinBarNC',      s:g9,  '', '')
call s:Hi('SnippetTabstop', '', s:bgline, '')
call s:Hi('NotifyINFOTitle', s:g16, '', '')
call s:Hi('NotifyWARNTitle', s:g12, '', '')
call s:Hi('NotifyERRORTitle', s:g20, '', 'bold')

delfunction s:Hi
