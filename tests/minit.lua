#!/usr/bin/env -S nvim -l

vim.env.LAZY_STDPATH = ".tests"
vim.env.LAZY_PATH = vim.env.LAZY_PATH or vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "lazy.nvim")

if vim.fn.isdirectory(vim.env.LAZY_PATH) == 1 then
  loadfile(vim.env.LAZY_PATH .. "/bootstrap.lua")()
else
  load(
    vim.fn.system("curl -s https://raw.githubusercontent.com/folke/lazy.nvim/main/bootstrap.lua"),
    "bootstrap.lua"
  )()
end

-- Reuse the installed plugin for offline image integration tests.
local snacks = vim.fs.joinpath(vim.fs.dirname(vim.env.LAZY_PATH), "snacks.nvim")
require("lazy.minit").setup({
  spec = {
    { dir = vim.uv.cwd(), name = "PithyVim" },
    { "nvim-mini/mini.test", name = "mini.test" },
    { "folke/snacks.nvim", lazy = true, dir = vim.fn.isdirectory(snacks) == 1 and snacks or nil },
  },
})
