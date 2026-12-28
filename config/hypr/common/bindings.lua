---@module 'hl'

hl.bind(mainMod .. " + " .. "RETURN", hl.dsp.exec_cmd("kitty --title Kitty"))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. "C", hl.dsp.window.close())
hl.bind(mainMod .. " + " .. ctrlMod .. " + " .. "Q", hl.dsp.exec_cmd("hyprshutdown"))
-- hl.bind(mainMod .. " + " .. "P", hl.dsp.exec_cmd("wofi --style ~/.config/wofi/style.css --show drun"))
hl.bind(mainMod .. " + " .. "P", hl.dsp.exec_cmd("dms ipc call launcher open"))

hl.bind(
  mainMod .. " + CONTROL + L",
  hl.dsp.exec_cmd("loginctl lock-session")
)

hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. "F", hl.dsp.layout("swapwithmaster"))

-- Float and Unfloat a window
hl.bind(mainMod .. " + o", hl.dsp.window.float({ action = "toggle" }))

-- Move workspace left and right
hl.bind(ctrlMod .. " + " .. "left", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(ctrlMod .. " + " .. "right", hl.dsp.focus({ workspace = "e+1" }))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + " .. "left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + " .. "right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + " .. "up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + " .. "down", hl.dsp.focus({ direction = "down" }))

-- Alt Tab
hl.bind("ALT" .. " + " .. "tab", hl.dsp.window.cycle_next())

-- Switch workspaces with mainMod + [0-9]
hl.bind(mainMod .. " + " .. 1, hl.dsp.focus({ workspace = 1 }))
hl.bind(mainMod .. " + " .. 2, hl.dsp.focus({ workspace = 2 }))
hl.bind(mainMod .. " + " .. 3, hl.dsp.focus({ workspace = 3 }))
hl.bind(mainMod .. " + " .. 4, hl.dsp.focus({ workspace = 4 }))
hl.bind(mainMod .. " + " .. 5, hl.dsp.focus({ workspace = 5 }))
hl.bind(mainMod .. " + " .. 6, hl.dsp.focus({ workspace = 6 }))
hl.bind(mainMod .. " + " .. 7, hl.dsp.focus({ workspace = 7 }))
hl.bind(mainMod .. " + " .. 8, hl.dsp.focus({ workspace = 8 }))
hl.bind(mainMod .. " + " .. 9, hl.dsp.focus({ workspace = 9 }))
hl.bind(mainMod .. " + " .. 0, hl.dsp.focus({ workspace = 10 }))

-- Move active window to a workspace with mainMod + SHIFT + [0-9]
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 1, hl.dsp.window.move({ workspace = 1 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 2, hl.dsp.window.move({ workspace = 2 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 3, hl.dsp.window.move({ workspace = 3 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 4, hl.dsp.window.move({ workspace = 4 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 5, hl.dsp.window.move({ workspace = 5 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 6, hl.dsp.window.move({ workspace = 6 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 7, hl.dsp.window.move({ workspace = 7 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 8, hl.dsp.window.move({ workspace = 8 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 9, hl.dsp.window.move({ workspace = 9 }))
hl.bind(mainMod .. " + " .. "SHIFT" .. " + " .. 0, hl.dsp.window.move({ workspace = 10 }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + " .. "mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + " .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Bind a printscreen button to take screenshots
hl.bind(mainMod .. " + " .. "PRINT", hl.dsp.exec_cmd("hyprscreenshot --notify"))
