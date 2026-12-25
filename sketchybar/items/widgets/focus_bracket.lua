-- Unified Focus group: Pomodoro + Obsidian todos share one capsule
local settings = require("settings")

-- Members are created by pomodoro.lua and obsidian_todos.lua (loaded first).

sbar.add("bracket", "widgets.focus.bracket", {
  "widgets.pomodoro.ring",
  "widgets.pomodoro",
  "widgets.pomodoro.time",
  "widgets.obsidian_todos",
}, {
  background = require("helpers.capsule")("focus"),
})

sbar.add("item", "widgets.focus.padding", {
  position = "right",
  width = settings.group_paddings,
})
