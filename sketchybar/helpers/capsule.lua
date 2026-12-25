-- 所有胶囊的背景都从这里来：方案只改 settings.capsule，组件里不要再各写一份。
local colors = require("colors")
local cap = require("settings").capsule

-- 每组一个强调色，方案写了 capsule.paint(bg, 色名) 才用得到。红、橙留给告警，不在这里用。
local ACCENT = {
  left = "blue",
  focus = "green",
  ai = "magenta",
  chat = "cyan",
  system = "yellow",
  audio = "magenta", -- 相邻两组不同色
  calendar = "blue",
  media = "blue",
}

return function(group)
  local bg = {
    color = colors.with_alpha(colors.bg1, cap.bg_alpha),
    border_width = 1,
    border_color = colors.with_alpha(colors.white, cap.border_alpha),
    corner_radius = cap.corner_radius,
    height = cap.height,
  }
  if cap.paint then cap.paint(bg, ACCENT[group]) end
  return bg
end
