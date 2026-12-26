-- Install lazy vim for the first time.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- On nixos the lock file is read-only: only the repo changes the pins. Lazy
-- rewrites it after every restore, clean or install, and would error.
local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
if vim.fn.filereadable(lockfile) == 1 and vim.fn.filewritable(lockfile) == 0 then
  require("lazy.manage.lock").update = function() end
end

-- Lazy vim configuration.
local lazy_config = {
	ui = {
		border = "rounded"
	},
  defaults = {
    lazy = false,
    -- Always use the latest git commit.
    version = false,
  },
  checker = {
    -- check for plugin updates periodically
    enabled = false,
    -- notify on update
    notify = false,
  },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
}

vim.g['colortheme'] = "gruvbox_shokry"

require("lazy").setup({
  -- UI
  -----
  -- Colorschemes
  { "rose-pine/neovim", name = "rose-pine", lazy = true },
  { "catppuccin/nvim", name = "catppuccin", lazy = true },
  -- { "ellisonleao/gruvbox.nvim", lazy = true },
  { "sainnhe/gruvbox-material", lazy = true },
  { "https://gitlab.com/motaz-shokry/gruvbox.nvim", name = "gruvbox_shokry", lazy = true },
	{
		"nvim-lualine/lualine.nvim",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},
	},
  {
    'kevinhwang91/nvim-hlslens',
     config = function()
       require("plugin-config.qol.hlslens")
     end,
  },
  -- {
  --   "m4xshen/smartcolumn.nvim",
  --   config = function()
  --     require("plugin-config.qol.smartcolumn")
  --   end,
  -- },


  -- Base
  --------------
  {
    "mikavilpas/yazi.nvim",
    version = "*", -- use the latest stable version
    event = "VeryLazy",
    dependencies = {
      { "nvim-lua/plenary.nvim", lazy = true },
    },
    keys = {
      { "<leader>f", mode = { "n", "x" }, "<cmd>Yazi<cr>", desc = "Open yazi at the current file" },
      -- { "<leader>cw", "<cmd>Yazi cwd<cr>", desc = "Open the file manager in nvim's working directory" },
      { "<c-up>", "<cmd>Yazi toggle<cr>", desc = "Resume the last yazi session" },
    },
		config = function()
			require("plugin-config.yazi")
		end,
  },
	{
		"nvim-treesitter/nvim-treesitter",
    branch = 'main',
    build = ":TSUpdate",
    lazy = false,
		config = function()
			require("plugin-config.treesitter")
		end,
	},
  {
    "XXiaoA/atone.nvim",
		keys = {
			{ "<leader>u", ":Atone toggle<CR>", "n", desc = "Toggle atone undo tree", silent = true, noremap = true },
		},
		config = function()
			require("plugin-config.atone")
		end,
  },
	{
		"folke/todo-comments.nvim",
		config = function()
			require("plugin-config.todo-comment")
		end,
	},
	{
		"NvChad/nvim-colorizer.lua",
		cmd = "ColorizerToggle",
		keys = {
			{ "<leader>c", ":ColorizerToggle<CR>", "n", desc = "toggle colorizer", silent = true, noremap = true },
		},
		config = function()
			require("plugin-config.nvim-colorizer")
		end,
	},
  {
    "nvimtools/hydra.nvim",
    config = function()
      require("plugin-config.hydra")
      require("plugin-config.git.hunks")
      require("plugin-config.lsp.diagnostics")
    end,
  },
	{
		"folke/which-key.nvim",
    event = 'VimEnter',
		config = function()
			require("plugin-config.which-key")
		end,
	},

  -- Programming (LSP)
  --------------------
  -- Git
	{
		"lewis6991/gitsigns.nvim",
    version = "*",
    config = function()
      require("plugin-config.git.gitsigns")
      require("plugin-config.git.commit")
      require("plugin-config.git.push")
    end,
	},
	{
		"esmuellert/codediff.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    -- cmd = "CodeDiff",
    config = function()
      require("plugin-config.git.codediff")
    end,
	},
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
    },
    config = function()
      require("plugin-config.lsp.mason")
    end,
    post_checkout = function()
      vim.cmd("MasonToolsInstall")
    end,
  },
	{
		"saghen/blink.cmp",
    version = '1.*',
    dependencies = {
      -- Snippets. blink expands them with the engine built into nvim.
      "rafamadriz/friendly-snippets"
		},
		config = function()
			require("plugin-config.lsp.blink")
		end,
	},
  -- Lint and format.
  {
    "mfussenegger/nvim-lint",
    event = {
      "BufReadPre",
      "BufNewFile",
    },
		config = function()
			require("plugin-config.lsp.nvim-lint")
		end,
  },
  {
    'stevearc/conform.nvim',
		config = function()
			require("plugin-config.lsp.conform")
		end,
  },
  -- Other nice stuff.
  {
    'Bekaboo/dropbar.nvim',
    config = function()
			require("plugin-config.lsp.dropbar")
    end
  },



  -- Language Specific
  --------------------
  -- Markdown
  {
    "brianhuster/live-preview.nvim",
    cmd = "LivePreview",
    keys = {
      {
        "<leader>M",
        function() require("plugin-config.markdown").toggle_browser() end,
        ft = "markdown",
        desc = "Toggle markdown preview in the browser",
      },
    },
    config = function()
      -- One port per nvim, so two of them can preview at the same time.
      require("livepreview.config").set({ port = 20000 + vim.uv.os_getpid() % 10000 })
    end,
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    keys = {
      {
        "<leader>m",
        function() require("plugin-config.markdown").toggle() end,
        ft = "markdown",
        desc = "Toggle markdown preview inside nvim",
      },
    },
    opts = {
      enabled = false, -- off until <leader>m
      anti_conceal = { enabled = false }, -- keep the cursor line rendered too
      overrides = { preview = { enabled = true } }, -- :RenderMarkdown preview, side by side
    },
  },
	{
		"mzlogin/vim-markdown-toc",
		ft = { "markdown" }
	},


  -- Quality of life
  ------------------
  {
    "rachartier/tiny-glimmer.nvim",
    event = "VeryLazy",
    priority = 10,
    config = function()
      require("plugin-config.qol.tiny-glimmer")
    end,
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    config = function()
      require("plugin-config.qol.snacks")
      require("plugin-config.qol.cheatsheet")
      require("plugin-config.qol.table-align")
    end,
  },
  {
    "TKasperczyk/snacks-gallery.nvim",
    dependencies = { "folke/snacks.nvim" },
    opts = {},
    keys = {
      { "<leader>gi", function() require("snacks-gallery").open() end, desc = "Gallery" },
    },
  }
}, lazy_config)

vim.api.nvim_set_keymap("n", "<leader>2", ":Lazy<CR>", {
  desc = 'Open up Lazy',
  noremap = true,
  silent = false
})
require("plugin-config.colorscheme").colorscheme_conf[vim.g['colortheme']]()
vim.keymap.set('n', '<leader>1', function()
  require("plugin-config.colorscheme").colorscheme_selector() 
end, { desc = 'Open up theme selector', silent = false })
