return {
  "neovim/nvim-lspconfig",
  opts = {
    inlay_hints = { enabled = true },
  },
  dependencies = {
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
  },
  config = function()
    local masonLspConfig = require("mason-lspconfig")


    -- Get the local capabilities
    local capabilities = vim.lsp.protocol.make_client_capabilities()
    capabilities.workspace.didChangeWatchedFiles.dynamicRegistration = true

    -- Add in the cmp capabilities
    -- for k, v in pairs(require('cmp_nvim_lsp').default_capabilities()) do capabilities[k] = v end
    for k, v in pairs(require('blink.cmp').get_lsp_capabilities()) do capabilities[k] = v end

    capabilities.textDocument.completion.completionItem.snippetSupport = true


    vim.lsp.config('*', {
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

    vim.lsp.config('html', {
      filetypes = { 'html', 'templ', 'tmpl', 'twig' },
      init_options = {
        provideFormatter = false,
      }
    })

    vim.lsp.config('eslint', {
      on_attach = function(client, bufnr)
        vim.api.nvim_create_autocmd("BufWritePre", {
          buffer = bufnr,
          command = "EslintFixAll",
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
      automatic_installation = true,
      ensure_installed = { "ansiblels", "bashls", "clangd", "dockerls", "emmet_language_server",
        "eslint", "gopls", "html", "intelephense", "jsonls", "lua_ls", "marksman", "pylsp",
        "tailwindcss", "twiggy_language_server", "ts_ls", "yamlls", "zls" },
      automatic_enable = true,
    })
  end,
}
