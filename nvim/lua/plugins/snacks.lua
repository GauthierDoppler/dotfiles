return {
  'folke/snacks.nvim',
  lazy = false,
  priority = 1000,
  keys = {
    { '<leader>kd', function() Snacks.terminal('lazydocker', { win = { width = 0.9, height = 0.9 } }) end, desc = 'Lazy[D]ocker' },
  },
  opts = {
    indent = { enabled = true },
    input = { enabled = true },
    notifier = { enabled = true },
    lazygit = { enabled = true },
    bufdelete = { enabled = true },
    rename = { enabled = true },
    bigfile = { enabled = true },
    quickfile = { enabled = true },
    gitbrowse = { enabled = true },
    image = { enabled = true },
    statuscolumn = { enabled = true },
    scroll = {
      enabled = true,
      animate = {
        duration = { step = 10, total = 100 },
        easing = 'linear',
      },
      animate_repeat = {
        delay = 50,
        duration = { step = 5, total = 25 },
        easing = 'linear',
      },
    },
    words = { enabled = true },
    terminal = { enabled = true },
  },
}
