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
          -- hidden+ignored bypasses .gitignore, and Gradle/Xcode trees make
          -- the explorer unusable without these.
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
          },
          matcher = { sort_empty = false, fuzzy = true, smartcase = true },
          auto_close = true,
          jump = { close = true },
          layout = { preset = 'default', preview = false },
          actions = {
            explorer_files = function(picker, item)
              if not item then return end
              local dir = Snacks.picker.util.dir(item)
              picker:close()
              Snacks.picker.files { cwd = dir }
            end,
          },
          win = {
            list = {
              keys = {
                ['/'] = { 'explorer_files', desc = 'Find files in this directory' },
              },
            },
          },
        },
      },
    },
  },
}
