" Format on request only. Never replace the buffer on formatter failure.
let s:tools = {
      \ 'nix': 'nixfmt', 'python': 'ruff format -',
      \ 'sh': 'shfmt', 'bash': 'shfmt', 'haskell': 'fourmolu',
      \ 'rust': 'rustfmt --emit stdout', 'scala': 'scalafmt --stdin'}
function! s:Format() abort
  if !&modifiable || &buftype !=# ''
    return
  endif
  let cmd = get(s:tools, &filetype, '')
  if index(['typescript','typescriptreact','javascript','javascriptreact','json','jsonc','yaml','html','css','markdown'], &filetype) >= 0
    let cmd = 'prettier --stdin-filepath ' . shellescape(expand('%:p'))
  endif
  if empty(cmd)
    call CocActionAsync('format')
    return
  endif
  let output = systemlist(cmd . " 2>/dev/null", join(getline(1, '$'), "\n") . "\n")
  if v:shell_error || empty(output)
    echohl ErrorMsg | echom 'Format failed: ' . cmd | echohl None
    return
  endif
  if output !=# getline(1, '$')
    let view = winsaveview()
    call setline(1, output)
    if line('$') > len(output)
      undojoin
      call deletebufline('%', len(output) + 1, '$')
    endif
    call winrestview(view)
  endif
endfunction
command! Format call <SID>Format()
nnoremap <silent> <leader>F :Format<CR>
xmap <silent> <leader>F <Plug>(coc-format-selected)
