local opt = vim.opt
local keymap = vim.keymap
-- leader はマッピングより前に設定する (プラグインを入れたときも安全なように先頭に置く)
vim.g.mapleader = ' '
-- zsh がない環境では既定のシェルのまま
if vim.fn.executable('zsh') == 1 then
  opt.shell = 'zsh'
end

-- Options --
opt.number = true
opt.backup = false
opt.swapfile = false
-- smartindent は filetype indent と干渉するので使わない (autoindent は nvim の既定で有効)
opt.showmatch = true
opt.matchtime = 1
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.ignorecase = true
opt.wildignorecase = true -- case-insensitive path completion
opt.smartcase = true
opt.incsearch = true
opt.wrapscan = true
opt.virtualedit = "onemore"
-- copy & paste --
opt.clipboard = 'unnamedplus'
opt.scrolloff = 3
opt.list = true -- タブや行末スペースを listchars で可視化
opt.listchars = {tab = '>-', trail = '*'}
opt.diffopt = {
  "vertical",
  "internal",
  "closeoff",
  "hiddenoff",
  "filler",
  "indent-heuristic",
  "algorithm:histogram"
}
-- opt.whichwrap

-- keymaps --
local noresil = { noremap = true, silent = true }
keymap.set('i', 'jj', '<esc>', noresil)
keymap.set('n', 'j', 'gj', noresil)
keymap.set('n', 'k', 'gk', noresil)
keymap.set('n', '+', '<C-a>', noresil)
keymap.set('n', '-', '<C-x>', noresil)
keymap.set('n', 'Y', 'y$', noresil)
-- type semicolon to enter the command mode
keymap.set('n', ';', ':', { noremap = true })
-- select all
keymap.set('n', '<leader>a', 'ggVG', noresil)
-- move to head (first non-blank) or tail of current line
keymap.set({ 'n', 'x' }, '<leader>h', '^', noresil)
keymap.set({ 'n', 'x' }, '<leader>l', '$', noresil)
keymap.set({ 'n', 'x' }, '<leader>gg', 'G', noresil)
-- replace selected text without copying it when pasting
keymap.set('x', 'p', 'P', noresil)
-- type z+Enter to move current line to the top of screen, keeping cursor position
keymap.set('n', 'z<CR>', 'zt', noresil)
-- turn off highlight
keymap.set('n', '<leader><leader>', ':nohl<CR>', noresil)
-- exit terminal insert mode
keymap.set('t', '<esc>', '<C-\\><C-n>', noresil)
-- qw to do wq (only on the : command line, not while searching)
vim.cmd([[cnoreabbrev <expr> qw getcmdtype() ==# ':' && getcmdline() ==# 'qw' ? 'wq' : 'qw']])
vim.api.nvim_create_user_command('EditSettings', 'edit $MYVIMRC', {})
vim.cmd([[cnoreabbrev <expr> config getcmdtype() ==# ':' && getcmdline() ==# 'config' ? 'EditSettings' : 'config']])
-- type :s<Space> to start to replace searched text
vim.cmd('cnoreabbrev <expr> s getcmdtype() .. getcmdline() ==# ":s" ? [getchar(), ""][1] .. "%s///g<Left><Left>" : "s"')
