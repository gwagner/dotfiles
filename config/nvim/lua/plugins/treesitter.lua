return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  branch = "main",
  build = ':TSUpdate',
  dependencies = {}, -- tree-sitter CLI must be installed system-wide
  config = function()
    local treesitter = require("nvim-treesitter")
    treesitter.setup()

    vim.treesitter.language.register(
      "gotmpl",
      { "gohtmltmpl", "gotexttmpl" }
    )

    treesitter.install({
      "go",
      "gomod",
      "gowork",
      "gotmpl",
      "css",
      "html",
      "javascript",
      "typescript",
      "jsdoc",
      "json",
      "jsonc",
      "c",
      "java",
      "toml",
      "tsx",
      "lua",
      "cpp",
      "python",
      "rust",
      "dart",
      "yaml",
      "vue",
      "markdown",
      "markdown_inline",
      "php",
      "php_only",
      "latex",
      "typst",
      "zig",
      "sql",
      "comment",
    })
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("TreesitterHighlight", {
        clear = true,
      }),
      callback = function(args)
        pcall(vim.treesitter.start, args.buf)
      end,
    })
  end,
}
