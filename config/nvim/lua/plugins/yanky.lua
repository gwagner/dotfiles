return {
  "gbprod/yanky.nvim",
  dependencies = {
    { "kkharji/sqlite.lua" },
  },
  opts = {
    ring = {
      storage = "sqlite",
      storage_path = vim.fn.stdpath("data")
          .. "/databases/yanky.db",

      ignore_registers = { "_" },
      update_register_on_cycle = false,
    },
  },
  keys = {
    {
      "p",
      "<Plug>(YankyPutAfter)",
      mode = "n",
      desc = "Paste After",
    },
    {
      "P",
      "<Plug>(YankyPutBefore)",
      mode = "n",
      desc = "Paste Before",
    },
    {
      "p",
      "<Plug>(YankyPutBefore)",
      mode = "x",
      desc = "Replace Without Yanking",
    },
    {
      "P",
      "<Plug>(YankyPutBefore)",
      mode = "x",
      desc = "Replace Without Yanking",
    },
    {
      "y",
      "<Plug>(YankyYank)",
      mode = { "n", "x" },
      desc = "Yank Text",
    },
    {
      "<leader>ya",
      "ggyG",
      mode = "n",
      desc = "Yank whole file",
    },
    {
      "<leader>yb",
      "<cmd>Telescope yank_history<CR>",
      desc = "Yank History",
    },
  },
}
