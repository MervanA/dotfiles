" ==============================================================================
" ~/.vimrc - Thin Entrypoint Delegating to ~/.config/vim/vimrc
" ==============================================================================
if filereadable(expand('~/.config/vim/vimrc'))
    source ~/.config/vim/vimrc
endif
