local M = {}

---Define highlight group for the winbar
local function setup_highlights()
  vim.api.nvim_set_hl(0, 'WinBarPath', {
    fg = '#c678dd', -- magenta, matches your lualine filename color
    bg = '#202328', -- matches your lualine background
    bold = true,
  })
  vim.api.nvim_set_hl(0, 'WinBarPathInactive', {
    fg = '#5c6370', -- dimmed grey for inactive windows
    bg = '#202328',
  })
end

---Find the project root (git root, falling back to cwd)
---@param bufpath string
---@return string
local function get_project_root(bufpath)
  local gitdir = vim.fn.finddir('.git', vim.fn.fnamemodify(bufpath, ':h') .. ';')
  if gitdir ~= '' then
    return vim.fn.fnamemodify(gitdir, ':h')
  end
  return vim.fn.getcwd()
end

---Get current buffer's path relative to project root.
---Called via %{v:lua...} in the winbar string, evaluated per-window at render time.
---@return string
function M.get_relative_path()
  local buf = vim.api.nvim_win_get_buf(0)
  local filepath = vim.api.nvim_buf_get_name(buf)

  -- No file in this window — clear winbar
  if filepath == '' then
    return ''
  end

  -- Skip special/plugin buffers (nvim-tree, dashboard, terminal, etc.)
  local buftype = vim.api.nvim_buf_get_option(buf, 'buftype')
  if buftype ~= '' then
    return ''
  end
  local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
  if ft == 'nvim-tree' or ft == 'alpha' or ft == 'TelescopePrompt' then
    return ''
  end

  local project_root = get_project_root(filepath)

  -- Compute relative path
  local relative
  if vim.startswith(filepath, project_root .. '/') then
    relative = filepath:sub(#project_root + 2)
  else
    relative = vim.fn.fnamemodify(filepath, ':.')
  end

  -- Show modified [+] indicator
  local modified = vim.api.nvim_buf_get_option(buf, 'modified') and ' [+]' or ''

  -- Use active or inactive highlight based on whether this window is focused.
  -- g:actual_curwin is set by Neovim during statusline/winbar evaluation
  -- to the window being rendered. Compare with the real current window.
  local render_win = vim.g.actual_curwin or vim.fn.win_getid()
  local is_focused = (vim.api.nvim_get_current_win() == render_win)
  local hl = is_focused and 'WinBarPath' or 'WinBarPathInactive'

  return string.format('%%#%s# %s%s %%*', hl, relative, modified)
end

-- Set up highlights on load
setup_highlights()

return M
