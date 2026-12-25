-- 专注：左边空间、中间大时钟、右边番茄钟 + 待办、订阅额度、电量；歌词、系统监控、微信 QQ 不加载。
local colors = require("colors")
require("helpers.color_schemes").fit(colors, { colors.bg2 })
colors.bg1 = colors.bg2 -- 胶囊用底色

return {
  settings = {
    capsule = { height = 30, corner_radius = 15, bg_alpha = 0.95, border_alpha = 0.1 },
    calendar = { position = "center", size = 15.0 },
    group_paddings = 7,
    spaces = { hide_empty = true, active_alpha = 0.22, radius = 11 },
    pomodoro = { hide_idle_time = true },
    ai_usage = { gauge = true },
  },
  bar = { height = 32, y_offset = 6, blur_radius = 0, padding_left = 14, padding_right = 14 },
  items = {
    "items.apple",
    "items.menus",
    "items.spaces",
    "items.front_app",
    "items.calendar",
    "items.widgets",
  },
  -- 番茄钟不能拿掉，原因见 items/widgets/init.lua
  widgets = {
    "items.widgets.battery",
    "items.widgets.volume",
    "items.widgets.ai_usage",
    "items.widgets.pomodoro",
    "items.widgets.obsidian_todos",
    "items.widgets.focus_bracket",
  },
}
