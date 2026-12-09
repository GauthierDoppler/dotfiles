return {
  'folke/snacks.nvim',
  keys = {
    { '<leader>e', function() Snacks.explorer() end, desc = 'File [E]xplorer' },
  },
  opts = {
    explorer = {
      enabled = true,
      replace_netrw = false,
    },
    picker = {
      sources = {
        explorer = {
          hidden = true,
          ignored = true,
          -- hidden+ignored bypasses .gitignore, and Gradle/Xcode trees and
          -- worktree checkouts make the explorer unusable without these.
          exclude = {
            'node_modules',
            '.git',
            '.DS_Store',
            '__pycache__',
            '.cache',
            'build',
            '.gradle',
            '.kotlin',
            '.idea',
            'DerivedData',
            'Pods',
            '.build',
            'xcuserdata',
            'worktrees',
          },
          config = function(opts)
            opts = require('snacks.picker.source.explorer').setup(opts)
            local transform = opts.filter.transform
            opts.filter.transform = function(picker, filter)
              filter.pattern = filter.pattern:gsub('/', ' ')
              return transform(picker, filter)
            end
            return opts
          end,
          auto_close = true,
          jump = { close = true },
          layout = { preset = 'default', preview = false },
          actions = {
            open_or_confirm = function(picker, item, action)
              if item and not item.dir and picker.input.filter.meta.searching then return Snacks.picker.actions.jump(picker, item, action) end
              return require('snacks.explorer.actions').actions.confirm(picker, item, action)
            end,
          },
          win = {
            list = {
              keys = {
                ['<leader>/'] = 'focus_input',
                ['<CR>'] = 'open_or_confirm',
                ['l'] = 'open_or_confirm',
              },
            },
            input = {
              keys = {
                ['<CR>'] = { 'open_or_confirm', mode = { 'n', 'i' } },
              },
            },
          },
        },
      },
    },
  },
}
