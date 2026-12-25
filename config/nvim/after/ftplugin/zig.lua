vim.opt_local.wrap = false

local undo = vim.b.undo_ftplugin

vim.b.undo_ftplugin =
    (undo and undo .. " | " or "")
    .. "setlocal wrap<"
