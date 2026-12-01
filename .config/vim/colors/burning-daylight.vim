" Burning Daylight — Light Color Theme for Vim & Neovim
" Standalone portable colorscheme (no plugins or internet required).
" Drop into ~/.vim/colors/ (Vim) or ~/.config/nvim/colors/ (Neovim).

set background=light
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'burning-daylight'

" Core Editor UI
hi Normal           guifg=#3B4254 guibg=#FAF9F6 ctermfg=238 ctermbg=255
hi NormalNC         guifg=#3B4254 guibg=#FAF9F6 ctermfg=238 ctermbg=255
hi NormalFloat      guifg=#3B4254 guibg=#FFFFFF ctermfg=238 ctermbg=231
hi FloatBorder      guifg=#D4CFC4 guibg=#FFFFFF ctermfg=252 ctermbg=231
hi EndOfBuffer      guifg=#DCD7CD guibg=#FAF9F6 ctermfg=253 ctermbg=255
hi NonText          guifg=#CFCBC2               ctermfg=251
hi SpecialKey       guifg=#CFCBC2               ctermfg=251
hi Whitespace       guifg=#CFCBC2               ctermfg=251
hi Cursor           guifg=#FAF9F6 guibg=#C81D3D ctermfg=255 ctermbg=161
hi CursorLine       guibg=#F2EFE9               ctermbg=254 cterm=NONE
hi CursorColumn     guibg=#F2EFE9               ctermbg=254
hi ColorColumn      guibg=#F2EFE9               ctermbg=254
hi LineNr           guifg=#B2B5BF guibg=#FAF9F6 ctermfg=249 ctermbg=255
hi LineNrAbove      guifg=#B2B5BF guibg=#FAF9F6 ctermfg=249 ctermbg=255
hi LineNrBelow      guifg=#B2B5BF guibg=#FAF9F6 ctermfg=249 ctermbg=255
hi CursorLineNr     guifg=#C81D3D guibg=#F2EFE9 gui=bold ctermfg=161 ctermbg=254 cterm=bold
hi SignColumn       guifg=#9499A6 guibg=#FAF9F6 ctermfg=246 ctermbg=255
hi FoldColumn       guifg=#9499A6 guibg=#FAF9F6 ctermfg=246 ctermbg=255
hi Folded           guifg=#6A7182 guibg=#ECE9E2 ctermfg=243 ctermbg=254
hi VertSplit        guifg=#DCD7CD guibg=#FAF9F6 ctermfg=253 ctermbg=255
hi WinSeparator     guifg=#DCD7CD guibg=#FAF9F6 ctermfg=253 ctermbg=255

" Selection, Search & Matching
hi Visual           guibg=#C6EAE5               ctermbg=152
hi VisualNOS        guibg=#D9F2EE               ctermbg=152
hi Search           guifg=#3B4254 guibg=#F7D4B0 ctermfg=238 ctermbg=223
hi IncSearch        guifg=#FAF9F6 guibg=#C81D3D gui=bold ctermfg=255 ctermbg=161 cterm=bold
hi CurSearch        guifg=#FAF9F6 guibg=#C81D3D gui=bold ctermfg=255 ctermbg=161 cterm=bold
hi MatchParen       guifg=#C81D3D guibg=#C6EAE5 gui=bold ctermfg=161 ctermbg=152 cterm=bold

" Statusline, Tabline & Menus
hi StatusLine       guifg=#3B4254 guibg=#E6E2DA gui=NONE ctermfg=238 ctermbg=254 cterm=NONE
hi StatusLineNC     guifg=#6A7182 guibg=#EFECE6 gui=NONE ctermfg=243 ctermbg=255 cterm=NONE
hi TabLine          guifg=#636A7B guibg=#ECE9E2 gui=NONE ctermfg=242 ctermbg=254 cterm=NONE
hi TabLineSel       guifg=#3B4254 guibg=#FAF9F6 gui=bold ctermfg=238 ctermbg=255 cterm=bold
hi TabLineFill      guibg=#E6E2DA               ctermbg=254
hi Pmenu            guifg=#3B4254 guibg=#FFFFFF ctermfg=238 ctermbg=231
hi PmenuSel         guifg=#3B4254 guibg=#C6EAE5 gui=bold ctermfg=238 ctermbg=152 cterm=bold
hi PmenuSbar        guibg=#ECE9E2               ctermbg=254
hi PmenuThumb       guibg=#9499A6               ctermbg=246
hi WildMenu         guifg=#FAF9F6 guibg=#0E9A8F ctermfg=255 ctermbg=30

" Messages & Diagnostics
hi Title            guifg=#007685 gui=bold      ctermfg=30 cterm=bold
hi Directory        guifg=#1D4ED8               ctermfg=26
hi ErrorMsg         guifg=#C81D3D guibg=#FAF9F6 gui=bold ctermfg=161 ctermbg=255 cterm=bold
hi WarningMsg       guifg=#C4450E               ctermfg=166
hi MoreMsg          guifg=#0D7A49               ctermfg=29
hi ModeMsg          guifg=#007685 gui=bold      ctermfg=30 cterm=bold
hi Question         guifg=#007685               ctermfg=30

" Diff
hi DiffAdd          guibg=#D9F0E3               ctermbg=151
hi DiffChange       guibg=#DCE6F7               ctermbg=189
hi DiffDelete       guifg=#C81D3D guibg=#F7DCE2 ctermfg=161 ctermbg=224
hi DiffText         guibg=#B8CEF2               ctermbg=153

