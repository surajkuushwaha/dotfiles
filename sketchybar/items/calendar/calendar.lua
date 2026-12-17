-- Padding item required because of bracket
SBAR.add("item", { position = "right", width = PADDINGS + 6 })

-- date and time on one line, e.g. "Thu 17 Dec  01:43:29 PM"
local cal_time = SBAR.add("item", {
  position = "right",
  padding_left = RIGHT_GAP - PADDINGS,
  label = {
    color = COLORS.text,
    font = {
      size = 13.0,
    },
  },
})

-- Double border for calendar using a single item bracket
local cal_bracket = SBAR.add("bracket", { cal_time.name }, {
  update_freq = 1,
})

cal_bracket:subscribe({ "forced", "routine", "system_woke" }, function(env)
  cal_time:set({ label = { string = os.date("%a %d %b  %I:%M:%S %p") } })
end)

local function click_event()
  SBAR.exec("open -a Calendar")
end

cal_time:subscribe("mouse.clicked", click_event)
