---@module 'hl'
hl.env("XCURSOR_SIZE", 24)
mainMod = "ALT"
ctrlMod = "CONTROL"

hl.env("QT_QPA_PLATFORMTHEME", "hyprqt6engine")

require("common.appearance")
require("common.rules")
require("common.bindings")
require("common.autostart")


hl.config({
  master = {
    -- See https://wiki.hyprland.org/Configuring/Master-Layout/ for more
    orientation = "center",
    slave_count_for_center_master = 0,
    new_status = "master",
    mfact = 0.5,
  },
})

hl.workspace_rule({
  workspace = 1,
  persistent = true,
  monitor = "DP-1",
})

hl.workspace_rule({
  workspace = 2,
  persistent = true,
  monitor = "DP-1",
})

hl.workspace_rule({
  workspace = 3,
  persistent = true,
  monitor = "DP-1",
})

hl.workspace_rule({
  workspace = 4,
  persistent = true,
  monitor = "DP-1",
})

hl.workspace_rule({
  workspace = 5,
  persistent = true,
  monitor = "DP-1",
})

-- DMS Include Configs
require("dms.outputs")
