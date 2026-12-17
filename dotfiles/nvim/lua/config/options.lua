local opt = vim.opt

opt.number = true
opt.relativenumber = false
opt.cursorline = true
opt.colorcolumn = "100"
opt.signcolumn = "yes"
opt.splitright = true
opt.splitbelow = true
opt.wrap = false
opt.scrolloff = 5
opt.sidescrolloff = 5
opt.showmode = false
opt.termguicolors = true
opt.background = "dark"
opt.updatetime = 300
opt.timeoutlen = 400

opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true
opt.smartindent = true

opt.clipboard = "unnamedplus"
-- Use built-in OSC 52 over SSH when no local display clipboard is available.
if (vim.env.SSH_TTY or vim.env.SSH_CONNECTION) and not vim.env.DISPLAY and not vim.env.WAYLAND_DISPLAY then
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = osc52.copy("+"),
      ["*"] = osc52.copy("*"),
    },
    paste = {
      ["+"] = paste,
      ["*"] = paste,
    },
  }
end
opt.undofile = true

opt.completeopt = { "menu", "menuone", "noselect" }

local undo_dir = vim.fn.stdpath("state") .. "/undo"
if vim.fn.isdirectory(undo_dir) == 0 then
  vim.fn.mkdir(undo_dir, "p")
end
opt.undodir = undo_dir
