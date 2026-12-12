if has('nvim') && $HERDR_ENV ==# '1' && empty($TMUX)
      \ && filereadable($VIMRUNTIME . '/lua/vim/ui/clipboard/osc52.lua')
  " Herdr forwards clipboard writes but does not answer OSC 52 read requests.
  " Keep local register values for previews and paste; use terminal paste for
  " new text from the system clipboard.
  lua << EOF
  local osc52 = require('vim.ui.clipboard.osc52')
  local function selection(reg)
    local contents = { { '' }, 'v' }
    local copy = osc52.copy(reg)
    return function(lines, regtype)
      copy(lines, regtype)
      contents = { vim.deepcopy(lines), regtype }
    end, function()
      return vim.deepcopy(contents)
    end
  end
  local copy_plus, paste_plus = selection('+')
  local copy_star, paste_star = selection('*')
  vim.g.clipboard = {
    name = 'OSC 52',
    copy = { ['+'] = copy_plus, ['*'] = copy_star },
    paste = { ['+'] = paste_plus, ['*'] = paste_star },
  }
EOF
endif

let s:plug_commit = '4c4e56b5f7384369927a075804b6a17de7644edd' " junegunn/vim-plug master
let s:data_dir = has('nvim') ? stdpath('data') . '/site' : expand('~/.vim')
let s:plug_file = s:data_dir . '/vim-plug/' . s:plug_commit . '/autoload/plug.vim'
if !filereadable(s:plug_file)
  let s:url = 'https://raw.githubusercontent.com/junegunn/vim-plug/' . s:plug_commit . '/plug.vim'
  call mkdir(fnamemodify(s:plug_file, ':h'), 'p')
  let s:download = s:plug_file . '.' . getpid()
  call system('curl -fsSL -o ' . shellescape(s:download) . ' ' . shellescape(s:url))
  if v:shell_error || rename(s:download, s:plug_file) != 0
    call delete(s:download)
    echoerr 'Could not install pinned vim-plug: ' . s:plug_commit
    finish
  endif
  let s:vimrc = expand('<sfile>:p')
  autocmd VimEnter * ++once PlugInstall --sync | execute 'source ' . fnameescape(s:vimrc)
endif
execute 'source ' . fnameescape(s:plug_file)

call plug#begin('~/.vim/plugged')
Plug 'tpope/vim-obsession', { 'commit': 'dad3b5a1f9b661e27cb77fc69308287349d3cf30' } " master
if has('nvim')
  Plug 'maxmx03/solarized.nvim', { 'commit': 'a8085e29883ddcfb39bd46197eb32ef00df05368' } " main
else
  Plug 'altercation/vim-colors-solarized', { 'commit': '528a59f26d12278698bb946f8fb82a63711eec21' } " master
