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
hi Normal           guifg=#18202C guibg=#F6F3EC ctermfg=234 ctermbg=255
hi NormalNC         guifg=#18202C guibg=#F6F3EC ctermfg=234 ctermbg=255
hi NormalFloat      guifg=#18202C guibg=#EFEAE0 ctermfg=234 ctermbg=254
hi FloatBorder      guifg=#CFC7B8 guibg=#EFEAE0 ctermfg=250 ctermbg=254
hi EndOfBuffer      guifg=#DDD6C8 guibg=#F6F3EC ctermfg=252 ctermbg=255
hi NonText          guifg=#CFC7B8               ctermfg=250
hi SpecialKey       guifg=#7D8491               ctermfg=244
hi Whitespace       guifg=#DDD6C8               ctermfg=252
hi Cursor           guifg=#F6F3EC guibg=#BE1B36 ctermfg=255 ctermbg=161
hi CursorLine       guibg=#ECE7DD               ctermbg=254 cterm=NONE
hi CursorColumn     guibg=#ECE7DD               ctermbg=254
hi ColorColumn      guibg=#ECE7DD               ctermbg=254
hi LineNr           guifg=#7D8491 guibg=#F6F3EC ctermfg=244 ctermbg=255
hi CursorLineNr     guifg=#18202C guibg=#ECE7DD gui=bold ctermfg=234 ctermbg=254 cterm=bold
hi SignColumn       guifg=#7D8491 guibg=#F6F3EC ctermfg=244 ctermbg=255
hi FoldColumn       guifg=#7D8491 guibg=#F6F3EC ctermfg=244 ctermbg=255
hi Folded           guifg=#646D7A guibg=#E7E1D5 ctermfg=242 ctermbg=253
hi VertSplit        guifg=#DDD6C8 guibg=#F6F3EC ctermfg=252 ctermbg=255
hi WinSeparator     guifg=#DDD6C8 guibg=#F6F3EC ctermfg=252 ctermbg=255

" Selection, Search & Matching
hi Visual           guibg=#C4E1DC               ctermbg=152
hi VisualNOS        guibg=#D6EAE6               ctermbg=152
hi Search           guifg=#18202C guibg=#F0C896 ctermfg=234 ctermbg=222
hi IncSearch        guifg=#F6F3EC guibg=#BE1B36 gui=bold ctermfg=255 ctermbg=161 cterm=bold
hi CurSearch        guifg=#F6F3EC guibg=#BE1B36 gui=bold ctermfg=255 ctermbg=161 cterm=bold
hi MatchParen       guifg=#BE1B36 guibg=#C4E1DC gui=bold ctermfg=161 ctermbg=152 cterm=bold

" Statusline, Tabline & Menus
hi StatusLine       guifg=#F2EFE9 guibg=#1F3B63 gui=NONE ctermfg=255 ctermbg=24 cterm=NONE
hi StatusLineNC     guifg=#5B6473 guibg=#DAD2C4 gui=NONE ctermfg=241 ctermbg=252 cterm=NONE
hi TabLine          guifg=#5B6473 guibg=#E7E1D5 gui=NONE ctermfg=241 ctermbg=253 cterm=NONE
hi TabLineSel       guifg=#18202C guibg=#F6F3EC gui=bold ctermfg=234 ctermbg=255 cterm=bold
hi TabLineFill      guibg=#DAD2C4               ctermbg=252
hi Pmenu            guifg=#18202C guibg=#EFEAE0 ctermfg=234 ctermbg=254
hi PmenuSel         guifg=#18202C guibg=#C4E1DC gui=bold ctermfg=234 ctermbg=152 cterm=bold
hi PmenuSbar        guibg=#E7E1D5               ctermbg=253
hi PmenuThumb       guibg=#7D8491               ctermbg=244
hi WildMenu         guifg=#F6F3EC guibg=#1F7A6E ctermfg=255 ctermbg=29

" Messages & Diagnostics
hi Title            guifg=#1F3B63 gui=bold      ctermfg=24 cterm=bold
hi Directory        guifg=#1A4585               ctermfg=24
hi ErrorMsg         guifg=#BE1B36 guibg=#F6F3EC gui=bold ctermfg=161 ctermbg=255 cterm=bold
hi WarningMsg       guifg=#B53D12               ctermfg=130
hi MoreMsg          guifg=#14664B               ctermfg=29
hi ModeMsg          guifg=#0E5E6B gui=bold      ctermfg=23 cterm=bold
hi Question         guifg=#1A4585               ctermfg=24

