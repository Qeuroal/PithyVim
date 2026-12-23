-- Herdr edge navigation is adapted from paulbkim-dev/vim-herdr-navigation (MIT).

local M = {}

--{{{> Qeuroal: herdr
local function focus_herdr(command)
  local ok, output = pcall(vim.fn.system, command)
  if not ok or vim.v.shell_error ~= 0 then
    local message = vim.trim(output)
    if message == "" then
      message = "exit status " .. vim.v.shell_error
    end
    vim.notify(command[1] .. " pane navigation failed: " .. message, vim.log.levels.ERROR)
  end
end

local function navigate(nvim_tmux_nav, wincmd, direction, tmux_fn)
  local pane = vim.env.HERDR_PANE_ID
  local in_herdr = pane ~= nil and pane ~= ""
  local desktop = vim.env.HC_TERMINAL_ID
  local in_desktop = desktop ~= nil and desktop ~= ""
  if not in_herdr and not in_desktop then
    return nvim_tmux_nav[tmux_fn]()
  end

  local prev = vim.api.nvim_get_current_win()
  if not pcall(vim.cmd, "wincmd " .. wincmd) then
    return
  end
  if vim.api.nvim_get_current_win() ~= prev then
    return
  end
  if in_herdr then
    local herdr = vim.env.HERDR_BIN_PATH
    if not herdr or herdr == "" or vim.fn.executable(herdr) == 0 then
      herdr = "herdr"
    end
    focus_herdr { herdr, "pane", "focus", "--direction", direction, "--pane", pane }
  elseif in_desktop then
    focus_herdr { "herdr-app", "do", "pane.go", "--direction", direction }
  end
end
--<}}}

function M.setup()
  local nvim_tmux_nav = require("nvim-tmux-navigation")

  nvim_tmux_nav.setup {
    disable_when_zoomed = true, -- defaults to false
  }

  local directions = {
    { lhs = "<C-h>", wincmd = "h", direction = "left", tmux_fn = "NvimTmuxNavigateLeft" },
    { lhs = "<C-j>", wincmd = "j", direction = "down", tmux_fn = "NvimTmuxNavigateDown" },
    { lhs = "<C-k>", wincmd = "k", direction = "up", tmux_fn = "NvimTmuxNavigateUp" },
    { lhs = "<C-l>", wincmd = "l", direction = "right", tmux_fn = "NvimTmuxNavigateRight" },
  }
  for _, d in ipairs(directions) do
    vim.keymap.set("n", d.lhs, function()
      navigate(nvim_tmux_nav, d.wincmd, d.direction, d.tmux_fn)
    end, { desc = "Navigate " .. d.direction .. " (vim/herdr)" })
  end
  vim.keymap.set("n", "<C-\\>", nvim_tmux_nav.NvimTmuxNavigateLastActive)
  vim.keymap.set("n", "<C-Space>", nvim_tmux_nav.NvimTmuxNavigateNext)
end

return M
