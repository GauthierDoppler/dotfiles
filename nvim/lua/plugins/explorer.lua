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
          auto_close = true,
          jump = { close = true },
          layout = { preset = 'default', preview = false },
          win = {
            list = {
              keys = {
                ['<leader>/'] = 'focus_input',
              },
            },
          },
        },
      },
    },
  },
}
