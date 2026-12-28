call assert_equal('vim', &filetype)
call assert_equal('catppuccin_mocha', get(g:, 'colors_name', ''))
let s:commands = ['ALEInfo', 'AirlineTheme', 'CtrlP', 'Fern', 'Git', 'LspStatus', 'SignifyDiff', 'TestFile']
for s:command in s:commands
  call assert_equal(2, exists(':' . s:command), 'Missing Vim command: ' . s:command)
endfor
if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr', 'a')
  cquit
endif
call writefile(['Vim theme: ' . g:colors_name . ', plugin commands: ' . len(s:commands)], '/dev/stdout', 'a')
qa!
