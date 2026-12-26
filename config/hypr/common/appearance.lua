hl.config({
  animations = {
    enabled = true,
    -- Some default animations, see https://wiki.hyprland.org/Configuring/Animations/ for more
  },
  debug = {
    disable_logs = false,
  },
  decoration = {
    -- See https://wiki.hyprland.org/Configuring/Variables/ for more
    rounding = 10,
    blur = {
      enabled = true,
      size = 8,
      passes = 1,
      xray = true,
    },
    shadow = {
      enabled = true,
      range = 5,
      render_power = 3,
      color = "rgba(1a1a1aee)",
    },
  },
  general = {
    -- See https://wiki.hyprland.org/Configuring/Variables/ for more
    gaps_in = 4,
    gaps_out = { 8, 8, 2, 8 },
    border_size = 2,
    layout = "master",
    col = {
      active_border = { colors = { "rgba(3d59a1ee)", "rgba(7aa2f7ee)" }, angle = 45 },
      inactive_border = "rgba(595959aa)",
    },
  },
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_model = "",
    kb_options = "",
    kb_rules = "",
    follow_mouse = 1,
    touchpad = {
      natural_scroll = false,
      clickfinger_behavior = true,
    },
    sensitivity = 0,
    -- -1.0 - 1.0, 0 means no modification.
  },
  misc = {
    disable_hyprland_logo = true,
    mouse_move_enables_dpms = true,
    key_press_enables_dpms = false,
    -- disabled for testing
  },
})
