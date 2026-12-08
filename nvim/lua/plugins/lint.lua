return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local lint = require 'lint'
    lint.linters_by_ft = {
      kotlin = { 'ktlint' },
    }

    -- ktlint 1.8 writes an INFO banner to stderr ahead of the JSON report,
    -- which breaks nvim-lint's JSON parse and drops every diagnostic.
    lint.linters.ktlint.args = { '--reporter=json', '--log-level=none', '--stdin' }

    -- Not on InsertLeave: ktlint is a JVM start per run.
    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
      group = vim.api.nvim_create_augroup('lint', { clear = true }),
      callback = function()
        if vim.bo.modifiable then lint.try_lint() end
      end,
    })
  end,
}
