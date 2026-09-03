set encoding=utf-8
let g:obsidian_enabled = 0
call plug#begin()
" == visual
Plug 'morhetz/gruvbox'
Plug 'itchyny/vim-cursorword'
Plug 'machakann/vim-highlightedyank'
Plug 'ntpeters/vim-better-whitespace'
" == other
Plug 'justinmk/vim-sneak'
Plug 'wellle/targets.vim'
Plug 'tpope/vim-commentary'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-repeat'
Plug 'tpope/vim-eunuch'
Plug 'tpope/vim-fugitive'
" == syntax hl
Plug 'lervag/vimtex'
if has('nvim')
" nvim plugins
	if get(g:, 'obsidian_enabled', 0)
	Plug 'obsidian-nvim/obsidian.nvim'
	Plug 'nvim-lua/plenary.nvim'
	Plug 'nvim-telescope/telescope.nvim'
	Plug 'nvim-telescope/telescope-fzf-native.nvim'
	Plug 'stevearc/aerial.nvim'
	endif
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}
Plug 'lewis6991/gitsigns.nvim'
Plug 'preservim/vim-markdown'
let g:vim_markdown_folding_disabled = 1
endif
call plug#end()

" ===== testing ground

" ===== nvim only
if has('nvim')
	if get(g:, 'obsidian_enabled', 0)
		set conceallevel=1
		luafile ~/.vim/ftplugin/obsidian.lua
		nnoremap g<Space> :Unifiedswitch<CR>
		nnoremap <C-Space> :Obsidian backlinks<CR>
		nnoremap <C-M-Space> :Tagswitcher<CR>
	endif
endif

" ===== theme
colorscheme gruvbox
set termguicolors
syntax enable
set background=dark

" ===== vim only
if !has('nvim')
	" ===== cursor shapes
	let &t_EI = "\e[2 q" " n mode - block
	let &t_SI = "\e[6 q" " i mode - vertical bar
	let &t_SR = "\e[4 q" " r mode - underline
	" ===== gvim
	set guioptions-=T    " remove toolbar
	set guioptions-=m    " remove menu bar
	set guioptions-=r    " remove scrollbar
endif

" ===== plugins
" targets
let g:targets_aiAI = 'ahAH'
let g:targets_mapped_aiAI = g:targets_aiAI
let g:targets_nl = 'nN'
" highlightedyank
let g:highlightedyank_highlight_duration = 200
let g:highlightedyank_highlight_in_visual = 0
"   === vim-sneak
let g:sneak#use_ic_scs = 1 " use own case sensitivity settings
let g:sneak#map_netrw = 1
let g:sneak#prompt = '🐍'
autocmd User SneakLeave highlight clear Sneak | highlight clear SneakCurrent
"   === vim-surround
let g:surround_no_mappings = 1 " remove default mappings
"   === tex
let g:vimtex_view_method = 'zathura'
let g:vimtex_compiler_method = 'latexmk'

command! LatexNew :r ~/paperwork/_templates/article.tex | :1d
command! LatexLetter :r ~/paperwork/_templates/letter.tex | :1d

" ===== cursor
set scrolloff=999
set cursorline

" ===== ruler
set colorcolumn=75

" ===== search
set incsearch
set ignorecase
set smartcase
set nohlsearch

" ===== completion
set infercase
set completeopt+=menu,menuone,noselect,fuzzy
set wildmenu "completion menu for `:`

" ===== indent & listchars
set noexpandtab
set shiftwidth=0 "0: uses tabstop value
set tabstop=2
set list
set listchars=tab:••\|
    " eol important for highlight-yank: you can see linebreaks being yanked
set listchars+=eol:⤶ "
set listchars+=space:•
set listchars+=leadmultispace:_ " ▢▢▢▢ looks really ugly in indents (python)
set listchars+=trail:▢
set showbreak=└─▶

" ===== title
set title
set titlestring=%t

" ===== statusline
set noshowmode
set shortmess+=F
set showcmd
set laststatus=2

