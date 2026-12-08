return {
  'nvim-treesitter/nvim-treesitter',
  config = function()
    local parsers = {
      'bash',
      'c',
      'css',
      'diff',
      'go',
      'gomod',
      'gosum',
      'groovy',
      'html',
      'java',
      'javascript',
      'json',
      'kotlin',
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'properties',
      'python',
      'query',
      'ruby',
      'swift',
      'toml',
      'tsx',
      'typescript',
      'vim',
      'vimdoc',
      'xml',
      'yaml',
    }
    if not vim.g.headless then require('nvim-treesitter').install(parsers) end
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      pattern = '*',
      callback = function() pcall(vim.treesitter.start) end,
    })
  end,
}
