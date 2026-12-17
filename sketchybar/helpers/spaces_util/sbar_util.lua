local icons = require("helpers.spaces_util.app_icons")
local greek_uppercase = { "Α", "B", "Γ", "Δ", "E", "Z", "H", "Θ", "I", "K", "Λ", "M", "N", "Ξ", "O", "Π", "P", "Σ", "T", "Y", "Φ", "X", "Ψ", "Ω" }
local greek_lowercase = { "α", "β", "γ", "δ", "ε", "ζ", "η", "θ", "ι", "κ", "λ", "μ", "ν", "ξ", "ο", "π", "ρ", "σ", "τ", "υ", "φ", "χ", "ψ", "ω" }

--- @class space_api
--- @field created_spaces table<string, SketchybarItem> key space_id, value SketchyBar space item instance
--- @field created_brackets table<string, SketchybarItem> key space_id, value the space's double-border bracket
local space_api = {
  created_spaces = {},
  created_brackets = {},
  created_paddings = {},
  --- @type table<string, boolean> per-space visibility wanted by the window manager (nil = shown)
  wanted = {},
  -- true while the app menus replace the spaces (swap_menus_and_spaces)
  menus_shown = false,
}

-- create a sketchybar space item  and bracket
--- @param space_id string | number The ID of the space, for aerospace, this can be "1","2"..."A","B" etc.
--- @param idx number The index of the space, for example, 1 for first space
--- @param item_type? "space" | "item" "item" for window managers whose workspaces are not native spaces (aerospace)
--- @return SketchybarItem the created space item
function space_api:add_space_item(space_id, idx, item_type)
  local space_label = space_id
  if SPACES.ID_STYLE == "greek_uppercase" then
    space_label = greek_uppercase[idx] or space_id
  elseif SPACES.ID_STYLE == "greek_lowercase" then
    space_label = greek_lowercase[idx] or space_id
  end

  -- a "space" item is bound to a native Mission Control space, and sketchybar resets its highlight on native space changes
  local is_native = (item_type or "space") == "space"
  local space = SBAR.add(is_native and "space" or "item", "space." .. space_id, {
    space = is_native and space_id or nil,
    -- hidden (empty) aerospace workspaces must still get focus events to reappear
    updates = true,
    icon = {
      string = space_label,
      padding_left = 15,
      padding_right = 8,
      color = COLORS.text,
      highlight_color = COLORS.red,
    },
    label = {
      padding_right = 20,
      color = COLORS.overlay1,
      highlight_color = COLORS.text,
      font = "sketchybar-app-font:Regular:16.0",
      y_offset = -1,
    },
    padding_right = 1,
    padding_left = 1,
    background = {
      color = COLORS.surface0,
      border_width = 1,
      height = 26,
      border_color = COLORS.surface1,
    },
  })

  -- Single item bracket for the space item to get FelixKratz's double border on highlight
  space_api.created_brackets[tostring(space_id)] = SBAR.add("bracket", { space.name }, {
    background = {
      color = COLORS.transparent,
      border_color = COLORS.surface1,
      height = 28,
      border_width = 2,
    },
  })

  -- Gap between spaces
  space_api.created_paddings[tostring(space_id)] = SBAR.add("item", "space.padding." .. space_id, { width = GROUP_PADDINGS })

  space_api.created_spaces[tostring(space_id)] = space
  return space
end

-- Highlight or unhighlight a space item based on focused
--- @param space_item SketchybarItem
--- @param is_selected boolean whether the space is focused
function space_api:highlight_focused_space(space_item, is_selected)
  space_item:set({
    icon = { highlight = is_selected },
    label = { highlight = is_selected },
    background = { border_color = is_selected and COLORS.crust or COLORS.surface1 },
  })
  -- the bracket is the outer border: overlay1 on the focused space
  local bracket = self.created_brackets[space_item.name:gsub("^space%.", "")]
  if bracket then
    bracket:set({ background = { border_color = is_selected and COLORS.overlay1 or COLORS.surface1 } })
  end
end

-- Draw a space, its bracket and gap: only when wanted and the menus are not shown
--- @param key string tostring(space_id)
function space_api:apply_visibility(key)
  local drawing = self.wanted[key] ~= false and not self.menus_shown
  self.created_spaces[key]:set({ drawing = drawing })
  self.created_brackets[key]:set({ drawing = drawing })
  self.created_paddings[key]:set({ drawing = drawing })
end

--- @param space_id string | number
--- @param visible boolean
function space_api:set_space_visible(space_id, visible)
  local key = tostring(space_id)
  self.wanted[key] = visible
  self:apply_visibility(key)
end

-- Hide all spaces while the app menus are shown, restore them after
--- @param shown boolean
function space_api:set_menus_shown(shown)
  self.menus_shown = shown
  for key in pairs(self.created_spaces) do
    self:apply_visibility(key)
  end
end

--- @param space_id string | number The ID of the space to update
--- @param app_names string[] List of application names present in the space
function space_api:update_space(space_id, app_names)
  local icon_line = ""

  for _, name in ipairs(app_names) do
    if name and name ~= "" then
      local icon = ((icons[name] == nil) and icons["default"] or icons[name])
      icon_line = icon_line .. icon
    end
  end

  icon_line = icon_line ~= "" and icon_line or "—"

  SBAR.animate("tanh", 10, function()
    self.created_spaces[tostring(space_id)]:set({ label = icon_line })
  end)
end

return space_api