" Diff
hi DiffAdd          guibg=#D8ECE3               ctermbg=151
hi DiffChange       guibg=#DCE4F2               ctermbg=189
hi DiffDelete       guifg=#BE1B36 guibg=#F5DCE0 ctermfg=161 ctermbg=224
hi DiffText         guibg=#B8CCE8               ctermbg=153

" Syntax Highlighting
hi Comment          guifg=#646D7A gui=italic    ctermfg=242 cterm=italic
hi Constant         guifg=#B53D12               ctermfg=130
hi String           guifg=#14664B               ctermfg=29
hi Character        guifg=#B53D12               ctermfg=130
hi Number           guifg=#B53D12               ctermfg=130
hi Float            guifg=#B53D12               ctermfg=130
hi Boolean          guifg=#0E5E6B               ctermfg=23
hi Identifier       guifg=#18202C               ctermfg=234
hi Function         guifg=#1A4585               ctermfg=24
hi Statement        guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Conditional      guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Repeat           guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Label            guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Operator         guifg=#3B4454               ctermfg=238
hi Keyword          guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Exception        guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi PreProc          guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Include          guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Define           guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Macro            guifg=#BE1B36               ctermfg=161
hi PreCondit        guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Type             guifg=#0E5E6B               ctermfg=23
hi StorageClass     guifg=#73298A gui=bold      ctermfg=90 cterm=bold
hi Structure        guifg=#0E5E6B               ctermfg=23
hi Typedef          guifg=#0E5E6B               ctermfg=23
hi Special          guifg=#BE1B36               ctermfg=161
hi SpecialChar      guifg=#BE1B36               ctermfg=161
hi Tag              guifg=#BE1B36 gui=bold      ctermfg=161 cterm=bold
hi Delimiter        guifg=#4A5362               ctermfg=240
hi SpecialComment   guifg=#646D7A gui=italic    ctermfg=242 cterm=italic
hi Debug            guifg=#BE1B36               ctermfg=161
hi Underlined       guifg=#1A4585 gui=underline ctermfg=24 cterm=underline
hi Ignore           guifg=#7D8491               ctermfg=244
hi Error            guifg=#BE1B36 guibg=NONE    ctermfg=161
hi Todo             guifg=#F6F3EC guibg=#B53D12 gui=bold ctermfg=255 ctermbg=130 cterm=bold

" Neovim Diagnostics, Tree-sitter & LSP
if has('nvim')
  hi DiagnosticError          guifg=#BE1B36 ctermfg=161
  hi DiagnosticWarn           guifg=#B53D12 ctermfg=130
  hi DiagnosticInfo           guifg=#1A4585 ctermfg=24
  hi DiagnosticHint           guifg=#0E5E6B ctermfg=23
  hi DiagnosticUnderlineError guisp=#BE1B36 gui=undercurl
  hi DiagnosticUnderlineWarn  guisp=#B53D12 gui=undercurl
  hi DiagnosticUnderlineInfo  guisp=#1A4585 gui=undercurl
  hi DiagnosticUnderlineHint  guisp=#0E5E6B gui=undercurl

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
  hi! link @markup.raw        String
  hi! link @lsp.type.class    Type
  hi! link @lsp.type.struct   Type
  hi! link @lsp.type.type     Type
  hi! link @lsp.type.function Function
  hi! link @lsp.type.method   Function
  hi! link @lsp.type.keyword  Keyword
  hi! link @lsp.type.variable Identifier
  hi! link @lsp.type.property Identifier
  hi! link @lsp.type.macro    Macro

  let g:terminal_color_0  = '#232B38'
  let g:terminal_color_1  = '#BE1B36'
  let g:terminal_color_2  = '#14664B'
  let g:terminal_color_3  = '#B53D12'
  let g:terminal_color_4  = '#1A4585'
  let g:terminal_color_5  = '#73298A'
  let g:terminal_color_6  = '#0E5E6B'
  let g:terminal_color_7  = '#5B6473'
  let g:terminal_color_8  = '#646D7A'
  let g:terminal_color_9  = '#D92B48'
  let g:terminal_color_10 = '#1E8563'
  let g:terminal_color_11 = '#D4561E'
  let g:terminal_color_12 = '#2B61B8'
  let g:terminal_color_13 = '#8E3DA8'
  let g:terminal_color_14 = '#167C8C'
  let g:terminal_color_15 = '#38414F'
endif
