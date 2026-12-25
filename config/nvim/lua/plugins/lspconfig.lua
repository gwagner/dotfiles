return {
  "neovim/nvim-lspconfig",
  opts = {
    inlay_hints = { enabled = true },
  },
  dependencies = {
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
    "WhoIsSethDaniel/mason-tool-installer.nvim",
  },
  config = function()
    require("mason").setup({})
    require("mason-tool-installer").setup({
      ensure_installed = {
        "ansible-lint",
        "prettier",
        "sqlfmt",
      },
    })
    local masonLspConfig = require("mason-lspconfig")


    local capabilities = require("blink.cmp").get_lsp_capabilities({
      workspace = {
        didChangeWatchedFiles = {
          dynamicRegistration = true,
        },
      },
    }, true)

    vim.lsp.config("*", {
      capabilities = capabilities,
    })

    vim.lsp.config("clangd", {
      cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--header-insertion=iwyu",
        "--completion-style=detailed",
        "--fallback-style=llvm",
      },
    })

    vim.lsp.config('gopls', {
      filetypes = { "go", "gomod", "gowork", "gotmpl", "gohtmltmpl", "gotexttmpl" },
      settings = {
        gopls = {
          usePlaceholders = true,
          analyses = {
            unusedvariable = true,
            unusedparams = true,
          },
          staticcheck = true,
          gofumpt = true,
          hints = {
            rangeVariableTypes = true,
            parameterNames = true,
            constantValues = true,
            assignVariableTypes = true,
            compositeLiteralFields = true,
            compositeLiteralTypes = true,
            functionTypeParameters = true,
          },
        }
      }
    })

    vim.lsp.config("html", {
      filetypes = {
        "html",
        "templ",
        "tmpl",
        "twig",
        "gohtmltmpl",
      },

      root_markers = {
        "composer.json",
        "package.json",
        ".git",
      },

      init_options = {
        provideFormatter = false,
      },
    })

    local eslint_on_attach = vim.lsp.config.eslint.on_attach

    local eslint_group = vim.api.nvim_create_augroup(
      "EslintFixOnSave",
      { clear = true }
    )

    vim.lsp.config("eslint", {
      on_attach = function(client, bufnr)
        -- Preserve the original ESLint setup
        if not eslint_on_attach then
          return
        end

        eslint_on_attach(client, bufnr)

        -- Avoid duplicate autocmds when LSP reconnects
        vim.api.nvim_clear_autocmds({
          group = eslint_group,
          buffer = bufnr,
        })

        vim.api.nvim_create_autocmd("BufWritePre", {
          group = eslint_group,
          buffer = bufnr,
          callback = function()
            if #vim.lsp.get_clients({
                  bufnr = bufnr,
                  name = "eslint",
                }) > 0 then
              vim.cmd("LspEslintFixAll")
            end
          end,
        })
      end,
    })

    vim.lsp.config('ts_ls', {
      settings = {
        diagnostics = { ignoredCodes = { 2604 } }
      },
    })

    vim.lsp.config("zls", {
      settings = {
        enable_build_on_save = true,
      },
    })


    masonLspConfig.setup({
      ensure_installed = { "ansiblels", "bashls", "clangd", "dockerls", "emmet_language_server",
        "eslint", "gopls", "html", "intelephense", "jsonls", "lua_ls", "marksman", "pylsp",
        "tailwindcss", "twiggy_language_server", "ts_ls", "yamlls", "zls" },
      automatic_enable = true,
    })
  end,
}
