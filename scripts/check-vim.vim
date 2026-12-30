" Runs on VimEnter with the Nix wrapper and an isolated HOME.
try
  call assert_equal(902, v:version)
  call assert_true(has('patch-9.2.1617'))
  call assert_true(&termguicolors)
  call assert_equal('hybrid', g:colors_name)
  for s:cmd in ['Files','Rg','BLines','Buffers','History','Git','Gdiffsplit',
        \ 'GitGutter','CocInfo','QuickRun','Format','EditorConfigReload',
        \ 'StripWhitespace']
    call assert_equal(2, exists(':' . s:cmd), s:cmd)
  endfor
  call assert_equal(0, exists(':PlugInstall'))
  call assert_match('smartword-w', maparg('w', 'n'))
  call assert_match('coc#pum#select_confirm', maparg('<CR>', 'i'))
  for s:key in [' f',' g',' rn',' F',' a',' ca',' Gs']
    let s:map = maparg(s:key, 'n')
    call assert_false(empty(s:map), s:key)
    source ~/.vimrc
    call assert_equal(s:map, maparg(s:key, 'n'), s:key)
  endfor
  call assert_match('Files', maparg(' f','n'))
  call assert_match('Rg', maparg(' g','n'))
  call assert_match('coc-rename', maparg(' rn','n'))
  call assert_true(&undofile && &writebackup)
  call assert_equal('double', &ambiwidth)
  call assert_true(isdirectory(&undodir))
  let s:start = reltime()
  let s:running = []
  while reltimefloat(reltime(s:start)) < 15
    if get(g:, 'coc_service_initialized', 0)
      let s:running = map(filter(CocAction('services'), 'v:val.state ==# "running"'), 'v:val.id')
      if index(s:running, 'languageserver.json') >= 0
        break
      endif
    endif
    sleep 100m
  endwhile
  call assert_true(index(s:running, 'languageserver.json') >= 0, 'JSON LSP did not start')
  Format
  call assert_equal(['{ "x": 1 }'], getline(1, '$'))
  call setline(1, '{"x":')
  silent Format
  call assert_equal(['{"x":'], getline(1, '$'), 'invalid JSON must survive')
  edit! sample.csv
  call assert_equal('csv', &ft)
  call assert_false(&binary || &fixeol)
  enew
  call assert_true(!&binary && &fixeol && &expandtab)
  edit test.tf
  call assert_equal('terraform', &ft)
  call assert_match('-', &iskeyword)
  call assert_true(exists('g:terraform_binary_path'))
  enew
  let $DOTFILES = getcwd() . '/checkout'
  call mkdir($DOTFILES . '/config/vim', 'p')
  call writefile([''], $DOTFILES . '/config/vim/vimrc')
  normal ,ve
  call assert_equal(resolve($DOTFILES . '/config/vim/vimrc'), resolve(expand('%:p')))
  close
  edit test.nix
  call assert_equal('nix', &ft)
  call assert_equal(2, &shiftwidth)
  enew
  call assert_equal(4, &shiftwidth)
catch
  call add(v:errors, v:throwpoint . ' ' . v:exception)
endtry
if !empty(v:errors)
  call writefile(v:errors, 'errors')
  cquit 1
endif
call writefile(['ok'], 'passed')
qa!
