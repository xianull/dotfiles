-- 底栏：悬浮条放到屏幕底部，顶上全留给窗口，也碰不到刘海。弹窗往上开。
local colors = require("colors")
colors.bg1 = colors.bg3
require("helpers.color_schemes").fit(colors, { colors.bg1 })

return {
  settings = {
    capsule = { height = 28, corner_radius = 10, bg_alpha = 1, border_alpha = 0 },
    spaces = { hide_empty = true, active_alpha = 0.2 },
    pomodoro = { hide_idle_time = true },
    ai_usage = { gauge = true },
    popup = { y_offset = -6 },
  },
  bar = {
    position = "bottom",
    height = 38,
    margin = 14,
    y_offset = 4, -- 底部实际离屏幕边 8（见 bar.lua）
    corner_radius = 15,
    color = colors.with_alpha(colors.bg2, 0.92),
    border_width = 1,
    border_color = colors.with_alpha(colors.white, 0.12),
    padding_left = 5,
    padding_right = 5,
  },
}
