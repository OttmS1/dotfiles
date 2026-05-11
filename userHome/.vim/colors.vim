let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"

set termguicolors
colorscheme {{THEME_NAME}}

let g:lightline = {
         \ 'colorscheme': '{{THEME_NAME}}',
   \ 'separator': { 'left': '', 'right': '' },
   \ 'subseparator': { 'left': '', 'right': '' },
   \ 'active': {
   \   'left': [ [ 'mode', 'paste' ],
   \             [ 'readonly', 'filename', 'modified' ] ],
   \   'right': [ [ 'gitbranch',  'filetype' ] ]
   \   
   \ },
   \ 'component_function': {
   \   'gitbranch': 'gitbranch#name'
   \ },
   \ }
set laststatus=2
set noshowmode
