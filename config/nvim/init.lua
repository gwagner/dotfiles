local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })

  if vim.v.shell_error ~= 0 then
    error("Failed to install lazy.nvim:\n" .. output)
  end
end

vim.opt.rtp:prepend(lazypath)
package.path = package.path .. ";" .. vim.fn.stdpath("config") .. "/?.lua;"

-- Change the leader key from the default ; to <space>
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Setup a python provider
vim.g.python3_host_prog = "/usr/bin/python3"

vim.filetype.add({
  extension = {
    gotmpl = "gotmpl",
    gohtmltmpl = "gohtmltmpl",
    gotexttmpl = "gotexttmpl",
  },

  pattern = {
    [".*/templates/.*%.tmpl"] = "gohtmltmpl",
  },
})

-- Setup tabs to only be 2 spaces instead of 4-5
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.softtabstop = 2

-- New line at end of file
vim.opt.endofline = true

-- Soft line breaks
vim.o.linebreak = true

-- Add highlighting to the line that the cursor is on
vim.opt.cursorline = true

-- Show Line Numbers
vim.opt.signcolumn = "yes"
vim.opt.number = true
vim.opt.relativenumber = true

-- Enable Spellcheck
vim.opt.spelllang = "en_us"
vim.opt.spell = false

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup(
    "WritingSpellcheck",
    { clear = true }
  ),

  pattern = {
    "markdown",
    "text",
    "gitcommit",
  },

  callback = function()
    vim.opt_local.spell = true
  end,
})

-- Enable folding by expression
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevelstart = 99

require("lazy").setup("plugins")

-- Extra nvim-cmp theme data
-- require("includes.cmp-supplemental")


-- always use the system clipboard
vim.opt.clipboard = "unnamedplus"

-- Fix the way that neovim deals with yank and put
vim.keymap.set("x", "p", 'P', { silent = true, nowait = true, noremap = true })
vim.keymap.set("n", "dd", '"_dd', { silent = true, nowait = true, noremap = true })

-- set ignorecase/smartcase for searching
vim.opt.ignorecase = true -- Ignore case letters when search
vim.opt.smartcase = true  -- Ignore lowercase for the whole pattern

-- disable mouse interactions other than scrolling
vim.opt.mouse = "nv"

-- enable shift-tab to outdent
vim.keymap.set("i", "<S-Tab>", "<C-d>")

-- Enable hjkl in insert mode
vim.keymap.set("i", "<C-h>", "<Left>", { silent = true, nowait = true })
vim.keymap.set("i", "<C-j>", "<Down>", { silent = true, nowait = true })
vim.keymap.set("i", "<C-k>", "<Up>", { noremap = true, silent = true, nowait = true })
vim.keymap.set("i", "<C-l>", "<Right>", { silent = true, nowait = true })


-- Enable wb in insert mode
vim.keymap.set("i", "<C-w>", "<C-o>w", { silent = true, nowait = true })
vim.keymap.set("i", "<C-b>", "<C-o>b", { silent = true, nowait = true })


-- Remove Line Numbers in the Terminal
vim.api.nvim_create_autocmd({ "TermOpen" }, {
  pattern = { "*" },
  callback = function()
    if vim.opt.buftype:get() == "terminal" then
      vim.cmd(":setlocal nonumber norelativenumber")
    end
  end
})

-- Automatically enter insert mode when moving to a terminal
vim.api.nvim_create_autocmd({ "TermOpen", "BufEnter" }, {
  pattern = { "*" },
  callback = function()
    if vim.opt.buftype:get() == "terminal" then
      vim.cmd(":startinsert")
    end
  end
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup(
    "QuickfixKeymaps",
    { clear = true }
  ),

  pattern = "qf",

  callback = function(args)
    vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", {
      buffer = args.buf,
      silent = true,
      desc = "Close Quickfix",
    })
  end,
})

vim.filetype.add({
  pattern = {
    [".*/defaults/.*%.ya?ml"] = "yaml.ansible",
    [".*/host_vars/.*%.ya?ml"] = "yaml.ansible",
    [".*/group_vars/.*%.ya?ml"] = "yaml.ansible",
    [".*/playbooks?/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/.*/tasks/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/.*/handlers/.*%.ya?ml"] = "yaml.ansible",
    [".*/tasks/.*%.ya?ml"] = "yaml.ansible",
    [".*/molecule/.*%.ya?ml"] = "yaml.ansible",
  },
})

local zig_pattern = { '*.zig', '*.zon' }

-- Format on write
-- local format_on_save_pattern = {}
-- tableMerge(format_on_save_pattern, lua_pattern, markup_pattern, typescript_pattern, zig_pattern)
-- vim.api.nvim_create_autocmd('BufWritePre', {
--   pattern = format_on_save_pattern,
--   callback = function()
--     vim.lsp.buf.format()
--   end,
-- })

local sqlc_jobs = {}

