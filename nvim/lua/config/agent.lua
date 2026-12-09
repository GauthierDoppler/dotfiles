local M = {}

local function notify_error(msg) vim.notify(msg, vim.log.levels.ERROR, { title = 'atelier agents send' }) end

local function send(atelier, text, row)
  local cmd = { atelier, 'agents', 'send' }
  if row then vim.list_extend(cmd, { '--to', row }) end
  vim.system(cmd, { stdin = text, text = true }, function(res)
    vim.schedule(function()
      if res.code == 0 then
        local queued = (res.stdout or ''):match '^queued (%d+)'
        local msg = queued and (queued .. ' comment(s) queued — Cmd+Shift+V in the Claude tab to paste') or 'sent to agent'
        vim.notify(msg, vim.log.levels.INFO, { title = 'atelier agents send' })
      elseif res.code == 3 and not row then
        local candidates = {}
        for line in (res.stdout or ''):gmatch '[^\n]+' do
          local id, label = line:match '^([^\t]+)\t(.*)$'
          if id then table.insert(candidates, { id = id, label = label }) end
        end
        if #candidates == 0 then return notify_error 'several agents, but no candidate listed' end
        vim.ui.select(candidates, {
          prompt = 'Send to agent',
          format_item = function(c) return c.label end,
        }, function(choice)
          if choice then send(atelier, text, choice.id) end
        end)
      else
        local err = vim.trim(res.stderr or '')
        notify_error(err ~= '' and err or ('exit ' .. res.code))
      end
    end)
  end)
end

function M.comment(first, last)
  local path = vim.fn.expand '%:~:.'
  if path == '' then return notify_error 'buffer has no file' end
  local atelier = vim.fn.expand '~/.local/bin/atelier'
  if vim.fn.executable(atelier) == 0 then return notify_error(atelier .. ' missing -- run ./install.sh') end
  local range = first == last and ('L' .. first) or ('L' .. first .. '-L' .. last)
  Snacks.input({ prompt = 'Comment for agent (' .. range .. ')' }, function(comment)
    if not comment or vim.trim(comment) == '' then return end
    send(atelier, ('%s %s: %s\n'):format(path, range, comment), nil)
  end)
end

return M
