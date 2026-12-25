-- 糖果：没有底栏，每组一颗实色药丸，底色是主题底色掺一点自己的强调色。
local colors = require("colors")
local cs = require("helpers.color_schemes")

local tint, pills = {}, {}
for _, k in ipairs({ "blue", "green", "magenta", "cyan", "yellow" }) do
  tint[k] = cs.mix(colors.bg2, colors[k], 0.2)
  pills[#pills + 1] = tint[k]
end
cs.fit(colors, pills)

return {
  settings = {
    capsule = {
      media = true,
      height = 28,
      corner_radius = 14,
      paint = function(bg, accent)
        bg.color = tint[accent]
        bg.border_color = colors.with_alpha(colors[accent], 0.35)
      end,
    },
    group_paddings = 7,
    spaces = { hide_empty = true, active_alpha = 0.2 },
    pomodoro = { hide_idle_time = true },
    ai_usage = { gauge = true },
  },
  bar = { height = 30, y_offset = 6, blur_radius = 0, padding_left = 14, padding_right = 14 },
}
