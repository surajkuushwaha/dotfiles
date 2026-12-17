require("settings")
SBAR = require("sketchybar")
LOG = require("helpers.debug_info")
COLORS = require("themes.init")
ICONS = require("icons")
GRAPH_UTILS = require("helpers.graph_utils")
WIDGET_GROUP = require("helpers.widget_group")
SBAR.begin_config()

local preset_conf = PRESET_OPTIONS[PRESET] or PRESET_OPTIONS["gnix"]

SBAR.bar({
  color = COLORS.with_alpha(COLORS.base, 0.94),
  height = preset_conf.HEIGHT,
  border_width = preset_conf.BORDER_WIDTH,
  border_color = COLORS.surface0,
  corner_radius = preset_conf.CORNER_RADIUS,
  blur_radius = 15,
  shadow = { drawing = true },
  sticky = true,
  font_smoothing = true,
  padding_right = PADDINGS,
  padding_left = PADDINGS,
  y_offset = preset_conf.Y_OFFSET,
  margin = preset_conf.MARGIN,
  notch_width = 200,
})

SBAR.default({
  updates = "when_shown",
  padding_left = PADDINGS,
  padding_right = PADDINGS,
  icon = {
    font = { family = FONT.icon_font, style = FONT.style_map["Bold"], size = 16.0 },
    color = COLORS.text,
    padding_left = PADDINGS,
    padding_right = PADDINGS,
    background = { image = { corner_radius = 9 } },
  },
  label = {
    font = { family = FONT.label_font, style = FONT.style_map["Bold"], size = 13.0 },
    color = COLORS.text,
    padding_left = PADDINGS,
    padding_right = PADDINGS,
    shadow = { drawing = false },
  },
  background = {
    height = 28,
    corner_radius = 9,
    -- FelixKratz style: every filled background and bracket gets a 2px surface1 outline
    border_width = 2,
    border_color = COLORS.surface1,
    image = { corner_radius = 9, border_color = COLORS.grey, border_width = 1 },
  },
  popup = {
    background = {
      border_width = 2,
      corner_radius = 9,
      border_color = COLORS.overlay1,
      color = COLORS.with_alpha(COLORS.base, 0.75),
      shadow = { drawing = true },
    },
    blur_radius = 50,
    align = "center",
  },
  slider = {
    background = {
      height = 6,
      corner_radius = 3,
      color = COLORS.surface1,
    },
    highlight_color = COLORS.blue,
    knob = {
      string = "􀀁",
      drawing = true,
      color = COLORS.lavender,
    },
  },
  scroll_texts = true,
})

require("items")

-- started after items: this never-ending exec forks the config, and an earlier fork made the
-- blocking io.popen calls in items/spaces/window_managers/aerospace.lua hang in pclose
SBAR.exec("killall stats_provider >/dev/null; stats_provider --cpu usage --memory ram_usage --network en0 --interval 1 --no-units", function()
  LOG:info("Started stats_provider_rust")
end)

if WINDOW_MANAGER == "aerospace" then
  -- instant workspace app icons: turn aerospace window/focus events into a sketchybar event
  SBAR.exec(
    "pkill -xf 'aerospace subscribe focus-changed window-detected'; "
      .. "aerospace subscribe focus-changed window-detected | "
      .. "while read -r _; do sketchybar --trigger aerospace_windows_change; done"
  )
end

SBAR.end_config()
SBAR.event_loop()