" Syntax Highlighting
hi Comment          guifg=#6A7182 gui=italic    ctermfg=243 cterm=italic
hi Constant         guifg=#C4450E               ctermfg=166
hi String           guifg=#9C5B00               ctermfg=130
hi Character        guifg=#C4450E               ctermfg=166
hi Number           guifg=#C4450E               ctermfg=166
hi Float            guifg=#C4450E               ctermfg=166
hi Boolean          guifg=#007685               ctermfg=30
hi Identifier       guifg=#3B4254               ctermfg=238
hi Function         guifg=#1D4ED8               ctermfg=26
hi Statement        guifg=#8A24B5               ctermfg=97
hi Conditional      guifg=#8A24B5               ctermfg=97
hi Repeat           guifg=#8A24B5               ctermfg=97
hi Label            guifg=#8A24B5               ctermfg=97
hi Operator         guifg=#4D5569               ctermfg=240
hi Keyword          guifg=#8A24B5               ctermfg=97
hi Exception        guifg=#8A24B5               ctermfg=97
hi PreProc          guifg=#8A24B5               ctermfg=97
hi Include          guifg=#8A24B5               ctermfg=97
hi Define           guifg=#8A24B5               ctermfg=97
hi Macro            guifg=#8A24B5               ctermfg=97
hi PreCondit        guifg=#8A24B5               ctermfg=97
hi Type             guifg=#007685               ctermfg=30
hi StorageClass     guifg=#8A24B5               ctermfg=97
hi Structure        guifg=#007685               ctermfg=30
hi Typedef          guifg=#007685               ctermfg=30
hi Special          guifg=#C4450E               ctermfg=166
hi SpecialChar      guifg=#C4450E               ctermfg=166
hi Tag              guifg=#0D7A49               ctermfg=29
hi Delimiter        guifg=#636A7B               ctermfg=242
hi SpecialComment   guifg=#6A7182 gui=italic    ctermfg=243 cterm=italic
hi Debug            guifg=#C81D3D               ctermfg=161
hi Underlined       guifg=#1D4ED8 gui=underline ctermfg=26 cterm=underline
hi Ignore           guifg=#9499A6               ctermfg=246
hi Error            guifg=#C81D3D guibg=NONE    ctermfg=161
hi Todo             guifg=#FAF9F6 guibg=#9C5B00 gui=bold ctermfg=255 ctermbg=130 cterm=bold

" Neovim Diagnostics, Tree-sitter & LSP
if has('nvim')
  hi DiagnosticError          guifg=#C81D3D ctermfg=161
  hi DiagnosticWarn           guifg=#C4450E ctermfg=166
  hi DiagnosticInfo           guifg=#1D4ED8 ctermfg=26
  hi DiagnosticHint           guifg=#007685 ctermfg=30
  hi DiagnosticUnderlineError guisp=#C81D3D gui=undercurl
  hi DiagnosticUnderlineWarn  guisp=#C4450E gui=undercurl
  hi DiagnosticUnderlineInfo  guisp=#1D4ED8 gui=undercurl
  hi DiagnosticUnderlineHint  guisp=#007685 gui=undercurl

  hi! link @comment           Comment
  hi! link @keyword           Keyword
  hi! link @string            String
  hi! link @string.escape     SpecialChar
  hi! link @number            Number
  hi! link @boolean           Boolean
  hi! link @constant          Constant
  hi! link @constant.builtin  Boolean
  hi! link @type              Type
  hi! link @type.builtin      Type
  hi! link @function          Function
  hi! link @function.builtin  Type
  hi! link @function.method   Function
  hi! link @variable          Identifier
  hi! link @variable.builtin  Special
  hi! link @variable.member   Identifier
  hi! link @property          Identifier
  hi! link @operator          Operator
  hi! link @punctuation       Delimiter
  hi! link @tag               Tag
  hi! link @tag.attribute     Function
  hi! link @markup.heading    Title
  hi! link @markup.link       Underlined
  hi! link @markup.raw        Tag
  hi! link @lsp.type.class    Type
  hi! link @lsp.type.struct   Type
  hi! link @lsp.type.type     Type
  hi! link @lsp.type.function Function
  hi! link @lsp.type.method   Function
  hi! link @lsp.type.keyword  Keyword
  hi! link @lsp.type.variable Identifier
  hi! link @lsp.type.property Identifier
  hi! link @lsp.type.macro    Macro

  let g:terminal_color_0  = '#3B4254'
  let g:terminal_color_1  = '#C81D3D'
  let g:terminal_color_2  = '#0D7A49'
  let g:terminal_color_3  = '#9C5B00'
  let g:terminal_color_4  = '#1D4ED8'
  let g:terminal_color_5  = '#8A24B5'
  let g:terminal_color_6  = '#007685'
  let g:terminal_color_7  = '#636A7B'
  let g:terminal_color_8  = '#6A7182'
  let g:terminal_color_9  = '#DC3252'
  let g:terminal_color_10 = '#129459'
  let g:terminal_color_11 = '#C4450E'
  let g:terminal_color_12 = '#3468F0'
  let g:terminal_color_13 = '#A33ED0'
  let g:terminal_color_14 = '#0591A3'
  let g:terminal_color_15 = '#4D5569'
endif
