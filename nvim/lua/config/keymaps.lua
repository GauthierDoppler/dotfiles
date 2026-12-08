vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  virtual_text = false,
  virtual_lines = false,
  jump = { float = true },
}

for _, m in ipairs {
  { 'n', 'grn' },
  { { 'n', 'x' }, 'gra' },
  { 'n', 'grr' },
  { 'n', 'gri' },
  { 'n', 'grt' },
  { 'n', 'grx' },
  { 'n', 'gO' },
} do
  pcall(vim.keymap.del, m[1], m[2])
end

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set('n', '<leader>wh', '<C-w>h', { desc = '[W]indow focus left' })
vim.keymap.set('n', '<leader>wj', '<C-w>j', { desc = '[W]indow focus down' })
vim.keymap.set('n', '<leader>wk', '<C-w>k', { desc = '[W]indow focus up' })
vim.keymap.set('n', '<leader>wl', '<C-w>l', { desc = '[W]indow focus right' })
vim.keymap.set('n', '<leader>ws', '<cmd>split<CR>', { desc = '[W]indow [S]plit horizontal' })
vim.keymap.set('n', '<leader>wv', '<cmd>vsplit<CR>', { desc = '[W]indow [V]split vertical' })
vim.keymap.set('n', '<leader>wq', '<cmd>close<CR>', { desc = '[W]indow [Q]uit' })
vim.keymap.set('n', '<leader>ww', '<C-w>w', { desc = '[W]indow cycle next' })

vim.keymap.set('n', '<leader>bq', function() Snacks.bufdelete() end, { desc = '[B]uffer [Q]uit' })
vim.keymap.set('n', '<leader>bn', '<cmd>bnext<CR>', { desc = '[B]uffer [N]ext' })
vim.keymap.set('n', '<leader>bp', '<cmd>bprev<CR>', { desc = '[B]uffer [P]revious' })
vim.keymap.set('n', '<leader>bQ', function() Snacks.bufdelete.all() end, { desc = '[B]uffer [Q]uit all' })
vim.keymap.set('n', '<leader>bo', function() Snacks.bufdelete.other() end, { desc = '[B]uffer close [O]thers' })

vim.keymap.set('n', '<leader>cp', function() vim.fn.setreg('+', vim.fn.expand '%:~:.') end, { desc = '[C]lipboard relative [P]ath' })
vim.keymap.set('n', '<leader>cP', function() vim.fn.setreg('+', vim.fn.expand '%:p') end, { desc = '[C]lipboard full [P]ath' })

vim.keymap.set('n', '<leader>a', function()
  local line = vim.fn.line '.'
  require('config.agent').comment(line, line)
end, { desc = 'Comment line to [A]gent' })
vim.keymap.set('x', '<leader>a', function()
  local s, e = vim.fn.line 'v', vim.fn.line '.'
  vim.api.nvim_feedkeys(vim.keycode '<Esc>', 'nx', false)
  require('config.agent').comment(math.min(s, e), math.max(s, e))
end, { desc = 'Comment selection to [A]gent' })
