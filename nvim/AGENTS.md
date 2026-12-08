# AGENTS.md

Guidance for AI coding agents working in this Neovim config. `CLAUDE.md` is a
symlink to this file.

`nvim/` is a plain directory in `~/dotfiles`, not a submodule: commit changes
here like any other file. The old `kickstart.nvim` fork was folded in with
`git subtree`; its pre-fold commits carry un-prefixed paths (`init.lua`, not
`nvim/init.lua`), so `git log -- nvim/<file>` does not walk into them. Upstream
kickstart is not tracked; do not merge from it.

## Goal

Keep the config modular and predictable. Prefer small targeted edits over broad rewrites.

## First Files To Read

1. `ARCHITECTURE.md`
2. `init.lua`
3. `lua/config/*.lua`

## Edit Rules

- Do not re-expand the modular layout back into a giant `init.lua`.
- Keep responsibilities separated:
  - options in `lua/config/options.lua`
  - global keymaps in `lua/config/keymaps.lua`
  - autocmds in `lua/config/autocmds.lua`
  - plugin specs in `lua/plugins/<domain>.lua`, one file per domain
- A plugin's keymaps live in its spec (`keys`, or `on_attach`/`LspAttach` for
  buffer-local ones); a plugin file returns a spec, never `{}` after side effects.
- All LSP maps are set buffer-locally in the one `LspAttach` autocommand in
  `lua/plugins/lsp.lua`.
- Comments follow the comment rule of the dotfiles' root `AGENTS.md`.
- Avoid changing behavior unrelated to the request.

## Plugin Changes

- Add a plugin to the `lua/plugins/` file of its domain, or a new file for a new domain.
- Keep `lazy-lock.json` stable unless dependency updates are requested.

## Folding Notes

- Folding is configured in `lua/config/autocmds.lua` (augroup `treesitter-folds`).
- It uses the Tree-sitter fold expression for:
  - `go`
  - `typescript`
  - `typescriptreact`
  - `javascript`
  - `javascriptreact`
  - `python`
  - `ruby`

## LSP Servers

vtsls, eslint, gopls, pyright, ruff, ruby_lsp, lua_ls, all installed by mason;
sourcekit-lsp from Xcode when it is on `PATH`.

## Validation

- `stylua --check .` (config in `.stylua.toml`). CI runs `stylua --check nvim/`
  from `.github/workflows/stylua.yml` at the repo root; a workflow under
  `nvim/.github/` would never run.
- Quick startup check: `nvim --headless -u init.lua "+qa"`

## Commit Guidance

- Use clear, scoped commit messages:
  - `refactor: ...`
  - `feat: ...`
  - `fix: ...`
  - `docs: ...`
- Do not include unrelated generated artifacts.
