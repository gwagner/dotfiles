return {
  "kdheepak/lazygit.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  keys = {
    {
      "<leader>gg",
      function()
        local file = vim.api.nvim_buf_get_name(0)

        if file == "" or vim.bo.buftype ~= "" then
          vim.notify("No active file", vim.log.levels.WARN)
          return
        end

        -- Resolve symlinks to the actual repository location
        local real_file = vim.uv.fs_realpath(file)
        local dir = real_file and vim.fs.dirname(real_file)
            or vim.uv.fs_realpath(vim.fs.dirname(file))

        if not dir then
          return
        end

        if vim.env.GIT_DIR or vim.env.GIT_WORK_TREE then
          vim.notify(
            "Git environment overrides detected",
            vim.log.levels.WARN
          )
          return
        end

        -- Ask Git to determine the actual repository root
        local result = vim.system({
          "git", "-C", dir,
          "rev-parse", "--show-toplevel"
        }, { text = true }):wait()

        if result.code ~= 0 then
          vim.notify(
            "File is not inside a Git repository",
            vim.log.levels.WARN
          )
          return
        end

        local root = vim.trim(result.stdout)

        require("lazygit").lazygit(root)
      end,
      desc = "Open LazyGit at Repository Root",
    },
  },
}
