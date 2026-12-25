-- 色块：每组一块实心的浅色，配深色字；深色底栏只露出一圈。
local colors = require("colors")
local cs = require("helpers.color_schemes")

local bar_bg = colors.bg2
cs.invert(colors)
local fill, pills = {}, {}
for _, k in ipairs({ "blue", "green", "magenta", "cyan", "yellow" }) do
  -- 浅色主题的强调色偏中灰，再往纸色靠到字看得清为止
  fill[k] = cs.readable(cs.mix(colors[k], colors.bg2, 0.35), colors.bg2, 5, { colors.white })
  pills[#pills + 1] = fill[k]
end
pills[#pills + 1] = colors.bg2 -- 弹窗底色
cs.fit(colors, pills)

return {
  settings = {
    capsule = {
      media = true,
      height = 26,
      corner_radius = 6,
      paint = function(bg, accent) bg.color, bg.border_width = fill[accent], 0 end,
    },
    group_paddings = 4,
    spaces = { hide_empty = true, active_alpha = 0.3, radius = 5 },
    pomodoro = { hide_idle_time = true },
    ai_usage = { gauge = true },
  },
  bar = {
    height = 34,
    color = colors.with_alpha(bar_bg, 0.97),
    blur_radius = 0,
    padding_left = 5,
    padding_right = 5,
  },
}
