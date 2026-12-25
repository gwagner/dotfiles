return {
  "L3MON4D3/LuaSnip",
  enabled = false,
  dependencies = { "rafamadriz/friendly-snippets" },
  keys = function()
    return {}
  end,
  config = function()
    require("luasnip.loaders.from_vscode").lazy_load()
  end
}
