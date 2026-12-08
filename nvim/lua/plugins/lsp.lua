local function on_attach(event)
  local buf = event.buf
  local client = vim.lsp.get_client_by_id(event.data.client_id)
  local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc }) end

  map('n', 'gd', function() Snacks.picker.lsp_definitions() end, '[G]oto [D]efinition')
  map('n', 'gD', function()
    local clients = vim.lsp.get_clients { bufnr = buf, name = 'vtsls' }
    if #clients > 0 then
      clients[1]:exec_cmd {
        command = 'typescript.goToSourceDefinition',
        arguments = { vim.uri_from_bufnr(buf), vim.lsp.util.make_position_params(0, 'utf-16').position },
      }
    else
      vim.lsp.buf.declaration()
    end
  end, '[G]oto source [D]efinition')
  map('n', 'gr', function() Snacks.picker.lsp_references() end, '[G]oto [R]eferences')
  map('n', 'gi', function() Snacks.picker.lsp_implementations() end, '[G]oto [I]mplementation')
  map('n', 'gy', function() Snacks.picker.lsp_type_definitions() end, '[G]oto t[Y]pe definition')

  map('n', '<leader>lr', vim.lsp.buf.rename, '[L]SP [R]ename symbol')
  map({ 'n', 'x' }, '<leader>la', vim.lsp.buf.code_action, '[L]SP code [A]ction')
  map('n', '<leader>ls', function() Snacks.picker.lsp_symbols() end, '[L]SP document [S]ymbols')
  map('n', '<leader>lS', function() Snacks.picker.lsp_workspace_symbols() end, '[L]SP workspace [S]ymbols')
  map('n', '<leader>lc', vim.lsp.codelens.run, '[L]SP run [C]ode lens')

  if client and client:supports_method('textDocument/inlayHint', buf) then
    map('n', '<leader>lh', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf }) end, '[L]SP toggle inlay [H]ints')
  end
end

return {
  'neovim/nvim-lspconfig',
  dependencies = {
    { 'mason-org/mason.nvim', opts = {} },
    { 'mason-org/mason-lspconfig.nvim', opts = {} },
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    'saghen/blink.cmp',
  },
  config = function()
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
      callback = on_attach,
    })

    local capabilities = require('blink.cmp').get_lsp_capabilities()

    local servers = {
      vtsls = {
        on_attach = function(client, _)
          client.commands['_typescript.moveToFileRefactoring'] = function(command, ctx)
            local source_dir = vim.fn.expand '%:p:h'
            local source_ext = vim.fn.expand '%:e'
            local cwd = vim.uv.cwd() .. '/'
            local rel_default = source_dir .. '/'
            if vim.startswith(rel_default, cwd) then rel_default = rel_default:sub(#cwd + 1) end
            vim.ui.input({
              prompt = 'Move to: ',
              default = rel_default,
              completion = 'file',
            }, function(input)
              if not input or input == '' then return end
              if not input:match '%.[^/]+$' then input = input .. '.' .. source_ext end
              if not vim.startswith(input, '/') then input = cwd .. input end
              table.insert(command.arguments, input)
              local c = vim.lsp.get_client_by_id(ctx.client_id)
              if c then c:exec_cmd(command) end
            end)
          end
        end,
        settings = {
          vtsls = {
            enableMoveToFileCodeAction = true,
          },
        },
      },
      eslint = {},
      gopls = {
        settings = {
          gopls = {
            buildFlags = { '-tags=integration' },
          },
        },
      },
      pyright = {
        on_init = function(client)
          local root = client.workspace_folders and client.workspace_folders[1].name
          if root then
            local venv_dirs = { '.venv', 'venv', '.env', 'env' }
            for _, dir in ipairs(venv_dirs) do
              local venv_python = root .. '/' .. dir .. '/bin/python'
              if vim.uv.fs_stat(venv_python) then
                client.settings = vim.tbl_deep_extend('force', client.settings, {
                  python = { pythonPath = venv_python },
                })
                client:notify('workspace/didChangeConfiguration', {
                  settings = client.settings,
                })
                break
              end
            end
          end
        end,
        settings = {
          python = {
            analysis = {
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
            },
          },
        },
      },
      ruff = {},
      lua_ls = {
        on_init = function(client)
          if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
          end

          client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
            runtime = {
              version = 'LuaJIT',
              path = { 'lua/?.lua', 'lua/?/init.lua' },
            },
            workspace = {
              checkThirdParty = false,
              library = {
                vim.env.VIMRUNTIME,
              },
            },
          })
        end,
        settings = {
          Lua = {},
        },
      },
      ruby_lsp = {
        init_options = {
          addonSettings = {
            ['Ruby LSP Rails'] = {
              enablePendingMigrationsPrompt = false,
            },
          },
        },
      },
    }

    local ensure_installed = vim.tbl_keys(servers)
    vim.list_extend(ensure_installed, {
      'stylua',
      'biome',
      'goimports',
      'rubocop',
      'ruff',
      'ktlint',
    })

    -- After ensure_installed: mason has no sourcekit-lsp package (it ships with Xcode).
    if vim.fn.executable 'sourcekit-lsp' == 1 then servers.sourcekit = {} end

    if not vim.g.headless then require('mason-tool-installer').setup { ensure_installed = ensure_installed } end

    for name, server in pairs(servers) do
      server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
      vim.lsp.config(name, server)
      vim.lsp.enable(name)
    end
  end,
}
