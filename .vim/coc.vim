vim9script

# Add to ~/.vimrc, with vim9script as its first command
g:coc_global_extensions = [
    'coc-tsserver', 
    'coc-json', 
    'coc-pyright', 
    'coc-go',
    'coc-markdownlint' #, 
#    'coc-markdown-preview-enhanced'
]

set nobackup
set nowritebackup
set updatetime=300
set signcolumn=yes
set laststatus=2

# Show coc.nvim status, including extension installation progress
set statusline^=%{coc#status()}

def CheckBackspace(): bool
  const column = col('.') - 1
  return column == 0 || getline('.')[column - 1] =~# '\s'
enddef

# Trigger completion with Tab and navigate the completion menu
inoremap <silent><expr> <TAB> coc#pum#visible() ? coc#pum#next(1) : <SID>CheckBackspace() ? "\<Tab>" : coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"

# Diagnostics and code navigation
nmap <silent> [c <Plug>(coc-diagnostic-prev)
nmap <silent> ]c <Plug>(coc-diagnostic-next)
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)
nmap <leader>rn <Plug>(coc-rename)

packadd coc.nvim

