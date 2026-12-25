return {
  "DrKJeff16/project.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    require("project").setup({
      use_git = false,

      lsp = {
        enabled = false,
      },

      scope_chdir = "global",

      patterns = {
        ".git",
        "Makefile",
        "package.json",
        "go.work",
        "go.mod",
        "go.sum",
        "Cargo.toml",
        "build.zig",
        "pyproject.toml",
        ".project_root",
        ".obsidian",
      },
    })
  end,
}
