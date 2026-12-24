local cmd = vim.api.nvim_command
local fn = vim.fn
local packer = nil

local function packer_verify()
  local install_path = fn.stdpath('data')..'/site/pack/packer/start/packer.nvim'

  if fn.empty(fn.glob(install_path)) > 0 then
    fn.system({ 'git', 'clone', 'https://github.com/wbthomason/packer.nvim', install_path })
    cmd 'packadd packer.nvim'
  end
end

local function packer_startup()
  if packer == nil then
    packer = require'packer'
    packer.init()
  end

  local use = packer.use
  packer.reset()

  -- Packer
  use 'wbthomason/packer.nvim'

  use {
      'nvim-telescope/telescope.nvim', tag = 'v0.2.2',
      requires = { {'nvim-lua/plenary.nvim'} }
  }

  use 'rebelot/kanagawa.nvim' -- colorscheme

  use {
      'nvim-treesitter/nvim-treesitter',
      run = function()
          local ts_update = require('nvim-treesitter.install').update({ with_sync = true })
          ts_update()
      end,
  }

  use 'L3MON4D3/LuaSnip'
  use 'saadparwaiz1/cmp_luasnip'

  use 'nvim-treesitter/nvim-treesitter-locals'
  use 'nvim-treesitter/nvim-treesitter-context'

  -- git
  use 'tpope/vim-fugitive'

  use {
    "~/workspace/goimplementations",
    config = function() 
      require("goimplementations").setup()
    end
  }

  -- pi-link transport + annotation threads with pi agents
  -- both live as subdirs of one repo; add them to rtp and source their
  -- plugin/ files by hand (packer's `rtp` option is applied too late for that)
  use {
    "bartek/nvim-plugins",
    config = function()
      local root = packer_plugins["nvim-plugins"].path
      for _, name in ipairs({ "pilink", "piannotate" }) do
        local dir = root .. "/" .. name .. ".nvim"
        vim.opt.runtimepath:append(dir)
        vim.cmd.source(dir .. "/plugin/" .. name .. ".lua")
      end
      require("pilink").setup({})
      require("piannotate").setup({}) -- mode = "immediate" (default) | "review"
    end
  }

  -- autocomplete and lsp support
  use 'hrsh7th/cmp-buffer'
  use 'hrsh7th/cmp-path'
  use 'hrsh7th/cmp-nvim-lsp'
  use 'hrsh7th/nvim-cmp'

  -- statusline
  use 'echasnovski/mini.nvim'

  use 'neovim/nvim-lspconfig' -- Configurations for Nvim LSP

  use 'ziglang/zig.vim'

  use 'ray-x/go.nvim'
  use 'ray-x/guihua.lua' -- recommended if need floating window support

  use 'bartek/epochconverter.nvim' -- my own little thing!

  use({ "iamcco/markdown-preview.nvim", run = "cd app && npm install", setup = function() vim.g.mkdp_filetypes = { "markdown" } end, ft = { "markdown" }, })
end

local function init()
  packer_verify()
  packer_startup()
end

return {
  init = init
}
