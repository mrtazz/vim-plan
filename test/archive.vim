" Run from the repository root: vim -Nu NONE -n -i NONE -es -S test/archive.vim
set nocompatible
set runtimepath^=.
let g:PlanBaseDir = tempname()
let g:PlanNotesDir = 'pages'
let g:PlanArchiveDir = 'past'
runtime plugin/plan.vim

let s:active = g:PlanBaseDir . '/pages/project'
let s:archive = g:PlanBaseDir . '/past/pages/project'
call mkdir(s:active, 'p')
let s:note = s:active . '/meeting notes.md'
let s:target = s:archive . '/meeting notes.md'
call writefile(['- [ ] follow up'], s:note)
execute 'edit ' . fnameescape(s:note)
call setline(1, 'unsaved')
silent! PlanArchive
call assert_true(&modified)
call assert_true(filereadable(s:note))
undo
PlanArchive
call assert_equal(resolve(s:target), resolve(expand('%:p')))
call assert_false(filereadable(s:note))
call assert_equal(['- [ ] follow up'], readfile(s:target))
call setline(1, 'archived')
write
call assert_equal(['archived'], readfile(s:target))
call assert_false(filereadable(s:note))

" Never replace a previously archived note.
enew
call writefile(['new notes'], s:note)
execute 'edit ' . fnameescape(s:note)
silent! PlanArchive
call assert_equal(['new notes'], readfile(s:note))
call assert_equal(['archived'], readfile(s:target))

let s:other = g:PlanBaseDir . '/unrelated.md'
call writefile(['outside the notes directories'], s:other)
execute 'edit ' . fnameescape(s:other)
silent! PlanArchive
call assert_true(filereadable(s:other))

if !empty(v:errors)
  for error in v:errors
    echom error
  endfor
  cquit
endif
qa!
