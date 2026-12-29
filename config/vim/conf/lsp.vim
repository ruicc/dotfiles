function! s:Tab() abort
  if coc#pum#visible()
    return coc#pum#next(1)
  endif
  let pos = col('.') - 1
  return !pos || getline('.')[pos - 1] =~# '\s' ? "\<Tab>" : coc#refresh()
endfunction
inoremap <silent><expr> <Tab> <SID>Tab()
inoremap <silent><expr> <S-Tab> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
inoremap <silent><expr> <C-Space> coc#refresh()
inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#select_confirm()
      \ : "\<C-g>u\<CR>\<C-r>=coc#on_enter()\<CR>"

nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)
nmap <silent> [g <Plug>(coc-diagnostic-prev)
nmap <silent> ]g <Plug>(coc-diagnostic-next)
nmap <silent> <leader>rn <Plug>(coc-rename)
nmap <silent> <leader>ca <Plug>(coc-codeaction-cursor)
xmap <silent> <leader>ca <Plug>(coc-codeaction-selected)
nmap <silent> <leader>qf <Plug>(coc-fix-current)
nnoremap <silent> <leader>a :CocList diagnostics<CR>
nnoremap <silent> <leader>o :CocList outline<CR>
nnoremap <silent> <leader>s :CocList -I symbols<CR>
nnoremap <silent> <leader>C :CocList commands<CR>
nnoremap <silent> K :call <SID>Documentation()<CR>
function! s:Documentation() abort
  if index(['vim', 'help'], &filetype) >= 0
    execute 'help ' . expand('<cword>')
  elseif CocAction('hasProvider', 'hover')
    call CocActionAsync('doHover')
  else
    normal! K
  endif
endfunction
