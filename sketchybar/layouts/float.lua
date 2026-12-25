-- 悬浮：整条栏是一块离开屏幕边缘的圆角玻璃，组与组只靠留白分开，时钟居中。
local colors = require("colors")
require("helpers.color_schemes").fit(colors, { colors.bg2 })

return {
  settings = {
    capsule = { height = 26, corner_radius = 9, bg_alpha = 0, border_alpha = 0 },
    calendar = { position = "center" },
    spaces = { hide_empty = true, active_alpha = 0.22 },
    pomodoro = { hide_idle_time = true },
    ai_usage = { gauge = true },
  },
  bar = {
    height = 36,
    margin = 14, -- 和 yabai 的左右 padding 对齐，栏和窗口同宽
    y_offset = 8,
    corner_radius = 14,
    color = colors.with_alpha(colors.bg2, 0.88),
    border_width = 1,
    border_color = colors.with_alpha(colors.white, 0.12),
    padding_left = 6,
    padding_right = 6,
  },
}
