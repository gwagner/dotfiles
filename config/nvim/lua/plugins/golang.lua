return {
  "ray-x/go.nvim",
  dependencies = { -- optional packages
    'mfussenegger/nvim-dap',
    'rcarriga/nvim-dap-ui',
    'theHamsta/nvim-dap-virtual-text',
    "ray-x/guihua.lua",
    "neovim/nvim-lspconfig",
    "nvim-treesitter/nvim-treesitter",
  },
  config = function()
    require("go").setup(
      {
        lsp_cg = false,
        lsp_inlay_hints = {
          enable = false
        },
      }
    )
  end,
  ft = {
    "go",
    "gomod",
    "gowork",
  },
  build = ':lua require("go.install").update_all_sync()' -- if you need to install/update all binaries
}
