return {
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function() require('conform').format { async = true, lsp_format = 'fallback' } end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
  opts = {
    notify_on_error = false,
    format_on_save = function(bufnr)
      local disable_filetypes = { c = true, cpp = true }
      if disable_filetypes[vim.bo[bufnr].filetype] then return nil end

      -- ktlint (a JVM) and swift-format (through xcrun) exceed the 500ms
      -- default; the timeout is silent and the buffer saves unformatted.
      local slow_filetypes = { kotlin = true, swift = true }
      return {
        timeout_ms = slow_filetypes[vim.bo[bufnr].filetype] and 3000 or 500,
        lsp_format = 'fallback',
      }
    end,
    formatters_by_ft = {
      lua = { 'stylua' },
      typescript = { 'biome' },
      typescriptreact = { 'biome' },
      javascript = { 'biome' },
      javascriptreact = { 'biome' },
      json = { 'biome' },
      go = { 'goimports' },
      ruby = { 'rubocop' },
      python = { 'ruff_format', 'ruff_organize_imports' },
      kotlin = { 'ktlint' },
      swift = { 'swift_format' },
    },
    formatters = {
      -- swift-format ships in Xcode's toolchain, not on PATH.
      swift_format = { command = 'xcrun', prepend_args = { 'swift-format' } },
    },
  },
}
