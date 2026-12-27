" Midnight Oasis — Dark Color Theme for Vim & Neovim
" Standalone portable colorscheme (no plugins or internet required).
" Drop into ~/.vim/colors/ (Vim) or ~/.config/nvim/colors/ (Neovim).

set background=dark
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'midnight-oasis'

" Truecolor support when available
if has('termguicolors') && &termguicolors
  let s:tgc = 1
endif

" Core Editor UI
hi Normal           guifg=#C5C9D5 guibg=#26262E ctermfg=251 ctermbg=235
hi NormalNC         guifg=#C5C9D5 guibg=#26262E ctermfg=251 ctermbg=235
hi NormalFloat      guifg=#C5C9D5 guibg=#2B2C35 ctermfg=251 ctermbg=236
hi FloatBorder      guifg=#7E89A0 guibg=#2B2C35 ctermfg=103 ctermbg=236
hi EndOfBuffer      guifg=#363A45 guibg=#26262E ctermfg=237 ctermbg=235
hi NonText          guifg=#454B59               ctermfg=238
hi SpecialKey       guifg=#454B59               ctermfg=238
hi Whitespace       guifg=#454B59               ctermfg=238
hi Cursor           guifg=#26262E guibg=#FFF01F ctermfg=235 ctermbg=226
hi CursorLine       guibg=#2E313B               ctermbg=236 cterm=NONE
hi CursorColumn     guibg=#2E313B               ctermbg=236
hi ColorColumn      guibg=#2E313B               ctermbg=236
hi LineNr           guifg=#565E70 guibg=#26262E ctermfg=240 ctermbg=235
hi LineNrAbove      guifg=#565E70 guibg=#26262E ctermfg=240 ctermbg=235
hi LineNrBelow      guifg=#565E70 guibg=#26262E ctermfg=240 ctermbg=235
hi CursorLineNr     guifg=#FFF01F guibg=#2E313B gui=bold ctermfg=226 ctermbg=236 cterm=bold
hi SignColumn       guifg=#7E89A0 guibg=#26262E ctermfg=103 ctermbg=235
hi FoldColumn       guifg=#7E89A0 guibg=#26262E ctermfg=103 ctermbg=235
hi Folded           guifg=#7E89A0 guibg=#363A45 ctermfg=103 ctermbg=237
hi VertSplit        guifg=#363A45 guibg=#26262E ctermfg=237 ctermbg=235
hi WinSeparator     guifg=#363A45 guibg=#26262E ctermfg=237 ctermbg=235

" Selection, Search & Matching
hi Visual           guibg=#30706F               ctermbg=23
hi VisualNOS        guibg=#2C5456               ctermbg=23
hi Search           guifg=#26262E guibg=#F5C864 ctermfg=235 ctermbg=221
hi IncSearch        guifg=#26262E guibg=#FFF01F gui=bold ctermfg=235 ctermbg=226 cterm=bold
hi CurSearch        guifg=#26262E guibg=#FFF01F gui=bold ctermfg=235 ctermbg=226 cterm=bold
hi MatchParen       guifg=#FFF01F guibg=#30706F gui=bold ctermfg=226 ctermbg=23 cterm=bold

" Statusline, Tabline & Menus
hi StatusLine       guifg=#C5C9D5 guibg=#363A45 gui=NONE ctermfg=251 ctermbg=237 cterm=NONE
hi StatusLineNC     guifg=#7E89A0 guibg=#222838 gui=NONE ctermfg=103 ctermbg=235 cterm=NONE
hi TabLine          guifg=#8F9AB2 guibg=#363A45 gui=NONE ctermfg=103 ctermbg=237 cterm=NONE
hi TabLineSel       guifg=#EBEDEB guibg=#26262E gui=bold ctermfg=255 ctermbg=235 cterm=bold
hi TabLineFill      guibg=#222838               ctermbg=235
hi Pmenu            guifg=#C5C9D5 guibg=#2B2C35 ctermfg=251 ctermbg=236
hi PmenuSel         guifg=#EBEDEB guibg=#30706F gui=bold ctermfg=255 ctermbg=23 cterm=bold
hi PmenuSbar        guibg=#363A45               ctermbg=237
hi PmenuThumb       guibg=#7E89A0               ctermbg=103
hi WildMenu         guifg=#26262E guibg=#40E0D0 ctermfg=235 ctermbg=80

