local window_manager
if WINDOW_MANAGER == "aerospace" then
  window_manager = require("items.spaces.window_managers.aerospace")
else
  window_manager = require("items.spaces.window_managers.macos_native")
end

window_manager:init()
window_manager:start_watcher()

-- Add an indicator to switch between menus and spaces
local spaces_indicator = SBAR.add("item", {
  padding_left = -3,
  padding_right = 0,
  icon = {
    padding_left = 8,
    padding_right = 9,
    color = COLORS.overlay1,
    string = ICONS.switch.on,
  },
  label = {
    width = 0,
    padding_left = 0,
    padding_right = 8,
    string = "Spaces",
    color = COLORS.surface0,
  },
  background = {
    color = COLORS.with_alpha(COLORS.overlay1, 0.0),
    border_color = COLORS.with_alpha(COLORS.surface0, 0.0),
  },
})

spaces_indicator:subscribe("swap_menus_and_spaces", function(env)
  local currently_on = spaces_indicator:query().icon.value == ICONS.switch.on
  spaces_indicator:set({
    icon = currently_on and ICONS.switch.off or ICONS.switch.on,
  })
  -- switch on = spaces shown; turning it off means the menus take over
  require("helpers.spaces_util.sbar_util"):set_menus_shown(currently_on)
end)

-- FelixKratz hover: fill the pill and slide out the "Spaces" label
spaces_indicator:subscribe("mouse.entered", function(env)
  SBAR.animate("tanh", 30, function()
    spaces_indicator:set({
      background = {
        color = { alpha = 1.0 },
        border_color = { alpha = 1.0 },
      },
      icon = { color = COLORS.surface0 },
      label = { width = "dynamic" },
    })
  end)
end)

spaces_indicator:subscribe("mouse.exited", function(env)
  SBAR.animate("tanh", 30, function()
    spaces_indicator:set({
      background = {
        color = { alpha = 0.0 },
        border_color = { alpha = 0.0 },
      },
      icon = { color = COLORS.overlay1 },
      label = { width = 0 },
    })
  end)
end)

spaces_indicator:subscribe("mouse.clicked", function(env)
  SBAR.trigger("swap_menus_and_spaces")
end)
