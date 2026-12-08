return {
  'folke/snacks.nvim',
  keys = {
    { '<leader><leader>', function() Snacks.picker.files() end, desc = '[ ] Find files' },
    { '<leader>sb', function() Snacks.picker.buffers() end, desc = '[S]earch [B]uffers' },
    { '<leader>sn', function() Snacks.picker.files { cwd = vim.fn.stdpath 'config' } end, desc = '[S]earch [N]eovim files' },
    { '<leader>sg', function() Snacks.picker.grep() end, desc = '[S]earch by [G]rep' },
    { '<leader>sw', function() Snacks.picker.grep_word() end, mode = { 'n', 'v' }, desc = '[S]earch current [W]ord' },
    { '<leader>sh', function() Snacks.picker.help() end, desc = '[S]earch [H]elp' },
    { '<leader>sk', function() Snacks.picker.keymaps() end, desc = '[S]earch [K]eymaps' },
    { '<leader>ss', function() Snacks.picker.pickers() end, desc = '[S]earch [S]elect Picker' },
    { '<leader>sd', function() Snacks.picker.diagnostics() end, desc = '[S]earch [D]iagnostics' },
    { '<leader>sr', function() Snacks.picker.resume() end, desc = '[S]earch [R]esume' },
    { '<leader>s.', function() Snacks.picker.recent() end, desc = '[S]earch Recent Files ("." for repeat)' },
    { '<leader>sc', function() Snacks.picker.commands() end, desc = '[S]earch [C]ommands' },
    { '<leader>s/', function() Snacks.picker.grep { buffers = true } end, desc = '[S]earch [/] in Open Files' },
    { '<leader>/', function() Snacks.picker.lines() end, desc = '[/] Fuzzily search in current buffer' },
    { '<leader>cr', function() Snacks.picker.registers() end, desc = '[C]lipboard [R]egisters (search & paste)' },
  },
  opts = {
    picker = {
      enabled = true,
      matcher = { smartcase = true },
      actions = {
        glob_filter = function(picker)
          local text = picker.input:get()
          picker.input:set(nil, text .. ' -- -g **/*.')
        end,
      },
      sources = {
        files = { hidden = true },
        grep = {
          hidden = true,
          win = {
            input = {
              keys = {
                ['<C-f>'] = { 'glob_filter', mode = { 'i', 'n' }, desc = 'Add file glob filter' },
              },
            },
          },
        },
      },
    },
  },
}
