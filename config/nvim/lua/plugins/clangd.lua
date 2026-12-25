return {
  "p00f/clangd_extensions.nvim",

  ft = {
    "c",
    "cpp",
    "objc",
    "objcpp",
    "cuda",
  },

  config = function(_, opts)
    require("clangd_extensions").setup(opts)
  end,

  opts = {
    inlay_hints = {
      inline = true,
    },
    ast = {
      --These require codicons (https://github.com/microsoft/vscode-codicons)
      role_icons = {
        type = "",
        declaration = "",
        expression = "",
        specifier = "",
        statement = "",
        ["template argument"] = "",
      },
      kind_icons = {
        Compound = "",
        Recovery = "",
        TranslationUnit = "",
        PackExpansion = "",
        TemplateTypeParm = "",
        TemplateTemplateParm = "",
        TemplateParamObject = "",
      },
    },
  },
}
