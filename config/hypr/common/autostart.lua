---@module 'hl'

-- Autostart
hl.on("hyprland.start", function()
  hl.exec_cmd(
    "pgrep -x qpwgraph >/dev/null || qpwgraph -a -m"
  )
  hl.exec_cmd("/usr/bin/firefox")
  hl.exec_cmd("/usr/bin/kitty --title Kitty")
  hl.exec_cmd("DMS_DISABLE_MATUGEN=1 DMS_DISABLE_POLKIT=1 dms run")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("xmodmap ~/.Xmodmap")
  hl.exec_cmd(
    "dbus-update-activation-environment --systemd " ..
    "WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP " ..
    "HYPRLAND_INSTANCE_SIGNATURE && " ..
    "systemctl --user start hyprland-session.target && " ..
    "systemctl --user start hyprpolkitagent.service"
  )
end)
