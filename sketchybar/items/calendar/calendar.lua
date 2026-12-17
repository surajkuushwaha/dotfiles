-- Padding item required because of bracket
SBAR.add("item", { position = "right", width = GROUP_PADDINGS })

-- FelixKratz style: date in the icon, time in the label, e.g. "Thu 17 Dec  01:43:29 PM"
local cal = SBAR.add("item", {
  position = "right",
  update_freq = 1,
  icon = {
    color = COLORS.text,
    padding_left = 8,
    font = {
      style = FONT.style_map["Black"],
      size = 12.0,
    },
  },
  label = {
    color = COLORS.text,
    padding_right = 8,
    font = { size = 13.0 },
  },
  padding_left = 1,
  padding_right = 1,
  background = {
    color = COLORS.surface1,
    border_color = COLORS.crust,
    border_width = 1,
  },
  click_script = "open -a Calendar",
})

-- Double border for calendar using a single item bracket
SBAR.add("bracket", { cal.name }, {
  background = {
    color = COLORS.transparent,
    height = 30,
    border_color = COLORS.overlay1,
  },
})

-- Padding item required because of bracket
SBAR.add("item", { position = "right", width = GROUP_PADDINGS })

cal:subscribe({ "forced", "routine", "system_woke" }, function(env)
  cal:set({ icon = os.date("%a %d %b"), label = os.date("%I:%M:%S %p") })
end)
