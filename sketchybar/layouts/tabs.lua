-- 挂签：没有底栏，每组像书签一样从屏幕顶边垂下来，只有下面两个角是圆的。
local colors = require("colors")
require("helpers.color_schemes").fit(colors, { colors.bg2 })
colors.bg1 = colors.bg2

return {
  settings = {
    capsule = {
      media = true,
      height = 46,
      corner_radius = 13,
      bg_alpha = 0.96,
      border_alpha = 0.12,
      -- 比栏高、又往上挪，顶上的圆角就落在屏幕外面
      paint = function(bg) bg.y_offset = 7 end,
    },
    group_paddings = 6,
    spaces = { hide_empty = true, active_alpha = 0.22 },
    pomodoro = { hide_idle_time = true },
    ai_usage = { gauge = true },
  },
  bar = { height = 34, blur_radius = 0, padding_left = 14, padding_right = 14 },
}