endif
Plug 'alvan/vim-closetag', { 'commit': 'd0a562f8bdb107a50595aefe53b1a690460c3822' } " master
Plug 'AndrewRadev/splitjoin.vim', { 'commit': '659635fd768d8061b0db89a1ecb4611718a41277' } " main
Plug 'chaoren/vim-wordmotion', { 'commit': 'df77e7286f24155d62e10f45273a646e735af284' } " master
Plug 'Chiel92/vim-autoformat', { 'commit': 'e89c47a89909a69c4b4426a71e99c197adae7a44' } " master
Plug 'christoomey/vim-tmux-navigator', { 'commit': 'fb217852efb294a50a10507fc8d53709696b6e23' } " master
Plug 'DataWraith/auto_mkdir', { 'commit': '377ea6fea37b952d18a5a34f7d5fe03d29e01219' } " master
Plug 'haya14busa/is.vim', { 'commit': 'd393cb346dcdf733fecd7bbfc45b70b8c05e9eb4' } " master
Plug 'jgdavey/vim-blockle', { 'commit': '71532ed05c84ca0a0cee95d2cba68a3cf1e182b7' } " master
Plug 'jiangmiao/auto-pairs', { 'commit': '39f06b873a8449af8ff6a3eee716d3da14d63a76' } " master
Plug 'junegunn/fzf', { 'commit': '6307f4dd36e7dcc942df3e51749c198259a2c9c7' } " master
Plug 'junegunn/fzf.vim', { 'commit': 'fe5f1fd45418c1a4d905f44a59357008058cc789' } " master
Plug 'junegunn/vim-peekaboo', { 'commit': '2a8a3187ba6b15201b2563a3f0331fcdf49da36c' } " master
Plug 'kana/vim-textobj-user', { 'commit': '41a675ddbeefd6a93664a4dc52f302fe3086a933' } " master
Plug 'maxmellon/vim-jsx-pretty', { 'commit': '6989f1663cc03d7da72b5ef1c03f87e6ddb70b41' } " master
Plug 'mbbill/undotree', { 'commit': '6fa6b57cda8459e1e4b2ca34df702f55242f4e4d' } " master
Plug 'mileszs/ack.vim', { 'commit': '36e40f9ec91bdbf6f1adf408522a73a6925c3042' } " master
Plug 'nelstrom/vim-textobj-rubyblock', { 'commit': '2b882e2cc2599078f75e6e88cd268192bf7b27bf' } " master
Plug 'pangloss/vim-javascript', { 'commit': 'b26c9edb3563e02f5c0b20580f7cf9743e95b157' } " master
Plug 'pedrohdz/vim-yaml-folds', { 'commit': '890ccd8e5370808d569e96dbb06cbeca2cf5993a' } " master
Plug 'plasticboy/vim-markdown', { 'commit': '1bc9d0cd8e1cc3e901b0a49c2b50a843f1c89397' } " master
Plug 'scrooloose/nerdcommenter', { 'commit': '99b7a8dfa9dbb3a227b193c8909997ce85b3dbae' } " master
Plug 'tpope/vim-dispatch', { 'commit': 'a2ff28abdb2d89725192db5b8562977d392a4d3f' } " master
Plug 'tpope/vim-endwise', { 'commit': '4994afb0cdf956d9a665a14b9c834869e602c396' } " master
Plug 'tpope/vim-fugitive', { 'commit': '3b753cf8c6a4dcde6edee8827d464ba9b8c4a6f0' } " master
Plug 'tpope/vim-haml', { 'commit': 'c30ee7d885aa1a1cf17d856ab932de75ab789d5d' } " master
Plug 'tpope/vim-rails', { 'commit': 'b0a5c76f86ea214ade36ab0b811e730c3f0add67' } " master
Plug 'tpope/vim-repeat', { 'commit': '65846025c15494983dafe5e3b46c8f88ab2e9635' } " master
Plug 'tpope/vim-rhubarb', { 'commit': '5496d7c94581c4c9ad7430357449bb57fc59f501' } " master
Plug 'tpope/vim-surround', { 'commit': '3d188ed2113431cf8dac77be61b842acb64433d9' } " master
Plug 'terryma/vim-expand-region', { 'commit': '966513543de0ddc2d673b5528a056269e7917276' } " master
Plug 'tpope/vim-abolish', { 'commit': 'dcbfe065297d31823561ba787f51056c147aa682' } " master
Plug 'vim-ruby/vim-ruby', { 'commit': 'bf3a5994ce63796db7b1b04aea92772271f387aa' } " master
call plug#end()
delcommand PlugUpgrade

set background=dark

"Turn off mouse integration because I don't want the cursor moving every time I click in the window
set mouse=

if has('nvim')
  " solarized.nvim requires termguicolors. Nvim 0.10+ auto-enables this, but
  " Codespaces uses Ubuntu's apt nvim (0.9.x) which doesn't. Remove after
  " Ubuntu apt provides nvim 0.10+.
  if has('termguicolors')
    set termguicolors
  endif
  if isdirectory($HOME . '/.vim/plugged/solarized.nvim')
    colorscheme solarized          " make vim easy on the eyes
  endif
