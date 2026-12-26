---@module 'hl'

-- Autostart
hl.on("hyprland.start", function()
  hl.exec_cmd("~/.config/hypr/waybar-detect.sh")
  hl.exec_cmd("~/.config/hypr/udiskie.sh")
  hl.exec_cmd("/usr/bin/dunst")
  hl.exec_cmd("/usr/bin/solaar -w hide")
  hl.exec_cmd("/usr/bin/openrgb --startminimized -p Default")
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
  hl.exec_cmd("/usr/bin/killall qpwgraph || /usr/bin/sleep 5 && /usr/bin/qpwgraph -a -m")
  hl.exec_cmd("/usr/bin/firefox")
  hl.exec_cmd("/usr/bin/kitty --title Kitty")
  hl.exec_cmd("/usr/bin/hyprpaper")
  hl.exec_cmd("systemctl --user start hyprland-session.target")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("xmodmap ~/.Xmodmap")
end)