local function generate_sqlc(config)
  -- Queue another run if generation is already running.
  if sqlc_jobs[config] then
    sqlc_jobs[config].pending = true
    return
  end

  local job = { pending = false }
  sqlc_jobs[config] = job

  vim.system({
    "sqlc",
    "-f",
    config,
    "generate",
  }, {
    cwd = vim.fs.dirname(config),
    text = true,
  }, function(result)
    vim.schedule(function()
      sqlc_jobs[config] = nil

      if result.code ~= 0 then
        vim.notify(
          result.stderr or "SQLC generation failed",
          vim.log.levels.ERROR,
          { title = "SQLC" }
        )
      end

      -- A SQL file was saved during generation.
      if job.pending then
        generate_sqlc(config)
      end
    end)
  end)
end

vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup(
    "SqlcGenerate",
    { clear = true }
  ),

  pattern = {
    "*.sql",
    "sqlc.yaml",
    "sqlc.yml",
    "sqlc.json",
  },

  callback = function(args)
    if vim.fn.executable("sqlc") ~= 1 then
      return
    end

    local filename = vim.api.nvim_buf_get_name(args.buf)

    local config = vim.fs.find({
      "sqlc.yaml",
      "sqlc.yml",
      "sqlc.json",
    }, {
      path = vim.fs.dirname(filename),
      upward = true,
      type = "file",
    })[1]

    if config then
      generate_sqlc(config)
    end
  end,
})


-- Disable Wrapping for specific files
local original_wrap = vim.opt.wrap
vim.api.nvim_create_autocmd('BufEnter', {
  pattern = zig_pattern,
  callback = function()
    vim.opt.wrap = false
  end,
})

vim.api.nvim_create_autocmd('BufLeave', {
  pattern = zig_pattern,
  callback = function()
    vim.opt.wrap = original_wrap
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup(
    "LspKeymaps",
    { clear = true }
  ),

  callback = function(args)
    local opts = {
      buffer = args.buf,
      silent = true,
    }

    vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help,
      vim.tbl_extend("force", opts, {
        desc = "LSP Signature Help",
      })
    )

    vim.keymap.set("n", "<C-j>", vim.lsp.buf.definition,
      vim.tbl_extend("force", opts, {
        desc = "LSP Go to Definition",
      })
    )

    vim.keymap.set("n", "gd", vim.lsp.buf.definition,
      vim.tbl_extend("force", opts, {
        desc = "LSP Go to Definition",
      })
    )
  end,
})

-- vim.api.nvim_create_autocmd('BufWritePre', {
--   pattern = zig_pattern,
--   callback = function(ev)
--     vim.lsp.buf.code_action({
--       context = { only = { "source.fixAll" } },
--       apply = true,
--     })
--   end
-- })
--
-- vim.api.nvim_create_autocmd('BufWritePre', {
--   pattern = zig_pattern,
--   callback = function(ev)
--     vim.lsp.buf.code_action({
--       context = { only = { "source.organizeImports" } },
--       apply = true,
--     })
--   end
-- })


-- Setup some markdown specific commands
-- vim.api.nvim_create_autocmd('BufEnter', {
--   pattern = markdown_pattern,
--   callback = function()
--     require('cmp').setup.buffer { enabled = false }
--   end,
-- })
--
-- vim.api.nvim_create_autocmd('BufLeave', {
--   pattern = markdown_pattern,
--   callback = function()
--     require('cmp').setup.buffer { enabled = true }
--   end,
-- })


-- Recenter the screen on entering insert
vim.api.nvim_create_autocmd("InsertEnter", {
  group = vim.api.nvim_create_augroup('center_on_insert', {}),
  pattern = '*',
  callback = function()
    vim.cmd.normal({ bang = true, "zz" })
  end,
})


-- Setup autoread from disk on change
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold", "CursorHoldI", "FocusGained" }, {
  command = "if mode() != 'c' | checktime | endif",
  pattern = { "*" },
})

-- Disable running diags on node modules
vim.api.nvim_create_autocmd({
  "BufNewFile",
  "BufRead",
}, {
  group = vim.api.nvim_create_augroup(
    "NodeModulesDiagnostics",
    { clear = true }
  ),

  pattern = "*/node_modules/*",

  callback = function(args)
    vim.diagnostic.enable(false, {
      bufnr = args.buf,
    })
  end,
})


-- always start neotree
-- vim.api.nvim_create_augroup("neotree", {})
-- vim.api.nvim_create_autocmd("VimEnter", {
--   desc = "Open Neotree automatically",
--   group = "neotree",
--   callback = function()
--     if vim.fn.argc() == 0 then
--       vim.cmd "Neotree show"
--     end
--   end,
-- })

-- vim.api.nvim_create_autocmd("TabEnter", {
--   desc = "Open Neotree automatically",
--   group = "neotree",
--   callback = function()
--     if vim.fn.argc() == 0 then
--       vim.cmd "Neotree show"
--     end
--   end,
-- })
--
--

-- Shim
local if_nil = vim.nonnil or vim.F.if_nil
