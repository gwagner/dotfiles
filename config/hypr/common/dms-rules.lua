---@module 'hl'

hl.layer_rule({
  match = { namespace = "^(quickshell)$" },
  no_anim = true,
})

hl.layer_rule({
  match = { namespace = "^dms:.*" },
  no_anim = true,
})

hl.layer_rule({
  match = { namespace = "^dms:bar$" },
  xray = true,
})

hl.layer_rule({
  match = { namespace = "^dms:dankisland$" },
  xray = true,
})

hl.window_rule({
  match = {
    class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$",
  },
  float = true,
  opaque = true,
})
