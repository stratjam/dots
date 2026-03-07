require("config.lazy")

require("nvim-tree").setup()

vim.opt.clipboard = "unnamedplus"

vim.opt.autoindent = true
vim.opt.number = true
vim.opt.cursorline = true

require('ayu').colorscheme()
