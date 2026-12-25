return {
  'stevearc/conform.nvim',
  event = { "BufWritePre" },
  keys = {
    { "<leader>fc", function() require("conform").format() end, mode = { 'n' }, desc = "Format Current Buffer" },
  },
  opts = {
    log_level = vim.log.levels.DEBUG,
    formatters_by_ft = {
      javascript = {
        "prettier"
      },
      typescript = {
        "prettier"
      },
      css = {
        "prettier"
      },
      html = {
        "prettier"
      },
      sql = {
        "sqlfmt"
      },
    },
    default_format_opts = {
      timeout_ms = 2500,
      lsp_format = "fallback",
    },

    format_on_save = function(bufnr)
      local ft = vim.bo[bufnr].filetype

      if ft == "go" then
        return nil
      end

      return {
        lsp_format = ft == "javascript"
            and "never" or "fallback",
      }
    end,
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
