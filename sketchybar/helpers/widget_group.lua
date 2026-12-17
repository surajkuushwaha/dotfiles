-- FelixKratz-style widget group: a surface0 background bracket around the
-- given items, then a GROUP_PADDINGS gap before the next group on the right.
--- @param name string unique prefix for the bracket and gap items
--- @param members string[] names of the items to wrap
--- @param bracket_props? table extra bracket properties (e.g. popup)
--- @return SketchybarItem the bracket
return function(name, members, bracket_props)
  local props = { background = { color = COLORS.surface0 } }
  for key, value in pairs(bracket_props or {}) do
    props[key] = value
  end

  local bracket = SBAR.add("bracket", name .. ".bracket", members, props)

  SBAR.add("item", name .. ".padding", {
    position = "right",
    width = GROUP_PADDINGS,
  })

  return bracket
end
