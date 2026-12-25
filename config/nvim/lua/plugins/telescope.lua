local startup_dir

if vim.fn.argc() == 0 then
  startup_dir = vim.fn.getcwd()
elseif vim.fn.argc() == 1 then
  local path = vim.fn.fnamemodify(vim.fn.argv(0), ":p")

  if vim.fn.isdirectory(path) == 1 then
    startup_dir = vim.uv.fs_realpath(path) or path
  end
end

return {
  "nvim-telescope/telescope.nvim",
  lazy = false,
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-file-browser.nvim",
    "nvim-telescope/telescope-media-files.nvim",
    "nvim-tree/nvim-web-devicons",
    "gbprod/yanky.nvim",
    "jemag/telescope-diff.nvim",
  },
  keys = {
    { "<leader>fo", ":Telescope file_browser path=%:p:h select_buffer=true<CR>",   desc = "Open File Browser" },
    { "<leader>ff", ":Telescope find_files select_buffer=true<CR>",                desc = "Find Files (Fuzzy)" },
    { "<leader>fg", ":Telescope live_grep select_buffer=true<CR>",                 desc = "Find Files (Grep)" },
    { "<leader>ob", ":Telescope buffers select_buffer=true<CR>",                   desc = "Open Buffer" },
    { "<leader>fb", ":Telescope current_buffer_fuzzy_find select_buffer=true<CR>", desc = "Fuzzy Find in Buffer" },
    { "<leader>fr", ":Telescope lsp_references select_buffer=true<CR>",            desc = "LSP References" },
    { "<leader>fi", ":Telescope lsp_implementations select_buffer=true<CR>",       desc = "LSP Implementations" },
    {
      "<leader>fd",
      function()
        require("telescope").extensions.diff.diff_files({ hidden = true })
      end,
      desc = "Diff 2 files"
    },
  },
  config = function()
    require("telescope").setup {
      defaults = {
        file_ignore_patterns = {
          ".*node_modules.*", ".*images.*",
        },
      },
      extensions = {
        file_browser = {
          hijack_netrw = false,
        }
      }
    }

    require("telescope").load_extension("file_browser")
    require("telescope").load_extension("media_files")
    require("telescope").load_extension("yank_history")
    require("telescope").load_extension("diff")

    -- Sartup with find files
    if startup_dir then
      vim.api.nvim_create_autocmd("VimEnter", {
        group = vim.api.nvim_create_augroup(
          "TelescopeStartup",
          { clear = true }
        ),

        once = true,

        callback = function()
          -- Skip headless Neovim sessions
          if #vim.api.nvim_list_uis() == 0 then
            return
          end

          vim.schedule(function()
            local root = vim.fs.root(startup_dir, ".git")
                or vim.fs.root(startup_dir, {
                  "go.work",
                  "go.mod",
                  "package.json",
                  "Cargo.toml",
                  "build.zig",
                  "Makefile",
                  "pyproject.toml",
                  ".project_root",
                  ".obsidian",
                })
                or startup_dir

            -- Clear the initial directory browser if present
            if vim.bo.filetype == "netrw" then
              vim.cmd.enew()
            end

            vim.api.nvim_set_current_dir(root)
            require("telescope.builtin").find_files({
              cwd = root,
            })
          end)
        end,
      })
    end
  end
}