else
  if isdirectory($HOME . '/.vim/plugged/vim-colors-solarized')
    colorscheme solarized          " make vim easy on the eyes
  endif
end
:runtime macros/matchit.vim       " enable matchit for textobj-ruby plugin

let mapleader = ","               " use comma for leader

" Spellcheck and wrap git commit messages at recommended 72 chars
autocmd Filetype gitcommit setlocal spell textwidth=72
autocmd Filetype markdown setlocal textwidth=0 formatoptions-=t

" Resize panes when vim is resized
autocmd VimResized * :wincmd =

" fix "crontab: temp file must be edited in place" error
au BufEnter /private/tmp/crontab.* setl backupcopy=yes

" Highlight debugger statements
au BufEnter *.rb syn match error contained "\<binding.pry\>"
au BufEnter *.rb syn match error contained "\<binding.remote_pry\>"
au BufEnter *.rb syn match error contained "\<debugger\>"
au BufEnter *.js syn match error contained "\<debugger\>"

" Remove trailing whitespace on save
autocmd BufWritePre * :call <SID>StripTrailingWhitespaces()

" Use old regexp engine for Ruby files for performance
autocmd FileType ruby setlocal regexpengine=1

" bind control-l to hashrocket
imap <C-l> <Space>=><Space>

" Open window above with Alt-a
if !has('nvim')
  execute "set <M-a>=\ea"
endif
nnoremap <M-a> :above new<cr>

" Open window below with Alt-s
if !has('nvim')
  execute "set <M-s>=\es"
endif
nnoremap <M-s> :below new<cr>

" open tag in horizontal split
nnoremap <C-]> <C-w><C-]>

" put search result at center of screen
nnoremap <silent> n nzz
nnoremap <silent> N Nzz

" Disable ex mode
nnoremap Q <nop>

" Check the package-managed binary before FZF can offer to download one.
function! s:FindFiles()
  let l:version = executable('fzf') ? matchlist(system('fzf --version'), '^\(\d\+\)\.\(\d\+\)') : []
  if empty(l:version) || (str2nr(l:version[1]) == 0 && str2nr(l:version[2]) < 63)
    echoerr 'Install fzf 0.63 or later with your package manager.'
    return
  endif
  Files
endfunction
nnoremap <C-P> :call <SID>FindFiles()<cr>

" make FZF Files window bigger
if exists('$TMUX')
  let g:fzf_layout = { 'tmux': '90%,60%' }
endif

" enable search history for FZF Files command
let g:fzf_files_options = ['--history', expand('~/.config/fzf/history')]

" use Shift-Q to close all splits
nnoremap Q :qa<cr>

" Use Ctrl-D to forward delete in insert mode
inoremap <C-d> <Del>

" Quick save with Ctrl-s
inoremap <C-s> <Esc>:update<CR>
nnoremap <C-s> :update<CR>

" prevent YankRing from overwriting <C-P> mapping
let g:yankring_replace_n_pkey = ''

" Don't jump to the next line when closing. This is annoying if e.g. we're
" trying to close brackets on the current line and there's another bracket on
" the next line
let g:AutoPairsMultilineClose = 0

" Turn off vim-autoformat autoindent fallback
let g:autoformat_autoindent = 0

" move up/down on displayed lines rather than actual lines
noremap k gk
noremap j gj

" ctrl-f to bring up Ack.vim
map <C-F> :Ack<space>''<Left>

" Use rg (ripgrep) instead of ack for speed
if executable('rg')
  let g:ackprg = 'rg --vimgrep --no-heading --hidden --ignore-vcs'
endif

let g:ack_use_dispatch = 1

" Disable tmux navigator when zooming the Vim pane (Update: re-enable because this makes navigating from vim slow)
"let g:tmux_navigator_disable_when_zoomed = 1

" ctrl-g to search for a ruby method definition
map <C-G> :Ack<space>def\\s\(self\\.\)\?

