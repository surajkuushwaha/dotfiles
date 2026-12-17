-- Padding item required because of bracket
SBAR.add("item", { width = 5 })

local apple = SBAR.add("item", {
  icon = {
    font = { size = 16.0 },
    string = ICONS.apple,
    color = COLORS.text,
    padding_right = 8,
    padding_left = 8,
  },
  label = { drawing = false },
  background = {
    color = COLORS.surface1,
    border_color = COLORS.crust,
    border_width = 1,
  },
  padding_left = 1,
  padding_right = 1,
  click_script = "$CONFIG_DIR/helpers/menus/bin/menus -s 0",
})

-- Double border for apple using a single item bracket
SBAR.add("bracket", { apple.name }, {
  background = {
    color = COLORS.transparent,
    height = 30,
    border_color = COLORS.overlay1,
  },
})

-- Padding item required because of bracket
SBAR.add("item", { width = 7 })
