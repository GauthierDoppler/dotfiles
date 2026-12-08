vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.g.have_nerd_font = true

-- `nvim --headless ... +qa` would start installing treesitter parsers and mason
-- tools on startup and kill them mid-flight.
vim.g.headless = #vim.api.nvim_list_uis() == 0

require 'config.options'
require 'config.keymaps'
require 'config.autocmds'
require 'config.lazy'
