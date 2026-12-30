set shell=/bin/sh hidden number autoindent visualbell
set whichwrap=b,s,h,l,<,>,[,],~ backspace=indent,eol,start
set noequalalways encoding=utf-8 ambiwidth=double fileencodings=ucs-bom,utf-8,iso-2022-jp,sjis,euc-jp
set expandtab tabstop=4 shiftwidth=4 softtabstop=4
set ignorecase smartcase incsearch wrapscan hlsearch shortmess-=S
set nowrap foldcolumn=2 foldmethod=marker mousehide tags=./.tags;,./tags;
set cursorline autoread updatetime=300 signcolumn=yes
set laststatus=2 showcmd
set statusline=%<%f\ %m%r%h%w\ %{get(b:,'gitbranch','')}\ %{get(g:,'coc_service_initialized',0)?coc#status():''}%=[%{&fenc!=''?&fenc:&enc}][%{&ff}]\ %l,%c%V%8P
if $COLORTERM =~? 'truecolor\|24bit'
  set termguicolors
endif
colorscheme hybrid
highlight ZenkakuSpace cterm=underline ctermfg=lightblue guibg=white

let s:state = expand('~/.local/state/vim')
for s:name in ['undo', 'swap', 'backup']
  call mkdir(s:state . '/' . s:name, 'p', 0700)
endfor
let &undodir = s:state . '/undo//'
let &directory = s:state . '/swap//'
let &backupdir = s:state . '/backup//'
set undofile nobackup writebackup
let $FZF_DEFAULT_COMMAND = 'fd --type f --hidden --exclude .git'
let g:fzf_vim = {'preview_window': ['right,50%,<70(up,40%)', 'ctrl-/']}

augroup dotfiles
  autocmd!
  autocmd WinEnter * setlocal cursorline
  autocmd WinLeave * setlocal nocursorline
  autocmd FocusGained,BufEnter * if mode() ==# 'n' | checktime | endif
  autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line('$') && &buftype ==# '' | execute "normal! g`\"" | endif
  autocmd BufEnter,FocusGained,BufWritePost * if exists('*FugitiveHead') | let b:gitbranch = FugitiveHead() | endif
  autocmd BufRead,BufNewFile *.sbt,*.sc setfiletype scala
augroup END
