-- quite buggy 😅
-- Credits: https://github.com/falleco/dotfiles/blob/main/sketchybar
---@diagnostic disable: need-check-nil
local app_icons = require("helpers.spaces_util.app_icons")
local sbar_utils = require("helpers.spaces_util.sbar_util")

local function parse_string_to_table(s)
  local result = {}
  for line in s:gmatch("([^\n]+)") do
    table.insert(result, line)
  end
  return result
end

local function get_workspaces()
  local file = io.popen("aerospace list-workspaces --all")
  local result = file:read("*a")
  file:close()
  return parse_string_to_table(result)
end

local aerospace_workspaces = get_workspaces()

local function get_current_workspace()
  local file = io.popen("aerospace list-workspaces --focused")
  local result = file:read("*a")
  file:close()
  return parse_string_to_table(result)[1]
end

local initial_current_workspace = get_current_workspace()

local Window_Manager = {
  events = {
    -- triggered by the `aerospace subscribe` pipe started in init.lua
    window_change = "aerospace_windows_change",
    focus_change = "aerospace_workspace_change",
  },
  observer = nil,
  focused = initial_current_workspace,
  --- @type table<string, boolean> workspaces that currently hold windows
  occupied = {},
}

-- Like FelixKratz's bar (which only lists existing Spaces): show a workspace only
-- when it has windows or is focused
function Window_Manager:refresh_visibility()
  for _, workspace in ipairs(aerospace_workspaces) do
    sbar_utils:set_space_visible(workspace, self.occupied[workspace] or workspace == self.focused)
  end
end

function Window_Manager:init()
  -- custom events must be registered before items can subscribe to them
  SBAR.add("event", self.events.focus_change)
  SBAR.add("event", self.events.window_change)

  for i, workspace in ipairs(aerospace_workspaces) do
    local selected = workspace == initial_current_workspace
    local space_item = sbar_utils:add_space_item(workspace, i, "item")
    sbar_utils:highlight_focused_space(space_item, selected)

    space_item:subscribe(self.events.focus_change, function(env)
      local selected = env.FOCUSED_WORKSPACE == workspace
      sbar_utils:highlight_focused_space(space_item, selected)
      if selected then
        self.focused = workspace
        self:refresh_visibility()
      end
    end)

    space_item:subscribe("mouse.clicked", function(env)
      LOG:info(env.NAME)
      self:perform_switch_desktop(env.BUTTON, workspace)
    end)
  end
  -- init app icons for each space
  self:update_space_label()
end

function Window_Manager:start_watcher()
  local watcher = SBAR.add("item", {
    drawing = false,
    updates = true,
    update_freq = 5,
  })

  -- events give instant updates; the 5 s routine catches closed windows, which aerospace has no event for
  watcher:subscribe({ "routine", self.events.window_change }, function(env)
    self:update_space_label()
  end)
end

--- @param button string the mouse button clicked
--- @param sid string clicked space's id
function Window_Manager:perform_switch_desktop(button, sid)
  if button == "left" then
    SBAR.exec("aerospace workspace " .. sid)
  elseif button == "right" then
    -- not implemented
  elseif button == "other" then -- for eaxmple, middle click
    LOG:info("Middle click on space " .. sid)
  end
end

function Window_Manager:update_space_label()
  for _, workspace in ipairs(aerospace_workspaces) do
    SBAR.exec("aerospace list-windows --workspace " .. workspace .. " --format '%{app-name}' ", function(apps)
      local app_names = parse_string_to_table(apps)
      self.occupied[workspace] = #app_names > 0
      sbar_utils:update_space(workspace, app_names)
      sbar_utils:set_space_visible(workspace, self.occupied[workspace] or workspace == self.focused)
    end)
  end
end

return Window_Manager
