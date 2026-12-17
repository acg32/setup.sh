local function safe_require(module)
  local ok, loaded = pcall(require, module)
  if not ok then
    return nil
  end
  return loaded
end

local ts_parsers = {
  "bash",
  "css",
  "dockerfile",
  "go",
  "html",
  "javascript",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "regex",
  "sql",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

return {
  {
    "navarasu/onedark.nvim",
    priority = 1000,
    lazy = false,
    config = function()
      local onedark = safe_require("onedark")
      if not onedark then
        return
      end
      onedark.setup({ style = "darker" })
      onedark.load()
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local lualine = safe_require("lualine")
      if not lualine then
        return
      end
      lualine.setup({
        options = {
          theme = "onedark",
          section_separators = "",
          component_separators = "",
        },
      })
    end,
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local gitsigns = safe_require("gitsigns")
      if not gitsigns then
        return
      end
      gitsigns.setup({
        on_attach = function(bufnr)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end

          map("n", "]h", function()
            if vim.wo.diff then
              vim.cmd.normal({ "]c", bang = true })
            else
              gitsigns.nav_hunk("next")
            end
          end, "Next git hunk")

          map("n", "[h", function()
            if vim.wo.diff then
              vim.cmd.normal({ "[c", bang = true })
            else
              gitsigns.nav_hunk("prev")
            end
          end, "Previous git hunk")

          map("n", "<leader>hs", gitsigns.stage_hunk, "Stage hunk")
          map("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")
          map("v", "<leader>hs", function()
            gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
          end, "Stage hunk")
          map("v", "<leader>hr", function()
            gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
          end, "Reset hunk")
          map("n", "<leader>hS", gitsigns.stage_buffer, "Stage buffer")
          map("n", "<leader>hp", gitsigns.preview_hunk, "Preview hunk")
          map("n", "<leader>hb", function()
            gitsigns.blame_line({ full = true })
          end, "Blame line")
          map("n", "<leader>hd", gitsigns.diffthis, "Diff this")
        end,
      })
    end,
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      local autopairs = safe_require("nvim-autopairs")
      if not autopairs then
        return
      end
      autopairs.setup()
    end,
  },
  {
    "echasnovski/mini.surround",
    event = "VeryLazy",
    config = function()
      local surround = safe_require("mini.surround")
      if not surround then
        return
      end
      surround.setup()
    end,
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash jump",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote Flash",
      },
      {
        "R",
        mode = { "o", "x" },
        function()
          require("flash").treesitter_search()
        end,
        desc = "Treesitter Search",
      },
    },
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      local which_key = safe_require("which-key")
      if not which_key then
        return
      end
      which_key.setup({
        spec = {
          { "<leader>b", group = "Buffer" },
          { "<leader>c", group = "Code" },
          { "<leader>f", group = "Find" },
          { "<leader>h", group = "Git hunk" },
          { "<leader>n", group = "Tree" },
          { "<leader>r", group = "Refactor" },
        },
      })
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        cond = function()
          return vim.fn.executable("make") == 1
        end,
      },
    },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
      { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Recent files" },
      { "<leader>f.", "<cmd>Telescope resume<cr>", desc = "Resume last search" },
      { "<leader>fw", "<cmd>Telescope grep_string<cr>", desc = "Grep word under cursor" },
      { "<leader>fd", "<cmd>Telescope diagnostics<cr>", desc = "Diagnostics" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Document symbols" },
    },
    config = function()
      local telescope = safe_require("telescope")
      if not telescope then
        return
      end
      telescope.setup({
        defaults = {
          layout_config = { prompt_position = "top" },
          sorting_strategy = "ascending",
          path_display = { "truncate" },
        },
      })
      pcall(telescope.load_extension, "fzf")
    end,
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    config = function()
      local neotree = safe_require("neo-tree")
      if not neotree then
        return
      end
      neotree.setup({
        close_if_last_window = true,
        enable_git_status = true,
        enable_diagnostics = true,
        default_component_configs = {
          indent = {
            with_markers = true,
          },
          git_status = {
            symbols = {
              added = "✚",
              modified = "",
              deleted = "✖",
              renamed = "󰁕",
              untracked = "",
              ignored = "",
              unstaged = "",
              staged = "✓",
              conflict = "",
            },
          },
        },
        filesystem = {
          follow_current_file = { enabled = true },
          use_libuv_file_watcher = true,
          hijack_netrw_behavior = "open_current",
          filtered_items = {
            hide_dotfiles = false,
            hide_gitignored = false,
            never_show = { ".git" },
            hide_by_name = {
              ".DS_Store",
              ".cache",
              ".venv",
              "node_modules",
              "dist",
              "build",
              "target",
            },
          },
        },
        window = {
          position = "left",
          width = 32,
        },
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local treesitter = safe_require("nvim-treesitter")
      if not treesitter then
        return
      end
      treesitter.setup()

      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          vim.schedule(function()
            if vim.fn.executable("tree-sitter") ~= 1 then
              return
            end
            local installed = {}
            for _, lang in ipairs(treesitter.get_installed()) do
              installed[lang] = true
            end
            local missing = {}
            for _, lang in ipairs(ts_parsers) do
              if not installed[lang] then
                table.insert(missing, lang)
              end
            end
            if #missing > 0 then
              treesitter.install(missing)
            end
          end)
        end,
      })
    end,
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local ibl = safe_require("ibl")
      if not ibl then
        return
      end

      vim.api.nvim_set_hl(0, "IndentGuideA", { fg = "#3b4252" })
      vim.api.nvim_set_hl(0, "IndentGuideB", { fg = "#434c5e" })
      vim.api.nvim_set_hl(0, "IndentGuideC", { fg = "#4c566a" })

      ibl.setup({
        indent = {
          char = "|",
          highlight = { "IndentGuideA", "IndentGuideB", "IndentGuideC" },
        },
        scope = { enabled = false },
        exclude = {
          filetypes = { "homepage" },
          buftypes = { "terminal", "nofile", "quickfix", "prompt" },
        },
      })
    end,
  },
  {
    "mason-org/mason.nvim",
    event = "VeryLazy",
    cmd = "Mason",
    config = function()
      local mason = safe_require("mason")
      if not mason then
        return
      end
      mason.setup()
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    cmd = { "MasonToolsInstall", "MasonToolsInstallSync", "MasonToolsUpdate" },
    dependencies = { "mason-org/mason.nvim" },
    config = function()
      local installer = safe_require("mason-tool-installer")
      if not installer then
        return
      end
      installer.setup({
        ensure_installed = {
          "tree-sitter-cli",
          "stylua",
          "ruff",
          "shfmt",
          "prettier",
        },
      })
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim" },
    config = function()
      local mason_lsp = safe_require("mason-lspconfig")
      if not mason_lsp then
        return
      end
      mason_lsp.setup({
        ensure_installed = {
          "bashls",
          "jsonls",
          "lua_ls",
          "ruff",
          "ty",
          "yamlls",
        },
        automatic_enable = {
          exclude = { "pyright" },
        },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "mason-org/mason-lspconfig.nvim",
    },
    config = function()
      local cmp_lsp = safe_require("cmp_nvim_lsp")
      if cmp_lsp then
        vim.lsp.config("*", {
          capabilities = cmp_lsp.default_capabilities(),
        })
      end

      vim.diagnostic.config({
        severity_sort = true,
        float = { border = "rounded" },
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
          },
        },
      })

      for _, server in ipairs({ "lua_ls", "bashls", "jsonls", "ruff", "ty", "yamlls" }) do
        vim.lsp.enable(server)
      end
    end,
  },
  {
    "hrsh7th/nvim-cmp",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-cmdline",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      local cmp = safe_require("cmp")
      local luasnip = safe_require("luasnip")
      if not cmp or not luasnip then
        return
      end

      local luasnip_loader = safe_require("luasnip.loaders.from_vscode")
      if luasnip_loader then
        luasnip_loader.lazy_load()
      end

      local cmp_autopairs = safe_require("nvim-autopairs.completion.cmp")
      if cmp_autopairs then
        cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
      end

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<C-n>"] = cmp.mapping.select_next_item(),
          ["<C-p>"] = cmp.mapping.select_prev_item(),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "path" },
          { name = "buffer" },
        }),
      })

      cmp.setup.cmdline({ "/", "?" }, {
        mapping = cmp.mapping.preset.cmdline(),
        sources = { { name = "buffer" } },
      })

      cmp.setup.cmdline(":", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources({
          { name = "path" },
          { name = "cmdline" },
        }),
      })
    end,
  },
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format buffer",
      },
    },
    config = function()
      local conform = safe_require("conform")
      if not conform then
        return
      end
      conform.setup({
        format_on_save = {
          timeout_ms = 2000,
          lsp_format = "fallback",
        },
        formatters_by_ft = {
          lua = { "stylua" },
          python = { "ruff_organize_imports", "ruff_format" },
          sh = { "shfmt" },
          json = { "prettier" },
          yaml = { "prettier" },
          markdown = { "prettier" },
        },
      })
    end,
  },
}
