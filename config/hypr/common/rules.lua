hl.window_rule({
  name      = "workspace_1",
  match     = {
    class = "firefox",
  },
  workspace = 1,
})

-- Firefox PIP

hl.window_rule({
  name             = "Firefox_PIP_Window_Config",
  no_initial_focus = true,
  idle_inhibit     = "always",
  opacity          = "1.0 override 1.0 override",
  tile             = true,
  match            = {
    title = "^(Picture\\-in\\-Picture)$",
  },
})

hl.window_rule({
  name      = "kitty_window_config",
  match     = {
    class = "kitty",
  },
  workspace = 2,
})

-- Make sure FFPlay does not allow the computer to sleep
hl.window_rule({
  name         = "ffplay_window_config",
  no_blur      = false,
  idle_inhibit = "always",
  opacity      = "1.0 override 0.5 override",
  tile         = true,
  workspace    = 1,
  match        = {
    class = "ffplay",
  },
})

-- Do not dim twitch
hl.window_rule({
  name         = "Twitch_window_config",
  no_blur      = true,
  idle_inhibit = "focus",
  opacity      = "1.0 override 1.0 override",
  tile         = true,
  match        = {
    title = ".*Twitch.*",
  },
})


-- Do not dim youtube
hl.window_rule({
  name         = "Youtube_window_config",
  no_blur      = true,
  idle_inhibit = "focus",
  opacity      = "1.0 override 1.0 override",
  tile         = true,
  match        = {
    title = ".*YouTube.*",
  },
})

-- Do not dim Hearthstone
hl.window_rule({
  name         = "Hearthstone_window_config",
  no_blur      = true,
  idle_inhibit = "focus",
  opacity      = "1.0 override 1.0 override",
  tile         = true,
  match        = {
    title = "^(.*Hearthstone.*)$",
  },
})

-- Battle.net
hl.window_rule({
  name    = "battle_net_window_config",
  no_blur = true,
  opacity = "1.0 override 1.0 override",
  tile    = true,
  content = "game",
  match   = {
    class = "^(.*battle\\.net.*)$",
  },
})


-- Window Rules for obsidian

hl.window_rule({
  name      = "Obsidian_window_config",
  no_blur   = true,
  opacity   = "1.0 override 0.8 override",
  tile      = true,
  workspace = 3,
  match     = {
    title = "^(.*Obsidian.*)$",
  },
})
