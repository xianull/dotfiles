-- 终端：深色通栏上一个个方角细框，框线用各组的强调色，像 btop / lazygit 的面板。
local colors = require("colors")
local cs = require("helpers.color_schemes")
local bar_bg = cs.mix(colors.bg2, cs.lum(colors.white) > cs.lum(colors.bg2) and 0x000000 or 0xffffff, 0.25)
cs.fit(colors, { bar_bg })

return {
  settings = {
    capsule = {
      height = 24,
      corner_radius = 3,
      paint = function(bg, accent)
        bg.color = colors.transparent
        bg.border_color = colors.with_alpha(colors[accent], 0.7)
      end,
    },
    group_paddings = 6,
    spaces = { hide_empty = true, active_alpha = 0.22, radius = 2, height = 18 },
    pomodoro = { hide_idle_time = true },
    ai_usage = { gauge = true },
  },
  bar = {
    height = 34,
    color = colors.with_alpha(bar_bg, 0.98),
    blur_radius = 0,
  },
}
