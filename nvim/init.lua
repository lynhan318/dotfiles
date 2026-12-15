-- Enable Lua bytecode cache for faster startup (Neovim 0.9+)
vim.loader.enable()

local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

-- Auto-install lazy.nvim if not present
if not vim.uv.fs_stat(lazypath) then
  print "Installing lazy.nvim...."
  vim.fn.system {
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  }
end

vim.opt.rtp:prepend(lazypath)

require "core/options"
require "core/autocmds"
require "core/keymaps"
require "core/multicursor"
require "core/navigate"
require("lazy").setup "plugins"

-- ui2 (experimental since 0.12): messages and cmdline without the
-- "Press ENTER" prompt. g< reopens the last message; delete to turn it off.
require("vim._core.ui2").enable()