" Messages & Diagnostics
hi Title            guifg=#33D9FA gui=bold      ctermfg=81 cterm=bold
hi Directory        guifg=#6592EB               ctermfg=69
hi ErrorMsg         guifg=#EE5D5D guibg=#26262E gui=bold ctermfg=203 ctermbg=235 cterm=bold
hi WarningMsg       guifg=#F5C864               ctermfg=221
hi MoreMsg          guifg=#00B874               ctermfg=36
hi ModeMsg          guifg=#40E0D0 gui=bold      ctermfg=80 cterm=bold
hi Question         guifg=#33D9FA               ctermfg=81

" Diff
hi DiffAdd          guibg=#1F3A32               ctermbg=22
hi DiffChange       guibg=#2B3345               ctermbg=236
hi DiffDelete       guifg=#EE5D5D guibg=#3D2429 ctermfg=203 ctermbg=52
hi DiffText         guibg=#2450A6               ctermbg=25

" Syntax Highlighting
hi Comment          guifg=#8590A8 gui=italic    ctermfg=103 cterm=italic
hi Constant         guifg=#F59632               ctermfg=208
hi String           guifg=#F5C864               ctermfg=221
hi Character        guifg=#F59632               ctermfg=208
hi Number           guifg=#F59632               ctermfg=208
hi Float            guifg=#F59632               ctermfg=208
hi Boolean          guifg=#33D9FA               ctermfg=81
hi Identifier       guifg=#C5C9D5               ctermfg=251
hi Function         guifg=#6592EB               ctermfg=69
hi Statement        guifg=#C283D4               ctermfg=176
hi Conditional      guifg=#C283D4               ctermfg=176
hi Repeat           guifg=#C283D4               ctermfg=176
hi Label            guifg=#C283D4               ctermfg=176
hi Operator         guifg=#C5C9D5               ctermfg=251
hi Keyword          guifg=#C283D4               ctermfg=176
hi Exception        guifg=#C283D4               ctermfg=176
hi PreProc          guifg=#C283D4               ctermfg=176
hi Include          guifg=#C283D4               ctermfg=176
hi Define           guifg=#C283D4               ctermfg=176
hi Macro            guifg=#C283D4               ctermfg=176
hi PreCondit        guifg=#C283D4               ctermfg=176
hi Type             guifg=#33D9FA               ctermfg=81
hi StorageClass     guifg=#C283D4               ctermfg=176
hi Structure        guifg=#33D9FA               ctermfg=81
hi Typedef          guifg=#33D9FA               ctermfg=81
hi Special          guifg=#F59632               ctermfg=208
hi SpecialChar      guifg=#F59632               ctermfg=208
hi Tag              guifg=#00B874               ctermfg=36
hi Delimiter        guifg=#A9ABA9               ctermfg=248
hi SpecialComment   guifg=#8590A8 gui=italic    ctermfg=103 cterm=italic
hi Debug            guifg=#EE5D5D               ctermfg=203
hi Underlined       guifg=#6592EB gui=underline ctermfg=69 cterm=underline
hi Ignore           guifg=#7E89A0               ctermfg=103
hi Error            guifg=#EE5D5D guibg=NONE    ctermfg=203
hi Todo             guifg=#26262E guibg=#F5C864 gui=bold ctermfg=235 ctermbg=221 cterm=bold

" Neovim Diagnostics, Tree-sitter & LSP
if has('nvim')
  hi DiagnosticError          guifg=#EE5D5D ctermfg=203
  hi DiagnosticWarn           guifg=#F5C864 ctermfg=221
  hi DiagnosticInfo           guifg=#6592EB ctermfg=69
  hi DiagnosticHint           guifg=#FFF01F ctermfg=226
  hi DiagnosticUnderlineError guisp=#EE5D5D gui=undercurl
  hi DiagnosticUnderlineWarn  guisp=#F5C864 gui=undercurl
  hi DiagnosticUnderlineInfo  guisp=#6592EB gui=undercurl
  hi DiagnosticUnderlineHint  guisp=#FFF01F gui=undercurl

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

  let g:terminal_color_0  = '#363A45'
  let g:terminal_color_1  = '#D64242'
  let g:terminal_color_2  = '#009C63'
  let g:terminal_color_3  = '#F59632'
  let g:terminal_color_4  = '#497AE0'
  let g:terminal_color_5  = '#A868BD'
  let g:terminal_color_6  = '#058494'
  let g:terminal_color_7  = '#A9ABA9'
  let g:terminal_color_8  = '#8590A8'
  let g:terminal_color_9  = '#EE5D5D'
  let g:terminal_color_10 = '#00B874'
  let g:terminal_color_11 = '#F5C864'
  let g:terminal_color_12 = '#6592EB'
  let g:terminal_color_13 = '#C283D4'
  let g:terminal_color_14 = '#33D9FA'
  let g:terminal_color_15 = '#EBEDEB'
endif
