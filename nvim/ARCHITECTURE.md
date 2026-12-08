# Neovim Config Architecture

## Entry Point

- `init.lua`
  - Sets the leaders, `vim.g.have_nerd_font` and `vim.g.headless` (skips the
    install-on-startup paths under `nvim --headless`).
  - Loads, in order: `config.options`, `config.keymaps`, `config.autocmds`,
    `config.lazy`.

## Core Modules (`lua/config/`)

- `options.lua`: editor options.
- `keymaps.lua`: global keymaps, diagnostic config, deletion of Neovim's global
  LSP default maps (`grn`, `gra`, `grr`, `gri`, `grt`, `grx`, `gO`), window,
  buffer and clipboard maps, `<leader>a`.
- `autocmds.lua`: yank highlight, treesitter folds, `checktime` + gitsigns
  refresh, markdown preview (`<leader>mr`).
- `agent.lua`: `<leader>a`, a comment on the current line or selection piped to
  `atelier agents send`.
- `lazy.lua`: lazy.nvim bootstrap and `{ import = 'plugins' }`.

## Plugins (`lua/plugins/`)

One file per domain, all imported by lazy:

- `editor.lua`: guess-indent, which-key (group specs), catppuccin, mini,
  vim-tmux-navigator, todo-comments.
- `ui.lua`: bufferline, tiny-inline-diagnostic.
- `treesitter.lua`: parser install list, `vim.treesitter.start` on every
  filetype.
- `lsp.lua`: mason, lspconfig servers, and the buffer-local LSP maps set on
  `LspAttach`.
- `completion.lua`: blink.cmp.
- `formatting.lua`: conform (`<leader>f`, format on save).
- `lint.lua`: nvim-lint (ktlint).
- `git.lua`: gitsigns, lazygit and gitbrowse maps.
- `snacks.lua`: snacks.nvim modules and `<leader>kd` (lazydocker).
- `picker.lua`: snacks picker options and the search maps.
- `explorer.lua`: snacks explorer as a float (`<leader>e`).
- `pdf.lua`: pdfreader.

snacks.nvim is spread over `snacks.lua`, `picker.lua`, `explorer.lua` and
`git.lua`; lazy merges the fragments (`opts` deep-merged, `keys` appended).

## Other Files

- `lazy-lock.json`: plugin lockfile, tracked.

## Validation

- `stylua --check .`
- `nvim --headless -u init.lua "+qa"`
