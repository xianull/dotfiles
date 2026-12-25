-- 反白：浅底深字，像一条纸带（浅色主题下反过来，是深底浅字）。
local colors = require("colors")
local cs = require("helpers.color_schemes")
cs.invert(colors)
cs.fit(colors, { colors.bg1, colors.bg2 })

return {
  settings = {
    capsule = { height = 26, corner_radius = 7, bg_alpha = 1, border_alpha = 0 },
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
