return {
  { 'NMAC427/guess-indent.nvim', opts = {} },

  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      delay = 0,
      icons = { mappings = vim.g.have_nerd_font },
      spec = {
        { '<leader>b', group = '[B]uffer' },
        { '<leader>c', group = '[C]lipboard' },
        { '<leader>g', group = '[G]it', mode = { 'n', 'v' } },
        { '<leader>k', group = '[K] Tools (TUI)' },
        { '<leader>l', group = '[L]SP', mode = { 'n', 'x' } },
        { '<leader>m', group = '[M]arkdown' },
        { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>w', group = '[W]indow' },
      },
    },
  },

  {
    'catppuccin/nvim',
    name = 'catppuccin',
    priority = 1000,
    opts = {
      flavour = 'frappe',
      no_italic = true,
    },
    config = function(_, opts)
      require('catppuccin').setup(opts)
      vim.cmd.colorscheme 'catppuccin'
    end,
  },

  {
    'nvim-mini/mini.nvim',
    config = function()
      require('mini.ai').setup { n_lines = 500 }
      require('mini.surround').setup()
      require('mini.pairs').setup()

      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }

      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function() return '%2l:%-2v' end
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_git = function() return '' end
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_diff = function() return '' end
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_fileinfo = function() return vim.bo.filetype end

      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_filename = function()
        if vim.bo.buftype == 'terminal' then return '%t' end
        local filepath = vim.fn.expand '%:p'
        local cwd = vim.fn.getcwd() .. '/'
        local rel = filepath:sub(1, #cwd) == cwd and filepath:sub(#cwd + 1) or filepath
        local flags = (vim.bo.modified and ' [+]' or '') .. (vim.bo.readonly and ' [RO]' or '')
        return rel .. flags
      end
    end,
  },

  {
    'christoomey/vim-tmux-navigator',
    event = 'VeryLazy',
  },

  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = {},
    keys = {
      { '<leader>st', function() Snacks.picker.todo_comments() end, desc = '[S]earch [T]odos' },
    },
  },
}