set statusline=%=%t\ %m%r
if has_key(plugs, 'vim-fugitive')
		highlight! link GitBranchColor GruvboxGray
	set statusline=%=%#GitBranchColor#%{FugitiveHead()}%*\ %t\ %m%r
endif
augroup StatusLineHighlight
	autocmd BufEnter,BufWritePost,TextChanged,TextChangedI * call UpdateStatuslineHighlight()
augroup END
function! UpdateStatuslineHighlight()
	if &modified
		highlight! link StatusLine GruvboxRed
	else
		highlight! link StatusLine GruvboxGray
	endif
endfunction

" ===== other
" disable intro message
set shm+=I
" prevent autoinsert of comments on new lines
autocmd FileType * set formatoptions-=cro
" use arrow key and backspace across newlines
set whichwrap=bs<>[]
" directories for swp files
set nobackup
set directory=/var/tmp,/tmp,~/.vim/swap
set ttimeoutlen=0 " -1 didn't work

" ===== Language-specific
au BufNewFile,BufRead *.qss setfiletype css
augroup tsv
autocmd!
	au BufReadPost *.tsv setlocal tabstop=20
augroup END

" ===== commands & leadkey
:command! WS StripWhitespace

command! -nargs=0 SavePoint let b:checkpoint = changenr()
command! -nargs=0 ToSavePoint execute 'undo ' . b:checkpoint
nnoremap \sp :SavePoint<CR>
nnoremap \tp :ToSavePoint<CR>

nnoremap \ga :Git add %<CR>
nnoremap \grss :Git restore --staged %<CR>
nnoremap \gc :Git commit --verbose %<CR>
nnoremap \gs :Git status<CR>
nnoremap \gn <Cmd>Gitsigns nav_hunk next<CR>
nnoremap \gp <Cmd>Gitsigns nav_hunk prev<CR>

nnoremap <F1> :e ~/obsidian/Hotkeys.md<CR>
"run script
nnoremap <F2> :!%:p<CR>
"open with default app
nnoremap <F3> :!xdg-open %<CR>
"save & render latex
" nnoremap <F4> :!pdflatex %<CR>
nnoremap <F4> :w<CR>:!lualatex %<CR>

"   === :DiffSaved
function! s:DiffWithSaved()
	let filetype=&ft
	diffthis
	vnew | r # | normal! 1Gdd
	diffthis
	exe "setlocal bt=nofile bh=wipe nobl noswf ro ft=" . filetype
endfunction
com! DiffSaved call s:DiffWithSaved()

" ===== keybinds
map s                  <Plug>Sneak_s
map S                  <Plug>Sneak_S
map '                  <Plug>Sneak_;
map ,                  <Plug>Sneak_,
map ;                  <Plug>Sneak_;
map \                  <Plug>Sneak_,

nmap x                 <Plug>Ysurround
nmap X                 <Plug>Yssurround
vmap x                 <Plug>VgSurround
vmap X                 <Plug>VSurround
nmap dx                <Plug>Dsurround
nmap cx                <Plug>Csurround

nnoremap <C-q>             :q<CR>
vnoremap <C-q>             <Esc>:q<CR>

" map alt-space to `:`
 " noremap <Esc><Space>  :
" inoremap <Esc><Space>  <Esc>:

" go back and forth in buffer history list
   nmap <M-Left>       :bN<cr>
   nmap <M-Right>      :bn<cr>
" stahdard bindings
" C-z and C-S-z use the same key code, remaping C-S-z would overwrite C-z
 noremap <C-z>         u
inoremap <C-z>         <C-o>u
vnoremap <C-c>         "+y
vnoremap <C-x>          "+d

" there are issues when pasting large amounts of text with "+p as a keybind
nnoremap <C-v>         a<c-r>+
vnoremap <C-v>         c<C-r>+
inoremap <C-v>         <C-r>+
 noremap <C-s>         <Esc>:up<CR>
inoremap <C-s>         <Esc>:up<CR>

" backspace
inoremap <C-BS>        <c-o>db
inoremap <C-H>         <c-w>
nnoremap <C-H>         db

