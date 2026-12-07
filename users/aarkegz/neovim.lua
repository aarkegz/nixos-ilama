-- Enable true color support (fixes colors in tmux)
vim.opt.termguicolors = true

-- Editor settings
vim.opt.number = true          -- Enable line numbers
vim.opt.cursorline = true      -- Enable cursor line highlighting
vim.opt.shiftwidth = 4         -- Indent width
vim.opt.tabstop = 4            -- Tab width
vim.opt.expandtab = true       -- Use spaces instead of tabs

-- Clipboard
-- vim.g.clipboard = {
--   name = 'OSC 52',
--   copy = {
--     ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
--     ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
--   },
--   paste = {
--     ['+'] = require('vim.ui.clipboard.osc52').paste('+'),
--     ['*'] = require('vim.ui.clipboard.osc52').paste('*'),
--   },
-- }
-- vim.opt.clipboard = "unnamedplus"


-- Filetype-specific settings
local ident2_callback = function()
  vim.opt_local.tabstop = 2
  vim.opt_local.shiftwidth = 2
end
vim.api.nvim_create_autocmd("FileType", {
  pattern = "nix",
  callback = ident2_callback, 
})
vim.api.nvim_create_autocmd("FileType", {
  pattern = "lua",
  callback = ident2_callback, 
})

-- Custom commands
vim.api.nvim_create_user_command("W", function()
  vim.cmd("w !sudo tee % > /dev/null")
  vim.cmd("e!")
end, { desc = "Write file with sudo" })

vim.api.nvim_create_user_command("WQ", function()
  vim.cmd("w !sudo tee % > /dev/null")
  vim.cmd("e!")
  vim.cmd("q!")
end, { desc = "Write file with sudo" })

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",wl-clipboard
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Configure plugins
require("lazy").setup({
  {
    "sainnhe/everforest",
    lazy = false,
    priority = 1000,
    config = function()
      vim.g.everforest_background = "medium"
      vim.cmd.colorscheme("everforest")
    end,
  },
})

