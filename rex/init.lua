-- Rex configuration: tmux (prefix ctrl+s) and Ghostty keybinds.

---------------------------------------------------------------------------
-- Ghostty (~/.config/ghostty/config)
---------------------------------------------------------------------------
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

---------------------------------------------------------------------------
-- tmux (~/.config/tmux/tmux.conf), prefix ctrl+s, default tmux keys
---------------------------------------------------------------------------
local p = "ctrl+s>"

-- Programs that use ctrl+s themselves still receive it: press it twice.
rex.bind(p .. "ctrl+s", "pane.send_key", { key = "ctrl+s" })
rex.bind(p .. "r", "client.config.reload")

-- Panes
rex.bind(p .. "h", "pane.focus", { direction = "left" })
rex.bind(p .. "j", "pane.focus", { direction = "down" })
rex.bind(p .. "k", "pane.focus", { direction = "up" })
rex.bind(p .. "l", "pane.focus", { direction = "right" })
rex.bind(p .. "left", "pane.focus", { direction = "left" })
rex.bind(p .. "down", "pane.focus", { direction = "down" })
rex.bind(p .. "up", "pane.focus", { direction = "up" })
rex.bind(p .. "right", "pane.focus", { direction = "right" })
rex.bind(p .. "o", "pane.focus_next")
rex.bind(p .. "shift+'", "pane.split", { direction = "down" })  -- "
rex.bind(p .. "shift+5", "pane.split", { direction = "right" }) -- %
rex.bind(p .. "z", "pane.zoom")
rex.bind(p .. "x", "pane.close")
rex.bind(p .. "shift+1", "pane.move_to_new_tab") -- !

-- Windows (Rex tabs); base-index 1
rex.bind(p .. "c", "client.tab.new")
rex.bind(p .. ",", "client.tab.rename")
rex.bind(p .. "n", "client.tab.next")
rex.bind(p .. "p", "client.tab.previous")
rex.bind(p .. "shift+7", "client.tab.close") -- &
for i = 1, 9 do
  rex.bind(p .. i, "client.tab.goto", { index = i })
end

-- Sessions
rex.bind(p .. "s", "session.switch")
