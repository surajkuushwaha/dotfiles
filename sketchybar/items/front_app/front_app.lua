local helpers_path = os.getenv("HOME") .. "/.config/sketchybar/helpers/"

-- centered, bold label (FelixKratz style)
local front_app = SBAR.add("item", "front_app", {
  position = "center",
  display = "active",
  icon = { drawing = false },
  label = {
    font = {
      style = FONT.style_map["Black"],
      size = 12.0,
    },
  },
  updates = true,
})

front_app:subscribe("front_app_switched", function(env)
  front_app:set({ label = { string = env.INFO } })
end)

-- left click swaps menus and spaces (FelixKratz); right click keeps the app menu
front_app:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "right" then
    SBAR.exec(helpers_path .. "sketchymenu/app_menu.sh toggle")
  else
    SBAR.trigger("swap_menus_and_spaces")
  end
end)