"pageupdown
noremap <PageUp>       <C-U>
inoremap <PageUp>      <Esc><C-U>
noremap <PageDown>     <C-F>
inoremap <PageDown>    <Esc><C-F>

execute "set <S-Tab>=\e[Z"
nnoremap <Tab>          >>^
nnoremap <S-Tab>        <<^
" inoremap <Tab>        <C-n>
" inoremap <S-Tab>      <C-p>
inoremap <S-Tab>       <C-d>

if empty($TERMUX_VERSION)
	nnoremap <C-y>       :%y+<CR>
endif

" keep line centered in edge cases
if exists('+scrolloffpad')
	set scrolloffpad=1
else
	augroup VCenterCursor
	au!
	au BufEnter,WinEnter,WinNew,VimResized *,*.*
				\ let &scrolloff=winheight(win_getid())/2
	augroup END

 autocmd CursorMoved * normal! zz
 autocmd InsertEnter * normal! zz
 autocmd ModeChanged [vV\x16]*:* normal! zz
 noremap G             Gzz
 noremap <C-End>       Gzz
 noremap o             o<C-o>zz
 noremap O             O<C-o>zz
 noremap u             uzz
endif

" OBSIDIAN_VIMRC_START
nnoremap Y             y$
noremap Z              <C-r>
noremap <A-v>         <C-q>
" <c-i> is tab in most terminals
noremap <A-o>         <C-i>

noremap <BS>           X
nnoremap <C-BS>        db
nnoremap <Del>         x
noremap [3~          x
nnoremap <C-Del>       dw
nnoremap [3;5~       dw
" inoremap <C-Del>       <C-O>dw
" inoremap [3;5~       <C-O>dw

noremap gi            <Nop>
noremap gj            <Nop>
noremap gk            <Nop>
noremap gl            <Nop>

noremap j              h
"" nnoremap because otherwise it breaks targets.vim!
noremap h              i
noremap H              I
noremap gh             gi
nnoremap g'            g;

nnoremap <Up>          gk
inoremap <Up>          <Esc>gk
noremap i              gk
noremap I              5gk
noremap <S-Up>         5gk
inoremap <S-Up>        <Esc>

nnoremap <Down>        gj
inoremap <Down>        <Esc>gj
noremap k              gj
noremap K              5gj
noremap <S-Down>       5gj
inoremap <S-Down>      <Esc>

noremap U             <Nop>
noremap M             <Nop>

noremap <CR>           <Nop>
noremap <Space>        <Nop>
" noremap <C-Space>      <Nop>

noremap <C-Left>       <C-Left>
noremap <C-Right>      <C-Right>

noremap <Home>         ^

noremap +              <C-a>
noremap -              <C-x>

nnoremap gO            moO<Esc>`o
nnoremap go            moo<Esc>`o
" OBSIDIAN_VIMRC_END
" insert-mode C-O doesn't work in obsidian
inoremap <C-Del>       <C-O>dw
inoremap [3;5~       <C-O>dw
inoremap <C-j>         <C-O><C-Left>
inoremap <C-l>         <C-O><C-Right>
inoremap <Home>        <C-O>^

nnoremap <C-L> <C-I>

noremap L              <C-w>
noremap Li             <C-w>k
noremap Lj             <C-w>h
noremap Lk             <C-w>j
noremap Ll             <C-w>l
noremap L-             <C-w>-
noremap L+             <C-w>+
noremap L<             <C-w><
noremap L>             <C-w>>

" fix timeout delay
vnoremap <nowait> <Esc> <Esc>
" exit autocompletion
inoremap <nowait> <expr> <Esc> pumvisible() ? "\<C-e>\<C-w>" : "\<Esc>"
inoremap <expr> <cr> pumvisible() ? '<c-y>' : '<cr>'

inoremap <expr> <Up> pumvisible() ? '<C-p>' : '<Up>'
inoremap <expr> <Down> pumvisible() ? '<C-n>' : '<Down>'
