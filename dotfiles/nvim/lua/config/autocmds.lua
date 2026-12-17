local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

local trim_skip_ft = {
  diff = true,
  markdown = true,
}

local trim_group = augroup("TrimTrailingWhitespace", { clear = true })
autocmd("BufWritePre", {
  group = trim_group,
  pattern = "*",
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" or not vim.bo[ev.buf].modifiable or vim.bo[ev.buf].readonly then
      return
    end
    if trim_skip_ft[vim.bo[ev.buf].filetype] then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

local yank_group = augroup("HighlightYank", { clear = true })
autocmd("TextYankPost", {
  group = yank_group,
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

local ts_group = augroup("TreesitterStart", { clear = true })
autocmd("FileType", {
  group = ts_group,
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) and pcall(require, "nvim-treesitter") then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

local lsp_group = augroup("UserLspAttach", { clear = true })
autocmd("LspAttach", {
  group = lsp_group,
  callback = function(ev)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
    end

    -- Keep Neovim 0.11+ built-in gr* defaults (grr, grn, gra, gri, gO) intact.
    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
    map("n", "gt", vim.lsp.buf.type_definition, "Go to type definition")
    map("n", "K", vim.lsp.buf.hover, "Hover")
    map("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
  end,
})

vim.filetype.add({
  extension = {
    arch = "python",
    run = "python",
    s3cfg = "dosini",
    ghci = "haskell",
  },
  filename = {
    [".ghci"] = "haskell",
    [".aws/credentials"] = "dosini",
  },
  pattern = {
    ["env%.dist.*"] = "sh",
    [".*%.ini%.template"] = "dosini",
    [".*%.yml%.template"] = "yaml",
    ["nginx.*%.conf"] = "nginx",
    ["%.X.*"] = "xdefaults",
  },
})

local sql_group = augroup("SqlCommentString", { clear = true })
autocmd("FileType", {
  group = sql_group,
  pattern = "sql",
  callback = function()
    vim.opt_local.commentstring = "-- %s"
  end,
})

local number_group = augroup("EnableLineNumbers", { clear = true })
autocmd({ "BufEnter", "BufWinEnter" }, {
  group = number_group,
  callback = function()
    if vim.bo.buftype ~= "" then
      return
    end
    if vim.bo.filetype == "homepage" then
      return
    end
    vim.wo.number = true
    vim.wo.relativenumber = false
  end,
})

local tree_group = augroup("NeoTreeOnDir", { clear = true })
autocmd("VimEnter", {
  group = tree_group,
  callback = function()
    if vim.fn.argc() ~= 1 then
      return
    end
    local dir = vim.fn.argv(0)
    if vim.fn.isdirectory(dir) ~= 1 then
      return
    end
    vim.cmd("cd " .. vim.fn.fnameescape(dir))
    local ok, neotree = pcall(require, "neo-tree.command")
    if ok then
      neotree.execute({ action = "focus", source = "filesystem", position = "left" })
    end
  end,
})
