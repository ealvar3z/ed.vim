vim9script
# ed.vim - a bare, black "ed(1)" colorscheme for Vim9

# Guard: reset existing highlights
hi clear
if exists('syntax_on')
  syntax reset
endif

g:colors_name = 'ed'

# --- Core palette (monochrome) ---
# Keep everything black/gray. No "colors", just shades.
const BLACK  = '#000000'
const GRAY0  = '#0a0a0a'
const GRAY1  = '#121212'
const GRAY2  = '#1a1a1a'
const GRAY3  = '#2a2a2a'
const GRAY4  = '#3a3a3a'
const GRAY6  = '#6a6a6a'
const GRAY8  = '#8a8a8a'
const WHITE  = '#d0d0d0'

set background=dark

# Avoid firing an autocommand from a previous load while this script is being
# sourced again.
augroup ed_monochrome_syntax
  autocmd!
augroup END

# Enable syntax recognition so comments can be distinguished. All other common
# syntax groups are linked back to Normal below.
syntax enable

# Helper to define highlight groups with gui + cterm fallbacks.
def HL(group: string, fg: string, bg: string, attr: string = 'NONE')
  execute $'hi {group} guifg={fg} guibg={bg} gui={attr} ctermfg=NONE ctermbg=NONE cterm={attr}'
enddef

# --- Editor basics ---
HL('Normal',       WHITE, BLACK)
HL('NonText',      GRAY6, BLACK)
HL('EndOfBuffer',  BLACK, BLACK)
HL('Whitespace',   GRAY4, BLACK)

HL('CursorLine',   'NONE', GRAY0)
HL('CursorColumn', 'NONE', GRAY0)
HL('ColorColumn',  'NONE', GRAY1)

HL('LineNr',       GRAY6, BLACK)
HL('CursorLineNr', WHITE, BLACK)

HL('SignColumn',   'NONE', BLACK)
HL('FoldColumn',   GRAY6, BLACK)
HL('Folded',       GRAY8, BLACK)

HL('StatusLine',   WHITE, GRAY1)
HL('StatusLineNC', GRAY6, GRAY1)
HL('VertSplit',    GRAY3, BLACK)

HL('TabLine',      GRAY6, GRAY1)
HL('TabLineSel',   WHITE, BLACK)
HL('TabLineFill',  GRAY6, GRAY1)

# --- Search / selection (still subtle) ---
HL('Visual',       'NONE', GRAY2)
HL('Search',       BLACK,  GRAY8)
HL('IncSearch',    BLACK,  WHITE)

# --- Messages / prompts ---
HL('ModeMsg',      WHITE, BLACK)
HL('MoreMsg',      WHITE, BLACK)
HL('Question',     WHITE, BLACK)
HL('WarningMsg',   WHITE, BLACK)
HL('ErrorMsg',     WHITE, BLACK, 'bold')

# --- Match parens: dark gray highlighter (your request) ---
HL('MatchParen',   WHITE, GRAY3)

# --- Completion popup, cmdline popup, general popups ---
HL('Pmenu',        WHITE, GRAY1)
HL('PmenuSel',     WHITE, GRAY3)
HL('PmenuSbar',    'NONE', GRAY2)
HL('PmenuThumb',   'NONE', GRAY4)

# Vim 9+ floating windows (help popups, hover, etc)
HL('NormalFloat',  WHITE, GRAY1)
HL('FloatBorder',  GRAY6, GRAY1)
HL('FloatTitle',   WHITE, GRAY1, 'bold')

# Cmdline completion (wildmenu)
HL('WildMenu',     WHITE, GRAY3)

# --- Diagnostics/LSP (make them quiet; keep monochrome) ---
HL('DiagnosticError', WHITE, BLACK)
HL('DiagnosticWarn',  WHITE, BLACK)
HL('DiagnosticInfo',  WHITE, BLACK)
HL('DiagnosticHint',  WHITE, BLACK)
HL('DiagnosticOk',    WHITE, BLACK)

# --- Comments: the only syntax element distinguished from Normal ---
execute $'hi Comment guifg={GRAY6} guibg={BLACK} gui=NONE ctermfg=242 ctermbg=NONE cterm=NONE'
hi link SpecialComment Comment
hi link Todo Comment

# --- Common syntax groups: force everything else to Normal ---
for g in [
  'Constant', 'String', 'Character', 'Number', 'Boolean', 'Float',
  'Identifier', 'Function', 'Statement', 'Conditional', 'Repeat', 'Label',
  'Operator', 'Keyword', 'Exception', 'PreProc', 'Include', 'Define', 'Macro',
  'PreCondit', 'Type', 'StorageClass', 'Structure', 'Typedef', 'Special',
  'SpecialChar', 'Tag', 'Delimiter', 'Debug', 'Underlined', 'Ignore', 'Error'
]
  execute $'hi link {g} Normal'
endfor

# Filetype syntax scripts can define their own highlight groups instead of
# linking through the common groups above. Flatten those groups after each
# syntax load, preserving only comments.
def MonochromeSyntax()
  var comments: list<string> = []
  var code: list<string> = []

  for line in split(execute('silent syntax list'), "\n")
    var group = matchstr(line, '^\S\+\ze\s\+xxx')
    if empty(group)
      continue
    endif

    var target = synIDattr(synIDtrans(hlID(group)), 'name')
    if group =~? '\%(comment\|todo\)' || index(['Comment', 'SpecialComment', 'Todo'], target) >= 0
      add(comments, group)
    else
      add(code, group)
    endif
  endfor

  for group in code
    execute $'hi! link {group} Normal'
  endfor
  for group in comments
    execute $'hi! link {group} Comment'
  endfor
enddef

augroup ed_monochrome_syntax
  autocmd!
  autocmd Syntax * MonochromeSyntax()
augroup END

MonochromeSyntax()
