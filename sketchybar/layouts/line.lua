-- 底线：实色通栏，不要胶囊，每组下面一条自己颜色的细线。
local colors = require("colors")
require("helpers.color_schemes").fit(colors, { colors.bg2 })

return {
  settings = {
    capsule = {
      paint = function(bg, accent)
        bg.color, bg.border_width = colors[accent], 0
        bg.height, bg.corner_radius, bg.y_offset = 2, 1, -14
      end,
    },
    group_paddings = 10, -- 没有胶囊边界，线和线之间要隔开
    spaces = { hide_empty = true, active_alpha = 0.22 },
    pomodoro = { hide_idle_time = true },
    ai_usage = { gauge = true },
  },
  bar = {
    height = 34,
    color = colors.with_alpha(colors.bg2, 0.97),
    blur_radius = 0,
  },
}
