-- Plugin manager: lazy.nvim (https://lazy.folke.io)
-- Plugin config lives in after/plugin/*.lua, so most specs here are bare.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { "Failed to clone lazy.nvim:\n" .. out, "ErrorMsg" } }, true, {})
    return
  end
end
vim.opt.rtp:prepend(lazypath)

local function local_dir(path)
  return vim.fn.isdirectory(vim.fn.expand(path)) == 1
end

require("lazy").setup({
  spec = {
    {
      "rebelot/kanagawa.nvim",
      lazy = false,
      priority = 1000,
      config = function()
        vim.cmd.colorscheme("kanagawa")
      end,
    },

    {
      "nvim-telescope/telescope.nvim",
      tag = "v0.2.2",
      dependencies = { "nvim-lua/plenary.nvim" },
    },

    -- main branch: no lazy-loading support, parsers installed via after/plugin/treesitter.lua
    { "nvim-treesitter/nvim-treesitter", branch = "main", lazy = false, build = ":TSUpdate" },
    "nvim-treesitter/nvim-treesitter-locals",
    "nvim-treesitter/nvim-treesitter-context",

    -- git
    "tpope/vim-fugitive",

    -- only on machines that have the checkout
    {
      dir = "~/workspace/goimplementations",
      cond = local_dir("~/workspace/goimplementations"),
      config = function()
        require("goimplementations").setup()
      end,
    },

    -- pi-link transport + annotation threads with pi agents.
    -- Both live as subdirs of one repo, which lazy.nvim can't express, so add
    -- them to the runtimepath and source their plugin/ files by hand.
    {
      "bartek/nvim-plugins",
      config = function(plugin)
        for _, name in ipairs({ "pilink", "piannotate" }) do
          local dir = plugin.dir .. "/" .. name .. ".nvim"
          vim.opt.rtp:append(dir)
          vim.cmd.source(dir .. "/plugin/" .. name .. ".lua")
        end
        require("pilink").setup({})
        require("piannotate").setup({}) -- mode = "immediate" (default) | "review"
      end,
    },

    -- autocomplete and lsp support
    "L3MON4D3/LuaSnip",
    "saadparwaiz1/cmp_luasnip",
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
    "hrsh7th/cmp-nvim-lsp",
    "hrsh7th/nvim-cmp",
    "neovim/nvim-lspconfig",

    -- statusline
    "echasnovski/mini.nvim",

    "ziglang/zig.vim",

    { "ray-x/go.nvim", dependencies = { "ray-x/guihua.lua" } },

    "bartek/epochconverter.nvim", -- my own little thing!

    {
      "iamcco/markdown-preview.nvim",
      ft = { "markdown" },
      cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
      build = "cd app && npm install",
      init = function()
        vim.g.mkdp_filetypes = { "markdown" }
      end,
    },
  },
  -- after/plugin/*.lua require these at startup, so load everything eagerly
  defaults = { lazy = false },
  install = { colorscheme = { "kanagawa" } },
  rocks = { enabled = false }, -- no plugin needs luarocks
  checker = { enabled = false },
  change_detection = { notify = false },
})
