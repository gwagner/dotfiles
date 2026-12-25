return {
  'stevearc/conform.nvim',
  event = { "BufWritePre" },
  keys = {
    { "<leader>fc", function() require("conform").format() end, mode = { 'n' }, desc = "Format Current Buffer" },
  },
  opts = {
    log_level = vim.log.levels.WARN,
    formatters_by_ft = {
      javascript      = {
        "prettier",
        lsp_format = "never",
      },

      javascriptreact = {
        "prettier",
        lsp_format = "never",
      },

      typescript      = { "prettier" },
      typescriptreact = { "prettier" },
      css             = { "prettier" },
      html            = { "prettier" },
      sql             = { "sqlfmt" },
      json            = { "prettier" },
      jsonc           = { "prettier" },
      yaml            = { "prettier" },
      go              = {
        "goimports",
        "gofumpt",
        lsp_format = "never",
      },
    },
    default_format_opts = {
      timeout_ms = 2500,
      lsp_format = "fallback",
    },
    format_on_save = true,
    formatters = {
      prettier = {
        append_args = function(self, ctx)
          if vim.endswith(ctx.filename, ".tmpl") then
            return { "--parser", "html" }
          end
          return {}
        end,
      },
    },
  },
}
