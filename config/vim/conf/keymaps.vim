nnoremap <silent> <F5> :let _s=@/<Bar>:%s/\s\+$//e<Bar>:let @/=_s<Bar>:nohl<CR>
" tabs
nnoremap <silent> tn :tabnext<CR>
nnoremap <silent> tp :tabprevious<CR>
function! s:GetVisualSelection()
    let [lnum1, col1] = getpos("'<")[1:2]
    let [lnum2, col2] = getpos("'>")[1:2]
    let lines = getline(lnum1, lnum2)
    let lines[-1] = lines[-1][: col2 - (&selection == 'inclusive' ? 1 : 2)]
    let lines[0] = lines[0][col1 - 1:]
    return join(lines, "\n")
endfunction

function! s:Highlighting(text, checkWordBoundaries)
    if a:checkWordBoundaries == 1
        let @/ = '\<'.a:text.'\>'
    else
        let @/ = a:text
    endif
    return ":\<c-u>silent set hlsearch\<CR>"
endfunction

nnoremap <script> <expr> * <SID>Highlighting(expand('<cword>'), 1)
nnoremap <script> <expr> g* <SID>Highlighting(expand('<cword>'), 0)
vmap * <esc><visual-word-highlight>
nmap <script> <expr> <visual-word-highlight> <SID>Highlighting(<SID>GetVisualSelection(), 0)

" ctags
nnoremap <C-]> :exe("ltag ".expand('<cword>')."\|lopen")<CR>
nnoremap g<C-]> :exe("ltag ".expand('<cword>')."\|llist")<CR>
nnoremap <silent> <c-w>f :resize<cr>:vertical resize 140<cr>
" t: Tall
nnoremap <silent> <c-w>t z200<cr>
" w: Wide
nnoremap <silent> <c-w>w 800<c-w>>
nnoremap <silent> <c-w>> 40<c-w>>
nnoremap <silent> <c-w>< 40<c-w><
noremap j gj
noremap k gk
noremap <c-e> 5<c-e>
noremap <c-y> 5<c-y>
noremap zh 20zh
noremap zl 20zl
nnoremap ,n <esc>:<c-u>noh<cr>
nnoremap ,c <esc>:<c-u>cclose<cr>
map w <Plug>(smartword-w)
map b <Plug>(smartword-b)
map e <Plug>(smartword-e)
map ge <Plug>(smartword-ge)

" Edit the checkout, never the read-only Home Manager link.
" Machine flakes that import dotfiles set $DOTFILES to the checkout.
function! s:EditVimrc() abort
  let root = empty($DOTFILES) ? fnamemodify(resolve('/etc/nix-darwin/flake.nix'), ':h') : $DOTFILES
  let file = root . '/config/vim/vimrc'
  if !filereadable(file)
    echohl ErrorMsg | echom 'Set $DOTFILES to the dotfiles checkout: ' . file | echohl None
    return
  endif
  execute 'vsplit ' . fnameescape(file)
endfunction
nnoremap <silent> ,ve :call <SID>EditVimrc()<CR>
nnoremap <silent> ,vs :source ~/.vimrc<Bar>nohlsearch<CR>
nnoremap <silent> ,f :Explore<CR>
nnoremap <silent> ,s :terminal<CR>
nnoremap <silent> <F4> :Buffers<CR>
nnoremap <silent> <leader>f :Files<CR>
nnoremap <silent> <leader>g :Rg<CR>
nnoremap <silent> <leader>b :Buffers<CR>
nnoremap <silent> <leader>h :History<CR>
nnoremap <silent> <leader>l :BLines<CR>
nnoremap <silent> <leader>/ :Rg <C-R><C-W><CR>
nnoremap <silent> <leader>Gs :Git<CR>
nnoremap <silent> <leader>Gd :Gdiffsplit<CR>
nnoremap <silent> <leader>Gb :Git blame<CR>
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> [q :cprevious<CR>
xnoremap <leader>y "+y
nnoremap <leader>p "+p