" search for a ruby method definition in the current file
map <Leader>m /def\s\(self\.\)\?

" open tag in new window
map <Leader>g :stag<CR>

" rename the current file
map <leader>n :call RenameFile()<cr>

" copy current path to system clipboard
map <leader>c :let @+ = expand("%")<cr>

" copy relative path of current file to system clipboard
map <leader>f :let @+ = expand("%:.")<cr>

" select text that was just pasted (useful for performing commands such as
" formatting)
nnoremap <leader>v V`]

" use 'w!!' to save files as root
cnoremap w!! %!sudo tee > /dev/null %

" handle cases where I accidentally use uppercase :WQ
cnoreabbrev W w
cnoreabbrev Q q

" use v and C-v to expand/shrink selection
vmap v <Plug>(expand_region_expand)
vmap <C-v> <Plug>(expand_region_shrink)

" don't show generated files in listings
set wildignore+=test/reports,spec/reports,tmp,.sass-cache,.DS_Store

set nocompatible                  " choose no compatibility with legacy vi
set autoread                      " automatically detect and load file changes
set backupcopy=no                 " avoid creating a '4913' file on every save
syntax enable
autocmd BufRead,BufNewFile *.ts set syntax= " Disable syntax highlighting for typescript files because it's slow
set encoding=utf-8
set showcmd                       " display incomplete commands
filetype plugin indent on         " load file type plugins + indentation
set number                        " show line numbers
set scrolloff=3                   " always show 3 lines above and below the cursor
set sidescrolloff=5               " always show 5 columns before and after the cursor
set ruler                         " show row/column # at bottom right
set lazyredraw                    " fix scroll drift when holding down a move key
set autoread                      " when a file changes outside of vim and hasn't been changed inside vim, reload it
set wildmode=longest,list         " shell-style filename completion
set splitbelow                    " Open new splits below instead of above

"" Whitespace
set wrap                          " wrap lines
set linebreak                     " don't break words
set tabstop=2 shiftwidth=2        " a tab is two spaces
set softtabstop=2                 " backspace 2 spaces at a time
set expandtab                     " use spaces, not tabs
set backspace=indent,eol,start    " backspace through everything in insert mode
set formatoptions=qrn1            " custom comment formatting, see :help fo-table
set textwidth=120                 " this, in addition to formatoptions=q, allows me
                                  " to type gq to format comments
set colorcolumn=                  " disable the color column
                                  " diffs)

" Settings from https://github.com/tpope/vim-sensible
set autoindent                    " copy indent from current line when starting new line
set smarttab                      " tab behavior based on rest of the file
set nrformats-=octal              " Don't consider numbers that start with a 0 as octal
set laststatus=2                  " the last window will always have a status
set wildmenu                      " enable enhanced command-line completion
set display+=lastline             " show line contents instead of @ symbols when line
                                  " cannot be shown entirely on the screen
" which characters to show in :list mode
if &listchars ==# 'eol:$'
  set listchars=tab:>\ ,trail:-,extends:>,precedes:<,nbsp:+
endif
if v:version > 703 || v:version == 703 && has("patch541")
  set formatoptions+=j " Delete comment character when joining commented lines
endif
" Ensure command line history is at least 1000
if &history < 1000
  set history=1000
endif
" Ensure at least 50 tab pages can be opened via -p or ":tab all"
if &tabpagemax < 50
  set tabpagemax=50
endif
" Allow color schemes to do bright colors without forcing bold.
if &t_Co == 8 && $TERM !~# '^Eterm'
  set t_Co=16
endif
" Break undo when deleting lines and words in insert mode to prevent data loss
if empty(mapcheck('<C-U>', 'i'))
  inoremap <C-U> <C-G>u<C-U>
endif
if empty(mapcheck('<C-W>', 'i'))
  inoremap <C-W> <C-G>u<C-W>
endif
" Break undo on newline
inoremap <CR> <C-G>u<CR>

"" Searching
set hlsearch                      " highlight matches
set incsearch                     " incremental searching
set ignorecase                    " searches are case insensitive...
set smartcase                     " ... unless they contain at least one capital
                                  " letter

" Don't clutter my dirs up with swp and tmp files
set backupdir=~/.vimtmp
set directory=~/.vimtmp
set undodir=~/.vimtmp

let g:wordmotion_spaces = ['_', '-', '.']
let g:wordmotion_uppercase_spaces = ['_', '-']

" colorize parenthesis
map <Leader>p :RainbowParenthesesToggle<CR>

" When swapfile is found skip the message and edit the file
set shortmess+=A

" Open folds by default
set nofoldenable

" Don't reset cursor to start of line when moving around
set nostartofline

" show a status line even if there's only one window
set ls=2

" enable closetag
let g:closetag_filenames = '*.html,*.html.erb,*.hbs'

autocmd QuickFixCmdPost *grep* cwindow

noremap <Leader>r :w<CR>:call <SID>RunSpec(0)<CR>
noremap <Leader>R :w<CR>:call <SID>RunSpec(1)<CR>

" Don't lint files when text changes
let g:ale_lint_on_text_changed = 'never'

" Disable linter because it gives me errors about missing client_id when opening JS files
let g:ale_disable_lsp = 1

" Disable ALE for now as it is creating false positive packwerk errors
let b:ale_enabled = 0

function! RenameFile()
  let l:old_name = expand('%')
  let l:new_name = input('New file name: ', expand('%'), 'file')
  if l:new_name != '' && l:new_name != l:old_name
    " create the directory if it doesn't already exist
    let l:dir = fnamemodify(l:new_name, ":p:h")
    if !isdirectory(l:dir)
      call mkdir(l:dir, "p")
    endif
    unlet l:dir

    try " first try to move with git so history is preserved properly
      exec ':GMove ' . l:new_name
    catch /E768/
      " swap file exists, ignore and edit the moved file
      exec ':edit ' . l:new_name
    catch /E492/
      " file is not in git, move it outside of git
      exec ':saveas ' . l:new_name
      exec ':silent !rm ' . l:old_name
    catch /fugitive/
      " file is not in git, move it outside of git
      exec ':saveas ' . l:new_name
      exec ':silent !rm ' . l:old_name
    endtry
    redraw!
  endif

  unlet l:old_name
  unlet l:new_name
endfunction

function! <SID>RunSpec(whole_file)
  let l:source_path = expand('%')
  let l:rspec_command = strlen($RSPEC_COMMAND) ? $RSPEC_COMMAND : 'rspec'

  if empty(matchstr(l:source_path, '_spec.rb$'))
    let l:spec_path = substitute(l:source_path, '\.rb$', '', '')
    let l:spec_path = l:spec_path . '_spec.rb'
    let l:spec_path = substitute(l:spec_path, 'app/', 'spec/', '')
    if empty(matchstr(l:spec_path, 'spec/'))
      let l:spec_path = "spec/" . l:spec_path
    endif
  else
    if a:whole_file
      let l:spec_path = l:source_path
    else
      let l:spec_path = l:source_path . ":" . line(".")
    endif
  endif

  let l:command = 'Dispatch ' . l:rspec_command . ' ' . l:spec_path

  execute(l:command)

  unlet l:source_path
  unlet l:spec_path
endfunction

function! <SID>StripTrailingWhitespaces()
  let l = line(".")
  let c = col(".")
  %s/\s\+$//e
  call cursor(l, c)
endfunction

" for tmux to automatically set paste and nopaste mode at the time pasting (as
" happens in VIM UI)
" Found here: https://coderwall.com/p/if9mda/automatically-set-paste-mode-in-vim-when-pasting-in-insert-mode

let &t_SI .= "\<Esc>[?2004h"
let &t_EI .= "\<Esc>[?2004l"

inoremap <special> <expr> <Esc>[200~ XTermPasteBegin()

function! XTermPasteBegin()
  set pastetoggle=<Esc>[201~
  set paste
  return ""
endfunction

" https://gist.github.com/dahu/3344530
function! MaximizeWithoutResizingQuickfix()
  let qfwnr = get(get(filter(map(range(1,winnr('$')), '[v:val, getwinvar(v:val, "&buftype")]'), 'v:val[1] =~ "quickfix"'), 0, []), 0, -1)
  let qfh = winheight(qfwnr)
  wincmd _
  if qfwnr != -1
    exe qfwnr . "wincmd w"
    exe "resize " . qfh
    wincmd p
  endif
endfunction

" Jump up to the enclosing indent (only works with properly 2-space indented files)
function! UpToEnclosingIndent()
  let search_regex = '^' . repeat(' ', indent(line('.')) - 2) . '\w'
  execute "normal! m'"
  execute search(search_regex, 'b')
endfunction

noremap <leader>u :call UpToEnclosingIndent()<cr>

" prevent maximizing the current window from breaking the quickfix window
" https://gist.github.com/dahu/3344530
noremap <C-w>_ :call MaximizeWithoutResizingQuickfix()<cr>

" Sort entries in quickfix by filename and number
" (Since ripgrep can return out-of-order results)
" https://vim.fandom.com/wiki/Automatically_sort_Quickfix_list
function! s:CompareQuickfixEntries(i1, i2)
  if bufname(a:i1.bufnr) == bufname(a:i2.bufnr)
    return a:i1.lnum == a:i2.lnum ? 0 : (a:i1.lnum < a:i2.lnum ? -1 : 1)
  else
    return bufname(a:i1.bufnr) < bufname(a:i2.bufnr) ? -1 : 1
  endif
endfunction

function! s:SortUniqQFList()
  let sortedList = sort(getqflist(), 's:CompareQuickfixEntries')
  let uniqedList = []
  let last = ''
  for item in sortedList
    let this = bufname(item.bufnr) . "\t" . item.lnum
    if this !=# last
      call add(uniqedList, item)
      let last = this
    endif
  endfor
  call setqflist(uniqedList)
endfunction
autocmd! QuickfixCmdPost * call s:SortUniqQFList()


" Direct tmux command mapping for Aider
nnoremap <silent> <leader>k :silent call SendFileToAider()<CR>:echo ""<CR>

function! SendFileToAider()
  " Get current file path
  let file_path = expand("%:.")

  " Get the current pane ID
  let current_pane_cmd = "tmux display-message -p '#{pane_id}'"
  let current_pane = substitute(system(current_pane_cmd), '\n', '', 'g')

  " Find Aider pane
  let panes = split(system("tmux list-panes -F '#{pane_id}'"))
  let aider_pane = ""
  for pane_id in panes
    " Skip the current pane
    if pane_id == current_pane
      continue
    endif

    let option_check = system("tmux show-options -p -t " . pane_id . " @is_aider 2>/dev/null")
    if option_check =~ "@is_aider 1"
      let aider_pane = pane_id
      break
    endif
  endfor

  if empty(aider_pane)
    echo "No Aider pane found"
    return
  endif

  " Send commands to tmux
  call system("tmux send-keys -t " . aider_pane . " '/add " . file_path . "'")
  call system("tmux send-keys -t " . aider_pane . " Enter")

  echo "Sent '" . file_path . "' to Aider pane " . aider_pane
endfunction

function! GetSessionFile()
  let l:session_dir = expand('~/.local/share/nvim/sessions')
  let l:cwd = getcwd()
  let l:session_name = substitute(l:cwd, '/', '-', 'g')
  return l:session_dir . '/' . l:session_name . '.vim'
endfunction

autocmd VimEnter * nested
  \ if !argc() && empty(v:this_session) |
  \   let s:session_file = GetSessionFile() |
  \   if filereadable(s:session_file) |
  \     execute 'source ' . s:session_file |
  \   else |
  \     execute 'Obsession ' . s:session_file |
  \   endif |
  \ endif
